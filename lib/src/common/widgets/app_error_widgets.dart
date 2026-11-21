import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../app/settings_controller.dart';
import '../../app/theme.dart';
import '../../core/network/api_exception.dart';
import 'app_buttons.dart';

/// Apple-style xatolik ekrani (Error Widget).
class AppErrorWidget extends StatelessWidget {
  const AppErrorWidget({
    super.key,
    required this.error,
    this.onRetry,
    this.message,
    this.title,
    this.padding = const EdgeInsets.all(AppSpacing.xxl),
  });

  final Object error;
  final VoidCallback? onRetry;
  final String? message;
  final String? title;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final isNet = error is ApiException && (error as ApiException).isNetwork;
    final errMessage =
        message ??
        (error is ApiException
            ? (error as ApiException).message
            : stringsOf(context)('error.generic_retry'));

    final effectiveTitle =
        title ??
        stringsOf(context)(isNet ? 'error.no_internet' : 'common.error');

    return Center(
      child: SingleChildScrollView(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  isNet
                      ? CupertinoIcons.wifi_slash
                      : CupertinoIcons.exclamationmark_triangle,
                  size: 32,
                  color: AppColors.danger,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              effectiveTitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.title3(
                color: context.isDark ? Colors.white : AppColors.lightText,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              errMessage,
              textAlign: TextAlign.center,
              style: AppTextStyles.body(color: context.muted),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.xxl),
              AppPrimaryButton(
                title: stringsOf(context)('common.retry'),
                icon: CupertinoIcons.arrow_clockwise,
                onPressed: onRetry,
                isFullWidth: false,
                height: 44,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Kichik, banner shaklidagi xatolik widgeti (Inline Error).
class AppErrorBanner extends StatelessWidget {
  const AppErrorBanner({
    super.key,
    required this.message,
    this.onRetry,
    this.margin,
  });

  final String message;
  final VoidCallback? onRetry;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return Container(
      margin: margin,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2C1517) : const Color(0xFFFFF2F2),
        borderRadius: AppRadius.roundedSm,
        border: Border.all(
          color: AppColors.danger.withValues(alpha: 0.3),
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            CupertinoIcons.exclamationmark_circle_fill,
            size: 18,
            color: AppColors.danger,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.footnote(
                color: isDark ? Colors.white : const Color(0xFF900000),
              ),
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(width: AppSpacing.sm),
            CupertinoButton(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              onPressed: onRetry,
              child: Text(
                'Qayta',
                style: AppTextStyles.footnote(
                  color: AppColors.danger,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
