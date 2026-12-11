import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/constants/illustrations.dart';
import '../../../common/models/paginated.dart';
import '../../../common/widgets/app_pressable.dart';
import '../../../common/widgets/paged_list.dart';
import '../../../core/providers.dart';
import '../../jobs/job_repository.dart';
import '../../jobs/widgets/job_card.dart';
import '../../masters/master_repository.dart';
import '../../masters/widgets/master_card.dart';
import '../../realestate/real_estate_repository.dart';
import '../../realestate/widgets/real_estate_card.dart';

final searchSuggestionsProvider = FutureProvider.autoDispose
    .family<List<String>, String>((ref, query) async {
      final q = query.trim();
      if (q.length < 2) return const [];
      try {
        final api = ref.watch(apiClientProvider);
        final res = await api.get(
          '/search/suggestions',
          query: {'q': q},
          auth: false,
        );
        final list = res is List ? res : (res is Map ? res['data'] : null);
        return (list is List ? list : const [])
            .map(
              (e) => e is Map
                  ? (e['title'] ?? e['name'] ?? e['q'] ?? e.toString())
                        .toString()
                  : e.toString(),
            )
            .where((s) => s.isNotEmpty)
            .toList();
      } catch (_) {
        return const [];
      }
    });

/// Har bir bo'limdagi natijalar soni (tab yorlig'ida ko'rsatish uchun):
/// `limit=1` so'rovidagi `meta.total`.
final _searchCountsProvider = FutureProvider.autoDispose
    .family<List<int?>, String>((ref, q) async {
      Future<int?> safe(Future<int> f) async {
        try {
          return await f;
        } catch (_) {
          return null;
        }
      }

      return Future.wait([
        safe(
          ref
              .read(realEstateRepositoryProvider)
              .list(limit: 50, filter: RealEstateFilter(search: q))
              .then(_uniqueTotal),
        ),
        safe(
          ref
              .read(masterRepositoryProvider)
              .list(limit: 50, search: q)
              .then(_uniqueTotal),
        ),
        safe(
          ref
              .read(jobRepositoryProvider)
              .list(limit: 50, search: q)
              .then(_uniqueTotal),
        ),
      ]);
    });

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key, this.initialQuery});
  final String? initialQuery;

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  late final _ctrl = TextEditingController(text: widget.initialQuery ?? '');
  late final PageController _pageController = PageController();
  int _selectedSegment = 0;
  String _query = '';
  Timer? _debounce;
  List<String> _recentSearches = [];

  List<String> get _popularTags => ref
      .read(stringsProvider)('search.popular_list')
      .split('|')
      .where((e) => e.trim().isNotEmpty)
      .toList();

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery?.trim() ?? '';
    _ctrl.addListener(_onCtrlChanged);
    if (_query.length >= 2) {
      unawaited(_saveHistory(_query));
    } else {
      unawaited(_loadHistory());
    }
  }

  void _onCtrlChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.removeListener(_onCtrlChanged);
    _ctrl.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList('recent_searches_list') ?? [];
      if (mounted) setState(() => _recentSearches = list);
    } catch (_) {}
  }

  Future<void> _saveHistory(String query) async {
    final q = query.trim();
    if (q.length < 2) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList('recent_searches_list') ?? [];
      list.remove(q);
      list.insert(0, q);
      if (list.length > 10) list.removeLast();
      await prefs.setStringList('recent_searches_list', list);
      if (mounted) setState(() => _recentSearches = list);
    } catch (_) {}
  }

  Future<void> _clearHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('recent_searches_list');
      if (mounted) setState(() => _recentSearches = []);
    } catch (_) {}
  }

  void _onQueryChanged(String val) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 380), () {
      if (!mounted) return;
      final trimmed = val.trim();
      if (trimmed != _query) {
        setState(() => _query = trimmed);
      }
    });
  }

  void _triggerSearch(String q) {
    HapticFeedback.lightImpact();
    _ctrl.text = q;
    setState(() => _query = q.trim());
    _saveHistory(q);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final counts = _query.isEmpty
        ? null
        : ref.watch(_searchCountsProvider(_query)).value;
    // Joriy bo'limda natija yo'q, boshqasida bor bo'lsa — o'sha bo'limga
    // o'tamiz ("Elektrik" → Ustalar), aks holda foydalanuvchi bo'sh
    // ro'yxatni ko'rib, hech narsa topilmadi deb o'ylaydi.
    if (_query.isNotEmpty) {
      ref.listen(_searchCountsProvider(_query), (_, next) {
        final c = next.value;
        if (c == null || (c[_selectedSegment] ?? 0) > 0) return;
        final i = c.indexWhere((n) => (n ?? 0) > 0);
        if (i < 0 || !mounted) return;
        setState(() => _selectedSegment = i);
        // PageView hali qurilmagan bo'lishi mumkin — keyingi kadrda.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_pageController.hasClients) _pageController.jumpToPage(i);
        });
      });
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Container(
          height: 38,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurface
                : AppColors.lightBorder.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: _ctrl,
            autofocus: widget.initialQuery == null,
            textInputAction: TextInputAction.search,
            onChanged: _onQueryChanged,
            onSubmitted: (v) {
              final trimmed = v.trim();
              if (trimmed.isNotEmpty) {
                _triggerSearch(trimmed);
              }
            },
            style: const TextStyle(fontSize: AppFontSize.body),
            decoration: InputDecoration(
              isDense: true,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              prefixIcon: const Icon(
                CupertinoIcons.search,
                size: 18,
                color: CupertinoColors.systemGrey,
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 36,
                minHeight: 36,
              ),
              suffixIcon: _ctrl.text.isNotEmpty
                  ? CupertinoButton(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(36, 36),
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        _ctrl.clear();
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
                    )
                  : null,
              suffixIconConstraints: const BoxConstraints(
                minWidth: 36,
                minHeight: 36,
              ),
              hintText: s('home.search_hint'),
              hintStyle: const TextStyle(
                color: CupertinoColors.systemGrey,
                fontSize: AppFontSize.subhead,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 9),
            ),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SizedBox(
              width: double.infinity,
              child: CupertinoSlidingSegmentedControl<int>(
                groupValue: _selectedSegment,
                backgroundColor: isDark
                    ? AppColors.darkSurface
                    : AppColors.lightBorder.withValues(alpha: 0.6),
                thumbColor: context.elevatedFill,
                children: {
                  0: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _tabLabel(s('cat.estates'), counts, 0),
                        maxLines: 1,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: AppFontSize.footnote,
                        ),
                      ),
                    ),
                  ),
                  1: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _tabLabel(s('cat.masters'), counts, 1),
                        maxLines: 1,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: AppFontSize.footnote,
                        ),
                      ),
                    ),
                  ),
                  2: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _tabLabel(s('cat.jobs'), counts, 2),
                        maxLines: 1,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: AppFontSize.footnote,
                        ),
                      ),
                    ),
                  ),
                },
                onValueChanged: (val) {
                  if (val != null) {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedSegment = val);
                    if (_pageController.hasClients) {
                      _pageController.jumpToPage(val);
                    }
                  }
                },
              ),
            ),
          ),
        ),
      ),
      body: _query.isEmpty
          ? ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                if (_ctrl.text.trim().length >= 2)
                  ref
                      .watch(searchSuggestionsProvider(_ctrl.text))
                      .maybeWhen(
                        data: (suggestions) {
                          if (suggestions.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Takliflar',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: AppFontSize.body,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: suggestions.map((sug) {
                                  return AppPressable(
                                    onTap: () => _triggerSearch(sug),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withValues(
                                          alpha: 0.12,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: AppColors.primary.withValues(
                                            alpha: 0.25,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            CupertinoIcons.search,
                                            size: 14,
                                            color: AppColors.primary,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            sug,
                                            style: TextStyle(
                                              fontSize: AppFontSize.footnote,
                                              fontWeight: FontWeight.w700,
                                              color: context.primaryText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 20),
                            ],
                          );
                        },
                        orElse: () => const SizedBox.shrink(),
                      ),

                if (_recentSearches.isNotEmpty) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s('search.recent_searches'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: AppFontSize.body,
                        ),
                      ),
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: _clearHistory,
                        child: Text(
                          s('search.clear_history'),
                          style: TextStyle(
                            color: context.muted,
                            fontSize: AppFontSize.footnote,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _recentSearches.map((item) {
                      return AppPressable(
                        onTap: () => _triggerSearch(item),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: context.colors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: context.border.withValues(alpha: 0.6),
                              width: 0.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                CupertinoIcons.clock,
                                size: 14,
                                color: context.muted,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                item,
                                style: const TextStyle(
                                  fontSize: AppFontSize.footnote,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                ],
                Text(
                  s('search.popular_tags'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: AppFontSize.body,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _popularTags.map((tag) {
                    return AppPressable(
                      onTap: () => _triggerSearch(tag),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              CupertinoIcons.flame_fill,
                              size: 14,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              tag,
                              style: TextStyle(
                                fontSize: AppFontSize.footnote,
                                fontWeight: FontWeight.w600,
                                color: context.primaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            )
          : PageView(
              controller: _pageController,
              onPageChanged: (i) {
                HapticFeedback.selectionClick();
                setState(() => _selectedSegment = i);
              },
              children: [
                AppPagedList(
                  key: ValueKey('estate$_query'),
                  fetch: (page) => ref
                      .read(realEstateRepositoryProvider)
                      .list(
                        page: page,
                        filter: RealEstateFilter(
                          search: _query.isEmpty ? null : _query,
                        ),
                      ),
                  itemBuilder: (_, item, _) => RealEstateCard(item: item),
                  emptyImage: AppIllustrations.emptySearch,
                  emptyMessage: s('search.empty_estates'),
                ),
                AppPagedList(
                  key: ValueKey('master$_query'),
                  fetch: (page) => ref
                      .read(masterRepositoryProvider)
                      .list(page: page, search: _query.isEmpty ? null : _query),
                  itemBuilder: (_, m, _) => MasterCard(master: m),
                  emptyImage: AppIllustrations.emptySearch,
                  emptyMessage: s('search.empty_masters'),
                ),
                AppPagedList(
                  key: ValueKey('job$_query'),
                  fetch: (page) => ref
                      .read(jobRepositoryProvider)
                      .list(page: page, search: _query.isEmpty ? null : _query),
                  itemBuilder: (_, j, _) => JobCard(job: j),
                  emptyImage: AppIllustrations.emptySearch,
                  emptyMessage: s('search.empty_jobs'),
                ),
              ],
            ),
    );
  }
}

/// "Ko‘chmas mulk (3)" — son ma'lum bo'lsa qo'shiladi.
String _tabLabel(String title, List<int?>? counts, int i) {
  final n = counts == null ? null : counts[i];
  return n == null ? title : '$title ($n)';
}

/// Lotin+kirill qidiruvi bitta e'lonni ikki marta sanamasin: bitta sahifaga
/// sig'sa — takrorsiz elementlar soni, aks holda server jami.
int _uniqueTotal(Paginated<Object?> p) =>
    p.totalPages <= 1 ? p.items.length : p.total;
