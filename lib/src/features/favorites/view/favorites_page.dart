import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/constants/illustrations.dart';
import '../../../common/widgets/apple_tab_app_bar.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/state_views.dart';
import '../../jobs/job_model.dart';
import '../../jobs/job_repository.dart';
import '../../jobs/widgets/job_card.dart';
import '../../masters/master_model.dart';
import '../../masters/master_repository.dart';
import '../../masters/widgets/master_card.dart';
import '../../newbuilds/newbuild_model.dart';
import '../../newbuilds/newbuild_repository.dart';
import '../../newbuilds/widgets/project_card.dart';
import '../../newbuilds/widgets/room_card.dart';
import '../../realestate/real_estate_model.dart';
import '../../realestate/real_estate_repository.dart';
import '../../realestate/widgets/real_estate_card.dart';
import '../favorites_controller.dart';

Future<T?> _safe<T>(Future<T> future) =>
    future.then<T?>((v) => v).catchError((_) => null);

Future<List<T>> _fetchInBatches<T>(
  List<int> ids,
  Future<T> Function(int id) fetcher, {
  int batchSize = 8,
}) async {
  final results = <T>[];
  for (var i = 0; i < ids.length; i += batchSize) {
    final batchIds = ids.skip(i).take(batchSize).toList();
    final batchResults = await Future.wait(
      batchIds.map((id) => _safe(fetcher(id))),
    );
    results.addAll(batchResults.whereType<T>());
  }
  return results;
}

final _favEstatesProvider = FutureProvider.autoDispose<List<RealEstate>>((
  ref,
) async {
  ref.watch(favoritesProvider);
  final ids = ref.read(favoritesProvider.notifier).idsOf(FavKind.estate);
  if (ids.isEmpty) return const [];
  final repo = ref.watch(realEstateRepositoryProvider);
  return _fetchInBatches(ids, repo.byId);
});

final _favMastersProvider = FutureProvider.autoDispose<List<Master>>((
  ref,
) async {
  ref.watch(favoritesProvider);
  final ids = ref.read(favoritesProvider.notifier).idsOf(FavKind.master);
  if (ids.isEmpty) return const [];
  final repo = ref.watch(masterRepositoryProvider);
  return _fetchInBatches(ids, repo.byId);
});

final _favJobsProvider = FutureProvider.autoDispose<List<Job>>((ref) async {
  ref.watch(favoritesProvider);
  final ids = ref.read(favoritesProvider.notifier).idsOf(FavKind.job);
  if (ids.isEmpty) return const [];
  final repo = ref.watch(jobRepositoryProvider);
  return _fetchInBatches(ids, repo.byId);
});

/// Saqlangan loyihalar ([B2CProject]) va xonadonlar ([B2CRoom]).
final _favNewbuildsProvider = FutureProvider.autoDispose<List<Object>>((
  ref,
) async {
  ref.watch(favoritesProvider);
  final favs = ref.read(favoritesProvider.notifier);
  final projectIds = favs.idsOf(FavKind.project).toSet();
  final roomIds = favs.idsOf(FavKind.room);
  final projects = projectIds.isEmpty
      ? const <B2CProject>[]
      : (await ref.watch(
          b2cProjectsProvider.future,
        )).where((p) => projectIds.contains(p.id));
  final repo = ref.watch(newBuildRepositoryProvider);
  final rooms = await _fetchInBatches(roomIds, (id) => repo.roomDetail(id: id));
  return [...projects, ...rooms];
});

class FavoritesPage extends ConsumerStatefulWidget {
  const FavoritesPage({super.key});

  @override
  ConsumerState<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends ConsumerState<FavoritesPage> {
  int _selectedSegment = 0;
  late final PageController _pageController = PageController();
  final _chipKeys = List.generate(4, (_) => GlobalKey());

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(favoritesProvider);
    final s = ref.watch(stringsProvider);
    final estates = ref.watch(_favEstatesProvider);
    final newbuilds = ref.watch(_favNewbuildsProvider);
    final masters = ref.watch(_favMastersProvider);
    final jobs = ref.watch(_favJobsProvider);

    return Scaffold(
      appBar: AppleTabAppBar(
        title: s('nav.favorites'),
        subtitle: s('fav.subtitle'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 4 ta bo'lim tor ekranda sig'maydi — qator yonga suriladi.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              spacing: 8,
              children: [
                for (final (i, label) in [
                  s('cat.estates'),
                  s('cat.newbuilds'),
                  s('cat.masters'),
                  s('cat.jobs'),
                ].indexed)
                  AppleFilterChip(
                    key: _chipKeys[i],
                    label: label,
                    selected: _selectedSegment == i,
                    onTap: () => _pageController.animateToPage(
                      i,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOutCubic,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (i) {
                HapticFeedback.selectionClick();
                setState(() => _selectedSegment = i);
                final chip = _chipKeys[i].currentContext;
                if (chip != null) {
                  Scrollable.ensureVisible(
                    chip,
                    alignment: 0.5,
                    duration: const Duration(milliseconds: 200),
                  );
                }
              },
              children: [
                _tab<RealEstate>(
                  context,
                  ref,
                  estates,
                  (e) => RealEstateCard(item: e),
                  () => ref.refresh(_favEstatesProvider.future),
                  s('fav.empty_estates'),
                  s('fav.explore_estates'),
                  Routes.estates,
                ),
                _tab<Object>(
                  context,
                  ref,
                  newbuilds,
                  (e) => switch (e) {
                    final B2CProject p => ProjectCard(
                      project: p,
                      width: double.infinity,
                      onTap: () => context.push(Routes.project(p.id)),
                    ),
                    final B2CRoom r => RoomCard(room: r, s: s),
                    _ => const SizedBox.shrink(),
                  },
                  () => ref.refresh(_favNewbuildsProvider.future),
                  s('fav.empty_newbuilds'),
                  s('fav.explore_newbuilds'),
                  Routes.newbuilds,
                ),
                _tab<Master>(
                  context,
                  ref,
                  masters,
                  (m) => MasterCard(master: m),
                  () => ref.refresh(_favMastersProvider.future),
                  s('fav.empty_masters'),
                  s('fav.explore_masters'),
                  Routes.masters,
                ),
                _tab<Job>(
                  context,
                  ref,
                  jobs,
                  (j) => JobCard(job: j),
                  () => ref.refresh(_favJobsProvider.future),
                  s('fav.empty_jobs'),
                  s('fav.explore_jobs'),
                  Routes.jobs,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tab<T>(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<T>> async,
    Widget Function(T) builder,
    Future<void> Function() onRefresh,
    String emptyMsg,
    String actionLabel,
    String browseRoute,
  ) {
    return async.when(
      loading: () => const SkeletonList(count: 4),
      error: (e, _) => ErrorView(error: e, onRetry: onRefresh),
      data: (list) => list.isEmpty
          ? EmptyView(
              imagePath: AppIllustrations.emptyFav,
              message: emptyMsg,
              action: SizedBox(
                height: 46,
                child: CupertinoButton(
                  color: AppColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  borderRadius: BorderRadius.circular(14),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    context.push(browseRoute);
                  },
                  child: Text(
                    actionLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: AppFontSize.body,
                    ),
                  ),
                ),
              ),
            )
          : RefreshIndicator.adaptive(
              onRefresh: onRefresh,
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) => builder(list[i]),
              ),
            ),
    );
  }
}
