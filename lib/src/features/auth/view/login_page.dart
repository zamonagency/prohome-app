import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/common.dart';
import '../../../core/config/env.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/actions.dart';
import '../apple_auth.dart';
import '../auth_controller.dart';
import '../auth_repository.dart';
import '../google_auth.dart';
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
      if ((ok ?? false) && mounted) context.pop(true);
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
          if (isNew) unawaited(router.push(Routes.editProfile));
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
      if (isNew) unawaited(router.push(Routes.editProfile));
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
    final s = ref.read(stringsProvider);
    final codeCtrl = TextEditingController();
    final code = await showModalBottomSheet<String>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s('auth.telegram_code_title'),
                style: const TextStyle(
                  fontSize: AppFontSize.headline,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                s('auth.telegram_code_subtitle'),
                style: TextStyle(
                  color: sheetCtx.muted,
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
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      openUrlExternal(
                        sheetCtx,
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
                controller: codeCtrl,
                autofocus: true,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                textAlign: TextAlign.center,
                placeholder: s('auth.telegram_code_hint'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                style: const TextStyle(
                  fontSize: AppFontSize.title3,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 4,
                ),
                decoration: BoxDecoration(
                  color: context.groupedFill,
                  borderRadius: BorderRadius.circular(14),
                ),
                onSubmitted: (v) => Navigator.of(sheetCtx).pop(v.trim()),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 48,
                child: CupertinoButton(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(14),
                  onPressed: () =>
                      Navigator.of(sheetCtx).pop(codeCtrl.text.trim()),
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
          ),
        ),
      ),
    );
    codeCtrl.dispose();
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

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final isDark = context.isDark;

    return Scaffold(
      appBar: AppBar(
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () {
            HapticFeedback.lightImpact();
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(Routes.home);
            }
          },
          child: Tooltip(
            message: s('common.close'),
            child: const Icon(CupertinoIcons.xmark, size: 20),
          ),
        ),
      ),
      body: SafeArea(
        // Tepaga tekislangan: SMS/Parol tablari almashganda sarlavha va
        // maydonlar sakramasin (markazlashda balandlik o'zgarib siljirdi).
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    s('auth.login'),
                    textAlign: TextAlign.center,
                    style: context.texts.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      s('auth.login_subtitle'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: context.muted,
                        fontSize: AppFontSize.subhead,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: CupertinoSlidingSegmentedControl<bool>(
                      groupValue: _usePassword,
                      backgroundColor: isDark
                          ? AppColors.darkSurface
                          : AppColors.lightBorder.withValues(alpha: 0.6),
                      thumbColor: context.elevatedFill,
                      children: {
                        false: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          child: Text(
                            s('auth.login_with_otp'),
                            style: const TextStyle(
                              fontSize: AppFontSize.footnote,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        true: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          child: Text(
                            s('auth.login_with_password'),
                            style: const TextStyle(
                              fontSize: AppFontSize.footnote,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      },
                      onValueChanged: (val) {
                        if (val != null) {
                          HapticFeedback.selectionClick();
                          // Oldingi tabdagi xato yangi tabga o'tmasin.
                          clearFieldErrors();
                          setState(() => _usePassword = val);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    s('auth.phone'),
                    style: TextStyle(
                      fontSize: AppFontSize.caption,
                      fontWeight: FontWeight.w700,
                      color: context.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ApplePhoneField(
                    controller: _phone,
                    // Klaviatura o'zi ochilsa Google/Telegram tugmalarini
                    // yopib qo'yardi.
                    autofocus: false,
                    errorText: errorOf(_phone),
                    onChanged: (_) => clearFieldError(_phone),
                    onSubmitted: (_) => _continue(),
                  ),

                  if (_usePassword) ...[
                    const SizedBox(height: 16),
                    Text(
                      s('auth.password'),
                      style: TextStyle(
                        fontSize: AppFontSize.caption,
                        fontWeight: FontWeight.w700,
                        color: context.muted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: errorOf(_password) != null
                              ? AppColors.danger
                              : (context.hairline),
                          width: errorOf(_password) != null ? 1.2 : 0.8,
                        ),
                      ),
                      padding: const EdgeInsets.only(left: 14, right: 6),
                      child: Row(
                        children: [
                          Icon(
                            CupertinoIcons.lock_fill,
                            size: 20,
                            color: context.muted,
                          ),
                          const SizedBox(width: 12),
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
                              decoration: InputDecoration(
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                hintText: s('auth.password_hint'),
                              ),
                            ),
                          ),
                          CupertinoButton(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            minimumSize: const Size(44, 44),
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              setState(
                                () => _obscurePassword = !_obscurePassword,
                              );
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
                        padding: const EdgeInsets.only(top: 8),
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

                  const SizedBox(height: 22),

                  SizedBox(
                    height: 52,
                    child: CupertinoButton(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(16),
                      padding: EdgeInsets.zero,
                      onPressed: _busy
                          ? null
                          : () {
                              HapticFeedback.mediumImpact();
                              _continue();
                            },
                      child: _busy
                          ? const CupertinoActivityIndicator(
                              color: Colors.white,
                              radius: 11,
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _usePassword
                                      ? s('auth.login')
                                      : s('auth.continue'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: AppFontSize.callout,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  CupertinoIcons.arrow_right,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ],
                            ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        s('auth.no_account'),
                        style: TextStyle(
                          color: context.muted,
                          fontSize: AppFontSize.subhead,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 4),
                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        onPressed: () async {
                          unawaited(HapticFeedback.lightImpact());
                          // Kiritilgan raqamni ro'yxatdan o'tishga uzatamiz.
                          final typed = _phone.text.replaceAll(
                            RegExp(r'\D'),
                            '',
                          );
                          final ok = await context.push<bool>(
                            typed.isEmpty
                                ? Routes.registerFlow
                                : '${Routes.registerFlow}?phone=$typed',
                          );
                          if ((ok ?? false) && context.mounted) {
                            context.pop(true);
                          }
                        },
                        child: Text(
                          s('auth.register'),
                          style: TextStyle(
                            color: context.primaryText,
                            fontWeight: FontWeight.w700,
                            fontSize: AppFontSize.subhead,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  SizedBox(
                    height: 52,
                    child: CupertinoButton(
                      color: isDark ? AppColors.darkSurface : AppColors.lightBg,
                      borderRadius: BorderRadius.circular(14),
                      onPressed: _busy ? null : _telegramLogin,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            CupertinoIcons.paperplane_fill,
                            size: 17,
                            color: AppColors.telegram,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            s('auth.telegram_code_title'),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: AppFontSize.subhead,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Apple qoidasi (4.8): Google bilan birga Apple ham, kamida
                  // shunday ko'rinarli bo'lishi kerak — shuning uchun tepada.
                  if (ref.watch(appleLoginEnabledProvider).value ?? false) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 52,
                      child: SignInWithAppleButton(
                        text: s('auth.apple'),
                        height: 52,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(14),
                        ),
                        style: isDark
                            ? SignInWithAppleButtonStyle.white
                            : SignInWithAppleButtonStyle.black,
                        onPressed: () {
                          if (!_busy) unawaited(_appleLogin());
                        },
                      ),
                    ),
                  ],
                  if (ref.watch(googleLoginEnabledProvider).value ?? false) ...[
                    const SizedBox(height: 10),
                    // Google brendlash: oq fon, ingichka chegara — boshqa
                    // tugmalar qatorida aniq tugma bo'lib ko'rinsin.
                    Container(
                      height: 52,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurface : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF3A3A3C)
                              : const Color(0xFFDADCE0),
                        ),
                      ),
                      child: CupertinoButton(
                        borderRadius: BorderRadius.circular(14),
                        onPressed: _busy ? null : _googleLogin,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'G',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF4285F4),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              s('auth.google'),
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: AppFontSize.subhead,
                                color: context.primaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
