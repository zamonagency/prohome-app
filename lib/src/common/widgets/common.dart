import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/settings_controller.dart';
import '../../app/theme.dart';
import 'app_pressable.dart';

export 'app_buttons.dart';
export 'app_empty_widgets.dart';
export 'app_error_widgets.dart';
export 'app_loaders.dart';
export 'app_pressable.dart';
export 'field_errors.dart';
export 'refreshable_list_view.dart';
export 'unsaved_changes_scope.dart';

class StatCounters extends StatelessWidget {
  const StatCounters({
    super.key,
    required this.viewCount,
    required this.likeCount,
    this.size = 12.5,
  });
  final int viewCount;
  final int likeCount;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(CupertinoIcons.eye, size: size + 2, color: context.muted),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            '$viewCount',
            maxLines: 1,
            overflow: TextOverflow.clip,
            style: TextStyle(fontSize: size, color: context.muted),
          ),
        ),
        const SizedBox(width: 10),
        Icon(CupertinoIcons.heart_fill, size: size + 1, color: context.muted),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            '$likeCount',
            maxLines: 1,
            overflow: TextOverflow.clip,
            style: TextStyle(fontSize: size, color: context.muted),
          ),
        ),
      ],
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.onSeeAll,
    this.seeAllLabel,
  });
  final String title;
  final VoidCallback? onSeeAll;
  final String? seeAllLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: context.texts.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
          ),
          if (onSeeAll != null)
            CupertinoButton(
              onPressed: onSeeAll,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              minimumSize: const Size(0, 36),
              child: Row(
                children: [
                  Text(
                    seeAllLabel ?? 'Barchasi',
                    style: TextStyle(
                      fontSize: AppFontSize.body,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                      color: context.primaryText,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(CupertinoIcons.chevron_right, size: 14),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.label,
    this.icon,
    this.color,
    this.filled = false,
    this.dense = false,
  });
  final String label;
  final IconData? icon;
  final Color? color;
  final bool filled;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 10,
        vertical: dense ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: filled ? c : c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dense ? 11 : 13, color: filled ? Colors.white : c),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: dense ? AppFontSize.caption2 : AppFontSize.caption,
                fontWeight: FontWeight.w600,
                color: filled ? Colors.white : c,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AppleFilterChip extends StatelessWidget {
  const AppleFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.dense = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return AppPressable(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: dense ? 11 : 14,
          vertical: dense ? 6 : 8,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : (context.cardColor),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : context.border.withValues(alpha: isDark ? 0.4 : 0.65),
            width: 0.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: dense ? 13 : 15,
                color: selected
                    ? Colors.white
                    : (isDark ? Colors.white70 : const Color(0xFF3C3C43)),
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: dense ? 12 : 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                letterSpacing: -0.2,
                color: selected ? Colors.white : (context.inverseCard),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.value,
    this.size = 14,
    this.showValue = true,
  });
  final double value;
  final double size;
  final bool showValue;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(CupertinoIcons.star_fill, size: size + 1, color: AppColors.accent),
        if (showValue) ...[
          const SizedBox(width: 4),
          Text(
            value.toStringAsFixed(1),
            style: TextStyle(
              fontSize: size,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ],
    );
  }
}

class HGridScroller extends StatelessWidget {
  const HGridScroller({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.rows = 2,
    this.itemWidth = 160,
    this.itemHeight = 210,
    this.spacing = 12,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.visibleColumns,
    this.minItemWidth,
    this.maxItemWidth,
    this.peek = 44,
    this.imageAspectRatio,
    this.footerHeight,
  });

  final int itemCount;
  final int rows;

  final double itemWidth;
  final double itemHeight;
  final double spacing;
  final EdgeInsets padding;

  final int? visibleColumns;

  final double? minItemWidth;

  final double? maxItemWidth;

  final double peek;

  final double? imageAspectRatio;

  final double? footerHeight;

  final Widget Function(BuildContext, int) itemBuilder;

  @override
  Widget build(BuildContext context) {
    if (visibleColumns == null) {
      return _HGridRows(
        itemCount: itemCount,
        rows: rows,
        itemWidth: itemWidth,
        itemHeight: itemHeight,
        spacing: spacing,
        padding: padding,
        itemBuilder: itemBuilder,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = visibleColumns!;
        final available = constraints.maxWidth - padding.horizontal - peek;
        var width = (available - spacing * (cols - 1)) / cols;
        final min = minItemWidth;
        final max = maxItemWidth;
        if (min != null && width < min) width = min;
        if (max != null && width > max) width = max;
        final aspect = imageAspectRatio;
        final footer = footerHeight;
        final height = (aspect != null && footer != null)
            ? width / aspect + footer
            : itemHeight * (width / itemWidth);
        return _HGridRows(
          itemCount: itemCount,
          rows: rows,
          itemWidth: width,
          itemHeight: height,
          spacing: spacing,
          padding: padding,
          itemBuilder: itemBuilder,
        );
      },
    );
  }
}

class _HGridRows extends StatelessWidget {
  const _HGridRows({
    required this.itemCount,
    required this.rows,
    required this.itemWidth,
    required this.itemHeight,
    required this.spacing,
    required this.padding,
    required this.itemBuilder,
  });

  final int itemCount;
  final int rows;
  final double itemWidth;
  final double itemHeight;
  final double spacing;
  final EdgeInsets padding;
  final Widget Function(BuildContext, int) itemBuilder;

  @override
  Widget build(BuildContext context) {
    final effectiveRows = itemCount <= rows ? 1 : rows;

    final rowIndices = List.generate(
      effectiveRows,
      (r) => [for (var i = r; i < itemCount; i += effectiveRows) i],
    );

    return Column(
      children: [
        for (var r = 0; r < rowIndices.length; r++) ...[
          if (r > 0) SizedBox(height: spacing),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: itemHeight),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              scrollDirection: Axis.horizontal,
              padding: padding,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < rowIndices[r].length; i++) ...[
                      if (i > 0) SizedBox(width: spacing),
                      SizedBox(
                        width: itemWidth,
                        child: itemBuilder(context, rowIndices[r][i]),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class HScroller extends StatelessWidget {
  const HScroller({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.height = 250,
    this.itemWidth = 260,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.equalHeight = false,
  });

  final bool equalHeight;
  final int itemCount;
  final double height;
  final double itemWidth;
  final EdgeInsets padding;
  final Widget Function(BuildContext, int) itemBuilder;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final viewport = MediaQuery.sizeOf(context).width - padding.left;
    const gap = 12.0;
    final fits = ((viewport + gap) / (itemWidth + gap)).floor();
    final width = fits >= 1 && itemCount > fits
        ? (viewport - gap * fits) / (fits + 0.3)
        : itemWidth;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: height * math.max(1.0, scale)),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        scrollDirection: Axis.horizontal,
        padding: padding,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: equalHeight
                ? CrossAxisAlignment.stretch
                : CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < itemCount; i++) ...[
                if (i > 0) const SizedBox(width: gap),
                SizedBox(width: width, child: itemBuilder(context, i)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showAppErrorDialog(
  BuildContext context,
  String message, {
  String? title,
  String? buttonText,
}) {
  HapticFeedback.mediumImpact();
  return showCupertinoDialog<void>(
    context: context,
    builder: (ctx) => CupertinoAlertDialog(
      title: Text(title ?? stringsOf(context)('common.error')),
      content: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          message,
          style: const TextStyle(fontSize: AppFontSize.subhead, height: 1.35),
        ),
      ),
      actions: [
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(buttonText ?? 'Tushundim'),
        ),
      ],
    ),
  );
}

void showAppToast(BuildContext context, String message) {
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(milliseconds: 1800),
      ),
    );
}
