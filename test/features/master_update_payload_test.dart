import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/features/masters/master_model.dart';

void main() {
  test('MasterWorkType API qiymatlari spec bilan mos (INDIVIDUAL / TEAM)', () {
    expect(MasterWorkType.individual.apiValue, 'INDIVIDUAL');
    expect(MasterWorkType.team.apiValue, 'TEAM');
  });

  test('fromApi va apiValue o‘zaro mos', () {
    for (final t in MasterWorkType.values) {
      expect(MasterWorkTypeX.fromApi(t.apiValue), t);
    }
  });
}
