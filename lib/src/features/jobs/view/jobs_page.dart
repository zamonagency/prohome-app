import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/constants/illustrations.dart';
import '../../../common/widgets/card_grid.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/paged_list.dart';
import '../../../common/widgets/state_views.dart';
import '../../auth/auth_controller.dart';
import '../../masters/master_repository.dart';
import '../../realestate/real_estate_repository.dart' show GeoBounds;
import '../job_model.dart';
import '../job_repository.dart';
import '../widgets/job_card.dart';

class JobsPage extends ConsumerStatefulWidget {
  const JobsPage({
    super.key,
    this.initialBbox,
    this.title,
    this.onlyMine = false,
  });

  final GeoBounds? initialBbox;
  final String? title;

  /// "Mening ish e'lonlarim": the current user's posts, filtered by status.
  final bool onlyMine;

  @override
  ConsumerState<JobsPage> createState() => _JobsPageState();
}

class _JobsPageState extends ConsumerState<JobsPage> {
  final _search = TextEditingController();
  String _query = '';
  int? _skillTypeId;
  String _status = 'OPEN';
  bool _grid = true;

  @override
  void initState() {
    super.initState();
    _search.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _search.removeListener(_onSearchChanged);
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title ?? s(widget.onlyMine ? 'jobs.mine' : 'cat.jobs'),
        ),
        actions: [
          IconButton(
            tooltip: s('jobs.add'),
            icon: const Icon(CupertinoIcons.plus_circle_fill, size: 22),
            color: AppColors.primary,
            onPressed: () {
              HapticFeedback.lightImpact();
              context.push(Routes.addJob);
            },
          ),
          IconButton(
            tooltip: _grid ? s('common.view_list') : s('common.view_grid'),
            icon: Icon(
              _grid
                  ? CupertinoIcons.list_bullet
                  : CupertinoIcons.square_grid_2x2,
              size: 20,
            ),
            onPressed: () {
              HapticFeedback.selectionClick();
              setState(() => _grid = !_grid);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurface
                    : AppColors.lightBorder.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                onSubmitted: (v) {
                  HapticFeedback.lightImpact();
                  setState(() => _query = v.trim());
                },
                style: const TextStyle(fontSize: AppFontSize.subhead),
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: s('common.search'),
                  hintStyle: const TextStyle(
                    color: CupertinoColors.systemGrey,
                    fontSize: AppFontSize.subhead,
                  ),
                  prefixIcon: const Icon(
                    CupertinoIcons.search,
                    size: 18,
                    color: CupertinoColors.systemGrey,
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : CupertinoButton(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(36, 36),
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            _search.clear();
                            setState(() => _query = '');
                          },
                          child: Tooltip(
                            message: s('common.clear_search'),
                            child: const Icon(
                              CupertinoIcons.xmark_circle_fill,
                              size: 16,
                              color: CupertinoColors.systemGrey,
                            ),
                          ),
                        ),
                  suffixIconConstraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 11),
                ),
              ),
            ),
          ),
          if (widget.onlyMine)
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final st in Job.statuses)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AppleFilterChip(
                        dense: true,
                        label: s(Job.statusKey(st)),
                        selected: _status == st,
                        onTap: () => setState(() => _status = st),
                      ),
                    ),
                ],
              ),
            )
          else
            ref
                .watch(skillTypesProvider)
                .maybeWhen(
                  data: (types) => types.isEmpty
                      ? const SizedBox.shrink()
                      : SizedBox(
                          height: 38,
                          child: EdgeFade(
                            child: ListView(
                              physics: const BouncingScrollPhysics(),
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: AppleFilterChip(
                                    dense: true,
                                    label: s('common.all'),
                                    selected: _skillTypeId == null,
                                    onTap: () =>
                                        setState(() => _skillTypeId = null),
                                  ),
                                ),
                                ...types.map(
                                  (st) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: AppleFilterChip(
                                      dense: true,
                                      label: st.name,
                                      selected: _skillTypeId == st.id,
                                      onTap: () => setState(
                                        () =>
                                            _skillTypeId = _skillTypeId == st.id
                                            ? null
                                            : st.id,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                  orElse: () => const SizedBox.shrink(),
                ),
          const SizedBox(height: 6),
          Expanded(
            child: AppPagedList(
              key: ValueKey('$_query$_skillTypeId$_status'),
              fetch: (page) => ref
                  .read(jobRepositoryProvider)
                  .list(
                    page: page,
                    search: _query.isEmpty ? null : _query,
                    skillTypeId: _skillTypeId,
                    bbox: widget.initialBbox,
                    userId: widget.onlyMine
                        ? ref.read(currentUserProvider)?.id
                        : null,
                    status: widget.onlyMine ? _status : null,
                  ),
              gridDelegate: _grid
                  ? CardGridDelegate.of(
                      context,
                      mediaAspect: 1.5,
                      contentHeight: 112,
                    )
                  : null,
              itemBuilder: (_, j, _) =>
                  _grid ? JobGridCard(job: j) : JobCard(job: j),
              emptyImage: AppIllustrations.jobs,
              emptyMessage: widget.onlyMine
                  ? s('jobs.mine_empty')
                  : (_query.isNotEmpty || _skillTypeId != null)
                  ? s('jobs.empty_filtered')
                  : s('jobs.empty'),
              emptyAction: (_query.isNotEmpty || _skillTypeId != null)
                  ? EmptyAction(
                      label: s('common.reset'),
                      onTap: () {
                        _search.clear();
                        setState(() {
                          _query = '';
                          _skillTypeId = null;
                        });
                      },
                    )
                  : EmptyAction(
                      label: s('jobs.add'),
                      onTap: () => context.push(Routes.addJob),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
