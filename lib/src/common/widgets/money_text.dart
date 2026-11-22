import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/settings_controller.dart';
import '../../core/utils/formatters.dart';

class MoneyText extends ConsumerWidget {
  const MoneyText(this.value, {super.key, this.style}) : inUzs = false;

  const MoneyText.uzs(this.value, {super.key, this.style}) : inUzs = true;

  final dynamic value;
  final TextStyle? style;

  final bool inUzs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final rate = s.usdRate <= 0 ? 12900 : s.usdRate;
    final n = value is num ? value as num : num.tryParse('$value');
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
