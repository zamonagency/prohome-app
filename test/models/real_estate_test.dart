import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/features/realestate/real_estate_model.dart';
import 'package:prohome_b2c/src/features/realestate/real_estate_repository.dart';

void main() {
  group('RealEstateFilter and GeoBounds tests', () {
    test('toQuery generates correct map with all fields', () {
      const filter = RealEstateFilter(
        search: 'kvartira',
        dealType: 'SALE',
        propertyType: 'APARTMENT',
        minPrice: 10000,
        maxPrice: 50000,
        rooms: 3,
        locationId: 5,
        sort: 'newest',
        userId: 12,
        bbox: GeoBounds(swLat: 41.0, swLng: 69.0, neLat: 42.0, neLng: 70.0),
        near: GeoPoint(41.3, 69.2),
      );

      final q = filter.toQuery();
      expect(q['search'], 'kvartira');
      expect(q['dealType'], 'SALE');
      expect(q['propertyType'], 'APARTMENT');
      expect(q['minPrice'], 10000);
      expect(q['maxPrice'], 50000);
      expect(q['roomCount'], 3);
      expect(q['locationId'], 5);
      expect(q['sort'], 'newest');
      expect(q['userId'], 12);
      expect(q['swLat'], 41.0);
      expect(q['swLng'], 69.0);
      expect(q['neLat'], 42.0);
      expect(q['neLng'], 70.0);
      expect(q['lat'], 41.3);
      expect(q['lng'], 69.2);
    });

    test('GeoBounds.aroundKm calculates valid box', () {
      final box = GeoBounds.aroundKm(41.311081, 69.240562, 10);
      expect(box.swLat, lessThan(41.311081));
      expect(box.neLat, greaterThan(41.311081));
      expect(box.swLng, lessThan(69.240562));
      expect(box.neLng, greaterThan(69.240562));
    });

    test('RealEstate.fromJson parses JSON correctly with fallbacks', () {
      final json = {
        'id': 101,
        'title': '3 xonali shinam xonadon',
        'price': '45000',
        'dealType': 'SALE',
        'propertyType': 'APARTMENT',
        'roomCount': '3',
        'areaSize': 75.5,
        'latitude': 41.31,
        'longitude': 69.24,
        'images': [
          {'url': '/uploads/photo1.jpg', 'isMain': true},
          {'url': '/uploads/photo2.jpg', 'isMain': false},
        ],
      };

      final estate = RealEstate.fromJson(json);
      expect(estate.id, 101);
      expect(estate.title, '3 xonali shinam xonadon');
      expect(estate.price, 45000);
      expect(estate.dealType, 'SALE');
      expect(estate.isRent, isFalse);
      expect(estate.roomCount, 3);
      expect(estate.areaSize, 75.5);
      expect(estate.hasGeo, isTrue);
      expect(estate.cover, contains('photo1.jpg'));
      expect(estate.gallery.length, 2);
    });
  });

  group('priceNote', () {
    test('foydalanuvchi yozgan izoh ko\'rsatiladi', () {
      final e = RealEstate.fromJson({'id': 1, 'priceDesc': ' Kelishiladi '});
      expect(e.priceNote, 'Kelishiladi');
    });

    test('Telegram importidagi xom matn yashiriladi', () {
      final e = RealEstate.fromJson({
        'id': 2,
        'priceDesc': '69.900🍋',
        'source': 'telegram',
      });
      expect(e.isTelegramImport, isTrue);
      expect(e.priceNote, isNull);
    });

    test('bo\'sh izoh null', () {
      expect(
        RealEstate.fromJson({'id': 3, 'priceDesc': '  '}).priceNote,
        isNull,
      );
      expect(RealEstate.fromJson({'id': 4}).priceNote, isNull);
    });
  });
}
