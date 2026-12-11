import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/models/paginated.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/image_upload.dart';
import '../../core/providers.dart';
import '../../core/utils/translit.dart';
import '../auth/auth_controller.dart';
import 'real_estate_model.dart';

class RealEstateFilter {
  const RealEstateFilter({
    this.search,
    this.dealType,
    this.propertyType,
    this.minPrice,
    this.maxPrice,
    this.minArea,
    this.maxArea,
    this.rooms,
    this.locationId,
    this.sort,
    this.userId,
    this.bbox,
    this.near,
    this.buildingCondition,
    this.postedBy,
    this.areaLabel,
  });

  final String? postedBy;

  /// Xaritadan kelgan hudud nomi (masalan "Toshkent shahri") — faqat
  /// filtr chip'ida ko'rsatish uchun, serverga yuborilmaydi.
  final String? areaLabel;

  final String? search;

  final String? buildingCondition;
  final String? dealType;
  final String? propertyType;
  final num? minPrice;
  final num? maxPrice;
  final num? minArea;
  final num? maxArea;
  final int? rooms;
  final int? locationId;
  final String? sort;

  final int? userId;

  final GeoBounds? bbox;

  final GeoPoint? near;

  Map<String, dynamic> toQuery() => {
    if (search?.isNotEmpty ?? false) 'search': search,
    if (dealType != null) 'dealType': dealType,
    if (propertyType != null) 'propertyType': propertyType,
    if (minPrice != null) 'minPrice': minPrice,
    if (maxPrice != null) 'maxPrice': maxPrice,
    if (minArea != null) 'minArea': minArea,
    if (maxArea != null) 'maxArea': maxArea,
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
    Object? minArea = _sentinel,
    Object? maxArea = _sentinel,
    Object? rooms = _sentinel,
    Object? locationId = _sentinel,
    Object? sort = _sentinel,
    Object? userId = _sentinel,
    Object? bbox = _sentinel,
    Object? near = _sentinel,
    Object? buildingCondition = _sentinel,
    Object? postedBy = _sentinel,
    Object? areaLabel = _sentinel,
  }) {
    return RealEstateFilter(
      search: search ?? this.search,
      dealType: dealType == _sentinel ? this.dealType : dealType as String?,
      propertyType: propertyType == _sentinel
          ? this.propertyType
          : propertyType as String?,
      minPrice: minPrice == _sentinel ? this.minPrice : minPrice as num?,
      maxPrice: maxPrice == _sentinel ? this.maxPrice : maxPrice as num?,
      minArea: minArea == _sentinel ? this.minArea : minArea as num?,
      maxArea: maxArea == _sentinel ? this.maxArea : maxArea as num?,
      rooms: rooms == _sentinel ? this.rooms : rooms as int?,
      locationId: locationId == _sentinel
          ? this.locationId
          : locationId as int?,
      sort: sort == _sentinel ? this.sort : sort as String?,
      userId: userId == _sentinel ? this.userId : userId as int?,
      bbox: bbox == _sentinel ? this.bbox : bbox as GeoBounds?,
      near: near == _sentinel ? this.near : near as GeoPoint?,
      buildingCondition: buildingCondition == _sentinel
          ? this.buildingCondition
          : buildingCondition as String?,
      postedBy: postedBy == _sentinel ? this.postedBy : postedBy as String?,
      areaLabel: areaLabel == _sentinel ? this.areaLabel : areaLabel as String?,
    );
  }

  bool get isEmpty =>
      (search?.isEmpty ?? true) &&
      dealType == null &&
      propertyType == null &&
      minPrice == null &&
      maxPrice == null &&
      minArea == null &&
      maxArea == null &&
      rooms == null &&
      locationId == null &&
      buildingCondition == null &&
      postedBy == null;

  static const _sentinel = Object();
}

class GeoBounds {
  const GeoBounds({
    required this.swLat,
    required this.swLng,
    required this.neLat,
    required this.neLng,
  });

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
  }) => searchInBothScripts(filter.search, (q) async {
    final res = await _api.get(
      '/real-estates',
      query: {
        'page': page,
        'limit': limit,
        ...filter.toQuery(),
        if (q?.isNotEmpty ?? false) 'search': q,
      },
    );
    return Paginated.parse(res, RealEstate.fromJson);
  }, (e) => e.id);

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
        'file': imageMultipart(fileBytes, filename),
      };
      final form = FormData.fromMap(formMap);
      final res = await _api.multipart('/real-estates', form: form);
      return RealEstate.fromJson(unwrap(res));
    }
    final res = await _api.post('/real-estates', body: body);
    return RealEstate.fromJson(unwrap(res));
  }

  /// `GET /real-estates/stats?groupBy=location` → `{locationId: count}`.
  Future<Map<int, int>> countsByLocation() async {
    final res = await _api.get(
      '/real-estates/stats',
      query: {'groupBy': 'location'},
      auth: false,
    );
    final list = res is List ? res : (res is Map ? res['data'] : null);
    final out = <int, int>{};
    if (list is List) {
      for (final e in list.whereType<Map>()) {
        final id = int.tryParse('${e['locationId']}');
        final n = int.tryParse('${e['count'] ?? e['_count']}') ?? 0;
        if (id != null) out[id] = (out[id] ?? 0) + n;
      }
    }
    return out;
  }

  /// `PATCH /real-estates/{id}` — egasi e'lonni tahrirlaydi (JSON).
  Future<void> update(int id, Map<String, dynamic> body) async {
    await _api.patch('/real-estates/$id', body: body);
  }

  Future<void> uploadImage(
    int id,
    List<int> bytes,
    String filename, {
    bool isMain = false,
  }) async {
    final form = FormData.fromMap({'file': imageMultipart(bytes, filename)});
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

  /// `DELETE /real-estates/{id}` — egasi o'z e'lonini o'chiradi.
  Future<void> delete(int id) async {
    await _api.delete('/real-estates/$id');
  }

  Future<void> deleteMedia(int id, int mediaId) async {
    await _api.delete('/real-estates/$id/media/$mediaId');
  }

  Future<void> uploadVideo(int id, List<int> bytes, String filename) async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: filename),
    });
    await _api.multipart('/real-estates/$id/media/video', form: form);
  }

  Future<void> setStatus(int id, String status) async {
    await _api.patch('/real-estates/$id/status', body: {'status': status});
  }
}

/// E'lonlar o'zgarganda (o'chirildi, holati yangilandi) oshiriladi —
/// ro'yxatlar shu bo'yicha qayta yuklanadi.
class EstatesVersion extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final estatesVersionProvider = NotifierProvider<EstatesVersion, int>(
  EstatesVersion.new,
);

final realEstateRepositoryProvider = Provider<RealEstateRepository>(
  (ref) => RealEstateRepository(ref.watch(apiClientProvider)),
);

final realEstateDetailProvider = FutureProvider.family<RealEstate, int>((
  ref,
  id,
) async {
  final repo = ref.watch(realEstateRepositoryProvider);
  final item = await repo.byId(id);
  final me = ref.read(currentUserProvider)?.id;
  if (me == null || item.user?.id != me) unawaited(repo.recordView(id));
  return item;
});
