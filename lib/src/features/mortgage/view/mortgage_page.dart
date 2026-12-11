import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/app_back_button.dart';
import '../../../common/widgets/common.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/thousands_formatter.dart';
import '../../../l10n/strings.dart';
import '../mortgage_repository.dart';

/// Ipoteka kalkulyatori. [listingId] — faol sotuv e'loni (narxini server
/// so'mga o'girib beradi), [price] — tayyor narx, so'mda.
class MortgagePage extends ConsumerStatefulWidget {
  const MortgagePage({super.key, this.listingId, this.price});
  final int? listingId;
  final int? price;

  @override
  ConsumerState<MortgagePage> createState() => _MortgagePageState();
}

class _MortgagePageState extends ConsumerState<MortgagePage> {
  late final _price = TextEditingController(
    text: (widget.price ?? 0) > 0 ? groupThousands('${widget.price}') : '',
  );
  final _down = TextEditingController();
  final _rate = TextEditingController();

  /// Server qabul qiladigan eng katta narx, so'mda.
  static const _maxPrice = 1000000000000;

  MortgageOptions? _options;

  /// `null` — boshlang'ich to'lov qo'lda, summa bilan kiritilgan.
  double? _downPercent = 15;
  int _years = 20;

  /// Narx maydoni hali e'londan olinmagan: hisob e'lon ID'si bilan so'raladi.
  late bool _useListing = widget.listingId != null && widget.price == null;

  MortgageResult? _result;
  String? _error;

  /// Server/tarmoq xatosi — qayta urinish foydali (noto'g'ri kiritishda emas).
  bool _canRetry = false;
  bool _loading = false;
  bool _showSchedule = false;

  Timer? _debounce;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_init());
  }

  Future<void> _init() async {
    setState(() => _loading = true);
    final o = await ref.read(mortgageOptionsProvider.future);
    if (!mounted) return;
    setState(() {
      _options = o;
      _downPercent = o.downPercent;
      _years = (o.termMonths / 12).round().clamp(1, _maxYears(o));
      if (o.rate != null && _rate.text.isEmpty) _rate.text = _num(o.rate!);
    });
    await _calculate();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _price.dispose();
    _down.dispose();
    _rate.dispose();
    super.dispose();
  }

  int _maxYears(MortgageOptions? o) =>
      ((o?.maxTermMonths ?? 360) ~/ 12).clamp(1, 50);

  static String _num(double v) =>
      v == v.roundToDouble() ? '${v.toInt()}' : '$v';

  void _schedule() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), _calculate);
  }

  Future<void> _calculate() async {
    _debounce?.cancel();
    // Standart qiymatlar kelguncha noto'g'ri stavka bilan hisoblamaymiz.
    if (_options == null) return;
    final id = ++_request;
    final s = ref.read(stringsProvider);
    final price = int.tryParse(digitsOf(_price.text)) ?? 0;
    final down = int.tryParse(digitsOf(_down.text)) ?? 0;
    final rate = double.tryParse(_rate.text.trim().replaceAll(',', '.'));

    String? problem;
    if (!_useListing && price <= 0) {
      problem = '';
    } else if (!_useListing && price > _maxPrice) {
      problem = s('mortgage.err_price');
    } else if (rate != null && (rate < 0 || rate > 100)) {
      problem = s('mortgage.err_rate');
    } else if (!_useListing && _downPercent == null && down > price) {
      problem = s('mortgage.err_down');
    }
    if (problem != null) {
      setState(() {
        _result = null;
        _loading = false;
        _error = problem!.isEmpty ? null : problem;
        _canRetry = false;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final r = await ref
          .read(mortgageRepositoryProvider)
          .calculate(
            listingId: widget.listingId,
            price: _useListing ? null : price,
            downAmount: _downPercent == null ? down : null,
            downPercent: _downPercent,
            termMonths: _years * 12,
            // Standart stavka yuborilmaydi — shunda server uning bank
            // manbasini ham qaytaradi.
            rate: rate == _options?.rate ? null : rate,
          );
      if (!mounted || id != _request) return;
      setState(() {
        _result = r;
        _loading = false;
        if (_useListing) {
          _price.text = groupThousands('${r.price.round()}');
          _useListing = false;
        }
        if (_downPercent != null) {
          _down.text = groupThousands('${r.downPayment.round()}');
        }
      });
    } on ApiException catch (e) {
      if (!mounted || id != _request) return;
      setState(() {
        _result = null;
        _loading = false;
        // E'lon topilmasa, narxni qo'lda kiritish mumkin.
        _useListing = _useListing && e.statusCode != 404;
        _canRetry = e.isNetwork || e.isServer || e.isTimeout;
        // Server tekshiruvi maydon nomini inglizcha qaytaradi
        // ("propertyPrice must …") — uni foydalanuvchiga ko'rsatmaymiz.
        _error = e.message.contains(' must ')
            ? s('mortgage.err_failed')
            : e.message;
      });
    } catch (_) {
      if (!mounted || id != _request) return;
      setState(() {
        _result = null;
        _loading = false;
        _error = s('mortgage.err_failed');
        _canRetry = true;
      });
    }
  }

  String _sum(num v, AppStrings s) =>
      '${v.round() == 0 ? '0' : formatPrice(v.round())} ${s('mortgage.sum')}';

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final r = _result;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(s('mortgage.title')),
      ),
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverList.list(
              children: [
                _resultCard(s),
                const SizedBox(height: 18),
                _label(s('mortgage.price')),
                _field(
                  _price,
                  suffix: s('mortgage.sum'),
                  money: true,
                  onChanged: () {
                    _useListing = false;
                    _schedule();
                  },
                ),
                const SizedBox(height: 16),
                _label(s('mortgage.down')),
                _field(
                  _down,
                  suffix: s('mortgage.sum'),
                  money: true,
                  onChanged: () {
                    setState(() => _downPercent = null);
                    _schedule();
                  },
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final p
                        in (_options ?? const MortgageOptions()).downPresets)
                      AppleFilterChip(
                        label: '${_num(p)}%',
                        selected: _downPercent == p,
                        onTap: () {
                          setState(() => _downPercent = p);
                          _calculate();
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _label(s('mortgage.term'))),
                    Text(
                      s('mortgage.years_n').replaceAll('{n}', '$_years'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                Slider.adaptive(
                  value: _years.toDouble(),
                  min: 1,
                  max: _maxYears(_options).toDouble(),
                  divisions: (_maxYears(_options) - 1).clamp(1, 50),
                  activeColor: AppColors.primary,
                  semanticFormatterCallback: (v) =>
                      s('mortgage.years_n').replaceAll('{n}', '${v.round()}'),
                  onChanged: (v) {
                    if (v.round() == _years) return;
                    HapticFeedback.selectionClick();
                    setState(() => _years = v.round());
                    _schedule();
                  },
                ),
                const SizedBox(height: 10),
                _label(s('mortgage.rate')),
                _field(
                  _rate,
                  suffix: '%',
                  // Bo'sh qolsa server standart stavka bilan hisoblaydi.
                  hint: _options?.rate == null ? '' : _num(_options!.rate!),
                  onChanged: _schedule,
                ),
                const SizedBox(height: 10),
                Text(
                  _note(s),
                  style: TextStyle(
                    color: context.muted,
                    fontSize: AppFontSize.caption,
                    height: 1.4,
                  ),
                ),
                if (r != null && r.schedule.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  CupertinoButton(
                    color: context.groupedFill,
                    borderRadius: BorderRadius.circular(14),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      setState(() => _showSchedule = !_showSchedule);
                    },
                    child: Row(
                      children: [
                        const Icon(
                          CupertinoIcons.calendar,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            s('mortgage.schedule'),
                            style: TextStyle(
                              color: context.primaryText,
                              fontWeight: FontWeight.w700,
                              fontSize: AppFontSize.subhead,
                            ),
                          ),
                        ),
                        Icon(
                          _showSchedule
                              ? CupertinoIcons.chevron_up
                              : CupertinoIcons.chevron_down,
                          size: 16,
                          color: context.muted,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (_showSchedule && r != null)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              sliver: SliverList.separated(
                itemCount: r.schedule.length,
                separatorBuilder: (_, _) =>
                    Divider(height: 0.5, color: context.hairline),
                itemBuilder: (_, i) => _PaymentRow(p: r.schedule[i], s: s),
              ),
            ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 28 + MediaQuery.viewPaddingOf(context).bottom,
            ),
          ),
        ],
      ),
    );
  }

  String _note(AppStrings s) {
    final ref = _result?.reference;
    final source = ref == null || ref.bank.isEmpty
        ? ''
        : '${s('mortgage.rate_source').replaceAll('{bank}', ref.bank).replaceAll('{product}', ref.product).replaceAll('{date}', formatDate(ref.checkedOn))}\n';
    return '$source${s('mortgage.disclaimer')}';
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(left: 2, bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: AppFontSize.subhead,
      ),
    ),
  );

  Widget _field(
    TextEditingController c, {
    required String suffix,
    required VoidCallback onChanged,
    bool money = false,
    String hint = '0',
  }) => TextField(
    controller: c,
    keyboardType: TextInputType.numberWithOptions(decimal: !money),
    textInputAction: TextInputAction.done,
    inputFormatters: money
        ? [const ThousandsFormatter(), LengthLimitingTextInputFormatter(19)]
        : [
            FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
            LengthLimitingTextInputFormatter(5),
          ],
    onChanged: (_) => onChanged(),
    style: const TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: AppFontSize.body,
    ),
    decoration: InputDecoration(hintText: hint, suffixText: suffix),
  );

  Widget _resultCard(AppStrings s) {
    final r = _result;
    const onCard = Colors.white;
    final soft = onCard.withValues(alpha: 0.85);
    Widget line(String label, num value) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: soft, fontSize: AppFontSize.footnote),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                _sum(value, s),
                style: const TextStyle(
                  color: onCard,
                  fontWeight: FontWeight.w700,
                  fontSize: AppFontSize.footnote,
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(AppTheme.radius + 4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s('mortgage.monthly'),
                  style: TextStyle(color: soft),
                ),
              ),
              if (_loading)
                const CupertinoActivityIndicator(color: onCard, radius: 9),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              r == null ? '—' : _sum(r.monthly, s),
              style: const TextStyle(
                color: onCard,
                fontSize: AppFontSize.title1,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          if (r != null) ...[
            const SizedBox(height: 4),
            line(s('mortgage.loan'), r.principal),
            line(s('mortgage.overpay'), r.totalInterest),
            line(s('mortgage.total'), r.totalCost),
          ] else if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: onCard)),
            if (!_loading && _canRetry)
              Align(
                alignment: Alignment.centerLeft,
                child: CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: _calculate,
                  child: Text(
                    s('common.retry'),
                    style: const TextStyle(
                      color: onCard,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ] else if (!_loading) ...[
            const SizedBox(height: 8),
            Text(s('mortgage.enter_price'), style: TextStyle(color: soft)),
          ],
        ],
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.p, required this.s});
  final MortgagePayment p;
  final AppStrings s;

  static String _n(num v) => v.round() == 0 ? '0' : formatPrice(v.round());

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(
      color: context.muted,
      fontSize: AppFontSize.caption,
      height: 1.4,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: MediaQuery.textScalerOf(context).scale(34),
            child: Text(
              '${p.month}',
              style: TextStyle(
                color: context.muted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_n(p.payment)} ${s('mortgage.sum')}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '${s('mortgage.principal_part')}: ${_n(p.principal)} · '
                  '${s('mortgage.interest_part')}: ${_n(p.interest)}',
                  style: muted,
                ),
                Text(
                  '${s('mortgage.remaining')}: ${_n(p.remaining)}',
                  style: muted,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
