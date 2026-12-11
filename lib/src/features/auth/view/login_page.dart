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
import '../../../common/widgets/full_page.dart';
import '../../../core/config/env.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/actions.dart';
import '../../../l10n/strings.dart';
import '../apple_auth.dart';
import '../auth_controller.dart';
import '../auth_repository.dart';
import '../google_auth.dart';
import 'auth_scaffold.dart';
import 'auth_widgets.dart';
import 'pending_deletion_sheet.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> with FieldErrors {
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _usePassword = false;
  bool _obscurePassword = true;
  bool _busy = false;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  String get _fullPhone => normalizePhone('+998${_phone.text}');

  Future<void> _continue() async {
    if (!isValidPhone(_fullPhone)) {
      showFieldError(
        _phone,
        ref.read(stringsProvider)('auth.enter_phone_full'),
      );
      return;
    }
    if (_usePassword && _password.text.trim().isEmpty) {
      showFieldError(
        _password,
        ref.read(stringsProvider)('auth.enter_password'),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      if (_usePassword) {
        await ref
            .read(authControllerProvider.notifier)
            .loginWithPassword(_fullPhone, _password.text);
        if (mounted) context.pop(true);
        return;
      }
      await ref
          .read(authControllerProvider.notifier)
          .sendOtp(_fullPhone, OtpPurpose.login);
      if (!mounted) return;
      final ok = await context.push<bool>(
        '${Routes.otp}?phone=${Uri.encodeComponent(_fullPhone)}&mode=login',
      );
      if ((ok ?? false) && mounted) context.pop(true);
    } on PendingDeletionException {
      if (mounted) {
        final ok = await handlePendingDeletion(context, ref, phone: _fullPhone);
        if (ok && mounted) context.pop(true);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      // SMS bilan kirish: raqam topilmadi — ro'yxatdan o'tishni taklif qilamiz.
      if (!_usePassword && const {400, 404, 409, 422}.contains(e.statusCode)) {
        unawaited(_offerRegister(e.message));
        return;
      }
      // Backend 30.11: parol endi kamida 8 belgi. Eski 6–7 belgili parol
      // 400 qaytaradi — foydalanuvchiga tiklash yo'lini aytamiz.
      if (_usePassword && e.statusCode == 400 && _password.text.length < 8) {
        showFieldError(
          _password,
          ref.read(stringsProvider)('auth.password_old_short'),
        );
      } else {
        unawaited(showAppErrorDialog(context, e.message));
      }
    } catch (_) {
      if (mounted) {
        unawaited(
          showAppErrorDialog(
            context,
            ref.read(stringsProvider)('common.error'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Google/Apple orqali yangi hisob: profil sahifasi, telefon bo'lmasa uning
  /// ustida telefonni tasdiqlash (avval shu ko'rinadi, orqaga — profil).
  void _afterNewAccount(GoRouter router) {
    unawaited(router.push(Routes.editProfile));
    final phone = ref.read(currentUserProvider)?.phone ?? '';
    if (phone.isEmpty) unawaited(router.push(Routes.verifyPhone));
  }

  Future<void> _offerRegister(String serverMessage) async {
    final s = ref.read(stringsProvider);
    final go = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(s('auth.not_registered_title')),
        content: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text('$serverMessage\n\n${s('auth.not_registered_body')}'),
        ),
        actions: [
          CupertinoDialogAction(
            child: Text(s('common.cancel')),
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            child: Text(s('auth.register')),
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if ((go ?? false) && mounted) await _openRegister();
  }

  Future<void> _forgotPassword() async {
    final s = ref.read(stringsProvider);
    if (!isValidPhone(_fullPhone)) {
      showFieldError(_phone, s('auth.enter_phone_first'));
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .sendOtp(_fullPhone, OtpPurpose.resetPassword);
      if (!mounted) return;
      final ok = await context.push<bool>(
        '${Routes.otp}?phone=${Uri.encodeComponent(_fullPhone)}&mode=reset',
      );
      if (!mounted || ok == null) return;
      if (ok) {
        context.pop(true);
      } else {
        // Parol o'zgardi, avtomatik kirish o'xshamadi — parol rejimida qolamiz.
        _password.clear();
        _setPasswordMode(true);
      }
    } on ApiException catch (e) {
      if (mounted) unawaited(showAppErrorDialog(context, e.message));
    } catch (_) {
      if (mounted) {
        unawaited(
          showAppErrorDialog(
            context,
            ref.read(stringsProvider)('common.error'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _googleLogin() async {
    final s = ref.read(stringsProvider);
    unawaited(HapticFeedback.lightImpact());
    final String credential;
    try {
      credential = await ref.read(googleAuthServiceProvider).idToken();
    } on GoogleSignInCancelled {
      return;
    } catch (_) {
      if (mounted) {
        unawaited(showAppErrorDialog(context, s('auth.google_failed')));
      }
      return;
    }
    if (!mounted) return;
    setState(() => _busy = true);
    String? linkPassword;
    try {
      while (true) {
        try {
          final isNew = await ref
              .read(authControllerProvider.notifier)
              .loginWithGoogle(credential, accountPassword: linkPassword);
          if (!mounted) return;
          final router = GoRouter.of(context);
          context.pop(true);
          if (isNew) _afterNewAccount(router);
          return;
        } on ApiException catch (e) {
          if (e.code != 'GOOGLE_LINK_PASSWORD_REQUIRED' || !mounted) rethrow;
          if (linkPassword != null) {
            unawaited(showAppErrorDialog(context, e.message));
          }
          linkPassword = await _askLinkPassword();
          if (linkPassword == null || !mounted) return;
        }
      }
    } on PendingDeletionException {
      if (mounted) {
        final ok = await handlePendingDeletion(context, ref);
        if (ok && mounted) context.pop(true);
      }
    } on ApiException catch (e) {
      if (mounted) unawaited(showAppErrorDialog(context, e.message));
    } catch (_) {
      if (mounted) {
        unawaited(showAppErrorDialog(context, s('auth.google_failed')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _appleLogin() async {
    final s = ref.read(stringsProvider);
    unawaited(HapticFeedback.lightImpact());
    final AppleCredential credential;
    try {
      credential = await ref.read(appleAuthServiceProvider).signIn();
    } on AppleSignInCancelled {
      return;
    } catch (_) {
      if (mounted) {
        unawaited(showAppErrorDialog(context, s('auth.apple_failed')));
      }
      return;
    }
    if (!mounted) return;
    setState(() => _busy = true);
    try {
      final isNew = await ref
          .read(authControllerProvider.notifier)
          .loginWithApple(credential.toJson());
      if (!mounted) return;
      final router = GoRouter.of(context);
      context.pop(true);
      if (isNew) _afterNewAccount(router);
    } on PendingDeletionException {
      if (mounted) {
        final ok = await handlePendingDeletion(context, ref);
        if (ok && mounted) context.pop(true);
      }
    } on ApiException catch (e) {
      if (mounted) unawaited(showAppErrorDialog(context, e.message));
    } catch (_) {
      if (mounted) {
        unawaited(showAppErrorDialog(context, s('auth.apple_failed')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _askLinkPassword() async {
    final s = ref.read(stringsProvider);
    final ctrl = TextEditingController();
    final res = await showCupertinoDialog<String>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(s('auth.google_link_title')),
        content: Column(
          children: [
            const SizedBox(height: 6),
            Text(s('auth.google_link_body')),
            const SizedBox(height: 12),
            CupertinoTextField(
              controller: ctrl,
              autofocus: true,
              obscureText: true,
              autofillHints: const [AutofillHints.password],
              placeholder: s('auth.current_password'),
              onSubmitted: (v) => Navigator.of(ctx).pop(v),
            ),
          ],
        ),
        actions: [
          CupertinoDialogAction(
            child: Text(s('common.cancel')),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            child: Text(s('auth.google_link_action')),
            onPressed: () => Navigator.of(ctx).pop(ctrl.text),
          ),
        ],
      ),
    );
    ctrl.dispose();
    return (res == null || res.isEmpty) ? null : res;
  }

  Future<void> _telegramLogin() async {
    final code = await pushFullPage<String>(
      context,
      (_) => const _TelegramCodePage(),
    );
    if (code == null || code.isEmpty || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(authControllerProvider.notifier).loginWithTelegram(code);
      if (mounted) context.pop(true);
    } on PendingDeletionException {
      if (mounted) {
        final ok = await handlePendingDeletion(context, ref);
        if (ok && mounted) context.pop(true);
      }
    } on ApiException catch (e) {
      if (mounted) unawaited(showAppErrorDialog(context, e.message));
    } catch (_) {
      if (mounted) {
        unawaited(
          showAppErrorDialog(
            context,
            ref.read(stringsProvider)('common.error'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openRegister() async {
    // Kiritilgan raqamni ro'yxatdan o'tishga uzatamiz.
    final typed = _phone.text.replaceAll(RegExp(r'\D'), '');
    final ok = await context.push<bool>(
      typed.isEmpty
          ? '${Routes.registerFlow}?from=login'
          : '${Routes.registerFlow}?phone=$typed&from=login',
    );
    if ((ok ?? false) && mounted) context.pop(true);
  }

  void _setPasswordMode(bool v) {
    // Oldingi rejimdagi xato yangisiga o'tmasin.
    clearFieldErrors();
    setState(() => _usePassword = v);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final google = ref.watch(googleLoginEnabledProvider).value ?? false;
    final apple = ref.watch(appleLoginEnabledProvider).value ?? false;

    return AuthScaffold(
      leadingIcon: CupertinoIcons.xmark,
      leadingTooltip: s('common.close'),
      onLeading: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(Routes.home);
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthHeader(
            title: s('auth.welcome_title'),
            subtitle: s('auth.login_subtitle'),
          ),
          AuthPhoneRow(
            controller: _phone,
            hint: s('auth.phone_number'),
            errorText: errorOf(_phone),
            textInputAction: _usePassword
                ? TextInputAction.next
                : TextInputAction.done,
            onChanged: (_) => clearFieldError(_phone),
            onSubmitted: (_) => _usePassword ? null : _continue(),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _usePassword ? _passwordBlock(s) : const SizedBox.shrink(),
          ),
          const SizedBox(height: 12),
          AuthPrimaryButton(
            label: _usePassword ? s('auth.login') : s('auth.send_code'),
            busy: _busy,
            onPressed: _continue,
          ),
          const SizedBox(height: 10),
          AuthSecondaryButton(
            label: _usePassword
                ? s('auth.login_with_otp')
                : s('auth.login_with_password'),
            icon: _usePassword
                ? CupertinoIcons.chat_bubble_text_fill
                : CupertinoIcons.lock_fill,
            onPressed: _busy ? null : () => _setPasswordMode(!_usePassword),
          ),
          const SizedBox(height: 18),
          AuthOrDivider(label: s('auth.or')),
          const SizedBox(height: 18),
          Row(
            children: [
              // Apple qoidasi (4.8): Apple tugmasi boshqalardan kam
              // ko'rinarli bo'lmasin — birinchi o'rinda, bir xil o'lcham.
              if (apple) ...[
                Expanded(
                  child: AuthIconButton(
                    tooltip: s('auth.apple'),
                    onPressed: _busy ? null : _appleLogin,
                    child: Icon(
                      Icons.apple,
                      size: 28,
                      color: context.strongText,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              if (google) ...[
                Expanded(
                  child: AuthIconButton(
                    tooltip: s('auth.google'),
                    onPressed: _busy ? null : _googleLogin,
                    child: Image.asset(
                      'assets/images/brands/google.png',
                      width: 26,
                      height: 26,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: AuthIconButton(
                  tooltip: s('auth.telegram_code_title'),
                  onPressed: _busy ? null : _telegramLogin,
                  child: Image.asset(
                    'assets/images/brands/telegram.png',
                    width: 28,
                    height: 28,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AuthSwitchLink(
            prompt: s('auth.no_account'),
            action: s('auth.register'),
            onPressed: _openRegister,
          ),
          const SizedBox(height: 6),
          const AuthConsentText(),
        ],
      ),
    );
  }

  Widget _passwordBlock(AppStrings s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        AuthInputBox(
          error: errorOf(_password) != null,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _password,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  onChanged: (_) => clearFieldError(_password),
                  onSubmitted: (_) => _continue(),
                  style: const TextStyle(
                    fontSize: AppFontSize.callout,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: authBareDecoration(
                    context,
                    s('auth.password_hint'),
                  ),
                ),
              ),
              CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                minimumSize: const Size(44, 44),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  setState(() => _obscurePassword = !_obscurePassword);
                },
                child: Icon(
                  _obscurePassword
                      ? CupertinoIcons.eye_slash
                      : CupertinoIcons.eye,
                  size: 20,
                  color: context.muted,
                ),
              ),
            ],
          ),
        ),
        FieldErrorText(errorOf(_password)),
        Align(
          alignment: Alignment.centerRight,
          child: CupertinoButton(
            padding: const EdgeInsets.only(top: 6),
            minimumSize: const Size(44, 32),
            onPressed: _busy ? null : _forgotPassword,
            child: Text(
              s('auth.forgot_password'),
              style: TextStyle(
                color: context.primaryText,
                fontWeight: FontWeight.w600,
                fontSize: AppFontSize.footnote,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Telegram botdan kelgan kodni kiritish — kodni qaytaradi.
class _TelegramCodePage extends ConsumerStatefulWidget {
  const _TelegramCodePage();

  @override
  ConsumerState<_TelegramCodePage> createState() => _TelegramCodePageState();
}

class _TelegramCodePageState extends ConsumerState<_TelegramCodePage> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    return FullPageForm(
      title: s('auth.telegram_code_title'),
      children: [
        Text(
          s('auth.telegram_code_subtitle'),
          style: TextStyle(
            color: context.muted,
            fontSize: AppFontSize.footnote,
          ),
        ),
        const SizedBox(height: 16),
        if (Env.telegramBotUsername.isNotEmpty)
          SizedBox(
            height: 44,
            child: CupertinoButton(
              color: AppColors.telegram,
              borderRadius: BorderRadius.circular(12),
              padding: EdgeInsets.zero,
              onPressed: () {
                HapticFeedback.lightImpact();
                openUrlExternal(
                  context,
                  'https://t.me/${Env.telegramBotUsername}',
                );
              },
              child: Text(
                s('auth.telegram_open_bot'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        const SizedBox(height: 14),
        CupertinoTextField(
          controller: _code,
          autofocus: true,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          textAlign: TextAlign.center,
          placeholder: s('auth.telegram_code_hint'),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          style: const TextStyle(
            fontSize: AppFontSize.title3,
            fontWeight: FontWeight.w700,
            letterSpacing: 4,
          ),
          decoration: BoxDecoration(
            color: context.groupedFill,
            borderRadius: BorderRadius.circular(14),
          ),
          onSubmitted: (v) => Navigator.of(context).pop(v.trim()),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 48,
          child: CupertinoButton(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(14),
            padding: EdgeInsets.zero,
            onPressed: () => Navigator.of(context).pop(_code.text.trim()),
            child: Text(
              s('auth.continue'),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
