import 'package:flutter/cupertino.dart';

import '../../app/theme.dart';

/// Apple-style toza yuklanish indikatori.
class AppLoader extends StatelessWidget {
  const AppLoader({super.key, this.radius = 14, this.color, this.message});

  final double radius;
  final Color? color;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CupertinoActivityIndicator(
            radius: radius,
            color: color ?? AppColors.primary,
          ),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(message!, style: AppTextStyles.footnote(color: context.muted)),
          ],
        ],
      ),
    );
  }
}

/// Statik, yengil skelet karta (Zero Animation, no performance lag).
class AppSkeletonCard extends StatelessWidget {
  const AppSkeletonCard({
    super.key,
    this.height = 100,
    this.width,
    this.borderRadius,
  });

  final double height;
  final double? width;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final color = isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: borderRadius ?? AppRadius.roundedLg,
      ),
    );
  }
}

/// Apple-style skelet ro'yxati.
class AppSkeletonList extends StatelessWidget {
  const AppSkeletonList({
    super.key,
    this.count = 6,
    this.cardHeight = 108,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
  });

  final int count;
  final double cardHeight;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: padding,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: count,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (_, _) => AppSkeletonCard(height: cardHeight),
    );
  }
}
