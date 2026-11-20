import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/providers.dart';
import '../models/paginated.dart';

/// Spec bo'yicha ochiq (yoki yengil) endpointlar — javob shakli spec'da
/// to'liq tavsiflanmagan, shu sabab `Map` qaytariladi.
class PublicEndpointsRepository {
  PublicEndpointsRepository(this._api);
  final ApiClient _api;

  /// Barcha manbalar bo'yicha global qidiruv (`GET /search/global`).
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

  /// Tavsiya etilgan e'lonlar, ustalar va ishlar (`GET /recommendations`).
  Future<Map<String, dynamic>> recommendations() async =>
      unwrap(await _api.get('/recommendations'));

  /// Ko'chmas mulk statistikasi (`GET /real-estate/stats`).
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

  /// Loyihaning genplan va galereyasi (`GET /b2b/projects/{id}/gallery`).
  Future<Map<String, dynamic>> b2bProjectGallery(int id) async =>
      unwrap(await _api.get('/b2b/projects/$id/gallery', auth: false));
}

final publicEndpointsRepositoryProvider = Provider<PublicEndpointsRepository>(
  (ref) => PublicEndpointsRepository(ref.watch(apiClientProvider)),
);
