import '../../common/models/paginated.dart';
import '../../core/config/env.dart';

class B2CProject {
  factory B2CProject.fromJson(Map<String, dynamic> j) => B2CProject(
    id: asInt(j['id']) ?? 0,
    name: asString(j['name']),
    address: asString(j['address']),
    // Server rasmni `imageUrls` yoki `image3d` da beradi (`images` eski nom).
    images: [
      ...asStringList(j['imageUrls']),
      ...asStringList(j['images']),
      if ((j['image3d'] ?? '').toString().trim().isNotEmpty)
        j['image3d'].toString(),
    ],
    completionDate: j['constructionEndDate']?.toString(),
    companyId: asInt(j['companyId']),
  );
  const B2CProject({
    required this.id,
    this.name = '',
    this.address = '',
    this.images = const [],
    this.completionDate,
    this.companyId,
  });
  final int id;
  final String name;
  final String address;
  final List<String> images;
  final String? completionDate;
  final int? companyId;

  String get cover => images.isEmpty ? '' : b2bImageUrl(images.first);
}

String b2bImageUrl(String? raw) {
  if (raw == null || raw.trim().isEmpty) return '';
  final v = raw.trim();
  if (v.startsWith('http://') || v.startsWith('https://')) return v;
  final path = v.replaceFirst(RegExp(r'^/+'), '');
  return path.startsWith('image/')
      ? '${Env.b2cApiBaseUrl}/$path'
      : '${Env.b2cApiBaseUrl}/image/$path';
}

Map<String, dynamic> _map(Object? v) =>
    v is Map ? Map<String, dynamic>.from(v) : const <String, dynamic>{};

class B2CRoom {
  factory B2CRoom.fromJson(Map<String, dynamic> j) {
    final full = asStringList(j['imageUrls']);
    final imgs = full.isNotEmpty
        ? full
        : (j['images'] is List
              ? asStringList(j['images'])
              : asStringList(j['img']));
    final details = _map(j['roomDetails']);
    final floor = _map(j['floor']);
    final dom = _map(floor['dom']);
    final project = _map(_map(dom['bloc'])['project']);
    final company = j['company'] is Map
        ? _map(j['company'])
        : _map(project['Company']);
    return B2CRoom(
      id: asInt(j['id']) ?? 0,
      roomNumber: asInt(j['roomNumber']) ?? asInt(details['roomNumber']) ?? 0,
      floorNumber: asInt(j['floorNumber']) ?? asInt(floor['floorNumber']) ?? 0,
      price: asDouble(j['price']) ?? 0,
      currency: asString(j['currency'], 'UZS').toUpperCase(),
      size: asDouble(j['size']) ?? asDouble(details['size']) ?? 0,
      status: asString(j['status'], 'EMPTY'),
      type: asString(j['type'], asString(details['type'], 'READY')),
      projectName: asString(j['projectName'], asString(project['name'])),
      // Server tayyor ko'rinishni ham beradi ("Farg‘ona"); bo'lmasa slug.
      projectAddress: asString(
        j['projectAddressDisplay'],
        asString(j['projectAddress'], asString(project['address'])),
      ),
      block: (j['block'] ?? j['dom'] ?? dom['name'])?.toString(),
      images: imgs,
      description: (j['description'] ?? j['desc'])?.toString(),
      phoneNumber: (j['phoneNumber'] ?? company['phoneNumber'])?.toString(),
      companyName: company['name']?.toString(),
      completionDate:
          (j['constructionEndDate'] ?? project['constructionEndDate'])
              ?.toString(),
      companyId: asInt(company['id']) ?? asInt(j['companyId']),
      projectId: asInt(project['id']) ?? asInt(j['projectId']),
    );
  }
  const B2CRoom({
    required this.id,
    this.roomNumber = 0,
    this.floorNumber = 0,
    this.price = 0,
    this.currency = 'UZS',
    this.size = 0,
    this.status = 'EMPTY',
    this.type = 'READY',
    this.projectName = '',
    this.projectAddress = '',
    this.block,
    this.images = const [],
    this.description,
    this.phoneNumber,
    this.companyName,
    this.completionDate,
    this.companyId,
    this.projectId,
  });

  final int id;
  final int roomNumber;
  final int floorNumber;

  final num price;
  final String currency;
  final num size;
  final String status;
  final String type;
  final String projectName;
  final String projectAddress;
  final String? block;
  final List<String> images;
  final String? description;
  final String? phoneNumber;
  final String? companyName;
  final String? completionDate;
  final int? companyId;
  final int? projectId;

  bool get priceInUzs => currency == 'UZS';
  num get totalPrice => size > 0 ? price * size : 0;

  String get cover => images.isEmpty ? '' : b2bImageUrl(images.first);
  List<String> get gallery => images.map(b2bImageUrl).toList();
  bool get isAvailable => status == 'EMPTY';
}
