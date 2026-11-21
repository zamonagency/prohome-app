import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/providers.dart';

/// Bloklangan foydalanuvchi (`GET /users/me/blocked`).
class BlockedUser {
  const BlockedUser({required this.userId, required this.name, this.phone});
  final int userId;
  final String name;
  final String? phone;

  factory BlockedUser.fromJson(Map<String, dynamic> j) {
    final b = j['blocked'] is Map ? Map<String, dynamic>.from(j['blocked']) : j;
    final name = [
      b['firstName'],
      b['lastName'],
    ].where((e) => e != null && '$e'.trim().isNotEmpty).join(' ');
    return BlockedUser(
      userId: int.tryParse('${b['id']}') ?? 0,
      name: name.isNotEmpty ? name : (b['phone']?.toString() ?? '#${b['id']}'),
      phone: b['phone']?.toString(),
    );
  }
}

/// Akkauntga ulangan qurilma (`GET /notifications/devices`).
class ActiveDevice {
  const ActiveDevice({
    required this.id,
    required this.platform,
    this.createdAt,
    this.tokenPreview,
  });
  final int id;
  final String platform;
  final DateTime? createdAt;
  final String? tokenPreview;

  factory ActiveDevice.fromJson(Map<String, dynamic> j) => ActiveDevice(
    id: int.tryParse('${j['id']}') ?? 0,
    platform: '${j['platform'] ?? ''}'.toUpperCase(),
    createdAt: DateTime.tryParse('${j['createdAt'] ?? ''}')?.toLocal(),
    tokenPreview: j['tokenPreview']?.toString(),
  );
}

/// Faol boost (`GET /wallet/my-boosts`) — muddati tugaganlari kelmaydi.
class ActiveBoost {
  const ActiveBoost({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.days,
    required this.daysLeft,
    this.expiresAt,
  });
  final int id;

  /// REAL_ESTATE | JOB | MASTER | NEWS | REELS
  final String entityType;
  final int entityId;
  final int days;
  final int daysLeft;
  final DateTime? expiresAt;

  factory ActiveBoost.fromJson(Map<String, dynamic> j) => ActiveBoost(
    id: int.tryParse('${j['id']}') ?? 0,
    entityType: '${j['entityType'] ?? ''}',
    entityId: int.tryParse('${j['entityId']}') ?? 0,
    days: int.tryParse('${j['days'] ?? 0}') ?? 0,
    daysLeft: int.tryParse('${j['daysLeft'] ?? 0}') ?? 0,
    expiresAt: DateTime.tryParse('${j['expiresAt'] ?? ''}')?.toLocal(),
  );
}

List<Map<String, dynamic>> _list(dynamic res) {
  final raw = res is List ? res : (res is Map ? res['data'] : null);
  return [
    if (raw is List)
      for (final e in raw.whereType<Map>()) Map<String, dynamic>.from(e),
  ];
}

/// Backend hali yangilanmagan bo'lsa (404) — bo'sh ro'yxat, xato emas.
Future<List<Map<String, dynamic>>> _getList(ApiClient api, String path) async {
  try {
    return _list(await api.get(path));
  } on ApiException catch (e) {
    if (e.statusCode == 404) return const [];
    rethrow;
  }
}

class AccountRepository {
  AccountRepository(this._api);
  final ApiClient _api;

  // ── Bloklash (4/8-band) ──
  Future<List<BlockedUser>> blocked() async => (await _getList(
    _api,
    '/users/me/blocked',
  )).map(BlockedUser.fromJson).where((b) => b.userId != 0).toList();

  /// Ikki tomonlama: bloklangandan keyin ikkala tomon ham chat ocha olmaydi.
  Future<void> block(int userId) => _api.post('/users/$userId/block');

  Future<void> unblock(int userId) => _api.delete('/users/$userId/block');

  // ── Qurilmalar (12-band) ──
  Future<List<ActiveDevice>> devices() async => (await _getList(
    _api,
    '/notifications/devices',
  )).map(ActiveDevice.fromJson).toList();

  // ── Boost'lar (1-band) ──
  Future<List<ActiveBoost>> myBoosts() async => (await _getList(
    _api,
    '/wallet/my-boosts',
  )).map(ActiveBoost.fromJson).toList();
}

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => AccountRepository(ref.watch(apiClientProvider)),
);

final blockedUsersProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(accountRepositoryProvider).blocked(),
);

final activeDevicesProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(accountRepositoryProvider).devices(),
);

final myBoostsProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(accountRepositoryProvider).myBoosts(),
);
