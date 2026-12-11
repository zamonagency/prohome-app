import 'dart:async';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Foydalanuvchi Apple oynasini yopdi.
class AppleSignInCancelled implements Exception {}

/// Apple bergan ma'lumot: `POST /auth/apple` ga shu yuboriladi.
///
/// Apple ism va emailni faqat BIRINCHI kirishda beradi — backend ularni
/// shu so'rovda saqlab qolishi kerak, keyingi kirishlarda ular `null`.
class AppleCredential {
  const AppleCredential({
    required this.identityToken,
    required this.authorizationCode,
    this.firstName,
    this.lastName,
    this.email,
  });

  final String identityToken;
  final String authorizationCode;
  final String? firstName;
  final String? lastName;
  final String? email;

  Map<String, dynamic> toJson() => {
    'identityToken': identityToken,
    'authorizationCode': authorizationCode,
    if (firstName?.isNotEmpty ?? false) 'firstName': firstName,
    if (lastName?.isNotEmpty ?? false) 'lastName': lastName,
    if (email?.isNotEmpty ?? false) 'email': email,
  };
}

class AppleAuthService {
  Future<AppleCredential> signIn() async {
    try {
      final c = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.fullName,
          AppleIDAuthorizationScopes.email,
        ],
      );
      final token = c.identityToken;
      if (token == null || token.isEmpty) {
        throw StateError('Apple returned no identity token');
      }
      return AppleCredential(
        identityToken: token,
        authorizationCode: c.authorizationCode,
        firstName: c.givenName,
        lastName: c.familyName,
        email: c.email,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        throw AppleSignInCancelled();
      }
      rethrow;
    }
  }
}

final appleAuthServiceProvider = Provider<AppleAuthService>(
  (_) => AppleAuthService(),
);

/// Apple login tugmasi faqat iOS'da va Remote Config `apple_login_enabled`
/// aniq `true` bo'lganda ko'rinadi.
///
/// Standart holat — O'CHIQ: backend `POST /auth/apple` endpointi hali yo'q
/// (2026-12-06 da 404). Endpoint tayyor bo'lgach Firebase konsolida
/// `apple_login_enabled = true` qilinadi — ilovani qayta chiqarish shart emas.
final appleLoginEnabledProvider = FutureProvider<bool>((ref) async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return false;
  try {
    if (!await SignInWithApple.isAvailable()) return false;
    final rc = FirebaseRemoteConfig.instance;
    try {
      await rc.fetchAndActivate().timeout(const Duration(seconds: 6));
    } catch (_) {
      // Tarmoq sekin — oxirgi faollashtirilgan qiymat ishlatiladi.
    }
    return rc.getBool('apple_login_enabled');
  } catch (_) {
    return false;
  }
});
