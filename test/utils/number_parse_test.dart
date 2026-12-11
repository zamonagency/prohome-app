import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/core/utils/formatters.dart';

void main() {
  test('minglik vergul: "1,200" → 1 200', () {
    expect(formatPrice('1,200'), '1 200');
  });

  test('vergul bilan ko‘p minglik: "1,200,000" → 1 200 000', () {
    expect(formatPrice('1,200,000'), '1 200 000');
  });

  test('bo‘sh joy minglik ajratgich: "1 200" → 1 200', () {
    expect(formatPrice('1 200'), '1 200');
  });
}
