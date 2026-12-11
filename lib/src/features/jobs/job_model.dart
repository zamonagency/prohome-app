import '../../common/models/location.dart';
import '../../common/models/paginated.dart';
import '../../common/models/user.dart';
import '../../core/utils/media.dart';

class Job {
  factory Job.fromJson(Map<String, dynamic> j) {
    final skillType = j['skillType'] is Map
        ? Map<String, dynamic>.from(j['skillType'])
        : null;
    return Job(
      id: asInt(j['id']) ?? 0,
      title: asString(j['title']),
      description: asString(j['description']),
      price: asDouble(j['price']),
      currency: asString(j['currency'], 'UZS').toUpperCase(),
      employerName: (j['employerName'] as String?)?.trim(),
      contactPhone: asString(j['contactPhone']),
      status: asString(j['status'], 'OPEN'),
      viewCount: asInt(j['viewCount']) ?? 0,
      likeCount: asInt(j['likeCount']) ?? 0,
      location: j['location'] is Map
          ? AppLocation.fromJson(Map<String, dynamic>.from(j['location']))
          : null,
      user: j['user'] is Map
          ? AppUser.fromJson(Map<String, dynamic>.from(j['user']))
          : null,
      skillTypeName: skillType?['name']?.toString(),
      skills: (j['skills'] is List ? j['skills'] as List : const [])
          .whereType<Map>()
          .map((e) {
            final s = e['skill'] is Map ? e['skill'] : e;
            return (s is Map ? s['name'] : '').toString();
          })
          .where((e) => e.isNotEmpty)
          .toList(),
      images: _parseImages(j),
      createdAt: j['createdAt']?.toString(),
      boostedUntil: j['boostedUntil']?.toString(),
      address: j['address']?.toString(),
      latitude: double.tryParse('${j['latitude'] ?? ''}'),
      longitude: double.tryParse('${j['longitude'] ?? ''}'),
    );
  }
  const Job({
    required this.id,
    required this.title,
    this.description = '',
    this.price,
    this.currency = 'UZS',
    this.employerName,
    this.contactPhone = '',
    this.status = 'OPEN',
    this.viewCount = 0,
    this.likeCount = 0,
    this.location,
    this.user,
    this.skillTypeName,
    this.skills = const [],
    this.images = const [],
    this.createdAt,
    this.boostedUntil,
    this.address,
    this.latitude,
    this.longitude,
  });

  final int id;
  final String title;
  final String description;
  final num? price;

  /// Byudjet valyutasi (backend 30.11): UZS yoki USD.
  final String currency;

  /// Ish beruvchi ismi (backend 30.11).
  final String? employerName;
  final String contactPhone;
  final String status;
  final int viewCount;
  final int likeCount;
  final AppLocation? location;
  final AppUser? user;
  final String? skillTypeName;
  final List<String> skills;

  /// Server-side image references (full URLs or relative paths).
  final List<String> images;
  List<String> get imageUrls => images.map(mediaUrl).toList();
  String get cover => images.isEmpty ? '' : mediaUrl(images.first);
  final String? createdAt;

  final String? boostedUntil;
  final String? address;
  final double? latitude;
  final double? longitude;
  bool get hasGeo =>
      latitude != null && longitude != null && latitude != 0 && longitude != 0;
  bool get isBoosted => isBoostActive(boostedUntil);
  bool get isNew => isRecentlyCreated(createdAt);

  String get locationName => location?.name ?? '';

  static const statuses = ['OPEN', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED'];
  static String statusKey(String status) => switch (status) {
    'IN_PROGRESS' => 'job.status_in_progress',
    'COMPLETED' => 'job.status_completed',
    'CANCELLED' => 'job.status_cancelled',
    _ => 'job.status_open',
  };

  /// Image filename used by `DELETE /jobs/{id}/images/{filename}`.
  static String fileNameOf(String ref) => ref.split('?').first.split('/').last;

  static List<String> _parseImages(Map<String, dynamic> j) {
    for (final key in const ['imageUrls', 'images']) {
      final raw = j[key];
      if (raw is! List) continue;
      final out = raw
          .map((e) {
            if (e is Map) {
              return (e['url'] ?? e['fileUrl'] ?? e['path'] ?? e['filename'])
                  ?.toString();
            }
            return e?.toString();
          })
          .whereType<String>()
          .where((e) => e.trim().isNotEmpty)
          // The server returns bare names ("uuid.webp") served at /image/.
          .map((e) => e.contains('/') ? e : 'image/$e')
          .toList();
      if (out.isNotEmpty) return out;
    }
    final single = j['image'] ?? j['coverImage'];
    return single is String && single.isNotEmpty ? [single] : const [];
  }
}
