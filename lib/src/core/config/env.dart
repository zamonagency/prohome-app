import 'package:flutter/foundation.dart';

class Env {
  Env._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://api-b2c.prohome.uz',
  );

  static const String b2cApiBaseUrl = String.fromEnvironment(
    'B2C_API_URL',
    defaultValue: 'https://backend.prohome.uz/api/v1',
  );

  static const String mediaBaseUrl = String.fromEnvironment(
    'MEDIA_URL',
    defaultValue: 'https://api-b2c.prohome.uz',
  );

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

  static const String telegramBotUsername = String.fromEnvironment(
    'TELEGRAM_BOT',
  );

  /// Google Identity web client (same one the prohome.uz site uses); the
  /// backend checks ID-token audience against it.
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue:
        '374344345181-n7khqivui2ev8s64scc80f1asrjhgdf8.apps.googleusercontent.com',
  );

  /// iOS OAuth client (`CLIENT_ID` in GoogleService-Info.plist). Empty →
  /// Google login is hidden on iOS: without it (and the matching
  /// REVERSED_CLIENT_ID URL scheme in Info.plist) GoogleSignIn crashes.
  static const String googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
  );

  /// Numeric App Store id (`apps.apple.com/app/id<ID>`). Empty → iOS has no
  /// store page to open (rate / update links are hidden instead of sending
  /// iPhone users to Google Play).
  static const String appStoreId = String.fromEnvironment('APP_STORE_ID');

  static const int playIntegrityCloudProjectNumber = int.fromEnvironment(
    'PLAY_INTEGRITY_CLOUD_PROJECT_NUMBER',
    defaultValue: 759817709897,
  );
}
