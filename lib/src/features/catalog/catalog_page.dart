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

class CatalogPage extends ConsumerWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final isDark = context.isDark;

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
      (
        CupertinoIcons.chart_bar_alt_fill,
        s('cat.companies'),
        Routes.companies,
        AppColors.teal,
        AppIllustrations.repair,
        s('cat.desc_companies'),
      ),
      (
        CupertinoIcons.news_solid,
        s('cat.news'),
        Routes.news,
        AppColors.danger,
        CupertinoIcons.news_solid,
        s('cat.desc_news'),
      ),
      (
        CupertinoIcons.creditcard_fill,
        s('wallet.title'),
        Routes.wallet,
        AppColors.accent,
        AppIllustrations.wallet,
        s('cat.desc_wallet'),
      ),
      (
        CupertinoIcons.map_fill,
        s('map.title'),
        Routes.map,
        AppColors.success,
        AppIllustrations.location,
        s('cat.desc_map'),
      ),
    ];

    return Scaffold(
      appBar: AppleTabAppBar(
        icon: CupertinoIcons.square_grid_2x2_fill,
        iconColor: AppColors.primary,
        title: s('nav.catalog'),
        subtitle: s('cat.subtitle'),
      ),
      body: GridView(
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 240,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent:
              90 +
              MediaQuery.textScalerOf(context).scale(AppFontSize.body) * 3.6,
        ),
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: items
            .map(
              (it) => _AppleCatalogTile(
                icon: it.$1,
                title: it.$2,
                route: it.$3,
                color: it.$4,
                illustration: it.$5,
                description: it.$6,
                isDark: isDark,
              ),
            )
            .toList(),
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
  });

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
        child: Column(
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
                      color: color.withValues(alpha: isDark ? 0.25 : 0.18),
                      width: 0.8,
                    ),
                  ),
                  child: Icon(illustration, size: 26, color: color),
                ),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: (isDark ? Colors.white : Colors.black).withValues(
                      alpha: 0.05,
                    ),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    CupertinoIcons.arrow_up_right,
                    size: 13,
                    color: context.muted.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: AppFontSize.body,
                letterSpacing: -0.3,
                height: 1.2,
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
    );
  }
}
