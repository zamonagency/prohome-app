import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/constants/illustrations.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/photo_source_sheet.dart';
import '../../../common/widgets/state_views.dart';
import '../../../core/network/api_exception.dart';
import '../../masters/master_model.dart';
import '../../masters/master_repository.dart';
import '../../masters/widgets/skill_pickers.dart';
import '../../profile/view/profile_page.dart';
import '../auth_controller.dart';
import '../auth_repository.dart';
import 'auth_widgets.dart';

class BecomeMasterPage extends ConsumerStatefulWidget {
  const BecomeMasterPage({super.key});

  @override
  ConsumerState<BecomeMasterPage> createState() => _BecomeMasterPageState();
}

class _BecomeMasterPageState extends ConsumerState<BecomeMasterPage>
    with FieldErrors {
  final _phone = TextEditingController();
  final _otp = TextEditingController();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _experience = TextEditingController();
  final _salary = TextEditingController();
  final _bio = TextEditingController();
  final _referral = TextEditingController();

  SkillType? _skillType;
  final Set<int> _selectedSkillIds = {};
  bool _otpSent = false;
  bool _busy = false;

  /// Profil rasmi — server usta registratsiyasida majburiy talab qiladi.
  Uint8List? _photo;
  String? _photoName;

  Future<void> _pickPhoto() async {
    final s = ref.read(stringsProvider);
    final source = await pushPhotoSourcePicker(
      context,
      title: s('master.photo_source'),
    );
    if (source == null || !mounted) return;
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    clearFieldError(#photo);
    setState(() {
      _photo = bytes;
      _photoName = picked.name;
    });
  }

  @override
  void dispose() {
    for (final c in [
      _phone,
      _otp,
      _first,
      _last,
      _experience,
      _salary,
      _bio,
      _referral,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final s = ref.read(stringsProvider);
    final phone = normalizePhone('+998${_phone.text}');
    if (!isValidPhone(phone)) {
      showFieldError(_phone, s('become_master.enter_phone_valid'));
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .sendOtp(phone, OtpPurpose.register);
      if (mounted) setState(() => _otpSent = true);
    } on ApiException catch (e) {
      if (mounted) unawaited(showAppErrorDialog(context, e.message));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    final s = ref.read(stringsProvider);
    final authed = ref.read(isAuthenticatedProvider);
    if (!authed) {
      if (_otp.text.trim().length < 4) {
        showFieldError(_otp, s('become_master.enter_otp'));
        return;
      }
      if (_first.text.trim().isEmpty) {
        showFieldError(_first, s('become_master.enter_first_name'));
        return;
      }
      if (_last.text.trim().isEmpty) {
        showFieldError(_last, s('become_master.enter_last_name'));
        return;
      }
    }
    if (_photo == null) {
      showFieldError(#photo, s('become_master.photo_required'));
      return;
    }
    if (_skillType == null) {
      showFieldError(#skillType, s('become_master.select_specialization'));
      return;
    }
    final experience = int.tryParse(_experience.text);
    if (experience == null) {
      showFieldError(_experience, s('become_master.enter_experience'));
      return;
    }
    if (_selectedSkillIds.isEmpty) {
      showFieldError(#skills, s('become_master.select_skill'));
      return;
    }
    setState(() => _busy = true);
    try {
      if (authed) {
        await ref
            .read(authControllerProvider.notifier)
            .becomeMasterFromAccount(
              photoBytes: _photo!,
              photoName: _photoName ?? 'profile.jpg',
              experience: experience,
              skillIds: _selectedSkillIds.toList(),
              salary: num.tryParse(_salary.text),
              bio: _bio.text.trim(),
            );
      } else {
        await ref
            .read(authControllerProvider.notifier)
            .registerAsMaster(
              photoBytes: _photo!,
              photoName: _photoName ?? 'profile.jpg',
              phone: normalizePhone('+998${_phone.text}'),
              otp: _otp.text.trim(),
              firstName: _first.text.trim(),
              lastName: _last.text.trim(),
              experience: experience,
              skillTypeId: _skillType!.id,
              skillIds: _selectedSkillIds.toList(),
              salary: num.tryParse(_salary.text),
              bio: _bio.text.trim(),
              referralCode: _referral.text.trim().toUpperCase(),
            );
      }
      if (!mounted) return;
      await showCupertinoDialog(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: Text(s('become_master.congrats_title')),
          content: Text(s('become_master.congrats_body')),
          actions: [
            CupertinoDialogAction(
              isDefaultAction: true,
              child: const Text('OK'),
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      );
      if (mounted) context.pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      // Kod noto'g'ri — maydon ostida, qolganlari dialogda.
      if (e.code == 'OTP_INVALID') {
        showFieldError(_otp, s('auth.otp_wrong'));
      } else {
        unawaited(showAppErrorDialog(context, e.message));
      }
    } catch (_) {
      if (mounted) unawaited(showAppErrorDialog(context, s('common.error')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  bool _isDirty() =>
      _photo != null ||
      _skillType != null ||
      _selectedSkillIds.isNotEmpty ||
      _phone.text.trim().isNotEmpty ||
      [
        _otp,
        _first,
        _last,
        _experience,
        _salary,
        _bio,
        _referral,
      ].any((c) => c.text.trim().isNotEmpty);

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final skills = ref.watch(skillTypesProvider);
    final authed = ref.watch(isAuthenticatedProvider);
    final showForm = authed || _otpSent;
    if (ref.watch(currentUserProvider)?.isMaster ?? false) {
      return Scaffold(
        appBar: AppBar(title: Text(s('intent.become_master'))),
        body: EmptyView(
          icon: CupertinoIcons.checkmark_seal_fill,
          imagePath: CupertinoIcons.checkmark_seal_fill,
          message: s('become_master.already_master'),
          action: EmptyAction(
            label: s('home.my_master_profile_short'),
            onTap: () => openMyMasterProfile(context, ref),
          ),
        ),
      );
    }

    return UnsavedChangesScope(
      isDirty: _isDirty,
      child: Scaffold(
        appBar: AppBar(title: Text(s('intent.become_master'))),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(AppTheme.radius),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s('become_master.title'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: AppFontSize.title3,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          s('become_master.subtitle'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: AppFontSize.caption,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Icon(
                    AppIllustrations.master,
                    size: 56,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            if (!authed) ...[
              IgnorePointer(
                ignoring: _otpSent,
                child: Opacity(
                  opacity: _otpSent ? 0.6 : 1,
                  child: AuthPhoneRow(
                    controller: _phone,
                    hint: s('auth.phone_number'),
                    errorText: errorOf(_phone),
                    onChanged: (_) => clearFieldError(_phone),
                    onSubmitted: (_) => _sendOtp(),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              if (!_otpSent)
                CupertinoButton(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(14),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  onPressed: _busy ? null : _sendOtp,
                  child: _busy
                      ? const CupertinoActivityIndicator(color: Colors.white)
                      : Text(
                          s('auth.continue'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: AppFontSize.callout,
                          ),
                        ),
                ),
              if (!_otpSent) ...[
                const SizedBox(height: 12),
                const AgreementNote(),
              ],
            ],

            if (showForm) ...[
              if (!authed) ...[
                TextField(
                  controller: _otp,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  onChanged: (_) => clearFieldError(_otp),
                  maxLength: 6,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    errorText: errorOf(_otp),
                    labelText: s('auth.otp_title'),
                    counterText: '',
                    prefixIcon: const Icon(CupertinoIcons.chat_bubble_text),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _tf(
                        _first,
                        s('auth.first_name'),
                        autofill: AutofillHints.givenName,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _tf(
                        _last,
                        s('auth.last_name'),
                        autofill: AutofillHints.familyName,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _tf(_referral, s('become_master.referral_code')),
                const SizedBox(height: 10),
              ],
              _PhotoPicker(
                photo: _photo,
                title: s('become_master.photo_title'),
                hint: s('become_master.photo_hint'),
                changeLabel: s('become_master.photo_change'),
                error: errorOf(#photo),
                onTap: _busy ? null : _pickPhoto,
              ),
              const SizedBox(height: 14),
              skills.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Center(child: CupertinoActivityIndicator()),
                ),
                error: (_, _) => const SizedBox.shrink(),
                data: (list) => SkillTypeSelector(
                  s: s,
                  selected: _skillType,
                  types: list,
                  onSelected: (v) {
                    clearFieldError(#skillType);
                    setState(() {
                      _skillType = v;
                      _selectedSkillIds.clear();
                    });
                  },
                ),
              ),
              FieldErrorText(errorOf(#skillType)),
              const SizedBox(height: 12),
              if (_skillType != null)
                SkillPicker(
                  typeId: _skillType!.id,
                  selected: _selectedSkillIds,
                  onChanged: (ids) {
                    clearFieldError(#skills);
                    setState(() {
                      _selectedSkillIds
                        ..clear()
                        ..addAll(ids);
                    });
                  },
                )
              else
                SkillPickerPlaceholder(s: s),
              FieldErrorText(errorOf(#skills)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _tf(
                      _experience,
                      s('become_master.experience_years'),
                      number: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _tf(
                      _salary,
                      s('become_master.price_sum'),
                      number: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _tf(
                _bio,
                s('estate.description'),
                maxLines: 4,
                action: TextInputAction.newline,
              ),
              const SizedBox(height: 18),
              CupertinoButton(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
                padding: const EdgeInsets.symmetric(vertical: 14),
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const CupertinoActivityIndicator(color: Colors.white)
                    : Text(
                        s('auth.register'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: AppFontSize.callout,
                        ),
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _tf(
    TextEditingController c,
    String label, {
    bool number = false,
    int maxLines = 1,
    String? autofill,
    TextInputAction action = TextInputAction.next,
  }) {
    return TextField(
      controller: c,
      maxLines: maxLines,
      // Ko'p qatorli maydonda yozuv o'rtada emas, tepada tursin.
      textAlignVertical: maxLines > 1 ? TextAlignVertical.top : null,
      textInputAction: action,
      textCapitalization: number
          ? TextCapitalization.none
          : TextCapitalization.sentences,
      autofillHints: autofill == null ? null : [autofill],
      onChanged: (_) => clearFieldError(c),
      keyboardType: number
          ? TextInputType.number
          : (maxLines > 1 ? TextInputType.multiline : TextInputType.text),
      inputFormatters: number ? [FilteringTextInputFormatter.digitsOnly] : null,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: maxLines > 1,
        errorText: errorOf(c),
      ),
    );
  }
}

/// Profil rasmi tanlash bloki: dumaloq ko'rinish, sarlavha, izoh va
/// "Almashtirish". Rasm bo'lmasa kamera belgisi.
class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({
    required this.photo,
    required this.title,
    required this.hint,
    required this.changeLabel,
    required this.onTap,
    this.error,
  });

  final Uint8List? photo;
  final String title;
  final String hint;
  final String changeLabel;
  final String? error;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasError = error != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPressable(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.groupedFill,
              borderRadius: BorderRadius.circular(18),
              border: hasError
                  ? Border.all(color: AppColors.danger, width: 1.2)
                  : null,
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                  backgroundImage: photo == null ? null : MemoryImage(photo!),
                  child: photo == null
                      ? const Icon(
                          CupertinoIcons.camera_fill,
                          color: AppColors.primary,
                          size: 26,
                        )
                      : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$title *',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: AppFontSize.subhead,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        photo == null ? hint : changeLabel,
                        style: TextStyle(
                          color: photo == null
                              ? context.muted
                              : context.primaryText,
                          fontSize: AppFontSize.footnote,
                          fontWeight: photo == null
                              ? FontWeight.w400
                              : FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  CupertinoIcons.chevron_right,
                  size: 16,
                  color: context.muted,
                ),
              ],
            ),
          ),
        ),
        FieldErrorText(error),
      ],
    );
  }
}
