import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/app_network_image.dart';
import '../../../core/utils/formatters.dart';
import '../recently_viewed_controller.dart';

class HomeRecentCard extends StatelessWidget {
  const HomeRecentCard({super.key, required this.entry});
  final RecentEntry entry;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: Size.zero,
      onPressed: () => context.push(switch (entry.kind) {
        RecentKind.master => Routes.master(entry.id),
        RecentKind.estate => Routes.estate(entry.id),
        RecentKind.project => Routes.project(entry.id),
        RecentKind.room => Routes.room(entry.id),
      }),
      child: Container(
        width: 148,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: context.border.withValues(alpha: isDark ? 0.35 : 0.65),
            width: 0.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 10,
              child: entry.image.startsWith('assets/')
                  ? Image.asset(entry.image, fit: BoxFit.cover)
                  : entry.kind == RecentKind.master && entry.image.isEmpty
                  ? Image.asset(
                      'assets/images/master_alone.png',
                      fit: BoxFit.cover,
                    )
                  : AppNetworkImage(raw: entry.image),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: AppFontSize.caption,
                      letterSpacing: -0.2,
                      color: isDark
                          ? CupertinoColors.white
                          : CupertinoColors.black,
                    ),
                  ),
                  if (entry.subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      capitalizeWords(entry.subtitle),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSize.caption2,
                        letterSpacing: -0.1,
                        color: context.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
