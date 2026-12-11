import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/features/map/regions_data.dart';

void main() {
  UzRegion region(String slug) => uzRegions.firstWhere((r) => r.slug == slug);

  test('viloyat nomi bo‘yicha markaz topiladi', () {
    expect(regionCenterFor("Farg'ona viloyati"), region('fergana').center);
    expect(regionCenterFor('Andijon viloyati'), region('andijan').center);
    expect(regionCenterFor('Toshkent shahri'), region('tashkent_city').center);
  });

  test('tuman yoki shahar nomi bo‘yicha viloyat topiladi', () {
    expect(regionCenterFor("Marg'ilon"), region('fergana').center);
    expect(regionCenterFor('Chirchiq'), region('tashkent_region').center);
    expect(regionCenterFor('Urgut'), region('samarkand').center);
  });

  test('noma’lum yoki bo‘sh nom uchun null', () {
    expect(regionCenterFor(null), isNull);
    expect(regionCenterFor(''), isNull);
    expect(regionCenterFor('Moskva'), isNull);
  });

  test('har bir viloyatda tuman ro‘yxati to‘liq', () {
    for (final r in uzRegions) {
      expect(r.districts.length, greaterThanOrEqualTo(11), reason: r.name);
      expect(r.districts.toSet().length, r.districts.length, reason: r.name);
    }
  });
}
