import 'dart:async';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/config/env.dart';

bool get _isIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

/// Thrown when the user closes the Google account picker.
class GoogleSignInCancelled implements Exception {}

/// Thin wrapper over `google_sign_in` that yields the ID token
/// `POST /auth/google` expects.
class GoogleAuthService {
  Future<void>? _init;

  Future<void> _ensureInit() => _init ??= GoogleSignIn.instance.initialize(
    clientId: _isIOS ? Env.googleIosClientId : null,
    serverClientId: Env.googleServerClientId,
  );

  Future<String> idToken() async {
    await _ensureInit();
    // Always show the account picker instead of silently reusing the last
    // account, so switching Google accounts is possible.
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
    try {
      final account = await GoogleSignIn.instance.authenticate();
      final token = account.authentication.idToken;
      if (token == null || token.isEmpty) {
        throw StateError('Google returned no ID token');
      }
      return token;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        throw GoogleSignInCancelled();
      }
      rethrow;
    }
  }
}

final googleAuthServiceProvider = Provider<GoogleAuthService>(
  (_) => GoogleAuthService(),
);

/// Remote Config `google_login_enabled` — Google login o'chirish kaliti.
///
/// Google login ishlaydi (30.11 da tekshirilgan), shuning uchun standart
/// holat — yoqilgan. Tugma faqat serverdan aniq `false` kelsa yashiriladi;
/// tarmoq sekin yoki Remote Config yuklanmagan bo'lsa ham ko'rinadi.
final googleLoginEnabledProvider = FutureProvider<bool>((ref) async {
  if (kIsWeb) return false;
  // iOS: client id / URL scheme sozlanmagan bo'lsa GoogleSignIn crash beradi.
  if (_isIOS && Env.googleIosClientId.isEmpty) return false;
  if (!GoogleSignIn.instance.supportsAuthenticate()) return false;
  final rc = FirebaseRemoteConfig.instance;
  // Oxirgi faollashtirilgan qiymat darhol ishlatiladi — tugma tarmoqni
  // kutib kechikib "sakrab" chiqmasin. Yangi qiymat fonda olinadi.
  unawaited(
    rc
        .fetchAndActivate()
        .timeout(const Duration(seconds: 6))
        .then((_) {}, onError: (_) {}),
  );
  try {
    final v = rc.getValue('google_login_enabled');
    if (v.source == ValueSource.valueStatic) return true;
    return v.asBool();
  } catch (_) {
    return true;
  }
});
