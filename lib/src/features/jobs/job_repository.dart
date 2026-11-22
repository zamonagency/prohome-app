import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/models/paginated.dart';
import '../../core/network/api_client.dart';
import '../../core/providers.dart';
import '../../core/utils/translit.dart';
import '../realestate/real_estate_repository.dart' show GeoBounds, GeoPoint;
import 'job_model.dart';

class JobRepository {
  JobRepository(this._api);
  final ApiClient _api;

  Future<Paginated<Job>> list({
    int page = 1,
    int limit = 20,
    String? search,
    int? skillTypeId,
    GeoBounds? bbox,
    GeoPoint? near,
  }) => searchInBothScripts(search, (q) async {
    final res = await _api.get(
      '/jobs',
      query: {
        'page': page,
        'limit': limit,
        if (q?.isNotEmpty ?? false) 'search': q,
        'skillTypeId': ?skillTypeId,
        if (bbox != null) ...bbox.toQuery(),
        if (near != null) ...near.toQuery(),
      },
    );
    return Paginated.parse(res, Job.fromJson);
  }, (j) => j.id);

  Future<Job> byId(int id) async {
    final res = await _api.get('/jobs/$id');
    return Job.fromJson(unwrap(res));
  }

  Future<void> recordView(int id) async {
    try {
      await _api.post('/jobs/$id/view');
    } catch (_) {}
  }

  Future<Job> create(Map<String, dynamic> body) async {
    final res = await _api.post('/jobs', body: body);
    return Job.fromJson(unwrap(res));
  }

  Future<void> setStatus(int id, String status) async {
    await _api.patch('/jobs/$id/status', body: {'status': status});
  }
}

final jobRepositoryProvider = Provider<JobRepository>(
  (ref) => JobRepository(ref.watch(apiClientProvider)),
);

final jobDetailProvider = FutureProvider.family<Job, int>((ref, id) async {
  final repo = ref.watch(jobRepositoryProvider);
  final j = await repo.byId(id);
  unawaited(repo.recordView(id));
  return j;
});
