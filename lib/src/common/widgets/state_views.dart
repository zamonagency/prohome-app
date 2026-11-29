import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../app/settings_controller.dart';
import '../../app/theme.dart';
import '../../core/network/api_exception.dart';
import '../constants/illustrations.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});
  @override
  Widget build(BuildContext context) =>
      const Center(child: CupertinoActivityIndicator(radius: 14));
}

class EmptyView extends ConsumerWidget {
  const EmptyView({
    super.key,
    this.icon = CupertinoIcons.tray,
    this.imagePath,
    this.message,
    this.action,
  });
  final IconData icon;
  final IconData? imagePath;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final img =
        imagePath ??
        (icon == CupertinoIcons.tray ? AppIllustrations.emptyBox : icon);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(
                  alpha: context.isDark ? 0.18 : 0.12,
                ),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(img, size: 44, color: AppColors.primary),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message ?? s('common.empty'),
              textAlign: TextAlign.center,
              style: context.texts.bodyMedium?.copyWith(
                color: context.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (action != null) ...[const SizedBox(height: 18), action!],
          ],
        ),
      ),
    );
  }
}

class ErrorView extends ConsumerWidget {
  const ErrorView({
    super.key,
    required this.error,
    this.onRetry,
    this.showIllustration = true,
  });
  final Object error;
  final VoidCallback? onRetry;
  final bool showIllustration;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final msg = error is ApiException
        ? ((error as ApiException).statusCode == 403
              ? s('common.forbidden')
              : (error as ApiException).statusCode == 401
              ? s('auth.need_login')
              : (error as ApiException).message)
        : s('common.error');
    final isNet = error is ApiException && (error as ApiException).isNetwork;
    // 404 — o'chirilgan e'lon/kompaniya: "Qayta urinish" foydasiz,
    // qizil xato o'rniga neytral belgi va "Orqaga".
    final notFound =
        error is ApiException && (error as ApiException).statusCode == 404;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showIllustration && notFound)
              Icon(CupertinoIcons.search, size: 56, color: context.muted)
            else if (showIllustration)
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(
                    alpha: context.isDark ? 0.18 : 0.12,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    AppIllustrations.error,
                    size: 44,
                    color: AppColors.danger,
                  ),
                ),
              )
            else
              Icon(
                isNet
                    ? CupertinoIcons.wifi_slash
                    : CupertinoIcons.exclamationmark_triangle,
                size: 56,
                color: context.muted,
              ),
            const SizedBox(height: 16),
            Text(
              msg,
              textAlign: TextAlign.center,
              style: context.texts.bodyMedium?.copyWith(
                color: context.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (error is ApiException &&
                (error as ApiException).statusCode == 401) ...[
              const SizedBox(height: 20),
              CupertinoButton(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 10,
                ),
                minimumSize: Size.zero,
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
                onPressed: () => GoRouter.of(context).push('/login'),
                child: Text(
                  s('auth.login'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: AppFontSize.body,
                  ),
                ),
              ),
            ] else if (notFound) ...[
              const SizedBox(height: 20),
              CupertinoButton(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 10,
                ),
                minimumSize: Size.zero,
                color: context.groupedFill,
                borderRadius: BorderRadius.circular(14),
                onPressed: () => Navigator.of(context).canPop()
                    ? Navigator.of(context).pop()
                    : context.go('/'),
                child: Text(
                  s('common.back'),
                  style: TextStyle(
                    color: context.colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ] else if (onRetry != null) ...[
              const SizedBox(height: 20),
              CupertinoButton(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 10,
                ),
                minimumSize: Size.zero,
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
                onPressed: onRetry,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      CupertinoIcons.arrow_clockwise,
                      size: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      s('common.retry'),
                      style: const TextStyle(
                        fontSize: AppFontSize.subhead,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 6, this.height = 108});
  final int count;
  final double height;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = dark ? const Color(0xFF262628) : const Color(0xFFEEEEF0);
    final highlight = dark ? const Color(0xFF323234) : const Color(0xFFF7F7F8);
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: count,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, _) => Shimmer.fromColors(
        baseColor: base,
        highlightColor: highlight,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: base,
            borderRadius: BorderRadius.circular(AppTheme.radius),
          ),
        ),
      ),
    );
  }
}

class InlineErrorRetry extends StatelessWidget {
  const InlineErrorRetry({
    super.key,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                CupertinoIcons.exclamationmark_circle,
                size: 18,
                color: context.muted,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: context.texts.bodyMedium?.copyWith(
                    color: context.muted,
                  ),
                ),
              ),
            ],
          ),
          CupertinoButton(
            onPressed: onRetry,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(CupertinoIcons.arrow_clockwise, size: 16),
                const SizedBox(width: 6),
                Text(retryLabel),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyAction extends StatelessWidget {
  const EmptyAction({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(14),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
      onPressed: onTap,
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: AppFontSize.body,
        ),
      ),
    );
  }
}

class EdgeFade extends StatelessWidget {
  const EdgeFade({super.key, required this.child, this.width = 28});
  final Widget child;
  final double width;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final stop = c.maxWidth.isFinite && c.maxWidth > 0
            ? (width / c.maxWidth).clamp(0.0, 0.3)
            : 0.08;
        return ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (rect) => LinearGradient(
            colors: const [
              Color(0xFFFFFFFF),
              Color(0xFFFFFFFF),
              Color(0x00FFFFFF),
            ],
            stops: [0, 1 - stop, 1],
          ).createShader(rect),
          child: child,
        );
      },
    );
  }
}
