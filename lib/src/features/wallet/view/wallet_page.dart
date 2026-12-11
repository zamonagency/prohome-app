import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/constants/illustrations.dart';
import '../../../common/widgets/app_pressable.dart';
import '../../../common/widgets/paged_list.dart';
import '../../../common/widgets/state_views.dart';
import '../../../core/config/env.dart';
import '../../../core/utils/actions.dart';
import '../../../core/utils/formatters.dart';
import '../../auth/auth_controller.dart';
import '../wallet_model.dart';
import '../wallet_repository.dart';
import '../widgets/wallet_widgets.dart';
import 'wallet_sheets.dart';

final _boostDayCostProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(walletRepositoryProvider).boostCost(1),
);

class WalletPage extends ConsumerWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final authed = ref.watch(isAuthenticatedProvider);
    final wallet = ref.watch(walletProvider);

    Widget body;
    if (!authed) {
      body = EmptyView(
        imagePath: AppIllustrations.wallet,
        message: s('wallet.login_needed'),
        action: CupertinoButton(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(14),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          onPressed: () => context.push(Routes.login),
          child: Text(
            s('auth.login'),
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      );
    } else {
      body = wallet.when(
        loading: () => const LoadingView(),
        error: (e, _) =>
            ErrorView(error: e, onRetry: () => ref.invalidate(walletProvider)),
        data: (w) => w == null
            ? EmptyView(message: s('wallet.no_data'))
            : RefreshIndicator.adaptive(
                onRefresh: () async {
                  ref.invalidate(walletProvider);
                  ref.invalidate(_boostDayCostProvider);
                  await ref.read(walletProvider.future);
                },
                child: _WalletBody(wallet: w),
              ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(s('wallet.title'))),
      body: body,
    );
  }
}

class _WalletBody extends ConsumerWidget {
  const _WalletBody({required this.wallet});
  final Wallet wallet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final dayCost = ref.watch(_boostDayCostProvider).value;
    final cur = walletCurrencyLabel(wallet.currencyName, s.call);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        _BalanceCard(wallet: wallet),
        const SizedBox(height: 22),

        _SectionTitle(s('wallet.earn_title')),
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.border, width: 0.5),
          ),
          child: Column(
            children: [
              _AppleWayTile(
                icon: CupertinoIcons.flame_fill,
                iconColor: AppColors.accent,
                title: s('wallet.earn_daily'),
                subtitle: s('wallet.earn_daily_d'),
              ),
              const Divider(height: 0.5, indent: 56),
              _AppleWayTile(
                icon: CupertinoIcons.person_2_fill,
                iconColor: AppColors.primary,
                title: s('wallet.earn_invite'),
                subtitle: s('wallet.earn_invite_d'),
              ),
              const Divider(height: 0.5, indent: 56),
              _AppleWayTile(
                icon: CupertinoIcons.creditcard_fill,
                iconColor: AppColors.success,
                title: s('wallet.earn_topup'),
                subtitle: s('wallet.earn_topup_d'),
                onTap: () => showTopUpSheet(context),
              ),
              const Divider(height: 0.5, indent: 56),
              _AppleWayTile(
                icon: CupertinoIcons.gift_fill,
                iconColor: const Color(0xFFAF52DE),
                title: s('wallet.earn_signup'),
                subtitle: s('wallet.earn_signup_d'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _InviteCard(code: wallet.referralCode),
        const SizedBox(height: 12),
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.border, width: 0.5),
          ),
          child: _AppleWayTile(
            icon: CupertinoIcons.person_crop_circle_badge_checkmark,
            iconColor: AppColors.info,
            title: s('wallet.referrals'),
            subtitle: s('wallet.referrals_d'),
            onTap: () => context.push(Routes.walletReferrals),
          ),
        ),
        const SizedBox(height: 22),

        _SectionTitle(s('wallet.spend_title')),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.border.withValues(alpha: isDark ? 0.35 : 0.65),
              width: 0.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const TopBadge(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s('wallet.spend_boost'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: AppFontSize.body,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                s('wallet.spend_boost_d'),
                style: TextStyle(
                  color: context.muted,
                  fontSize: AppFontSize.footnote,
                ),
              ),
              // 0 yoki noma'lum bo'lsa "1 kun = tanga" chala chiqardi.
              if ((dayCost ?? 0) > 0) ...[
                const SizedBox(height: 10),
                Text(
                  '${s('wallet.per_day')} = ${formatPrice(dayCost)} $cur',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.accent,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: CupertinoButton(
                  color: context.groupedFill,
                  borderRadius: BorderRadius.circular(14),
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    context.push('${Routes.estates}?mine=1');
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        CupertinoIcons.square_list,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        s('wallet.my_listings'),
                        style: TextStyle(
                          color: context.primaryText,
                          fontWeight: FontWeight.w700,
                          fontSize: AppFontSize.subhead,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        Row(
          children: [
            Expanded(child: _SectionTitle(s('wallet.recent'))),
            if (wallet.recent.isNotEmpty)
              CupertinoButton(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 30),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  context.push(Routes.walletHistory);
                },
                child: Text(
                  s('common.view_all'),
                  style: TextStyle(
                    color: context.primaryText,
                    fontSize: AppFontSize.footnote,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        if (wallet.recent.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              s('wallet.no_tx'),
              style: TextStyle(color: context.muted),
            ),
          )
        else
          for (final tx in wallet.recent.take(5)) WalletTxTile(tx: tx),
      ],
    );
  }
}

class _BalanceCard extends ConsumerWidget {
  const _BalanceCard({required this.wallet});
  final Wallet wallet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    const onCard = Colors.white;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(AppTheme.radius + 4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s('wallet.balance'),
            style: TextStyle(color: onCard.withValues(alpha: 0.85)),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Icon(
                CupertinoIcons.money_dollar_circle_fill,
                color: coinColor,
                size: 30,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatPrice(wallet.balance),
                    style: const TextStyle(
                      color: onCard,
                      fontSize: AppFontSize.hero,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  walletCurrencyLabel(wallet.currencyName, s.call),
                  style: const TextStyle(
                    color: onCard,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _chip('${wallet.currentStreak} ${s('wallet.streak')}'),
              _chip('${s('wallet.record')}: ${wallet.longestStreak}'),
              if (wallet.voucherBalance > 0)
                _chip(
                  '${s('wallet.voucher')}: ${formatPrice(wallet.voucherBalance)}',
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: CupertinoButton(
                    color: onCard,
                    borderRadius: BorderRadius.circular(13),
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      showTopUpSheet(context);
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          CupertinoIcons.plus,
                          size: 16,
                          color: AppColors.primaryDeep,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          s('wallet.topup'),
                          style: const TextStyle(
                            color: AppColors.primaryDeep,
                            fontWeight: FontWeight.w700,
                            fontSize: AppFontSize.subhead,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: CupertinoButton(
                    color: onCard.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(13),
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      context.push(Routes.walletHistory);
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          CupertinoIcons.doc_plaintext,
                          size: 16,
                          color: onCard,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          s('wallet.history'),
                          style: const TextStyle(
                            color: onCard,
                            fontWeight: FontWeight.w700,
                            fontSize: AppFontSize.subhead,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: AppFontSize.caption,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _InviteCard extends ConsumerWidget {
  const _InviteCard({required this.code});
  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (code.isEmpty) return const SizedBox.shrink();
    final s = ref.watch(stringsProvider);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.25),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s('wallet.invite_title'),
            style: TextStyle(
              color: context.muted,
              fontSize: AppFontSize.footnote,
            ),
          ),
          const SizedBox(height: 4),
          SelectableText(
            code,
            style: const TextStyle(
              fontSize: AppFontSize.title1,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: CupertinoButton(
                    color: context.groupedFill,
                    borderRadius: BorderRadius.circular(13),
                    padding: EdgeInsets.zero,
                    onPressed: () async {
                      unawaited(HapticFeedback.lightImpact());
                      await Clipboard.setData(ClipboardData(text: code));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(s('wallet.copied'))),
                        );
                      }
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          CupertinoIcons.doc_on_doc,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          s('wallet.copy'),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: AppFontSize.subhead,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: CupertinoButton(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(13),
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      shareText(
                        '${s('wallet.invite_text')} $code\n'
                        '${Env.webBaseUrl}/register?ref=$code',
                      );
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          CupertinoIcons.share,
                          size: 16,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          s('wallet.invite'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: AppFontSize.subhead,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AppleWayTile extends StatelessWidget {
  const _AppleWayTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.onTap,
  });
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              onTap!();
            },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: iconColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: Colors.white, size: 17),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: AppFontSize.subhead,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: context.muted,
                      fontSize: AppFontSize.caption,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(
                CupertinoIcons.chevron_right,
                size: 14,
                color: CupertinoColors.systemGrey3,
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 0, 2, 10),
    child: Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w800,
        fontSize: AppFontSize.headline,
      ),
    ),
  );
}

class WalletHistoryPage extends ConsumerWidget {
  const WalletHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(s('wallet.history'))),
      body: AppPagedList<WalletTx>(
        fetch: (page) =>
            ref.read(walletRepositoryProvider).transactions(page: page),
        itemBuilder: (_, tx, _) => WalletTxTile(tx: tx),
        emptyIcon: CupertinoIcons.doc_text_fill,
        emptyMessage: s('wallet.no_tx'),
      ),
    );
  }
}
