import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/models/paginated.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/providers.dart';
import '../auth/auth_controller.dart';
import 'newbuild_model.dart';

class NewBuildRepository {
  NewBuildRepository(this._api);
  final ApiClient _api;

  /// Ro'yxatda ko'rilgan xonadonlar. `room-detail` ba'zi maydonlarni
  /// (maydon, qavat, kompaniya…) qaytarmay qo'ygan (26.11), shuning uchun
  /// bo'sh joylar shu yerdan to'ldiriladi.
  final _seen = <int, B2CRoom>{};

  Future<List<B2CProject>> projects() async {
    final res = await _api.get('/b2b/projects', auth: false);
    final list = res is Map ? res['data'] : res;
    return (list is List ? list : const [])
        .whereType<Map>()
        .map((e) => B2CProject.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<Paginated<B2CRoom>> rooms({
    int page = 1,
    int limit = 20,
    int? projectId,
    String? search,
    String? status,
    num? minPrice,
    num? maxPrice,
  }) async {
    final res = await _api.get(
      '/b2b/rooms',
      auth: false,
      query: {
        'page': page,
        'limit': limit,
        'projectId': ?projectId,
        if (search?.isNotEmpty ?? false) 'search': search,
        'status': ?status,
        'minPrice': ?minPrice,
        'maxPrice': ?maxPrice,
      },
    );
    final result = Paginated.parse(res, B2CRoom.fromJson);
    for (final r in result.items) {
      // Ro'yxat elementida `projectId` yo'q — so'rovdagisini eslab qolamiz.
      _seen[r.id] = projectId == null
          ? r
          : r.filledFrom(B2CRoom(id: r.id, type: r.type, projectId: projectId));
    }
    return result;
  }

  Future<B2CRoom> roomDetail({int? id, int? roomNumber}) async {
    final res = await _api.get(
      '/b2b/room-detail',
      auth: false,
      query: {'id': ?id, 'roomNumber': ?roomNumber},
    );
    final room = B2CRoom.fromJson(unwrap(res));
    // Topilmagan xonadonga server 404 o'rniga `200 {"data": null}` ham
    // qaytaradi — bo'sh sahifa emas, "topilmadi" ko'rinsin.
    if (room.id == 0) {
      throw ApiException('Xonadon topilmadi', statusCode: 404);
    }
    return room.filledFrom(_seen[room.id]);
  }
}

/// Yangi bino yoki xonadon ko'rilganini hisob tarixiga yozadi.
/// Endpoint faqat kirgan foydalanuvchi uchun — mehmonda so'rov yuborilmaydi.
Future<void> recordB2bView(Ref ref, String entity, int id) async {
  if (!ref.read(isAuthenticatedProvider)) return;
  try {
    await ref.read(apiClientProvider).put('/b2b/me/view-history/$entity/$id');
  } catch (_) {}
}

/// Loyiha ochilganda sahifadan chaqiriladi (xonadonniki — detail provider'da).
final recordProjectViewProvider = Provider<void Function(int id)>(
  (ref) =>
      (id) => unawaited(recordB2bView(ref, 'PROJECT', id)),
);

final newBuildRepositoryProvider = Provider<NewBuildRepository>(
  (ref) => NewBuildRepository(ref.watch(apiClientProvider)),
);

final b2cProjectsProvider = FutureProvider<List<B2CProject>>(
  (ref) => ref.watch(newBuildRepositoryProvider).projects(),
);

final b2cRoomDetailProvider = FutureProvider.family<B2CRoom, int>((
  ref,
  id,
) async {
  final room = await ref.watch(newBuildRepositoryProvider).roomDetail(id: id);
  unawaited(recordB2bView(ref, 'ROOM', id));
  return room;
});

/// Shu loyihadagi boshqa xonadonlar (xonadon sahifasi pastida).
final projectRoomsProvider = FutureProvider.autoDispose
    .family<List<B2CRoom>, int>((ref, projectId) async {
      final page = await ref
          .watch(newBuildRepositoryProvider)
          // Faqat sotuvdagilar — "Band" xonadonlar xaridorga foydasiz.
          .rooms(projectId: projectId, status: 'EMPTY', limit: 10);
      return page.items;
    });
