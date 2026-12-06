import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/features/auth/apple_auth.dart';

void main() {
  test('birinchi kirish: ism va email yuboriladi', () {
    const c = AppleCredential(
      identityToken: 'tok',
      authorizationCode: 'code',
      firstName: 'Ali',
      lastName: 'Valiyev',
      email: 'a@privaterelay.appleid.com',
    );
    expect(c.toJson(), {
      'identityToken': 'tok',
      'authorizationCode': 'code',
      'firstName': 'Ali',
      'lastName': 'Valiyev',
      'email': 'a@privaterelay.appleid.com',
    });
  });

  test('keyingi kirishlar: bo\'sh maydonlar yuborilmaydi', () {
    const c = AppleCredential(
      identityToken: 'tok',
      authorizationCode: 'code',
      firstName: '',
    );
    expect(c.toJson(), {'identityToken': 'tok', 'authorizationCode': 'code'});
  });
}
