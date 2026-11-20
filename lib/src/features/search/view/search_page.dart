import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/constants/illustrations.dart';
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
    .family<List<String>, String>((
  ref,
  query,
) async {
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
              ? (e['title'] ?? e['name'] ?? e['q'] ?? e.toString()).toString()
              : e.toString(),
        )
        .where((s) => s.isNotEmpty)
        .toList();
  } catch (_) {
    return const [];
  }
});

/// Bosh sahifadagi qidiruv qatori aynan shu yerga olib keladi — "Uy, usta
/// yoki ish qidiring" degan va'daga mos, uchala turdagi natijalarni ham
/// bitta joyda, Apple Cupertino uslubidagi tablar, qidiruv tarixi va
/// avtomatik debounced qidiruv bilan ko'rsatadi.
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key, this.initialQuery});
  final String? initialQuery;

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  late final _ctrl = TextEditingController(text: widget.initialQuery ?? '');
  late final PageController _pageController = PageController(initialPage: 0);
  int _selectedSegment = 0;
  String _query = '';
  Timer? _debounce;
  List<String> _recentSearches = [];

  static const _popularTags = [
    'Toshkent',
    'Kvartira',
    'Ijara',
    'Hovli uy',
    'Santexnik',
    'Elektrik',
    'Malyar',
    'Kafelchi',
    'Yangi bino',
    'Ofis',
  ];

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery?.trim() ?? '';
    _ctrl.addListener(_onCtrlChanged);
    _loadHistory();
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
        // Tarixga faqat aniq qidiruv ("_triggerSearch") yoziladi — har bir
        // yarim yozilgan so'z ("kvart", "kvarti"...) bu yerda saqlanmaydi.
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

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Container(
          height: 38,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF1C1C1E)
                : const Color(0xFFE5E5EA).withValues(alpha: 0.7),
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
            style: const TextStyle(fontSize: 15),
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
                fontSize: 14,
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
                    ? const Color(0xFF1C1C1E)
                    : const Color(0xFFE5E5EA).withValues(alpha: 0.6),
                thumbColor: isDark ? const Color(0xFF2C2C2E) : Colors.white,
                children: {
                  0: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    child: Text(
                      s('cat.estates'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  1: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    child: Text(
                      s('cat.masters'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  2: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    child: Text(
                      s('cat.jobs'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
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
                // Live backend suggestions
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
                                  fontSize: 15,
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
                                              fontSize: 13,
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

                // Recent searches
                if (_recentSearches.isNotEmpty) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s('search.recent_searches'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: _clearHistory,
                        child: Text(
                          s('search.clear_history'),
                          style: TextStyle(
                            color: context.muted,
                            fontSize: 13,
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
                                  fontSize: 13,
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
                // Popular searches
                Text(
                  s('search.popular_tags'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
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
                                fontSize: 13,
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
