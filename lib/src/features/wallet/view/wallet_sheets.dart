import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings_controller.dart';
import '../../../l10n/strings.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/common.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/formatters.dart';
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
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => const _TopUpSheet(),
);

/// Muvaffaqiyatli bo'lsa `true` — chaqiruvchi ro'yxat/detailni yangilashi mumkin.
Future<bool> showBoostSheet(
  BuildContext context, {
  required BoostTarget target,
  required int entityId,
  String? boostedUntil,
}) async =>
    await showModalBottomSheet<bool>(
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

// ─── To'ldirish ─────────────────────────────────────────────────────────────
class _TopUpSheet extends ConsumerStatefulWidget {
  const _TopUpSheet();

  @override
  ConsumerState<_TopUpSheet> createState() => _TopUpSheetState();
}

class _TopUpSheetState extends ConsumerState<_TopUpSheet> {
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
      showAppErrorDialog(context, s('wallet.enter_amount'));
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
      if (mounted) showAppErrorDialog(context, e.message);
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
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        const SizedBox(height: 6),
        Text(
          s('wallet.topup_hint'),
          style: TextStyle(color: context.muted, fontSize: 13),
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
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: s('wallet.amount'),
            suffixText: currency,
            prefixIcon: const Icon(
              CupertinoIcons.money_dollar_circle_fill,
              color: coinColor,
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _note,
          maxLines: 2,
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
                ? const CupertinoActivityIndicator(
                    color: Colors.white,
                    radius: 10,
                  )
                : Text(
                    s('wallet.send'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

// ─── Tepaga chiqarish (boost) ───────────────────────────────────────────────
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
  int _days = 7;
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
      // Foydalanuvchi bu orada boshqa kunni tanlagan bo'lsa — eski javob kerak emas.
      if (mounted && days == _days) setState(() => _cost = cost);
    } on ApiException catch (e) {
      if (mounted) showAppErrorDialog(context, e.message);
    } finally {
      if (mounted && days == _days) setState(() => _loadingCost = false);
    }
  }

  Future<void> _pay() async {
    final s = ref.read(stringsProvider);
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
      if (mounted) showAppErrorDialog(context, e.message);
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
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          s('wallet.spend_boost_d'),
          style: TextStyle(color: context.muted, fontSize: 13),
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
              style: const TextStyle(fontSize: 13),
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
              color: context.isDark
                  ? const Color(0xFF2C2C2E)
                  : const Color(0xFFF2F2F7),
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
                      fontSize: 15,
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
                  ? const CupertinoActivityIndicator(
                      color: Colors.white,
                      radius: 10,
                    )
                  : Text(
                      s('wallet.pay'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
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

/// Boost hali amal qilayotgan bo'lsa — tugash vaqti matni, aks holda `null`.
String? isBoostActiveText(String? boostedUntil) {
  final t = DateTime.tryParse(boostedUntil ?? '');
  if (t == null || !t.isAfter(DateTime.now())) return null;
  return formatDateTime(boostedUntil);
}

/// Kontent egasi uchun pastki panel — coin bilan "tepaga chiqarish".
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

  /// Faol boost bo'lsa — "Tepaga chiqarish · 3 kun qoldi".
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
            HapticFeedback.lightImpact();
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
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
