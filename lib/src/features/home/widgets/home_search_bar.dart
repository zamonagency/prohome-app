import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../l10n/strings.dart';
import '../../realestate/real_estate_repository.dart';
import '../../realestate/view/filter_sheet.dart';

class HomeSearchBar extends StatefulWidget {
  const HomeSearchBar({super.key, required this.s});
  final AppStrings s;

  @override
  State<HomeSearchBar> createState() => _HomeSearchBarState();
}

class _HomeSearchBarState extends State<HomeSearchBar> {
  final _ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ctrl.removeListener(_onSearchChanged);
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final q = _ctrl.text.trim();
    FocusScope.of(context).unfocus();
    _ctrl.clear();
    unawaited(
      context.push(
        q.isEmpty
            ? Routes.search
            : '${Routes.search}?q=${Uri.encodeComponent(q)}',
      ),
    );
  }

  Future<void> _openFilter() async {
    unawaited(HapticFeedback.lightImpact());
    final res = await FilterSheet.show(context, const RealEstateFilter());
    if (res == null || !mounted) return;
    final q = _ctrl.text.trim();
    unawaited(
      context.push(
        Routes.estates,
        extra: q.isEmpty ? res : res.copyWith(search: q),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final isDark = context.isDark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 3, 6, 3),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: context.border.withValues(alpha: isDark ? 0.35 : 0.65),
            width: 0.5,
          ),
        ),
        child: Row(
          children: [
            Icon(CupertinoIcons.search, color: context.muted, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _ctrl,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _submit(),
                style: const TextStyle(
                  fontSize: AppFontSize.body,
                  letterSpacing: -0.2,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  isCollapsed: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: s('home.search_hint'),
                  hintStyle: TextStyle(
                    color: context.muted,
                    fontSize: AppFontSize.subhead,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ),
            if (_ctrl.text.isNotEmpty) ...[
              CupertinoButton(
                padding: EdgeInsets.zero,
                minimumSize: const Size(28, 28),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  _ctrl.clear();
                },
                child: Tooltip(
                  message: widget.s('common.clear_search'),
                  child: const Icon(
                    CupertinoIcons.xmark_circle_fill,
                    size: 17,
                    color: CupertinoColors.systemGrey3,
                  ),
                ),
              ),
              const SizedBox(width: 4),
            ],
            Container(
              width: 0.5,
              height: 20,
              color: context.border.withValues(alpha: 0.6),
            ),
            const SizedBox(width: 2),
            IconButton(
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              onPressed: _openFilter,
              icon: const Icon(
                CupertinoIcons.slider_horizontal_3,
                color: AppColors.primary,
                size: 20,
              ),
              tooltip: s('common.filter'),
            ),
          ],
        ),
      ),
    );
  }
}
