import 'dart:async';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/config/env.dart';

/// Thrown when the user closes the Google account picker.
class GoogleSignInCancelled implements Exception {}

/// Thin wrapper over `google_sign_in` that yields the ID token
/// `POST /auth/google` expects.
class GoogleAuthService {
  Future<void>? _init;

  Future<void> _ensureInit() => _init ??= GoogleSignIn.instance.initialize(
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

/// Remote Config `google_login_enabled` (default off). The button stays hidden
/// until the Android OAuth client is registered in Google Cloud, so it can be
/// switched on without a new release.
final googleLoginEnabledProvider = FutureProvider<bool>((ref) async {
  if (kIsWeb) return false;
  try {
    final rc = FirebaseRemoteConfig.instance;
    await rc.fetchAndActivate().timeout(const Duration(seconds: 6));
    return rc.getBool('google_login_enabled') &&
        GoogleSignIn.instance.supportsAuthenticate();
  } catch (_) {
    try {
      return FirebaseRemoteConfig.instance.getBool('google_login_enabled');
    } catch (_) {
      return false;
    }
  }
});
