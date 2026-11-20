import 'dart:convert';
import 'dart:io' show Platform;

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/env.dart';

/// Play Integrity API (Standard request) — "bu so'rovni haqiqatan ham
/// Play'dan o'rnatilgan, o'zgartirilmagan ProHome ilovasi, asl Android
/// qurilmadan yuboryaptimi?" degan savolga backend javob topishi uchun.
///
/// Faqat so'rov QILISH shu yerda — tasdiqlash (token ichini ochish,
/// verdiktlarni tekshirish) backend tomonda bo'lishi SHART, chunki token
/// faqat Google'ning o'z serverida ochiladi. Shu sabab bu klass hech
/// qachon "ishonchli/ishonchsiz" degan xulosa chiqarmaydi — faqat xom
/// tokenni oladi, chaqiruvchi uni backend'ga yuboradi.
///
/// Har doim best-effort: `Env.playIntegrityCloudProjectNumber` hali
/// sozlanmagan bo'lsa, Play Store orqali o'rnatilmagan bo'lsa (sideload/
/// emulyator) yoki har qanday boshqa sababdan xato chiqsa — `null`
/// qaytaradi. Chaqiruvchi funksiya bu sabab HECH QACHON bloklanmasligi
/// yoki foydalanuvchiga xato ko'rsatmasligi kerak.
class PlayIntegrityService {
  static const _channel = MethodChannel('prohome.uz/play_integrity');

  Future<bool>? _prepareFuture;

  bool get _configured =>
      !kIsWeb && Platform.isAndroid && Env.playIntegrityCloudProjectNumber > 0;

  /// Ilova ishga tushganda bir marta chaqiriladi (fon rejimida; bir necha
  /// soniya davom etishi mumkin, shuning uchun natijasini kutish shart
  /// emas). Google cheklovi: bir qurilmada daqiqasiga ko'pi bilan 5 marta —
  /// shu sabab natija keshlanadi, qayta-qayta chaqirilsa ham bitta so'rov
  /// yuboriladi.
  Future<bool> warmUp() {
    if (!_configured) return Future.value(false);
    return _prepareFuture ??= _channel
        .invokeMethod<bool>('prepare', {
          'cloudProjectNumber': Env.playIntegrityCloudProjectNumber,
        })
        .then((ok) => ok ?? false)
        .catchError((_) => false);
  }

  /// Sezgir amal (masalan hamyon balansiga ta'sir qiluvchi so'rov) oldidan
  /// chaqiriladi. [requestPayload] — so'rovning asosiy maydonlari (JSON
  /// bilan serializatsiya qilinadigan xarita/ro'yxat); token shu
  /// ma'lumotning SHA-256 xeshiga bog'lanadi, shunda backend qaytgan
  /// tokenni aynan shu so'rov uchun ekanini tekshira oladi (replay himoyasi).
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
