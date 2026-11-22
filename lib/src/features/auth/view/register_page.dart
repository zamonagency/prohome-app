import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/common.dart';
import '../../../core/network/api_exception.dart';
import '../auth_controller.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key, required this.phone, required this.otp});
  final String phone;
  final String otp;

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> with FieldErrors {
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final s = ref.read(stringsProvider);
    if (_first.text.trim().isEmpty) {
      showFieldError(_first, s('auth.enter_name'));
      return;
    }
    if (_password.text.isNotEmpty && _password.text.length < 6) {
      showFieldError(_password, s('auth.password_too_short'));
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .register(
            phone: widget.phone,
            otp: widget.otp,
            firstName: _first.text.trim(),
            lastName: _last.text.trim(),
            password: _password.text.isEmpty ? null : _password.text,
          );
      if (mounted) context.pop(true);
    } on ApiException catch (e) {
      if (mounted) unawaited(showAppErrorDialog(context, e.message));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(s('auth.register'))),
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
                    s('auth.register'),
                    textAlign: TextAlign.center,
                    style: context.texts.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s('auth.register_subtitle'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: context.muted,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.isDark
                          ? const Color(0xFF1C1C1E)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: hasFieldErrors
                            ? AppColors.danger
                            : (context.isDark
                                  ? const Color(0xFF38383A)
                                  : const Color(0xFFE5E5EA)),
                        width: hasFieldErrors ? 1.2 : 0.8,
                      ),
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: TextField(
                            controller: _first,
                            autofocus: true,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.givenName],
                            onChanged: (_) => clearFieldError(_first),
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
                        Divider(
                          height: 0.5,
                          indent: 52,
                          color: context.isDark
                              ? const Color(0xFF38383A)
                              : const Color(0xFFE5E5EA),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: TextField(
                            controller: _last,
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
                        Divider(
                          height: 0.5,
                          indent: 52,
                          color: context.isDark
                              ? const Color(0xFF38383A)
                              : const Color(0xFFE5E5EA),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: TextField(
                            controller: _password,
                            obscureText: true,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.newPassword],
                            onChanged: (_) => clearFieldError(_password),
                            onSubmitted: (_) => _submit(),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                            decoration: InputDecoration(
                              labelText: s('auth.password_optional'),
                              labelStyle: TextStyle(color: context.muted),
                              filled: false,
                              border: InputBorder.none,
                              prefixIcon: const Icon(CupertinoIcons.lock),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  FieldErrorText(errorOf(_first) ?? errorOf(_password)),
                  const SizedBox(height: 24),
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
                              s('auth.register'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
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
