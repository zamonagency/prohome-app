import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/constants/illustrations.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/state_views.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/time_ago.dart';
import '../../../l10n/strings.dart';
import '../../auth/auth_controller.dart';
import '../notifications_repository.dart';
import '../push_notifications_controller.dart';

final _notificationsProvider = FutureProvider.autoDispose((ref) async {
  if (!ref.watch(isAuthenticatedProvider)) return <AppNotification>[];
  final res = await ref.watch(notificationsRepositoryProvider).list();
  return res.items;
});

void _openNotification(BuildContext context, WidgetRef ref, AppNotification n) {
  if (!n.isRead) {
    ref.read(notificationsRepositoryProvider).markRead(n.id);
    ref.invalidate(_notificationsProvider);
    ref.invalidate(unreadCountProvider);
  }
  final id = n.entityId;
  if (id == null) return;
  switch ((n.entityType ?? '').toLowerCase()) {
    case 'chat':
      context.push(Routes.chat(id));
    case 'realestate':
    case 'real_estate':
    case 'real-estate':
      context.push(Routes.estate(id));
    case 'master':
      context.push(Routes.master(id));
    case 'job':
      context.push(Routes.job(id));
  }
}

IconData _iconForCategory(String? cat, String? entityType) {
  final t = (entityType ?? cat ?? '').toLowerCase();
  if (t.contains('chat')) return CupertinoIcons.chat_bubble_2_fill;
  if (t.contains('real') || t.contains('estate')) {
    return CupertinoIcons.house_fill;
  }
  if (t.contains('job')) return CupertinoIcons.briefcase_fill;
  if (t.contains('master')) return CupertinoIcons.hammer_fill;
  return CupertinoIcons.bell_fill;
}

Color _colorForCategory(String? cat, String? entityType) {
  final t = (entityType ?? cat ?? '').toLowerCase();
  if (t.contains('chat')) return AppColors.info;
  if (t.contains('real') || t.contains('estate')) return AppColors.primary;
  if (t.contains('job')) return AppColors.accent;
  if (t.contains('master')) return AppColors.indigo;
  return AppColors.primary;
}

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  final _scroll = ScrollController();
  final List<AppNotification> _items = [];
  int _page = 1;
  bool _hasMore = true;
  bool _loading = true;
  bool _loadingMore = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        ref
            .read(pushNotificationsControllerProvider)
            .requestPermissionIfNeeded(),
      );
    });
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
      final res = await ref.read(notificationsRepositoryProvider).list();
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
      final res = await ref
          .read(notificationsRepositoryProvider)
          .list(page: nextPage);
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

  Future<void> _delete(AppNotification n) async {
    final index = _items.indexOf(n);
    setState(() => _items.remove(n));
    try {
      await ref.read(notificationsRepositoryProvider).delete(n.id);
      if (!n.isRead) ref.invalidate(unreadCountProvider);
    } catch (_) {
      if (!mounted) return;
      setState(() => _items.insert(index.clamp(0, _items.length), n));
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(ref.read(stringsProvider)('common.error'))),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final authed = ref.watch(isAuthenticatedProvider);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(s('profile.notifications')),
        actions: [
          if (authed)
            // Ixcham belgi — sarlavha markazda qolsin.
            IconButton(
              tooltip: s('notif.read_all'),
              icon: const Icon(
                CupertinoIcons.checkmark_seal,
                color: AppColors.primary,
              ),
              onPressed: () async {
                unawaited(HapticFeedback.lightImpact());
                await ref.read(notificationsRepositoryProvider).markAllRead();
                ref.invalidate(unreadCountProvider);
                await _load(refresh: true);
                if (context.mounted) {
                  showAppToast(context, s('notif.read_all_done'));
                }
              },
            ),
        ],
      ),
      body: !authed
          ? EmptyView(
              imagePath: AppIllustrations.notifications,
              message: s('auth.need_login'),
              action: CupertinoButton(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                onPressed: () => context.push(Routes.login),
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
          ? const SkeletonList(height: 76)
          : _error != null && _items.isEmpty
          ? ErrorView(error: _error!, onRetry: () => _load(refresh: true))
          : _items.isEmpty
          ? EmptyView(
              imagePath: AppIllustrations.notifications,
              message: s('notif.empty'),
            )
          : RefreshIndicator.adaptive(
              onRefresh: () => _load(refresh: true),
              child: ListView.separated(
                controller: _scroll,
                padding: const EdgeInsets.all(16),
                itemCount: _items.length + (_loadingMore ? 1 : 0),
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  if (i >= _items.length) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Center(child: CupertinoActivityIndicator()),
                    );
                  }
                  final n = _items[i];
                  final icon = _iconForCategory(n.category, n.entityType);
                  final color = _colorForCategory(n.category, n.entityType);
                  final isDark =
                      Theme.of(context).brightness == Brightness.dark;

                  return Dismissible(
                    key: ValueKey('notif-${n.id}'),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      decoration: BoxDecoration(
                        color: AppColors.danger,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        CupertinoIcons.trash,
                        color: Colors.white,
                      ),
                    ),
                    onDismissed: (_) => _delete(n),
                    child: AppPressable(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        _openNotification(context, ref, n);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: n.isRead
                              ? context.colors.surface
                              : (isDark
                                    ? const Color(0xFF1E2822)
                                    : const Color(0xFFF0FDF4)),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: n.isRead
                                ? context.border.withValues(
                                    alpha: isDark ? 0.35 : 0.65,
                                  )
                                : AppColors.primary.withValues(alpha: 0.3),
                            width: 0.5,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(icon, color: color, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          n.title.isEmpty ? 'ProHome' : n.title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: AppFontSize.subhead,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        _when(
                                          n.createdAt,
                                          ref.read(localeProvider),
                                        ),
                                        style: TextStyle(
                                          fontSize: AppFontSize.caption2,
                                          color: context.muted,
                                        ),
                                      ),
                                      if (!n.isRead)
                                        Container(
                                          width: 7,
                                          height: 7,
                                          margin: const EdgeInsets.only(
                                            left: 6,
                                          ),
                                          decoration: const BoxDecoration(
                                            color: AppColors.primary,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                    ],
                                  ),
                                  if (n.body.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      n.body,
                                      style: TextStyle(
                                        fontSize: AppFontSize.footnote,
                                        height: 1.35,
                                        color: context.muted,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

/// 24 soatgacha — "5 daq", "3 soat"; kecha — "Kecha 08:59"; bir
/// haftagacha — "3 kun"; undan eski — faqat sana (uzun "sana + vaqt"
/// qatori ro'yxatda sarlavhani siqib qo'yardi).
String _when(String? iso, AppLang lang) {
  final d = DateTime.tryParse(iso ?? '')?.toLocal();
  if (d == null) return '';
  final now = DateTime.now();
  final diff = now.difference(d);
  if (diff.inHours < 24) return agoShort(d, lang);
  final y = now.subtract(const Duration(days: 1));
  if (d.year == y.year && d.month == y.month && d.day == y.day) {
    return '${AppStrings(lang)('chat.yesterday')} ${formatTime(iso)}';
  }
  if (diff.inDays < 7) return agoShort(d, lang);
  return formatDate(iso);
}
