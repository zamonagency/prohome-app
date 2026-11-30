import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/common.dart';
import '../../../core/network/api_exception.dart';
import '../auth_controller.dart';

/// First password for a Google-only account — `POST /auth/password/setup`.
class PasswordSetupPage extends ConsumerStatefulWidget {
  const PasswordSetupPage({super.key});

  @override
  ConsumerState<PasswordSetupPage> createState() => _PasswordSetupPageState();
}

class _PasswordSetupPageState extends ConsumerState<PasswordSetupPage>
    with FieldErrors {
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;
  bool _busy = false;

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final s = ref.read(stringsProvider);
    final hasPassword =
        !(ref.read(currentUserProvider)?.requiresPassword ?? true);
    if (hasPassword && _current.text.isEmpty) {
      return showFieldError(_current, s('auth.current_password_required'));
    }
    if (_password.text.length < 8) {
      return showFieldError(_password, s('auth.password_min8'));
    }
    if (_password.text != _confirm.text) {
      return showFieldError(_confirm, s('auth.passwords_mismatch'));
    }
    unawaited(HapticFeedback.mediumImpact());
    setState(() => _busy = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .setupPassword(_password.text, _confirm.text, current: _current.text);
      if (!mounted) return;
      showAppToast(context, s('auth.password_set_success'));
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      // 409 — joriy parol kerak, 403 — joriy parol noto'g'ri.
      if (e.statusCode == 409 || e.statusCode == 403) {
        showFieldError(_current, e.message);
      } else {
        unawaited(showAppErrorDialog(context, e.message));
      }
    } catch (_) {
      if (mounted) unawaited(showAppErrorDialog(context, s('common.error')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(
    TextEditingController c,
    String label, {
    bool current = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextField(
      controller: c,
      obscureText: _obscure,
      maxLength: 72,
      autofillHints: [
        current ? AutofillHints.password : AutofillHints.newPassword,
      ],
      onChanged: (_) => clearFieldError(c),
      decoration: InputDecoration(
        labelText: label,
        counterText: '',
        errorText: errorOf(c),
        prefixIcon: const Icon(CupertinoIcons.lock, size: 20),
        suffixIcon: IconButton(
          icon: Icon(
            _obscure ? CupertinoIcons.eye : CupertinoIcons.eye_slash,
            size: 20,
          ),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final email = ref.watch(currentUserProvider)?.email;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          s(
            (ref.watch(currentUserProvider)?.requiresPassword ?? true)
                ? 'auth.set_password'
                : 'auth.change_password',
          ),
        ),
      ),
      body: AutofillGroup(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Text(
              s('auth.set_password_hint'),
              style: TextStyle(color: context.muted, height: 1.4),
            ),
            if (email != null && email.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(email, style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
            const SizedBox(height: 20),
            // requiresPassword: true — parol hali yo'q (SMS hisoblari ham):
            // joriy parol so'ralmaydi. Aks holda majburiy (serverda 409).
            if (!(ref.watch(currentUserProvider)?.requiresPassword ?? true))
              _field(_current, s('auth.current_password'), current: true),
            _field(
              _password,
              '${s('auth.new_password')} · ${s('auth.password_min8')}',
            ),
            _field(_confirm, s('auth.confirm_password')),
            const SizedBox(height: 8),
            SizedBox(
              height: 52,
              child: CupertinoButton(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16),
                padding: EdgeInsets.zero,
                onPressed: _busy ? null : _save,
                child: _busy
                    ? const CupertinoActivityIndicator(color: Colors.white)
                    : Text(
                        s('common.save'),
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
    );
  }
}
