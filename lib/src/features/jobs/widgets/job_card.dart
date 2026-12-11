import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/app_network_image.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/money_text.dart';
import '../../wallet/widgets/wallet_widgets.dart';
import '../job_model.dart';

class JobGridCard extends ConsumerWidget {
  const JobGridCard({super.key, required this.job});
  final Job job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return AppPressable(
      onTap: () => context.push(Routes.job(job.id)),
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
                  aspectRatio: 1.5,
                  child: job.images.isNotEmpty
                      ? AppNetworkImage(raw: job.images.first)
                      : Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                const Color(0xFF5856D6).withValues(
                                  alpha: context.isDark ? 0.22 : 0.12,
                                ),
                                AppColors.primary.withValues(
                                  alpha: context.isDark ? 0.18 : 0.08,
                                ),
                              ],
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: context.elevatedFill.withValues(
                                alpha: 0.85,
                              ),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: (context.isDark
                                    ? Colors.white12
                                    : const Color(0xFFDDE1E8)),
                                width: 0.5,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              CupertinoIcons.briefcase_fill,
                              color: AppColors.indigo,
                              size: 24,
                            ),
                          ),
                        ),
                ),
                if (job.isBoosted)
                  const Positioned(
                    left: 8,
                    top: 8,
                    child: TopBadge(dense: true),
                  ),
                if (job.isNew)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Pill(
                      label: s('badge.new'),
                      filled: true,
                      color: AppColors.info,
                      dense: true,
                    ),
                  ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 7, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: AppFontSize.footnote,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Narx yoki "Kelishilgan" — har kartada bir xil qator
                    // (oldin narxsiz kartada "Ochiq" belgisi chiqib, kartalar
                    // turlicha ko'rinardi).
                    if (job.price != null && job.price! > 0)
                      MoneyText.sum(
                        job.price,
                        currency: job.currency,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: context.primaryText,
                          fontSize: AppFontSize.caption,
                        ),
                      )
                    else
                      Text(
                        s('job.negotiable'),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: context.primaryText,
                          fontSize: AppFontSize.caption,
                        ),
                      ),
                    // Ish turi va hudud — kartada faqat sarlavha va narx qolib,
                    // pastda bo'sh joy bo'lardi.
                    if (_meta(job).isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        _meta(job),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFontSize.caption,
                          color: context.muted,
                        ),
                      ),
                    ],
                    const Spacer(),
                    StatCounters(
                      viewCount: job.viewCount,
                      likeCount: job.likeCount,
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

String _meta(Job job) => [
  if ((job.skillTypeName ?? '').isNotEmpty) job.skillTypeName!,
  if (job.locationName.isNotEmpty) job.locationName,
].join(' · ');

class JobCard extends ConsumerWidget {
  const JobCard({super.key, required this.job});
  final Job job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return AppPressable(
      onTap: () => context.push(Routes.job(job.id)),
      child: Container(
        padding: const EdgeInsets.all(14),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (job.images.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 2.2,
                  child: AppNetworkImage(raw: job.images.first),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                if (job.isBoosted) ...[
                  const TopBadge(dense: true),
                  const SizedBox(width: 8),
                ],
                if (job.isNew) ...[
                  Pill(
                    label: s('badge.new'),
                    filled: true,
                    color: AppColors.info,
                    dense: true,
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    job.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: AppFontSize.body,
                    ),
                  ),
                ),
                if (job.status == 'OPEN')
                  Pill(
                    label: s('job.status_open'),
                    color: AppColors.success,
                    dense: true,
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              job.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: AppFontSize.caption,
                color: context.muted,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                if (job.price != null && job.price! > 0) ...[
                  const Icon(
                    CupertinoIcons.money_dollar_circle_fill,
                    size: 15,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  // So'mdagi summa uzunroq — tor ekranda qator toshmasin.
                  Flexible(
                    flex: 2,
                    child: MoneyText.sum(
                      job.price,
                      currency: job.currency,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: context.primaryText,
                        fontSize: AppFontSize.caption,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                if (job.skillTypeName != null) ...[
                  Icon(CupertinoIcons.wrench, size: 13, color: context.muted),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      job.skillTypeName!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSize.caption,
                        color: context.muted,
                      ),
                    ),
                  ),
                ],
                if (job.locationName.isNotEmpty) ...[
                  const SizedBox(width: 12),
                  Icon(
                    CupertinoIcons.location_solid,
                    size: 13,
                    color: context.muted,
                  ),
                  const SizedBox(width: 3),
                  Flexible(
                    child: Text(
                      job.locationName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSize.caption,
                        color: context.muted,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            StatCounters(viewCount: job.viewCount, likeCount: job.likeCount),
          ],
        ),
      ),
    );
  }
}
