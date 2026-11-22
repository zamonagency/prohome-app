import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/app_network_image.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/money_text.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/strings.dart';
import '../newbuild_model.dart';

class RoomCard extends StatelessWidget {
  const RoomCard({super.key, required this.room, required this.s});
  final B2CRoom room;
  final AppStrings s;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: () => context.push(Routes.room(room.id)),
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(AppTheme.radius),
          border: Border.all(
            color: context.border.withValues(
              alpha: context.isDark ? 0.35 : 0.65,
            ),
            width: 0.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 10,
                  child: AppNetworkImage(raw: room.cover),
                ),
                Positioned(
                  left: 10,
                  top: 10,
                  child: Pill(
                    label: room.isAvailable
                        ? s('room.on_sale')
                        : s('room.reserved'),
                    filled: true,
                    color: room.isAvailable ? AppColors.primary : context.muted,
                    dense: true,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MoneyText(
                    room.price,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: context.primaryText,
                      fontSize: AppFontSize.body,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    room.projectName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: AppFontSize.footnote,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Builder(
                    builder: (context) {
                      final details = [
                        if (room.size > 0) formatArea(room.size),
                        if (room.floorNumber > 0) '${room.floorNumber}-qavat',
                        if (room.block != null && room.block!.isNotEmpty)
                          room.block!.contains('blok')
                              ? room.block!
                              : '${room.block}-blok',
                      ];
                      if (details.isEmpty) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(
                          details.join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: AppFontSize.caption,
                            color: context.muted,
                          ),
                        ),
                      );
                    },
                  ),
                  if (room.projectAddress.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          CupertinoIcons.location_solid,
                          size: 12,
                          color: context.muted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            capitalizeWords(room.projectAddress),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppFontSize.caption,
                              color: context.muted,
                            ),
                          ),
                        ),
                      ],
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
