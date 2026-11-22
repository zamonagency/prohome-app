import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../app/theme.dart';

class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.title,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.height = 50,
    this.borderRadius,
    this.isFullWidth = true,
  });

  final String title;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double height;
  final BorderRadius? borderRadius;
  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    final effectiveBg = backgroundColor ?? AppColors.primary;
    final effectiveFg = foregroundColor ?? Colors.white;
    final isEnabled = onPressed != null && !isLoading;

    final child = Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: isEnabled ? effectiveBg : effectiveBg.withValues(alpha: 0.45),
        borderRadius: borderRadius ?? AppRadius.roundedMd,
      ),
      child: Center(
        child: isLoading
            ? const CupertinoActivityIndicator(color: Colors.white)
            : Row(
                mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: effectiveFg),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Text(
                    title,
                    style: AppTextStyles.headline(
                      color: effectiveFg,
                    ).copyWith(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
      ),
    );

    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: Size(0, height),
      onPressed: isEnabled ? onPressed : null,
      child: isFullWidth
          ? SizedBox(width: double.infinity, child: child)
          : child,
    );
  }
}

class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton({
    super.key,
    required this.title,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.color,
    this.height = 46,
    this.borderRadius,
    this.isFullWidth = true,
  });

  final String title;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final Color? color;
  final double height;
  final BorderRadius? borderRadius;
  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? AppColors.primary;
    final isDark = context.isDark;
    final bg = isDark
        ? tint.withValues(alpha: 0.18)
        : tint.withValues(alpha: 0.1);

    final isEnabled = onPressed != null && !isLoading;

    final child = Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isEnabled ? bg : bg.withValues(alpha: 0.4),
        borderRadius: borderRadius ?? AppRadius.roundedMd,
      ),
      child: Center(
        child: isLoading
            ? CupertinoActivityIndicator(radius: 9, color: tint)
            : Row(
                mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 17, color: tint),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Text(
                    title,
                    style: AppTextStyles.subhead(
                      color: tint,
                    ).copyWith(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
      ),
    );

    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: Size(0, height),
      onPressed: isEnabled ? onPressed : null,
      child: isFullWidth
          ? SizedBox(width: double.infinity, child: child)
          : child,
    );
  }
}

class AppOutlineButton extends StatelessWidget {
  const AppOutlineButton({
    super.key,
    required this.title,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.borderColor,
    this.textColor,
    this.height = 46,
    this.borderRadius,
    this.isFullWidth = true,
  });

  final String title;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final Color? borderColor;
  final Color? textColor;
  final double height;
  final BorderRadius? borderRadius;
  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    final border = borderColor ?? context.border;
    final fg = textColor ?? context.colors.onSurface;
    final isEnabled = onPressed != null && !isLoading;

    final child = Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.transparent,
        border: Border.all(
          color: isEnabled ? border : border.withValues(alpha: 0.4),
        ),
        borderRadius: borderRadius ?? AppRadius.roundedMd,
      ),
      child: Center(
        child: isLoading
            ? CupertinoActivityIndicator(radius: 9, color: fg)
            : Row(
                mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 17, color: fg),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Text(
                    title,
                    style: AppTextStyles.subhead(
                      color: fg,
                    ).copyWith(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
      ),
    );

    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: Size(0, height),
      onPressed: isEnabled ? onPressed : null,
      child: isFullWidth
          ? SizedBox(width: double.infinity, child: child)
          : child,
    );
  }
}

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = 40,
    this.iconSize = 18,
    this.backgroundColor,
    this.iconColor,
    this.borderColor,
    this.isCircle = false,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final double iconSize;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? borderColor;
  final bool isCircle;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final bg =
        backgroundColor ??
        (isDark ? AppColors.darkSurfaceAlt : const Color(0xFFEFEFF4));
    final fg = iconColor ?? (isDark ? Colors.white : AppColors.lightText);
    final border = borderColor;

    final button = CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: Size(size < 44 ? 44 : size, size < 44 ? 44 : size),
      onPressed: onPressed,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: bg,
          shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: isCircle ? null : AppRadius.roundedSm,
          border: border != null ? Border.all(color: border, width: 0.5) : null,
        ),
        child: Center(
          child: Icon(icon, size: iconSize, color: fg),
        ),
      ),
    );
    final label = tooltip;
    if (label == null) return button;
    return Tooltip(
      message: label,
      child: Semantics(button: true, label: label, child: button),
    );
  }
}
