import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/providers.dart';
import '../models/paginated.dart';

class PublicEndpointsRepository {
  PublicEndpointsRepository(this._api);
  final ApiClient _api;

  Future<Map<String, dynamic>> searchGlobal(
    String q, {
    int page = 1,
    int limit = 20,
  }) async {
    final res = await _api.get(
      '/search/global',
      query: {'q': q, 'page': page, 'limit': limit},
    );
    return unwrap(res);
  }

  Future<Map<String, dynamic>> recommendations() async =>
      unwrap(await _api.get('/recommendations'));

  Future<Map<String, dynamic>> realEstateStats() async =>
      unwrap(await _api.get('/real-estate/stats'));

  Future<Map<String, dynamic>> banner(int id) async =>
      unwrap(await _api.get('/banners/$id', auth: false));

  Future<Map<String, dynamic>> user(int id) async =>
      unwrap(await _api.get('/users/$id'));

  Future<Map<String, dynamic>> location(int id) async =>
      unwrap(await _api.get('/locations/$id', auth: false));

  Future<Map<String, dynamic>> skillType(int id) async =>
      unwrap(await _api.get('/skill-types/$id', auth: false));

  Future<Map<String, dynamic>> skill(int id) async =>
      unwrap(await _api.get('/skills/$id', auth: false));

  Future<Map<String, dynamic>> b2bProjectGallery(int id) async =>
      unwrap(await _api.get('/b2b/projects/$id/gallery', auth: false));
}

final publicEndpointsRepositoryProvider = Provider<PublicEndpointsRepository>(
  (ref) => PublicEndpointsRepository(ref.watch(apiClientProvider)),
);
