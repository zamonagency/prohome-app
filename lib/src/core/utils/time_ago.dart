import 'package:timeago/timeago.dart' as timeago;

import '../../l10n/strings.dart';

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

String agoShort(DateTime date, AppLang lang) {
  if (!_registered) {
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
