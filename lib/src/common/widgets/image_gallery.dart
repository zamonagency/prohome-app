import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'app_network_image.dart';

class ImageGallery extends StatefulWidget {
  const ImageGallery({
    super.key,
    required this.images,
    this.aspectRatio,
    this.fit = BoxFit.contain,
    this.background,
  });

  final List<String> images;
  final double? aspectRatio;
  final BoxFit fit;
  final Color? background;

  @override
  State<ImageGallery> createState() => _ImageGalleryState();
}

class _ImageGalleryState extends State<ImageGallery> {
  late final PageController _pageController = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final imgs = widget.images.isEmpty ? [''] : widget.images;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Widget content = Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _pageController,
          itemCount: imgs.length,
          physics: const BouncingScrollPhysics(),
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (_, i) => GestureDetector(
            onTap: () => _openFull(context, imgs, i),
            child: Container(
              color:
                  widget.background ??
                  (isDark ? const Color(0xFF141416) : const Color(0xFF1E1E22)),
              alignment: Alignment.center,
              child:
                  widget.background == null &&
                      widget.fit == BoxFit.contain &&
                      imgs[i].isNotEmpty
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        ImageFiltered(
                          imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                          child: AppNetworkImage(
                            raw: imgs[i],
                            width: double.infinity,
                            height: double.infinity,
                          ),
                        ),
                        ColoredBox(color: Colors.black.withValues(alpha: 0.25)),
                        AppNetworkImage(
                          raw: imgs[i],
                          fit: BoxFit.contain,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      ],
                    )
                  : AppNetworkImage(
                      raw: imgs[i],
                      fit: widget.fit,
                      width: double.infinity,
                      height: double.infinity,
                    ),
            ),
          ),
        ),

        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 100,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.5),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),

        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: 70,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.45),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),

        if (imgs.length > 1)
          Positioned(
            bottom: 16,
            left: 16,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(imgs.length, (k) {
                final active = k == _index;
                return Container(
                  margin: const EdgeInsets.only(right: 5),
                  width: active ? 16 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: active ? Colors.white : Colors.white38,
                    borderRadius: BorderRadius.circular(3),
                  ),
                );
              }),
            ),
          ),

        if (imgs.length > 1)
          Positioned(
            right: 16,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.25),
                  width: 0.5,
                ),
              ),
              child: Text(
                '${_index + 1}/${imgs.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: AppFontSize.caption,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
      ],
    );

    if (widget.aspectRatio != null) {
      return AspectRatio(aspectRatio: widget.aspectRatio!, child: content);
    }
    return SizedBox.expand(child: content);
  }

  void _openFull(BuildContext context, List<String> imgs, int start) =>
      openImageViewer(context, imgs, start);
}

Future<void> openImageViewer(
  BuildContext context,
  List<String> images,
  int initialIndex,
) {
  if (images.isEmpty) return Future.value();
  return Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute(
      builder: (_) => _FullScreenGallery(
        images: images,
        initial: initialIndex.clamp(0, images.length - 1),
      ),
      fullscreenDialog: true,
    ),
  );
}

class _FullScreenGallery extends StatefulWidget {
  const _FullScreenGallery({required this.images, required this.initial});
  final List<String> images;
  final int initial;

  @override
  State<_FullScreenGallery> createState() => _FullScreenGalleryState();
}

class _FullScreenGalleryState extends State<_FullScreenGallery> {
  late final PageController _controller = PageController(
    initialPage: widget.initial,
  );
  late int _current = widget.initial;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        // Aniq yopish tugmasi (faqat orqaga ishorasi yetarli emas).
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: const Icon(CupertinoIcons.xmark, color: Colors.white),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: widget.images.length > 1
            ? Text(
                '${_current + 1} / ${widget.images.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: AppFontSize.callout,
                  fontWeight: FontWeight.w600,
                ),
              )
            : null,
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.images.length,
        onPageChanged: (i) => setState(() => _current = i),
        itemBuilder: (_, i) => InteractiveViewer(
          minScale: 1,
          maxScale: 4,
          child: Center(
            child: AppNetworkImage(
              raw: widget.images[i],
              fit: BoxFit.contain,
              retryOnTap: true,
            ),
          ),
        ),
      ),
    );
  }
}

class RoundedImage extends StatelessWidget {
  const RoundedImage({super.key, required this.raw, this.height = 180});
  final String raw;
  final double height;

  @override
  Widget build(BuildContext context) => AppNetworkImage(
    raw: raw,
    height: height,
    radius: AppTheme.radius,
    retryOnTap: true,
  );
}
