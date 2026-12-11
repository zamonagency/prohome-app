import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/models/paginated.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/providers.dart';
import 'company_model.dart';

class CompanyRepository {
  CompanyRepository(this._api);
  final ApiClient _api;

  /// `GET /companies/public` — active builders, unpaginated and public.
  /// (`GET /companies` is the admin table and returns 401 for users.)
  Future<List<Company>> all() async {
    final res = await _api.get('/companies/public', auth: false);
    final list = res is Map ? res['data'] : res;
    return (list is List ? list : const [])
        .whereType<Map>()
        .map((e) => Company.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<Paginated<Company>> list({
    int page = 1,
    int limit = 20,
    String? search,
  }) async {
    final q = search?.trim().toLowerCase() ?? '';
    final items = (await all())
        .where((c) => q.isEmpty || c.name.toLowerCase().contains(q))
        .toList();
    final start = ((page - 1) * limit).clamp(0, items.length);
    final end = (start + limit).clamp(0, items.length);
    return Paginated(
      items: items.sublist(start, end),
      page: page,
      limit: limit,
      total: items.length,
      totalPages: items.isEmpty ? 1 : (items.length / limit).ceil(),
    );
  }

  Future<Company> byId(int id, {String? name}) async {
    final list = await all();
    final found = list.where((c) => c.id == id).firstOrNull;
    if (found != null) return found;
    final key = _norm(name);
    if (key.isNotEmpty) {
      final byName = list.where((c) => _norm(c.name) == key).firstOrNull;
      if (byName != null) return byName;
    }
    throw ApiException('Kompaniya topilmadi', statusCode: 404);
  }
}

final companyRepositoryProvider = Provider<CompanyRepository>(
  (ref) => CompanyRepository(ref.watch(apiClientProvider)),
);

String _norm(String? v) =>
    (v ?? '').toLowerCase().replaceAll(RegExp(r'[^a-z0-9а-яё]'), '');

/// Kalit: (id, nom). Nom B2B xonadonidan kelganda id mos kelmasa kerak bo'ladi.
final companyDetailProvider = FutureProvider.family<Company, (int, String?)>((
  ref,
  key,
) async {
  final repo = ref.watch(companyRepositoryProvider);
  return repo.byId(key.$1, name: key.$2);
});
