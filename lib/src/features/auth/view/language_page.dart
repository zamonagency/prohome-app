import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../core/providers.dart';
import '../../../l10n/strings.dart';
import 'auth_scaffold.dart';
import 'language_flag.dart';

/// Birinchi ochilish: avval ilova tili, keyin kirish / ro'yxatdan o'tish.
/// Til hali noma'lum, shuning uchun sarlavha uch tilda.
class LanguagePage extends ConsumerStatefulWidget {
  const LanguagePage({super.key, this.next});

  /// Ilova havola orqali ochilgan bo'lsa — til tanlangach shu sahifaga.
  final String? next;

  @override
  ConsumerState<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends ConsumerState<LanguagePage> {
  AppLang? _picked;

  Future<void> _pick(AppLang lang) async {
    if (_picked != null) return;
    unawaited(HapticFeedback.selectionClick());
    setState(() => _picked = lang);
    final router = GoRouter.of(context);
    final storage = ref.read(tokenStorageProvider);
    await ref.read(settingsProvider.notifier).setLang(lang);

    String? token;
    try {
      token = await storage.readAccess();
    } catch (_) {}
    router.go(widget.next ?? Routes.home);
    // Hisobga kirilgan bo'lsa (masalan iOS'da qayta o'rnatilganda) — login
    // kerak emas. Aks holda login ochiladi; yopilsa mehmon bo'lib ko'riladi.
    if (token != null && token.isNotEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      router.push(Routes.login);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.cardColor,
      body: SafeArea(
        // Butun bo'yni egallaydi: kontent bo'yicha qisqarsa, tortilganda
        // pastki qismi kesilib ko'rinardi.
        child: SizedBox.expand(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 64, 20, 20),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AuthHeader(
                      title: 'Tilni tanlang',
                      subtitle: 'Выберите язык · Choose your language',
                    ),
                    for (final lang in AppLang.values)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _LanguageOption(
                          lang: lang,
                          selected: _picked == lang,
                          onTap: () => _pick(lang),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.lang,
    required this.selected,
    required this.onTap,
  });

  final AppLang lang;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: Container(
        // Katta shriftda ham sig'ishi uchun minimal balandlik.
        constraints: const BoxConstraints(minHeight: 68),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: context.groupedFill,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            LanguageFlag(lang.code),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                lang.label,
                style: context.texts.bodyLarge?.copyWith(
                  color: context.strongText,
                  fontSize: AppFontSize.callout,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Icon(
              CupertinoIcons.chevron_forward,
              size: 14,
              color: context.muted,
            ),
          ],
        ),
      ),
    );
  }
}
