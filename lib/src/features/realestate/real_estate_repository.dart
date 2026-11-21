import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/models/paginated.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/providers.dart';
import 'real_estate_model.dart';

class RealEstateFilter {
  const RealEstateFilter({
    this.search,
    this.dealType,
    this.propertyType,
    this.minPrice,
    this.maxPrice,
    this.rooms,
    this.locationId,
    this.sort,
    this.userId,
    this.bbox,
    this.near,
    this.buildingCondition,
    this.postedBy,
  });

  /// `OWNER` — faqat egasidan, `REALTOR` — rieltordan.
  final String? postedBy;

  final String? search;

  /// `NEW` — faqat yangi binolar (`SECONDARY` — ikkilamchi).
  final String? buildingCondition;
  final String? dealType;
  final String? propertyType;
  final num? minPrice;
  final num? maxPrice;
  final int? rooms;
  final int? locationId;
  final String? sort;

  /// Faqat shu foydalanuvchining e'lonlari ("Mening e'lonlarim").
  final int? userId;

  /// Xarita/yaqin atrofdagi e'lonlar uchun bounding box.
  final GeoBounds? bbox;

  /// Berilsa — ro'yxat shu nuqtaga eng yaqinidan boshlab qaytadi
  /// (`lat`/`lng`, backendda Haversine masofa bo'yicha saralanadi).
  /// `bbox` bilan birga ham ishlatsa bo'ladi.
  final GeoPoint? near;

  Map<String, dynamic> toQuery() => {
    if (search?.isNotEmpty ?? false) 'search': search,
    if (dealType != null) 'dealType': dealType,
    if (propertyType != null) 'propertyType': propertyType,
    if (minPrice != null) 'minPrice': minPrice,
    if (maxPrice != null) 'maxPrice': maxPrice,
    if (rooms != null) 'roomCount': rooms,
    if (locationId != null) 'locationId': locationId,
    if (sort != null) 'sort': sort,
    if (userId != null) 'userId': userId,
    if (bbox != null) ...bbox!.toQuery(),
    if (near != null) ...near!.toQuery(),
    'buildingCondition': ?buildingCondition,
    'postedBy': ?postedBy,
  };

  RealEstateFilter copyWith({
    String? search,
    Object? dealType = _sentinel,
    Object? propertyType = _sentinel,
    Object? minPrice = _sentinel,
    Object? maxPrice = _sentinel,
    Object? rooms = _sentinel,
    Object? locationId = _sentinel,
    String? sort,
    Object? userId = _sentinel,
    Object? bbox = _sentinel,
    Object? near = _sentinel,
    Object? buildingCondition = _sentinel,
    Object? postedBy = _sentinel,
  }) {
    return RealEstateFilter(
      search: search ?? this.search,
      dealType: dealType == _sentinel ? this.dealType : dealType as String?,
      propertyType: propertyType == _sentinel
          ? this.propertyType
          : propertyType as String?,
      minPrice: minPrice == _sentinel ? this.minPrice : minPrice as num?,
      maxPrice: maxPrice == _sentinel ? this.maxPrice : maxPrice as num?,
      rooms: rooms == _sentinel ? this.rooms : rooms as int?,
      locationId: locationId == _sentinel
          ? this.locationId
          : locationId as int?,
      sort: sort ?? this.sort,
      userId: userId == _sentinel ? this.userId : userId as int?,
      bbox: bbox == _sentinel ? this.bbox : bbox as GeoBounds?,
      near: near == _sentinel ? this.near : near as GeoPoint?,
      buildingCondition: buildingCondition == _sentinel
          ? this.buildingCondition
          : buildingCondition as String?,
      postedBy: postedBy == _sentinel ? this.postedBy : postedBy as String?,
    );
  }

  bool get isEmpty =>
      (search?.isEmpty ?? true) &&
      dealType == null &&
      propertyType == null &&
      minPrice == null &&
      maxPrice == null &&
      rooms == null &&
      locationId == null &&
      buildingCondition == null &&
      postedBy == null;

  static const _sentinel = Object();
}

/// Xarita ko'rinishi / "yaqin atrofda" qidiruv uchun to'rtburchak hudud.
class GeoBounds {
  const GeoBounds({
    required this.swLat,
    required this.swLng,
    required this.neLat,
    required this.neLng,
  });

  /// Berilgan markaz atrofida (km radiusda) taxminiy to'rtburchak hosil qiladi.
  factory GeoBounds.aroundKm(double lat, double lng, double radiusKm) {
    final dLat = radiusKm / 111.0;
    final dLng = radiusKm / (111.0 * cos(lat * pi / 180));
    return GeoBounds(
      swLat: lat - dLat,
      swLng: lng - dLng,
      neLat: lat + dLat,
      neLng: lng + dLng,
    );
  }

  final double swLat;
  final double swLng;
  final double neLat;
  final double neLng;

  Map<String, dynamic> toQuery() => {
    'swLat': swLat,
    'swLng': swLng,
    'neLat': neLat,
    'neLng': neLng,
  };
}

/// "Yaqinimdagilar" — berilsa backend natijalarni shu nuqtadan eng
/// yaqinidan boshlab (Haversine masofa) qaytaradi.
class GeoPoint {
  const GeoPoint(this.lat, this.lng);
  final double lat;
  final double lng;

  Map<String, dynamic> toQuery() => {'lat': lat, 'lng': lng};
}

class RealEstateRepository {
  RealEstateRepository(this._api);
  final ApiClient _api;

  Future<Paginated<RealEstate>> list({
    int page = 1,
    int limit = 20,
    RealEstateFilter filter = const RealEstateFilter(),
  }) async {
    final res = await _api.get(
      '/real-estates',
      query: {'page': page, 'limit': limit, ...filter.toQuery()},
    );
    return Paginated.parse(res, RealEstate.fromJson);
  }

  /// Xarita qidiruvi (`GET /real-estates/map`) — barcha mulk turlari;
  /// `near` + `radiusMeters` (aniq radius, server maksimumi 10 000 m) yoki
  /// `bbox` bilan. Javob yengil:
  /// har e'londa bitta `image` va `distanceMeters`.
  Future<Paginated<RealEstate>> mapSearch({
    int page = 1,
    int limit = 50,
    GeoPoint? near,
    int? radiusMeters,
    GeoBounds? bbox,
    String? search,
    String? dealType,
    String? propertyType,
  }) async {
    final res = await _api.get(
      '/real-estates/map',
      query: {
        'page': page,
        'limit': limit,
        if (near != null) ...near.toQuery(),
        if (near != null) 'radiusMeters': ?radiusMeters,
        if (bbox != null) ...bbox.toQuery(),
        if (search?.isNotEmpty ?? false) 'search': search,
        'dealType': ?dealType,
        'propertyType': ?propertyType,
      },
    );
    return Paginated.parse(res, RealEstate.fromJson);
  }

  /// Bosh sahifa lentasi (`GET /real-estates/home-feed`) — tasodifiy
  /// tartibdagi faol e'lonlar; keyingi sahifa uchun `nextCursor`.
  Future<({List<RealEstate> items, String? nextCursor})> homeFeed({
    String? cursor,
    int limit = 20,
  }) async {
    final res = await _api.get(
      '/real-estates/home-feed',
      query: {'limit': limit, 'cursor': ?cursor},
      auth: false,
    );
    final page = Paginated.parse(res, RealEstate.fromJson);
    final meta = res is Map ? res['meta'] : null;
    final hasNext = meta is Map && meta['hasNext'] == true;
    final next = meta is Map ? meta['nextCursor']?.toString() : null;
    return (items: page.items, nextCursor: hasNext ? next : null);
  }

  Future<RealEstate> byId(int id) async {
    final res = await _api.get('/real-estates/$id');
    return RealEstate.fromJson(unwrap(res));
  }

  Future<void> recordView(int id) async {
    try {
      await _api.post('/real-estates/$id/view');
    } catch (_) {}
  }

  /// Yangi e'lon yaratish — birinchi majburiy rasm (`file`) bilan birga
  /// `multipart/form-data` orqali yuboriladi.
  /// Yangi maydonlar (`postedBy`, `buildingCondition`) — yangi backend'da;
  /// eski server ularni "should not exist" deb rad etsa, ularsiz qayta
  /// yuboriladi (deploy oralig'ida e'lon qo'shish sinmasin).
  static const _newFields = ['postedBy', 'buildingCondition'];

  Future<RealEstate> create(
    Map<String, dynamic> body, {
    List<int>? fileBytes,
    String? filename,
  }) async {
    try {
      return await _create(body, fileBytes: fileBytes, filename: filename);
    } on ApiException catch (e) {
      final text = [e.message, ...e.messages].join(' ');
      final rejected =
          e.statusCode == 400 &&
          text.contains('should not exist') &&
          _newFields.any(text.contains);
      if (!rejected) rethrow;
      return _create(
        {...body}..removeWhere((k, _) => _newFields.contains(k)),
        fileBytes: fileBytes,
        filename: filename,
      );
    }
  }

  Future<RealEstate> _create(
    Map<String, dynamic> body, {
    List<int>? fileBytes,
    String? filename,
  }) async {
    if (fileBytes != null && filename != null) {
      final formMap = <String, dynamic>{
        ...body,
        'file': MultipartFile.fromBytes(fileBytes, filename: filename),
      };
      final form = FormData.fromMap(formMap);
      final res = await _api.multipart('/real-estates', form: form);
      return RealEstate.fromJson(unwrap(res));
    }
    final res = await _api.post('/real-estates', body: body);
    return RealEstate.fromJson(unwrap(res));
  }

  /// Rasm yuklash — WebP'ga backend tomonidan avtomatik aylantiriladi.
  Future<void> uploadImage(
    int id,
    List<int> bytes,
    String filename, {
    bool isMain = false,
  }) async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: filename),
    });
    await _api.multipart(
      '/real-estates/$id/media/image?isMain=$isMain',
      form: form,
    );
  }

  Future<Paginated<RealEstate>> mine(
    int userId, {
    int page = 1,
    int limit = 20,
  }) async {
    final res = await _api.get(
      '/real-estates',
      query: {'page': page, 'limit': limit, 'userId': userId},
    );
    return Paginated.parse(res, RealEstate.fromJson);
  }

  /// Saqlangan e'lonlar ro'yxati, serverdan (`GET /real-estates/favorites`).
  Future<Paginated<RealEstate>> favorites({
    int page = 1,
    int limit = 20,
  }) async {
    final res = await _api.get(
      '/real-estates/favorites',
      query: {'page': page, 'limit': limit},
    );
    return Paginated.parse(res, RealEstate.fromJson);
  }

  /// E'lon media faylini o'chirish (`DELETE /real-estates/{id}/media/{mediaId}`).
  Future<void> deleteMedia(int id, int mediaId) async {
    await _api.delete('/real-estates/$id/media/$mediaId');
  }

  /// E'longa video yuklash (max 50MB) — `POST /real-estates/{id}/media/video`.
  Future<void> uploadVideo(int id, List<int> bytes, String filename) async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: filename),
    });
    await _api.multipart('/real-estates/$id/media/video', form: form);
  }

  /// E'lon holatini o'zgartirish: ACTIVE / SOLD / ARCHIVED
  /// (`PATCH /real-estates/{id}/status`).
  Future<void> setStatus(int id, String status) async {
    await _api.patch('/real-estates/$id/status', body: {'status': status});
  }
}

final realEstateRepositoryProvider = Provider<RealEstateRepository>(
  (ref) => RealEstateRepository(ref.watch(apiClientProvider)),
);

final realEstateDetailProvider = FutureProvider.family<RealEstate, int>((
  ref,
  id,
) async {
  final repo = ref.watch(realEstateRepositoryProvider);
  final item = await repo.byId(id);
  repo.recordView(id);
  return item;
});
