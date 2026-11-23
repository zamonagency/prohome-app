import 'package:intl/intl.dart';

import '../../l10n/strings.dart';

final _priceFmt = NumberFormat('#,##0', 'en_US');

String formatPrice(dynamic value) {
  final n = _toNum(value);
  if (n == null || n == 0) return '';
  return _priceFmt.format(n).replaceAll(',', ' ');
}

String compactPrice(dynamic value) {
  final n = _toNum(value);
  if (n == null || n == 0) return '—';
  if (n >= 999500000) return '${(n / 1000000000).toStringAsFixed(1)} mlrd';
  if (n >= 999500) return '${(n / 1000000).toStringAsFixed(1)} mln';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(0)} ming';
  return n.toStringAsFixed(0);
}

String money(
  dynamic usdValue, {
  required bool usd,
  double rate = 12900,
  AppLang lang = AppLang.uz,
}) {
  final n = _toNum(usdValue);
  if (n == null || n == 0) {
    return switch (lang) {
      AppLang.uz => 'Kelishilgan',
      AppLang.ru => 'По договорённости',
      AppLang.en => 'Negotiable',
    };
  }
  if (usd && n.abs() >= 1) {
    return '\$${_priceFmt.format(n.round()).replaceAll(',', ' ')}';
  }
  final sum = n * (rate <= 0 ? 12900 : rate);
  final currency = switch (lang) {
    AppLang.uz => 'so‘m',
    AppLang.ru => 'сум',
    AppLang.en => 'UZS',
  };
  return '${_priceFmt.format(sum.round()).replaceAll(',', ' ')} $currency';
}

String formatArea(dynamic value) {
  final n = _toNum(value);
  if (n == null || n == 0) return '';
  return '${n % 1 == 0 ? n.toInt() : n} m²';
}

String formatDate(String? iso) {
  if (iso == null || iso.isEmpty) return '';
  final d = DateTime.tryParse(iso);
  if (d == null) return '';
  return DateFormat('dd.MM.yyyy').format(d.toLocal());
}

String formatTime(String? iso) {
  if (iso == null || iso.isEmpty) return '';
  final d = DateTime.tryParse(iso);
  if (d == null) return '';
  return DateFormat('HH:mm').format(d.toLocal());
}

String formatDateTime(String? iso) {
  if (iso == null || iso.isEmpty) return '';
  final d = DateTime.tryParse(iso);
  if (d == null) return '';
  return DateFormat('dd.MM.yyyy HH:mm').format(d.toLocal());
}

num? _toNum(dynamic v) {
  if (v == null) return null;
  if (v is num) return v;
  var s = v.toString().replaceAll(RegExp(r'\s'), '');
  final commas = ','.allMatches(s).length;
  final isDecimalComma =
      commas == 1 && !s.contains('.') && s.length - s.lastIndexOf(',') - 1 != 3;
  s = isDecimalComma ? s.replaceAll(',', '.') : s.replaceAll(',', '');
  return num.tryParse(s.replaceAll(RegExp(r'[^0-9.\-]'), ''));
}

extension StringCap on String {
  String get capitalized =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}

String capitalizeWords(String v) => v
    .split(' ')
    .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
    .join(' ');

String cleanServerText(String v) => v
    .replaceAllMapped(
      RegExp(r'(\d+)-kunlik strike', caseSensitive: false),
      (m) => '${m[1]} kun ketma-ket',
    )
    .replaceAll(RegExp(r'\bstrike\b', caseSensitive: false), 'ketma-ketlik')
    .replaceAllMapped(
      RegExp(r"([A-Za-z])'([A-Za-z])"),
      (m) => '${m[1]}${'oOgG'.contains(m[1]!) ? '‘' : '’'}${m[2]}',
    );

String moneyUzsLabel(double rate) =>
    _priceFmt.format(rate.round()).replaceAll(',', ' ');

String formatPhoneDisplay(String raw) {
  final d = raw.replaceAll(RegExp(r'\D'), '');
  if (d.length == 12 && d.startsWith('998')) {
    return '+998 ${d.substring(3, 5)} ${d.substring(5, 8)} '
        '${d.substring(8, 10)} ${d.substring(10)}';
  }
  return raw;
}
