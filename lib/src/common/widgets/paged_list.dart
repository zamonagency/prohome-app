import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/settings_controller.dart';
import '../models/paginated.dart';
import 'state_views.dart';

typedef PageFetcher<T> = Future<Paginated<T>> Function(int page);

/// Cheksiz skroll + pull-to-refresh bilan universal ro'yxat/grid.
/// Tashqi paket ishlatmaydi — to'liq mustaqil.
class AppPagedList<T> extends ConsumerStatefulWidget {
  const AppPagedList({
    super.key,
    required this.fetch,
    required this.itemBuilder,
    this.pageSize = 20,
    this.padding = const EdgeInsets.all(16),
    this.separatorHeight = 12,
    this.gridDelegate,
    this.emptyMessage,
    this.emptyIcon = CupertinoIcons.tray,
    this.emptyImage,
  });

  final PageFetcher<T> fetch;
  final Widget Function(BuildContext, T, int) itemBuilder;
  final int pageSize;
  final EdgeInsets padding;
  final double separatorHeight;
  final SliverGridDelegate? gridDelegate;
  final String? emptyMessage;
  final IconData emptyIcon;
  final IconData? emptyImage;

  @override
  ConsumerState<AppPagedList<T>> createState() => AppPagedListState<T>();
}

class AppPagedListState<T> extends ConsumerState<AppPagedList<T>> {
  final _scroll = ScrollController();
  final List<T> _items = [];

  int _page = 1;
  bool _loading = false;
  bool _hasMore = true;
  bool _firstDone = false;
  Object? _error;
  // refresh() paytida hali tugamagan eski so'rov qaytib kelsa, uni rad
  // etish uchun (aks holda yangi, bo'shatilgan ro'yxatning ustiga eski
  // sahifa natijasi yozilib qolardi).
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _loadNext();
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 480) {
      _loadNext();
    }
  }

  Future<void> _loadNext() async {
    // Agar xato bo'lsa yoki allaqachon yuklanayotgan bo'lsa yoki elementlar tugagan bo'lsa —
    // skroll orqali takror-takror so'rov yuborib serverni va UI ni qotirmaymiz.
    if (_loading || !_hasMore || _error != null) return;
    final requestId = ++_requestId;
    setState(() => _loading = true);
    try {
      final res = await widget.fetch(_page);
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _items.addAll(res.items);
        _hasMore = res.hasMore;
        _page++;
        _error = null;
        _firstDone = true;
      });
      _fillViewportIfNeeded();
    } catch (e) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _error = e;
        _firstDone = true;
      });
    } finally {
      if (mounted && requestId == _requestId) setState(() => _loading = false);
    }
  }

  /// Sahifa ekranni to'ldirmasa skroll bo'lmaydi — keyingi sahifani o'zi yuklaydi.
  void _fillViewportIfNeeded() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _loading || !_hasMore || _error != null) return;
      if (!_scroll.hasClients) return;
      if (_scroll.position.maxScrollExtent <= 0) _loadNext();
    });
  }

  Future<void> _retryLoadNext() async {
    setState(() => _error = null);
    await _loadNext();
  }

  Future<void> refresh() async {
    _requestId++; // hali tugamagan eski _loadNext() ni rad etadi
    setState(() {
      _items.clear();
      _page = 1;
      _hasMore = true;
      _error = null;
      _firstDone = false;
      _loading = false;
    });
    await _loadNext();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    if (!_firstDone && _loading) {
      return const SkeletonList(count: 6);
    }
    if (_items.isEmpty && _error != null) {
      return ErrorView(error: _error!, onRetry: refresh);
    }
    if (_items.isEmpty) {
      return CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          CupertinoSliverRefreshControl(onRefresh: refresh),
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyView(
              icon: widget.emptyIcon,
              imagePath: widget.emptyImage,
              message: widget.emptyMessage,
            ),
          ),
        ],
      );
    }

    final footer = _loading
        ? const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CupertinoActivityIndicator(radius: 12)),
          )
        : (_error != null
              ? Center(
                  child: CupertinoButton(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    onPressed: _retryLoadNext,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(CupertinoIcons.arrow_clockwise, size: 14),
                        const SizedBox(width: 6),
                        Text(
                          s('common.retry'),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : const SizedBox(height: 8));

    return CustomScrollView(
      controller: _scroll,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        CupertinoSliverRefreshControl(onRefresh: refresh),
        SliverPadding(
          padding: widget.padding,
          sliver: widget.gridDelegate != null
              ? SliverGrid(
                  gridDelegate: widget.gridDelegate!,
                  delegate: SliverChildBuilderDelegate(
                    (c, i) => widget.itemBuilder(c, _items[i], i),
                    childCount: _items.length,
                  ),
                )
              : SliverList.separated(
                  itemCount: _items.length,
                  separatorBuilder: (_, _) =>
                      SizedBox(height: widget.separatorHeight),
                  itemBuilder: (c, i) => widget.itemBuilder(c, _items[i], i),
                ),
        ),
        SliverToBoxAdapter(child: footer),
      ],
    );
  }
}
