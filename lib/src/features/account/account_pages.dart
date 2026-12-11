import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/settings_controller.dart';
import '../../app/theme.dart';
import '../../common/widgets/common.dart';
import '../../common/widgets/state_views.dart';
import '../../core/network/api_exception.dart';
import '../../core/utils/formatters.dart';
import '../jobs/job_repository.dart';
import '../ratings/rating_repository.dart';
import '../realestate/real_estate_repository.dart';
import 'account_repository.dart';

class _Card extends StatelessWidget {
  const _Card({required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(
        color: context.border.withValues(alpha: context.isDark ? 0.35 : 0.65),
        width: 0.5,
      ),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: const EdgeInsets.all(14), child: child),
    ),
  );
}

Widget _asyncList<T>({
  required AsyncValue<List<T>> value,
  required VoidCallback onRetry,
  required Widget empty,
  required Widget Function(T) item,
  Future<void> Function()? onRefresh,
}) => value.when(
  loading: () => const LoadingView(),
  error: (e, _) => ErrorView(error: e, onRetry: onRetry),
  data: (list) => list.isEmpty
      ? empty
      : RefreshIndicator.adaptive(
          onRefresh: onRefresh ?? () async => onRetry(),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) => item(list[i]),
          ),
        ),
);

class BlockedUsersPage extends ConsumerWidget {
  const BlockedUsersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(s('account.blocked'))),
      body: _asyncList<BlockedUser>(
        value: ref.watch(blockedUsersProvider),
        onRetry: () => ref.invalidate(blockedUsersProvider),
        empty: EmptyView(
          icon: CupertinoIcons.hand_raised,
          message: s('account.blocked_empty'),
        ),
        item: (b) => _Card(
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.danger.withValues(alpha: 0.12),
                child: Text(
                  b.name.isNotEmpty ? b.name[0].toUpperCase() : '?',
                  style: const TextStyle(color: AppColors.danger),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      b.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    if (b.phone != null && b.phone != b.name)
                      Text(
                        b.phone!,
                        style: TextStyle(
                          color: context.muted,
                          fontSize: AppFontSize.footnote,
                        ),
                      ),
                  ],
                ),
              ),
              CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                onPressed: () async {
                  try {
                    await ref.read(accountRepositoryProvider).unblock(b.userId);
                    ref.invalidate(blockedUsersProvider);
                  } on ApiException catch (e) {
                    if (context.mounted) {
                      unawaited(showAppErrorDialog(context, e.message));
                    }
                  }
                },
                child: Text(
                  s('account.unblock'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<bool> toggleBlockUser(
  BuildContext context,
  WidgetRef ref, {
  required int userId,
  required String name,
}) async {
  final s = ref.read(stringsProvider);
  final repo = ref.read(accountRepositoryProvider);
  final list = await ref
      .read(blockedUsersProvider.future)
      .catchError((_) => <BlockedUser>[]);
  final isBlocked = list.any((b) => b.userId == userId);
  if (!context.mounted) return false;
  final ok = await showCupertinoDialog<bool>(
    context: context,
    builder: (c) => CupertinoAlertDialog(
      title: Text(
        isBlocked
            ? s('account.unblock_q').replaceAll('{name}', name)
            : s('account.block_q').replaceAll('{name}', name),
      ),
      content: isBlocked
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(s('account.block_body')),
            ),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.pop(c, false),
          child: Text(s('common.cancel')),
        ),
        CupertinoDialogAction(
          isDestructiveAction: !isBlocked,
          onPressed: () => Navigator.pop(c, true),
          child: Text(isBlocked ? s('account.unblock') : s('account.block')),
        ),
      ],
    ),
  );
  if (ok != true) return false;
  try {
    unawaited(HapticFeedback.mediumImpact());
    if (isBlocked) {
      await repo.unblock(userId);
    } else {
      await repo.block(userId);
    }
    ref.invalidate(blockedUsersProvider);
    return true;
  } on ApiException catch (e) {
    if (context.mounted) unawaited(showAppErrorDialog(context, e.message));
    return false;
  }
}

/// Bir xil modelning eski ulanishlari (qayta o'rnatish, qayta kirish) bitta
/// qatorga yig'iladi. Shu qurilma har doim alohida va birinchi turadi.
@visibleForTesting
List<List<ActiveDevice>> groupDevices(
  List<ActiveDevice> devices,
  bool Function(ActiveDevice) isCurrent,
) {
  final current = <List<ActiveDevice>>[];
  final groups = <String, List<ActiveDevice>>{};
  for (final d in devices) {
    if (isCurrent(d)) {
      current.add([d]);
      continue;
    }
    final model = d.model?.trim() ?? '';
    // Modeli noma'lum qurilmalar birlashtirilmaydi: ular boshqa-boshqa
    // telefon bo'lishi mumkin.
    final key = model.isEmpty ? '#${d.id}' : '${d.platform}|$model';
    (groups[key] ??= []).add(d);
  }
  for (final g in groups.values) {
    g.sort(
      (a, b) =>
          (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
    );
  }
  return [...current, ...groups.values];
}

class DevicesPage extends ConsumerWidget {
  const DevicesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final myToken = ref.watch(_currentFcmTokenProvider).value;
    final others = (ref.watch(activeDevicesProvider).value ?? const [])
        .where((d) => !_isCurrentDevice(d, myToken))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(s('account.devices')),
        actions: [
          if (others.isNotEmpty)
            IconButton(
              tooltip: s('account.remove_others'),
              icon: const Icon(
                CupertinoIcons.xmark_shield,
                color: AppColors.danger,
              ),
              onPressed: () async {
                final ok = await showCupertinoDialog<bool>(
                  context: context,
                  builder: (c) => CupertinoAlertDialog(
                    title: Text(s('account.remove_others')),
                    content: Text(
                      s(
                        'account.remove_others_body',
                      ).replaceAll('{n}', '${others.length}'),
                    ),
                    actions: [
                      CupertinoDialogAction(
                        onPressed: () => Navigator.pop(c, false),
                        child: Text(s('common.cancel')),
                      ),
                      CupertinoDialogAction(
                        isDestructiveAction: true,
                        onPressed: () => Navigator.pop(c, true),
                        child: Text(s('common.delete')),
                      ),
                    ],
                  ),
                );
                if (ok != true) return;
                final repo = ref.read(accountRepositoryProvider);
                for (final d in others) {
                  try {
                    await repo.removeDevice(d.id);
                  } catch (_) {}
                }
                ref.invalidate(activeDevicesProvider);
              },
            ),
        ],
      ),
      body: _asyncList<List<ActiveDevice>>(
        value: ref
            .watch(activeDevicesProvider)
            .whenData(
              (l) => groupDevices(l, (d) => _isCurrentDevice(d, myToken)),
            ),
        onRetry: () => ref.invalidate(activeDevicesProvider),
        empty: EmptyView(
          icon: CupertinoIcons.device_phone_portrait,
          message: s('account.devices_empty'),
        ),
        item: (group) {
          final d = group.first;
          final (icon, platformLabel) = switch (d.platform) {
            'IOS' => (CupertinoIcons.device_phone_portrait, 'iPhone'),
            'ANDROID' => (CupertinoIcons.device_phone_portrait, 'Android'),
            'WEB' => (CupertinoIcons.globe, 'Web'),
            _ => (CupertinoIcons.device_laptop, d.platform),
          };
          final label = (d.model?.trim().isNotEmpty ?? false)
              ? d.model!.trim()
              : platformLabel;
          return _Card(
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              label,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (_isCurrentDevice(d, myToken)) ...[
                            const SizedBox(width: 8),
                            Pill(
                              label: s('account.this_device'),
                              color: AppColors.success,
                              dense: true,
                            ),
                          ],
                        ],
                      ),
                      if (d.createdAt != null)
                        Text(
                          '${group.length > 1 ? s('account.device_sessions').replaceAll('{n}', '${group.length}') : s('account.device_since')} ${formatDateTime(d.createdAt?.toIso8601String())}',
                          style: TextStyle(
                            color: context.muted,
                            fontSize: AppFontSize.footnote,
                          ),
                        ),
                    ],
                  ),
                ),
                if (!_isCurrentDevice(d, myToken))
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(44, 44),
                    onPressed: () async {
                      final ok = await showCupertinoDialog<bool>(
                        context: context,
                        builder: (c) => CupertinoAlertDialog(
                          title: Text(s('account.remove_device_q')),
                          content: Text(s('account.remove_device_body')),
                          actions: [
                            CupertinoDialogAction(
                              onPressed: () => Navigator.pop(c, false),
                              child: Text(s('common.cancel')),
                            ),
                            CupertinoDialogAction(
                              isDestructiveAction: true,
                              onPressed: () => Navigator.pop(c, true),
                              child: Text(s('common.delete')),
                            ),
                          ],
                        ),
                      );
                      if (ok != true) return;
                      try {
                        final repo = ref.read(accountRepositoryProvider);
                        for (final x in group) {
                          await repo.removeDevice(x.id);
                        }
                        ref.invalidate(activeDevicesProvider);
                      } on ApiException catch (e) {
                        if (context.mounted) {
                          unawaited(showAppErrorDialog(context, e.message));
                        }
                      }
                    },
                    child: const Icon(
                      CupertinoIcons.trash,
                      color: AppColors.danger,
                      size: 20,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class MyBoostsPage extends ConsumerWidget {
  const MyBoostsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(s('account.boosts'))),
      body: _asyncList<ActiveBoost>(
        value: ref.watch(myBoostsProvider),
        onRetry: () => ref.invalidate(myBoostsProvider),
        empty: EmptyView(
          icon: CupertinoIcons.bolt,
          message: s('account.boosts_empty'),
          action: EmptyAction(
            label: s('wallet.my_listings'),
            onTap: () => context.push('${Routes.estates}?mine=1'),
          ),
        ),
        item: (b) {
          final (icon, label, route) = switch (b.entityType) {
            'REAL_ESTATE' => (
              CupertinoIcons.house_fill,
              s('account.boost_estate'),
              Routes.estate(b.entityId),
            ),
            'JOB' => (
              CupertinoIcons.briefcase_fill,
              s('account.boost_job'),
              Routes.job(b.entityId),
            ),
            'MASTER' => (
              CupertinoIcons.wrench_fill,
              s('account.boost_master'),
              Routes.master(b.entityId),
            ),
            'NEWS' => (
              CupertinoIcons.news_solid,
              s('account.boost_news'),
              Routes.newsItem(b.entityId),
            ),
            _ => (CupertinoIcons.play_rectangle_fill, 'Reels', null),
          };
          final progress = b.days > 0
              ? (b.daysLeft / b.days).clamp(0.0, 1.0)
              : 0.0;
          return _Card(
            onTap: route == null ? null : () => context.push(route),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: AppColors.accent, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _BoostTitle(
                        boost: b,
                        // Usta reklamasi — foydalanuvchining o'z profili:
                        // texnik "#21" o'rniga tushunarli nom.
                        fallback: b.entityType == 'MASTER'
                            ? s('profile.my_master_profile')
                            : '$label #${b.entityId}',
                      ),
                    ),
                    Text(
                      b.daysLeft == 0
                          ? s('account.boost_last_day')
                          : s(
                              'account.boost_days_left',
                            ).replaceAll('{n}', '${b.daysLeft}'),
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    color: AppColors.accent,
                    backgroundColor: AppColors.accent.withValues(alpha: 0.15),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${b.days} ${s('account.days')} · ${s('account.until')} ${formatDate(b.expiresAt?.toIso8601String())}',
                  style: TextStyle(
                    color: context.muted,
                    fontSize: AppFontSize.caption,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

final _myReviewsProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(ratingRepositoryProvider).mineRaw(),
);

class MyReviewsPage extends ConsumerWidget {
  const MyReviewsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(s('account.my_reviews'))),
      body: _asyncList<Map<String, dynamic>>(
        value: ref.watch(_myReviewsProvider),
        onRetry: () => ref.invalidate(_myReviewsProvider),
        empty: EmptyView(
          icon: CupertinoIcons.star,
          message: s('account.my_reviews_empty'),
          action: EmptyAction(
            label: s('chat.find_masters'),
            onTap: () => context.push(Routes.masters),
          ),
        ),
        item: (r) {
          final id = int.tryParse('${r['id']}') ?? 0;
          final rating = int.tryParse('${r['rating'] ?? 0}') ?? 0;
          final master = r['master'] is Map
              ? Map<String, dynamic>.from(r['master'])
              : const <String, dynamic>{};
          final mu = master['user'] is Map
              ? Map<String, dynamic>.from(master['user'])
              : const <String, dynamic>{};
          final masterId = int.tryParse(
            '${master['id'] ?? r['masterId'] ?? ''}',
          );
          final name = [
            mu['firstName'],
            mu['lastName'],
          ].where((e) => e != null && '$e'.trim().isNotEmpty).join(' ');
          return _Card(
            onTap: masterId == null
                ? null
                : () => context.push(Routes.master(masterId)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name.isNotEmpty ? name : s('account.master'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    for (var i = 1; i <= 5; i++)
                      Icon(
                        i <= rating
                            ? CupertinoIcons.star_fill
                            : CupertinoIcons.star,
                        size: 15,
                        color: AppColors.amber,
                      ),
                  ],
                ),
                if ('${r['comment'] ?? ''}'.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text('${r['comment']}'),
                ],
                Row(
                  children: [
                    Text(
                      formatDate(r['createdAt']?.toString()),
                      style: TextStyle(
                        color: context.muted,
                        fontSize: AppFontSize.caption,
                      ),
                    ),
                    const Spacer(),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(32, 32),
                      onPressed: () async {
                        final ok = await showCupertinoDialog<bool>(
                          context: context,
                          builder: (c) => CupertinoAlertDialog(
                            title: Text(s('account.delete_review_q')),
                            actions: [
                              CupertinoDialogAction(
                                onPressed: () => Navigator.pop(c, false),
                                child: Text(s('common.cancel')),
                              ),
                              CupertinoDialogAction(
                                isDestructiveAction: true,
                                onPressed: () => Navigator.pop(c, true),
                                child: Text(s('common.delete')),
                              ),
                            ],
                          ),
                        );
                        if (ok != true) return;
                        try {
                          await ref.read(ratingRepositoryProvider).delete(id);
                          ref.invalidate(_myReviewsProvider);
                        } on ApiException catch (e) {
                          if (context.mounted) {
                            unawaited(showAppErrorDialog(context, e.message));
                          }
                        }
                      },
                      child: const Icon(
                        CupertinoIcons.trash,
                        size: 18,
                        color: AppColors.danger,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

final _currentFcmTokenProvider = FutureProvider.autoDispose<String?>((
  ref,
) async {
  try {
    // ignore: deprecated_member_use
    return await FirebaseMessaging.instance.getToken();
  } catch (_) {
    return null;
  }
});

bool _isCurrentDevice(ActiveDevice d, String? token) {
  final preview = d.tokenPreview?.replaceAll('.', '').replaceAll('…', '');
  if (token == null || preview == null || preview.length < 4) return false;
  return token.endsWith(preview) || token.startsWith(preview);
}

/// `my-boosts` faqat id beradi — nomini e'lon/ishning o'zidan olamiz
/// (`byId`, ko'rishlar soniga qo'shilmaydi). O'chirilgan bo'lsa belgilaymiz.
final _boostTitleProvider = FutureProvider.autoDispose
    .family<String?, (String, int)>((ref, key) async {
      final (type, id) = key;
      try {
        return switch (type) {
          'REAL_ESTATE' =>
            (await ref.read(realEstateRepositoryProvider).byId(id)).title,
          'JOB' => (await ref.read(jobRepositoryProvider).byId(id)).title,
          _ => null,
        };
      } on ApiException catch (e) {
        if (e.statusCode == 404) return '';
        return null;
      }
    });

class _BoostTitle extends ConsumerWidget {
  const _BoostTitle({required this.boost, required this.fallback});
  final ActiveBoost boost;
  final String fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    // Server nomni o'zi beradi; bo'lmasa (eski javob) e'londan olamiz.
    final title = (boost.title?.isNotEmpty ?? false)
        ? boost.title
        : ref
              .watch(_boostTitleProvider((boost.entityType, boost.entityId)))
              .value;
    final text = switch (title) {
      null => fallback,
      '' => '$fallback · ${s('account.boost_deleted')}',
      final t => t,
    };
    return Text(
      text,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontWeight: FontWeight.w700,
        color: title == '' ? context.muted : null,
      ),
    );
  }
}
