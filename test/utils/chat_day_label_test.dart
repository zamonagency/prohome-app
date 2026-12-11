import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/core/utils/formatters.dart';
import 'package:prohome_b2c/src/features/chat/chat_day_label.dart';
import 'package:prohome_b2c/src/l10n/strings.dart';

void main() {
  const s = AppStrings(AppLang.uz);
  final now = DateTime(2026, 12, 7, 10);
  String day(DateTime d) => formatDate(d.toIso8601String());

  test('bugun va kecha so\'z bilan, qolgani sana', () {
    expect(chatDayLabel(day(now), s, now: now), 'Bugun');
    expect(chatDayLabel(day(DateTime(2026, 12, 6, 23)), s, now: now), 'Kecha');
    expect(chatDayLabel(day(DateTime(2026, 12, 2)), s, now: now), '02.12.2026');
  });
}
