import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/models/paginated.dart';
import '../../core/network/api_client.dart';
import '../../core/providers.dart';

class ReelsRepository {
  ReelsRepository(this._api);
  final ApiClient _api;

  Future<Paginated<Map<String, dynamic>>> list({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    final res = await _api.get(
      '/reels',
      query: {'page': page, 'limit': limit, 'status': ?status},
    );
    return Paginated.parse(res, (m) => m);
  }

  Future<Map<String, dynamic>> byId(int id) async {
    final res = await _api.get('/reels/$id');
    return unwrap(res);
  }
}

final reelsRepositoryProvider = Provider<ReelsRepository>(
  (ref) => ReelsRepository(ref.watch(apiClientProvider)),
);
