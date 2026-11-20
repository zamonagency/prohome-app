import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/constants/illustrations.dart';
import '../../../common/widgets/app_network_image.dart';
import '../../../common/widgets/app_pressable.dart';
import '../../../common/widgets/state_views.dart';
import '../../../core/utils/time_ago.dart';
import '../../auth/auth_controller.dart';
import '../chat_model.dart';
import '../chat_repository.dart';

final myChatsProvider = FutureProvider.autoDispose<List<Chat>>((ref) async {
  if (!ref.watch(isAuthenticatedProvider)) return <Chat>[];
  final res = await ref.watch(chatRepositoryProvider).myChats();
  return res.items;
});

class ChatsPage extends ConsumerStatefulWidget {
  const ChatsPage({super.key});

  @override
  ConsumerState<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends ConsumerState<ChatsPage> {
  final _scroll = ScrollController();
  final List<Chat> _items = [];
  int _page = 1;
  bool _hasMore = true;
  bool _loading = true;
  bool _loadingMore = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _load(refresh: true);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.hasClients &&
        _scroll.position.pixels >= _scroll.position.maxScrollExtent - 200 &&
        !_loading &&
        !_loadingMore &&
        _hasMore) {
      _loadMore();
    }
  }

  Future<void> _load({bool refresh = false}) async {
    if (!ref.read(isAuthenticatedProvider)) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    if (refresh) {
      setState(() {
        _page = 1;
        _loading = true;
        _error = null;
      });
    }
    try {
      final res = await ref.read(chatRepositoryProvider).myChats(
        page: 1,
        limit: 20,
      );
      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(res.items);
        _hasMore = res.hasMore;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore) return;
    setState(() => _loadingMore = true);
    try {
      final nextPage = _page + 1;
      final res = await ref.read(chatRepositoryProvider).myChats(
        page: nextPage,
        limit: 20,
      );
      if (!mounted) return;
      setState(() {
        _page = nextPage;
        _items.addAll(res.items);
        _hasMore = res.hasMore;
      });
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final authed = ref.watch(isAuthenticatedProvider);

    return Scaffold(
      appBar: AppBar(title: Text(s('nav.chats'))),
      body: !authed
          ? EmptyView(
              imagePath: AppIllustrations.chat,
              message: s('auth.need_login'),
              action: CupertinoButton(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                onPressed: () => context.push(Routes.registerFlow),
                child: Text(
                  s('auth.login'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          : _loading
          ? const SkeletonList(count: 6, height: 72)
          : _error != null && _items.isEmpty
          ? ErrorView(
              error: _error!,
              onRetry: () => _load(refresh: true),
            )
          : _items.isEmpty
          ? EmptyView(
              imagePath: AppIllustrations.chat,
              message: s('chat.empty'),
            )
          : RefreshIndicator.adaptive(
              onRefresh: () => _load(refresh: true),
              child: ListView.separated(
                controller: _scroll,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(0, 6, 0, 92),
                itemCount: _items.length + (_loadingMore ? 1 : 0),
                separatorBuilder: (_, _) => Divider(
                  height: 0.5,
                  indent: 76,
                  color: Theme.of(context).dividerTheme.color,
                ),
                itemBuilder: (_, i) {
                  if (i >= _items.length) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Center(
                        child: CupertinoActivityIndicator(radius: 10),
                      ),
                    );
                  }
                  final c = _items[i];
                  return AppPressable(
                    onTap: () async {
                      HapticFeedback.selectionClick();
                      await context.push(
                        '${Routes.chat(c.id)}?title=${Uri.encodeComponent(c.title)}',
                      );
                      _load(refresh: true);
                    },
                    child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: context.border.withValues(
                                          alpha: context.isDark ? 0.35 : 0.65,
                                        ),
                                        width: 0.5,
                                      ),
                                    ),
                                    child: ClipOval(
                                      child: c.avatar.isEmpty
                                          // Apple uslubi: avatar yo'q bo'lsa ism bosh harflari
                                          ? Container(
                                              width: 52,
                                              height: 52,
                                              color: AppColors.primary.withValues(
                                                alpha: context.isDark ? 0.2 : 0.12,
                                              ),
                                              alignment: Alignment.center,
                                              child: Text(
                                                _initials(c.title),
                                                style: const TextStyle(
                                                  color: AppColors.primary,
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 17,
                                                ),
                                              ),
                                            )
                                          : AppNetworkImage(
                                              raw: c.avatar,
                                              width: 52,
                                              height: 52,
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                c.title,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 15.5,
                                                  letterSpacing: -0.3,
                                                ),
                                              ),
                                            ),
                                            if (c.lastMessage?.createdAt !=
                                                null)
                                              Text(
                                                _ago(c.lastMessage!.createdAt!),
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: CupertinoColors
                                                      .systemGrey,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                c.lastMessage?.content ??
                                                    (c.lastMessage?.isMedia ??
                                                            false
                                                        ? '📷 ${s('chat.photo')}'
                                                        : ''),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 13.5,
                                                  color: context.muted,
                                                  letterSpacing: -0.2,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            const Icon(
                                              CupertinoIcons.chevron_right,
                                              size: 13,
                                              color:
                                                  CupertinoColors.systemGrey3,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
    final letters = parts.take(2).map((e) => e[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  String _ago(String iso) {
    final d = DateTime.tryParse(iso);
    if (d == null) return '';
    return agoShort(d.toLocal(), ref.read(settingsProvider).lang);
  }
}
