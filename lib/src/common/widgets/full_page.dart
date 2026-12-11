import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/settings_controller.dart';
import '../../app/theme.dart';

/// Pastdan chiquvchi to'liq ekranli sahifa (pastki oyna o'rniga).
///
/// Surib tasodifan yopilmaydi, klaviatura ochilganda ham joy yetadi.
/// Yopilsa `null`, aks holda `Navigator.pop(context, qiymat)` natijasi.
Future<T?> pushFullPage<T>(BuildContext context, WidgetBuilder builder) =>
    Navigator.of(
      context,
      rootNavigator: true,
    ).push<T>(CupertinoPageRoute(fullscreenDialog: true, builder: builder));

/// [pushFullPage] sahifalarining umumiy qobig'i: "✕", sarlavha, chiziq.
class FullPage extends ConsumerWidget {
  const FullPage({
    super.key,
    required this.title,
    required this.body,
    this.actions,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: context.cardColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        leading: IconButton(
          tooltip: ref.watch(stringsProvider)('common.close'),
          icon: const Icon(CupertinoIcons.xmark),
          onPressed: () => Navigator.pop(context),
        ),
        // Uzun sarlavha katta shriftda kesilmasin.
        title: FittedBox(fit: BoxFit.scaleDown, child: Text(title)),
        actions: actions,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: Divider(height: 0.5, thickness: 0.5, color: context.hairline),
        ),
      ),
      body: SafeArea(top: false, bottom: false, child: body),
    );
  }
}

/// Qisqa forma uchun [FullPage]: maydonlar ustma-ust, sig'masa aylanadi.
class FullPageForm extends StatelessWidget {
  const FullPageForm({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return FullPage(
      title: title,
      body: SizedBox.expand(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
  }
}

/// Ro'yxat sahifalaridagi qidiruv maydoni.
class FullPageSearchField extends StatelessWidget {
  const FullPageSearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.controller,
  });

  final String hint;
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.groupedFill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        onChanged: onChanged,
        textAlignVertical: TextAlignVertical.center,
        style: const TextStyle(fontSize: AppFontSize.body),
        decoration: InputDecoration(
          isCollapsed: true,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
          prefixIcon: const Icon(
            CupertinoIcons.search,
            size: 18,
            color: CupertinoColors.systemGrey,
          ),
          hintText: hint,
          hintStyle: const TextStyle(
            color: CupertinoColors.systemGrey,
            fontSize: AppFontSize.body,
          ),
        ),
      ),
    );
  }
}
