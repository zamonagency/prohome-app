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

enum _Choice { restore, startOver }

Future<bool> handlePendingDeletion(
  BuildContext context,
  WidgetRef ref, {
  String? phone,
}) async {
  final s = ref.read(stringsProvider);
  final choice = await showCupertinoModalPopup<_Choice>(
    context: context,
    builder: (ctx) => CupertinoActionSheet(
      title: Text(s('auth.pending_deletion_title')),
      message: Text(s('auth.pending_deletion_body')),
      actions: [
        CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(ctx, _Choice.restore),
          child: Text(s('auth.restore_account')),
        ),
        CupertinoActionSheetAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.pop(ctx, _Choice.startOver),
          child: Text(s('auth.start_over')),
        ),
      ],
      cancelButton: CupertinoActionSheetAction(
        onPressed: () => Navigator.pop(ctx),
        child: Text(s('common.cancel')),
      ),
    ),
  );
  if (choice == null || !context.mounted) return false;

  if (choice == _Choice.startOver) {
    final sure = await showCupertinoDialog<bool>(
      context: context,
      builder: (c) => CupertinoAlertDialog(
        title: Text(s('auth.start_over')),
        content: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(s('auth.start_over_warning')),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(c, false),
            child: Text(s('common.cancel')),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(c, true),
            child: Text(s('auth.start_over')),
          ),
        ],
      ),
    );
    if (sure != true || !context.mounted) return false;
  }

  final done = await showModalBottomSheet<bool>(
    useRootNavigator: true,
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _OtpConfirmSheet(
      initialPhone: phone,
      restore: choice == _Choice.restore,
    ),
  );
  if ((done ?? false) && choice == _Choice.startOver && context.mounted) {
    unawaited(
      showAppErrorDialog(
        context,
        s('auth.start_over_done'),
        title: s('auth.start_over'),
      ),
    );
  }
  return (done ?? false) && choice == _Choice.restore;
}

class _OtpConfirmSheet extends ConsumerStatefulWidget {
  const _OtpConfirmSheet({this.initialPhone, required this.restore});
  final String? initialPhone;
  final bool restore;

  @override
  ConsumerState<_OtpConfirmSheet> createState() => _OtpConfirmSheetState();
}

class _OtpConfirmSheetState extends ConsumerState<_OtpConfirmSheet> {
  late final _phone = TextEditingController(text: widget.initialPhone ?? '');
  final _code = TextEditingController();
  bool _sent = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  String get _normPhone => normalizePhone(_phone.text);

  Future<void> _run(Future<void> Function() f) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await f();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = ref.read(stringsProvider)('common.error'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _send() async {
    if (!isValidPhone(_normPhone)) {
      setState(
        () => _error = ref.read(stringsProvider)(
          'become_master.enter_phone_valid',
        ),
      );
      return;
    }
    await _run(() async {
      await ref
          .read(authControllerProvider.notifier)
          .sendOtp(_normPhone, OtpPurpose.login);
      if (mounted) setState(() => _sent = true);
    });
  }

  Future<void> _confirm() async {
    final otp = _code.text.trim();
    if (otp.length < 4) return;
    await _run(() async {
      final auth = ref.read(authControllerProvider.notifier);
      if (widget.restore) {
        await auth.restoreAccount(_normPhone, otp);
      } else {
        await auth.finalizeDelete(_normPhone, otp);
      }
      if (mounted) Navigator.pop(context, true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 5,
                decoration: BoxDecoration(
                  color: CupertinoColors.systemGrey3,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.restore ? s('auth.restore_account') : s('auth.start_over'),
              style: const TextStyle(
                fontSize: AppFontSize.title2,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              s('auth.confirm_with_code'),
              style: TextStyle(
                color: context.muted,
                fontSize: AppFontSize.subhead,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _phone,
              enabled: !_sent,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.telephoneNumber],
              decoration: const InputDecoration(hintText: '+998 90 123 45 67'),
            ),
            if (_sent) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _code,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.oneTimeCode],
                autofocus: true,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                style: const TextStyle(
                  fontSize: AppFontSize.title1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 8,
                ),
                decoration: const InputDecoration(hintText: '••••••'),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: const TextStyle(
                  color: AppColors.danger,
                  fontSize: AppFontSize.footnote,
                ),
              ),
            ],
            const SizedBox(height: 18),
            CupertinoButton(
              color: widget.restore ? AppColors.primary : AppColors.danger,
              borderRadius: BorderRadius.circular(14),
              onPressed: _busy ? null : (_sent ? _confirm : _send),
              child: _busy
                  ? const CupertinoActivityIndicator(color: Colors.white)
                  : Text(
                      _sent
                          ? (widget.restore
                                ? s('auth.restore_account')
                                : s('auth.start_over'))
                          : s('auth.send_code'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
