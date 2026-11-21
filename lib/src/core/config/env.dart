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
    defaultValue: '',
  );

  static const int playIntegrityCloudProjectNumber = int.fromEnvironment(
    'PLAY_INTEGRITY_CLOUD_PROJECT_NUMBER',
    defaultValue: 759817709897,
  );
}
