import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/features/auth/auth_repository.dart';

void main() {
  group('Phone normalization and validation tests', () {
    test(
      'normalizePhone formats various input formats to standard +998XXXXXXXXX',
      () {
        expect(normalizePhone('901234567'), '+998901234567');
        expect(normalizePhone('+998 90 123 45 67'), '+998901234567');
        expect(normalizePhone('998901234567'), '+998901234567');
        expect(normalizePhone('0901234567'), '+998901234567');
        expect(normalizePhone('8901234567'), '+998901234567');
        expect(normalizePhone(''), '');
      },
    );

    test('isValidPhone detects valid 12-digit phone numbers', () {
      expect(isValidPhone('+998901234567'), isTrue);
      expect(isValidPhone('998901234567'), isTrue);
      expect(isValidPhone('901234567'), isFalse);
      expect(isValidPhone(''), isFalse);
    });

    test('prettyPhone creates human-readable formatted string', () {
      expect(prettyPhone('901234567'), '+998 90 123 45 67');
      expect(prettyPhone('+998901234567'), '+998 90 123 45 67');
    });
  });
}
