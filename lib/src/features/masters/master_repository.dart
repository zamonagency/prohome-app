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
import 'master_model.dart';

class MasterRepository {
  MasterRepository(this._api);
  final ApiClient _api;

  Future<Paginated<Master>> list({
    int page = 1,
    int limit = 20,
    String? search,
    int? skillTypeId,
    bool? onlyFree,
    MasterWorkType? workType,
    String? sort,
  }) => searchInBothScripts(search, (q) async {
    final res = await _api.get(
      '/masters',
      query: {
        'page': page,
        'limit': limit,
        if (q?.isNotEmpty ?? false) 'search': q,
        'skillTypeId': ?skillTypeId,
        if (onlyFree ?? false) 'isFree': true,
        if (workType != null)
          'workType': workType.isTeam ? 'TEAM' : 'INDIVIDUAL',
        'sort': ?sort,
      },
    );
    return Paginated.parse(res, Master.fromJson);
  }, (m) => m.id);

  Future<Master> byId(int id) async {
    final res = await _api.get('/masters/$id');
    return Master.fromJson(unwrap(res));
  }

  Future<void> recordView(int id) async {
    try {
      await _api.post('/masters/$id/view');
    } catch (_) {}
  }

  Future<List<Master>> top() async {
    try {
      final res = await _api.get('/masters/top');
      final list = res is List ? res : (res is Map ? res['data'] : null);
      return (list is List ? list : const [])
          .whereType<Map>()
          .map((e) => Master.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<List<SkillType>> skillTypes() async {
    try {
      final res = await _api.get('/skill-types', query: {'status': 'ACTIVE'});
      final list = res is List ? res : (res is Map ? res['data'] : null);
      return (list is List ? list : const [])
          .whereType<Map>()
          .map((e) => SkillType.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<List<Skill>> skillsByType(int typeId) async {
    try {
      final res = await _api.get(
        '/skills',
        query: {'typeId': typeId, 'status': 'ACTIVE', 'limit': 100},
      );
      final list = res is List ? res : (res is Map ? res['data'] : null);
      return (list is List ? list : const [])
          .whereType<Map>()
          .map((e) => Skill.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// `POST /masters/me/register` — multipart: usta ma'lumotlari va majburiy
  /// profil rasmi. Massivlar JSON satr ko'rinishida (`skillIds="[1,2]"`).
  Future<void> registerMe({
    required List<int> photoBytes,
    required String photoName,
    int? experience,
    String? bio,
    num? salary,
    List<int>? skillIds,
  }) async {
    final fields = <String, Object?>{
      'experience': experience,
      if (bio != null && bio.isNotEmpty) 'bio': bio,
      'salary': salary,
      if (skillIds != null && skillIds.isNotEmpty) 'skillIds': skillIds,
    };
    await _api.multipart(
      '/masters/me/register',
      form: FormData.fromMap({
        for (final e in fields.entries)
          if (e.value != null)
            e.key: e.value is List ? jsonEncode(e.value) : '${e.value}',
        'file': imageMultipart(photoBytes, photoName),
      }),
    );
  }

  Future<int?> myMasterId() async {
    final me = await _api.get('/masters/me/profile');
    final data = me is Map && me['data'] is Map ? me['data'] : me;
    return asInt(data is Map ? data['id'] : null);
  }

  Future<void> patchMe({num? salary}) async {
    if (salary == null) return;
    try {
      final me = await _api.get('/masters/me/profile');
      final id = asInt(me is Map ? me['id'] : null);
      if (id == null) return;
      await _api.patch('/masters/$id', body: {'salary': salary});
    } catch (_) {}
  }

  Future<Paginated<MasterRating>> ratings(
    int masterId, {
    int page = 1,
    int limit = 20,
  }) async {
    final res = await _api.get(
      '/ratings/master/$masterId',
      query: {'page': page, 'limit': limit},
    );
    return Paginated.parse(res, MasterRating.fromJson);
  }

  Future<void> submitRating({
    required int masterId,
    required int rating,
    String? comment,
    int? existingRatingId,
  }) async {
    final text = comment?.trim() ?? '';
    if (existingRatingId != null) {
      await _api.patch(
        '/ratings/$existingRatingId',
        body: {'rating': rating, 'comment': text},
      );
      return;
    }
    await _api.post(
      '/ratings',
      body: {
        'masterId': masterId,
        'rating': rating,
        if (text.isNotEmpty) 'comment': text,
      },
    );
  }

  Future<void> updateMaster(
    int id, {
    String? firstName,
    String? lastName,
    String? bio,
    num? experience,
    num? salary,
    num? age,
    int? locationId,
    List<String>? skillIds,
    MasterWorkType? workType,
    bool? isFree,
  }) async {
    final body = <String, dynamic>{
      'firstName': ?firstName,
      'lastName': ?lastName,
      'bio': ?bio,
      'experience': ?experience,
      'salary': ?salary,
      'age': ?age,
      'locationId': ?locationId,
      'skillIds': ?skillIds,
      'workType': ?workType?.apiValue,
      'isFree': ?isFree,
    };
    if (body.isEmpty) return;
    await _api.patch('/masters/$id', body: body);
  }

  Future<void> uploadProfileImg(int id, List<int> bytes, String filename) =>
      _uploadImg('/masters/$id/profile-img', bytes, filename);

  Future<void> addWorkImg(int id, List<int> bytes, String filename) =>
      _uploadImg('/masters/$id/work-img', bytes, filename);

  Future<void> _uploadImg(String path, List<int> bytes, String filename) async {
    final form = FormData.fromMap({'file': imageMultipart(bytes, filename)});
    await _api.multipart(path, form: form);
  }

  Future<void> deleteImg(String imgname) async {
    await _api.delete(
      '/masters/img?imgname=${Uri.encodeQueryComponent(imgname)}',
    );
  }

  Future<void> toggleHidden(int id) async {
    await _api.patch('/masters/$id/toggle-hidden');
  }

  /// `PATCH /masters/{id}/toggle-free` returns 403 for the owner (26.11),
  /// so the flag is set through the regular profile update.
  Future<void> setFree(int id, bool isFree) => updateMaster(id, isFree: isFree);

  Future<List<MasterSocial>> socials(int masterId) async {
    try {
      final res = await _api.get('/socials/master/$masterId', auth: false);
      final list = res is List ? res : (res is Map ? res['data'] : null);
      return (list is List ? list : const [])
          .whereType<Map>()
          .map((e) => MasterSocial.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> addSocial(
    int masterId, {
    required String platform,
    required String url,
  }) async {
    await _api.post(
      '/socials/master/$masterId',
      body: {'platform': platform, 'url': url},
    );
  }

  Future<Map<String, dynamic>> stats() async =>
      unwrap(await _api.get('/masters/stats'));

  Future<void> createSocial(int masterId, Map<String, dynamic> fields) async {
    await _api.post('/socials/master/$masterId', body: fields);
  }

  Future<void> updateSocial(
    int id,
    int masterId,
    Map<String, dynamic> fields,
  ) async {
    await _api.patch('/socials/$id/master/$masterId', body: fields);
  }

  Future<void> deleteSocial(int id, int masterId) async {
    await _api.delete('/socials/$id/master/$masterId');
  }

  Future<Map<String, dynamic>> toggleLike(int id) async =>
      unwrap(await _api.post('/masters/$id/like'));
}

final masterRepositoryProvider = Provider<MasterRepository>(
  (ref) => MasterRepository(ref.watch(apiClientProvider)),
);

final masterDetailProvider = FutureProvider.family<Master, int>((
  ref,
  id,
) async {
  final repo = ref.watch(masterRepositoryProvider);
  final m = await repo.byId(id);
  // O'z profilini ochish ko'rish hisoblanmaydi.
  final me = ref.read(currentUserProvider);
  final own = me != null && (me.masterId == id || m.user?.id == me.id);
  if (!own) unawaited(repo.recordView(id));
  return m;
});

final masterSocialsProvider = FutureProvider.family<List<MasterSocial>, int>((
  ref,
  masterId,
) async {
  return ref.watch(masterRepositoryProvider).socials(masterId);
});

final masterRatingsListProvider =
    FutureProvider.family<Paginated<MasterRating>, int>((ref, masterId) async {
      return ref.watch(masterRepositoryProvider).ratings(masterId);
    });

final skillTypesProvider = FutureProvider<List<SkillType>>(
  (ref) => ref.watch(masterRepositoryProvider).skillTypes(),
);

final skillsByTypeProvider = FutureProvider.family<List<Skill>, int>(
  (ref, typeId) => ref.watch(masterRepositoryProvider).skillsByType(typeId),
);
