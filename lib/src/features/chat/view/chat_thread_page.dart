import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/app_network_image.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/photo_source_sheet.dart';
import '../../../common/widgets/protected_network_image.dart';
import '../../../common/widgets/state_views.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/error_reporter.dart';
import '../../../core/utils/formatters.dart';
import '../../account/account_pages.dart';
import '../../auth/auth_controller.dart';
import '../../notifications/push_notifications_controller.dart';
import '../chat_day_label.dart';
import '../chat_model.dart';
import '../chat_repository.dart';
import '../chat_socket.dart';

/// Suhbat sarlavhasi uchun: suhbatdosh (usta yoki mijoz) ma'lumoti.
final _chatMetaProvider = FutureProvider.autoDispose.family<Chat?, int>((
  ref,
  id,
) async {
  try {
    final page = await ref.read(chatRepositoryProvider).myChats(limit: 100);
    for (final c in page.items) {
      if (c.id == id) return c;
    }
  } catch (e, st) {
    reportError(e, st, 'chat.findChat');
  }
  return null;
});

class ChatThreadPage extends ConsumerStatefulWidget {
  const ChatThreadPage({super.key, required this.chatId, this.title});
  final int chatId;
  final String? title;

  @override
  ConsumerState<ChatThreadPage> createState() => _ChatThreadPageState();
}

class _ChatThreadPageState extends ConsumerState<ChatThreadPage>
    with WidgetsBindingObserver {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _loading = true;
  bool _sending = false;
  Object? _error;
  Timer? _pollTimer;
  bool _isPolling = false;
  static const _maxPollPages = 10;

  int _page = 1;
  bool _hasMoreOlder = true;
  bool _loadingOlder = false;

  @override
  void initState() {
    super.initState();
    _input.addListener(_onInputChanged);
    WidgetsBinding.instance.addObserver(this);
    _scroll.addListener(_onScroll);
    _load();
    _startPolling();
    _listenSocket();
  }

  StreamSubscription<ChatSocketEvent>? _socketSub;
  ChatSocket? _socket;

  void _listenSocket() {
    final socket = ref.read(chatSocketProvider);
    if (socket == null) return;
    _socket = socket;
    socket.connected.addListener(_startPolling);
    _socketSub = socket.events.listen((e) {
      if (!mounted) return;
      if (e.chatId != null && e.chatId != widget.chatId) return;
      final raw = e.message;
      if (raw != null && e.chatId == widget.chatId) {
        try {
          final msg = ChatMessage.fromJson(raw);
          if (msg.id != 0) {
            final isNew = !_messages.any((m) => m.id == msg.id);
            if (isNew) {
              setState(() => _messages.add(msg));
              _jumpToEnd();
            }
            return;
          }
        } catch (e, st) {
          reportError(e, st, 'chat.socketMessage');
        }
      }
      unawaited(_pollSilent());
    });
  }

  void _onScroll() {
    if (_scroll.hasClients &&
        _scroll.position.pixels < 80 &&
        !_loadingOlder &&
        _hasMoreOlder &&
        !_loading) {
      _loadOlder();
    }
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    WidgetsBinding.instance.removeObserver(this);
    _pollTimer?.cancel();
    _pollTimer = null;
    unawaited(_socketSub?.cancel());
    _socket?.connected.removeListener(_startPolling);
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startPolling();
      _pollSilent();
    } else if (state == AppLifecycleState.paused) {
      _pollTimer?.cancel();
      _pollTimer = null;
    }
  }

  /// Ketma-ket "bo'sh" (yangi xabarsiz) so'rovlar soni. Socket ulanmagan
  /// paytda polling 4 soniyadan boshlanadi va suhbat jim bo'lsa 15 soniyagacha
  /// sekinlashadi. So'rovlar `afterId` bilan faqat yangi xabarlarni oladi.
  int _idlePolls = 0;

  void _startPolling() {
    _pollTimer?.cancel();
    final live = _socket?.connected.value ?? false;
    final secs = live ? 20 : (4 + _idlePolls * 2).clamp(4, 15);
    late final Timer timer;
    timer = Timer(Duration(seconds: secs), () async {
      await _pollSilent();
      // Sahifa yopilgan yoki ilova fonga o'tgan bo'lsa qayta rejalashtirilmaydi.
      if (mounted && identical(_pollTimer, timer)) _startPolling();
    });
    _pollTimer = timer;
  }

  Future<void> _loadOlder() async {
    if (_loadingOlder || !_hasMoreOlder) return;
    _loadingOlder = true;
    try {
      final nextPage = _page + 1;
      final res = await ref
          .read(chatRepositoryProvider)
          .messages(widget.chatId, page: nextPage);
      if (!mounted) return;
      if (res.items.isEmpty) {
        setState(() => _hasMoreOlder = false);
      } else {
        final existingIds = _messages.map((m) => m.id).toSet();
        final uniqueOlder =
            res.items.where((m) => !existingIds.contains(m.id)).toList()
              ..sort((a, b) => a.id.compareTo(b.id));
        if (uniqueOlder.isEmpty) {
          setState(() {
            _page = nextPage;
            _hasMoreOlder = res.hasMore && res.items.length >= 30;
          });
        } else {
          final oldScrollExtent = _scroll.position.maxScrollExtent;
          final oldPixels = _scroll.position.pixels;
          setState(() {
            _page = nextPage;
            _hasMoreOlder = res.hasMore && res.items.length >= 30;
            _messages.insertAll(0, uniqueOlder);
          });
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_scroll.hasClients) {
              final newScrollExtent = _scroll.position.maxScrollExtent;
              _scroll.jumpTo(oldPixels + (newScrollExtent - oldScrollExtent));
            }
          });
        }
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loadingOlder = false);
    }
  }

  /// Oxirgi ma'lum xabardan keyingilarini `afterId` bilan oladi. Server
  /// parametrni bilmasa (eski xabarlar ham qaytsa) `null` qaytaradi va
  /// sahifali usulga o'tiladi.
  ///
  /// Kursor faqat HTTP orqali olingan xabarlardan suriladi: socket keltirgan
  /// xabar oradagi o'tkazib yuborilganlarni yashirib qo'ymasligi uchun.
  int _syncedId = 0;

  void _markSynced(Iterable<ChatMessage> items) {
    for (final m in items) {
      if (m.id > _syncedId) _syncedId = m.id;
    }
  }

  Future<List<ChatMessage>?> _fetchAfter(
    ChatRepository repo,
    Set<int> knownIds,
  ) async {
    if (_syncedId <= 0) return null;
    var after = _syncedId;
    final fetched = <ChatMessage>[];
    for (var i = 0; i < _maxPollPages; i++) {
      final res = await repo.messages(widget.chatId, afterId: after, limit: 50);
      if (res.items.any((m) => m.id <= after)) return null;
      _markSynced(res.items);
      fetched.addAll(res.items.where((m) => !knownIds.contains(m.id)));
      if (res.items.length < 50) break;
      after = res.items.map((m) => m.id).reduce((a, b) => a > b ? a : b);
    }
    return fetched;
  }

  Future<List<ChatMessage>> _fetchPaged(
    ChatRepository repo,
    Set<int> knownIds,
  ) async {
    final fetched = <ChatMessage>[];
    for (var page = 1; page <= _maxPollPages; page++) {
      final res = await repo.messages(widget.chatId, page: page);
      _markSynced(res.items);
      fetched.addAll(res.items.where((m) => !knownIds.contains(m.id)));
      final reachedKnown = res.items.any((m) => knownIds.contains(m.id));
      if (reachedKnown || res.items.length < 30 || !res.hasMore) break;
    }
    return fetched;
  }

  Future<void> _pollSilent() async {
    if (!mounted || _isPolling || _loading) return;
    _isPolling = true;
    try {
      final repo = ref.read(chatRepositoryProvider);
      final knownIds = _messages.map((m) => m.id).toSet();
      final fetched =
          await _fetchAfter(repo, knownIds) ??
          await _fetchPaged(repo, knownIds);
      if (!mounted) return;
      final currentIds = _messages.map((m) => m.id).toSet();
      final brandNew = fetched.where((m) => !currentIds.contains(m.id)).toList()
        ..sort((a, b) => a.id.compareTo(b.id));

      if (brandNew.isEmpty) _idlePolls++;
      if (brandNew.isNotEmpty) {
        final wasAtBottom =
            !_scroll.hasClients ||
            (_scroll.position.maxScrollExtent - _scroll.position.pixels) < 80;

        _idlePolls = 0;
        setState(() {
          _messages.addAll(brandNew);
        });

        if (wasAtBottom) {
          _jumpToEnd();
        }
      }
    } catch (_) {
    } finally {
      _isPolling = false;
    }
  }

  Future<void> _load() async {
    try {
      _page = 1;
      final res = await ref
          .read(chatRepositoryProvider)
          .messages(widget.chatId);
      if (!mounted) return;
      _syncedId = 0;
      _markSynced(res.items);
      setState(() {
        _messages
          ..clear()
          ..addAll([...res.items]..sort((a, b) => a.id.compareTo(b.id)));
        _hasMoreOlder = res.hasMore && res.items.length >= 30;
        _loading = false;
      });
      _jumpToEnd();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  void _restoreInput(String text) {
    if (_input.text.isEmpty) _input.text = text;
  }

  void _jumpToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  bool _hasText = false;

  void _onInputChanged() {
    final has = _input.text.trim().isNotEmpty;
    if (has != _hasText && mounted) setState(() => _hasText = has);
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    _input.clear();
    _idlePolls = 0;
    try {
      final msg = await ref
          .read(chatRepositoryProvider)
          .sendText(widget.chatId, text);
      if (!mounted) return;
      setState(() {
        if (!_messages.any((m) => m.id == msg.id)) _messages.add(msg);
      });
      _jumpToEnd();
      // Birinchi xabardan keyin javobni o'tkazib yubormaslik uchun.
      unawaited(
        ref
            .read(pushNotificationsControllerProvider)
            .requestPermissionIfNeeded(),
      );
    } on ApiException catch (e) {
      if (mounted) {
        unawaited(showAppErrorDialog(context, e.message));
        _restoreInput(text);
      }
    } catch (_) {
      if (mounted) {
        _restoreInput(text);
        showAppToast(context, ref.read(stringsProvider)('chat.send_failed'));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _sendImage() async {
    if (_sending) return;
    final s = ref.read(stringsProvider);
    final source = await pushPhotoSourcePicker(
      context,
      title: s('support.pick_source'),
    );
    if (source == null) return;
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    setState(() => _sending = true);
    final caption = _input.text.trim();
    try {
      final msg = await ref
          .read(chatRepositoryProvider)
          .sendImage(widget.chatId, picked.path, content: caption);
      if (!mounted) return;
      _input.clear();
      setState(() {
        if (!_messages.any((m) => m.id == msg.id)) _messages.add(msg);
      });
      _jumpToEnd();
    } on ApiException catch (e) {
      if (mounted) unawaited(showAppErrorDialog(context, e.message));
    } catch (_) {
      if (mounted) unawaited(showAppErrorDialog(context, s('common.error')));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<int?> _peerUserId() async {
    final me = ref.read(currentUserProvider);
    if (me == null) return null;
    final chats = await ref.read(chatRepositoryProvider).myChats(limit: 100);
    final chat = chats.items.where((c) => c.id == widget.chatId).firstOrNull;
    if (chat == null) return null;
    final peer = chat.userId == me.id ? chat.master?.user?.id : chat.userId;
    return peer == null || peer == 0 || peer == me.id ? null : peer;
  }

  Future<void> _openMenu() async {
    final s = ref.read(stringsProvider);
    final action = await showCupertinoModalPopup<String>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(ctx, 'block'),
            child: Text('${s('account.block')} / ${s('account.unblock')}'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(ctx),
          child: Text(s('common.cancel')),
        ),
      ),
    );
    if (action != 'block' || !mounted) return;
    try {
      final peer = await _peerUserId();
      if (!mounted) return;
      if (peer == null) {
        unawaited(showAppErrorDialog(context, s('common.error')));
        return;
      }
      await toggleBlockUser(
        context,
        ref,
        userId: peer,
        name: widget.title ?? s('nav.chats'),
      );
    } on ApiException catch (e) {
      if (mounted) unawaited(showAppErrorDialog(context, e.message));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final me = ref.watch(currentUserProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: _ChatTitle(
          chat: ref.watch(_chatMetaProvider(widget.chatId)).value,
          fallback: widget.title ?? s('nav.chats'),
          myId: me?.id,
        ),
        actions: [
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            onPressed: _openMenu,
            child: const Icon(CupertinoIcons.ellipsis_circle, size: 24),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const LoadingView()
                : _error != null && _messages.isEmpty
                ? ErrorView(error: _error!, onRetry: _load)
                : _messages.isEmpty
                ? EmptyView(
                    icon: CupertinoIcons.chat_bubble_2,
                    message: s('chat.empty_thread'),
                  )
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    itemCount: _messages.length + (_loadingOlder ? 1 : 0),
                    itemBuilder: (_, i) {
                      if (_loadingOlder && i == 0) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Center(child: CupertinoActivityIndicator()),
                        );
                      }
                      final idx = _loadingOlder ? i - 1 : i;
                      final m = _messages[idx];
                      final mine = me != null && m.senderId == me.id;
                      final day = formatDate(m.createdAt);
                      final prevDay = idx > 0
                          ? formatDate(_messages[idx - 1].createdAt)
                          : null;
                      final bubble = _Bubble(
                        message: m,
                        mine: mine,
                        isDark: isDark,
                      );
                      if (day.isEmpty || day == prevDay) return bubble;
                      final dayLabel = chatDayLabel(
                        day,
                        ref.read(stringsProvider),
                      );
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: context.groupedFill,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  dayLabel,
                                  style: TextStyle(
                                    fontSize: AppFontSize.caption,
                                    color: context.muted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          bubble,
                        ],
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
              decoration: BoxDecoration(
                color: context.cardColor,
                border: Border(
                  top: BorderSide(
                    color: isDark
                        ? AppColors.darkSurfaceAlt
                        : AppColors.lightBorder,
                    width: 0.5,
                  ),
                ),
              ),
              child: Row(
                children: [
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(40, 40),
                    onPressed: _sending ? null : _sendImage,
                    child: Tooltip(
                      message: s('common.attach_photo'),
                      child: const Icon(
                        CupertinoIcons.photo,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: context.groupedFill,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: TextField(
                        controller: _input,
                        keyboardType: TextInputType.multiline,
                        textInputAction: TextInputAction.newline,
                        textCapitalization: TextCapitalization.sentences,
                        minLines: 1,
                        maxLines: 4,
                        style: const TextStyle(fontSize: AppFontSize.body),
                        decoration: InputDecoration(
                          isDense: true,
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          hintText: s('chat.message_hint'),
                          hintStyle: const TextStyle(
                            color: CupertinoColors.systemGrey,
                            fontSize: AppFontSize.subhead,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(38, 38),
                    onPressed: _hasText && !_sending
                        ? () {
                            HapticFeedback.lightImpact();
                            _send();
                          }
                        : null,
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _hasText || _sending
                            ? AppColors.primary
                            : context.muted.withValues(alpha: 0.35),
                        shape: BoxShape.circle,
                      ),
                      child: _sending
                          ? const CupertinoActivityIndicator(
                              color: Colors.white,
                              radius: 8,
                            )
                          : const Icon(
                              CupertinoIcons.arrow_up,
                              color: Colors.white,
                              size: 20,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.message,
    required this.mine,
    required this.isDark,
  });
  final ChatMessage message;
  final bool mine;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final bubbleColor = mine
        ? AppColors.primary
        : (isDark ? AppColors.darkSurfaceAlt : const Color(0xFFE9E9EB));
    final textColor = mine
        ? Colors.white
        : (isDark ? Colors.white : const Color(0xFF000000));

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.74,
        ),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(mine ? 18 : 4),
            bottomRight: Radius.circular(mine ? 4 : 18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.isMedia)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: message.isProtectedFile
                    ? ProtectedNetworkImage(
                        url: message.protectedFileUrl,
                        width: 200,
                      )
                    : AppNetworkImage(raw: message.mediaUrl, width: 200),
              ),
            if ((message.content ?? '').isNotEmpty)
              Text(
                message.content!,
                style: TextStyle(
                  color: textColor,
                  fontSize: AppFontSize.body,
                  height: 1.35,
                ),
              ),
            const SizedBox(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  formatTime(message.createdAt),
                  style: TextStyle(
                    fontSize: AppFontSize.micro,
                    color: mine
                        ? Colors.white.withValues(alpha: 0.75)
                        : CupertinoColors.systemGrey,
                  ),
                ),
                // O'z xabarim: ✓ yuborildi, ✓✓ o'qildi (backend 30.11).
                if (mine) ...[
                  const SizedBox(width: 3),
                  Icon(
                    message.isRead
                        ? Icons.done_all_rounded
                        : Icons.done_rounded,
                    size: 13,
                    color: Colors.white.withValues(
                      alpha: message.isRead ? 0.95 : 0.6,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Avatar + ism; usta bilan suhbatda bosilsa usta profiliga o'tadi.
class _ChatTitle extends StatelessWidget {
  const _ChatTitle({required this.chat, required this.fallback, this.myId});
  final Chat? chat;
  final String fallback;
  final int? myId;

  @override
  Widget build(BuildContext context) {
    final c = chat;
    final iAmClient = c != null && myId != null && c.userId == myId;
    final master = iAmClient ? c.master : null;
    final name = master != null
        ? master.name
        : (c?.user?.fullName.trim().isNotEmpty ?? false)
        ? c!.user!.fullName
        : fallback;
    final avatarUrl = master?.hasAvatar ?? false ? master!.avatar : null;
    final initials = name.trim().isEmpty
        ? '?'
        : name
              .trim()
              .split(RegExp(r'\s+'))
              .take(2)
              .map((w) => w.characters.first.toUpperCase())
              .join();
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: AppColors.primary.withValues(alpha: 0.15),
          backgroundImage: avatarUrl != null
              ? CachedNetworkImageProvider(avatarUrl)
              : null,
          child: avatarUrl == null
              ? Text(
                  initials,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                )
              : null,
        ),
        const SizedBox(width: 10),
        Flexible(child: Text(name, overflow: TextOverflow.ellipsis)),
      ],
    );
    if (master == null) return row;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push(Routes.master(master.id)),
      child: row,
    );
  }
}
