import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/strings.dart';
import '../home_repository.dart';

class HomeStatsStrip extends StatelessWidget {
  const HomeStatsStrip({super.key, required this.stats, required this.s});
  final HomeStats stats;
  final AppStrings s;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final data = [
      (compactPrice(stats.estates), s('cat.estates')),
      (compactPrice(stats.masters), s('cat.masters')),
      (compactPrice(stats.jobs), s('cat.jobs')),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: context.border.withValues(alpha: isDark ? 0.35 : 0.65),
            width: 0.5,
          ),
        ),
        child: Row(
          children: [
            for (var k = 0; k < data.length; k++) ...[
              Expanded(
                child: Column(
                  children: [
                    Text(
                      data[k].$1,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: AppFontSize.title3,
                        letterSpacing: -0.4,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      data[k].$2,
                      style: TextStyle(
                        fontSize: AppFontSize.caption2,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.1,
                        color: context.muted,
                      ),
                    ),
                  ],
                ),
              ),
              if (k < data.length - 1)
                Container(
                  width: 0.5,
                  height: 26,
                  color: context.border.withValues(alpha: 0.6),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
