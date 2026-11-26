import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/features/newbuilds/newbuild_model.dart';

void main() {
  test(
    'room-detail bo\'sh maydonlari ro\'yxatdagi xonadondan to\'ldiriladi',
    () {
      // 26.11 dagi qisqartirilgan room-detail javobi.
      final detail = B2CRoom.fromJson({
        'id': 5527,
        'price': 650,
        'currency': 'USD',
        'status': 'EMPTY',
        'imageUrls': ['image/a.webp'],
        'projectAddressDisplay': 'Farg‘ona',
      });
      final listItem = B2CRoom.fromJson({
        'id': 5527,
        'price': 600,
        'size': 54.5,
        'floorNumber': 3,
        'roomNumber': 12,
        'type': 'UNDER_CONSTRUCTION',
        'projectName': 'MIG',
        'block': 'D1',
        'company': {
          'id': 128,
          'name': 'MIG BUILD',
          'phoneNumber': '+998990000000',
        },
      });

      final r = detail.filledFrom(listItem);
      expect(r.price, 650); // detail ustun
      expect(r.size, 54.5);
      expect(r.floorNumber, 3);
      expect(r.roomNumber, 12);
      expect(r.type, 'UNDER_CONSTRUCTION');
      expect(r.projectName, 'MIG');
      expect(r.projectAddress, 'Farg‘ona');
      expect(r.block, 'D1');
      expect(r.phoneNumber, '+998990000000');
      expect(r.companyId, 128);
      expect(r.images, ['image/a.webp']);
    },
  );

  test('boshqa id yoki null bo\'lsa o\'zgarmaydi', () {
    const a = B2CRoom(id: 1);
    expect(identical(a.filledFrom(null), a), isTrue);
    expect(identical(a.filledFrom(const B2CRoom(id: 2, size: 9)), a), isTrue);
  });
}
