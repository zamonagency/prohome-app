import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/app_pressable.dart';
import '../../../core/utils/formatters.dart';
import '../wallet_model.dart';
import '../wallet_repository.dart';

const coinColor = Color(0xFFFFB800);

class WalletBalanceChip extends ConsumerWidget {
  const WalletBalanceChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletProvider).value;
    if (wallet == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: AppPressable(
        onTap: () => context.push(Routes.wallet),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: coinColor.withValues(alpha: 0.14),
            shape: const StadiumBorder(),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  CupertinoIcons.money_dollar_circle_fill,
                  size: 18,
                  color: coinColor,
                ),
                const SizedBox(width: 5),
                Text(
                  formatPrice(wallet.balance),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: AppFontSize.footnote,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TopBadge extends StatelessWidget {
  const TopBadge({super.key, this.dense = false});
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 6 : 8,
        vertical: dense ? 2 : 3,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF8A3D), Color(0xFFFF5A3D)],
        ),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            CupertinoIcons.flame_fill,
            size: dense ? 11 : 13,
            color: Colors.white,
          ),
          const SizedBox(width: 2),
          Text(
            'TOP',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: dense ? 10 : 11,
            ),
          ),
        ],
      ),
    );
  }
}

class WalletTxTile extends ConsumerWidget {
  const WalletTxTile({super.key, required this.tx});
  final WalletTx tx;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final (icon, key) = switch (tx.type) {
      WalletTxType.signup => (CupertinoIcons.gift_fill, 'wallet.tx_signup'),
      WalletTxType.referral => (
        CupertinoIcons.person_badge_plus_fill,
        'wallet.tx_referral',
      ),
      WalletTxType.daily => (CupertinoIcons.flame_fill, 'wallet.tx_daily'),
      WalletTxType.topup => (CupertinoIcons.creditcard_fill, 'wallet.tx_topup'),
      WalletTxType.boost => (CupertinoIcons.bolt_fill, 'wallet.tx_boost'),
      WalletTxType.admin => (
        CupertinoIcons.slider_horizontal_3,
        'wallet.tx_admin',
      ),
      WalletTxType.other => (
        CupertinoIcons.arrow_right_arrow_left,
        'wallet.tx_other',
      ),
    };
    final color = tx.isCredit ? AppColors.success : AppColors.danger;
    final title = s(key);
    final desc = cleanServerText(tx.description ?? '', s.lang).trim();
    // Server tavsifi ko'pincha sarlavhaning o'zi ("Kunlik bonus") — takrorlamaymiz.
    final showDesc =
        desc.isNotEmpty && desc.toLowerCase() != title.trim().toLowerCase();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.12),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: AppFontSize.subhead,
        ),
      ),
      // Tavsif uzun bo'lsa ham sana kesilib qolmasin: alohida qatorda.
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showDesc)
            Text(
              desc,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: AppFontSize.caption,
                color: context.muted,
              ),
            ),
          Text(
            formatDateTime(tx.createdAt),
            style: TextStyle(
              fontSize: AppFontSize.caption,
              color: context.muted,
            ),
          ),
        ],
      ),
      trailing: Text(
        '${tx.isCredit ? '+' : ''}${formatPrice(tx.amount)}',
        style: TextStyle(
          fontWeight: FontWeight.w800,
          color: color,
          fontSize: AppFontSize.body,
        ),
      ),
    );
  }
}
