import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/models/paginated.dart';
import '../../core/network/api_client.dart';
import '../../core/providers.dart';
import '../../core/utils/formatters.dart';
import '../auth/auth_controller.dart';

class AppNotification {
  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
    id: asInt(j['id']) ?? 0,
    title: cleanServerText(asString(j['title'], asString(j['heading']))),
    body: cleanServerText(
      asString(j['body'], asString(j['message'], asString(j['content']))),
    ),
    category: j['category']?.toString(),
    isRead: asBool(j['isRead'] ?? j['read']),
    createdAt: j['createdAt']?.toString(),
    data: j['data'] is Map ? Map<String, dynamic>.from(j['data']) : const {},
  );
  const AppNotification({
    required this.id,
    this.title = '',
    this.body = '',
    this.category,
    this.isRead = false,
    this.createdAt,
    this.data = const {},
  });
  final int id;
  final String title;
  final String body;
  final String? category;
  final bool isRead;
  final String? createdAt;
  final Map<String, dynamic> data;

  String? get entityType => data['entityType']?.toString();
  int? get entityId => asInt(data['entityId']);
}

class NotificationsRepository {
  NotificationsRepository(this._api);
  final ApiClient _api;

  Future<Paginated<AppNotification>> list({
    int page = 1,
    int limit = 20,
    bool? isRead,
  }) async {
    final res = await _api.get(
      '/notifications',
      query: {'page': page, 'limit': limit, 'isRead': ?isRead},
    );
    return Paginated.parse(res, AppNotification.fromJson);
  }

  Future<int> unreadCount() async {
    try {
      final res = await _api.get('/notifications/unread-count');
      if (res is int) return res;
      if (res is Map) {
        return asInt(res['count'] ?? res['unread'] ?? res['data']) ?? 0;
      }
      return int.tryParse('$res') ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<void> markRead(int id) async {
    try {
      await _api.patch('/notifications/$id/read');
    } catch (_) {}
  }

  Future<void> delete(int id) async {
    await _api.delete('/notifications/$id');
  }

  Future<void> markAllRead() async {
    try {
      await _api.patch('/notifications/read-all');
    } catch (_) {}
  }

  Future<void> registerDeviceToken(String token, String platform) async {
    final model = await deviceModel();
    await _api.post(
      '/notifications/device-token',
      body: {'token': token, 'platform': platform, 'deviceModel': ?model},
    );
  }

  /// FID-based registration (firebase_messaging ≥17 `register()`).
  Future<void> registerInstallation(String fid, String platform) async {
    await _api.post(
      '/notifications/installations',
      body: {'fid': fid, 'platform': platform},
    );
  }

  Future<void> deleteDeviceToken(String token) async {
    await _api.delete('/notifications/device-token', body: {'token': token});
  }
}

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepository(ref.watch(apiClientProvider)),
);

final unreadCountProvider = FutureProvider<int>((ref) async {
  // Mehmon uchun so'rov yuborilmaydi — server baribir 401 qaytaradi.
  if (!ref.watch(isAuthenticatedProvider)) return 0;
  final auth = ref.watch(apiClientProvider);
  try {
    return await NotificationsRepository(auth).unreadCount();
  } catch (_) {
    return 0;
  }
});

const _deviceChannel = MethodChannel('uz.prohome/device');
String? _cachedModel;

/// "Xiaomi 23124RA7EO" kabi qurilma modeli (Android). Boshqa platformada
/// yoki xato bo'lsa `null` — server maydoni ixtiyoriy.
Future<String?> deviceModel() async {
  if (_cachedModel != null) return _cachedModel;
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
  try {
    final m = await _deviceChannel.invokeMethod<String>('model');
    if (m != null && m.trim().isNotEmpty) {
      _cachedModel = m.trim().length > 100
          ? m.trim().substring(0, 100)
          : m.trim();
    }
  } catch (_) {}
  return _cachedModel;
}
