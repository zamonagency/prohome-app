import 'package:flutter/foundation.dart';

/// Muhit sozlamalari. `--dart-define` orqali qayta yozish mumkin:
///   flutter run --dart-define=API_URL=https://api-b2c.prohome.uz
class Env {
  Env._();

  /// Asosiy B2C backend (auth, real-estates, masters, jobs, chat, ...).
  static const String apiBaseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://api-b2c.prohome.uz',
  );

  /// "Advanced" B2C API (valyuta kursi). Yangi binolar endi asosiy
  /// backenddagi `/b2b/*` proxy orqali olinadi.
  static const String b2cApiBaseUrl = String.fromEnvironment(
    'B2C_API_URL',
    defaultValue: 'https://backend.prohome.uz/api/v1',
  );

  /// Media (rasm/video) uchun asos. Ko'pincha [apiBaseUrl] bilan bir xil.
  static const String mediaBaseUrl = String.fromEnvironment(
    'MEDIA_URL',
    defaultValue: 'https://api-b2c.prohome.uz',
  );

  /// Veb-sayt (ulashish uchun ochiq havolalar shu yerga qurib beriladi —
  /// masalan `$webBaseUrl/real-estates/91`). Android/iOS tomonda App Links /
  /// Universal Links sozlansa, xuddi shu havola ilovani to'g'ridan-to'g'ri
  /// ochadi; sozlanmagan bo'lsa — brauzerda saytning o'zi ochiladi.
  static const String webBaseUrl = String.fromEnvironment(
    'WEB_URL',
    defaultValue: 'https://prohome.uz',
  );

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);

  static const bool enableHttpLogs = bool.fromEnvironment(
    'HTTP_LOGS',
    defaultValue: !kReleaseMode,
  );

  /// Telegram orqali tezkor kirish uchun bot username (`@` siz), masalan
  /// `ProHomeBot`. Bo'sh bo'lsa, "botni ochish" tugmasi ko'rsatilmaydi —
  /// foydalanuvchi kodni qo'lda kiritishi mumkin bo'lib qoladi.
  static const String telegramBotUsername = String.fromEnvironment(
    'TELEGRAM_BOT',
    defaultValue: '',
  );

  /// `vocal-byte-502720-e7` Google Cloud loyihasining raqami (Play Console
  /// → "App integrity" → Play Integrity API bilan bog'lash uchun). 0 bo'lsa
  /// — Play Integrity so'raluvi butunlay o'tkazib yuboriladi.
  /// DIQQAT: bu loyihada hali "Play Integrity API" yoqilmagan va Play
  /// Console'da ulanishi tasdiqlanmagan — shu ikkisi bajarilmaguncha
  /// `warmUp()`/`requestToken()` baribir `null`/muvaffaqiyatsiz qaytaradi
  /// (AUDIT.md'dagi "Play Integrity API" bo'limiga qarang).
  static const int playIntegrityCloudProjectNumber = int.fromEnvironment(
    'PLAY_INTEGRITY_CLOUD_PROJECT_NUMBER',
    defaultValue: 759817709897,
  );
}
