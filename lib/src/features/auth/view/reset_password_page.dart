import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/common.dart';
import '../../../core/network/api_exception.dart';
import '../auth_controller.dart';

class ResetPasswordPage extends ConsumerStatefulWidget {
  const ResetPasswordPage({super.key, required this.phone, required this.otp});
  final String phone;
  final String otp;

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage>
    with FieldErrors {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure1 = true;
  bool _obscure2 = true;
  bool _busy = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final s = ref.read(stringsProvider);
    if (_password.text.length < 8) {
      showFieldError(_password, s('auth.password_too_short'));
      return;
    }
    if (_password.text != _confirm.text) {
      showFieldError(_confirm, s('auth.passwords_dont_match'));
      return;
    }
    unawaited(HapticFeedback.mediumImpact());
    setState(() => _busy = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .resetPassword(
            phone: widget.phone,
            otp: widget.otp,
            password: _password.text,
          );
      if (!mounted) return;
      await showCupertinoDialog(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: Text(s('common.success')),
          content: Text(s('auth.reset_password_success')),
          actions: [
            CupertinoDialogAction(
              isDefaultAction: true,
              child: Text(ref.read(stringsProvider)('common.ok')),
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      );
      if (mounted) context.pop(true);
    } on ApiException catch (e) {
      if (mounted) unawaited(showAppErrorDialog(context, e.message));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required bool obscure,
    required VoidCallback onToggle,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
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
              color: errorOf(controller) != null
                  ? AppColors.danger
                  : (context.hairline),
              width: errorOf(controller) != null ? 1.2 : 0.8,
            ),
          ),
          padding: const EdgeInsets.only(left: 14, right: 6),
          child: Row(
            children: [
              Icon(CupertinoIcons.lock_fill, size: 20, color: context.muted),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: obscure,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                  onChanged: (_) => clearFieldError(controller),
                  onSubmitted: (_) => _submit(),
                  style: const TextStyle(
                    fontSize: AppFontSize.callout,
                    fontWeight: FontWeight.w600,
                  ),
                  // "••••••••" namunasi parol allaqachon kiritilganga
                  // o'xshardi — talabni yozamiz.
                  decoration: InputDecoration(
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    hintText: ref.watch(stringsProvider)('auth.password_min8'),
                  ),
                ),
              ),
              CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: const Size(44, 44),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  onToggle();
                },
                child: Icon(
                  obscure ? CupertinoIcons.eye_slash : CupertinoIcons.eye,
                  size: 20,
                  color: context.muted,
                ),
              ),
            ],
          ),
        ),
        FieldErrorText(errorOf(controller)),
      ],
    );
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
            context.pop();
          },
          child: Tooltip(
            message: s('common.back'),
            child: const Icon(CupertinoIcons.chevron_back, size: 24),
          ),
        ),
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
                    s('auth.reset_password_title'),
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
                      s('auth.reset_password_subtitle'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: context.muted,
                        fontSize: AppFontSize.subhead,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _field(
                    label: s('auth.new_password'),
                    controller: _password,
                    obscure: _obscure1,
                    onToggle: () => setState(() => _obscure1 = !_obscure1),
                    isDark: isDark,
                  ),
                  const SizedBox(height: 16),
                  _field(
                    label: s('auth.confirm_password'),
                    controller: _confirm,
                    obscure: _obscure2,
                    onToggle: () => setState(() => _obscure2 = !_obscure2),
                    isDark: isDark,
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    height: 52,
                    child: CupertinoButton(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(16),
                      padding: EdgeInsets.zero,
                      onPressed: _busy ? null : _submit,
                      child: _busy
                          ? const CupertinoActivityIndicator(
                              color: Colors.white,
                              radius: 11,
                            )
                          : Text(
                              s('auth.reset_password_action'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: AppFontSize.callout,
                                letterSpacing: -0.3,
                              ),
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
