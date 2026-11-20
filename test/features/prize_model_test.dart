import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/features/prizes/prize_repository.dart';

void main() {
  test('Prize.fromJson spec maydonlari bilan to‘g‘ri o‘qiydi', () {
    final p = Prize.fromJson({
      'id': 3,
      'title': 'Chegirma kuponi',
      'description': 'Tavsif',
      'coinPrice': 500,
      'stock': 2,
      'images': ['a.webp', ''],
      'isActive': true,
      'createdAt': '2026-11-01',
      'updatedAt': '2026-11-01',
    });
    expect(p.id, 3);
    expect(p.coinPrice, 500);
    expect(p.inStock, isTrue);
    expect(p.images, ['a.webp']);
  });

  test('PrizeOrder.fromJson null sharhsiz va prize bilan', () {
    final o = PrizeOrder.fromJson({
      'id': 9,
      'prizeId': 3,
      'userId': 1,
      'coinPaid': 500,
      'status': 'COMPLETED',
      'userNote': null,
      'adminNote': null,
      'reviewComment': null,
      'reviewedAt': null,
      'deliveredAt': null,
      'createdAt': '2026-11-01',
      'updatedAt': '2026-11-02',
      'prize': {
        'id': 3,
        'title': 'X',
        'description': '',
        'coinPrice': 500,
        'stock': 0,
        'images': [],
        'isActive': true,
        'createdAt': '',
        'updatedAt': '',
      },
    });
    expect(o.status, 'COMPLETED');
    expect(o.isReviewed, isFalse);
    expect(o.prize?.inStock, isFalse);
  });
}
