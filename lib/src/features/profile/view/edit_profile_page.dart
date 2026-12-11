import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/location_picker.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/media.dart';
import '../../auth/auth_controller.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  late final _first = TextEditingController();
  late final _last = TextEditingController();
  late int? _locationId;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    _first.text = user?.firstName ?? '';
    _last.text = user?.lastName ?? '';
    _locationId = user?.locationId;
    _first.addListener(_refresh);
    _last.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    unawaited(HapticFeedback.mediumImpact());
    setState(() => _busy = true);
    try {
      final patch = <String, dynamic>{
        'firstName': _first.text.trim(),
        'lastName': _last.text.trim(),
        if (_locationId != null) 'locationId': _locationId,
      };

      await ref.read(authControllerProvider.notifier).updateProfile(patch);
      if (!mounted) return;

      final s = ref.read(stringsProvider);
      await showCupertinoDialog(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: Text(s('common.success')),
          content: Text(s('profile.update_success')),
          actions: [
            CupertinoDialogAction(
              isDefaultAction: true,
              child: const Text('OK'),
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (mounted) unawaited(showAppErrorDialog(context, e.message));
    } catch (e) {
      if (mounted) {
        unawaited(
          showAppErrorDialog(
            context,
            '${ref.read(stringsProvider)('common.error')}: $e',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  bool _avatarBusy = false;

  Future<void> _pickAvatar() async {
    final s = ref.read(stringsProvider);
    XFile? file;
    try {
      file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1024,
        maxHeight: 1024,
      );
    } catch (_) {
      if (mounted) {
        unawaited(
          showAppErrorDialog(context, s('add_listing.pick_image_failed')),
        );
      }
      return;
    }
    if (file == null) return;
    setState(() => _avatarBusy = true);
    try {
      final bytes = await file.readAsBytes();
      await ref
          .read(authControllerProvider.notifier)
          .uploadAvatar(bytes, file.name);
      if (mounted) showAppToast(context, s('profile.avatar_updated'));
    } on ApiException catch (e) {
      if (mounted) unawaited(showAppErrorDialog(context, e.message));
    } catch (_) {
      if (mounted) unawaited(showAppErrorDialog(context, s('common.error')));
    } finally {
      if (mounted) setState(() => _avatarBusy = false);
    }
  }

  bool _isDirty() {
    final user = ref.read(currentUserProvider);
    return _first.text.trim() != (user?.firstName ?? '') ||
        _last.text.trim() != (user?.lastName ?? '') ||
        _locationId != user?.locationId;
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final user = ref.watch(currentUserProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return UnsavedChangesScope(
      isDirty: _isDirty,
      child: Scaffold(
        appBar: AppBar(title: Text(s('profile.edit'))),
        body: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Center(
              child: GestureDetector(
                onTap: _avatarBusy ? null : _pickAvatar,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withValues(alpha: 0.12),
                        border: Border.all(
                          color: context.border.withValues(alpha: 0.8),
                          width: 2,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: ClipOval(
                        child: (user?.profileImg ?? '').isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: mediaUrl(user!.profileImg),
                                width: 96,
                                height: 96,
                                fit: BoxFit.cover,
                                placeholder: (_, _) =>
                                    const CupertinoActivityIndicator(),
                                errorWidget: (_, _, _) => const Icon(
                                  CupertinoIcons.person_fill,
                                  size: 48,
                                  color: AppColors.primary,
                                ),
                              )
                            : Text(
                                user?.initials ?? 'U',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: AppFontSize.display,
                                  color: context.primaryText,
                                ),
                              ),
                      ),
                    ),
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Theme.of(context).scaffoldBackgroundColor,
                            width: 2,
                          ),
                        ),
                        child: _avatarBusy
                            ? const CupertinoActivityIndicator(
                                color: Colors.white,
                                radius: 7,
                              )
                            : const Icon(
                                CupertinoIcons.camera_fill,
                                color: Colors.white,
                                size: 15,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: CupertinoButton(
                padding: EdgeInsets.zero,
                minimumSize: const Size(44, 32),
                onPressed: _avatarBusy ? null : _pickAvatar,
                child: Text(
                  s('profile.change_photo'),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: AppFontSize.subhead,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: context.border.withValues(alpha: isDark ? 0.35 : 0.65),
                  width: 0.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s('auth.first_name'),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: AppFontSize.footnote,
                      color: context.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _first,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.givenName],
                    decoration: InputDecoration(
                      hintText: s('auth.first_name'),
                      prefixIcon: const Icon(CupertinoIcons.person, size: 20),
                    ),
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    s('auth.last_name'),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: AppFontSize.footnote,
                      color: context.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _last,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.familyName],
                    decoration: InputDecoration(
                      hintText: s('auth.last_name'),
                      prefixIcon: const Icon(CupertinoIcons.person, size: 20),
                    ),
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 14),
                  LocationField(
                    locationId: _locationId,
                    onChanged: (l) => setState(() => _locationId = l.id),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            SizedBox(
              height: 52,
              child: CupertinoButton(
                color: AppColors.primary,
                // O'zgarish bo'lmaguncha o'chiq — lekin tugma ekani bilinsin.
                disabledColor: AppColors.primary.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(16),
                padding: EdgeInsets.zero,
                onPressed: _busy || !_isDirty() ? null : _save,
                child: _busy
                    ? const CupertinoActivityIndicator(color: Colors.white)
                    : Text(
                        s('common.save'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: AppFontSize.callout,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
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
