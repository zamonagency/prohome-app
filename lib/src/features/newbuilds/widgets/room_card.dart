import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/app_network_image.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/favorite_button.dart';
import '../../../common/widgets/money_text.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/strings.dart';
import '../../favorites/favorites_controller.dart';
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
                  child: ColoredBox(
                    color: const Color(0xFFFFFFFF),
                    child: AppNetworkImage(
                      raw: room.cover,
                      fit: BoxFit.contain,
                    ),
                  ),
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
                Positioned(
                  right: 2,
                  top: 2,
                  child: FavoriteButton(kind: FavKind.room, id: room.id),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RoomPriceText(
                    room: room,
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
                      final s = stringsOf(context);
                      final details = [
                        if (room.size > 0) formatArea(room.size),
                        if (room.floorNumber > 0)
                          s(
                            'room.floor_n',
                          ).replaceAll('{n}', '${room.floorNumber}'),
                        if (room.block != null && room.block!.isNotEmpty)
                          // "D1-BLOCK" → "D1": tor kartada qisqa nomi sig'adi.
                          room.block!
                              .replaceAll(
                                RegExp(
                                  r'[\s-]*blo(ck|k|c)\b',
                                  caseSensitive: false,
                                ),
                                '',
                              )
                              .trim(),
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
                            formatPlace(room.projectAddress),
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

/// Asosiy narx — umumiy summa; m² narxi yonida emas, ostida kichik yozuvda.
/// Maydon noma'lum bo'lsa faqat m² narxi ko'rinadi.
class RoomPriceText extends StatelessWidget {
  const RoomPriceText({super.key, required this.room, this.style});
  final B2CRoom room;
  final TextStyle? style;

  Widget _money(num v, TextStyle? style) => room.priceInUzs
      ? MoneyText.uzs(v, style: style)
      : MoneyText(v, style: style);

  Widget _perMeter(BuildContext context, TextStyle? money, TextStyle unit) =>
      Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Flexible(child: _money(room.price, money)),
          Text(' / m²', style: unit),
        ],
      );

  @override
  Widget build(BuildContext context) {
    if (room.price <= 0) return _money(room.price, style);
    final small = (style ?? const TextStyle()).copyWith(
      fontWeight: FontWeight.w500,
      fontSize: (style?.fontSize ?? 14) * 0.8,
      color: context.muted,
    );
    if (room.totalPrice <= 0) return _perMeter(context, style, small);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _money(room.totalPrice, style),
        _perMeter(context, small, small),
      ],
    );
  }
}
