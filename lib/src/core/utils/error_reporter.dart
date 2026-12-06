import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../network/api_exception.dart';

/// Ilovani to'xtatmaydigan ("best-effort") xatolarni yutib yubormasdan
/// qayd etadi: debug'da konsolga, release'da Crashlytics'ga non-fatal sifatida.
///
/// Tarmoq uzilishi va 4xx kabi kutilgan server javoblari Crashlytics'ga
/// yuborilmaydi — ular shovqin bo'ladi, xato emas.
void reportError(Object error, StackTrace stack, String reason) {
  if (kDebugMode) {
    debugPrint('[error] $reason: $error');
    return;
  }
  if (error is ApiException) {
    final code = error.statusCode ?? 0;
    if (code == 0 || code < 500) return;
  }
  try {
    if (Firebase.apps.isEmpty) return;
    FirebaseCrashlytics.instance.recordError(error, stack, reason: reason);
  } catch (_) {
    // Hisobot yuborishning o'zi xato bersa — ilova ishlashda davom etadi.
  }
}
