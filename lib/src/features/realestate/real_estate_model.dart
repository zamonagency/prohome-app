import '../../common/models/location.dart';
import '../../common/models/paginated.dart';
import '../../common/models/user.dart';
import '../../core/utils/media.dart';

class PropertyMedia {
  factory PropertyMedia.fromJson(Map<String, dynamic> j) => PropertyMedia(
    id: asInt(j['id']) ?? 0,
    url: asString(j['url']),
    isMain: asBool(j['isMain']),
    type: asString(j['mediaType'], 'IMAGE'),
  );
  const PropertyMedia({
    required this.id,
    required this.url,
    this.isMain = false,
    this.type = 'IMAGE',
  });
  final int id;
  final String url;
  final bool isMain;
  final String type;

  bool get isVideo => type == 'VIDEO';
  String get fullUrl => mediaUrl(url);
}

class RealEstate {
  factory RealEstate.fromJson(Map<String, dynamic> j) => RealEstate(
    id: asInt(j['id']) ?? 0,
    title: asString(j['title']),
    description: j['description']?.toString(),
    price: asDouble(j['price']) ?? 0,
    currency: asString(j['currency'], 'USD').toUpperCase(),
    propertyType: asString(j['propertyType'], 'APARTMENT'),
    dealType: asString(j['dealType'], 'SALE'),
    sellerType: asString(j['sellerType'], 'INDIVIDUAL'),
    postedBy: j['postedBy']?.toString(),
    buildingCondition: j['buildingCondition']?.toString(),
    contactPhone: asString(j['contactPhone']),
    priceDesc: j['priceDesc']?.toString().trim(),
    source: j['source']?.toString(),
    companyName: j['companyName']?.toString(),
    companyLogo: j['companyLogo']?.toString(),
    areaSize: asDouble(j['areaSize']) ?? 0,
    roomCount: asInt(j['roomCount']) ?? 0,
    floor: asInt(j['floor']),
    totalFloors: asInt(j['totalFloors']),
    plotSize: asDouble(j['plotSize']),
    latitude: asDouble(j['latitude']),
    longitude: asDouble(j['longitude']),
    viewCount: asInt(j['viewCount']) ?? 0,
    likeCount: asInt(j['likeCount']) ?? 0,
    status: asString(j['status'], 'ACTIVE'),
    location: j['location'] is Map
        ? AppLocation.fromJson(Map<String, dynamic>.from(j['location']))
        : null,
    user: j['user'] is Map
        ? AppUser.fromJson(Map<String, dynamic>.from(j['user']))
        : null,
    media: _parseMedia(j),
    createdAt: j['createdAt']?.toString(),
    boostedUntil: j['boostedUntil']?.toString(),
    similar: (j['similar'] is List ? j['similar'] as List : const [])
        .whereType<Map>()
        .map((e) => RealEstate.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
  );
  const RealEstate({
    required this.id,
    required this.title,
    this.description,
    this.price = 0,
    this.currency = 'USD',
    this.propertyType = 'APARTMENT',
    this.dealType = 'SALE',
    this.sellerType = 'INDIVIDUAL',
    this.postedBy,
    this.buildingCondition,
    this.contactPhone = '',
    this.priceDesc,
    this.source,
    this.companyName,
    this.companyLogo,
    this.areaSize = 0,
    this.roomCount = 0,
    this.floor,
    this.totalFloors,
    this.plotSize,
    this.latitude,
    this.longitude,
    this.viewCount = 0,
    this.likeCount = 0,
    this.status = 'ACTIVE',
    this.location,
    this.user,
    this.media = const [],
    this.createdAt,
    this.boostedUntil,
    this.similar = const [],
  });

  final int id;
  final String title;
  final String? description;
  final num price;
  final String currency;
  bool get priceInUzs => currency == 'UZS';
  final String propertyType;
  final String dealType;
  final String sellerType;

  final String? postedBy;

  final String? buildingCondition;
  bool get isNewBuilding =>
      buildingCondition == 'NEW' || propertyType == 'NEW_BUILDING';
  final String contactPhone;

  /// Narx haqida izoh ("Kelishiladi", "1 m² narxi"...).
  final String? priceDesc;

  /// E'lon manbasi; Telegram importida `telegram`.
  final String? source;
  bool get isTelegramImport => source == 'telegram';

  /// Ko'rsatishga yaroqli narx izohi. Telegram importida bu maydonga xom
  /// post matni tushadi, shuning uchun faqat foydalanuvchi yozgani olinadi.
  String? get priceNote {
    final d = priceDesc?.trim() ?? '';
    return d.isEmpty || isTelegramImport ? null : d;
  }

  final String? companyName;
  final String? companyLogo;
  final num areaSize;
  final int roomCount;
  final int? floor;
  final int? totalFloors;
  final num? plotSize;
  final double? latitude;
  final double? longitude;
  final int viewCount;
  final int likeCount;
  final String status;
  final AppLocation? location;
  final AppUser? user;
  final List<PropertyMedia> media;
  final String? createdAt;

  final String? boostedUntil;
  bool get isBoosted => isBoostActive(boostedUntil);
  bool get isNew => isRecentlyCreated(createdAt);

  final List<RealEstate> similar;

  bool get isRent => dealType == 'RENT';
  bool get hasGeo => latitude != null && longitude != null;

  /// Import qilingan e'lonlarda aniq joy bo'lmasa server shahar markazini
  /// qo'yadi — unda xaritadagi nuqta uyning o'rni emas, ko'rsatilmaydi.
  bool get hasExactGeo =>
      hasGeo &&
      !_cityCenters.any(
        (c) =>
            (c.$1 - latitude!).abs() < 1e-5 && (c.$2 - longitude!).abs() < 1e-5,
      );

  static const _cityCenters = [
    (41.3123363, 69.2787079), // Toshkent
    (40.3764879, 71.7913193), // Farg'ona
  ];

  String get cover {
    if (media.isEmpty) return '';
    final main = media.firstWhere(
      (m) => m.isMain && !m.isVideo,
      orElse: () =>
          media.firstWhere((m) => !m.isVideo, orElse: () => media.first),
    );
    return main.fullUrl;
  }

  List<String> get gallery =>
      media.where((m) => !m.isVideo).map((m) => m.fullUrl).toList();

  String get locationName => location?.name ?? companyName ?? '';

  static List<PropertyMedia> _parseMedia(Map<String, dynamic> j) {
    final raw = j['media'] is List
        ? j['media'] as List
        : (j['images'] is List ? j['images'] as List : const []);
    final list = raw
        .whereType<Map>()
        .map((e) => PropertyMedia.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    final image = j['image'];
    if (list.isEmpty && image is String && image.isNotEmpty) {
      return [PropertyMedia(id: 0, url: image, isMain: true)];
    }
    return list;
  }
}
