import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/models/paginated.dart';
import '../../core/network/api_client.dart';
import '../../core/providers.dart';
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
  }) async {
    final res = await _api.get(
      '/masters',
      query: {
        'page': page,
        'limit': limit,
        if (search?.isNotEmpty ?? false) 'search': search,
        'skillTypeId': ?skillTypeId,
        if (onlyFree == true) 'isFree': true,
        if (workType != null)
          'workType': workType.isTeam ? 'TEAM' : 'INDIVIDUAL',
      },
    );
    return Paginated.parse(res, Master.fromJson);
  }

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

  /// Tanlangan kasb turiga (`skillTypeId`) tegishli aniq ko'nikmalar —
  /// usta ro'yxatdan o'tishda kamida bittasi tanlanishi shart.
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

  /// Allaqachon login qilgan foydalanuvchi "Men ham ustaman" — OTP kerak emas.
  /// Backend `user.role`ni MASTER qiladi; `400 "Siz allaqachon ustasiz"` bo'lishi mumkin.
  Future<void> registerMe({
    int? experience,
    String? bio,
    num? salary,
    List<int>? skillIds,
  }) async {
    await _api.post(
      '/masters/me/register',
      body: {
        'experience': ?experience,
        if (bio != null && bio.isNotEmpty) 'bio': bio,
        'salary': ?salary,
        if (skillIds != null && skillIds.isNotEmpty) 'skillIds': skillIds,
      },
    );
  }

  /// Joriy foydalanuvchining usta ID'si (`GET /masters/me/profile`).
  /// Login javobida `masterId` har doim kelavermaydi — shunda shu ishlatiladi.
  Future<int?> myMasterId() async {
    final me = await _api.get('/masters/me/profile');
    final data = me is Map && me['data'] is Map ? me['data'] : me;
    return asInt(data is Map ? data['id'] : null);
  }

  /// Ro'yxatdan o'tgandan keyin narxni (salary) qo'shish uchun —
  /// `/auth/master/register` bu maydonni qabul qilmaydi, shu sabab
  /// alohida, eng oxirida, best-effort tarzda yuboriladi.
  Future<void> patchMe({num? salary}) async {
    if (salary == null) return;
    try {
      final me = await _api.get('/masters/me/profile');
      final id = asInt(me is Map ? me['id'] : null);
      if (id == null) return;
      await _api.patch('/masters/$id', body: {'salary': salary});
    } catch (_) {
      // Best-effort — muvaffaqiyatsiz bo'lsa ham ro'yxatdan o'tish tugallangan.
    }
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

  /// Ustaga baho va sharh qoldirish (`POST /ratings`)
  ///
  /// [existingRatingId] berilsa — foydalanuvchi oldin baho bergan, shuning
  /// uchun yangi POST o'rniga mavjud bahoni yangilaymiz (`PATCH /ratings/{id}`).
  /// Veb sayt ham shunday qiladi; aks holda server takror bahoni rad etadi.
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

  /// Ustani yangilash (`PATCH /masters/{id}`) — faqat berilgan maydonlar
  /// yuboriladi. O'zi yoki admin.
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

  /// Usta profil rasmi (`POST /masters/{id}/profile-img`, WebP ga aylantiriladi).
  Future<void> uploadProfileImg(int id, List<int> bytes, String filename) =>
      _uploadImg('/masters/$id/profile-img', bytes, filename);

  /// Usta ish rasmi / portfolio (`POST /masters/{id}/work-img`).
  Future<void> addWorkImg(int id, List<int> bytes, String filename) =>
      _uploadImg('/masters/$id/work-img', bytes, filename);

  Future<void> _uploadImg(String path, List<int> bytes, String filename) async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: filename),
    });
    await _api.multipart(path, form: form);
  }

  /// Usta rasmini o'chirish (`DELETE /masters/img?imgname=...`) —
  /// profileImg yoki workImg nomi bilan.
  Future<void> deleteImg(String imgname) async {
    await _api.delete(
      '/masters/img?imgname=${Uri.encodeQueryComponent(imgname)}',
    );
  }

  /// Ustaning bo'sh / band holatini almashtirish (`PATCH /masters/{id}/toggle-free`)
  /// Profilni yashirish / qayta ko'rsatish (`PATCH /masters/{id}/toggle-hidden`)
  /// — ma'lumot o'chmaydi, faqat public ro'yxat va qidiruvdan chiqadi.
  Future<void> toggleHidden(int id) async {
    await _api.patch('/masters/$id/toggle-hidden');
  }

  Future<void> toggleFree(int id) async {
    await _api.patch('/masters/$id/toggle-free');
  }

  /// Usta ijtimoiy tarmoq havolalari (`GET /socials/master/{masterId}`)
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

  /// Ijtimoiy havola qo'shish (`POST /socials/master/{masterId}`)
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

  /// Ustalar umumiy statistikasi (`GET /masters/stats`).
  Future<Map<String, dynamic>> stats() async =>
      unwrap(await _api.get('/masters/stats'));

  /// Ijtimoiy havola qo'shish (`POST /socials/master/{masterId}`).
  /// Body maydonlari spec'da to'liq tavsiflanmagan — `fields` aynan yuboriladi.
  Future<void> createSocial(int masterId, Map<String, dynamic> fields) async {
    await _api.post('/socials/master/$masterId', body: fields);
  }

  /// Ijtimoiy havolani yangilash (`PATCH /socials/{id}/master/{masterId}`).
  Future<void> updateSocial(
    int id,
    int masterId,
    Map<String, dynamic> fields,
  ) async {
    await _api.patch('/socials/$id/master/$masterId', body: fields);
  }

  /// Ijtimoiy havolani o'chirish (`DELETE /socials/{id}/master/{masterId}`).
  Future<void> deleteSocial(int id, int masterId) async {
    await _api.delete('/socials/$id/master/$masterId');
  }

  /// Usta like (`POST /masters/{id}/like`) — javobda holat bo'lsa qaytaradi.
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
  repo.recordView(id);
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
