import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/core/utils/formatters.dart';

void main() {
  group('Formatters tests', () {
    test('formatPrice formats numbers with space separator', () {
      expect(formatPrice(125000000), '125 000 000');
      expect(formatPrice(0), '');
      expect(formatPrice(null), '');
    });

    test('compactPrice formats large amounts in mln/mlrd', () {
      expect(compactPrice(12500000), '12.5 mln');
      expect(compactPrice(1500000000), '1.5 mlrd');
      expect(compactPrice(50000), '50 ming');
      expect(compactPrice(0), '—');
    });

    test('money formats USD and UZS currencies correctly', () {
      expect(money(50000, usd: true), '\$50 000');
      expect(money(100, usd: false, rate: 12900), "1 290 000 so'm");
      expect(money(0, usd: true), 'Kelishilgan');
      expect(money(null, usd: false), 'Kelishilgan');
    });

    test('formatArea formats square meters', () {
      expect(formatArea(85), '85 m²');
      expect(formatArea(85.5), '85.5 m²');
      expect(formatArea(0), '');
    });
  });
}
