import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/settings_controller.dart';

Future<bool> confirmDiscardChanges(BuildContext context) async {
  final s = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(stringsProvider);
  final leave = await showCupertinoDialog<bool>(
    context: context,
    builder: (ctx) => CupertinoAlertDialog(
      title: Text(s('common.unsaved_title')),
      content: Text(s('common.unsaved_body')),
      actions: [
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(s('common.stay')),
        ),
        CupertinoDialogAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(s('common.leave')),
        ),
      ],
    ),
  );
  return leave ?? false;
}

class UnsavedChangesScope extends StatelessWidget {
  const UnsavedChangesScope({
    super.key,
    required this.isDirty,
    required this.child,
    this.onBack,
  });

  final bool Function() isDirty;

  final bool Function()? onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (onBack?.call() ?? false) return;
        final navigator = Navigator.of(context);
        if (!isDirty() || await confirmDiscardChanges(context)) {
          if (navigator.mounted) navigator.pop(result);
        }
      },
      child: child,
    );
  }
}
