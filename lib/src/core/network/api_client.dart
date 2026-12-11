import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';

import '../config/env.dart';
import '../storage/token_storage.dart';
import 'api_exception.dart';

typedef VoidCallbackAsync = FutureOr<void> Function();

enum _RefreshOutcome { refreshed, rejected, failed }

class ApiClient {
  ApiClient({required this.tokens, this.onSessionExpired}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: Env.apiBaseUrl,
        connectTimeout: Env.connectTimeout,
        receiveTimeout: Env.receiveTimeout,
        headers: {'Accept': 'application/json'},
        validateStatus: (s) => s != null && s < 500,
      ),
    );
    _dio.interceptors.add(_authInterceptor());
    if (Env.enableHttpLogs) {
      _dio.interceptors.add(
        LogInterceptor(requestBody: true, logPrint: (o) => _log(o.toString())),
      );
    }
    _tunePersistentConnections(_dio);

    _plain = Dio(
      BaseOptions(
        connectTimeout: Env.connectTimeout,
        receiveTimeout: Env.receiveTimeout,
        validateStatus: (s) => s != null && s < 500,
      ),
    );
    _tunePersistentConnections(_plain);
  }

  void _tunePersistentConnections(Dio dio) {
    final adapter = dio.httpClientAdapter;
    if (adapter is IOHttpClientAdapter) {
      adapter.createHttpClient = () {
        final client = HttpClient();
        client.maxConnectionsPerHost = 6;
        client.idleTimeout = const Duration(seconds: 30);
        client.autoUncompress = true;
        return client;
      };
    }
  }

  final TokenStorage tokens;
  final VoidCallbackAsync? onSessionExpired;

  late final Dio _dio;
  late final Dio _plain;

  Completer<_RefreshOutcome>? _refreshing;

  Dio get raw => _dio;

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    String? baseUrl,
    bool auth = true,
  }) => _request('GET', path, query: query, baseUrl: baseUrl, auth: auth);

  Future<List<int>> getBytes(String path, {bool auth = true}) async {
    try {
      final res = await _dio.get<List<int>>(
        path,
        options: Options(
          responseType: ResponseType.bytes,
          extra: {'auth': auth},
        ),
      );
      final status = res.statusCode ?? 0;
      if (status >= 400) {
        throw ApiException.fromDio(
          DioException.badResponse(
            statusCode: status,
            requestOptions: res.requestOptions,
            response: Response(
              requestOptions: res.requestOptions,
              statusCode: status,
            ),
          ),
        );
      }
      return res.data ?? const <int>[];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<dynamic> post(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    String? baseUrl,
    bool auth = true,
    Map<String, String>? headers,
  }) => _request(
    'POST',
    path,
    body: body,
    query: query,
    baseUrl: baseUrl,
    auth: auth,
    headers: headers,
  );

  Future<dynamic> put(String path, {Object? body, bool auth = true}) =>
      _request('PUT', path, body: body, auth: auth);

  Future<dynamic> patch(String path, {Object? body, bool auth = true}) =>
      _request('PATCH', path, body: body, auth: auth);

  Future<dynamic> delete(String path, {Object? body, bool auth = true}) =>
      _request('DELETE', path, body: body, auth: auth);

  Future<dynamic> getExternal(String url, {Map<String, dynamic>? query}) async {
    try {
      final res = await _plain.get(url, queryParameters: query);
      if (res.statusCode != null && res.statusCode! >= 400) {
        throw ApiException('Maʼlumot topilmadi', statusCode: res.statusCode);
      }
      return res.data;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<dynamic> multipart(
    String path, {
    required FormData form,
    String method = 'POST',
  }) => _request(method, path, body: form, isMultipart: true);

  Future<dynamic> _request(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    String? baseUrl,
    bool auth = true,
    bool isMultipart = false,
    Map<String, String>? headers,
  }) async {
    final target = (baseUrl != null && baseUrl.isNotEmpty)
        ? '$baseUrl$path'
        : path;
    try {
      final res = await _dio.request(
        target,
        data: body,
        queryParameters: query,
        options: Options(
          method: method,
          extra: {'auth': auth},
          contentType: isMultipart ? 'multipart/form-data' : null,
          headers: headers,
        ),
      );
      final status = res.statusCode ?? 0;
      if (status >= 400) {
        throw ApiException.fromDio(
          DioException.badResponse(
            statusCode: status,
            requestOptions: res.requestOptions,
            response: res,
          ),
        );
      }
      return res.data;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Interceptor _authInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) async {
        final needsAuth = options.extra['auth'] != false;
        if (needsAuth) {
          final t = await tokens.readAccess();
          if (t != null && t.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $t';
          }
        }
        handler.next(options);
      },
      onResponse: (res, handler) async {
        final needsAuth = res.requestOptions.extra['auth'] != false;
        final isAuthCall = res.requestOptions.path.contains('/auth/');
        final alreadyRetried = res.requestOptions.extra['__retried'] == true;
        final hadToken = res.requestOptions.headers['Authorization'] != null;
        if (res.statusCode == 401 &&
            needsAuth &&
            hadToken &&
            !isAuthCall &&
            !alreadyRetried) {
          final outcome = await _tryRefresh();
          if (outcome == _RefreshOutcome.refreshed) {
            try {
              res.requestOptions.extra['__retried'] = true;
              final newAccess = await tokens.readAccess();
              if (newAccess != null && newAccess.isNotEmpty) {
                res.requestOptions.headers['Authorization'] =
                    'Bearer $newAccess';
              }
              final retry = await _dio.fetch(res.requestOptions);
              return handler.resolve(retry);
            } catch (_) {}
          } else if (outcome == _RefreshOutcome.rejected) {
            await onSessionExpired?.call();
          }
        }
        handler.next(res);
      },
    );
  }

  Future<_RefreshOutcome> _tryRefresh() {
    if (_refreshing != null) return _refreshing!.future;
    final c = Completer<_RefreshOutcome>();
    _refreshing = c;

    () async {
      try {
        final refresh = await tokens.readRefresh();
        if (refresh == null || refresh.isEmpty) {
          c.complete(_RefreshOutcome.rejected);
          return;
        }
        final res = await _plain.post(
          '${Env.apiBaseUrl}/auth/refresh',
          data: {'refreshToken': refresh},
        );
        final data = res.data;
        // NestJS POST odatda 201 qaytaradi (Swagger'da ham 201) — har qanday
        // 2xx muvaffaqiyat.
        final ok = (res.statusCode ?? 0) >= 200 && (res.statusCode ?? 0) < 300;
        if (ok && data is Map && data['accessToken'] != null) {
          await tokens.save(
            access: data['accessToken'] as String,
            refresh: (data['refreshToken'] ?? refresh) as String,
          );
          c.complete(_RefreshOutcome.refreshed);
        } else if (const {400, 401, 403}.contains(res.statusCode)) {
          // Refresh token haqiqatan rad etildi — sessiya tugadi.
          await tokens.clear();
          c.complete(_RefreshOutcome.rejected);
        } else {
          // 429, 408 va boshqa vaqtinchalik javoblar: sessiya saqlanadi.
          c.complete(_RefreshOutcome.failed);
        }
      } catch (_) {
        c.complete(_RefreshOutcome.failed);
      } finally {
        _refreshing = null;
      }
    }();

    return c.future;
  }

  void _log(String msg) {
    // ignore: avoid_print
    assert(() {
      // ignore: avoid_print
      print('[http] $msg');
      return true;
    }());
  }
}
