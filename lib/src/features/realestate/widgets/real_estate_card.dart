import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/app_network_image.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/favorite_button.dart';
import '../../../common/widgets/money_text.dart';
import '../../../core/config/env.dart';
import '../../../core/utils/actions.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/strings.dart';
import '../../auth/auth_controller.dart';
import '../../favorites/favorites_controller.dart';
import '../../wallet/widgets/wallet_widgets.dart';
import '../real_estate_model.dart';

String dealLabel(String deal, AppStrings s) =>
    deal == 'RENT' ? s('estate.deal_rent') : s('estate.deal_sale');

String propertyLabel(String type, AppStrings s) => switch (type) {
  'HOUSE' => s('estate.type_house'),
  'NEW_BUILDING' => s('estate.type_new_building'),
  'DACHA' => s('estate.type_dacha'),
  'DAILY_RENTAL' => s('estate.type_daily'),
  'LAND' => s('estate.type_land'),
  'OFFICE' => s('estate.type_office'),
  'RETAIL' => s('estate.type_retail'),
  'GARAGE_WAREHOUSE' => s('estate.type_garage'),
  _ => s('estate.type_apartment'),
};

class RealEstateCard extends ConsumerWidget {
  const RealEstateCard({super.key, required this.item, this.mine = false});
  final RealEstate item;

  /// "Mening e'lonlarim": saqlash/qo'ng'iroq o'rniga holat ko'rsatiladi.
  final bool mine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final own = mine || _isOwn(ref, item);
    return AppPressable(
      onTap: () => context.push(Routes.estate(item.id)),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: context.border.withValues(
              alpha: context.isDark ? 0.35 : 0.65,
            ),
            width: 0.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                // Rasmsiz e'lon katta bo'sh kulrang joy egallamasin.
                AspectRatio(
                  aspectRatio: item.cover.trim().isEmpty ? 16 / 6 : 16 / 9,
                  child: AppNetworkImage(raw: item.cover),
                ),
                Positioned(
                  left: 10,
                  top: 10,
                  child: Pill(
                    label: dealLabel(item.dealType, s),
                    filled: true,
                    color: item.isRent ? AppColors.accent : AppColors.primary,
                    dense: true,
                  ),
                ),
                Positioned(
                  right: own ? 10 : 0,
                  top: own ? 10 : 0,
                  child: own
                      ? EstateStatusPill(status: item.status)
                      : FavoriteButton(kind: FavKind.estate, id: item.id),
                ),
                if (item.isBoosted && _live(item, own))
                  const Positioned(left: 10, bottom: 10, child: TopBadge()),
                if (item.isNew && _live(item, own))
                  Positioned(
                    right: 10,
                    bottom: 10,
                    child: Pill(
                      label: s('badge.new'),
                      filled: true,
                      color: AppColors.info,
                      dense: true,
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PriceText(
                    item: item,
                    style: context.texts.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: context.primaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.texts.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (item.roomCount > 0)
                        _mini('${item.roomCount} ${s('estate.rooms')}'),
                      if (item.areaSize > 0) _mini(formatArea(item.areaSize)),
                      if (item.floor != null)
                        _mini(
                          item.totalFloors != null
                              ? '${item.floor}/${item.totalFloors} ${s('estate.floor')}'
                              : '${item.floor}-${s('estate.floor')}',
                        ),
                    ],
                  ),
                  if (item.locationName.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          CupertinoIcons.location_solid,
                          size: 13,
                          color: context.muted,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            item.locationName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.texts.bodySmall?.copyWith(
                              color: context.muted,
                            ),
                          ),
                        ),
                        Text(
                          formatDate(item.createdAt),
                          style: context.texts.bodySmall?.copyWith(
                            color: context.muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: StatCounters(
                          viewCount: item.viewCount,
                          likeCount: item.likeCount,
                        ),
                      ),
                      if (item.contactPhone.isNotEmpty)
                        _ActionIcons(item: item, compact: true, own: own),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mini(String text) => Builder(
    builder: (context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: context.groupedFill,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: context.border.withValues(alpha: context.isDark ? 0.35 : 0.65),
          width: 0.5,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: AppFontSize.caption,
          fontWeight: FontWeight.w500,
          color: context.muted,
        ),
      ),
    ),
  );
}

class RealEstateMiniCard extends ConsumerWidget {
  const RealEstateMiniCard({super.key, required this.item, this.mine = false});
  final RealEstate item;
  final bool mine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final own = mine || _isOwn(ref, item);
    return AppPressable(
      onTap: () => context.push(Routes.estate(item.id)),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: context.border.withValues(
              alpha: context.isDark ? 0.35 : 0.65,
            ),
            width: 0.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 10,
                  child: AppNetworkImage(raw: item.cover),
                ),
                Positioned(
                  left: 8,
                  top: 8,
                  child: item.isBoosted && _live(item, own)
                      ? const TopBadge(dense: true)
                      : Pill(
                          label: dealLabel(item.dealType, s),
                          filled: true,
                          color: item.isRent
                              ? AppColors.accent
                              : AppColors.primary,
                          dense: true,
                        ),
                ),
                Positioned(
                  right: own ? 10 : 0,
                  top: own ? 10 : 0,
                  child: own
                      ? EstateStatusPill(status: item.status)
                      : FavoriteButton(kind: FavKind.estate, id: item.id),
                ),
                if (item.isNew && _live(item, own))
                  Positioned(
                    left: 8,
                    bottom: 8,
                    child: Pill(
                      label: s('badge.new'),
                      filled: true,
                      color: AppColors.info,
                      dense: true,
                    ),
                  ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PriceText(
                      item: item,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: context.primaryText,
                        fontSize: AppFontSize.subhead,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: AppFontSize.caption,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Builder(
                      builder: (context) {
                        final area = formatArea(item.areaSize);
                        final parts = [
                          if (item.roomCount > 0)
                            '${item.roomCount} ${s('estate.rooms')}',
                          if (area.isNotEmpty) area,
                          if (item.locationName.isNotEmpty) item.locationName,
                        ];
                        if (parts.isEmpty) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: Text(
                            parts.join(' · '),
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
                    const Spacer(),
                    StatCounters(
                      viewCount: item.viewCount,
                      likeCount: item.likeCount,
                      size: 11,
                    ),
                  ],
                ),
              ),
            ),
            // Matn hoshiyasidan tashqarida: 320 dp ekranda ham uchta 44 lik
            // tugma sig'sin, doiralar esa matn bilan bir chiziqda tursin.
            if (item.contactPhone.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 4),
                child: _ActionIcons(item: item, compact: true, own: own),
              )
            else
              const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }
}

class _ActionIcons extends ConsumerWidget {
  const _ActionIcons({
    required this.item,
    this.compact = false,
    this.own = false,
  });
  final RealEstate item;
  final bool compact;

  /// O'z e'loni — o'ziga qo'ng'iroq qilish/Telegram tugmalari kerak emas.
  final bool own;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return Row(
      mainAxisAlignment: compact
          ? MainAxisAlignment.end
          : MainAxisAlignment.spaceBetween,
      mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
      children: [
        if (!own) ...[
          _btn(
            context,
            CupertinoIcons.phone_fill,
            AppColors.success,
            s('common.call'),
            () => dialPhone(context, item.contactPhone),
          ),
          _btn(
            context,
            CupertinoIcons.paperplane_fill,
            const Color(0xFF229ED9),
            'Telegram',
            () => openTelegram(context, item.contactPhone),
          ),
        ],
        // Moderatsiyadagi/yopilgan e'lon havolasini boshqalar ocholmaydi.
        if (item.status == 'ACTIVE')
          _btn(
            context,
            CupertinoIcons.share,
            context.muted,
            s('common.share'),
            () => shareText(
              '${item.title}\n${priceOf(item.price, item.currency, ref.read(settingsProvider))}\n'
              '${Env.webBaseUrl}/real-estates/${item.id}',
            ),
          ),
      ],
    );
  }

  Widget _btn(
    BuildContext context,
    IconData icon,
    Color color,
    String label,
    VoidCallback onTap,
  ) {
    return _ActionScaleButton(
      icon: icon,
      color: color,
      label: label,
      compact: compact,
      onTap: onTap,
    );
  }
}

class _ActionScaleButton extends StatelessWidget {
  const _ActionScaleButton({
    required this.icon,
    required this.color,
    required this.label,
    required this.compact,
    required this.onTap,
  });

  final IconData icon;
  final Color color;

  /// Ekran o'quvchi uchun nom.
  final String label;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Doira 36, bosiladigan joy esa 44×44.
    return Semantics(
      button: true,
      label: label,
      child: CupertinoButton(
        padding: const EdgeInsets.all(4),
        minimumSize: const Size(44, 44),
        onPressed: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: ExcludeSemantics(
            child: Icon(icon, size: compact ? 16 : 18, color: color),
          ),
        ),
      ),
    );
  }
}

class PriceText extends StatelessWidget {
  const PriceText({super.key, required this.item, this.style});
  final RealEstate item;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final s = stringsOf(context);
    final hasPrice = item.price > 0;
    final suffix = !item.isRent || !hasPrice
        ? null
        : (item.propertyType == 'DAILY_RENTAL'
              ? s('estate.per_day')
              : s('estate.per_month'));
    final money = item.priceInUzs
        ? MoneyText.uzs(item.price, style: style)
        : MoneyText(item.price, style: style);
    if (suffix == null) return money;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Flexible(child: money),
        Text(
          ' / $suffix',
          style: (style ?? const TextStyle()).copyWith(
            fontWeight: FontWeight.w500,
            fontSize: (style?.fontSize ?? 14) * 0.8,
            color: context.muted,
          ),
        ),
      ],
    );
  }
}

bool _isOwn(WidgetRef ref, RealEstate item) {
  final me = ref.watch(currentUserProvider)?.id;
  return me != null && item.user?.id == me;
}

/// E'lon holati: moderatsiyada / faol / sotildi / arxivda / rad etilgan.
class EstateStatusPill extends ConsumerWidget {
  const EstateStatusPill({super.key, required this.status});
  final String status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final (key, color) = switch (status.toUpperCase()) {
      'ACTIVE' => ('estate.st_active', AppColors.success),
      'PENDING_REVIEW' ||
      'PENDING' ||
      'DRAFT' => ('estate.st_pending', AppColors.accent),
      'SOLD' => ('estate.st_sold', AppColors.info),
      'ARCHIVED' => ('estate.st_archived', CupertinoColors.systemGrey),
      'REJECTED' || 'BLOCKED' => ('estate.st_rejected', AppColors.danger),
      _ => ('estate.st_active', AppColors.success),
    };
    return Pill(label: s(key), filled: true, color: color, dense: true);
  }
}

/// Egasining moderatsiyadagi/yopilgan e'loni: TOP va YANGI belgilari
/// ma'nosiz va holat belgisiga yopishib qolardi — faqat holat ko'rinadi.
bool _live(RealEstate item, bool own) => !own || item.status == 'ACTIVE';
