import '../../common/models/paginated.dart';
import '../../common/models/user.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/media.dart';

class MasterSkill {
  factory MasterSkill.fromEntry(Map<String, dynamic> j) {
    final skill = j['skill'] is Map ? Map<String, dynamic>.from(j['skill']) : j;
    return MasterSkill(
      id: asInt(skill['id']) ?? 0,
      name: cleanServerText(asString(skill['name'])),
    );
  }
  const MasterSkill({required this.id, required this.name});
  final int id;
  final String name;
}

class MasterRating {
  factory MasterRating.fromJson(Map<String, dynamic> j) {
    final u = j['user'] is Map ? Map<String, dynamic>.from(j['user']) : null;
    return MasterRating(
      id: asInt(j['id']) ?? 0,
      rating: asInt(j['rating']) ?? 0,
      comment: j['comment']?.toString(),
      authorName: u == null
          ? 'Foydalanuvchi'
          : [
              u['firstName'],
              u['lastName'],
            ].where((e) => (e ?? '').toString().trim().isNotEmpty).join(' '),
      createdAt: j['createdAt']?.toString(),
      userId: asInt(j['userId']) ?? asInt(u?['id']),
    );
  }
  const MasterRating({
    required this.id,
    required this.rating,
    this.comment,
    this.authorName = '',
    this.createdAt,
    this.userId,
  });
  final int? userId;
  final int id;
  final int rating;
  final String? comment;
  final String authorName;
  final String? createdAt;
}

enum MasterWorkType { individual, team }

extension MasterWorkTypeX on MasterWorkType {
  bool get isTeam => this == MasterWorkType.team;
  String get apiValue => this == MasterWorkType.team ? 'TEAM' : 'INDIVIDUAL';
  static MasterWorkType fromApi(String? v) =>
      v == 'TEAM' ? MasterWorkType.team : MasterWorkType.individual;
}

class Master {
  factory Master.fromJson(Map<String, dynamic> j) => Master(
    id: asInt(j['id']) ?? 0,
    profileImg: j['profileImg']?.toString(),
    experience: asInt(j['experience']) ?? 0,
    bio: j['bio']?.toString(),
    salary: asDouble(j['salary']),
    currency: asString(j['currency'], 'UZS').toUpperCase(),
    latitude: asDouble(j['latitude']),
    longitude: asDouble(j['longitude']),
    workImgs: asStringList(j['workImgs']),
    isFree: asBool(j['isFree']),
    likeCount: asInt(j['likeCount']) ?? 0,
    viewCount: asInt(j['viewCount']) ?? 0,
    workType: MasterWorkTypeX.fromApi(j['workType']?.toString()),
    user: j['user'] is Map
        ? AppUser.fromJson(Map<String, dynamic>.from(j['user']))
        : null,
    skills: (j['skills'] is List ? j['skills'] as List : const [])
        .whereType<Map>()
        .map((e) => MasterSkill.fromEntry(Map<String, dynamic>.from(e)))
        .toList(),
    ratings: (j['ratings'] is List ? j['ratings'] as List : const [])
        .whereType<Map>()
        .map((e) => MasterRating.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
    serverAvgRating: asDouble(j['avgRating']) ?? 0,
    serverRatingCount: asInt(j['ratingCount'] ?? j['ratingsCount']) ?? 0,
    boostedUntil: j['boostedUntil']?.toString(),
    isHidden: j['isHidden'] == true,
    similar: (j['similar'] is List ? j['similar'] as List : const [])
        .whereType<Map>()
        .map((e) => Master.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
  );
  const Master({
    required this.id,
    this.profileImg,
    this.experience = 0,
    this.bio,
    this.salary,
    this.currency = 'UZS',
    this.latitude,
    this.longitude,
    this.workImgs = const [],
    this.isFree = false,
    this.likeCount = 0,
    this.viewCount = 0,
    this.workType = MasterWorkType.individual,
    this.user,
    this.skills = const [],
    this.ratings = const [],
    this.serverAvgRating = 0,
    this.serverRatingCount = 0,
    this.similar = const [],
    this.boostedUntil,
    this.isHidden = false,
  });

  final int id;
  final String? profileImg;
  final int experience;
  final String? bio;
  final num? salary;
  final String currency;
  final double? latitude;
  final double? longitude;
  final List<String> workImgs;
  final bool isFree;
  final int likeCount;
  final int viewCount;
  final MasterWorkType workType;
  final AppUser? user;
  final List<MasterSkill> skills;
  final List<MasterRating> ratings;

  /// Ro'yxat javobida `ratings` yo'q, faqat tayyor o'rtacha va son keladi.
  final double serverAvgRating;
  final int serverRatingCount;

  final List<Master> similar;

  final String? boostedUntil;

  final bool isHidden;
  bool get isBoosted => isBoostActive(boostedUntil);

  String get name => user?.fullName ?? 'Usta';
  String get phone => user?.phone ?? '';
  String get primarySkill => skills.isNotEmpty ? skills.first.name : 'Usta';

  String get avatar => mediaUrl(profileImg ?? user?.profileImg);
  bool get hasAvatar => avatar.isNotEmpty;
  String get defaultAvatarAsset => workType.isTeam
      ? 'assets/images/master_team.jpg'
      : 'assets/images/master_alone.png';

  List<String> get portfolio => workImgs.map(mediaUrl).toList();

  double get avgRating {
    if (ratings.isEmpty) return serverAvgRating;
    final sum = ratings.fold<int>(0, (a, b) => a + b.rating);
    return sum / ratings.length;
  }
}

class SkillType {
  factory SkillType.fromJson(Map<String, dynamic> j) =>
      SkillType(id: asInt(j['id']) ?? 0, name: asString(j['name']));
  const SkillType({required this.id, required this.name});
  final int id;
  final String name;
}

class Skill {
  factory Skill.fromJson(Map<String, dynamic> j) => Skill(
    id: asInt(j['id']) ?? 0,
    name: asString(j['name']),
    typeId: asInt(j['typeId']) ?? 0,
  );
  const Skill({required this.id, required this.name, required this.typeId});
  final int id;
  final String name;
  final int typeId;
}

class MasterSocial {
  factory MasterSocial.fromJson(Map<String, dynamic> j) => MasterSocial(
    id: asInt(j['id']) ?? 0,
    masterId: asInt(j['masterId']) ?? 0,
    platform: asString(j['platform'] ?? j['name'], 'link'),
    url: asString(j['url'] ?? j['link']),
  );
  const MasterSocial({
    required this.id,
    required this.masterId,
    required this.platform,
    required this.url,
  });

  final int id;
  final int masterId;
  final String platform;
  final String url;
}
