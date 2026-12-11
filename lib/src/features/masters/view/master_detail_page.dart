import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/models/user.dart';
import '../../../common/widgets/app_back_button.dart';
import '../../../common/widgets/app_network_image.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/favorite_button.dart';
import '../../../common/widgets/image_gallery.dart';
import '../../../common/widgets/money_text.dart';
import '../../../common/widgets/photo_source_sheet.dart';
import '../../../common/widgets/state_views.dart';
import '../../../core/config/env.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/actions.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/strings.dart';
import '../../auth/auth_controller.dart';
import '../../chat/chat_repository.dart';
import '../../favorites/favorites_controller.dart';
import '../../home/recently_viewed_controller.dart';
import '../../wallet/view/wallet_sheets.dart';
import '../../wallet/wallet_model.dart';
import '../master_model.dart';
import '../master_repository.dart';
import '../widgets/master_card.dart';

part 'master_detail_sections.dart';
part 'master_rating_page.dart';

class MasterDetailPage extends ConsumerWidget {
  const MasterDetailPage({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(masterDetailProvider(id));
    final s = ref.watch(stringsProvider);
    ref.listen(masterDetailProvider(id), (_, next) {
      next.whenData(
        (m) => ref.read(recentlyViewedProvider.notifier).trackMaster(m),
      );
    });

    final me = ref.watch(currentUserProvider);
    final isOwner = async.maybeWhen(
      data: (m) => isMasterOwner(me, m),
      orElse: () => false,
    );

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(
          isOwner ? s('profile.my_master_profile') : s('cat.masters'),
        ),
        actions: [
          async.maybeWhen(
            data: (m) => IconButton(
              tooltip: stringsOf(context)('common.share'),
              icon: const Icon(CupertinoIcons.share),
              onPressed: () =>
                  shareText('${m.name}\n${Env.webBaseUrl}/masters/$id'),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
          if (isOwner)
            async.maybeWhen(
              data: (m) => IconButton(
                tooltip: s('master.edit_profile'),
                icon: const Icon(CupertinoIcons.pencil),
                onPressed: () => context.push(Routes.masterEdit, extra: m),
              ),
              orElse: () => const SizedBox.shrink(),
            ),
          if (!isOwner)
            async.maybeWhen(
              // Ustaga shikoyat — e'londagi kabi Yordam chatiga shablon bilan.
              data: (m) => IconButton(
                tooltip: s('master.report'),
                icon: const Icon(CupertinoIcons.flag),
                onPressed: () => context.push(
                  Routes.support,
                  extra: s(
                    'master.report_text',
                  ).replaceAll('{id}', '${m.id}').replaceAll('{name}', m.name),
                ),
              ),
              orElse: () => const SizedBox.shrink(),
            ),
          if (!isOwner && !async.hasError)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FavoriteButton(
                kind: FavKind.master,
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
          onRetry: () => ref.invalidate(masterDetailProvider(id)),
        ),
        data: (m) => _Body(master: m),
      ),
      bottomNavigationBar: async.maybeWhen(
        data: (m) => _ActionBar(master: m, s: s),
        orElse: () => null,
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.master});
  final Master master;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviews = ref
        .watch(masterRatingsListProvider(master.id))
        .maybeWhen(data: (page) => page.items, orElse: () => master.ratings);
    final avgRating = reviews.isEmpty
        ? master.avgRating
        : reviews.fold<int>(0, (a, r) => a + r.rating) / reviews.length;
    final s = ref.watch(stringsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final me = ref.watch(currentUserProvider);
    final isOwner = isMasterOwner(me, master);

    return RefreshableListView(
      onRefresh: () async {
        ref.invalidate(masterRatingsListProvider(master.id));
        ref.invalidate(masterDetailProvider(master.id));
        await ref.read(masterDetailProvider(master.id).future);
      },
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
      children: [
        if (isOwner) _MasterFreeStatusToggle(master: master),
        if (isOwner) _MasterHiddenToggle(master: master),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.border.withValues(alpha: 0.8)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _OwnerAvatarEdit(
                enabled: isOwner,
                onTap: () => _uploadMasterImage(context, ref, master),
                child: Container(
                  width: 86,
                  height: 86,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceAlt
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: context.border.withValues(alpha: 0.8),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(17),
                    child: master.hasAvatar
                        ? AppNetworkImage(
                            raw: master.avatar,
                            width: 86,
                            height: 86,
                          )
                        : Padding(
                            padding: const EdgeInsets.all(4),
                            child: ColorFiltered(
                              colorFilter: context.isDark
                                  ? const ColorFilter.matrix(<double>[
                                      0.85,
                                      0,
                                      0,
                                      0,
                                      0,
                                      0,
                                      0.85,
                                      0,
                                      0,
                                      0,
                                      0,
                                      0,
                                      0.85,
                                      0,
                                      0,
                                      0,
                                      0,
                                      0,
                                      1,
                                      0,
                                    ])
                                  : const ColorFilter.mode(
                                      Colors.transparent,
                                      BlendMode.dst,
                                    ),
                              child: Image.asset(
                                master.defaultAvatarAsset,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      master.name,
                      style: context.texts.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      master.primarySkill,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: AppFontSize.subhead,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Pill(
                          label: master.isFree
                              ? s('master.free_now')
                              : s('master.busy'),
                          color: master.isFree
                              ? AppColors.success
                              : context.muted,
                          dense: true,
                        ),
                        Pill(
                          label: master.workType.isTeam
                              ? s('master.team')
                              : s('master.single'),
                          dense: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: CupertinoIcons.rosette,
                title: master.experience > 0
                    ? s.count('master.years', master.experience)
                    // "Kiritilmagan" kartaga sig'may kesilardi.
                    : '—',
                subtitle: s('master.exp_title'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                icon: CupertinoIcons.star_fill,
                iconColor: AppColors.amber,
                // "5.0 (1)" — reyting nechta sharhdan chiqqani bilinsin.
                title: avgRating > 0
                    ? reviews.isEmpty
                          ? avgRating.toStringAsFixed(1)
                          : '${avgRating.toStringAsFixed(1)} (${reviews.length})'
                    : s('master.rating_new'),
                subtitle: s('master.rating'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                icon: CupertinoIcons.eye_fill,
                title: '${master.viewCount}',
                subtitle: s('master.views'),
              ),
            ),
          ],
        ),

        if (master.salary != null && master.salary! > 0) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  CupertinoIcons.money_dollar_circle_fill,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  '${s('master.price')}: ',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Flexible(
                  child: Text(
                    servicePriceOf(
                      master.salary!,
                      master.currency,
                      ref.watch(settingsProvider),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ],

        if ((master.bio ?? '').trim().isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(s('estate.description'), style: context.texts.titleMedium),
          const SizedBox(height: 6),
          Text(
            master.bio!.trim(),
            style: context.texts.bodyMedium?.copyWith(height: 1.5),
          ),
        ],

        if (master.skills.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(s('master.skills'), style: context.texts.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: master.skills.map((sk) => Pill(label: sk.name)).toList(),
          ),
        ],

        _MasterSocialsSection(masterId: master.id),

        if (master.portfolio.isNotEmpty || isOwner) ...[
          const SizedBox(height: 20),
          Text(s('master.portfolio'), style: context.texts.titleMedium),
          if (isOwner && master.portfolio.isEmpty) ...[
            const SizedBox(height: 4),
            Text(
              s('master.portfolio_empty'),
              style: TextStyle(
                color: context.muted,
                fontSize: AppFontSize.caption,
              ),
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            height: 130,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: master.portfolio.length + (isOwner ? 1 : 0),
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, idx) {
                if (isOwner && idx == 0) {
                  return _AddWorkTile(
                    label: s('master.add_work'),
                    onTap: () =>
                        _uploadMasterImage(context, ref, master, work: true),
                  );
                }
                final i = isOwner ? idx - 1 : idx;
                final image = AppPressable(
                  onTap: () => openImageViewer(context, master.portfolio, i),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: AppNetworkImage(
                      raw: master.portfolio[i],
                      width: 150,
                      height: 130,
                    ),
                  ),
                );
                if (!isOwner) return image;
                return Stack(
                  children: [
                    image,
                    Positioned(
                      top: 6,
                      right: 6,
                      child: AppPressable(
                        onTap: () => _deleteWorkImage(
                          context,
                          ref,
                          master,
                          master.workImgs[i],
                        ),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.55),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            CupertinoIcons.trash,
                            color: Colors.white,
                            size: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],

        if (!isOwner) const SizedBox(height: 18),
        if (!isOwner)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E2620) : const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  CupertinoIcons.checkmark_shield_fill,
                  color: AppColors.primary,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s('master.safe_advice_title'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: AppFontSize.footnote,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s('master.safe_advice_body'),
                        style: TextStyle(
                          fontSize: AppFontSize.caption,
                          color: context.muted,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(s('master.reviews'), style: context.texts.titleMedium),
            if (!isOwner)
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => _openRatingDialog(context, ref, master.id),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      CupertinoIcons.star_fill,
                      size: 14,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      s('master.rate_btn'),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: AppFontSize.footnote,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (reviews.isEmpty)
          AppPressable(
            onTap: isOwner
                ? null
                : () => _openRatingDialog(context, ref, master.id),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: context.border.withValues(alpha: 0.5),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                isOwner ? s('master.no_reviews_owner') : s('master.no_reviews'),
                style: TextStyle(
                  color: context.muted,
                  fontSize: AppFontSize.footnote,
                ),
              ),
            ),
          )
        else
          ...reviews
              .take(10)
              .map(
                (r) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: context.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              r.authorName.isEmpty
                                  ? s('common.user')
                                  : r.authorName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (formatDate(r.createdAt).isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Text(
                              formatDate(r.createdAt),
                              style: TextStyle(
                                color: context.muted,
                                fontSize: AppFontSize.caption,
                              ),
                            ),
                          ],
                          const Spacer(),
                          StarRating(value: r.rating.toDouble()),
                        ],
                      ),
                      if ((r.comment ?? '').isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          r.comment!,
                          style: TextStyle(
                            color: context.muted,
                            fontSize: AppFontSize.footnote,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

        if (master.similar.isNotEmpty && !isOwner) ...[
          const SizedBox(height: 18),
          Text(s('home.sec_similar_masters'), style: context.texts.titleMedium),
          const SizedBox(height: 8),
          HScroller(
            height: 288,
            itemWidth: 156,
            itemCount: master.similar.length,
            padding: EdgeInsets.zero,
            itemBuilder: (_, i) => MasterGridCard(master: master.similar[i]),
          ),
        ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: iconColor ?? AppColors.primary),
          const SizedBox(height: 6),
          // Uzun qiymat ("12 лет", "Новый") kesilmasdan kichrayadi.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              maxLines: 1,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: AppFontSize.footnote,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: context.muted,
              fontSize: AppFontSize.caption2,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionBar extends ConsumerWidget {
  const _ActionBar({required this.master, required this.s});
  final Master master;
  final AppStrings s;

  Future<void> _openChat(BuildContext context, WidgetRef ref) async {
    if (!await ensureAuth(context, ref)) return;
    try {
      final chat = await ref.read(chatRepositoryProvider).startOrGet(master.id);
      if (context.mounted) {
        unawaited(
          context.push(
            '${Routes.chat(chat.id)}?title=${Uri.encodeComponent(master.name)}',
          ),
        );
      }
    } on ApiException catch (e) {
      if (context.mounted) {
        unawaited(showAppErrorDialog(context, e.message));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider);
    // Sarlavha va kontent bilan bir xil qoida: `/users/me` da masterId
    // bo'lmasa ham telefon bo'yicha egasi aniqlanadi (aks holda o'z
    // profiliga "Yozish"/"Qo'ng'iroq" chiqardi).
    if (isMasterOwner(me, master)) {
      return OwnerBoostBar(
        target: BoostTarget.master,
        entityId: master.id,
        boostedUntil: master.boostedUntil,
        onBoosted: () => ref.invalidate(masterDetailProvider(master.id)),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        border: Border(top: BorderSide(color: context.hairline, width: 0.5)),
      ),
      padding: EdgeInsets.fromLTRB(16, 12, 16, context.bottomBarPadding),
      child: Row(
        children: [
          if (master.phone.isNotEmpty) ...[
            SizedBox(
              width: 50,
              height: 50,
              child: CupertinoButton(
                padding: EdgeInsets.zero,
                color: context.groupedFill,
                borderRadius: BorderRadius.circular(14),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  dialPhone(context, master.phone);
                },
                child: Icon(
                  CupertinoIcons.phone_fill,
                  size: 20,
                  color: context.inverseCard,
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: SizedBox(
              height: 50,
              child: CupertinoButton(
                padding: EdgeInsets.zero,
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  _openChat(context, ref);
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      CupertinoIcons.chat_bubble_fill,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      s('master.write'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: AppFontSize.body,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Usta profili egasimi: `masterId` yoki (bo'lmasa) telefon raqami bo'yicha.
bool isMasterOwner(AppUser? me, Master m) =>
    me != null &&
    (me.masterId == m.id ||
        ((me.phone?.isNotEmpty ?? false) && me.phone == m.phone));
