import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/common/models/user.dart';

void main() {
  group('AppUser tests', () {
    test(
      'fromJson creates user correctly and computes fullName and initials',
      () {
        final json = {
          'id': 101,
          'phone': '+998901234567',
          'firstName': 'Ali',
          'lastName': 'Valiyev',
          'role': 'USER',
          'status': 'ACTIVE',
        };

        final user = AppUser.fromJson(json);

        expect(user.id, 101);
        expect(user.phone, '+998901234567');
        expect(user.fullName, 'Ali Valiyev');
        expect(user.initials, 'AV');
        expect(user.isMaster, isFalse);
      },
    );

    test('isMaster returns true when role is MASTER or masterId is set', () {
      final masterUser = AppUser.fromJson({
        'id': 202,
        'firstName': 'Usta',
        'lastName': 'Karim',
        'role': 'MASTER',
      });
      expect(masterUser.isMaster, isTrue);

      final userWithMasterId = AppUser.fromJson({
        'id': 303,
        'firstName': 'Bobur',
        'role': 'USER',
        'masterId': 55,
      });
      expect(userWithMasterId.isMaster, isTrue);
    });

    test('toJson serializes correctly', () {
      const user = AppUser(
        id: 1,
        phone: '+998901234567',
        firstName: 'Ali',
        lastName: 'Valiyev',
      );

      final json = user.toJson();
      expect(json['id'], 1);
      expect(json['phone'], '+998901234567');
      expect(json['firstName'], 'Ali');
      expect(json['lastName'], 'Valiyev');
    });
  });
}
