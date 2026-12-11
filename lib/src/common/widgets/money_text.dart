import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/settings_controller.dart';
import '../../core/utils/formatters.dart';

class MoneyText extends ConsumerWidget {
  const MoneyText(this.value, {super.key, this.style})
    : inUzs = false,
      keepSum = false,
      currency = 'UZS';

  const MoneyText.uzs(this.value, {super.key, this.style})
    : inUzs = true,
      keepSum = false,
      currency = 'UZS';

  /// Xizmat haqi (ish byudjeti) — so'mda qoldiriladi, dollarga
  /// aylantirilmaydi: 55 555 so'm "$4" bo'lib ko'rinardi.
  const MoneyText.sum(
    this.value, {
    super.key,
    this.style,
    this.currency = 'UZS',
  }) : inUzs = true,
       keepSum = true;

  final dynamic value;
  final TextStyle? style;

  final bool inUzs;
  final bool keepSum;

  /// [MoneyText.sum] uchun: xizmat haqi qaysi valyutada kiritilgan.
  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final rate = s.usdRate <= 0 ? 12900 : s.usdRate;
    final n = value is num ? value as num : num.tryParse('$value');
    if (keepSum && n != null) {
      return Text(
        servicePriceOf(n, currency, s),
        style: style,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
    return Text(
      money(
        inUzs && n != null ? n / rate : value,
        usd: s.currency == AppCurrency.usd,
        rate: s.usdRate,
        lang: s.lang,
      ),
      style: style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

String moneyOf(dynamic value, AppSettings s) => money(
  value,
  usd: s.currency == AppCurrency.usd,
  rate: s.usdRate,
  lang: s.lang,
);

String moneyUzsOf(num sum, AppSettings s) {
  final rate = s.usdRate <= 0 ? 12900 : s.usdRate;
  return moneyOf(sum / rate, s);
}

String sumOf(num sum, AppSettings s) => money(
  sum / (s.usdRate <= 0 ? 12900 : s.usdRate),
  usd: false,
  rate: s.usdRate,
  lang: s.lang,
);

String priceOf(num value, String currency, AppSettings s) =>
    currency.toUpperCase() == 'UZS' ? moneyUzsOf(value, s) : moneyOf(value, s);

String servicePriceOf(num value, String currency, AppSettings s) =>
    currency.toUpperCase() == 'USD' ? moneyOf(value, s) : sumOf(value, s);
