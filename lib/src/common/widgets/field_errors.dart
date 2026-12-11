import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';

mixin FieldErrors<T extends StatefulWidget> on State<T> {
  final Map<Object, String> _fieldErrors = {};

  String? errorOf(Object field) => _fieldErrors[field];

  bool get hasFieldErrors => _fieldErrors.isNotEmpty;

  void showFieldError(Object field, String message) {
    HapticFeedback.mediumImpact();
    setState(() {
      _fieldErrors
        ..clear()
        ..[field] = message;
    });
  }

  /// Bir nechta maydon xatosini birdan ko'rsatadi (forma yuborilganda).
  void showFieldErrors(Iterable<(Object, String)> errors) {
    HapticFeedback.mediumImpact();
    setState(() {
      _fieldErrors.clear();
      for (final (f, m) in errors) {
        _fieldErrors.putIfAbsent(f, () => m);
      }
    });
  }

  void clearFieldError(Object field) {
    if (_fieldErrors.containsKey(field)) {
      setState(() => _fieldErrors.remove(field));
    }
  }

  void clearFieldErrors() {
    if (_fieldErrors.isNotEmpty) setState(_fieldErrors.clear);
  }
}

class FieldErrorText extends StatelessWidget {
  const FieldErrorText(this.message, {super.key});
  final String? message;

  @override
  Widget build(BuildContext context) {
    final m = message;
    if (m == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: Row(
        children: [
          const Icon(
            CupertinoIcons.exclamationmark_circle_fill,
            size: 14,
            color: AppColors.danger,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              m,
              style: const TextStyle(
                color: AppColors.danger,
                fontSize: AppFontSize.caption,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
