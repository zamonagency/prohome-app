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
import '../auth_repository.dart';
import 'auth_widgets.dart';

/// Adds a verified phone to a Google-created account:
/// `POST /auth/google/phone/send` → `POST /auth/google/phone/verify`.
class GooglePhonePage extends ConsumerStatefulWidget {
  const GooglePhonePage({super.key});

  @override
  ConsumerState<GooglePhonePage> createState() => _GooglePhonePageState();
}

class _GooglePhonePageState extends ConsumerState<GooglePhonePage>
    with FieldErrors {
  final _phone = TextEditingController();
  final _otp = TextEditingController();
  String? _sentTo;
  bool _busy = false;

  @override
  void dispose() {
    _phone.dispose();
    _otp.dispose();
    super.dispose();
  }

  String get _fullPhone => normalizePhone('+998${_phone.text}');

  Future<void> _guard(Future<void> Function() task) async {
    setState(() => _busy = true);
    try {
      await task();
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

  Future<void> _send() async {
    final s = ref.read(stringsProvider);
    final phone = _fullPhone;
    if (!isValidPhone(phone)) {
      return showFieldError(_phone, s('become_master.enter_phone_valid'));
    }
    unawaited(HapticFeedback.lightImpact());
    await _guard(() async {
      await ref.read(authRepositoryProvider).sendGooglePhoneOtp(phone);
      if (mounted) setState(() => _sentTo = phone);
    });
  }

  Future<void> _verify() async {
    final phone = _sentTo;
    if (phone == null || _otp.text.length < 6 || _busy) return;
    await _guard(() async {
      await ref
          .read(authControllerProvider.notifier)
          .verifyGooglePhone(phone, _otp.text);
      if (!mounted) return;
      showAppToast(
        context,
        ref.read(stringsProvider)('profile.update_success'),
      );
      Navigator.of(context).pop(true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final sent = _sentTo;
    return Scaffold(
      appBar: AppBar(title: Text(s('auth.verify_phone'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(
            s('auth.verify_phone_hint'),
            style: TextStyle(color: context.muted, height: 1.4),
          ),
          const SizedBox(height: 20),
          ApplePhoneField(
            controller: _phone,
            enabled: sent == null && !_busy,
            errorText: errorOf(_phone),
            onChanged: (_) => clearFieldError(_phone),
            onSubmitted: (_) => _send(),
          ),
          FieldErrorText(errorOf(_phone)),
          if (sent != null) ...[
            const SizedBox(height: 20),
            Text(
              '$sent ${s('auth.otp_sent')}',
              style: TextStyle(color: context.muted),
            ),
            const SizedBox(height: 12),
            ApplePinInput(
              controller: _otp,
              onChanged: (_) => setState(() {}),
              onCompleted: (_) => _verify(),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: CupertinoButton(
                padding: const EdgeInsets.symmetric(vertical: 8),
                onPressed: _busy ? null : _send,
                child: Text(s('auth.otp_resend')),
              ),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            height: 52,
            child: CupertinoButton(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(16),
              padding: EdgeInsets.zero,
              onPressed: _busy
                  ? null
                  : (sent == null
                        ? _send
                        : (_otp.text.length == 6 ? _verify : null)),
              child: _busy
                  ? const CupertinoActivityIndicator(color: Colors.white)
                  : Text(
                      sent == null ? s('auth.send_code') : s('common.confirm'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
