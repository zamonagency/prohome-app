import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// "Rasm + ostida matn" kartalari uchun moslashuvchan grid.
///
/// Oddiy `childAspectRatio` kartani kenglikka proporsional cho'zadi — matn
/// bloki esa o'zgarmas balandlikda, shuning uchun tor ekranda (320dp) yoki
/// katta shriftda pastki qism sig'may overflow berardi, planshetda esa
/// kartalar bo'm-bo'sh bo'lib ketardi. Bu yerda:
///   - ustunlar soni ekran kengligidan ([maxTileWidth] ga qarab), kamida 2;
///   - balandlik = rasm (kenglik / [mediaAspect]) + [contentHeight] × shrift masshtabi.
class CardGridDelegate extends SliverGridDelegate {
  const CardGridDelegate({
    required this.mediaAspect,
    required this.contentHeight,
    this.maxTileWidth = 240,
    this.spacing = 14,
    this.minColumns = 2,
  });

  /// [contentHeight] ni foydalanuvchi shrift o'lchamiga moslab beradi.
  factory CardGridDelegate.of(
    BuildContext context, {
    required double mediaAspect,
    required double contentHeight,
    double maxTileWidth = 240,
    double spacing = 14,
  }) {
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return CardGridDelegate(
      mediaAspect: mediaAspect,
      contentHeight: contentHeight * math.max(1.0, scale),
      maxTileWidth: maxTileWidth,
      spacing: spacing,
    );
  }

  final double mediaAspect;
  final double contentHeight;
  final double maxTileWidth;
  final double spacing;
  final int minColumns;

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    final width = constraints.crossAxisExtent;
    final cols = math.max(
      minColumns,
      ((width + spacing) / (maxTileWidth + spacing)).ceil(),
    );
    final tileWidth = (width - spacing * (cols - 1)) / cols;
    final tileHeight = tileWidth / mediaAspect + contentHeight;
    return SliverGridRegularTileLayout(
      crossAxisCount: cols,
      mainAxisStride: tileHeight + spacing,
      crossAxisStride: tileWidth + spacing,
      childMainAxisExtent: tileHeight,
      childCrossAxisExtent: tileWidth,
      reverseCrossAxis: axisDirectionIsReversed(constraints.crossAxisDirection),
    );
  }

  @override
  bool shouldRelayout(CardGridDelegate oldDelegate) =>
      oldDelegate.mediaAspect != mediaAspect ||
      oldDelegate.contentHeight != contentHeight ||
      oldDelegate.maxTileWidth != maxTileWidth ||
      oldDelegate.spacing != spacing ||
      oldDelegate.minColumns != minColumns;
}
