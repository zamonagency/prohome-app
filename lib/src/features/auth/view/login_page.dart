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
import '../auth_controller.dart';
import '../auth_repository.dart';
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

  Future<void> _telegramLogin() async {
    final s = ref.read(stringsProvider);
    final codeCtrl = TextEditingController();
    final code = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: sheetCtx.isDark ? const Color(0xFF1C1C1E) : Colors.white,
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
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                s('auth.telegram_code_subtitle'),
                style: TextStyle(color: sheetCtx.muted, fontSize: 13.5),
              ),
              const SizedBox(height: 16),
              if (Env.telegramBotUsername.isNotEmpty)
                SizedBox(
                  height: 44,
                  child: CupertinoButton(
                    color: const Color(0xFF2AABEE),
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
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 4,
                ),
                decoration: BoxDecoration(
                  color: sheetCtx.isDark
                      ? const Color(0xFF2C2C2E)
                      : const Color(0xFFF2F2F7),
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
        actions: [
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            onPressed: () {
              HapticFeedback.lightImpact();
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(Routes.home);
              }
            },
            child: Text(
              s('auth.guest'),
              style: TextStyle(
                color: context.muted,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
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
                        fontSize: 14,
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
                          ? const Color(0xFF1C1C1E)
                          : const Color(0xFFE5E5EA).withValues(alpha: 0.6),
                      thumbColor: isDark
                          ? const Color(0xFF2C2C2E)
                          : Colors.white,
                      children: {
                        false: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          child: Text(
                            s('auth.login_with_otp'),
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        true: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          child: Text(
                            s('auth.login_with_password'),
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      },
                      onValueChanged: (val) {
                        if (val != null) {
                          HapticFeedback.selectionClick();
                          setState(() => _usePassword = val);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    s('auth.phone'),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: context.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ApplePhoneField(
                    controller: _phone,
                    errorText: errorOf(_phone),
                    onChanged: (_) => clearFieldError(_phone),
                    onSubmitted: (_) => _continue(),
                  ),

                  if (_usePassword) ...[
                    const SizedBox(height: 16),
                    Text(
                      s('auth.password'),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: context.muted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: errorOf(_password) != null
                              ? AppColors.danger
                              : (isDark
                                    ? const Color(0xFF38383A)
                                    : const Color(0xFFE5E5EA)),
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
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: const InputDecoration(
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                hintText: '••••••••',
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
                            fontSize: 13.5,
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
                                    fontSize: 16,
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
                          fontSize: 14,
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
                          final ok = await context.push<bool>(
                            Routes.registerFlow,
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
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  SizedBox(
                    height: 52,
                    child: CupertinoButton(
                      color: isDark
                          ? const Color(0xFF1C1C1E)
                          : const Color(0xFFF2F2F7),
                      borderRadius: BorderRadius.circular(14),
                      onPressed: _busy ? null : _telegramLogin,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            CupertinoIcons.paperplane_fill,
                            size: 17,
                            color: Color(0xFF2AABEE),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            s('auth.telegram_code_title'),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
