import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/core/utils/formatters.dart';

void main() {
  test('999 600 "1000 ming" emas, "1.0 mln" bo‘lishi kerak', () {
    expect(compactPrice(999600), '1.0 mln');
  });

  test('oddiy qiymatlar o‘zgarmagan', () {
    expect(compactPrice(12500), '13 ming');
    expect(compactPrice(2500000), '2.5 mln');
    expect(compactPrice(0), '—');
  });
}
