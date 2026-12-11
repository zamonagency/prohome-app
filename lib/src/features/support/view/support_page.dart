import 'dart:async';
import 'dart:io';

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
import '../../../common/widgets/common.dart';
import '../../../common/widgets/photo_source_sheet.dart';
import '../../../common/widgets/state_views.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers.dart';
import '../../../core/utils/formatters.dart';
import '../../auth/auth_controller.dart';
import '../../chat/chat_day_label.dart';
import '../support_model.dart';
import '../support_repository.dart';

class SupportPage extends ConsumerWidget {
  const SupportPage({super.key, this.initialText});

  /// Masalan e'londan "Shikoyat qilish" bosilganda tayyor matn.
  final String? initialText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Mehmonga server xabari ("Authorization header missing") o'rniga
    // tushunarli "tizimga kiring" ekrani.
    if (!ref.watch(isAuthenticatedProvider)) {
      final s = ref.watch(stringsProvider);
      return Scaffold(
        appBar: AppBar(title: Text(s('support.title'))),
        body: EmptyView(
          icon: CupertinoIcons.lock_shield_fill,
          imagePath: CupertinoIcons.lock_shield_fill,
          message: s('auth.gate_support'),
          action: EmptyAction(
            label: s('auth.login'),
            onTap: () => context.push(Routes.login),
          ),
        ),
      );
    }
    return _SupportChat(initialText: initialText);
  }
}

class _SupportChat extends ConsumerStatefulWidget {
  const _SupportChat({this.initialText});
  final String? initialText;

  @override
  ConsumerState<_SupportChat> createState() => _SupportPageState();
}

class _SupportPageState extends ConsumerState<_SupportChat>
    with WidgetsBindingObserver {
  late final _input = TextEditingController(text: widget.initialText ?? '');
  final _scroll = ScrollController();
  final List<SupportMessage> _messages = [];
  int? _chatId;
  bool _loading = true;
  bool _sending = false;
  bool _isPolling = false;
  Timer? _timer;
  String? _token;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _init();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) => _refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _init() async {
    _token = await ref.read(tokenStorageProvider).readAccess();
    try {
      final repo = ref.read(supportRepositoryProvider);
      final chat = await repo.myChat();
      if (chat != null) {
        _chatId = chat.id;
        await _loadMessages();
      }
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadMessages() async {
    final id = _chatId;
    if (id == null) return;
    final items = await ref.read(supportRepositoryProvider).messages(id);
    if (!mounted) return;
    setState(() {
      _messages
        ..clear()
        ..addAll(items)
        // Server "oxirgidan birinchiga" berishi mumkin — vaqt bo'yicha.
        ..sort((a, b) => (a.createdAt ?? '').compareTo(b.createdAt ?? ''));
    });
    _scrollToEnd();
  }

  Future<void> _refresh() async {
    if (!mounted || _isPolling || _loading || _chatId == null) return;
    _isPolling = true;
    try {
      await _loadMessages();
    } catch (_) {
    } finally {
      _isPolling = false;
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _appendSent(SupportSendResult r) {
    _chatId ??= r.chat.id;
    if (_messages.every((m) => m.id != r.message.id)) {
      _messages.add(r.message);
    }
  }

  Future<void> _sendText() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    // Shikoyat shabloni sababsiz yuborilmasin ("… Sabab:" bilan tugasa).
    final initial = (widget.initialText ?? '').trim();
    if (initial.isNotEmpty && text == initial) {
      showAppToast(
        context,
        ref.read(stringsProvider)('support.reason_required'),
      );
      return;
    }
    unawaited(HapticFeedback.selectionClick());
    setState(() => _sending = true);
    try {
      final r = await ref
          .read(supportRepositoryProvider)
          .sendText(text, chatId: _chatId);
      if (!mounted) return;
      _input.clear();
      setState(() => _appendSent(r));
      _scrollToEnd();
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _sendImage() async {
    if (_sending) return;
    final source = await pushPhotoSourcePicker(
      context,
      title: ref.read(stringsProvider)('support.pick_source'),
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
    try {
      final caption = _input.text.trim();
      final r = await ref
          .read(supportRepositoryProvider)
          .sendImage(
            File(picked.path),
            content: caption.isEmpty ? null : caption,
            chatId: _chatId,
          );
      if (!mounted) return;
      _input.clear();
      setState(() => _appendSent(r));
      _scrollToEnd();
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _showError(Object e) {
    if (!mounted) return;
    final msg = e is ApiException
        ? e.message
        : ref.read(stringsProvider)('common.error');
    showCupertinoDialog<void>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        content: Text(msg),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(ref.read(stringsProvider)('common.ok')),
          ),
        ],
      ),
    );
  }

  bool _isMine(SupportMessage m) {
    final me = ref.read(currentUserProvider);
    return me != null && m.senderId == me.id && !m.isFromAdmin;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(title: Text(ref.watch(stringsProvider)('support.title'))),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CupertinoActivityIndicator())
                : _messages.isEmpty
                ? _emptyState(isDark)
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                    itemCount: _messages.length + 1,
                    itemBuilder: (_, i) {
                      if (i == 0) return _intro(isDark);
                      final m = _messages[i - 1];
                      final bubble = _bubble(m, isDark);
                      final day = formatDate(m.createdAt);
                      final prevDay = i > 1
                          ? formatDate(_messages[i - 2].createdAt)
                          : null;
                      // Sana ajratgichi: faqat soat ko'rinsa, xabarlar
                      // qaysi kunniki ekani tushunarsiz edi.
                      if (day.isEmpty || day == prevDay) return bubble;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [_dayChip(day), bubble],
                      );
                    },
                  ),
          ),
          _composer(isDark),
        ],
      ),
    );
  }

  Widget _dayChip(String day) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: context.groupedFill,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          chatDayLabel(day, ref.read(stringsProvider)),
          style: TextStyle(fontSize: AppFontSize.caption, color: context.muted),
        ),
      ),
    ),
  );

  Widget _emptyState(bool isDark) {
    final s = ref.read(stringsProvider);
    final topics = s(
      'support.topics',
    ).split('|').where((e) => e.trim().isNotEmpty).toList();
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              s('support.empty'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? AppColors.darkMuted : AppColors.lightMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in topics)
                  AppleFilterChip(
                    label: t,
                    selected: false,
                    onTap: () {
                      _input
                        ..text = '$t: '
                        ..selection = TextSelection.collapsed(
                          offset: t.length + 2,
                        );
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _bubble(SupportMessage m, bool isDark) {
    final mine = _isMine(m);
    final bg = mine
        ? AppColors.primary
        : (isDark ? AppColors.darkSurfaceAlt : Colors.white);
    final fg = mine
        ? Colors.white
        : (isDark ? AppColors.darkText : AppColors.lightText);

    final children = <Widget>[
      if (m.isImage)
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CachedNetworkImage(
            imageUrl: supportFileUrl(m.fileUrl!),
            httpHeaders: {
              if (_token != null) 'Authorization': 'Bearer $_token',
            },
            width: 220,
            fit: BoxFit.cover,
            placeholder: (_, _) => const SizedBox(
              width: 220,
              height: 160,
              child: Center(child: CupertinoActivityIndicator()),
            ),
            errorWidget: (_, _, _) => const Padding(
              padding: EdgeInsets.all(12),
              child: Icon(CupertinoIcons.photo),
            ),
          ),
        ),
      if ((m.content ?? '').isNotEmpty)
        Padding(
          padding: EdgeInsets.only(top: m.isImage ? 6 : 0),
          child: Text(
            m.content!,
            style: TextStyle(color: fg, fontSize: AppFontSize.body),
          ),
        ),
      if (formatTime(m.createdAt).isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            formatTime(m.createdAt),
            style: TextStyle(
              fontSize: AppFontSize.micro,
              color: mine
                  ? Colors.white.withValues(alpha: 0.75)
                  : CupertinoColors.systemGrey,
            ),
          ),
        ),
    ];

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.75,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      ),
    );
  }

  Widget _intro(bool isDark) {
    final s = ref.read(stringsProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              CupertinoIcons.headphones,
              color: AppColors.primary,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              s('support.intro'),
              style: TextStyle(
                color: context.muted,
                fontSize: AppFontSize.footnote,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _composer(bool isDark) => SafeArea(
    top: false,
    child: Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      decoration: BoxDecoration(
        color: context.cardColor,
        border: Border(top: BorderSide(color: context.hairline, width: 0.5)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: stringsOf(context)('common.attach_photo'),
            onPressed: _sending ? null : _sendImage,
            icon: const Icon(CupertinoIcons.photo, color: AppColors.primary),
          ),
          Expanded(
            child: TextField(
              controller: _input,
              textCapitalization: TextCapitalization.sentences,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              minLines: 1,
              maxLines: 4,
              maxLength: 5000,
              decoration: InputDecoration(
                counterText: '',
                hintText: ref.read(stringsProvider)('support.hint'),
                border: InputBorder.none,
              ),
            ),
          ),
          IconButton(
            tooltip: stringsOf(context)('common.send'),
            onPressed: _sending ? null : _sendText,
            icon: _sending
                ? const CupertinoActivityIndicator()
                : const Icon(
                    CupertinoIcons.paperplane_fill,
                    color: AppColors.primary,
                  ),
          ),
        ],
      ),
    ),
  );
}
