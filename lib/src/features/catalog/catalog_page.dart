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

    final items = <(IconData, String, String, Color, IconData)>[
      (
        CupertinoIcons.building_2_fill,
        s('cat.estates'),
        Routes.estates,
        AppColors.primary,
        AppIllustrations.realEstate,
      ),
      (
        CupertinoIcons.layers_alt_fill,
        s('cat.newbuilds'),
        Routes.newbuilds,
        const Color(0xFF007AFF),
        AppIllustrations.newbuild,
      ),
      (
        CupertinoIcons.wrench_fill,
        s('cat.masters'),
        Routes.masters,
        AppColors.accent,
        AppIllustrations.master,
      ),
      (
        CupertinoIcons.briefcase_fill,
        s('cat.jobs'),
        Routes.jobs,
        const Color(0xFF5856D6),
        AppIllustrations.jobs,
      ),
      (
        CupertinoIcons.chart_bar_alt_fill,
        s('cat.companies'),
        Routes.companies,
        const Color(0xFF30B0C7),
        AppIllustrations.repair,
      ),
      (
        CupertinoIcons.news_solid,
        s('cat.news'),
        Routes.news,
        const Color(0xFFFF3B30),
        CupertinoIcons.news_solid,
      ),
      (
        CupertinoIcons.creditcard_fill,
        s('wallet.title'),
        Routes.wallet,
        const Color(0xFFFF9500),
        AppIllustrations.wallet,
      ),
      (
        CupertinoIcons.map_fill,
        s('map.title'),
        Routes.map,
        const Color(0xFF34C759),
        AppIllustrations.location,
      ),
    ];

    return Scaffold(
      appBar: AppleTabAppBar(
        icon: CupertinoIcons.square_grid_2x2_fill,
        iconColor: AppColors.primary,
        title: s('nav.catalog'),
        subtitle: s('cat.subtitle'),
      ),
      body: GridView.extent(
        maxCrossAxisExtent: 240,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.96,
        children: items
            .map(
              (it) => _AppleCatalogTile(
                icon: it.$1,
                title: it.$2,
                route: it.$3,
                color: it.$4,
                illustration: it.$5,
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
    required this.isDark,
  });

  final IconData icon;
  final String title;
  final String route;
  final Color color;
  final IconData illustration;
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
                  width: 76,
                  height: 76,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: isDark ? 0.20 : 0.10),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: color.withValues(alpha: isDark ? 0.25 : 0.18),
                      width: 0.8,
                    ),
                  ),
                  child: Icon(illustration, size: 40, color: color),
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
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15.5,
                letterSpacing: -0.3,
                height: 1.2,
                color: isDark ? CupertinoColors.white : CupertinoColors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
