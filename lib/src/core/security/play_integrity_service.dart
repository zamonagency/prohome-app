import 'dart:convert';
import 'dart:io' show Platform;

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/env.dart';

class PlayIntegrityService {
  static const _channel = MethodChannel('prohome.uz/play_integrity');

  Future<bool>? _prepareFuture;

  bool get _configured =>
      !kIsWeb && Platform.isAndroid && Env.playIntegrityCloudProjectNumber > 0;

  Future<bool> warmUp() {
    if (!_configured) return Future.value(false);
    return _prepareFuture ??= _channel
        .invokeMethod<bool>('prepare', {
          'cloudProjectNumber': Env.playIntegrityCloudProjectNumber,
        })
        .then((ok) => ok ?? false)
        .catchError((_) => false);
  }

  Future<String?> requestToken(Object requestPayload) async {
    if (!_configured) return null;
    final prepared = await warmUp();
    if (!prepared) return null;
    try {
      final hash = base64Url
          .encode(sha256.convert(utf8.encode(jsonEncode(requestPayload))).bytes)
          .replaceAll('=', '');
      return await _channel
          .invokeMethod<String>('requestToken', {'requestHash': hash})
          .timeout(const Duration(seconds: 8));
    } catch (_) {
      return null;
    }
  }
}

final playIntegrityServiceProvider = Provider<PlayIntegrityService>(
  (ref) => PlayIntegrityService(),
);
