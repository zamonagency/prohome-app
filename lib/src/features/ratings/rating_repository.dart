import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/models/paginated.dart';
import '../../core/network/api_client.dart';
import '../../core/providers.dart';
import '../masters/master_model.dart';

/// Foydalanuvchining o'z reytinglari (`/ratings/me`, `/ratings/{id}`).
class RatingRepository {
  RatingRepository(this._api);
  final ApiClient _api;

  Future<Paginated<MasterRating>> mine({int page = 1, int limit = 20}) async {
    final res = await _api.get(
      '/ratings/me',
      query: {'page': page, 'limit': limit},
    );
    return Paginated.parse(res, MasterRating.fromJson);
  }

  /// "Mening sharhlarim" sahifasi uchun — usta ma'lumoti bilan to'liq javob.
  Future<List<Map<String, dynamic>>> mineRaw({int limit = 100}) async {
    final res = await _api.get(
      '/ratings/me',
      query: {'page': 1, 'limit': limit},
    );
    final raw = res is List ? res : (res is Map ? res['data'] : null);
    return [
      if (raw is List)
        for (final e in raw.whereType<Map>()) Map<String, dynamic>.from(e),
    ];
  }

  Future<void> update(int id, {int? rating, String? comment}) async {
    final body = <String, dynamic>{'rating': ?rating, 'comment': ?comment};
    if (body.isEmpty) return;
    await _api.patch('/ratings/$id', body: body);
  }

  Future<void> delete(int id) async {
    await _api.delete('/ratings/$id');
  }
}

final ratingRepositoryProvider = Provider<RatingRepository>(
  (ref) => RatingRepository(ref.watch(apiClientProvider)),
);
