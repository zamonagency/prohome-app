import 'package:timeago/timeago.dart' as timeago;

import '../../l10n/strings.dart';

/// `timeago` paketida o'zbekcha ichki lokal yo'q — shu sabab
/// `chats_page.dart` barcha tillarda doim `en_short` ('5m', '2h') ishlatib
/// kelgan edi. O'zbekcha qisqa format shu yerda qo'shiladi.
class _UzShortMessages implements timeago.LookupMessages {
  @override
  String prefixAgo() => '';
  @override
  String prefixFromNow() => '';
  @override
  String suffixAgo() => '';
  @override
  String suffixFromNow() => '';
  @override
  String lessThanOneMinute(int seconds) => 'hozir';
  @override
  String aboutAMinute(int minutes) => '1 daq';
  @override
  String minutes(int minutes) => '$minutes daq';
  @override
  String aboutAnHour(int minutes) => '~1 soat';
  @override
  String hours(int hours) => '$hours soat';
  @override
  String aDay(int hours) => '~1 kun';
  @override
  String days(int days) => '$days kun';
  @override
  String aboutAMonth(int days) => '~1 oy';
  @override
  String months(int months) => '$months oy';
  @override
  String aboutAYear(int year) => '~1 yil';
  @override
  String years(int years) => '$years yil';
  @override
  String wordSeparator() => ' ';
}

bool _registered = false;

/// Joriy ilova tiliga mos qisqa nisbiy vaqt ("5 daq", "2 soat", "3d" ...).
String agoShort(DateTime date, AppLang lang) {
  if (!_registered) {
    // `timeago` standart holda faqat `en_short`/`es_short`ni ro'yxatdan
    // o'tkazadi — `ru_short` bor-yo'qligi package ichida mavjud bo'lsa ham
    // ro'yxatga olinmagan, shu sabab ruscha ham jimgina inglizchaga
    // tushib qolardi.
    timeago.setLocaleMessages('ru_short', timeago.RuShortMessages());
    timeago.setLocaleMessages('uz_short', _UzShortMessages());
    _registered = true;
  }
  final locale = switch (lang) {
    AppLang.uz => 'uz_short',
    AppLang.ru => 'ru_short',
    AppLang.en => 'en_short',
  };
  return timeago.format(date, locale: locale);
}
