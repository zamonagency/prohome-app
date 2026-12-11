import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/settings_controller.dart';
import '../../app/theme.dart';

/// Ro'yxat sahifalari tepasidagi qidiruv maydoni. Yozish to'xtagach o'zi
/// qidiradi; klaviaturadagi "qidirish" va ✕ kutmasdan ishlaydi.
class ListSearchField extends StatefulWidget {
  const ListSearchField({
    super.key,
    required this.controller,
    required this.onSearch,
  });

  final TextEditingController controller;

  /// Bo'shliqlari kesilgan matn; avvalgisidan farq qilgandagina chaqiriladi.
  final ValueChanged<String> onSearch;

  static const debounce = Duration(milliseconds: 500);

  @override
  State<ListSearchField> createState() => _ListSearchFieldState();
}

class _ListSearchFieldState extends State<ListSearchField> {
  Timer? _timer;
  late String _last = widget.controller.text.trim();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onText);
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.controller.removeListener(_onText);
    super.dispose();
  }

  void _onText() {
    setState(() {});
    _timer?.cancel();
    // Sahifa maydonni o'zi tozalasa (filtrni tashlash) ham holat mos qoladi.
    if (widget.controller.text.trim() == _last) return;
    _timer = Timer(ListSearchField.debounce, _fire);
  }

  void _fire() {
    _timer?.cancel();
    final q = widget.controller.text.trim();
    if (!mounted || q == _last) return;
    _last = q;
    widget.onSearch(q);
  }

  @override
  Widget build(BuildContext context) {
    final s = stringsOf(context);
    return Container(
      height: 42,
      decoration: BoxDecoration(
        color: context.isDark
            ? AppColors.darkSurface
            : AppColors.lightBorder.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: widget.controller,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) {
          HapticFeedback.lightImpact();
          _fire();
        },
        style: const TextStyle(fontSize: AppFontSize.subhead),
        decoration: InputDecoration(
          isDense: true,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          hintText: s('common.search'),
          hintStyle: const TextStyle(
            color: CupertinoColors.systemGrey,
            fontSize: AppFontSize.subhead,
          ),
          prefixIcon: const Icon(
            CupertinoIcons.search,
            size: 18,
            color: CupertinoColors.systemGrey,
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 36,
            minHeight: 36,
          ),
          suffixIcon: widget.controller.text.isEmpty
              ? null
              : CupertinoButton(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(36, 36),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    widget.controller.clear();
                    _fire();
                  },
                  child: Tooltip(
                    message: s('common.clear_search'),
                    child: const Icon(
                      CupertinoIcons.xmark_circle_fill,
                      size: 16,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                ),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 36,
            minHeight: 36,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 11),
        ),
      ),
    );
  }
}
