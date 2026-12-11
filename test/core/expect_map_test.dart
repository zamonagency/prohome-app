import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/core/network/api_exception.dart';

void main() {
  test('Map qaytaradi', () {
    expect(expectMap({'a': 1}), {'a': 1});
  });

  test('noto‘g‘ri shaklda TypeError emas, ApiException tashlaydi', () {
    expect(() => expectMap('oops'), throwsA(isA<ApiException>()));
    expect(() => expectMap(null), throwsA(isA<ApiException>()));
  });
}
