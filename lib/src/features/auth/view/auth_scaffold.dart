import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme.dart';

/// Kirish sahifasining karkasi: chap yuqorida yopish tugmasi, ostida
/// sahifa mazmuni (skroll bilan, klaviatura chiqqanda ham ko'rinadi).
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.child,
    required this.leadingIcon,
    required this.leadingTooltip,
    required this.onLeading,
  });

  final Widget child;
  final IconData leadingIcon;
  final String leadingTooltip;
  final VoidCallback onLeading;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.cardColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () {
            HapticFeedback.lightImpact();
            onLeading();
          },
          child: Tooltip(
            message: leadingTooltip,
            child: Icon(leadingIcon, size: 20, color: context.strongText),
          ),
        ),
      ),
      body: SafeArea(
        // Butun bo'yni egallaydi: kontent bo'yicha qisqarsa, tortilganda
        // pastki qismi kesilib ko'rinardi.
        child: SizedBox.expand(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sahifa sarlavhasi va izohi (chapga tekislangan).
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: context.texts.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            style: TextStyle(
              color: context.muted,
              fontSize: AppFontSize.subhead,
              height: 1.35,
            ),
          ),
        ],
        const SizedBox(height: 20),
      ],
    );
  }
}

class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final line = Expanded(child: Container(height: 1, color: context.hairline));
    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            label,
            style: TextStyle(
              color: context.muted,
              fontSize: AppFontSize.footnote,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        line,
      ],
    );
  }
}

/// Faqat ikonli kirish tugmasi (Google, Telegram, Apple).
class AuthIconButton extends StatelessWidget {
  const AuthIconButton({
    super.key,
    required this.tooltip,
    required this.child,
    required this.onPressed,
  });

  final String tooltip;
  final Widget child;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: SizedBox(
          height: 58,
          child: CupertinoButton(
            padding: EdgeInsets.zero,
            color: context.groupedFill,
            disabledColor: context.groupedFill,
            borderRadius: BorderRadius.circular(18),
            onPressed: onPressed,
            child: ExcludeSemantics(child: child),
          ),
        ),
      ),
    );
  }
}

/// Ikkinchi darajali tugma: kulrang fon, matn (masalan "Parol bilan kirish").
class AuthSecondaryButton extends StatelessWidget {
  const AuthSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        color: context.groupedFill,
        disabledColor: context.groupedFill,
        borderRadius: BorderRadius.circular(18),
        onPressed: onPressed == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onPressed!();
              },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 19, color: context.strongText),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: context.strongText,
                  fontWeight: FontWeight.w700,
                  fontSize: AppFontSize.subhead,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Hisobingiz yo'qmi? Ro'yxatdan o'tish" kabi pastki havola qatori.
class AuthSwitchLink extends StatelessWidget {
  const AuthSwitchLink({
    super.key,
    required this.prompt,
    required this.action,
    required this.onPressed,
  });

  final String prompt;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    // Katta shriftda bir qatorga sig'masa, havola pastga tushadi.
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          prompt,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: context.muted,
            fontSize: AppFontSize.subhead,
            fontWeight: FontWeight.w500,
          ),
        ),
        CupertinoButton(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          minimumSize: const Size(44, 36),
          onPressed: () {
            HapticFeedback.lightImpact();
            onPressed();
          },
          child: Text(
            action,
            style: TextStyle(
              color: context.primaryText,
              fontWeight: FontWeight.w700,
              fontSize: AppFontSize.subhead,
            ),
          ),
        ),
      ],
    );
  }
}
