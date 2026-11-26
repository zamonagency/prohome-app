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
import '../../../common/widgets/paged_list.dart';
import '../../../common/widgets/state_views.dart';
import '../../auth/auth_controller.dart';
import '../real_estate_repository.dart';
import '../widgets/real_estate_card.dart';
import 'filter_sheet.dart';

class RealEstateListPage extends ConsumerStatefulWidget {
  const RealEstateListPage({
    super.key,
    this.initialSearch,
    this.title,
    this.initialPropertyType,
    this.initialDealType,
    this.initialFilter,
    this.openFilterOnStart = false,
    this.onlyMine = false,
  });
  final String? initialSearch;
  final String? title;
  final String? initialPropertyType;
  final String? initialDealType;

  final RealEstateFilter? initialFilter;
  final bool openFilterOnStart;

  final bool onlyMine;

  @override
  ConsumerState<RealEstateListPage> createState() => _RealEstateListPageState();
}

class _RealEstateListPageState extends ConsumerState<RealEstateListPage> {
  late final _searchCtrl = TextEditingController(
    text: widget.initialSearch ?? widget.initialFilter?.search ?? '',
  );
  RealEstateFilter _filter = const RealEstateFilter();
  bool _grid = true;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(_onSearchChanged);
    _filter =
        widget.initialFilter?.copyWith(
          search: widget.initialSearch?.isNotEmpty ?? false
              ? widget.initialSearch
              : null,
        ) ??
        _filter.copyWith(
          search: widget.initialSearch?.isNotEmpty ?? false
              ? widget.initialSearch
              : null,
          propertyType: widget.initialPropertyType,
          dealType: widget.initialDealType,
        );
    if (widget.onlyMine) {
      final myId = ref.read(currentUserProvider)?.id;
      if (myId != null) _filter = _filter.copyWith(userId: myId);
    }
    if (widget.openFilterOnStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openFilter();
      });
    }
  }

  void _onSearchChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_onSearchChanged);
    _searchCtrl.dispose();
    super.dispose();
  }

  void _applySearch() {
    setState(() => _filter = _filter.copyWith(search: _searchCtrl.text.trim()));
  }

  Future<void> _openFilter() async {
    final res = await FilterSheet.show(context, _filter);
    if (res != null) {
      setState(() => _filter = res.copyWith(search: _searchCtrl.text.trim()));
    }
  }

  int get _activeFilters => [
    _filter.dealType,
    _filter.propertyType,
    _filter.rooms,
    _filter.minPrice,
    _filter.maxPrice,
    _filter.minArea ?? _filter.maxArea,
    _filter.postedBy,
    _filter.buildingCondition,
    _filter.locationId,
    _filter.sort,
    _filter.bbox,
  ].where((e) => e != null).length;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title ??
              (widget.onlyMine ? s('profile.my_listings') : s('cat.estates')),
        ),
        actions: [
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
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 42,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurface
                          : AppColors.lightBorder.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: _searchCtrl,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) {
                        HapticFeedback.lightImpact();
                        _applySearch();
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
                        suffixIcon: _searchCtrl.text.isEmpty
                            ? null
                            : CupertinoButton(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(36, 36),
                                onPressed: () {
                                  HapticFeedback.selectionClick();
                                  _searchCtrl.clear();
                                  _applySearch();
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
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 11,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Badge(
                  isLabelVisible: _activeFilters > 0,
                  label: Text('$_activeFilters'),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: context.isDark
                          ? AppColors.darkSurfaceAlt
                          : const Color(0xFFE9E9EE),
                      shape: BoxShape.circle,
                    ),
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(42, 42),
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        _openFilter();
                      },
                      child: const Icon(
                        CupertinoIcons.slider_horizontal_3,
                        color: AppColors.primary,
                        size: 19,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_filter.bbox != null ||
              (_filter.areaLabel != null && _filter.locationId != null))
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: InputChip(
                  avatar: const Icon(
                    CupertinoIcons.map,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  label: Text(_filter.areaLabel ?? s('filter.map_area')),
                  onDeleted: () {
                    HapticFeedback.selectionClick();
                    setState(
                      () => _filter = _filter.copyWith(
                        bbox: null,
                        locationId: _filter.areaLabel != null
                            ? null
                            : _filter.locationId,
                        areaLabel: null,
                      ),
                    );
                  },
                ),
              ),
            ),
          Expanded(
            child: AppPagedList(
              key: ValueKey(
                '${_filter.toQuery()}#${ref.watch(estatesVersionProvider)}',
              ),
              fetch: (page) => ref
                  .read(realEstateRepositoryProvider)
                  .list(page: page, filter: _filter),
              gridDelegate: _grid
                  ? CardGridDelegate.of(
                      context,
                      mediaAspect: 16 / 10,
                      contentHeight: 142,
                    )
                  : null,
              itemBuilder: (_, item, _) => _grid
                  ? RealEstateMiniCard(item: item, mine: widget.onlyMine)
                  : RealEstateCard(item: item, mine: widget.onlyMine),
              emptyImage: AppIllustrations.realEstate,
              emptyMessage: widget.onlyMine
                  ? s('estate.my_empty')
                  : s('common.empty'),
              emptyAction: widget.onlyMine
                  ? EmptyAction(
                      label: s('estate.add'),
                      onTap: () => context.push(Routes.addListing),
                    )
                  : (!_filter.isEmpty || _filter.bbox != null)
                  ? EmptyAction(
                      label: s('filter.reset_all'),
                      onTap: () {
                        _searchCtrl.clear();
                        setState(() => _filter = const RealEstateFilter());
                      },
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
