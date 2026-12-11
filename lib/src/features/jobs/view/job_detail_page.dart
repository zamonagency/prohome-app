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
import '../../../common/widgets/app_back_button.dart';
import '../../../common/widgets/app_network_image.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/favorite_button.dart';
import '../../../common/widgets/image_gallery.dart';
import '../../../common/widgets/mini_map.dart';
import '../../../common/widgets/money_text.dart';
import '../../../common/widgets/photo_source_sheet.dart';
import '../../../common/widgets/state_views.dart';
import '../../../core/config/env.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/actions.dart';
import '../../../core/utils/formatters.dart';
import '../../auth/auth_controller.dart';
import '../../chat/chat_repository.dart';
import '../../favorites/favorites_controller.dart';
import '../../wallet/view/wallet_sheets.dart';
import '../../wallet/wallet_model.dart';
import '../job_model.dart';
import '../job_repository.dart';

class JobDetailPage extends ConsumerWidget {
  const JobDetailPage({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(jobDetailProvider(id));
    final s = ref.watch(stringsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(s('cat.jobs')),
        actions: [
          IconButton(
            tooltip: stringsOf(context)('common.share'),
            icon: const Icon(CupertinoIcons.share),
            onPressed: () => async.maybeWhen(
              data: (job) => shareText(
                '${job.title}\n${job.description}\n${Env.webBaseUrl}/jobs/$id',
              ),
              orElse: () {},
            ),
          ),
          if (async.value case final job?
              when (ref.watch(currentUserProvider)?.id ?? -1) == job.user?.id)
            IconButton(
              tooltip: s('job.change_status'),
              icon: const Icon(CupertinoIcons.ellipsis_circle),
              onPressed: () => _ownerMenu(context, ref, job),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FavoriteButton(kind: FavKind.job, id: id, compact: false),
            ),
        ],
      ),
      body: async.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          error: e,
          onRetry: () => ref.invalidate(jobDetailProvider(id)),
        ),
        data: (job) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final isOwner =
              (ref.watch(currentUserProvider)?.id ?? -1) == job.user?.id;
          return RefreshableListView(
            onRefresh: () => ref.refresh(jobDetailProvider(id).future),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
            children: [
              // Egasi rasmlarni pastdagi "Rasmlar" blokida boshqaradi —
              // bir xil rasm ikki marta ko'rinmasin.
              if (job.images.isNotEmpty && !isOwner) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: ImageGallery(
                    images: job.imageUrls,
                    aspectRatio: 4 / 3,
                  ),
                ),
                const SizedBox(height: 14),
              ],
              Text(
                job.title,
                style: context.texts.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Pill(
                    label: s(Job.statusKey(job.status)),
                    color: switch (job.status) {
                      'OPEN' => AppColors.success,
                      'IN_PROGRESS' => AppColors.info,
                      _ => context.muted,
                    },
                  ),
                  if (job.skillTypeName != null)
                    Pill(label: job.skillTypeName!),
                  if (job.locationName.isNotEmpty)
                    Pill(label: job.locationName, color: context.muted),
                ],
              ),
              // Ish beruvchi (backend 30.11: employerName).
              if (job.employerName?.isNotEmpty ?? false) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      CupertinoIcons.person_crop_circle_fill,
                      size: 18,
                      color: context.muted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${s('job.employer')}: ',
                      style: TextStyle(color: context.muted),
                    ),
                    Flexible(
                      child: Text(
                        job.employerName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E2822)
                      : AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      CupertinoIcons.money_dollar_circle_fill,
                      color: AppColors.primary,
                      size: 24,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${s('job.budget')}: ',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: AppFontSize.body,
                      ),
                    ),
                    if (job.price != null && job.price! > 0)
                      MoneyText.sum(
                        job.price,
                        currency: job.currency,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: AppFontSize.callout,
                          color: AppColors.primary,
                        ),
                      )
                    else
                      Text(
                        s('job.negotiable'),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: AppFontSize.body,
                          color: context.muted,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              Text(s('estate.description'), style: context.texts.titleMedium),
              const SizedBox(height: 8),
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
                  job.description.trim(),
                  style: context.texts.bodyMedium?.copyWith(
                    height: 1.55,
                    color: context.muted,
                  ),
                ),
              ),

              if (job.skills.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(s('master.skills'), style: context.texts.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: job.skills.map((e) => Pill(label: e)).toList(),
                ),
              ],

              if ((job.address ?? '').trim().isNotEmpty || job.hasGeo) ...[
                const SizedBox(height: 18),
                Text(s('estate.on_map'), style: context.texts.titleMedium),
                if ((job.address ?? '').trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    job.address!.trim(),
                    style: TextStyle(color: context.muted),
                  ),
                ],
                if (job.hasGeo) ...[
                  const SizedBox(height: 8),
                  MiniMap(lat: job.latitude!, lng: job.longitude!),
                ],
              ],
              if (!isOwner) ...[
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurface
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: context.border.withValues(alpha: 0.7),
                      width: 0.5,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        CupertinoIcons.info_circle_fill,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          s('job.safety_note'),
                          style: TextStyle(
                            fontSize: AppFontSize.caption,
                            color: context.muted,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (isOwner) ...[
                const SizedBox(height: 18),
                _OwnerPhotos(job: job),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  Icon(CupertinoIcons.eye, size: 15, color: context.muted),
                  const SizedBox(width: 4),
                  Text(
                    '${job.viewCount}',
                    style: TextStyle(
                      color: context.muted,
                      fontSize: AppFontSize.caption,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    formatDate(job.createdAt),
                    style: TextStyle(
                      color: context.muted,
                      fontSize: AppFontSize.caption,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: async.maybeWhen(
        data: (job) {
          if ((ref.watch(currentUserProvider)?.id ?? -1) == job.user?.id) {
            return OwnerBoostBar(
              target: BoostTarget.job,
              entityId: job.id,
              boostedUntil: job.boostedUntil,
              onBoosted: () => ref.invalidate(jobDetailProvider(job.id)),
            );
          }
          if (job.contactPhone.isEmpty) return null;
          return Container(
            decoration: BoxDecoration(
              color: context.cardColor,
              border: Border(
                top: BorderSide(color: context.hairline, width: 0.5),
              ),
            ),
            padding: EdgeInsets.fromLTRB(16, 12, 16, context.bottomBarPadding),
            child: Row(
              children: [
                // Ish beruvchiga yozish (ilgari faqat qo'ng'iroq bor edi).
                // Backend: chat faqat OPEN holatdagi ish uchun ochiladi.
                if (job.status == 'OPEN') ...[
                  SizedBox(
                    width: 50,
                    height: 50,
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      color: context.groupedFill,
                      borderRadius: BorderRadius.circular(14),
                      onPressed: () => _openJobChat(context, ref, job),
                      child: const Icon(
                        CupertinoIcons.chat_bubble_2_fill,
                        color: AppColors.primary,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: CupertinoButton(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        dialPhone(context, job.contactPhone);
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
                                '${s('job.respond')} · ${formatPhoneDisplay(job.contactPhone)}',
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
                ),
              ],
            ),
          );
        },
        orElse: () => null,
      ),
    );
  }
}

Future<void> _ownerMenu(BuildContext context, WidgetRef ref, Job job) async {
  final s = ref.read(stringsProvider);
  final repo = ref.read(jobRepositoryProvider);
  final action = await showCupertinoModalPopup<String>(
    context: context,
    builder: (ctx) => CupertinoActionSheet(
      title: Text(s('estate.manage')),
      actions: [
        for (final st in Job.statuses)
          if (st != job.status)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.of(ctx).pop(st),
              // "Holat: Bekor qilingan" — menyuni yopuvchi tugma bilan
              // adashtirilmasin.
              child: Text('${s('job.status_prefix')}: ${s(Job.statusKey(st))}'),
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
  try {
    if (action == 'DELETE') {
      final ok = await showCupertinoDialog<bool>(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: Text(s('job.delete_q')),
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
      await repo.delete(job.id);
      if (!context.mounted) return;
      showAppToast(context, s('job.deleted'));
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      } else {
        context.go(Routes.home);
      }
      return;
    }
    await repo.setStatus(job.id, action);
    ref.invalidate(jobDetailProvider(job.id));
    if (context.mounted) showAppToast(context, s('job.status_changed'));
  } on ApiException catch (e) {
    if (context.mounted) unawaited(showAppErrorDialog(context, e.message));
  } catch (_) {
    if (context.mounted) {
      unawaited(showAppErrorDialog(context, s('common.error')));
    }
  }
}

/// Owner-only photo manager: `POST /jobs/{id}/images`,
/// `DELETE /jobs/{id}/images/{filename}`.
class _OwnerPhotos extends ConsumerStatefulWidget {
  const _OwnerPhotos({required this.job});
  final Job job;

  @override
  ConsumerState<_OwnerPhotos> createState() => _OwnerPhotosState();
}

class _OwnerPhotosState extends ConsumerState<_OwnerPhotos> {
  static const _max = 8;
  bool _busy = false;

  Future<void> _run(Future<void> Function() task) async {
    setState(() => _busy = true);
    try {
      await task();
      ref.invalidate(jobDetailProvider(widget.job.id));
    } on ApiException catch (e) {
      if (mounted) unawaited(showAppErrorDialog(context, e.message));
    } catch (_) {
      if (mounted) {
        unawaited(
          showAppErrorDialog(
            context,
            ref.read(stringsProvider)('jobs.add_photo_failed'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _add() async {
    final s = ref.read(stringsProvider);
    final source = await pushPhotoSourcePicker(
      context,
      title: s('add_listing.add_photo'),
    );
    if (source == null) return;
    final XFile? file;
    try {
      file = await ImagePicker().pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );
    } catch (_) {
      if (mounted) {
        unawaited(
          showAppErrorDialog(context, s('add_listing.pick_image_failed')),
        );
      }
      return;
    }
    if (file == null || !mounted) return;
    final f = file;
    await _run(
      () async => ref
          .read(jobRepositoryProvider)
          .uploadImage(widget.job.id, await f.readAsBytes(), f.name),
    );
  }

  Future<void> _delete(String image) async {
    final s = ref.read(stringsProvider);
    final ok = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(s('jobs.delete_photo_q')),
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
    await _run(
      () => ref
          .read(jobRepositoryProvider)
          .deleteImage(widget.job.id, Job.fileNameOf(image)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final images = widget.job.images;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(s('jobs.photos'), style: context.texts.titleMedium),
            const SizedBox(width: 6),
            Text(
              '${images.length}/$_max',
              style: TextStyle(color: context.muted),
            ),
            const Spacer(),
            if (_busy) const CupertinoActivityIndicator(),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final img in images)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: AppNetworkImage(raw: img, width: 76, height: 76),
                  ),
                  // Server requires at least one photo — keep the last one.
                  if (images.length > 1)
                    Positioned(
                      right: 3,
                      top: 3,
                      child: GestureDetector(
                        onTap: _busy ? null : () => _delete(img),
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            CupertinoIcons.xmark,
                            size: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            if (images.length < _max)
              AppPressable(
                onTap: _busy ? null : _add,
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.35),
                    ),
                  ),
                  child: const Icon(
                    CupertinoIcons.camera_fill,
                    color: AppColors.primary,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

Future<void> _openJobChat(BuildContext context, WidgetRef ref, Job job) async {
  unawaited(HapticFeedback.lightImpact());
  if (!await ensureAuth(context, ref)) return;
  try {
    final chat = await ref.read(chatRepositoryProvider).startForJob(job.id);
    if (!context.mounted) return;
    final title = (job.employerName?.isNotEmpty ?? false)
        ? job.employerName!
        : job.title;
    unawaited(
      context.push(
        '${Routes.chat(chat.id)}?title=${Uri.encodeComponent(title)}',
      ),
    );
  } on ApiException catch (e) {
    if (context.mounted) unawaited(showAppErrorDialog(context, e.message));
  }
}
