import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';

import '../../app/settings_controller.dart';
import '../../app/theme.dart';
import '../../core/utils/media.dart';
import 'app_pressable.dart';

class AppNetworkImage extends ConsumerWidget {
  const AppNetworkImage({
    super.key,
    required this.raw,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.radius = 0,
    this.retryOnTap = false,
  });

  final String? raw;
  final bool retryOnTap;
  final BoxFit fit;
  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final url = mediaUrl(raw);
    final child = url.isEmpty
        ? _Placeholder(
            width: width,
            height: height,
            retryLabel: s('common.retry'),
            noImageLabel: s('image.no_photo'),
          )
        : _RetryableImage(
            url: url,
            fit: fit,
            width: width,
            height: height,
            retryOnTap: retryOnTap,
            retryLabel: s('common.retry'),
            noImageLabel: s('image.no_photo'),
          );
    if (radius <= 0) return child;
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: child);
  }
}

class _RetryableImage extends StatefulWidget {
  const _RetryableImage({
    required this.url,
    required this.fit,
    required this.retryLabel,
    required this.noImageLabel,
    required this.retryOnTap,
    this.width,
    this.height,
  });
  final bool retryOnTap;
  final String url;
  final BoxFit fit;
  final String retryLabel;
  final String noImageLabel;
  final double? width;
  final double? height;

  @override
  State<_RetryableImage> createState() => _RetryableImageState();
}

class _RetryableImageState extends State<_RetryableImage> {
  int _attempt = 0;

  int? _targetPx(double? v, double dpr, int maxPx) {
    if (v != null && v.isFinite && v > 0) {
      final px = (v * dpr).round();
      return px > maxPx ? maxPx : px;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final dpr = mq.devicePixelRatio;
    final screenMaxPx = (mq.size.width * dpr).round().clamp(720, 1200);

    final memW = _targetPx(widget.width, dpr, screenMaxPx);
    final memH = _targetPx(widget.height, dpr, screenMaxPx);
    final effectiveMemW = (memW == null && memH == null)
        ? screenMaxPx
        : (memW ?? ((widget.width?.isInfinite ?? false) ? screenMaxPx : null));

    return CachedNetworkImage(
      key: ValueKey('${widget.url}#$_attempt'),
      imageUrl: widget.url,
      fit: widget.fit,
      width: widget.width,
      height: widget.height,
      // Faqat bitta o'lcham beriladi — ikkalasi berilsa rasm proporsiyasi buziladi.
      memCacheWidth: effectiveMemW,
      memCacheHeight: effectiveMemW == null ? memH : null,
      fadeInDuration: const Duration(milliseconds: 180),
      placeholder: (_, _) =>
          _Shimmer(width: widget.width, height: widget.height),
      errorWidget: (_, _, _) => !widget.retryOnTap
          ? _Placeholder(
              width: widget.width,
              height: widget.height,
              retryLabel: widget.retryLabel,
              noImageLabel: widget.noImageLabel,
            )
          : AppPressable(
              onTap: () async {
                await CachedNetworkImage.evictFromCache(widget.url);
                if (mounted) setState(() => _attempt++);
              },
              child: _Placeholder(
                width: widget.width,
                height: widget.height,
                broken: true,
                retryLabel: widget.retryLabel,
                noImageLabel: widget.noImageLabel,
              ),
            ),
    );
  }
}

class _Shimmer extends StatelessWidget {
  const _Shimmer({this.width, this.height});
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = dark ? AppColors.darkSurfaceAlt : const Color(0xFFE9E9EE);
    final highlight = dark ? const Color(0xFF3A3A3C) : const Color(0xFFF7F7F9);
    final compact =
        (height != null && height! < 65) || (width != null && width! < 65);
    return Stack(
      alignment: Alignment.center,
      children: [
        Shimmer.fromColors(
          baseColor: base,
          highlightColor: highlight,
          period: const Duration(milliseconds: 1200),
          child: Container(width: width, height: height, color: base),
        ),
        if (!compact)
          Icon(
            CupertinoIcons.photo,
            size: 28,
            color: context.muted.withValues(alpha: 0.35),
          ),
      ],
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({
    required this.retryLabel,
    required this.noImageLabel,
    this.width,
    this.height,
    this.broken = false,
  });
  final double? width;
  final double? height;
  final bool broken;
  final String retryLabel;
  final String noImageLabel;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bgColors = dark
        ? const [AppColors.darkSurfaceAlt, AppColors.darkSurface]
        : const [AppColors.lightBg, Color(0xFFE9E9EE)];
    final compact =
        (height != null && height! < 65) || (width != null && width! < 65);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: bgColors,
        ),
      ),
      alignment: Alignment.center,
      child: broken
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: compact ? 26 : 38,
                  height: compact ? 26 : 38,
                  decoration: BoxDecoration(
                    color: (dark ? Colors.white10 : Colors.white).withValues(
                      alpha: 0.85,
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: (dark ? Colors.white12 : const Color(0xFFDDE1E8)),
                      width: 0.5,
                    ),
                  ),
                  child: Icon(
                    CupertinoIcons.arrow_clockwise,
                    color: AppColors.primary,
                    size: compact ? 14 : 19,
                  ),
                ),
                if (!compact) ...[
                  const SizedBox(height: 5),
                  Text(
                    retryLabel,
                    style: TextStyle(
                      color: context.muted,
                      fontSize: AppFontSize.micro,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            )
          : (compact
                ? Icon(
                    CupertinoIcons.photo,
                    color: context.muted.withValues(alpha: 0.6),
                    size: (height != null
                        ? (height! * 0.45).clamp(14.0, 24.0)
                        : 18.0),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: (dark ? const Color(0xFF3A3A3C) : Colors.white)
                              .withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: (dark
                                ? Colors.white12
                                : const Color(0xFFDDE1E8)),
                            width: 0.5,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          CupertinoIcons.photo_on_rectangle,
                          color: context.muted.withValues(alpha: 0.75),
                          size: 20,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        noImageLabel,
                        style: TextStyle(
                          color: context.muted.withValues(alpha: 0.75),
                          fontSize: AppFontSize.micro,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  )),
    );
  }
}
