import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/models/paginated.dart';
import '../../core/network/api_client.dart';
import '../../core/providers.dart';
import 'newbuild_model.dart';

class NewBuildRepository {
  NewBuildRepository(this._api);
  final ApiClient _api;

  // backend.prohome.uz endi `X-B2C-KEY` talab qiladi (kalit ilovaga
  // qo'yilmaydi) — asosiy backenddagi `/b2b/*` proxy orqali olamiz, u
  // yashirilgan kompaniyalarni ham filtrlab beradi.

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
    return Paginated.parse(res, B2CRoom.fromJson);
  }

  Future<B2CRoom> roomDetail({int? id, int? roomNumber}) async {
    final res = await _api.get(
      '/b2b/room-detail',
      auth: false,
      query: {
        'id': ?id,
        'roomNumber': ?roomNumber,
      },
    );
    return B2CRoom.fromJson(unwrap(res));
  }
}

final newBuildRepositoryProvider = Provider<NewBuildRepository>(
  (ref) => NewBuildRepository(ref.watch(apiClientProvider)),
);

final b2cProjectsProvider = FutureProvider<List<B2CProject>>(
  (ref) => ref.watch(newBuildRepositoryProvider).projects(),
);

final b2cRoomDetailProvider = FutureProvider.family<B2CRoom, int>(
  (ref, id) => ref.watch(newBuildRepositoryProvider).roomDetail(id: id),
);
