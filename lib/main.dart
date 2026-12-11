import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/app/app.dart';
import 'src/app/settings_controller.dart';
import 'src/core/network/api_exception.dart';
import 'src/features/app_icon/app_icon.dart';
import 'src/features/notifications/push_notifications_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  var firebaseReady = false;
  try {
    await Firebase.initializeApp();
    firebaseReady = true;
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  } catch (_) {}

  if (firebaseReady && !kDebugMode) {
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  AppIconService.instance.start();

  runApp(
    ProviderScope(
      retry: providerRetry,
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: const ProHomeApp(),
    ),
  );
}

/// Riverpod 3 xato bergan provider'ni o'zi qayta urinadi (10 martagacha) —
/// bu paytda ekranda cheksiz yuklanish turadi. 4xx (masalan o'chirilgan
/// e'lon — 404) qayta urinishdan foyda yo'q: darhol xato ko'rsatiladi.
/// Tarmoq/server xatolari uchun ko'pi bilan 2 marta qisqa urinish.
Duration? providerRetry(int retryCount, Object error) {
  if (error is ApiException) {
    final code = error.statusCode ?? 0;
    if (code >= 400 && code < 500 && code != 408 && code != 429) return null;
  }
  if (retryCount >= 2) return null;
  return Duration(milliseconds: 500 * (retryCount + 1));
}
