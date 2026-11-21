import '../../common/models/location.dart';
import '../../common/models/paginated.dart';
import '../../common/models/user.dart';
import '../../core/utils/media.dart';

class PropertyMedia {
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

  factory PropertyMedia.fromJson(Map<String, dynamic> j) => PropertyMedia(
    id: asInt(j['id']) ?? 0,
    url: asString(j['url']),
    isMain: asBool(j['isMain']),
    type: asString(j['mediaType'], 'IMAGE'),
  );
}

class RealEstate {
  const RealEstate({
    required this.id,
    required this.title,
    this.description,
    this.price = 0,
    this.propertyType = 'APARTMENT',
    this.dealType = 'SALE',
    this.sellerType = 'INDIVIDUAL',
    this.postedBy,
    this.buildingCondition,
    this.contactPhone = '',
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
  final String propertyType;
  final String dealType;
  final String sellerType;

  /// Kim joylashtirgan: `OWNER` (egasi) | `REALTOR`. Eski e'lonlarda null.
  final String? postedBy;

  /// `SECONDARY` (ikkilamchi) | `NEW` (yangi bino).
  final String? buildingCondition;
  bool get isNewBuilding =>
      buildingCondition == 'NEW' || propertyType == 'NEW_BUILDING';
  final String contactPhone;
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

  /// Coin bilan "eng tepaga" chiqarilgan muddat (null — chiqarilmagan).
  final String? boostedUntil;
  bool get isBoosted => isBoostActive(boostedUntil);
  bool get isNew => isRecentlyCreated(createdAt);

  /// Shu e'longa o'xshash (bir xil toifa/bitim turi, imkon qadar bir xil
  /// joylashuvdan) e'lonlar — detail javobida allaqachon kelib turadi.
  final List<RealEstate> similar;

  bool get isRent => dealType == 'RENT';
  bool get hasGeo => latitude != null && longitude != null;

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

  factory RealEstate.fromJson(Map<String, dynamic> j) => RealEstate(
    id: asInt(j['id']) ?? 0,
    title: asString(j['title']),
    description: j['description']?.toString(),
    price: asDouble(j['price']) ?? 0,
    propertyType: asString(j['propertyType'], 'APARTMENT'),
    dealType: asString(j['dealType'], 'SALE'),
    sellerType: asString(j['sellerType'], 'INDIVIDUAL'),
    postedBy: j['postedBy']?.toString(),
    buildingCondition: j['buildingCondition']?.toString(),
    contactPhone: asString(j['contactPhone']),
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

  /// `media`/`images` ro'yxati; yengil javoblarda (masalan
  /// `/real-estates/map`) faqat bitta `image` satri keladi.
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
