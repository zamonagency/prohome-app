import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/paged_list.dart';
import '../../../core/utils/formatters.dart';
import '../wallet_model.dart';
import '../wallet_repository.dart';

/// Mening taklif kodim bilan ro'yxatdan o'tganlar.
class ReferralsPage extends ConsumerWidget {
  const ReferralsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(s('wallet.referrals'))),
      body: AppPagedList<Referral>(
        fetch: (page) =>
            ref.read(walletRepositoryProvider).referrals(page: page),
        itemBuilder: (context, r, _) {
          final name = r.firstName.isEmpty
              ? s('wallet.referral_unnamed')
              : r.firstName;
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.border, width: 0.5),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                  child: Text(
                    name.characters.first.toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  formatDate(r.joinedAt),
                  style: TextStyle(
                    color: context.muted,
                    fontSize: AppFontSize.caption,
                  ),
                ),
              ],
            ),
          );
        },
        emptyIcon: CupertinoIcons.person_2,
        emptyMessage: s('wallet.referrals_empty'),
      ),
    );
  }
}
