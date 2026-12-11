import '../../core/utils/formatters.dart';
import '../../l10n/strings.dart';

/// Chat sana ajratgichi: bugungi va kechagi xabarlar uchun "Bugun" /
/// "Kecha", qolganlari uchun `dd.MM.yyyy` ([day] — `formatDate` natijasi).
String chatDayLabel(String day, AppStrings s, {DateTime? now}) {
  final n = now ?? DateTime.now();
  if (day == formatDate(n.toIso8601String())) return s('chat.today');
  final y = n.subtract(const Duration(days: 1));
  if (day == formatDate(y.toIso8601String())) return s('chat.yesterday');
  return day;
}
