import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';

import '../config/env.dart';
import '../storage/token_storage.dart';
import 'api_exception.dart';

typedef VoidCallbackAsync = FutureOr<void> Function();

/// Refresh natijasi. [failed] — tarmoq/server xatosi: sessiya tugagan emas,
/// shuning uchun foydalanuvchi chiqarib yuborilmaydi. [rejected] — refresh
/// token rad etildi, sessiya haqiqatan tugagan.
enum _RefreshOutcome { refreshed, rejected, failed }

/// Butun ilova uchun yagona HTTP client.
///
/// - `Authorization: Bearer <access>` sarlavhasini avtomatik qo'shadi;
/// - 401 bo'lsa `/auth/refresh` orqali tokenni yangilaydi va so'rovni takrorlaydi;
/// - refresh ham muvaffaqiyatsiz bo'lsa [onSessionExpired] chaqiriladi.
class ApiClient {
  ApiClient({required this.tokens, this.onSessionExpired}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: Env.apiBaseUrl,
        connectTimeout: Env.connectTimeout,
        receiveTimeout: Env.receiveTimeout,
        headers: {'Accept': 'application/json'},
        // 4xx larni ham javob sifatida qabul qilamiz — o'zimiz ishlaymiz.
        validateStatus: (s) => s != null && s < 500,
      ),
    );
    _dio.interceptors.add(_authInterceptor());
    if (Env.enableHttpLogs) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: false,
          logPrint: (o) => _log(o.toString()),
        ),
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

  /// `ApiClient` (demak — shu `Dio`) butun ilova umri davomida BITTA marta
  /// yaratiladi (`apiClientProvider` — Riverpod `Provider`, avtomatik
  /// dispose qilinmaydi), shuning uchun har so'rov uchun yangi HTTP
  /// ulanish OCHILMAYDI. Bu yerda esa ostidagi `HttpClient`ni ham
  /// tarmoq bo'yicha bir nechta parallel ulanishni saqlab turadigan,
  /// bo'sh turgan ulanishni uzoqroq ochiq qoldiradigan qilib sozlaymiz —
  /// keyingi so'rov TCP/TLS handshake'ni qaytadan qilmasdan, mavjud
  /// ulanishni qayta ishlatadi (keep-alive).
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

  // ── Public helpers ────────────────────────────────────────────────────────

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    String? baseUrl,
    bool auth = true,
  }) => _request('GET', path, query: query, baseUrl: baseUrl, auth: auth);

  /// Ikkilik fayl (rasm/hujjat) yuklab olish — chat va support fayllari uchun.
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

  Future<dynamic> patch(String path, {Object? body, bool auth = true}) =>
      _request('PATCH', path, body: body, auth: auth);

  Future<dynamic> delete(String path, {Object? body, bool auth = true}) =>
      _request('DELETE', path, body: body, auth: auth);

  /// Ixtiyoriy tashqi JSON (masalan, OLX feed yoki Wenny).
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
  }) => _request(method, path, body: form, auth: true, isMultipart: true);

  // ── Internals ─────────────────────────────────────────────────────────────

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
    // Dio `Options` da `baseUrl` yo'q — boshqa host kerak bo'lsa to'liq URL beramiz.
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
        // Token umuman yuborilmagan bo'lsa (mehmon) — bu "sessiya tugadi"
        // emas. Aks holda logout → DELETE device-token → 401 → logout ...
        // cheksiz sikl bo'lardi.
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
            } catch (_) {
              /* fallthrough */
            }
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
        if (res.statusCode == 200 &&
            data is Map &&
            data['accessToken'] != null) {
          await tokens.save(
            access: data['accessToken'] as String,
            refresh: (data['refreshToken'] ?? refresh) as String,
          );
          c.complete(_RefreshOutcome.refreshed);
        } else {
          // Server refresh tokenni rad etdi — sessiya tugagan.
          await tokens.clear();
          c.complete(_RefreshOutcome.rejected);
        }
      } catch (_) {
        // Tarmoq/timeout/5xx: tokenlarni o'chirmaymiz, keyingi urinishda qayta sinaymiz.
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
