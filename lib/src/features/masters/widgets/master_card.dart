import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/app_network_image.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/favorite_button.dart';
import '../../../common/widgets/money_text.dart';
import '../../favorites/favorites_controller.dart';
import '../../wallet/widgets/wallet_widgets.dart';
import '../master_model.dart';

Widget _avatar(Master master, {double? width, double? height}) {
  if (!master.hasAvatar) {
    return Image.asset(
      master.defaultAvatarAsset,
      width: width,
      height: height,
      fit: BoxFit.cover,
    );
  }
  return AppNetworkImage(raw: master.avatar, width: width, height: height);
}

class MasterCard extends ConsumerWidget {
  const MasterCard({super.key, required this.master});
  final Master master;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return AppPressable(
      onTap: () => context.push(Routes.master(master.id)),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: context.border.withValues(
              alpha: context.isDark ? 0.35 : 0.65,
            ),
            width: 0.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: _avatar(master, width: 64, height: 64),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          master.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: AppFontSize.subhead,
                          ),
                        ),
                      ),
                      if (master.isBoosted) ...[
                        const TopBadge(dense: true),
                        const SizedBox(width: 6),
                      ],
                      if (master.avgRating > 0)
                        StarRating(value: master.avgRating),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    master.primarySkill,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: context.primaryText,
                      fontSize: AppFontSize.caption,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      if (master.experience > 0)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              CupertinoIcons.rosette,
                              size: 13,
                              color: context.muted,
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                '${master.experience} ${s('master.experience')}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: AppFontSize.caption,
                                  color: context.muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      Pill(
                        label: master.isFree
                            ? s('master.free_now')
                            : s('master.busy'),
                        color: master.isFree
                            ? AppColors.success
                            : context.muted,
                        dense: true,
                      ),
                      if (master.workType.isTeam)
                        Pill(
                          label: s('master.team'),
                          icon: CupertinoIcons.person_2_fill,
                          dense: true,
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: StatCounters(
                          viewCount: master.viewCount,
                          likeCount: master.likeCount,
                          size: 11.5,
                        ),
                      ),
                      FavoriteButton(
                        kind: FavKind.master,
                        id: master.id,
                        compact: false,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MasterGridCard extends ConsumerWidget {
  const MasterGridCard({super.key, required this.master});
  final Master master;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return AppPressable(
      onTap: () => context.push(Routes.master(master.id)),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: context.border.withValues(
              alpha: context.isDark ? 0.35 : 0.65,
            ),
            width: 0.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1.15,
                  child: context.isDark && !master.hasAvatar
                      ? ColorFiltered(
                          colorFilter: const ColorFilter.matrix(<double>[
                            0.85,
                            0,
                            0,
                            0,
                            0,
                            0,
                            0.85,
                            0,
                            0,
                            0,
                            0,
                            0,
                            0.85,
                            0,
                            0,
                            0,
                            0,
                            0,
                            1,
                            0,
                          ]),
                          child: _avatar(master),
                        )
                      : _avatar(master),
                ),
                if (master.avgRating > 0)
                  Positioned(
                    left: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: StarRating(value: master.avgRating, size: 11),
                    ),
                  ),
                Positioned(
                  right: 6,
                  top: 6,
                  child: FavoriteButton(kind: FavKind.master, id: master.id),
                ),
                if (master.isBoosted)
                  const Positioned(
                    left: 8,
                    bottom: 8,
                    child: TopBadge(dense: true),
                  ),
              ],
            ),
            // Kontent qolgan balandlikni egallaydi, statistika pastda —
            // kartalar bir xil chiziqda tugaydi (ichida bo'sh "tirqish" yo'q).
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 7, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      master.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: AppFontSize.footnote,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      master.primarySkill,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.primaryText,
                        fontSize: AppFontSize.caption,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Bitta qator: Wrap ikki qatorga o'tib, "Jamoa" + tajriba
                    // bo'lgan kartada pastki statistikani toshirib yuborardi
                    // (overflow). Sig'masa, belgilar matni qisqaradi.
                    Row(
                      children: [
                        Flexible(
                          child: Pill(
                            label: master.isFree
                                ? s('master.free_now')
                                : s('master.busy'),
                            color: master.isFree
                                ? AppColors.success
                                : context.muted,
                            dense: true,
                          ),
                        ),
                        if (master.workType.isTeam) ...[
                          const SizedBox(width: 4),
                          Flexible(
                            child: Pill(
                              label: s('master.team'),
                              icon: CupertinoIcons.person_2_fill,
                              dense: true,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if ((master.salary ?? 0) > 0 || master.experience > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        [
                          if ((master.salary ?? 0) > 0)
                            servicePriceOf(
                              master.salary!,
                              master.currency,
                              ref.watch(settingsProvider),
                            ),
                          if (master.experience > 0)
                            s.count('master.years', master.experience),
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFontSize.caption,
                          fontWeight: FontWeight.w600,
                          color: context.primaryText,
                        ),
                      ),
                    ],
                    const Spacer(),
                    StatCounters(
                      viewCount: master.viewCount,
                      likeCount: master.likeCount,
                      size: 11,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MasterMiniCard extends ConsumerWidget {
  const MasterMiniCard({super.key, required this.master});
  final Master master;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppPressable(
      onTap: () => context.push(Routes.master(master.id)),
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: context.border.withValues(
              alpha: context.isDark ? 0.35 : 0.65,
            ),
            width: 0.5,
          ),
        ),
        child: Column(
          children: [
            ClipOval(child: _avatar(master, width: 64, height: 64)),
            const SizedBox(height: 8),
            Text(
              master.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: AppFontSize.footnote,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              master.primarySkill,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: AppFontSize.caption2,
                color: context.muted,
              ),
            ),
            const SizedBox(height: 6),
            if (master.avgRating > 0) StarRating(value: master.avgRating),
            const SizedBox(height: 4),
            StatCounters(
              viewCount: master.viewCount,
              likeCount: master.likeCount,
              size: 10.5,
            ),
          ],
        ),
      ),
    );
  }
}
