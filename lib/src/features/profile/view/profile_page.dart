import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/apple_tab_app_bar.dart';
import '../../../common/widgets/common.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/config/env.dart';
import '../../../core/utils/actions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/media.dart';
import '../../../l10n/strings.dart';
import '../../auth/auth_controller.dart';
import '../../masters/master_repository.dart';
import '../../wallet/wallet_repository.dart';
import '../../wallet/widgets/wallet_widgets.dart';

const _feedbackGroupUrl = 'https://t.me/prohome_group';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final user = ref.watch(currentUserProvider);
    final authed = ref.watch(isAuthenticatedProvider);
    final settings = ref.watch(settingsProvider);
    final isDark = context.isDark;

    return Scaffold(
      appBar: AppleTabAppBar(
        icon: CupertinoIcons.person_crop_circle_fill,
        iconColor: AppColors.primary,
        title: s('nav.profile'),
        subtitle: authed ? (user?.fullName ?? '') : s('auth.guest'),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
        children: [
          // Apple Header Profile Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: context.border.withValues(alpha: isDark ? 0.35 : 0.65),
                width: 0.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    image: (user?.profileImg ?? '').isNotEmpty
                        ? DecorationImage(
                            image: CachedNetworkImageProvider(
                              mediaUrl(user!.profileImg),
                            ),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: (user?.profileImg ?? '').isEmpty
                      ? (authed && (user?.initials.isNotEmpty ?? false)
                            ? Text(
                                user!.initials,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 20,
                                  letterSpacing: -0.5,
                                  color: AppColors.primary,
                                ),
                              )
                            : const Icon(
                                CupertinoIcons.person_fill,
                                color: AppColors.primary,
                                size: 28,
                              ))
                      : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        authed ? (user?.fullName ?? '') : s('auth.guest'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user?.phone ?? s('auth.need_login'),
                        style: TextStyle(
                          color: context.muted,
                          fontSize: 13.5,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                ),
                if (authed)
                  IconButton(
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      context.push(Routes.editProfile);
                    },
                    icon: const Icon(CupertinoIcons.pencil, size: 21),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (!authed) ...[
            CupertinoButton(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(14),
              padding: const EdgeInsets.symmetric(vertical: 14),
              onPressed: () {
                HapticFeedback.lightImpact();
                context.push(Routes.registerFlow);
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    CupertinoIcons.arrow_right_to_line,
                    size: 19,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    s('auth.login'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          if (authed) ...[
            // Inset Group 1: User services
            _AppleInsetGroup(
              children: [
                _AppleListTile(
                  icon: CupertinoIcons.creditcard_fill,
                  iconColor: const Color(0xFFFF9500),
                  title: s('profile.wallet'),
                  trailingWidget: const _WalletBalanceTrailing(),
                  onTap: () => context.push(Routes.wallet),
                ),
                _AppleListTile(
                  icon: CupertinoIcons.list_bullet,
                  iconColor: AppColors.primary,
                  title: s('profile.my_listings'),
                  onTap: () => context.push('${Routes.estates}?mine=1'),
                ),
                _AppleListTile(
                  icon: CupertinoIcons.chat_bubble_fill,
                  iconColor: const Color(0xFF007AFF),
                  title: s('nav.chats'),
                  onTap: () => context.push(Routes.chats),
                ),
                _AppleListTile(
                  icon: CupertinoIcons.question_circle_fill,
                  iconColor: const Color(0xFF5856D6),
                  title: s('support.title'),
                  onTap: () => context.push(Routes.support),
                ),
                _AppleListTile(
                  icon: CupertinoIcons.bell_fill,
                  iconColor: const Color(0xFFFF3B30),
                  title: s('profile.notifications'),
                  onTap: () => context.push(Routes.notifications),
                ),
                _AppleListTile(
                  icon: CupertinoIcons.plus_circle_fill,
                  iconColor: const Color(0xFF30B0C7),
                  title: s('estate.add'),
                  onTap: () => context.push(Routes.addListing),
                ),
                if (user?.isMaster ?? false)
                  _AppleListTile(
                    icon: CupertinoIcons.wrench_fill,
                    iconColor: const Color(0xFF5856D6),
                    title: s('profile.my_master_profile'),
                    trailingWidget: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF5856D6).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        s('master.free_now'),
                        style: const TextStyle(
                          color: Color(0xFF5856D6),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    onTap: () => _openMyMasterProfile(context, ref),
                  )
                else
                  _AppleListTile(
                    icon: CupertinoIcons.wrench_fill,
                    iconColor: const Color(0xFFFF9500),
                    title: s('profile.become_master'),
                    trailingWidget: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        s('profile.join'),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    onTap: () => context.push(Routes.becomeMaster),
                  ),
              ],
            ),
            const SizedBox(height: 16),
          ],

          if (authed) ...[
            // Faollik va maxfiylik: boost'lar, sharhlar, bloklanganlar, qurilmalar.
            _AppleInsetGroup(
              children: [
                _AppleListTile(
                  icon: CupertinoIcons.bolt_fill,
                  iconColor: const Color(0xFFFF9500),
                  title: s('account.boosts'),
                  onTap: () => context.push(Routes.myBoosts),
                ),
                _AppleListTile(
                  icon: CupertinoIcons.star_fill,
                  iconColor: const Color(0xFFFFB300),
                  title: s('account.my_reviews'),
                  onTap: () => context.push(Routes.myReviews),
                ),
                _AppleListTile(
                  icon: CupertinoIcons.hand_raised_fill,
                  iconColor: const Color(0xFFFF3B30),
                  title: s('account.blocked'),
                  onTap: () => context.push(Routes.blockedUsers),
                ),
                _AppleListTile(
                  icon: CupertinoIcons.device_phone_portrait,
                  iconColor: const Color(0xFF8E8E93),
                  title: s('account.devices'),
                  onTap: () => context.push(Routes.devices),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],

          // Inset Group 2: Settings (Language, Theme, Currency)
          _AppleSettingsGroup(settings: settings, s: s),
          const SizedBox(height: 16),

          // Inset Group 3: Support, Legal & About
          _AppleInsetGroup(
            children: [
              _AppleListTile(
                icon: CupertinoIcons.chat_bubble_2_fill,
                iconColor: const Color(0xFF007AFF),
                title: s('profile.feedback'),
                onTap: () => openUrlExternal(context, _feedbackGroupUrl),
              ),
              _AppleListTile(
                icon: CupertinoIcons.shield_fill,
                iconColor: const Color(0xFF34C759),
                title: s('profile.privacy'),
                onTap: () =>
                    openUrlExternal(context, '${Env.webBaseUrl}/privacy'),
              ),
              _AppleListTile(
                icon: CupertinoIcons.doc_text_fill,
                iconColor: const Color(0xFF5856D6),
                title: s('profile.terms'),
                onTap: () =>
                    openUrlExternal(context, '${Env.webBaseUrl}/terms'),
              ),
              _AppleListTile(
                icon: CupertinoIcons.info_circle_fill,
                iconColor: const Color(0xFF8E8E93),
                title: s('profile.about'),
                onTap: () async {
                  HapticFeedback.lightImpact();
                  // Versiya o'rnatilgan paketdan olinadi (qattiq yozilmaydi)
                  final info = await PackageInfo.fromPlatform();
                  if (!context.mounted) return;
                  showCupertinoDialog(
                    context: context,
                    builder: (c) => CupertinoAlertDialog(
                      title: const Text('ProHome'),
                      content: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          '${s('profile.about_version').replaceAll('{version}', info.version).replaceAll('{build}', info.buildNumber)}\n\n'
                          '${s('home.brand_tagline')}\n\n'
                          '© 2026 ProHome. Barcha huquqlar himoyalangan.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      actions: [
                        CupertinoDialogAction(
                          isDefaultAction: true,
                          onPressed: () => Navigator.pop(c),
                          child: Text(s('common.understood')),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),

          if (authed) ...[
            const SizedBox(height: 20),
            // Destructive Logout
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                HapticFeedback.lightImpact();
                final confirm = await showCupertinoDialog<bool>(
                  context: context,
                  builder: (c) => CupertinoAlertDialog(
                    title: Text(s('auth.logout')),
                    content: const Text(
                      'Haqiqatan ham hisobingizdan chiqmoqchimisiz?',
                    ),
                    actions: [
                      CupertinoDialogAction(
                        onPressed: () => Navigator.pop(c, false),
                        child: Text(s('common.cancel')),
                      ),
                      CupertinoDialogAction(
                        isDestructiveAction: true,
                        onPressed: () => Navigator.pop(c, true),
                        child: Text(s('auth.logout')),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await ref.read(authControllerProvider.notifier).logout();
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.danger.withValues(alpha: 0.3),
                    width: 0.5,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      CupertinoIcons.square_arrow_right,
                      color: AppColors.danger,
                      size: 19,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      s('auth.logout'),
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Google Play Policy: In-app account deletion
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                HapticFeedback.heavyImpact();
                final confirm = await showCupertinoDialog<bool>(
                  context: context,
                  builder: (c) => CupertinoAlertDialog(
                    title: Text(s('profile.delete_account')),
                    content: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(s('profile.delete_account_confirm')),
                    ),
                    actions: [
                      CupertinoDialogAction(
                        onPressed: () => Navigator.pop(c, false),
                        child: Text(s('common.cancel')),
                      ),
                      CupertinoDialogAction(
                        isDestructiveAction: true,
                        onPressed: () => Navigator.pop(c, true),
                        child: Text(s('profile.delete_account')),
                      ),
                    ],
                  ),
                );
                if (confirm == true && context.mounted) {
                  try {
                    await ref
                        .read(authControllerProvider.notifier)
                        .deleteAccount();
                    if (context.mounted) {
                      context.go(Routes.home);
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(e.toString())));
                    }
                  }
                }
              },
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    s('profile.delete_account'),
                    style: TextStyle(
                      color: AppColors.danger.withValues(alpha: 0.75),
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _WalletBalanceTrailing extends ConsumerWidget {
  const _WalletBalanceTrailing();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletProvider).value;
    if (wallet == null) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          CupertinoIcons.money_dollar_circle_fill,
          size: 17,
          color: coinColor,
        ),
        const SizedBox(width: 4),
        Text(
          formatPrice(wallet.balance),
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }
}

class _AppleInsetGroup extends StatelessWidget {
  const _AppleInsetGroup({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.border.withValues(alpha: isDark ? 0.35 : 0.65),
          width: 0.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1)
              Divider(
                height: 0.5,
                indent: 54,
                color: context.border.withValues(alpha: 0.5),
              ),
          ],
        ],
      ),
    );
  }
}

class _AppleListTile extends StatelessWidget {
  const _AppleListTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.value,
    this.trailingWidget,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? value;
  final Widget? trailingWidget;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: iconColor,
                borderRadius: BorderRadius.circular(7.5),
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: Colors.white, size: 17),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            if (trailingWidget != null) ...[
              trailingWidget!,
              const SizedBox(width: 6),
            ] else if (value != null) ...[
              Text(
                value!,
                style: TextStyle(
                  color: context.muted,
                  fontSize: 14.5,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Icon(
              CupertinoIcons.chevron_forward,
              size: 14,
              color: context.muted.withValues(alpha: 0.7),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppleSettingsGroup extends ConsumerWidget {
  const _AppleSettingsGroup({required this.settings, required this.s});
  final AppSettings settings;
  final AppStrings s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = ref.read(settingsProvider.notifier);
    final themes = {
      ThemeMode.system: s('profile.theme_system'),
      ThemeMode.light: s('profile.theme_light'),
      ThemeMode.dark: s('profile.theme_dark'),
    };
    final currencies = {
      AppCurrency.uzs: s('currency.uzs'),
      AppCurrency.usd: s('currency.usd'),
    };
    final langs = {for (final l in AppLang.values) l: l.label};

    return _AppleInsetGroup(
      children: [
        _AppleListTile(
          icon: CupertinoIcons.globe,
          iconColor: const Color(0xFF007AFF),
          title: s('profile.language'),
          value: langs[settings.lang],
          onTap: () => _pick(
            context,
            s('profile.language'),
            langs,
            settings.lang,
            ctrl.setLang,
          ),
        ),
        _AppleListTile(
          icon: CupertinoIcons.moon_fill,
          iconColor: const Color(0xFF5856D6),
          title: s('profile.theme'),
          value: themes[settings.themeMode],
          onTap: () => _pick(
            context,
            s('profile.theme'),
            themes,
            settings.themeMode,
            ctrl.setThemeMode,
          ),
        ),
        _AppleListTile(
          icon: CupertinoIcons.money_dollar,
          iconColor: const Color(0xFF34C759),
          title: s('profile.currency'),
          value: currencies[settings.currency],
          onTap: () => _pick(
            context,
            s('profile.currency'),
            currencies,
            settings.currency,
            ctrl.setCurrency,
          ),
        ),
      ],
    );
  }

  void _pick<T>(
    BuildContext context,
    String title,
    Map<T, String> options,
    T current,
    void Function(T) onSelect,
  ) {
    Navigator.of(context).push(
      CupertinoPageRoute<void>(
        builder: (ctx) => _OptionsPickerPage<T>(
          title: title,
          options: options,
          current: current,
          onSelect: (val) {
            onSelect(val);
            Navigator.of(ctx).pop();
          },
        ),
      ),
    );
  }
}

class _OptionsPickerPage<T> extends StatelessWidget {
  const _OptionsPickerPage({
    required this.title,
    required this.options,
    required this.current,
    required this.onSelect,
  });

  final String title;
  final Map<T, String> options;
  final T current;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final cardBg = isDark ? const Color(0xFF1C1C1E) : Colors.white;
    final border = isDark ? const Color(0xFF38383A) : const Color(0xFFE5E5EA);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: const Tooltip(
            message: 'Orqaga',
            child: Icon(CupertinoIcons.chevron_back, size: 24),
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          children: [
            Container(
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: border, width: 0.8),
              ),
              child: Column(
                children: [
                  for (int i = 0; i < options.entries.length; i++) ...[
                    if (i > 0) Divider(height: 0.5, indent: 16, color: border),
                    Builder(
                      builder: (context) {
                        final entry = options.entries.elementAt(i);
                        final isSelected = entry.key == current;
                        return CupertinoButton(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            onSelect(entry.key);
                          },
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  entry.value,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isDark ? Colors.white : Colors.black,
                                  ),
                                ),
                              ),
                              if (isSelected)
                                const Icon(
                                  CupertinoIcons.checkmark_alt,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Mening usta profilim" — `masterId` login javobida kelmagan bo'lsa,
/// `/masters/me/profile` dan olinadi.
Future<void> _openMyMasterProfile(BuildContext context, WidgetRef ref) async {
  var id = ref.read(currentUserProvider)?.masterId;
  if (id == null) {
    try {
      id = await ref.read(masterRepositoryProvider).myMasterId();
    } on ApiException catch (e) {
      if (context.mounted) await showAppErrorDialog(context, e.message);
      return;
    } catch (_) {
      if (context.mounted) {
        await showAppErrorDialog(
          context,
          ref.read(stringsProvider)('common.error'),
        );
      }
      return;
    }
  }
  if (id != null && context.mounted) context.push(Routes.master(id));
}
