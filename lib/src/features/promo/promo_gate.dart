import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import '../../app/router.dart';
import '../../app/settings_controller.dart';
import '../../core/providers.dart';
import '../../core/utils/media.dart';

/// Ilova ochilganda to'liq ekranli "story" reklama — admin paneldagi
/// `location: APP_OPEN_STORY` bannerlari (`GET /banners?location=...`).
/// Rasm yoki qisqa video, ixtiyoriy havola. Banner bo'lmasa — hech narsa
/// ko'rsatilmaydi. Har ishga tushishda bir marta.
class StoryAd {
  const StoryAd({
    required this.id,
    required this.url,
    required this.isVideo,
    this.link,
    this.title,
    this.order = 0,
  });
  final int id;
  final String url;
  final bool isVideo;
  final String? link;
  final String? title;
  final int order;

  static const location = 'APP_OPEN_STORY';

  static StoryAd? tryParse(Map<String, dynamic> j) {
    // Eski server `?location=` filtrini e'tiborsiz qoldiradi — shu yerda ham
    // tekshiramiz, aks holda bosh sahifa bannerlari story bo'lib chiqadi.
    if (j['location'] != location || j['isActive'] == false) return null;
    final url = mediaUrl((j['mediaUrl'] ?? j['image'])?.toString());
    if (url.isEmpty) return null;
    final type = '${j['mediaType'] ?? ''}'.toUpperCase();
    final link = j['link']?.toString().trim();
    return StoryAd(
      id: int.tryParse('${j['id']}') ?? 0,
      url: url,
      isVideo:
          type == 'VIDEO' ||
          RegExp(
            r'\.(mp4|mov|webm|m3u8)(\?|$)',
            caseSensitive: false,
          ).hasMatch(url),
      link: link == null || link.isEmpty ? null : link,
      title: j['title']?.toString(),
      order: int.tryParse('${j['order'] ?? 0}') ?? 0,
    );
  }
}

/// `MaterialApp.builder` ichida (Navigator'dan tashqarida) qo'yiladi.
class PromoGate extends ConsumerStatefulWidget {
  const PromoGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<PromoGate> createState() => _PromoGateState();
}

class _PromoGateState extends ConsumerState<PromoGate> {
  List<StoryAd> _stories = const [];
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final res = await ref
          .read(apiClientProvider)
          .get('/banners', query: {'location': StoryAd.location}, auth: false);
      final raw = res is List ? res : (res is Map ? res['data'] : null);
      final list = [
        if (raw is List)
          for (final e in raw.whereType<Map>())
            ?StoryAd.tryParse(Map<String, dynamic>.from(e)),
      ]..sort((a, b) => a.order.compareTo(b.order));
      if (list.isEmpty || !mounted) return;
      // Birinchi rasmni oldindan yuklab olamiz — story "sakrab" chiqmasin.
      if (!list.first.isVideo) {
        await precacheImage(
          CachedNetworkImageProvider(list.first.url),
          context,
        ).timeout(const Duration(seconds: 6), onTimeout: () {});
      }
      if (!mounted) return;
      setState(() {
        _stories = list;
        _visible = true;
      });
    } catch (_) {
      // Tarmoq xatosi — story ko'rsatilmaydi, ilova odatdagidek ochiladi.
    }
  }

  void _close() => setState(() => _visible = false);

  Future<void> _open(String link) async {
    _close();
    if (link.startsWith('/')) {
      ref.read(routerProvider).push(link);
      return;
    }
    final uri = Uri.tryParse(link);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: _visible
                ? _StoryViewer(
                    stories: _stories,
                    onClose: _close,
                    onOpen: _open,
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}

class _StoryViewer extends ConsumerStatefulWidget {
  const _StoryViewer({
    required this.stories,
    required this.onClose,
    required this.onOpen,
  });
  final List<StoryAd> stories;
  final VoidCallback onClose;
  final ValueChanged<String> onOpen;

  @override
  ConsumerState<_StoryViewer> createState() => _StoryViewerState();
}

class _StoryViewerState extends ConsumerState<_StoryViewer>
    with SingleTickerProviderStateMixin {
  static const _imageDuration = Duration(seconds: 6);

  late final _progress = AnimationController(vsync: this)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) _next();
    });
  int _index = 0;
  VideoPlayerController? _video;
  bool _muted = true;

  StoryAd get _story => widget.stories[_index];

  @override
  void initState() {
    super.initState();
    _show(0);
  }

  @override
  void dispose() {
    _progress.dispose();
    _video?.dispose();
    super.dispose();
  }

  Future<void> _show(int i) async {
    _progress.stop();
    final old = _video;
    _video = null;
    setState(() => _index = i);
    unawaited(old?.dispose());
    final story = widget.stories[i];
    if (!story.isVideo) {
      _progress
        ..duration = _imageDuration
        ..forward(from: 0);
      return;
    }
    final c = VideoPlayerController.networkUrl(Uri.parse(story.url));
    _video = c;
    try {
      await c.initialize();
      if (!mounted || _video != c) return;
      await c.setVolume(_muted ? 0 : 1);
      await c.play();
      _progress
        ..duration = c.value.duration > Duration.zero
            ? c.value.duration
            : _imageDuration
        ..forward(from: 0);
      setState(() {});
    } catch (_) {
      if (mounted && _video == c) _next();
    }
  }

  void _next() {
    if (_index + 1 < widget.stories.length) {
      _show(_index + 1);
    } else {
      widget.onClose();
    }
  }

  void _prev() => _show(_index > 0 ? _index - 1 : 0);

  void _pause(bool paused) {
    if (paused) {
      _progress.stop();
      _video?.pause();
    } else {
      _progress.forward();
      _video?.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final story = _story;
    final video = _video;

    Widget media;
    if (story.isVideo) {
      media = video != null && video.value.isInitialized
          ? Center(
              child: AspectRatio(
                aspectRatio: video.value.aspectRatio,
                child: VideoPlayer(video),
              ),
            )
          : const Center(
              child: CupertinoActivityIndicator(color: Colors.white),
            );
    } else {
      media = CachedNetworkImage(
        imageUrl: story.url,
        fit: BoxFit.contain,
        placeholder: (_, _) => const Center(
          child: CupertinoActivityIndicator(color: Colors.white),
        ),
        errorWidget: (_, _, _) => const SizedBox.shrink(),
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Material(
        color: Colors.black,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          // Chap tomon — oldingisi, o'ng tomon — keyingisi; bosib turish — pauza.
          onTapUp: (d) {
            final w = MediaQuery.sizeOf(context).width;
            d.globalPosition.dx < w / 3 ? _prev() : _next();
          },
          onLongPressStart: (_) => _pause(true),
          onLongPressEnd: (_) => _pause(false),
          onVerticalDragEnd: (d) {
            if ((d.primaryVelocity ?? 0) > 300) widget.onClose();
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              media,
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 16),
                  child: Column(
                    children: [
                      // Story progress chiziqlari.
                      Row(
                        children: [
                          for (var i = 0; i < widget.stories.length; i++)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(2),
                                  child: AnimatedBuilder(
                                    animation: _progress,
                                    builder: (_, _) => LinearProgressIndicator(
                                      minHeight: 2.5,
                                      value: i < _index
                                          ? 1
                                          : i == _index
                                          ? _progress.value
                                          : 0,
                                      backgroundColor: Colors.white24,
                                      valueColor: const AlwaysStoppedAnimation(
                                        Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (story.title?.isNotEmpty == true)
                            Expanded(
                              child: Text(
                                story.title!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            )
                          else
                            const Spacer(),
                          if (story.isVideo)
                            _RoundButton(
                              icon: _muted
                                  ? CupertinoIcons.speaker_slash_fill
                                  : CupertinoIcons.speaker_2_fill,
                              onTap: () {
                                setState(() => _muted = !_muted);
                                _video?.setVolume(_muted ? 0 : 1);
                              },
                            ),
                          const SizedBox(width: 8),
                          _RoundButton(
                            icon: CupertinoIcons.xmark,
                            label: MaterialLocalizations.of(
                              context,
                            ).closeButtonLabel,
                            onTap: widget.onClose,
                          ),
                        ],
                      ),
                      const Spacer(),
                      if (story.link != null)
                        SizedBox(
                          width: double.infinity,
                          child: CupertinoButton(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            onPressed: () => widget.onOpen(story.link!),
                            child: Text(
                              s('story.open'),
                              style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap, this.label});
  final IconData icon;
  final VoidCallback onTap;
  final String? label;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.45),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    ),
  );
}
