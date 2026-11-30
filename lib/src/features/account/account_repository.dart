import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/providers.dart';

class BlockedUser {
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
  const BlockedUser({required this.userId, required this.name, this.phone});
  final int userId;
  final String name;
  final String? phone;
}

class ActiveDevice {
  factory ActiveDevice.fromJson(Map<String, dynamic> j) => ActiveDevice(
    id: int.tryParse('${j['id']}') ?? 0,
    platform: '${j['platform'] ?? ''}'.toUpperCase(),
    createdAt: DateTime.tryParse('${j['createdAt'] ?? ''}')?.toLocal(),
    tokenPreview: j['tokenPreview']?.toString(),
    model: (j['deviceModel'] ?? j['model'])?.toString(),
  );
  const ActiveDevice({
    required this.id,
    required this.platform,
    this.model,
    this.createdAt,
    this.tokenPreview,
  });
  final int id;
  final String platform;
  final DateTime? createdAt;
  final String? tokenPreview;

  /// Server `deviceModel`, masalan Xiaomi 23124RA7EO.
  final String? model;
}

class ActiveBoost {
  factory ActiveBoost.fromJson(Map<String, dynamic> j) => ActiveBoost(
    id: int.tryParse('${j['id']}') ?? 0,
    entityType: '${j['entityType'] ?? ''}',
    entityId: int.tryParse('${j['entityId']}') ?? 0,
    days: int.tryParse('${j['days'] ?? 0}') ?? 0,
    daysLeft: int.tryParse('${j['daysLeft'] ?? 0}') ?? 0,
    expiresAt: DateTime.tryParse('${j['expiresAt'] ?? ''}')?.toLocal(),
    title: (j['title'] as String?)?.trim(),
  );
  const ActiveBoost({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.days,
    required this.daysLeft,
    this.expiresAt,
    this.title,
  });
  final int id;

  final String entityType;
  final int entityId;
  final int days;
  final int daysLeft;
  final DateTime? expiresAt;

  /// E'lon/ish nomi (backend 30.11). Usta, yangilik, reels uchun null.
  final String? title;
}

List<Map<String, dynamic>> _list(dynamic res) {
  final raw = res is List ? res : (res is Map ? res['data'] : null);
  return [
    if (raw is List)
      for (final e in raw.whereType<Map>()) Map<String, dynamic>.from(e),
  ];
}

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

  Future<List<BlockedUser>> blocked() async => (await _getList(
    _api,
    '/users/me/blocked',
  )).map(BlockedUser.fromJson).where((b) => b.userId != 0).toList();

  Future<void> block(int userId) => _api.post('/users/$userId/block');

  Future<void> unblock(int userId) => _api.delete('/users/$userId/block');

  Future<List<ActiveDevice>> devices() async => (await _getList(
    _api,
    '/notifications/devices',
  )).map(ActiveDevice.fromJson).toList();

  Future<void> removeDevice(int id) =>
      _api.delete('/notifications/devices/$id');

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
