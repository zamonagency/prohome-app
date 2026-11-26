import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/common.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/strings.dart';
import '../wallet_model.dart';
import '../wallet_repository.dart';
import '../widgets/wallet_widgets.dart';

void _toast(BuildContext context, String msg) {
  final s = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(stringsProvider);
  showCupertinoDialog(
    context: context,
    builder: (ctx) => CupertinoAlertDialog(
      title: Text(s('common.success')),
      content: Text(msg),
      actions: [
        CupertinoDialogAction(
          isDefaultAction: true,
          child: const Text('OK'),
          onPressed: () => Navigator.of(ctx).pop(),
        ),
      ],
    ),
  );
}

Future<void> showTopUpSheet(BuildContext context) => showModalBottomSheet(
  useRootNavigator: true,
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => const _TopUpSheet(),
);

Future<bool> showBoostSheet(
  BuildContext context, {
  required BoostTarget target,
  required int entityId,
  String? boostedUntil,
}) async =>
    await showModalBottomSheet<bool>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _BoostSheet(
        target: target,
        entityId: entityId,
        boostedUntil: boostedUntil,
      ),
    ) ??
    false;

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: children,
          ),
        ),
      ),
    );
  }
}

class _TopUpSheet extends ConsumerStatefulWidget {
  const _TopUpSheet();

  @override
  ConsumerState<_TopUpSheet> createState() => _TopUpSheetState();
}

class _TopUpSheetState extends ConsumerState<_TopUpSheet> with FieldErrors {
  static const _presets = [100, 300, 500, 1000];
  final _amount = TextEditingController(text: '100');
  final _note = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final s = ref.read(stringsProvider);
    final amount = int.tryParse(_amount.text.trim()) ?? 0;
    if (amount < 1) {
      showFieldError(_amount, s('wallet.enter_amount'));
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(walletRepositoryProvider)
          .requestTopUp(amount, note: _note.text.trim());
      if (!mounted) return;
      Navigator.pop(context);
      _toast(context, s('wallet.topup_sent'));
    } on ApiException catch (e) {
      if (mounted) unawaited(showAppErrorDialog(context, e.message));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final currency = ref.watch(walletProvider).value?.currencyName ?? '';
    final current = int.tryParse(_amount.text.trim());
    return _SheetFrame(
      children: [
        Text(
          s('wallet.topup_title'),
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: AppFontSize.title3,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          s('wallet.topup_hint'),
          style: TextStyle(
            color: context.muted,
            fontSize: AppFontSize.footnote,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in _presets)
              AppleFilterChip(
                dense: true,
                label: '${formatPrice(p)} $currency',
                selected: current == p,
                onTap: () => setState(() => _amount.text = '$p'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _amount,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          textInputAction: TextInputAction.next,
          onChanged: (_) {
            clearFieldError(_amount);
            setState(() {});
          },
          decoration: InputDecoration(
            errorText: errorOf(_amount),
            labelText: s('wallet.amount'),
            suffixText: currency,
            prefixIcon: const Icon(
              CupertinoIcons.money_dollar_circle_fill,
              color: coinColor,
            ),
          ),
        ),
        if ((ref.watch(walletProvider).value?.coinPriceUzs ?? 0) > 0 &&
            (current ?? 0) > 0) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              s('wallet.to_pay').replaceAll(
                '{sum}',
                formatPrice(
                  (current! * ref.watch(walletProvider).value!.coinPriceUzs!)
                      .round(),
                ),
              ),
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        TextField(
          controller: _note,
          maxLines: 2,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(labelText: s('wallet.note')),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: CupertinoButton(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(14),
            padding: EdgeInsets.zero,
            onPressed: _busy ? null : _send,
            child: _busy
                ? const CupertinoActivityIndicator(color: Colors.white)
                : Text(
                    s('wallet.send'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: AppFontSize.callout,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _BoostSheet extends ConsumerStatefulWidget {
  const _BoostSheet({
    required this.target,
    required this.entityId,
    this.boostedUntil,
  });
  final BoostTarget target;
  final int entityId;
  final String? boostedUntil;

  @override
  ConsumerState<_BoostSheet> createState() => _BoostSheetState();
}

class _BoostSheetState extends ConsumerState<_BoostSheet> {
  static const _options = [1, 3, 7, 14, 30];
  int _days = 1;
  int? _cost;
  bool _loadingCost = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadCost();
  }

  Future<void> _loadCost() async {
    final days = _days;
    setState(() => _loadingCost = true);
    try {
      final cost = await ref.read(walletRepositoryProvider).boostCost(days);
      if (mounted && days == _days) setState(() => _cost = cost);
    } on ApiException catch (e) {
      if (mounted) unawaited(showAppErrorDialog(context, e.message));
    } finally {
      if (mounted && days == _days) setState(() => _loadingCost = false);
    }
  }

  Future<void> _pay() async {
    final s = ref.read(stringsProvider);
    final currency = ref.read(walletProvider).value?.currencyName ?? '';
    // Pullik amal — tasodifiy ikki marta bosishdan himoya: aniq tasdiq.
    final ok = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(s('wallet.boost_confirm_title')),
        content: Text(
          s('wallet.boost_confirm_body')
              .replaceAll('{cost}', '${formatPrice(_cost)} $currency')
              .replaceAll('{days}', '$_days'),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s('common.cancel')),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s('wallet.pay')),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(walletRepositoryProvider)
          .boost(widget.target, widget.entityId, _days);
      ref.invalidate(walletProvider);
      if (!mounted) return;
      Navigator.pop(context, true);
      _toast(context, s('wallet.boost_done'));
    } on ApiException catch (e) {
      if (mounted) unawaited(showAppErrorDialog(context, e.message));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final wallet = ref.watch(walletProvider).value;
    final currency = wallet?.currencyName ?? '';
    final balance = wallet?.balance ?? 0;
    final enough = _cost != null && balance >= _cost!;
    final active = isBoostActiveText(widget.boostedUntil);

    return _SheetFrame(
      children: [
        Row(
          children: [
            const Icon(CupertinoIcons.bolt_fill, color: AppColors.accent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                s('wallet.boost_title'),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: AppFontSize.title3,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          s('wallet.spend_boost_d'),
          style: TextStyle(
            color: context.muted,
            fontSize: AppFontSize.footnote,
          ),
        ),
        if (active != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${s('wallet.active_until')} $active\n${s('wallet.extends')}',
              style: const TextStyle(fontSize: AppFontSize.footnote),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text(
          s('wallet.boost_days'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final d in _options)
              AppleFilterChip(
                dense: true,
                label: '$d ${s('wallet.days')}',
                selected: _days == d,
                onTap: () {
                  setState(() => _days = d);
                  _loadCost();
                },
              ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border.all(color: context.border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              _row(
                s('wallet.cost'),
                _loadingCost || _cost == null
                    ? '…'
                    : '${formatPrice(_cost)} $currency',
                bold: true,
              ),
              const SizedBox(height: 6),
              _row(s('wallet.balance'), '${formatPrice(balance)} $currency'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (!_loadingCost && _cost != null && !enough) ...[
          Text(
            s('wallet.not_enough'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.danger),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: CupertinoButton(
              color: context.groupedFill,
              borderRadius: BorderRadius.circular(14),
              padding: EdgeInsets.zero,
              onPressed: () {
                Navigator.pop(context);
                showTopUpSheet(context);
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    CupertinoIcons.plus,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    s('wallet.topup'),
                    style: TextStyle(
                      color: context.primaryText,
                      fontWeight: FontWeight.w700,
                      fontSize: AppFontSize.body,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ] else
          SizedBox(
            width: double.infinity,
            height: 50,
            child: CupertinoButton(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(14),
              padding: EdgeInsets.zero,
              onPressed: _busy || _loadingCost || !enough ? null : _pay,
              child: _busy
                  ? const CupertinoActivityIndicator(color: Colors.white)
                  : Text(
                      s('wallet.pay'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: AppFontSize.callout,
                      ),
                    ),
            ),
          ),
      ],
    );
  }

  Widget _row(String label, String value, {bool bold = false}) => Row(
    children: [
      Expanded(
        child: Text(label, style: TextStyle(color: context.muted)),
      ),
      Text(
        value,
        style: TextStyle(
          fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          fontSize: bold ? 16 : 14,
        ),
      ),
    ],
  );
}

String? isBoostActiveText(String? boostedUntil) {
  final t = DateTime.tryParse(boostedUntil ?? '');
  if (t == null || !t.isAfter(DateTime.now())) return null;
  return formatDateTime(boostedUntil);
}

class OwnerBoostBar extends ConsumerWidget {
  const OwnerBoostBar({
    super.key,
    required this.target,
    required this.entityId,
    this.boostedUntil,
    required this.onBoosted,
  });
  final BoostTarget target;
  final int entityId;
  final String? boostedUntil;
  final VoidCallback onBoosted;

  String _label(AppStrings s) {
    final until = DateTime.tryParse(boostedUntil ?? '')?.toLocal();
    final now = DateTime.now();
    if (until == null || !until.isAfter(now)) return s('wallet.boost');
    final left = until.difference(now).inHours ~/ 24;
    final tail = left == 0
        ? s('account.boost_last_day')
        : s('account.boost_days_left').replaceAll('{n}', '$left');
    return '${s('wallet.boost')} · $tail';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 16, context.bottomBarPadding),
      child: SizedBox(
        height: 50,
        child: CupertinoButton(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(14),
          padding: EdgeInsets.zero,
          onPressed: () async {
            unawaited(HapticFeedback.lightImpact());
            final done = await showBoostSheet(
              context,
              target: target,
              entityId: entityId,
              boostedUntil: boostedUntil,
            );
            if (done) onBoosted();
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                CupertinoIcons.bolt_fill,
                size: 18,
                color: Colors.white,
              ),
              const SizedBox(width: 8),
              Text(
                _label(s),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: AppFontSize.callout,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
