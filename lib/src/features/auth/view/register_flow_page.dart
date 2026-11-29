import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/common.dart';
import '../../../core/config/env.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/actions.dart';
import '../../../l10n/strings.dart';
import '../auth_controller.dart';
import '../auth_repository.dart';
import 'auth_widgets.dart';

class RegisterFlowPage extends ConsumerStatefulWidget {
  const RegisterFlowPage({super.key, this.referralCode, this.initialPhone});

  final String? referralCode;

  /// Kirish sahifasida yozilgan raqam (faqat raqamlar, +998 siz).
  final String? initialPhone;

  @override
  ConsumerState<RegisterFlowPage> createState() => _RegisterFlowPageState();
}

class _RegisterFlowPageState extends ConsumerState<RegisterFlowPage>
    with FieldErrors {
  late final _localPhone = TextEditingController(
    text: widget.initialPhone ?? '',
  );
  final _otp = TextEditingController();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _password = TextEditingController();
  late final _referral = TextEditingController(text: widget.referralCode ?? '');

  int _step = 0;
  bool _busy = false;
  int _secondsLeft = 0;
  Timer? _resendTimer;

  String get _fullPhone => normalizePhone('+998${_localPhone.text}');

  @override
  void dispose() {
    _resendTimer?.cancel();
    for (final c in [_localPhone, _otp, _first, _last, _password, _referral]) {
      c.dispose();
    }
    super.dispose();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _secondsLeft = 60);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  Future<void> _sendOtp() async {
    if (!isValidPhone(_fullPhone)) {
      showFieldError(
        _localPhone,
        ref.read(stringsProvider)('auth.enter_phone_full'),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .sendOtp(_fullPhone, OtpPurpose.register);
      if (!mounted) return;
      setState(() => _step = 1);
      _startResendTimer();
    } on ApiException catch (e) {
      if (mounted) unawaited(showAppErrorDialog(context, e.message));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resendOtp() async {
    try {
      await ref
          .read(authControllerProvider.notifier)
          .sendOtp(_fullPhone, OtpPurpose.register);
      _startResendTimer();
    } on ApiException catch (e) {
      if (mounted) unawaited(showAppErrorDialog(context, e.message));
    }
  }

  void _verifyOtp() {
    if (_otp.text.trim().length != 6) {
      showFieldError(_otp, ref.read(stringsProvider)('auth.enter_otp_6digits'));
      return;
    }
    setState(() => _step = 2);
  }

  void _goToSecurity() {
    if (_first.text.trim().isEmpty) {
      showFieldError(_first, ref.read(stringsProvider)('auth.enter_name'));
      return;
    }
    setState(() => _step = 3);
  }

  Future<void> _finish() async {
    final pass = _password.text;
    if (pass.isNotEmpty && pass.length < 8) {
      showFieldError(
        _password,
        ref.read(stringsProvider)('auth.password_too_short'),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .register(
            phone: _fullPhone,
            otp: _otp.text.trim(),
            firstName: _first.text.trim(),
            lastName: _last.text.trim(),
            password: _password.text.isEmpty ? null : _password.text,
            referralCode: _referral.text.trim().toUpperCase(),
          );
      if (mounted) context.pop(true);
    } on ApiException catch (e) {
      final otpError = e.message.toUpperCase().contains('OTP');
      if (!mounted) return;
      if (otpError) {
        setState(() => _step = 1);
        showFieldError(_otp, e.message);
      } else {
        unawaited(showAppErrorDialog(context, e.message));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openLogin() async {
    final ok = await context.push<bool>(Routes.login);
    if ((ok ?? false) && mounted) context.pop(true);
  }

  void _back() {
    HapticFeedback.lightImpact();
    unawaited(Navigator.of(context).maybePop());
  }

  bool _isDirty() =>
      _localPhone.text.trim().isNotEmpty ||
      _first.text.trim().isNotEmpty ||
      _last.text.trim().isNotEmpty;

  bool _stepBack() {
    if (_step == 0) return false;
    setState(() => _step--);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    return UnsavedChangesScope(
      isDirty: _isDirty,
      onBack: _stepBack,
      child: Scaffold(
        appBar: AppBar(
          leading: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _back,
            child: Tooltip(
              message: s('common.back'),
              child: const Icon(CupertinoIcons.chevron_back, size: 24),
            ),
          ),
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: KeyedSubtree(
                  key: ValueKey(_step),
                  child: _buildStep(context, s),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep(BuildContext context, AppStrings s) {
    switch (_step) {
      case 0:
        return _PhoneStep(
          s: s,
          controller: _localPhone,
          error: errorOf(_localPhone),
          onEdited: () => clearFieldError(_localPhone),
          busy: _busy,
          onSubmit: _sendOtp,
          onLoginTap: _openLogin,
        );
      case 1:
        return _OtpStep(
          s: s,
          controller: _otp,
          error: errorOf(_otp),
          onEdited: () => clearFieldError(_otp),
          phone: _fullPhone,
          busy: _busy,
          secondsLeft: _secondsLeft,
          onSubmit: _verifyOtp,
          onResend: _resendOtp,
        );
      case 2:
        return _InfoStep(
          s: s,
          first: _first,
          last: _last,
          referral: _referral,
          error: errorOf(_first),
          onEdited: () => clearFieldError(_first),
          onSubmit: _goToSecurity,
        );
      default:
        return _SecurityStep(
          s: s,
          password: _password,
          error: errorOf(_password),
          onEdited: () => clearFieldError(_password),
          busy: _busy,
          onSubmit: _finish,
        );
    }
  }
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: context.texts.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: context.muted,
            fontSize: AppFontSize.subhead,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.label,
    required this.onTap,
    this.busy = false,
    this.icon = CupertinoIcons.arrow_right,
  });

  final String label;
  final VoidCallback? onTap;
  final bool busy;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: CupertinoButton(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
        padding: EdgeInsets.zero,
        onPressed: busy
            ? null
            : () {
                HapticFeedback.mediumImpact();
                onTap?.call();
              },
        child: busy
            ? const CupertinoActivityIndicator(color: Colors.white, radius: 11)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: AppFontSize.callout,
                      letterSpacing: -0.3,
                    ),
                  ),
                  if (icon != null) ...[
                    const SizedBox(width: 8),
                    Icon(icon, color: Colors.white, size: 18),
                  ],
                ],
              ),
      ),
    );
  }
}

class _PhoneStep extends StatelessWidget {
  const _PhoneStep({
    required this.s,
    required this.controller,
    required this.busy,
    required this.onSubmit,
    required this.onLoginTap,
    this.error,
    this.onEdited,
  });

  final AppStrings s;
  final TextEditingController controller;
  final String? error;
  final VoidCallback? onEdited;
  final bool busy;
  final VoidCallback onSubmit;
  final VoidCallback onLoginTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepHeader(
          title: s('register_flow.create_account_title'),
          subtitle: s('register_flow.create_account_subtitle'),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            s('auth.phone'),
            style: TextStyle(
              color: context.muted,
              fontSize: AppFontSize.footnote,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ApplePhoneField(
          controller: controller,
          errorText: error,
          onChanged: (_) => onEdited?.call(),
          onSubmitted: (_) => onSubmit(),
        ),
        const SizedBox(height: 20),
        _StepButton(
          label: s('register_flow.send_code'),
          busy: busy,
          onTap: onSubmit,
        ),
        const SizedBox(height: 12),
        // Ro'yxatdan o'tish shartlarga rozilik bilan — havolalar ochiladi.
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              s('auth.agree_prefix'),
              style: TextStyle(
                color: context.muted,
                fontSize: AppFontSize.caption,
              ),
            ),
            GestureDetector(
              onTap: () => openUrlExternal(context, '${Env.webBaseUrl}/terms'),
              child: Text(
                s('profile.terms'),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: AppFontSize.caption,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              s('auth.agree_and'),
              style: TextStyle(
                color: context.muted,
                fontSize: AppFontSize.caption,
              ),
            ),
            GestureDetector(
              onTap: () =>
                  openUrlExternal(context, '${Env.webBaseUrl}/privacy'),
              child: Text(
                s('profile.privacy'),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: AppFontSize.caption,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              s('auth.agree_suffix'),
              style: TextStyle(
                color: context.muted,
                fontSize: AppFontSize.caption,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              s('auth.has_account'),
              style: TextStyle(
                color: context.muted,
                fontSize: AppFontSize.subhead,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 4),
            CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              onPressed: () {
                HapticFeedback.lightImpact();
                onLoginTap();
              },
              child: Text(
                s('auth.login'),
                style: TextStyle(
                  color: context.primaryText,
                  fontWeight: FontWeight.w700,
                  fontSize: AppFontSize.subhead,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OtpStep extends StatelessWidget {
  const _OtpStep({
    required this.s,
    required this.controller,
    required this.phone,
    required this.busy,
    required this.secondsLeft,
    required this.onSubmit,
    required this.onResend,
    this.error,
    this.onEdited,
  });

  final AppStrings s;
  final TextEditingController controller;
  final String? error;
  final VoidCallback? onEdited;
  final String phone;
  final bool busy;
  final int secondsLeft;
  final VoidCallback onSubmit;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepHeader(
          title: s('auth.otp_title'),
          subtitle: s(
            'register_flow.otp_subtitle',
          ).replaceAll('{phone}', prettyPhone(phone)),
        ),
        ApplePinInput(
          controller: controller,
          onChanged: (_) => onEdited?.call(),
          onCompleted: (_) => onSubmit(),
        ),
        FieldErrorText(error),
        const SizedBox(height: 24),
        _StepButton(label: s('auth.continue'), busy: busy, onTap: onSubmit),
        const SizedBox(height: 18),
        Center(
          child: secondsLeft > 0
              ? Text(
                  s(
                    'register_flow.resend_code_timer',
                  ).replaceAll('{sec}', secondsLeft.toString().padLeft(2, '0')),
                  style: TextStyle(
                    color: context.muted,
                    fontSize: AppFontSize.footnote,
                    fontWeight: FontWeight.w500,
                  ),
                )
              : CupertinoButton(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    onResend();
                  },
                  child: Text(
                    s('auth.otp_resend'),
                    style: TextStyle(
                      color: context.primaryText,
                      fontWeight: FontWeight.w700,
                      fontSize: AppFontSize.subhead,
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _InfoStep extends StatelessWidget {
  const _InfoStep({
    required this.s,
    required this.first,
    required this.last,
    required this.referral,
    required this.onSubmit,
    this.error,
    this.onEdited,
  });

  final AppStrings s;
  final String? error;
  final VoidCallback? onEdited;
  final TextEditingController first;
  final TextEditingController last;
  final TextEditingController referral;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepHeader(
          title: s('register_flow.info_title'),
          subtitle: s('register_flow.info_subtitle'),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: error != null ? AppColors.danger : (context.hairline),
              width: error != null ? 1.2 : 0.8,
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: first,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.givenName],
                  onChanged: (_) => onEdited?.call(),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    labelText: s('auth.first_name'),
                    labelStyle: TextStyle(color: context.muted),
                    filled: false,
                    border: InputBorder.none,
                    prefixIcon: const Icon(CupertinoIcons.person),
                  ),
                ),
              ),
              Divider(height: 0.5, indent: 52, color: context.hairline),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: last,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.familyName],
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    labelText: s('auth.last_name'),
                    labelStyle: TextStyle(color: context.muted),
                    filled: false,
                    border: InputBorder.none,
                    prefixIcon: const Icon(CupertinoIcons.person_2),
                  ),
                ),
              ),
              Divider(height: 0.5, indent: 52, color: context.hairline),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: referral,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => onSubmit(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                  decoration: InputDecoration(
                    labelText: s('become_master.referral_code'),
                    labelStyle: TextStyle(color: context.muted),
                    filled: false,
                    border: InputBorder.none,
                    prefixIcon: const Icon(
                      CupertinoIcons.gift_fill,
                      color: AppColors.accent,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        FieldErrorText(error),
        const SizedBox(height: 24),
        _StepButton(label: s('auth.continue'), onTap: onSubmit),
      ],
    );
  }
}

class _SecurityStep extends StatefulWidget {
  const _SecurityStep({
    required this.s,
    required this.password,
    required this.busy,
    required this.onSubmit,
    this.error,
    this.onEdited,
  });

  final AppStrings s;
  final String? error;
  final VoidCallback? onEdited;
  final TextEditingController password;
  final bool busy;
  final VoidCallback onSubmit;

  @override
  State<_SecurityStep> createState() => _SecurityStepState();
}

class _SecurityStepState extends State<_SecurityStep> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepHeader(
          title: widget.s('register_flow.security_title'),
          subtitle: widget.s('register_flow.security_subtitle'),
        ),
        Container(
          height: 56,
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.error != null
                  ? AppColors.danger
                  : (context.hairline),
              width: widget.error != null ? 1.2 : 0.8,
            ),
          ),
          padding: const EdgeInsets.only(left: 14, right: 6),
          child: Row(
            children: [
              Icon(CupertinoIcons.lock_fill, size: 20, color: context.muted),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: widget.password,
                  autofocus: true,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  onChanged: (_) => widget.onEdited?.call(),
                  onSubmitted: (_) => widget.onSubmit(),
                  style: const TextStyle(
                    fontSize: AppFontSize.callout,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    hintText: widget.s('register_flow.password_hint'),
                  ),
                ),
              ),
              CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: const Size(44, 44),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  setState(() => _obscure = !_obscure);
                },
                child: Icon(
                  _obscure ? CupertinoIcons.eye_slash : CupertinoIcons.eye,
                  size: 20,
                  color: context.muted,
                ),
              ),
            ],
          ),
        ),
        FieldErrorText(widget.error),
        const SizedBox(height: 24),
        _StepButton(
          label: widget.s('auth.register'),
          icon: CupertinoIcons.checkmark,
          busy: widget.busy,
          onTap: widget.onSubmit,
        ),
      ],
    );
  }
}
