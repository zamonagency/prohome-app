part of 'master_detail_page.dart';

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
                  fontSize: AppFontSize.subhead,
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
                            fontSize: AppFontSize.caption,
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
      unawaited(showAppErrorDialog(context, e.message));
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
                    fontSize: AppFontSize.subhead,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  s('master.profile_hidden_hint'),
                  style: TextStyle(
                    fontSize: AppFontSize.caption,
                    color: context.muted,
                  ),
                ),
              ],
            ),
          ),
          CupertinoSwitch(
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
      await ref.read(masterRepositoryProvider).setFree(widget.master.id, val);
      ref.invalidate(masterDetailProvider(widget.master.id));
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isFree = !val);
      unawaited(showAppErrorDialog(context, e.message));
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
                    fontSize: AppFontSize.subhead,
                    color: _isFree ? AppColors.primary : AppColors.danger,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  s('master.profile_subtitle'),
                  style: TextStyle(
                    fontSize: AppFontSize.caption,
                    color: context.muted,
                  ),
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

Future<void> _withProgress(
  BuildContext context,
  WidgetRef ref,
  Master master,
  Future<void> Function() action,
) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  unawaited(
    showCupertinoDialog<void>(
      context: context,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(child: CupertinoActivityIndicator(radius: 16)),
      ),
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
    return AppPressable(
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
    return AppPressable(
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
                fontSize: AppFontSize.caption,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
