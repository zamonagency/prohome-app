import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings_controller.dart';
import '../../../l10n/strings.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/favorite_button.dart';
import '../../../common/widgets/image_gallery.dart';
import '../../../common/widgets/mini_map.dart';
import '../../../common/widgets/money_text.dart';
import '../../../common/widgets/state_views.dart';
import '../../../core/config/env.dart';
import '../../../core/utils/actions.dart';
import '../../../core/utils/formatters.dart';
import '../../auth/auth_controller.dart';
import '../../favorites/favorites_controller.dart';
import '../../home/recently_viewed_controller.dart';
import '../real_estate_model.dart';
import '../real_estate_repository.dart';
import '../widgets/real_estate_card.dart';
import '../../wallet/view/wallet_sheets.dart';
import '../../wallet/wallet_model.dart';
import '../../wallet/widgets/wallet_widgets.dart';

class RealEstateDetailPage extends ConsumerWidget {
  const RealEstateDetailPage({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(realEstateDetailProvider(id));
    final s = ref.watch(stringsProvider);
    ref.listen(realEstateDetailProvider(id), (_, next) {
      next.whenData(
        (m) => ref.read(recentlyViewedProvider.notifier).trackEstate(m),
      );
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(s('cat.estates')),
        actions: [
          async.maybeWhen(
            data: (item) => IconButton(
              icon: const Icon(CupertinoIcons.share),
              onPressed: () => shareText(
                '${item.title}\n${moneyOf(item.price, ref.read(settingsProvider))}\n'
                '${Env.webBaseUrl}/real-estates/${item.id}',
              ),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FavoriteButton(kind: FavKind.estate, id: id, compact: false),
          ),
        ],
      ),
      body: async.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          error: e,
          onRetry: () => ref.invalidate(realEstateDetailProvider(id)),
        ),
        data: (item) => _Content(item: item),
      ),
      bottomNavigationBar: async.maybeWhen(
        data: (item) => _ContactBar(item: item, s: s),
        orElse: () => null,
      ),
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({required this.item});
  final RealEstate item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        ImageGallery(
          images: item.gallery.isEmpty ? [item.cover] : item.gallery,
          aspectRatio: 16 / 10,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Pill(
                    label: dealLabel(item.dealType, s),
                    filled: true,
                    color: item.isRent ? AppColors.accent : AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Pill(label: propertyLabel(item.propertyType, s)),
                  if (item.isBoosted) ...[
                    const SizedBox(width: 8),
                    const TopBadge(),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              MoneyText(
                item.price,
                style: context.texts.headlineSmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(item.title, style: context.texts.titleMedium),
              if (item.locationName.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      CupertinoIcons.location_solid,
                      size: 15,
                      color: context.muted,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        item.locationName,
                        style: context.texts.bodyMedium?.copyWith(
                          color: context.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if ((item.description ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(
                  item.description!.trim(),
                  style: TextStyle(
                    fontSize: 14.5,
                    height: 1.55,
                    color: context.isDark
                        ? const Color(0xFFD1D1D6)
                        : const Color(0xFF2C2C2E),
                  ),
                ),
                const SizedBox(height: 24),
              ] else ...[
                const SizedBox(height: 16),
              ],
              _SpecGrid(item: item, s: s),
              if (item.hasGeo) ...[
                const SizedBox(height: 20),
                Text(s('estate.on_map'), style: context.texts.titleMedium),
                const SizedBox(height: 8),
                MiniMap(lat: item.latitude!, lng: item.longitude!),
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  Icon(CupertinoIcons.eye, size: 15, color: context.muted),
                  const SizedBox(width: 4),
                  Text(
                    '${item.viewCount} ${s('estate.views')}',
                    style: context.texts.bodySmall?.copyWith(
                      color: context.muted,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Icon(CupertinoIcons.heart, size: 15, color: context.muted),
                  const SizedBox(width: 4),
                  Text(
                    '${item.likeCount}',
                    style: context.texts.bodySmall?.copyWith(
                      color: context.muted,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    formatDate(item.createdAt),
                    style: context.texts.bodySmall?.copyWith(
                      color: context.muted,
                    ),
                  ),
                ],
              ),
              if (item.similar.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  s('home.sec_similar_estates'),
                  style: context.texts.titleMedium,
                ),
                const SizedBox(height: 8),
                HScroller(
                  height: 264,
                  itemWidth: 172,
                  itemCount: item.similar.length,
                  padding: EdgeInsets.zero,
                  itemBuilder: (_, i) =>
                      RealEstateMiniCard(item: item.similar[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SpecRowItem {
  const _SpecRowItem({required this.label, required this.value});
  final String label;
  final String value;
}

class _SpecGrid extends StatelessWidget {
  const _SpecGrid({required this.item, required this.s});
  final RealEstate item;
  final AppStrings s;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    String seller() {
      // Yangi backend: kim joylashtirgani aniq ko'rsatiladi.
      if (item.postedBy == 'OWNER') return s('add_listing.posted_owner');
      if (item.postedBy == 'REALTOR') return s('add_listing.posted_realtor');
      if (item.sellerType == 'INDIVIDUAL' || item.sellerType == 'OWNER') {
        return s('add_listing.posted_owner');
      }
      if (item.companyName != null && item.companyName!.trim().isNotEmpty) {
        return item.companyName!.trim();
      }
      return s('re.realtor_agency');
    }

    String propType() {
      if (item.isNewBuilding) {
        return s('re.new_building');
      }
      if (item.propertyType == 'APARTMENT') {
        return s('re.secondary');
      }
      return propertyLabel(item.propertyType, s);
    }

    final rows = <_SpecRowItem>[
      _SpecRowItem(label: s('re.seller'), value: seller()),
      _SpecRowItem(
        label:
            item.propertyType == 'APARTMENT' ||
                item.propertyType == 'NEW_BUILDING'
            ? s('re.apartment_type')
            : s('re.property_type'),
        value: propType(),
      ),
      if (item.roomCount > 0)
        _SpecRowItem(label: s('re.rooms'), value: '${item.roomCount}'),
      if (item.floor != null)
        _SpecRowItem(label: s('re.floor'), value: '${item.floor}'),
      if (item.totalFloors != null && item.totalFloors! > 0)
        _SpecRowItem(label: s('re.floors'), value: '${item.totalFloors}'),
      if (item.areaSize > 0)
        _SpecRowItem(
          label: s('re.area_m2'),
          value:
              '${item.areaSize % 1 == 0 ? item.areaSize.toInt() : item.areaSize}',
        ),
      if (item.plotSize != null && item.plotSize! > 0)
        _SpecRowItem(
          label: s('re.land_area'),
          value:
              '${item.plotSize! % 1 == 0 ? item.plotSize!.toInt() : item.plotSize}',
        ),
      _SpecRowItem(
        label: s('re.deal_type'),
        value: dealLabel(item.dealType, s),
      ),
    ];

    if (rows.isEmpty) return const SizedBox.shrink();

    const labelColor = Color(0xFF8E8E93);
    final valueColor = isDark ? Colors.white : const Color(0xFF1C1C1E);
    final hairline = isDark ? const Color(0xFF38383A) : const Color(0xFFE5E5EA);

    // Apple uslubi (Sozlamalar): chapda yorliq, o'ngda qiymat, orada hairline.
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 0.5, thickness: 0.5, color: hairline),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      rows[i].label,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: labelColor,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      rows[i].value,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: valueColor,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ContactBar extends ConsumerWidget {
  const _ContactBar({required this.item, required this.s});
  final RealEstate item;
  final AppStrings s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider);
    // O'z e'loni — qo'ng'iroq o'rniga coin bilan "tepaga chiqarish".
    if (me != null && item.user?.id == me.id) {
      return OwnerBoostBar(
        target: BoostTarget.realEstate,
        entityId: item.id,
        boostedUntil: item.boostedUntil,
        onBoosted: () => ref.invalidate(realEstateDetailProvider(item.id)),
      );
    }
    if (item.contactPhone.isEmpty) return const SizedBox.shrink();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0xFF38383A) : const Color(0xFFE5E5EA),
            width: 0.5,
          ),
        ),
      ),
      padding: EdgeInsets.fromLTRB(16, 12, 16, context.bottomBarPadding),
      child: SizedBox(
        height: 50,
        child: CupertinoButton(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(14),
          onPressed: () {
            HapticFeedback.lightImpact();
            dialPhone(context, item.contactPhone);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                CupertinoIcons.phone_fill,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${s('common.call')} · ${item.contactPhone}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
