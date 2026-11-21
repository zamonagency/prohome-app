import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/core/network/api_client.dart';
import 'package:prohome_b2c/src/core/network/api_exception.dart';
import 'package:prohome_b2c/src/features/auth/auth_repository.dart';
import 'package:prohome_b2c/src/features/promo/promo_gate.dart';
import 'package:prohome_b2c/src/features/realestate/real_estate_model.dart';
import 'package:prohome_b2c/src/features/realestate/real_estate_repository.dart';

/// Eski server: yangi maydonlarni "should not exist" deb rad etadi.
class _OldServerApi extends Fake implements ApiClient {
  final bodies = <Map<String, dynamic>>[];

  @override
  Future<dynamic> post(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    String? baseUrl,
    bool auth = true,
    Map<String, String>? headers,
  }) async {
    final b = Map<String, dynamic>.from(body as Map);
    bodies.add(b);
    if (b.containsKey('postedBy')) {
      throw ApiException(
        'property postedBy should not exist',
        statusCode: 400,
        messages: const ['property postedBy should not exist'],
      );
    }
    return {'id': 7, 'title': 'ok'};
  }
}

/// Login javobi — hisob o'chirishga belgilangan.
class _PendingDeletionApi extends Fake implements ApiClient {
  @override
  Future<dynamic> post(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    String? baseUrl,
    bool auth = true,
    Map<String, String>? headers,
  }) async => {'pendingDeletion': true, 'userId': 45};
}

void main() {
  test('e‘lon: eski server yangi maydonlarni rad etsa — ularsiz qayta', () async {
    final api = _OldServerApi();
    final created = await RealEstateRepository(api).create({
      'title': 'x',
      'postedBy': 'OWNER',
      'buildingCondition': 'NEW',
    });
    expect(created.id, 7);
    expect(api.bodies, hasLength(2));
    expect(api.bodies.last.containsKey('postedBy'), isFalse);
    expect(api.bodies.last.containsKey('buildingCondition'), isFalse);
    expect(api.bodies.last['title'], 'x');
  });

  test('login: pendingDeletion → PendingDeletionException', () async {
    final repo = AuthRepository(_PendingDeletionApi());
    expect(
      () => repo.loginOtp('+998901234567', '111111'),
      throwsA(
        isA<PendingDeletionException>().having((e) => e.userId, 'userId', 45),
      ),
    );
  });

  test('e‘lon modeli: postedBy va buildingCondition', () {
    final e = RealEstate.fromJson({
      'id': 1,
      'title': 't',
      'propertyType': 'APARTMENT',
      'postedBy': 'REALTOR',
      'buildingCondition': 'NEW',
    });
    expect(e.postedBy, 'REALTOR');
    expect(e.isNewBuilding, isTrue);
    expect(
      const RealEstateFilter(buildingCondition: 'NEW').toQuery(),
      containsPair('buildingCondition', 'NEW'),
    );
  });

  test('story: faqat APP_OPEN_STORY va faol bannerlar', () {
    expect(
      StoryAd.tryParse({
        'id': 1,
        'mediaUrl': 'image/a.webp',
        'location': 'HOME_TOP',
        'isActive': true,
      }),
      isNull,
    );
    expect(
      StoryAd.tryParse({
        'id': 2,
        'mediaUrl': 'image/b.webp',
        'location': 'APP_OPEN_STORY',
        'isActive': false,
      }),
      isNull,
    );
    final v = StoryAd.tryParse({
      'id': 3,
      'mediaUrl': 'video/c.mp4',
      'mediaType': 'VIDEO',
      'location': 'APP_OPEN_STORY',
      'link': '/newbuilds',
    });
    expect(v, isNotNull);
    expect(v!.isVideo, isTrue);
    expect(v.link, '/newbuilds');
  });
}
