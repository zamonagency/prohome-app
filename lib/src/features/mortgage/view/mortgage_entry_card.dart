import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/common.dart';

/// E'lon va xonadon sahifasidagi "Ipoteka kalkulyatori" havolasi.
class MortgageEntryCard extends ConsumerWidget {
  const MortgageEntryCard({super.key, this.listingId, this.price});
  final int? listingId;

  /// So'mda.
  final num? price;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return AppPressable(
      onTap: () => context.push(
        Routes.mortgageFor(listingId: listingId, price: price?.round()),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.hairline, width: 0.5),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                CupertinoIcons.percent,
                color: AppColors.primary,
                size: 19,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s('mortgage.title'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: AppFontSize.subhead,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    s('mortgage.entry_d'),
                    style: TextStyle(
                      fontSize: AppFontSize.caption,
                      color: context.muted,
                    ),
                  ),
                ],
              ),
            ),
            Icon(CupertinoIcons.chevron_right, size: 16, color: context.muted),
          ],
        ),
      ),
    );
  }
}
