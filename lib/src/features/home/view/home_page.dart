import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/apple_tab_app_bar.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/state_views.dart';
import '../../../l10n/strings.dart';
import '../../auth/auth_controller.dart';
import '../../jobs/widgets/job_card.dart';
import '../../masters/widgets/master_card.dart';
import '../../news/widgets/news_card.dart';
import '../../realestate/real_estate_model.dart';
import '../../realestate/widgets/real_estate_card.dart';
import '../../wallet/wallet_repository.dart';
import '../home_feed_controller.dart';
import '../home_repository.dart';
import '../nearby_estates_controller.dart';
import '../recently_viewed_controller.dart';
import '../widgets/home_categories.dart';
import '../widgets/home_hero.dart';
import '../widgets/home_quick_actions.dart';
import '../widgets/home_recent_card.dart';
import '../widgets/home_search_bar.dart';
import '../widgets/home_stats_strip.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final user = ref.watch(currentUserProvider);
    final bundle = ref.watch(homeBundleProvider);

    return Scaffold(
      appBar: AppleTabAppBar(
        title: 'ProHome',
        subtitle: user?.firstName != null
            ? s('home.greeting').replaceAll('{name}', '${user!.firstName}')
            : s('auth.guest'),
        showWallet: true,
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.axis == Axis.vertical && n.metrics.extentAfter < 600) {
            ref.read(homeFeedProvider.notifier).loadMore();
          }
          return false;
        },
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            CupertinoSliverRefreshControl(
              onRefresh: () {
                ref.invalidate(walletProvider);
                ref.invalidate(homeForYouProvider);
                ref.read(homeFeedProvider.notifier).reset();
                return ref.read(homeBundleProvider.notifier).refresh();
              },
            ),
            SliverToBoxAdapter(child: HomeSearchBar(s: s)),
            SliverToBoxAdapter(child: HomeQuickActions(s: s)),
            ...bundle.when(
              loading: () => [
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: LoadingView()),
                ),
              ],
              error: (e, _) => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorView(
                    error: e,
                    onRetry: () =>
                        ref.read(homeBundleProvider.notifier).refresh(),
                  ),
                ),
              ],
              data: (data) => [
                ..._sections(context, ref, s, data),
                ..._feed(context, ref, s),
              ],
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 92)),
          ],
        ),
      ),
    );
  }

  List<Widget> _feed(BuildContext context, WidgetRef ref, AppStrings s) {
    final feed = ref.watch(homeFeedProvider);
    if (feed.items.isEmpty && !feed.loading && !feed.failed) return const [];
    return [
      SliverToBoxAdapter(
        child: SectionHeader(
          title: s('home.sec_feed'),
          seeAllLabel: s('common.view_all'),
          onSeeAll: () => context.push(Routes.estates),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList.separated(
          itemCount: feed.items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, i) => RealEstateCard(item: feed.items[i]),
        ),
      ),
      if (feed.loading)
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(child: CupertinoActivityIndicator(radius: 12)),
          ),
        ),
      if (feed.failed && !feed.loading)
        SliverToBoxAdapter(
          child: InlineErrorRetry(
            message: s('common.load_failed'),
            retryLabel: s('common.retry'),
            onRetry: () => ref.read(homeFeedProvider.notifier).retry(),
          ),
        ),
    ];
  }

  List<Widget> _sections(
    BuildContext context,
    WidgetRef ref,
    AppStrings s,
    HomeBundle data,
  ) {
    final recent = ref.watch(recentlyViewedProvider);
    final nearby = ref
        .watch(nearbyEstatesProvider)
        .maybeWhen(data: (list) => list, orElse: () => const <RealEstate>[]);
    final forYou = ref
        .watch(homeForYouProvider)
        .maybeWhen(data: (bundle) => bundle, orElse: () => null);

    return [
      SliverToBoxAdapter(
        child: HomeHero(banners: data.banners, s: s),
      ),

      SliverToBoxAdapter(
        child: HomeCategoryGrid(categories: data.categories, s: s.call),
      ),

      if (data.stats.estates + data.stats.masters + data.stats.jobs > 0)
        SliverToBoxAdapter(
          child: HomeStatsStrip(stats: data.stats, s: s),
        ),

      if (forYou != null && forYou.realEstates.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: SectionHeader(
            title: s('home.for_you_title'),
            seeAllLabel: s('common.view_all'),
            onSeeAll: () => context.push(Routes.estates),
          ),
        ),
        SliverToBoxAdapter(
          child: HScroller(
            height: 272,
            equalHeight: true,
            itemWidth: 172,
            itemCount: forYou.realEstates.length,
            itemBuilder: (_, i) =>
                RealEstateMiniCard(item: forYou.realEstates[i]),
          ),
        ),
      ],

      if (nearby.isEmpty &&
          ref.watch(locationPermissionProvider).value ==
              LocationPermission.denied)
        SliverToBoxAdapter(
          child: _NearbyPrompt(s: s, onAllow: () => requestNearbyLocation(ref)),
        ),

      if (nearby.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: SectionHeader(
            title: s('home.sec_nearby'),
            seeAllLabel: s('common.view_all'),
            onSeeAll: () => context.push(Routes.estates),
          ),
        ),
        SliverToBoxAdapter(
          child: HScroller(
            height: 272,
            equalHeight: true,
            itemWidth: 172,
            itemCount: nearby.length,
            itemBuilder: (_, i) => RealEstateMiniCard(item: nearby[i]),
          ),
        ),
      ],

      if (recent.isNotEmpty) ...[
        SliverToBoxAdapter(child: SectionHeader(title: s('home.sec_recent'))),
        SliverToBoxAdapter(
          child: HScroller(
            height: 176,
            itemWidth: 152,
            itemCount: recent.length,
            itemBuilder: (_, i) => HomeRecentCard(entry: recent[i]),
          ),
        ),
      ],

      if (data.freshEstates.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: SectionHeader(
            title: s('home.sec_fresh_estates'),
            seeAllLabel: s('common.view_all'),
            onSeeAll: () => context.push(Routes.estates),
          ),
        ),
        SliverToBoxAdapter(
          child: HGridScroller(
            itemWidth: 172,
            visibleColumns: 2,
            minItemWidth: 150,
            maxItemWidth: 260,
            imageAspectRatio: 16 / 10,
            footerHeight: 160,
            itemCount: data.freshEstates.length,
            itemBuilder: (_, i) =>
                RealEstateMiniCard(item: data.freshEstates[i]),
          ),
        ),
      ],

      if (data.rentEstates.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: SectionHeader(
            title: s('home.sec_rent'),
            seeAllLabel: s('common.view_all'),
            onSeeAll: () => context.push('${Routes.estates}?dealType=RENT'),
          ),
        ),
        SliverToBoxAdapter(
          child: HGridScroller(
            itemWidth: 172,
            visibleColumns: 2,
            minItemWidth: 150,
            maxItemWidth: 260,
            imageAspectRatio: 16 / 10,
            footerHeight: 160,
            itemCount: data.rentEstates.length,
            itemBuilder: (_, i) =>
                RealEstateMiniCard(item: data.rentEstates[i]),
          ),
        ),
      ],

      if (data.topMasters.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: SectionHeader(
            title: s('home.sec_top_masters'),
            seeAllLabel: s('common.view_all'),
            onSeeAll: () => context.push(Routes.masters),
          ),
        ),
        SliverToBoxAdapter(
          child: HGridScroller(
            itemWidth: 150,
            visibleColumns: 2,
            minItemWidth: 132,
            maxItemWidth: 230,
            imageAspectRatio: 1.15,
            footerHeight: 156,
            itemCount: data.topMasters.length,
            itemBuilder: (_, i) => MasterGridCard(master: data.topMasters[i]),
          ),
        ),
      ],

      if (data.jobs.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: SectionHeader(
            title: s('home.sec_jobs'),
            seeAllLabel: s('common.view_all'),
            onSeeAll: () => context.push(Routes.jobs),
          ),
        ),
        SliverToBoxAdapter(
          child: HGridScroller(
            itemWidth: 168,
            itemHeight: 242,
            itemCount: data.jobs.length,
            itemBuilder: (_, i) => JobGridCard(job: data.jobs[i]),
          ),
        ),
      ],

      if (data.news.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: SectionHeader(
            title: s('home.sec_news'),
            seeAllLabel: s('common.view_all'),
            onSeeAll: () => context.push(Routes.news),
          ),
        ),
        SliverToBoxAdapter(
          child: HScroller(
            height: 292,
            itemWidth: 264,
            itemCount: data.news.length,
            itemBuilder: (_, i) => NewsCard(post: data.news[i]),
          ),
        ),
      ],
    ];
  }
}

class _NearbyPrompt extends StatelessWidget {
  const _NearbyPrompt({required this.s, required this.onAllow});
  final AppStrings s;
  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.hairline, width: 0.5),
        ),
        // Tugma matn ostida to'liq kenglikda: katta shriftda matn
        // torayib 3 qatorga bo'linmasin.
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    CupertinoIcons.location_fill,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s('home.nearby_prompt_title'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: AppFontSize.subhead,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s('home.nearby_prompt_body'),
                        style: TextStyle(
                          color: context.muted,
                          fontSize: AppFontSize.caption,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              minimumSize: const Size(0, 44),
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
              onPressed: onAllow,
              child: Text(
                s('home.nearby_prompt_action'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: AppFontSize.subhead,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
