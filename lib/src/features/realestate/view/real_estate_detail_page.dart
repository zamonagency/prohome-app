import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/app_back_button.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/favorite_button.dart';
import '../../../common/widgets/image_gallery.dart';
import '../../../common/widgets/mini_map.dart';
import '../../../common/widgets/money_text.dart';
import '../../../common/widgets/state_views.dart';
import '../../../core/config/env.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/actions.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/strings.dart';
import '../../auth/auth_controller.dart';
import '../../favorites/favorites_controller.dart';
import '../../home/recently_viewed_controller.dart';
import '../../mortgage/view/mortgage_entry_card.dart';
import '../../wallet/view/wallet_sheets.dart';
import '../../wallet/wallet_model.dart';
import '../../wallet/widgets/wallet_widgets.dart';
import '../real_estate_model.dart';
import '../real_estate_repository.dart';
import '../widgets/real_estate_card.dart';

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
        leading: const AppBackButton(),
        title: Text(s('cat.estates')),
        actions: [
          // Moderatsiyadagi/yopilgan e'lonni boshqalar ocholmaydi — ulashish
          // faqat faol e'lon uchun.
          async.maybeWhen(
            data: (item) => item.status != 'ACTIVE'
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: stringsOf(context)('common.share'),
                    icon: const Icon(CupertinoIcons.share),
                    onPressed: () => shareText(
                      '${item.title}\n${priceOf(item.price, item.currency, ref.read(settingsProvider))}\n'
                      '${Env.webBaseUrl}/real-estates/${item.id}',
                    ),
                  ),
            orElse: () => const SizedBox.shrink(),
          ),
          if (async.value case final item?
              when (ref.watch(currentUserProvider)?.id ?? -1) == item.user?.id)
            IconButton(
              tooltip: s('estate.manage'),
              icon: const Icon(CupertinoIcons.ellipsis_circle),
              onPressed: () => _ownerMenu(context, ref, item),
            )
          else if (!async.hasError)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FavoriteButton(
                kind: FavKind.estate,
                id: id,
                compact: false,
              ),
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
    final me = ref.watch(currentUserProvider)?.id;
    final isOwn = me != null && item.user?.id == me;
    return RefreshableListView(
      onRefresh: () => ref.refresh(realEstateDetailProvider(item.id).future),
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
                  if (isOwn) ...[
                    const Spacer(),
                    EstateStatusPill(status: item.status),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              PriceText(
                item: item,
                style: context.texts.headlineSmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (item.priceNote != null) ...[
                const SizedBox(height: 2),
                Text(
                  item.priceNote!,
                  style: context.texts.bodyMedium?.copyWith(
                    color: context.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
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
              _KeyFacts(item: item, s: s),
              if ((item.description ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(
                  item.description!.trim(),
                  style: TextStyle(
                    fontSize: AppFontSize.subhead,
                    height: 1.55,
                    color: context.isDark
                        ? const Color(0xFFD1D1D6)
                        : AppColors.darkSurfaceAlt,
                  ),
                ),
                const SizedBox(height: 24),
              ] else ...[
                const SizedBox(height: 16),
              ],
              _SpecGrid(item: item, s: s),
              // Server faqat faol sotuv e'lonini hisoblaydi.
              if (item.status == 'ACTIVE' &&
                  item.dealType == 'SALE' &&
                  item.propertyType != 'LAND' &&
                  item.price > 0) ...[
                const SizedBox(height: 16),
                MortgageEntryCard(listingId: item.id),
              ],
              if (item.hasExactGeo) ...[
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
              if (!isOwn) ...[
                const SizedBox(height: 16),
                _SellerCard(item: item, s: s),
              ],
              if (item.similar.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  s('home.sec_similar_estates'),
                  style: context.texts.titleMedium,
                ),
                const SizedBox(height: 8),
                HScroller(
                  height: 272,
                  equalHeight: true,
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

class _KeyFacts extends StatelessWidget {
  const _KeyFacts({required this.item, required this.s});
  final RealEstate item;
  final AppStrings s;

  String _num(num v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final facts = <(IconData, String, String)>[
      if (item.roomCount > 0)
        (
          CupertinoIcons.bed_double,
          '${item.roomCount}',
          s('estate.fact_rooms'),
        ),
      if (item.areaSize > 0)
        (
          CupertinoIcons.square_split_2x2,
          '${_num(item.areaSize)} m²',
          s('estate.fact_area'),
        ),
      if (item.floor != null)
        (
          CupertinoIcons.building_2_fill,
          item.totalFloors != null
              ? '${item.floor}/${item.totalFloors}'
              : '${item.floor}',
          s('estate.fact_floor'),
        ),
      if ((item.plotSize ?? 0) > 0)
        (CupertinoIcons.tree, _num(item.plotSize!), s('estate.fact_plot')),
    ];
    if (facts.isEmpty) return const SizedBox.shrink();
    // 1–2 ta fakt bo'lsa ham kartalar ekran bo'ylab cho'zilib ketmasin:
    // har doim kamida 3 ta joy, ortiqchasi bo'sh qoladi.
    final empty = facts.length < 3 ? 3 - facts.length : 0;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          for (var i = 0; i < facts.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: context.cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: context.hairline, width: 0.5),
                ),
                child: Column(
                  children: [
                    Icon(facts[i].$1, size: 20, color: AppColors.primary),
                    const SizedBox(height: 6),
                    Text(
                      facts[i].$2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: AppFontSize.body,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      facts[i].$3,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.muted,
                        fontSize: AppFontSize.caption2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          for (var i = 0; i < empty; i++) ...[
            const SizedBox(width: 8),
            const Expanded(child: SizedBox()),
          ],
        ],
      ),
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
    String seller() {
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
      if (item.floor == null &&
          item.totalFloors != null &&
          item.totalFloors! > 0)
        _SpecRowItem(label: s('re.floors'), value: '${item.totalFloors}'),
    ];

    if (rows.isEmpty) return const SizedBox.shrink();

    const labelColor = AppColors.lightMuted;
    final valueColor = context.inverseCard;
    final hairline = context.hairline;

    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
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
                        fontSize: AppFontSize.body,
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
                        fontSize: AppFontSize.body,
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
    if (me != null && item.user?.id == me.id) {
      // Moderatsiyadagi / yopilgan e'lon hech kimga ko'rinmaydi — TOP uchun
      // tanga behuda ketmasin (29.11: PENDING_REVIEW e'longa 1500 tanga).
      if (item.status != 'ACTIVE') {
        return Padding(
          padding: EdgeInsets.fromLTRB(24, 12, 24, context.bottomBarPadding),
          child: Text(
            s('estate.boost_only_active'),
            textAlign: TextAlign.center,
            style: TextStyle(color: context.muted, fontSize: 13),
          ),
        );
      }
      return OwnerBoostBar(
        target: BoostTarget.realEstate,
        entityId: item.id,
        boostedUntil: item.boostedUntil,
        onBoosted: () => ref.invalidate(realEstateDetailProvider(item.id)),
      );
    }
    if (item.contactPhone.isEmpty) return const SizedBox.shrink();
    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        border: Border(top: BorderSide(color: context.hairline, width: 0.5)),
      ),
      padding: EdgeInsets.fromLTRB(16, 12, 16, context.bottomBarPadding),
      child: Row(
        children: [
          SizedBox(
            width: 50,
            height: 50,
            child: Tooltip(
              message: s('common.sms'),
              child: CupertinoButton(
                padding: EdgeInsets.zero,
                color: context.groupedFill,
                borderRadius: BorderRadius.circular(14),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  openUrlExternal(
                    context,
                    'sms:${item.contactPhone.replaceAll(' ', '')}',
                  );
                },
                child: const Icon(
                  CupertinoIcons.chat_bubble_text_fill,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: _callButton(context)),
        ],
      ),
    );
  }

  Widget _callButton(BuildContext context) {
    return SizedBox(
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
                  '${s('common.call')} · ${formatPhoneDisplay(item.contactPhone)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: AppFontSize.body,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Egasi uchun: holatni o'zgartirish (`PATCH /real-estates/{id}/status`)
/// yoki o'chirish (`DELETE /real-estates/{id}`).
Future<void> _ownerMenu(
  BuildContext context,
  WidgetRef ref,
  RealEstate item,
) async {
  final s = ref.read(stringsProvider);
  final repo = ref.read(realEstateRepositoryProvider);
  final action = await showCupertinoModalPopup<String>(
    context: context,
    builder: (ctx) => CupertinoActionSheet(
      title: Text(s('estate.manage')),
      actions: [
        CupertinoActionSheetAction(
          onPressed: () => Navigator.of(ctx).pop('EDIT'),
          child: Text(s('estate.edit')),
        ),
        // "Faol" faqat egasi o'zi yopgan e'lonni (Sotildi/Arxiv) qaytarish
        // uchun — moderatsiyadagi/rad etilgan e'lon moderatsiyani chetlab
        // o'tib faollashmasin.
        for (final st in const ['ACTIVE', 'SOLD', 'ARCHIVED'])
          if (st != item.status &&
              (st != 'ACTIVE' ||
                  const {'SOLD', 'ARCHIVED'}.contains(item.status)))
            CupertinoActionSheetAction(
              onPressed: () => Navigator.of(ctx).pop(st),
              child: Text(s('estate.status_$st')),
            ),
        CupertinoActionSheetAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.of(ctx).pop('DELETE'),
          child: Text(s('common.delete')),
        ),
      ],
      cancelButton: CupertinoActionSheetAction(
        onPressed: () => Navigator.of(ctx).pop(),
        child: Text(s('common.close')),
      ),
    ),
  );
  if (action == null || !context.mounted) return;
  if (action == 'EDIT') {
    await context.push(Routes.addListing, extra: item);
    return;
  }
  try {
    if (action == 'DELETE') {
      final ok = await showCupertinoDialog<bool>(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: Text(s('estate.delete_q')),
          actions: [
            CupertinoDialogAction(
              child: Text(s('common.cancel')),
              onPressed: () => Navigator.of(ctx).pop(false),
            ),
            CupertinoDialogAction(
              isDestructiveAction: true,
              child: Text(s('common.delete')),
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
          ],
        ),
      );
      if (ok != true) return;
      await repo.delete(item.id);
      ref.read(estatesVersionProvider.notifier).bump();
      if (!context.mounted) return;
      showAppToast(context, s('estate.deleted'));
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop(true);
      } else {
        context.go(Routes.home);
      }
      return;
    }
    await repo.setStatus(item.id, action);
    ref.invalidate(realEstateDetailProvider(item.id));
    ref.read(estatesVersionProvider.notifier).bump();
    if (context.mounted) showAppToast(context, s('estate.status_changed'));
  } on ApiException catch (e) {
    if (context.mounted) unawaited(showAppErrorDialog(context, e.message));
  } catch (_) {
    if (context.mounted) {
      unawaited(showAppErrorDialog(context, s('common.error')));
    }
  }
}

/// Kim joylagani va "Shikoyat qilish" (Yordam chatiga tayyor matn bilan).
class _SellerCard extends StatelessWidget {
  const _SellerCard({required this.item, required this.s});
  final RealEstate item;
  final AppStrings s;

  @override
  Widget build(BuildContext context) {
    final user = item.user;
    final name = (user?.fullName.trim().isNotEmpty ?? false)
        ? user!.fullName.trim()
        : (item.companyName?.trim().isNotEmpty ?? false)
        ? item.companyName!.trim()
        : s('estate.seller_unknown');
    final role = item.postedBy == 'REALTOR'
        ? s('add_listing.posted_realtor')
        : s('add_listing.posted_owner');
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.hairline, width: 0.5),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primary.withValues(alpha: 0.15),
            child: Text(
              name.characters.first.toUpperCase(),
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  role,
                  style: TextStyle(
                    color: context.muted,
                    fontSize: AppFontSize.caption,
                  ),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: () => context.push(
              Routes.support,
              extra: s('estate.report_text')
                  .replaceAll('{id}', '${item.id}')
                  .replaceAll('{title}', item.title),
            ),
            icon: const Icon(
              CupertinoIcons.flag,
              size: 16,
              color: AppColors.danger,
            ),
            label: Text(
              s('estate.report'),
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }
}
