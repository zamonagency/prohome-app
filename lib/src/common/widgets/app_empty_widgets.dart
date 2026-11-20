import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'app_buttons.dart';

/// Apple-style bo'sh holat widgeti (Empty Widget).
class AppEmptyWidget extends StatelessWidget {
  const AppEmptyWidget({
    super.key,
    this.title = 'Maʼlumot yo‘q',
    this.message,
    this.icon = CupertinoIcons.tray,
    this.imagePath,
    this.actionTitle,
    this.onAction,
    this.padding = const EdgeInsets.all(AppSpacing.xxl),
  });

  final String title;
  final String? message;
  final IconData icon;
  final IconData? imagePath;
  final String? actionTitle;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return Center(
      child: SingleChildScrollView(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (imagePath != null)
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: isDark ? 0.18 : 0.12),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(imagePath!, size: 44, color: AppColors.primary),
                ),
              )
            else
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceAlt
                      : const Color(0xFFEFEFF4),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(icon, size: 30, color: context.muted),
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.title3(
                color: isDark ? Colors.white : AppColors.lightText,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AppTextStyles.body(color: context.muted),
              ),
            ],
            if (actionTitle != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.xxl),
              AppPrimaryButton(
                title: actionTitle!,
                onPressed: onAction,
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
