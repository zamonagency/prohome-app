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
import '../../../core/network/api_exception.dart';
import '../../../l10n/strings.dart';
import '../auth_controller.dart';
import '../auth_repository.dart';
import 'auth_widgets.dart';

class RegisterFlowPage extends ConsumerStatefulWidget {
  const RegisterFlowPage({
    super.key,
    this.referralCode,
    this.initialPhone,
    this.fromLogin = false,
  });

  final String? referralCode;

  /// Kirish sahifasidan ochilgan: "Kirish" bosilsa yangi sahifa ochilmaydi,
  /// shunchaki orqaga qaytiladi (sahifalar ustma-ust yig'ilmasin).
  final bool fromLogin;

  /// Kirish sahifasida yozilgan raqam (faqat raqamlar, +998 siz).
  final String? initialPhone;

  @override
  ConsumerState<RegisterFlowPage> createState() => _RegisterFlowPageState();
}

class _RegisterFlowPageState extends ConsumerState<RegisterFlowPage>
    with FieldErrors {
  late final _localPhone = TextEditingController(
    text: uzPhoneFieldText(widget.initialPhone),
  );
  final _otp = TextEditingController();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  late final _referral = TextEditingController(text: widget.referralCode ?? '');

  int _step = 0;
  bool _busy = false;

  /// `/auth/verify` qaytargan bir martalik token (10 daqiqa amal qiladi).
  String? _verificationToken;
  int _secondsLeft = 0;
  Timer? _resendTimer;

  String get _fullPhone => normalizePhone('+998${_localPhone.text}');

  @override
  void dispose() {
    _resendTimer?.cancel();
    for (final c in [
      _localPhone,
      _otp,
      _first,
      _last,
      _password,
      _confirm,
      _referral,
    ]) {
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
      _otp.clear();
      setState(() {
        _verificationToken = null;
        _step = 1;
      });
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
      _otp.clear();
      _verificationToken = null;
      _startResendTimer();
    } on ApiException catch (e) {
      if (mounted) unawaited(showAppErrorDialog(context, e.message));
    }
  }

  /// Kod shu qadamning o'zida serverda tekshiriladi: noto'g'ri bo'lsa
  /// foydalanuvchi ism va parolni kiritib bo'lgandan keyin emas, darhol
  /// biladi. Sinov raqamlarining kodi 4 xonali bo'lishi mumkin.
  Future<void> _verifyOtp() async {
    final s = ref.read(stringsProvider);
    final otp = _otp.text.trim();
    if (otp.length < 4) {
      showFieldError(_otp, s('auth.enter_otp_6digits'));
      return;
    }
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final token = await ref
          .read(authControllerProvider.notifier)
          .verifyRegisterOtp(_fullPhone, otp);
      if (!mounted) return;
      setState(() {
        _verificationToken = token;
        _step = 2;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isNetwork || e.isTimeout || (e.statusCode ?? 0) >= 500) {
        unawaited(showAppErrorDialog(context, e.message));
      } else {
        _otp.clear();
        showFieldError(_otp, s('auth.otp_wrong'));
      }
    } catch (_) {
      if (mounted) unawaited(showAppErrorDialog(context, s('common.error')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _goToSecurity() {
    if (_first.text.trim().isEmpty) {
      showFieldError(_first, ref.read(stringsProvider)('auth.enter_name'));
      return;
    }
    setState(() => _step = 3);
  }

  Future<void> _finish() async {
    final s = ref.read(stringsProvider);
    final pass = _password.text;
    if (pass.isNotEmpty && pass.length < 8) {
      showFieldError(_password, s('auth.password_too_short'));
      return;
    }
    if (pass.isNotEmpty && pass != _confirm.text) {
      showFieldError(_confirm, s('auth.passwords_dont_match'));
      return;
    }
    final token = _verificationToken;
    if (token == null) {
      _backToCode(s('auth.otp_expired'));
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .register(
            phone: _fullPhone,
            verificationToken: token,
            firstName: _first.text.trim(),
            lastName: _last.text.trim(),
            password: pass.isEmpty ? null : pass,
            referralCode: _referral.text.trim().toUpperCase(),
          );
      if (mounted) context.pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      // Token muddati (10 daqiqa) o'tgan yoki allaqachon ishlatilgan —
      // yangi kod kerak.
      final text = '${e.code ?? ''} ${e.message}'.toLowerCase();
      final tokenProblem =
          const {400, 401, 403}.contains(e.statusCode) &&
          (text.contains('token') ||
              text.contains('verification') ||
              text.contains('tasdiq') ||
              text.contains('otp'));
      if (tokenProblem) {
        _backToCode(s('auth.otp_expired'));
      } else {
        unawaited(showAppErrorDialog(context, e.message));
      }
    } catch (_) {
      if (mounted) unawaited(showAppErrorDialog(context, s('common.error')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Kod qadamiga qaytaradi: eski kod va token tozalanadi, qayta yuborish
  /// darhol mumkin.
  void _backToCode(String message) {
    _resendTimer?.cancel();
    _otp.clear();
    setState(() {
      _verificationToken = null;
      _secondsLeft = 0;
      _step = 1;
    });
    showFieldError(_otp, message);
  }

  Future<void> _openLogin() async {
    if (widget.fromLogin) {
      context.pop();
      return;
    }
    final ok = await context.push<bool>(Routes.login);
    if ((ok ?? false) && mounted) context.pop(true);
  }

  void _back() {
    HapticFeedback.lightImpact();
    unawaited(Navigator.of(context).maybePop());
  }

  // Kirish sahifasidan kelgan raqam foydalanuvchi kiritgan ma'lumot emas —
  // faqat shu raqamni ko'rib chiqishda "Chiqib ketasizmi?" so'ralmaydi.
  bool _isDirty() =>
      _localPhone.text.trim() != uzPhoneFieldText(widget.initialPhone).trim() ||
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
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StepProgress(step: _step, total: 4),
        const SizedBox(height: 22),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: KeyedSubtree(
            key: ValueKey(_step),
            child: _buildStep(context, s),
          ),
        ),
      ],
    );
    return UnsavedChangesScope(
      isDirty: _isDirty,
      onBack: _stepBack,
      child: Scaffold(
        backgroundColor: context.cardColor,
        appBar: AppBar(
          backgroundColor: context.cardColor,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _back,
            child: Tooltip(
              message: _step == 0 ? s('common.close') : s('common.back'),
              child: IconTheme.merge(
                data: IconThemeData(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                child: _step == 0
                    ? const Icon(CupertinoIcons.xmark, size: 20)
                    : const BackButtonIcon(),
              ),
            ),
          ),
        ),
        body: SafeArea(
          // Butun bo'yni egallaydi: kontent bo'yicha qisqarsa, tortilganda
          // pastki qismi kesilib ko'rinardi.
          child: SizedBox.expand(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: content,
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
          confirm: _confirm,
          error: errorOf(_password),
          confirmError: errorOf(_confirm),
          onEdited: () {
            clearFieldError(_password);
            clearFieldError(_confirm);
          },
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: context.texts.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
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
  });

  final String label;
  final VoidCallback onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) =>
      AuthPrimaryButton(label: label, busy: busy, onPressed: onTap);
}

/// Qadamlar ko'rsatkichi: to'rtta chiziq, o'tilganlari yashil.
class _StepProgress extends StatelessWidget {
  const _StepProgress({required this.step, required this.total});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: 4,
              decoration: BoxDecoration(
                color: i <= step ? AppColors.primary : context.hairline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ],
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
        AuthPhoneRow(
          controller: controller,
          hint: s('auth.phone_number'),
          autofocus: true,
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
        const AuthConsentText(),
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
            color: context.groupedFill,
            borderRadius: BorderRadius.circular(18),
            border: error != null
                ? Border.all(color: AppColors.danger, width: 1.2)
                : null,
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
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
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
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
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
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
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
    required this.confirm,
    required this.busy,
    required this.onSubmit,
    this.error,
    this.confirmError,
    this.onEdited,
  });

  final AppStrings s;
  final String? error;
  final String? confirmError;
  final VoidCallback? onEdited;
  final TextEditingController password;
  final TextEditingController confirm;
  final bool busy;
  final VoidCallback onSubmit;

  @override
  State<_SecurityStep> createState() => _SecurityStepState();
}

class _SecurityStepState extends State<_SecurityStep> {
  bool _obscure = true;

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required bool error,
    required bool last,
    bool autofocus = false,
  }) {
    return AuthInputBox(
      error: error,
      padding: const EdgeInsets.only(left: 14, right: 6),
      child: Row(
        children: [
          Icon(CupertinoIcons.lock_fill, size: 20, color: context.muted),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              autofocus: autofocus,
              obscureText: _obscure,
              textInputAction: last
                  ? TextInputAction.done
                  : TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              onChanged: (_) => widget.onEdited?.call(),
              onSubmitted: last ? (_) => widget.onSubmit() : null,
              style: const TextStyle(
                fontSize: AppFontSize.callout,
                fontWeight: FontWeight.w600,
              ),
              decoration: authBareDecoration(context, hint),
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
    );
  }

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
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: widget.password,
          builder: (_, v, _) {
            final hasPassword = v.text.isNotEmpty;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _field(
                  controller: widget.password,
                  hint: widget.s('register_flow.password_hint'),
                  error: widget.error != null,
                  last: !hasPassword,
                  autofocus: true,
                ),
                FieldErrorText(widget.error),
                // Parol yozilgandagina takrorlash so'raladi (parol ixtiyoriy).
                if (hasPassword) ...[
                  const SizedBox(height: 10),
                  _field(
                    controller: widget.confirm,
                    hint: widget.s('auth.confirm_password'),
                    error: widget.confirmError != null,
                    last: true,
                  ),
                  FieldErrorText(widget.confirmError),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        _StepButton(
          label: widget.s('auth.register'),
          busy: widget.busy,
          onTap: widget.onSubmit,
        ),
      ],
    );
  }
}
