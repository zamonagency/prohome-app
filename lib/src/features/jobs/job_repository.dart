import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/models/paginated.dart';
import '../../core/network/api_client.dart';
import '../../core/network/image_upload.dart';
import '../../core/providers.dart';
import '../../core/utils/translit.dart';
import '../auth/auth_controller.dart';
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
    int? userId,
    String? status,
  }) => searchInBothScripts(search, (q) async {
    final res = await _api.get(
      '/jobs',
      query: {
        'page': page,
        'limit': limit,
        if (q?.isNotEmpty ?? false) 'search': q,
        'skillTypeId': ?skillTypeId,
        'userId': ?userId,
        'status': ?status,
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

  /// `POST /jobs` — multipart: fields + mandatory first JPG/PNG image.
  Future<Job> create(
    Map<String, dynamic> body, {
    required List<int> fileBytes,
    required String filename,
  }) async {
    // Same encoding as the web client: scalars as strings, arrays as JSON
    // (`skillIds="[1,2]"`) — the server parses JSON and validates integers.
    final form = FormData.fromMap({
      for (final e in body.entries)
        if (e.value != null)
          e.key: e.value is List ? jsonEncode(e.value) : '${e.value}',
      'file': imageMultipart(fileBytes, filename),
    });
    final res = await _api.multipart('/jobs', form: form);
    return Job.fromJson(unwrap(res));
  }

  /// Extra image (JPG/PNG, ≤5 MiB, max 8 per job).
  Future<void> uploadImage(int id, List<int> bytes, String filename) async {
    final form = FormData.fromMap({'file': imageMultipart(bytes, filename)});
    await _api.multipart('/jobs/$id/images', form: form);
  }

  Future<void> deleteImage(int id, String filename) async {
    await _api.delete('/jobs/$id/images/${Uri.encodeComponent(filename)}');
  }

  Future<void> setStatus(int id, String status) async {
    await _api.patch('/jobs/$id/status', body: {'status': status});
  }

  Future<void> delete(int id) async {
    await _api.delete('/jobs/$id');
  }
}

final jobRepositoryProvider = Provider<JobRepository>(
  (ref) => JobRepository(ref.watch(apiClientProvider)),
);

final jobDetailProvider = FutureProvider.family<Job, int>((ref, id) async {
  final repo = ref.watch(jobRepositoryProvider);
  final j = await repo.byId(id);
  final me = ref.read(currentUserProvider)?.id;
  if (me == null || j.user?.id != me) unawaited(repo.recordView(id));
  return j;
});
