import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/settings_controller.dart';
import '../../app/theme.dart';
import '../../common/constants/illustrations.dart';
import '../../common/widgets/apple_tab_app_bar.dart';
import '../news/news_repository.dart';

/// Blogda kamida bitta chop etilgan maqola bormi.
final hasNewsProvider = FutureProvider<bool>((ref) async {
  try {
    final page = await ref.watch(newsRepositoryProvider).list(limit: 1);
    return page.items.isNotEmpty;
  } catch (_) {
    return false;
  }
});

class CatalogPage extends ConsumerWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final isDark = context.isDark;
    // Blog bo'sh bo'lsa katalogda ko'rsatilmaydi (aniqlanmaguncha ham).
    final hasNews = ref.watch(hasNewsProvider).value ?? false;

    final items = <(IconData, String, String, Color, IconData, String)>[
      (
        CupertinoIcons.building_2_fill,
        s('cat.estates'),
        Routes.estates,
        AppColors.primary,
        AppIllustrations.realEstate,
        s('cat.desc_estates'),
      ),
      (
        CupertinoIcons.layers_alt_fill,
        s('cat.newbuilds'),
        Routes.newbuilds,
        AppColors.info,
        AppIllustrations.newbuild,
        s('cat.desc_newbuilds'),
      ),
      (
        CupertinoIcons.wrench_fill,
        s('cat.masters'),
        Routes.masters,
        AppColors.accent,
        AppIllustrations.master,
        s('cat.desc_masters'),
      ),
      (
        CupertinoIcons.briefcase_fill,
        s('cat.jobs'),
        Routes.jobs,
        AppColors.indigo,
        AppIllustrations.jobs,
        s('cat.desc_jobs'),
      ),
      // Kompaniyalar sahifasiga ilgari hech qayerdan kirib bo'lmasdi.
      (
        CupertinoIcons.person_3_fill,
        s('cat.companies'),
        Routes.companies,
        AppColors.success,
        CupertinoIcons.person_3_fill,
        s('cat.desc_companies'),
      ),
      if (hasNews)
        (
          CupertinoIcons.news_solid,
          s('cat.news'),
          Routes.news,
          AppColors.danger,
          CupertinoIcons.news_solid,
          s('cat.desc_news'),
        ),
      (
        CupertinoIcons.percent,
        s('mortgage.title'),
        Routes.mortgage,
        AppColors.primary,
        CupertinoIcons.percent,
        s('mortgage.entry_d'),
      ),
      (
        CupertinoIcons.creditcard_fill,
        s('wallet.title'),
        Routes.wallet,
        AppColors.accent,
        AppIllustrations.wallet,
        s('cat.desc_wallet'),
      ),
    ];

    return Scaffold(
      appBar: AppleTabAppBar(
        title: s('nav.catalog'),
        subtitle: s('cat.subtitle'),
      ),
      body: LayoutBuilder(
        builder: (context, box) {
          const spacing = 12.0;
          final width = box.maxWidth - 32;
          final cols = (width / (240 + spacing)).ceil().clamp(1, 6);
          final extent =
              90 +
              MediaQuery.textScalerOf(context).scale(AppFontSize.body) * 3.6;
          final rest = items.length % cols;
          final gridCount = items.length - rest;
          Widget tile(
            (IconData, String, String, Color, IconData, String) it, {
            bool wide = false,
          }) => _AppleCatalogTile(
            wide: wide,
            icon: it.$1,
            title: it.$2,
            route: it.$3,
            color: it.$4,
            illustration: it.$5,
            description: it.$6,
            isDark: isDark,
          );
          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisSpacing: spacing,
                    crossAxisSpacing: spacing,
                    mainAxisExtent: extent,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => tile(items[i]),
                    childCount: gridCount,
                  ),
                ),
              ),
              if (rest > 0)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, spacing, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: SizedBox(
                      // Yagona keng karta o'z bo'yiga yarasha, past bo'ladi.
                      height: rest == 1 ? null : extent,
                      child: Row(
                        spacing: spacing,
                        children: [
                          for (final it in items.skip(gridCount))
                            Expanded(child: tile(it, wide: rest == 1)),
                        ],
                      ),
                    ),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 96)),
            ],
          );
        },
      ),
    );
  }
}

class _AppleCatalogTile extends StatelessWidget {
  const _AppleCatalogTile({
    required this.icon,
    required this.title,
    required this.route,
    required this.color,
    required this.illustration,
    required this.description,
    required this.isDark,
    this.wide = false,
  });

  /// Toq sonli oxirgi karta: gorizontal (belgi chapda, matn yonida) —
  /// keng kartada o'ng tomon bo'sh qolmasin.
  final bool wide;
  final IconData icon;
  final String title;
  final String route;
  final Color color;
  final IconData illustration;
  final String description;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: Size.zero,
      onPressed: () {
        HapticFeedback.lightImpact();
        context.push(route);
      },
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: context.border.withValues(alpha: isDark ? 0.35 : 0.65),
            width: 0.5,
          ),
        ),
        padding: const EdgeInsets.all(14),
        child: wide
            ? _wideBody(context)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: isDark ? 0.20 : 0.10),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: color.withValues(
                              alpha: isDark ? 0.25 : 0.18,
                            ),
                            width: 0.8,
                          ),
                        ),
                        child: Icon(illustration, size: 26, color: color),
                      ),
                    ],
                  ),
                  const Spacer(),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      title,
                      maxLines: 1,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: AppFontSize.body,
                        letterSpacing: -0.3,
                        height: 1.2,
                        color: isDark
                            ? CupertinoColors.white
                            : CupertinoColors.black,
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppFontSize.caption,
                      color: context.muted,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _wideBody(BuildContext context) => Row(
    children: [
      Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.20 : 0.10),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withValues(alpha: isDark ? 0.25 : 0.18),
            width: 0.8,
          ),
        ),
        child: Icon(illustration, size: 30, color: color),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: AppFontSize.body,
                color: isDark ? CupertinoColors.white : CupertinoColors.black,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: AppFontSize.caption,
                color: context.muted,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
      Icon(CupertinoIcons.chevron_right, size: 18, color: context.muted),
    ],
  );
}
