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
import 'pending_deletion_sheet.dart';

class OtpPage extends ConsumerStatefulWidget {
  const OtpPage({super.key, required this.phone, this.mode = 'login'});
  final String phone;
  final String mode; // 'login' | 'register' | 'reset'

  @override
  ConsumerState<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends ConsumerState<OtpPage> {
  final _ctrl = TextEditingController();
  bool _busy = false;
  int _secondsLeft = 60;
  Timer? _timer;

  OtpPurpose get _purpose => switch (widget.mode) {
    'register' => OtpPurpose.register,
    'reset' => OtpPurpose.resetPassword,
    _ => OtpPurpose.login,
  };

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _resend() async {
    try {
      await ref
          .read(authControllerProvider.notifier)
          .sendOtp(widget.phone, _purpose);
      _startTimer();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(switch (ref.read(stringsProvider).lang) {
              AppLang.ru => 'Новый код отправлен',
              AppLang.en => 'New code sent',
              AppLang.uz => 'Yangi tasdiqlash kodi yuborildi',
            }),
          ),
        );
      }
    } on ApiException catch (e) {
      if (mounted) showAppErrorDialog(context, e.message);
    }
  }

  Future<void> _verify() async {
    final otp = _ctrl.text.trim();
    if (otp.length < 6) {
      showAppErrorDialog(
        context,
        ref.read(stringsProvider)('auth.enter_otp_6digits'),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      if (widget.mode == 'register') {
        final ok = await context.push<bool>(
          '${Routes.register}?phone=${Uri.encodeComponent(widget.phone)}&otp=$otp',
        );
        if (ok == true && mounted) context.pop(true);
      } else if (widget.mode == 'reset') {
        final ok = await context.push<bool>(
          '${Routes.resetPasswordNew}?phone=${Uri.encodeComponent(widget.phone)}&otp=$otp',
        );
        if (ok == true && mounted) context.pop(true);
      } else {
        await ref
            .read(authControllerProvider.notifier)
            .loginWithOtp(widget.phone, otp);
        if (mounted) context.pop(true);
      }
    } on PendingDeletionException {
      if (mounted) {
        final ok = await handlePendingDeletion(
          context,
          ref,
          phone: widget.phone,
        );
        if (ok && mounted) context.pop(true);
      }
    } on ApiException catch (e) {
      if (mounted) showAppErrorDialog(context, e.message);
    } catch (_) {
      if (mounted) {
        showAppErrorDialog(context, ref.read(stringsProvider)('common.error'));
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
                  // ── Title ──────────────────────────────────────────────────
                  Text(
                    s('auth.otp_title'),
                    textAlign: TextAlign.center,
                    style: context.texts.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // ── Phone badge with Edit option ───────────────────────────
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF2C2C2E)
                            : const Color(0xFFF2F2F7),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            CupertinoIcons.phone_fill,
                            size: 13,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            prettyPhone(widget.phone),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              context.pop();
                            },
                            child: Icon(
                              CupertinoIcons.pencil_circle_fill,
                              size: 18,
                              color: context.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ── 6 PIN boxes ────────────────────────────────────────────
                  ApplePinInput(
                    controller: _ctrl,
                    autofocus: true,
                    onChanged: (val) {
                      setState(() {});
                    },
                    onCompleted: (val) => _verify(),
                  ),

                  const SizedBox(height: 24),

                  // ── Confirm Button ─────────────────────────────────────────
                  SizedBox(
                    height: 52,
                    child: CupertinoButton(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(16),
                      padding: EdgeInsets.zero,
                      onPressed: _busy || _ctrl.text.length < 6
                          ? null
                          : _verify,
                      child: _busy
                          ? const CupertinoActivityIndicator(
                              color: Colors.white,
                              radius: 11,
                            )
                          : Text(
                              s('auth.continue'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                                letterSpacing: -0.3,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Resend Code Section ────────────────────────────────────
                  Center(
                    child: _secondsLeft > 0
                        ? Text(
                            '${s('auth.otp_resend')} (00:${_secondsLeft.toString().padLeft(2, '0')})',
                            style: TextStyle(
                              color: context.muted,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                            ),
                          )
                        : CupertinoButton(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              _resend();
                            },
                            child: Text(
                              s('auth.otp_resend'),
                              style: TextStyle(
                                color: context.primaryText,
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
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
