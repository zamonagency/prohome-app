import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/constants/illustrations.dart';
import '../../../common/widgets/card_grid.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/list_search_field.dart';
import '../../../common/widgets/paged_list.dart';
import '../../../common/widgets/state_views.dart';
import '../master_model.dart';
import '../master_repository.dart';
import '../widgets/master_card.dart';

class MastersPage extends ConsumerStatefulWidget {
  const MastersPage({super.key});

  @override
  ConsumerState<MastersPage> createState() => _MastersPageState();
}

class _MastersPageState extends ConsumerState<MastersPage> {
  final _search = TextEditingController();
  int? _skillTypeId;
  bool _onlyFree = false;
  MasterWorkType? _workType;
  String _query = '';
  bool _grid = true;

  /// `GET /masters?sort=` — null: yangilari.
  String? _sort;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _pickSort() async {
    final s = ref.read(stringsProvider);
    final opts = <String?, String>{
      null: s('filter.sort_newest'),
      'rating': s('master.sort_rating'),
      'popular': s('filter.sort_popular'),
      'cheapest': s('filter.sort_cheapest'),
      'expensive': s('filter.sort_expensive'),
    };
    final picked = await showCupertinoModalPopup<(String?,)>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(s('filter.sort')),
        actions: [
          for (final e in opts.entries)
            CupertinoActionSheetAction(
              isDefaultAction: e.key == _sort,
              onPressed: () => Navigator.of(ctx).pop((e.key,)),
              child: Text(e.value),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(s('common.cancel')),
        ),
      ),
    );
    if (picked != null && mounted) setState(() => _sort = picked.$1);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final skillTypes = ref.watch(skillTypesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(s('cat.masters')),
        actions: [
          IconButton(
            tooltip: s('filter.sort'),
            icon: Icon(
              CupertinoIcons.arrow_up_arrow_down,
              size: 20,
              color: _sort != null ? AppColors.primary : null,
            ),
            onPressed: _pickSort,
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
            child: ListSearchField(
              controller: _search,
              onSearch: (q) => setState(() => _query = q),
            ),
          ),
          SizedBox(
            height: 38,
            child: EdgeFade(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: AppleFilterChip(
                      dense: true,
                      label: s('master.free_now'),
                      selected: _onlyFree,
                      icon: CupertinoIcons.sparkles,
                      onTap: () => setState(() => _onlyFree = !_onlyFree),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: AppleFilterChip(
                      dense: true,
                      label: s('master.team'),
                      selected: _workType == MasterWorkType.team,
                      icon: CupertinoIcons.person_2_fill,
                      onTap: () => setState(
                        () => _workType = _workType == MasterWorkType.team
                            ? null
                            : MasterWorkType.team,
                      ),
                    ),
                  ),
                  ...skillTypes.maybeWhen(
                    data: (list) => list
                        .map(
                          (t) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: AppleFilterChip(
                              dense: true,
                              label: t.name,
                              selected: _skillTypeId == t.id,
                              onTap: () => setState(
                                () => _skillTypeId = _skillTypeId == t.id
                                    ? null
                                    : t.id,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    orElse: () => const <Widget>[],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: AppPagedList(
              key: ValueKey('$_query$_skillTypeId$_onlyFree$_workType$_sort'),
              fetch: (page) => ref
                  .read(masterRepositoryProvider)
                  .list(
                    page: page,
                    search: _query.isEmpty ? null : _query,
                    skillTypeId: _skillTypeId,
                    onlyFree: _onlyFree,
                    workType: _workType,
                    sort: _sort,
                  ),
              gridDelegate: _grid
                  ? CardGridDelegate.of(
                      context,
                      mediaAspect: 1.15,
                      contentHeight: 132,
                    )
                  : null,
              itemBuilder: (_, m, _) =>
                  _grid ? MasterGridCard(master: m) : MasterCard(master: m),
              emptyImage: AppIllustrations.master,
            ),
          ),
        ],
      ),
    );
  }
}
