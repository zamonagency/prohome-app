import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/core/network/api_client.dart';
import 'package:prohome_b2c/src/features/realestate/real_estate_repository.dart';

class FakeApiClient extends Fake implements ApiClient {
  String? lastMultipartPath;
  FormData? lastFormData;
  String? lastPostPath;
  Map<String, dynamic>? lastPostBody;

  @override
  Future<dynamic> multipart(
    String path, {
    required FormData form,
    String method = 'POST',
  }) async {
    lastMultipartPath = path;
    lastFormData = form;
    return {
      'id': 101,
      'title': 'Test Flat',
      'price': 50000,
      'currency': 'USD',
      'dealType': 'SALE',
      'propertyType': 'APARTMENT',
      'sellerType': 'INDIVIDUAL',
    };
  }

  @override
  Future<dynamic> post(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    String? baseUrl,
    bool auth = true,
    Map<String, String>? headers,
  }) async {
    lastPostPath = path;
    if (body is Map<String, dynamic>) {
      lastPostBody = body;
    }
    return {
      'id': 102,
      'title': 'Test Flat JSON',
      'price': 60000,
      'currency': 'USD',
      'dealType': 'SALE',
      'propertyType': 'APARTMENT',
      'sellerType': 'INDIVIDUAL',
    };
  }
}

void main() {
  group('RealEstateRepository.create tests', () {
    test(
      'sends multipart/form-data when fileBytes and filename are provided',
      () async {
        final fakeApi = FakeApiClient();
        final repo = RealEstateRepository(fakeApi);

        final dummyBytes = [1, 2, 3, 4, 5];
        final created = await repo.create(
          {
            'title': '3 xonali kvartira',
            'price': 85000,
            'propertyType': 'APARTMENT',
            'dealType': 'SALE',
            'sellerType': 'INDIVIDUAL',
            'locationId': 1,
            'areaSize': 75.5,
            'roomCount': 3,
            'latitude': 41.31,
            'longitude': 69.24,
          },
          fileBytes: dummyBytes,
          filename: 'apartment.jpg',
        );

        expect(created.id, 101);
        expect(fakeApi.lastMultipartPath, '/real-estates');
        expect(fakeApi.lastFormData, isNotNull);

        final form = fakeApi.lastFormData!;
        final fileFields = form.files
            .where((entry) => entry.key == 'file')
            .toList();
        expect(fileFields.length, 1);
        expect(fileFields.first.value.filename, 'apartment.jpg');

        final fields = Map.fromEntries(form.fields);
        expect(fields['title'], '3 xonali kvartira');
        expect(fields['price'], '85000');
        expect(fields['propertyType'], 'APARTMENT');
        expect(fields['dealType'], 'SALE');
        expect(fields['locationId'], '1');
        expect(fields['areaSize'], '75.5');
        expect(fields['roomCount'], '3');
      },
    );

    test('falls back to JSON post when fileBytes is not provided', () async {
      final fakeApi = FakeApiClient();
      final repo = RealEstateRepository(fakeApi);

      final created = await repo.create({
        'title': 'Oddiy e\'lon',
        'price': 40000,
      });

      expect(created.id, 102);
      expect(fakeApi.lastPostPath, '/real-estates');
      expect(fakeApi.lastPostBody?['title'], 'Oddiy e\'lon');
      expect(fakeApi.lastPostBody?['price'], 40000);
      expect(fakeApi.lastMultipartPath, isNull);
    });
  });
}
