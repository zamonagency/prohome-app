import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/models/paginated.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/providers.dart';
import 'company_model.dart';

class CompanyRepository {
  CompanyRepository(this._api);
  final ApiClient _api;

  Future<Paginated<Company>> list({
    int page = 1,
    int limit = 20,
    String? search,
  }) async {
    final res = await _api.get(
      '/companies',
      query: {
        'page': page,
        'limit': limit,
        if (search?.isNotEmpty ?? false) 'search': search,
      },
    );
    return Paginated.parse(res, Company.fromJson);
  }

  /// Backendda `GET /companies/:id` yo'q — kompaniya umumiy ro'yxatdan topiladi.
  Future<Company> byId(int id) async {
    final listRes = await list(limit: 100);
    final found = listRes.items.where((c) => c.id == id).firstOrNull;
    if (found != null) return found;
    throw ApiException('Kompaniya topilmadi');
  }
}

final companyRepositoryProvider = Provider<CompanyRepository>(
  (ref) => CompanyRepository(ref.watch(apiClientProvider)),
);

final companyDetailProvider = FutureProvider.family<Company, int>((
  ref,
  id,
) async {
  final repo = ref.watch(companyRepositoryProvider);
  return repo.byId(id);
});
