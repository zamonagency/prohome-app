import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/models/paginated.dart';
import '../../core/network/api_client.dart';
import '../../core/providers.dart';
import 'news_model.dart';

class NewsRepository {
  NewsRepository(this._api);
  final ApiClient _api;

  Future<Paginated<NewsPost>> list({
    int page = 1,
    int limit = 20,
    int? categoryId,
    String? search,
  }) async {
    final res = await _api.get(
      '/news',
      query: {
        'page': page,
        'limit': limit,
        'status': 'PUBLISHED',
        'categoryId': ?categoryId,
        if (search?.isNotEmpty ?? false) 'search': search,
      },
    );
    return Paginated.parse(res, NewsPost.fromJson);
  }

  /// Egasi yoki admin o'chira oladi; boshqasi — 403.
  Future<void> delete(int id) async {
    await _api.delete('/news/$id');
  }

  Future<NewsPost> byId(int id) async {
    final res = await _api.get('/news/$id');
    return NewsPost.fromJson(unwrap(res));
  }

  Future<List<NewsCategory>> categories() async {
    try {
      final res = await _api.get('/news/categories');
      final list = res is List ? res : (res is Map ? res['data'] : null);
      return (list is List ? list : const [])
          .whereType<Map>()
          .map((e) => NewsCategory.fromJson(Map<String, dynamic>.from(e)))
          // Server "Hammasi" kategoriyasini birinchi qaytaradi — ilovada
          // o'zimizning "Hammasi" chipi (filtrsiz) bor, ikki marta chiqmasin.
          .where((c) => c.name.trim().toLowerCase() != 'hammasi')
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Yangilikni slug bo'yicha olish (`GET /news/slug/{slug}`).
  Future<NewsPost> bySlug(String slug) async {
    final res = await _api.get('/news/slug/$slug');
    return NewsPost.fromJson(unwrap(res));
  }
}

final newsRepositoryProvider = Provider<NewsRepository>(
  (ref) => NewsRepository(ref.watch(apiClientProvider)),
);

final newsDetailProvider = FutureProvider.family<NewsPost, int>(
  (ref, id) => ref.watch(newsRepositoryProvider).byId(id),
);

final newsCategoriesProvider = FutureProvider<List<NewsCategory>>(
  (ref) => ref.watch(newsRepositoryProvider).categories(),
);
