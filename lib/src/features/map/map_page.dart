import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/settings_controller.dart';
import '../../app/theme.dart';
import '../../common/widgets/apple_tab_app_bar.dart';
import '../../l10n/strings.dart';
import 'regions_data.dart';

class MapPage extends ConsumerWidget {
  const MapPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return Scaffold(
      appBar: AppleTabAppBar(
        icon: CupertinoIcons.map_fill,
        iconColor: AppColors.success,
        title: s('map.title'),
        subtitle: s('map.pick_region'),
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 92),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 240,
                childAspectRatio: 0.92,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
              ),
              delegate: SliverChildBuilderDelegate(
                (c, i) => _RegionCard(region: uzRegions[i]),
                childCount: uzRegions.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RegionCard extends ConsumerWidget {
  const _RegionCard({required this.region});
  final UzRegion region;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = stringsOf(context);
    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: Size.zero,
      onPressed: () {
        HapticFeedback.lightImpact();
        context.push('/map/${region.slug}');
      },
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radius),
          color: context.colors.surface,
          border: Border.all(
            color: context.border.withValues(
              alpha: context.isDark ? 0.35 : 0.65,
            ),
            width: 0.5,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(region.image, fit: BoxFit.cover),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x22000000), Color(0xE6000000)],
                  stops: [0.35, 1],
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    region.label(s.call),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: AppFontSize.body,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _subtitle(s, ref, region),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: AppFontSize.caption2,
                    ),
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

String _subtitle(AppStrings s, WidgetRef ref, UzRegion region) {
  final counts = ref.watch(regionListingCountsProvider).value;
  if (counts == null) {
    return s.count('map.districts_count', region.districts.length);
  }
  final n = counts[region.slug] ?? 0;
  return n > 0 ? s.count('map.listings_count', n) : s('map.no_listings');
}
