import 'dart:async';
import 'dart:math';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../notifications/notifications_repository.dart';

const _deviceIdKey = 'login_device_id';
String? _deviceId;

/// Ilova o'rnatilganda bir marta yaratiladigan barqaror qurilma ID'si.
Future<String?> _stableDeviceId() async {
  if (_deviceId != null) return _deviceId;
  try {
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(_deviceIdKey);
    if (id == null || id.isEmpty) {
      final r = Random.secure();
      id = List.generate(
        16,
        (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
      await prefs.setString(_deviceIdKey, id);
    }
    return _deviceId = id;
  } catch (_) {
    return null;
  }
}

Future<String?> _fcmToken() async {
  try {
    // ignore: deprecated_member_use
    return await FirebaseMessaging.instance.getToken().timeout(
      const Duration(seconds: 3),
    );
  } catch (_) {
    // Firebase tayyor emas, iOS'da APNs token hali yo'q yoki vaqt tugadi.
    return null;
  }
}

/// Kirish/ro'yxatdan o'tish so'rovlariga qo'shiladigan qurilma maydonlari:
/// server qurilmani sessiya bilan birga ro'yxatga oladi va push tokenni
/// darhol saqlaydi. Har biri ixtiyoriy — olinmasa yuborilmaydi.
Future<Map<String, Object>> loginDeviceFields() async {
  final (id, name, token) = await (
    _stableDeviceId(),
    deviceModel(),
    _fcmToken(),
  ).wait;
  return {
    'deviceId': ?id,
    if (name != null && name.isNotEmpty) 'deviceName': name,
    if (token != null && token.isNotEmpty) 'fcmToken': token,
  };
}
