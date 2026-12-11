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
import 'auth_scaffold.dart';
import 'auth_widgets.dart';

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
      final loggedIn = await ref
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
          content: Text(
            s(
              loggedIn
                  ? 'auth.reset_password_success'
                  : 'auth.reset_done_login',
            ),
          ),
          actions: [
            CupertinoDialogAction(
              isDefaultAction: true,
              child: Text(ref.read(stringsProvider)('common.ok')),
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      );
      // Kirilmagan bo'lsa false: kod sahifasi va kirish sahifasi ochiq qoladi.
      if (mounted) context.pop(loggedIn);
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
        AuthInputBox(
          error: errorOf(controller) != null,
          padding: const EdgeInsets.only(left: 16, right: 4),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: obscure,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                  onChanged: (_) => clearFieldError(controller),
                  onSubmitted: (_) => _submit(),
                  style: const TextStyle(
                    fontSize: AppFontSize.headline,
                    fontWeight: FontWeight.w600,
                  ),
                  // "••••••••" namunasi parol allaqachon kiritilganga
                  // o'xshardi — talabni yozamiz.
                  decoration: authBareDecoration(
                    context,
                    ref.watch(stringsProvider)('auth.password_min8'),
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

    return AuthScaffold(
      leadingIcon: CupertinoIcons.back,
      leadingTooltip: s('common.back'),
      onLeading: () => context.pop(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthHeader(
            title: s('auth.reset_password_title'),
            subtitle: s('auth.reset_password_subtitle'),
          ),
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
          AuthPrimaryButton(
            label: s('auth.reset_password_action'),
            busy: _busy,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
