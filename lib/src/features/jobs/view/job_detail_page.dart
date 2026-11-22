import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/favorite_button.dart';
import '../../../common/widgets/money_text.dart';
import '../../../common/widgets/state_views.dart';
import '../../../core/config/env.dart';
import '../../../core/utils/actions.dart';
import '../../../core/utils/formatters.dart';
import '../../auth/auth_controller.dart';
import '../../favorites/favorites_controller.dart';
import '../../wallet/view/wallet_sheets.dart';
import '../../wallet/wallet_model.dart';
import '../job_repository.dart';

class JobDetailPage extends ConsumerWidget {
  const JobDetailPage({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(jobDetailProvider(id));
    final s = ref.watch(stringsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(s('cat.jobs')),
        actions: [
          IconButton(
            tooltip: stringsOf(context)('common.share'),
            icon: const Icon(CupertinoIcons.share),
            onPressed: () => async.maybeWhen(
              data: (job) => shareText(
                '${job.title}\n${job.description}\n${Env.webBaseUrl}/jobs/$id',
              ),
              orElse: () {},
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FavoriteButton(kind: FavKind.job, id: id, compact: false),
          ),
        ],
      ),
      body: async.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          error: e,
          onRetry: () => ref.invalidate(jobDetailProvider(id)),
        ),
        data: (job) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          return RefreshableListView(
            onRefresh: () => ref.refresh(jobDetailProvider(id).future),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
            children: [
              Text(
                job.title,
                style: context.texts.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (job.status == 'OPEN')
                    Pill(label: s('job.status_open'), color: AppColors.success),
                  if (job.skillTypeName != null)
                    Pill(label: job.skillTypeName!),
                  if (job.locationName.isNotEmpty)
                    Pill(label: job.locationName, color: context.muted),
                ],
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E2822)
                      : AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      CupertinoIcons.money_dollar_circle_fill,
                      color: AppColors.primary,
                      size: 24,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${s('job.budget')}: ',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    if (job.price != null && job.price! > 0)
                      MoneyText(
                        job.price,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: AppColors.primary,
                        ),
                      )
                    else
                      Text(
                        s('job.negotiable'),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: context.muted,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              Text(s('estate.description'), style: context.texts.titleMedium),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: context.border.withValues(
                      alpha: isDark ? 0.35 : 0.65,
                    ),
                    width: 0.5,
                  ),
                ),
                child: Text(
                  job.description.trim(),
                  style: context.texts.bodyMedium?.copyWith(
                    height: 1.55,
                    color: context.muted,
                  ),
                ),
              ),

              if (job.skills.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(s('master.skills'), style: context.texts.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: job.skills.map((e) => Pill(label: e)).toList(),
                ),
              ],

              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1C1C1E)
                      : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: context.border.withValues(alpha: 0.7),
                    width: 0.5,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      CupertinoIcons.info_circle_fill,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        s('job.safety_note'),
                        style: TextStyle(
                          fontSize: 12,
                          color: context.muted,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),
              Row(
                children: [
                  Icon(CupertinoIcons.eye, size: 15, color: context.muted),
                  const SizedBox(width: 4),
                  Text(
                    '${job.viewCount}',
                    style: TextStyle(color: context.muted, fontSize: 12),
                  ),
                  const Spacer(),
                  Text(
                    formatDate(job.createdAt),
                    style: TextStyle(color: context.muted, fontSize: 12),
                  ),
                ],
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: async.maybeWhen(
        data: (job) {
          if ((ref.watch(currentUserProvider)?.id ?? -1) == job.user?.id) {
            return OwnerBoostBar(
              target: BoostTarget.job,
              entityId: job.id,
              boostedUntil: job.boostedUntil,
              onBoosted: () => ref.invalidate(jobDetailProvider(job.id)),
            );
          }
          if (job.contactPhone.isEmpty) return null;
          final isDark = Theme.of(context).brightness == Brightness.dark;
          return Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
              border: Border(
                top: BorderSide(
                  color: isDark
                      ? const Color(0xFF38383A)
                      : const Color(0xFFE5E5EA),
                  width: 0.5,
                ),
              ),
            ),
            padding: EdgeInsets.fromLTRB(16, 12, 16, context.bottomBarPadding),
            child: SizedBox(
              height: 50,
              child: CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  dialPhone(context, job.contactPhone);
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      CupertinoIcons.phone_fill,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${s('job.respond')} · ${job.contactPhone}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        orElse: () => null,
      ),
    );
  }
}
