import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/settings_controller.dart';
import '../../app/theme.dart';
import '../../features/notifications/notifications_repository.dart';
import '../../features/wallet/widgets/wallet_widgets.dart';
import 'app_pressable.dart';

class AppleTabAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const AppleTabAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.customLeading,
    this.isHome = false,
    this.showWallet = false,
    this.extraTrailing,
    this.bottom,
    this.onTitleTap,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color? iconColor;
  final Widget? customLeading;
  final bool isHome;
  final bool showWallet;
  final List<Widget>? extraTrailing;
  final PreferredSizeWidget? bottom;
  final VoidCallback? onTitleTap;

  @override
  Size get preferredSize =>
      Size.fromHeight(56.0 + (bottom?.preferredSize.height ?? 0.0));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDark;

    Widget leadingWidget;
    if (isHome) {
      leadingWidget = Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: context.border.withValues(alpha: isDark ? 0.35 : 0.65),
            width: 0.5,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(9.5),
          child: Image.asset(
            'assets/images/logo.png',
            width: 36,
            height: 36,
            fit: BoxFit.cover,
          ),
        ),
      );
    } else if (customLeading != null) {
      leadingWidget = customLeading!;
    } else if (icon != null) {
      final color = iconColor ?? AppColors.primary;
      leadingWidget = Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: color.withValues(alpha: isDark ? 0.2 : 0.1),
          border: Border.all(
            color: color.withValues(alpha: isDark ? 0.35 : 0.22),
            width: 0.5,
          ),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 19, color: color),
      );
    } else {
      leadingWidget = const SizedBox.shrink();
    }

    final hasLeading = isHome || customLeading != null || icon != null;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(
          bottom: BorderSide(
            color: context.border.withValues(alpha: isDark ? 0.35 : 0.65),
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 14, 0),
                child: Row(
                  children: [
                    if (hasLeading) ...[
                      leadingWidget,
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: AppPressable(
                        onTap: onTitleTap,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: AppFontSize.title3,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.4,
                                  color: context.colors.onSurface,
                                ),
                              ),
                              if (subtitle != null && subtitle!.isNotEmpty) ...[
                                const SizedBox(height: 1),
                                Text(
                                  subtitle!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: AppFontSize.caption,
                                    fontWeight: FontWeight.w500,
                                    color: context.muted,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (showWallet) const WalletBalanceChip(),
                    ...?extraTrailing,
                    RoundIconButton(
                      tooltip: stringsOf(context)(
                        isDark ? 'profile.theme_light' : 'profile.theme_dark',
                      ),
                      icon: isDark
                          ? CupertinoIcons.sun_max_fill
                          : CupertinoIcons.moon_stars_fill,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        ref
                            .read(settingsProvider.notifier)
                            .toggleTheme(Theme.of(context).brightness);
                      },
                    ),
                    const SizedBox(width: 2),
                    RoundIconButton(
                      tooltip: stringsOf(context)('profile.notifications'),
                      icon: CupertinoIcons.bell,
                      showDot: ref
                          .watch(unreadCountProvider)
                          .maybeWhen(data: (c) => c > 0, orElse: () => false),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        context.push(Routes.notifications);
                      },
                    ),
                  ],
                ),
              ),
            ),
            ?bottom,
          ],
        ),
      ),
    );
  }
}

class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.showDot = false,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool showDot;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    final label = tooltip;
    final button = CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: const Size(44, 44),
      onPressed: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: context.colors.surface,
          shape: BoxShape.circle,
          border: Border.all(
            color: context.border.withValues(alpha: isDark ? 0.35 : 0.65),
            width: 0.5,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Icon(icon, size: 19, color: context.colors.onSurface),
            if (showDot)
              Positioned(
                right: 3,
                top: 3,
                child: Container(
                  width: 7.5,
                  height: 7.5,
                  decoration: BoxDecoration(
                    color: AppColors.danger,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.colors.surface,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (label == null) return button;
    return Tooltip(
      message: label,
      child: Semantics(button: true, label: label, child: button),
    );
  }
}
