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
import '../../../common/widgets/image_gallery.dart';
import '../../../common/widgets/money_text.dart';
import '../../../common/widgets/state_views.dart';
import '../../../core/utils/actions.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/strings.dart';
import '../newbuild_repository.dart';
import '../widgets/room_card.dart';

class RoomDetailPage extends ConsumerWidget {
  const RoomDetailPage({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(b2cRoomDetailProvider(id));
    final s = ref.watch(stringsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(s('cat.newbuilds')),
        actions: [
          IconButton(
            tooltip: stringsOf(context)('common.share'),
            icon: const Icon(CupertinoIcons.share),
            onPressed: () => async.maybeWhen(
              data: (room) => shareText(
                '${room.projectName} · ${room.roomNumber}-xonadon (${formatArea(room.size)})\n${capitalizeWords(room.projectAddress)}',
              ),
              orElse: () {},
            ),
          ),
        ],
      ),
      body: async.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          error: e,
          onRetry: () => ref.invalidate(b2cRoomDetailProvider(id)),
        ),
        data: (room) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          return RefreshableListView(
            onRefresh: () => ref.refresh(b2cRoomDetailProvider(id).future),
            padding: EdgeInsets.zero,
            children: [
              ImageGallery(
                images: room.gallery.isEmpty ? [room.cover] : room.gallery,
                aspectRatio: 4 / 3,
                background: Colors.white,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Pill(
                      label: room.isAvailable
                          ? s('filter.available')
                          : s('filter.unavailable'),
                      filled: true,
                      color: room.isAvailable
                          ? AppColors.primary
                          : context.muted,
                    ),
                    const SizedBox(height: 12),
                    RoomPriceText(
                      room: room,
                      style: context.texts.headlineSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (room.totalPrice > 0) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            '${s('room.total_price')}: ',
                            style: TextStyle(color: context.muted),
                          ),
                          Flexible(
                            child: room.priceInUzs
                                ? MoneyText.uzs(
                                    room.totalPrice,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  )
                                : MoneyText(
                                    room.totalPrice,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(room.projectName, style: context.texts.titleMedium),
                    if (room.projectAddress.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            CupertinoIcons.location_solid,
                            size: 16,
                            color: context.muted,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              capitalizeWords(room.projectAddress),
                              style: TextStyle(color: context.muted),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 2.1,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      children: [
                        _spec(
                          context,
                          CupertinoIcons.arrow_up_left_arrow_down_right,
                          room.size > 0 ? formatArea(room.size) : '—',
                          s('estate.area'),
                        ),
                        _spec(
                          context,
                          CupertinoIcons.layers_alt,
                          room.floorNumber > 0
                              ? s(
                                  'room.floor_n',
                                ).replaceAll('{n}', '${room.floorNumber}')
                              : '—',
                          s('estate.floor'),
                        ),
                        if (room.block != null && room.block!.isNotEmpty)
                          _spec(
                            context,
                            CupertinoIcons.building_2_fill,
                            room.block!.toLowerCase().contains(
                                  RegExp('blo[kc]'),
                                )
                                ? room.block!
                                : s(
                                    'room.block_n',
                                  ).replaceAll('{n}', room.block!),
                            s('room.block_label'),
                          )
                        else
                          _spec(
                            context,
                            CupertinoIcons.shield_lefthalf_fill,
                            room.isAvailable
                                ? s('filter.available')
                                : s('filter.unavailable'),
                            s('room.status_label'),
                          ),
                        _spec(
                          context,
                          CupertinoIcons.number,
                          room.roomNumber > 0 ? '№ ${room.roomNumber}' : '—',
                          s('room.unit_label'),
                        ),
                      ],
                    ),
                    if ((room.completionDate ?? '').isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(
                            CupertinoIcons.calendar,
                            size: 16,
                            color: context.muted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${s('room.completion')}: ',
                            style: TextStyle(color: context.muted),
                          ),
                          Text(
                            formatDate(room.completionDate),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ],
                    if ((room.description ?? '').trim().isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Text(
                        s('estate.description'),
                        style: context.texts.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: context.colors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: context.border.withValues(
                              alpha: isDark ? 0.35 : 0.65,
                            ),
                            width: 0.5,
                          ),
                        ),
                        child: Text(
                          room.description!.trim(),
                          style: context.texts.bodyMedium?.copyWith(
                            height: 1.5,
                            color: context.muted,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 18),
                    AppPressable(
                      onTap: room.companyId == null
                          ? null
                          : () => context.push(
                              Routes.company(
                                room.companyId!,
                                name: room.companyName,
                              ),
                            ),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E2822)
                              : const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              CupertinoIcons.checkmark_seal_fill,
                              color: AppColors.primary,
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    room.companyName?.isNotEmpty ?? false
                                        ? room.companyName!
                                        : s('room.builder_info'),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: AppFontSize.footnote,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    s('room.builder_note'),
                                    style: TextStyle(
                                      fontSize: AppFontSize.caption,
                                      color: context.muted,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (room.companyId != null)
                              Icon(
                                CupertinoIcons.chevron_right,
                                size: 16,
                                color: context.muted,
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (room.projectId != null)
                      _ProjectRooms(
                        projectId: room.projectId!,
                        current: room.id,
                        s: s,
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: async.maybeWhen(
        data: (room) {
          if ((room.phoneNumber ?? '').isEmpty) return null;
          return Container(
            decoration: BoxDecoration(
              color: context.cardColor,
              border: Border(
                top: BorderSide(color: context.hairline, width: 0.5),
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
                  dialPhone(context, room.phoneNumber!);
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
                          '${s('common.call')} · ${formatPhoneDisplay(room.phoneNumber!)}',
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
            ),
          );
        },
        orElse: () => null,
      ),
    );
  }

  Widget _spec(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.border.withValues(alpha: isDark ? 0.35 : 0.65),
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primary, size: 19),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: AppFontSize.footnote,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSize.caption2,
                    color: context.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Shu loyihadagi boshqa xonadonlar" gorizontal ro'yxati.
class _ProjectRooms extends ConsumerWidget {
  const _ProjectRooms({
    required this.projectId,
    required this.current,
    required this.s,
  });
  final int projectId;
  final int current;
  final AppStrings s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rooms = (ref.watch(projectRoomsProvider(projectId)).value ?? const [])
        .where((r) => r.id != current)
        .toList();
    if (rooms.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s('room.other_in_project'), style: context.texts.titleMedium),
          const SizedBox(height: 8),
          HScroller(
            height: 264,
            itemWidth: 172,
            itemCount: rooms.length,
            padding: EdgeInsets.zero,
            itemBuilder: (_, i) => RoomCard(room: rooms[i], s: s),
          ),
        ],
      ),
    );
  }
}
