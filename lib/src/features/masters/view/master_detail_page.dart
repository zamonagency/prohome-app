import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../l10n/strings.dart';
import '../../../app/theme.dart';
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
import '../../auth/auth_controller.dart';
import '../../chat/chat_repository.dart';
import '../../wallet/view/wallet_sheets.dart';
import '../../wallet/wallet_model.dart';
import '../../favorites/favorites_controller.dart';
import '../../home/recently_viewed_controller.dart';
import '../master_model.dart';
import '../master_repository.dart';
import '../widgets/master_card.dart';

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

    return Scaffold(
      appBar: AppBar(
        title: Text(s('cat.masters')),
        actions: [
          async.maybeWhen(
            data: (m) => IconButton(
              icon: const Icon(CupertinoIcons.share),
              onPressed: () =>
                  shareText('${m.name}\n${Env.webBaseUrl}/masters/$id'),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FavoriteButton(kind: FavKind.master, id: id, compact: false),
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
    // Sharhlar: veb sayt bilan bir xil — /ratings/master/{id} dan olinadi.
    // Usta javobidagi `ratings` maydoni to'liq bo'lmasligi mumkin.
    final reviews = ref
        .watch(masterRatingsListProvider(master.id))
        .maybeWhen(data: (page) => page.items, orElse: () => master.ratings);
    final s = ref.watch(stringsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final me = ref.watch(currentUserProvider);
    // O'z profili — bo'sh/band holati, profil va ish rasmlarini boshqaradi.
    final isOwner =
        me?.masterId == master.id ||
        ((me?.phone?.isNotEmpty ?? false) && me?.phone == master.phone);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
      children: [
        if (isOwner) _MasterFreeStatusToggle(master: master),
        if (isOwner) _MasterHiddenToggle(master: master),

        // Profile Header Card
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
                        ? const Color(0xFF2C2C2E)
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
                            fit: BoxFit.cover,
                          )
                        : Padding(
                            padding: const EdgeInsets.all(4),
                            child: ColorFiltered(
                              // Qorong'i temada oq illyustratsiya panelini xiraytiramiz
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
                        fontSize: 14,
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

        // 3 Key Stats (Tajriba, Reyting, Ko'rishlar)
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: CupertinoIcons.rosette,
                title: s(
                  'master.years',
                ).replaceAll('{n}', '${master.experience}'),
                subtitle: s('master.exp_title'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                icon: CupertinoIcons.star_fill,
                iconColor: const Color(0xFFFFB300),
                title: master.avgRating > 0
                    ? master.avgRating.toStringAsFixed(1)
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
                  '${s('job.budget')}: ',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                MoneyText(
                  master.salary,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],

        if ((master.bio ?? '').trim().isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(s('estate.description'), style: context.texts.titleMedium),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.border.withValues(alpha: 0.6)),
            ),
            child: Text(
              master.bio!.trim(),
              style: context.texts.bodyMedium?.copyWith(
                height: 1.5,
                color: context.muted,
              ),
            ),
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
              style: TextStyle(color: context.muted, fontSize: 12.5),
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            height: 130,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              // Egasi uchun birinchi element — "Rasm qo'shish" tugmasi.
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
                final image = GestureDetector(
                  onTap: () => openImageViewer(context, master.portfolio, i),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: AppNetworkImage(
                      raw: master.portfolio[i],
                      width: 150,
                      height: 130,
                      fit: BoxFit.cover,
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
                      child: GestureDetector(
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

        // Trust & safety card
        const SizedBox(height: 18),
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
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s('master.safe_advice_body'),
                      style: TextStyle(
                        fontSize: 12,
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
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (reviews.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.border.withValues(alpha: 0.5)),
            ),
            alignment: Alignment.center,
            child: Text(
              s('master.no_reviews'),
              style: TextStyle(color: context.muted, fontSize: 13),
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
                          Text(
                            r.authorName.isEmpty
                                ? s('common.user')
                                : r.authorName,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const Spacer(),
                          StarRating(value: r.rating.toDouble()),
                        ],
                      ),
                      if ((r.comment ?? '').isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          r.comment!,
                          style: TextStyle(color: context.muted, fontSize: 13),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

        if (master.similar.isNotEmpty) ...[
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
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: context.muted, fontSize: 11),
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
        context.push(
          '${Routes.chat(chat.id)}?title=${Uri.encodeComponent(master.name)}',
        );
      }
    } on ApiException catch (e) {
      if (context.mounted) {
        showAppErrorDialog(context, e.message);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // O'z usta profili — chat/qo'ng'iroq o'rniga coin bilan "tepaga chiqarish".
    final me = ref.watch(currentUserProvider);
    if (me?.masterId != null && me!.masterId == master.id) {
      return OwnerBoostBar(
        target: BoostTarget.master,
        entityId: master.id,
        boostedUntil: master.boostedUntil,
        onBoosted: () => ref.invalidate(masterDetailProvider(master.id)),
      );
    }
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
      child: Row(
        children: [
          if (master.phone.isNotEmpty) ...[
            SizedBox(
              width: 50,
              height: 50,
              child: CupertinoButton(
                padding: EdgeInsets.zero,
                color: isDark
                    ? const Color(0xFF2C2C2E)
                    : const Color(0xFFF2F2F7),
                borderRadius: BorderRadius.circular(14),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  dialPhone(context, master.phone);
                },
                child: Icon(
                  CupertinoIcons.phone_fill,
                  size: 20,
                  color: isDark ? Colors.white : const Color(0xFF1C1C1E),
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
                        fontSize: 15,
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

class _MasterSocialsSection extends ConsumerWidget {
  const _MasterSocialsSection({required this.masterId});
  final int masterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final socialsAsync = ref.watch(masterSocialsProvider(masterId));

    return socialsAsync.maybeWhen(
      data: (socials) {
        if (socials.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ref.read(stringsProvider)('master.socials'),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: socials.map((soc) {
                  IconData icon = CupertinoIcons.link;
                  final p = soc.platform.toLowerCase();
                  if (p.contains('telegram') || p.contains('tg')) {
                    icon = CupertinoIcons.paperplane_fill;
                  } else if (p.contains('instagram') || p.contains('insta')) {
                    icon = CupertinoIcons.camera_fill;
                  } else if (p.contains('youtube') || p.contains('video')) {
                    icon = CupertinoIcons.play_rectangle_fill;
                  }
                  return CupertinoButton(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    color: context.colors.surface,
                    borderRadius: BorderRadius.circular(12),
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      openUrlExternal(context, soc.url);
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, size: 14, color: AppColors.primary),
                        const SizedBox(width: 6),
                        Text(
                          soc.platform,
                          style: TextStyle(
                            color: context.colors.onSurface,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}

/// Usta "oddiy foydalanuvchi bo'laman" deb profilini vaqtincha yashiradi —
/// ma'lumot o'chmaydi, qayta yoqilsa yana ko'rinadi.
class _MasterHiddenToggle extends ConsumerStatefulWidget {
  const _MasterHiddenToggle({required this.master});
  final Master master;

  @override
  ConsumerState<_MasterHiddenToggle> createState() =>
      _MasterHiddenToggleState();
}

class _MasterHiddenToggleState extends ConsumerState<_MasterHiddenToggle> {
  late bool _hidden = widget.master.isHidden;
  bool _busy = false;

  Future<void> _toggle(bool v) async {
    setState(() {
      _busy = true;
      _hidden = v;
    });
    try {
      await ref.read(masterRepositoryProvider).toggleHidden(widget.master.id);
      ref.invalidate(masterDetailProvider(widget.master.id));
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _hidden = !v);
      showAppErrorDialog(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.border.withValues(alpha: 0.8)),
      ),
      child: Row(
        children: [
          Icon(
            _hidden ? CupertinoIcons.eye_slash_fill : CupertinoIcons.eye_fill,
            color: _hidden ? context.muted : AppColors.primary,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _hidden
                      ? s('master.profile_hidden')
                      : s('master.profile_visible'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  s('master.profile_hidden_hint'),
                  style: TextStyle(fontSize: 11.5, color: context.muted),
                ),
              ],
            ),
          ),
          CupertinoSwitch(
            // Yoqilgan — profil ko'rinadi.
            value: !_hidden,
            activeTrackColor: AppColors.primary,
            onChanged: _busy ? null : (v) => _toggle(!v),
          ),
        ],
      ),
    );
  }
}

class _MasterFreeStatusToggle extends ConsumerStatefulWidget {
  const _MasterFreeStatusToggle({required this.master});
  final Master master;

  @override
  ConsumerState<_MasterFreeStatusToggle> createState() =>
      _MasterFreeStatusToggleState();
}

class _MasterFreeStatusToggleState
    extends ConsumerState<_MasterFreeStatusToggle> {
  late bool _isFree = widget.master.isFree;
  bool _busy = false;

  Future<void> _toggle(bool val) async {
    setState(() {
      _busy = true;
      _isFree = val;
    });
    try {
      await ref.read(masterRepositoryProvider).toggleFree(widget.master.id);
      ref.invalidate(masterDetailProvider(widget.master.id));
    } catch (_) {
      setState(() => _isFree = !_isFree);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final isDark = context.isDark;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _isFree
            ? (isDark ? const Color(0xFF1E2620) : const Color(0xFFF0FDF4))
            : (isDark ? const Color(0xFF2C2220) : const Color(0xFFFEF2F2)),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isFree
              ? AppColors.primary.withValues(alpha: 0.3)
              : AppColors.danger.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            _isFree
                ? CupertinoIcons.checkmark_circle_fill
                : CupertinoIcons.clock_fill,
            color: _isFree ? AppColors.primary : AppColors.danger,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isFree
                      ? s('master.free_status_free')
                      : s('master.free_status_busy'),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: _isFree ? AppColors.primary : AppColors.danger,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  s('master.profile_subtitle'),
                  style: TextStyle(fontSize: 11.5, color: context.muted),
                ),
              ],
            ),
          ),
          CupertinoSwitch(
            value: _isFree,
            activeTrackColor: AppColors.primary,
            onChanged: _busy ? null : _toggle,
          ),
        ],
      ),
    );
  }
}

void _openRatingDialog(BuildContext context, WidgetRef ref, int masterId) {
  Navigator.of(context).push(
    CupertinoPageRoute<void>(
      builder: (ctx) => MasterRatingPage(masterId: masterId, ref: ref),
    ),
  );
}

class MasterRatingPage extends StatefulWidget {
  const MasterRatingPage({
    super.key,
    required this.masterId,
    required this.ref,
  });

  final int masterId;
  final WidgetRef ref;

  @override
  State<MasterRatingPage> createState() => _MasterRatingPageState();
}

class _MasterRatingPageState extends State<MasterRatingPage> {
  int _rating = 5;
  final _comment = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  /// Joriy foydalanuvchining shu usta bo'yicha mavjud bahosi (bo'lsa).
  Future<MasterRating?> _findMyRating(MasterRepository repo) async {
    final me = widget.ref.read(currentUserProvider)?.id;
    if (me == null) return null;
    final page = await repo.ratings(widget.masterId, limit: 100);
    for (final r in page.items) {
      if (r.userId == me) return r;
    }
    return null;
  }

  String _ratingLabel(int r) => switch (r) {
    5 => "A'lo darajada! ⭐⭐⭐⭐⭐",
    4 => "Yaxshi ⭐⭐⭐⭐",
    3 => "O'rtacha ⭐⭐⭐",
    2 => "Qoniqarsiz ⭐⭐",
    _ => "Yomon ⭐",
  };

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      final repo = widget.ref.read(masterRepositoryProvider);
      final mine = await _findMyRating(repo);
      await repo.submitRating(
        masterId: widget.masterId,
        rating: _rating,
        comment: _comment.text,
        existingRatingId: mine?.id,
      );
      if (mounted) {
        Navigator.of(context).pop();
        widget.ref.invalidate(masterDetailProvider(widget.masterId));
        widget.ref.invalidate(masterRatingsListProvider(widget.masterId));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.ref.read(stringsProvider)('master.rate_thanks'),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _submitting = false);
        showAppErrorDialog(context, e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final cardBg = isDark ? const Color(0xFF1C1C1E) : Colors.white;
    final border = isDark ? const Color(0xFF38383A) : const Color(0xFFE5E5EA);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.ref.read(stringsProvider)('master.rate_title')),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: const Tooltip(
            message: 'Yopish',
            child: Icon(CupertinoIcons.xmark, size: 22),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: border, width: 0.8),
                ),
                child: Column(
                  children: [
                    Text(
                      widget.ref.read(stringsProvider)(
                        'master.rate_hint_title',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.ref.read(stringsProvider)('master.rate_hint_sub'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: context.muted,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (i) {
                        final star = i + 1;
                        final active = star <= _rating;
                        return GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _rating = star);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Icon(
                              active
                                  ? CupertinoIcons.star_fill
                                  : CupertinoIcons.star,
                              color: active
                                  ? const Color(0xFFFFB300)
                                  : context.muted.withValues(alpha: 0.4),
                              size: 40,
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _ratingLabel(_rating),
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFFF9500),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Container(
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: border, width: 0.8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: TextField(
                  controller: _comment,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText:
                        'Fikringiz, tavsiya yoki izohingizni yozing (ixtiyoriy)...',
                    filled: false,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 52,
                child: CupertinoButton(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(16),
                  padding: EdgeInsets.zero,
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const CupertinoActivityIndicator(
                          color: Colors.white,
                          radius: 12,
                        )
                      : Text(
                          widget.ref.read(stringsProvider)(
                            'master.rate_submit',
                          ),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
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

/// Rasm tanlab (kamera/galereya), usta profil rasmi yoki ish rasmi sifatida
/// yuklaydi (`POST /masters/{id}/profile-img` | `/work-img`).
Future<void> _uploadMasterImage(
  BuildContext context,
  WidgetRef ref,
  Master master, {
  bool work = false,
}) async {
  final s = ref.read(stringsProvider);
  final source = await pushPhotoSourcePicker(
    context,
    title: s('master.photo_source'),
  );
  if (source == null) return;
  final picked = await ImagePicker().pickImage(
    source: source,
    maxWidth: 1920,
    maxHeight: 1920,
    imageQuality: 85,
  );
  if (picked == null || !context.mounted) return;
  await _withProgress(context, ref, master, () async {
    final bytes = await picked.readAsBytes();
    final repo = ref.read(masterRepositoryProvider);
    if (work) {
      await repo.addWorkImg(master.id, bytes, picked.name);
    } else {
      await repo.uploadProfileImg(master.id, bytes, picked.name);
    }
  });
}

Future<void> _deleteWorkImage(
  BuildContext context,
  WidgetRef ref,
  Master master,
  String imgname,
) async {
  final s = ref.read(stringsProvider);
  final ok = await showCupertinoDialog<bool>(
    context: context,
    builder: (ctx) => CupertinoAlertDialog(
      title: Text(s('master.delete_work_q')),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(s('common.cancel')),
        ),
        CupertinoDialogAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(s('master.delete')),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  await _withProgress(
    context,
    ref,
    master,
    () => ref.read(masterRepositoryProvider).deleteImg(imgname),
  );
}

/// Amal davomida ekranni to'sib turadigan yuklanish indikatori; tugagach
/// usta ma'lumotini yangilaydi, xato bo'lsa dialog ko'rsatadi.
Future<void> _withProgress(
  BuildContext context,
  WidgetRef ref,
  Master master,
  Future<void> Function() action,
) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  showCupertinoDialog<void>(
    context: context,
    builder: (_) => const PopScope(
      canPop: false,
      child: Center(child: CupertinoActivityIndicator(radius: 16)),
    ),
  );
  String? error;
  try {
    await action();
    ref.invalidate(masterDetailProvider(master.id));
  } on ApiException catch (e) {
    error = e.message;
  } catch (e) {
    error = ref.read(stringsProvider)('common.error');
  } finally {
    navigator.pop();
  }
  if (error != null && context.mounted) {
    await showAppErrorDialog(context, error);
  }
}

/// Egasi uchun avatar ustida kamera belgisi; bosilganda rasm yuklanadi.
class _OwnerAvatarEdit extends StatelessWidget {
  const _OwnerAvatarEdit({
    required this.enabled,
    required this.onTap,
    required this.child,
  });
  final bool enabled;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          Positioned(
            right: -4,
            bottom: -4,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: context.colors.surface, width: 2),
              ),
              child: const Icon(
                CupertinoIcons.camera_fill,
                color: Colors.white,
                size: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddWorkTile extends StatelessWidget {
  const _AddWorkTile({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        height: 130,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              CupertinoIcons.plus_circle_fill,
              color: AppColors.primary,
              size: 30,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
