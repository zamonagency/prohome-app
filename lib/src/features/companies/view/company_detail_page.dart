import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/app_back_button.dart';
import '../../../common/widgets/app_network_image.dart';
import '../../../common/widgets/app_pressable.dart';
import '../../../common/widgets/image_gallery.dart';
import '../../../common/widgets/refreshable_list_view.dart';
import '../../../common/widgets/state_views.dart';
import '../../../core/utils/actions.dart';
import '../../../core/utils/formatters.dart';
import '../../newbuilds/newbuild_model.dart';
import '../../newbuilds/newbuild_repository.dart';
import '../company_model.dart';
import '../company_repository.dart';

class CompanyDetailPage extends ConsumerWidget {
  const CompanyDetailPage({super.key, required this.id, this.name});
  final int id;
  final String? name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(companyDetailProvider((id, name)));
    final s = ref.watch(stringsProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(s('cat.companies')),
        actions: [
          async.maybeWhen(
            data: (c) => IconButton(
              tooltip: stringsOf(context)('common.share'),
              icon: const Icon(CupertinoIcons.share, size: 20),
              onPressed: () =>
                  shareText('${c.name}\n${c.phone ?? ''}\n${c.website ?? ''}'),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: async.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          error: e,
          onRetry: () => ref.invalidate(companyDetailProvider((id, name))),
        ),
        data: (c) => RefreshableListView(
          onRefresh: () =>
              ref.refresh(companyDetailProvider((id, name)).future),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: context.border.withValues(alpha: isDark ? 0.35 : 0.65),
                  width: 0.5,
                ),
              ),
              child: Row(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.groupedFill,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: AppNetworkImage(
                        raw: c.logoUrl,
                        width: 76,
                        height: 76,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                c.name,
                                style: context.texts.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: AppFontSize.title3,
                                ),
                              ),
                            ),
                            if (c.isVerified) ...[
                              const SizedBox(width: 6),
                              const Icon(
                                CupertinoIcons.checkmark_seal_fill,
                                color: AppColors.primary,
                                size: 18,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          s.count('company.projects_count', c.projectCount),
                          style: TextStyle(
                            color: context.muted,
                            fontSize: AppFontSize.footnote,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if ((c.description ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: context.border.withValues(
                      alpha: isDark ? 0.35 : 0.65,
                    ),
                    width: 0.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kompaniya haqida',
                      style: context.texts.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      c.description!.trim(),
                      style: context.texts.bodyMedium?.copyWith(
                        height: 1.5,
                        color: context.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (c.complexes.isEmpty && c.projectCount > 0)
              _CompanyProjects(company: c),
            if (c.complexes.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(
                s('cat.newbuilds'),
                style: context.texts.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              ...c.complexes.map(
                (cx) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: context.border.withValues(
                        alpha: isDark ? 0.35 : 0.65,
                      ),
                      width: 0.5,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (cx.cover.isNotEmpty)
                        RoundedImage(raw: cx.cover, height: 160),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cx.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: AppFontSize.body,
                              ),
                            ),
                            if (cx.address.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(
                                    CupertinoIcons.location_solid,
                                    size: 13,
                                    color: context.muted,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      cx.address,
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
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: async.maybeWhen(
        data: (c) => (c.phone ?? '').isEmpty
            ? null
            : Container(
                padding: EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  context.bottomBarPadding,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: CupertinoButton(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(16),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        onPressed: () => dialPhone(context, c.phone!),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              CupertinoIcons.phone_fill,
                              size: 18,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                '${s('common.call')} · ${formatPhoneDisplay(c.phone ?? '')}',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: AppFontSize.body,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if ((c.website ?? '').isNotEmpty) ...[
                      const SizedBox(width: 10),
                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        borderRadius: BorderRadius.circular(16),
                        color: Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF232A3A)
                            : const Color(0xFFF0F2F5),
                        onPressed: () => openUrlExternal(context, c.website!),
                        child: const Icon(
                          CupertinoIcons.globe,
                          color: AppColors.primary,
                          size: 22,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
        orElse: () => null,
      ),
    );
  }
}

/// Quruvchining yangi binolari (`/b2b/projects`, `companyId == b2bCompanyId`).
/// Topilmasa — umumiy "Yangi binolar" sahifasiga tugma.
class _CompanyProjects extends ConsumerWidget {
  const _CompanyProjects({required this.company});
  final Company company;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final b2bId = company.b2bCompanyId;
    final projects = b2bId == null
        ? const <B2CProject>[]
        : (ref.watch(b2cProjectsProvider).value ?? const <B2CProject>[])
              .where((p) => p.companyId == b2bId)
              .toList();

    if (projects.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 20),
        child: SizedBox(
          height: 50,
          child: CupertinoButton(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(14),
            padding: EdgeInsets.zero,
            onPressed: () => context.push(Routes.newbuilds),
            child: Text(
              s('cat.newbuilds'),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Text(
          s('cat.newbuilds'),
          style: context.texts.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        for (final p in projects)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppPressable(
              onTap: () {
                HapticFeedback.selectionClick();
                context.push('${Routes.newbuilds}?project=${p.id}');
              },
              child: Container(
                clipBehavior: Clip.antiAlias,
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
                    SizedBox(
                      height: 150,
                      width: double.infinity,
                      child: p.cover.isEmpty
                          ? ColoredBox(
                              color: AppColors.primary.withValues(alpha: 0.08),
                              child: const Icon(
                                CupertinoIcons.building_2_fill,
                                color: AppColors.primary,
                                size: 40,
                              ),
                            )
                          : AppNetworkImage(raw: p.cover),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: AppFontSize.body,
                                  ),
                                ),
                                if (p.address.trim().isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(
                                        CupertinoIcons.location_solid,
                                        size: 13,
                                        color: context.muted,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          formatPlace(p.address),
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
                                ],
                              ],
                            ),
                          ),
                          Icon(
                            CupertinoIcons.chevron_right,
                            size: 16,
                            color: context.muted,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
