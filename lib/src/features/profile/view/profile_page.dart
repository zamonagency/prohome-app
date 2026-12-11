import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/apple_tab_app_bar.dart';
import '../../../common/widgets/common.dart';
import '../../../core/config/env.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/actions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/media.dart';
import '../../../l10n/strings.dart';
import '../../auth/auth_controller.dart';
import '../../masters/master_repository.dart';
import '../../wallet/wallet_repository.dart';
import '../../wallet/widgets/wallet_widgets.dart';

const _feedbackGroupUrl = 'https://t.me/prohome_group';

/// iOS'da Play Store havolasi ochilmasligi uchun platformaga mos do'kon
/// sahifasi; App Store id berilmagan bo'lsa `null` (tugma yashiriladi).
String? get _rateUrl {
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    return Env.appStoreId.isEmpty
        ? null
        : 'https://apps.apple.com/app/id${Env.appStoreId}?action=write-review';
  }
  return 'https://play.google.com/store/apps/details?id=uz.prohome.b2c';
}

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
        title: s('nav.profile'),
        subtitle: s('profile.subtitle'),
      ),
      body: RefreshableListView(
        onRefresh: () async {
          if (!authed) return;
          ref.invalidate(walletProvider);
          await ref.read(authControllerProvider.notifier).refreshMe();
        },
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
        children: [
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
                                  fontSize: AppFontSize.title2,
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
                          fontSize: AppFontSize.headline,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user?.phone != null
                            ? formatPhoneDisplay(user!.phone!)
                            : s('profile.guest_benefits'),
                        style: TextStyle(
                          color: context.muted,
                          fontSize: AppFontSize.footnote,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                ),
                if (authed)
                  IconButton(
                    tooltip: stringsOf(context)('profile.edit'),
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
                context.push(Routes.login);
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
                      fontSize: AppFontSize.body,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          if (authed) ...[
            _AppleInsetGroup(
              children: [
                _AppleListTile(
                  icon: CupertinoIcons.creditcard_fill,
                  iconColor: AppColors.accent,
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
                  iconColor: AppColors.info,
                  title: s('nav.chats'),
                  onTap: () => context.push(Routes.chats),
                ),
                _AppleListTile(
                  icon: CupertinoIcons.question_circle_fill,
                  iconColor: AppColors.indigo,
                  title: s('support.title'),
                  onTap: () => context.push(Routes.support),
                ),
                _AppleListTile(
                  icon: CupertinoIcons.bell_fill,
                  iconColor: AppColors.danger,
                  title: s('profile.notifications'),
                  onTap: () => context.push(Routes.notifications),
                ),
                if (user != null && (user.phone ?? '').trim().isEmpty)
                  _AppleListTile(
                    icon: CupertinoIcons.phone_fill,
                    iconColor: AppColors.success,
                    title: s('auth.verify_phone'),
                    onTap: () => context.push(Routes.verifyPhone),
                  ),
                // Backend 30.11: SMS/Telegram/Google — hamma o'rnata yoki
                // o'zgartira oladi (ilgari faqat Google'dagilar).
                if (user != null)
                  _AppleListTile(
                    icon: CupertinoIcons.lock_fill,
                    iconColor: AppColors.warning,
                    title: s('auth.password_manage'),
                    onTap: () => context.push(Routes.passwordSetup),
                  ),
                _AppleListTile(
                  icon: CupertinoIcons.briefcase_fill,
                  iconColor: AppColors.indigo,
                  title: s('jobs.mine'),
                  onTap: () => context.push('${Routes.jobs}?mine=1'),
                ),
                _AppleListTile(
                  icon: CupertinoIcons.plus_circle_fill,
                  iconColor: AppColors.teal,
                  title: s('estate.add'),
                  onTap: () => context.push(Routes.addListing),
                ),
                if (user?.isMaster ?? false)
                  _AppleListTile(
                    icon: CupertinoIcons.wrench_fill,
                    iconColor: AppColors.indigo,
                    title: s('profile.my_master_profile'),
                    onTap: () => openMyMasterProfile(context, ref),
                  )
                else
                  _AppleListTile(
                    icon: CupertinoIcons.wrench_fill,
                    iconColor: AppColors.accent,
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
                          fontSize: AppFontSize.caption,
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
            _AppleInsetGroup(
              children: [
                _AppleListTile(
                  icon: CupertinoIcons.bolt_fill,
                  iconColor: AppColors.accent,
                  title: s('account.boosts'),
                  onTap: () => context.push(Routes.myBoosts),
                ),
                _AppleListTile(
                  icon: CupertinoIcons.star_fill,
                  iconColor: AppColors.amber,
                  title: s('account.my_reviews'),
                  onTap: () => context.push(Routes.myReviews),
                ),
                _AppleListTile(
                  icon: CupertinoIcons.hand_raised_fill,
                  iconColor: AppColors.danger,
                  title: s('account.blocked'),
                  onTap: () => context.push(Routes.blockedUsers),
                ),
                _AppleListTile(
                  icon: CupertinoIcons.device_phone_portrait,
                  iconColor: AppColors.lightMuted,
                  title: s('account.devices'),
                  onTap: () => context.push(Routes.devices),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],

          _AppleSettingsGroup(settings: settings, s: s),
          const SizedBox(height: 16),

          _AppleInsetGroup(
            children: [
              _AppleListTile(
                icon: CupertinoIcons.paperplane_fill,
                iconColor: AppColors.telegram,
                title: s('profile.feedback'),
                onTap: () => openUrlExternal(context, _feedbackGroupUrl),
              ),
              _AppleListTile(
                icon: CupertinoIcons.shield_fill,
                iconColor: AppColors.success,
                title: s('profile.privacy'),
                onTap: () =>
                    openUrlExternal(context, '${Env.webBaseUrl}/privacy'),
              ),
              _AppleListTile(
                icon: CupertinoIcons.doc_text_fill,
                iconColor: AppColors.indigo,
                title: s('profile.terms'),
                onTap: () =>
                    openUrlExternal(context, '${Env.webBaseUrl}/terms'),
              ),
              _AppleListTile(
                icon: CupertinoIcons.info_circle_fill,
                iconColor: AppColors.lightMuted,
                title: s('profile.about'),
                onTap: () async {
                  unawaited(HapticFeedback.lightImpact());
                  final info = await PackageInfo.fromPlatform();
                  if (!context.mounted) return;
                  unawaited(
                    showCupertinoDialog(
                      context: context,
                      builder: (c) => CupertinoAlertDialog(
                        title: const Text('ProHome'),
                        content: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            '${s('profile.about_version').replaceAll('{version}', info.version).replaceAll('{build}', info.buildNumber)}\n\n'
                            '${s('home.brand_tagline')}\n\n'
                            '© ${DateTime.now().year} ProHome. ${s('profile.rights')}',
                            textAlign: TextAlign.center,
                          ),
                        ),
                        actions: [
                          if (_rateUrl != null)
                            CupertinoDialogAction(
                              onPressed: () {
                                Navigator.pop(c);
                                openUrlExternal(context, _rateUrl!);
                              },
                              child: Text(s('profile.rate_app')),
                            ),
                          CupertinoDialogAction(
                            onPressed: () {
                              Navigator.pop(c);
                              context.push(Routes.support);
                            },
                            child: Text(s('profile.contact_support')),
                          ),
                          CupertinoDialogAction(
                            onPressed: () {
                              Navigator.pop(c);
                              openUrlExternal(context, Env.webBaseUrl);
                            },
                            child: const Text('prohome.uz'),
                          ),
                          CupertinoDialogAction(
                            isDefaultAction: true,
                            onPressed: () => Navigator.pop(c),
                            child: Text(s('common.close')),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),

          if (authed) ...[
            const SizedBox(height: 20),
            AppPressable(
              onTap: () async {
                unawaited(HapticFeedback.lightImpact());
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
                if (confirm ?? false) {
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
                        fontSize: AppFontSize.body,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            AppPressable(
              onTap: () async {
                unawaited(HapticFeedback.heavyImpact());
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
                if ((confirm ?? false) && context.mounted) {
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
                      fontSize: AppFontSize.footnote,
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
            fontSize: AppFontSize.subhead,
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
                  fontSize: AppFontSize.body,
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
                  fontSize: AppFontSize.subhead,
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
          iconColor: AppColors.info,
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
          iconColor: AppColors.indigo,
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
          iconColor: AppColors.success,
          title: s('profile.currency'),
          value: currencies[settings.currency],
          onTap: () => _pick(
            context,
            s('profile.currency'),
            currencies,
            settings.currency,
            ctrl.setCurrency,
            footer: s(
              'profile.currency_rate_note',
            ).replaceAll('{rate}', moneyUzsLabel(settings.usdRate)),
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
    void Function(T) onSelect, {
    String? footer,
  }) {
    Navigator.of(context, rootNavigator: true).push(
      CupertinoPageRoute<void>(
        builder: (ctx) => _OptionsPickerPage<T>(
          title: title,
          options: options,
          current: current,
          footer: footer,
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
    this.footer,
  });

  final String? footer;

  final String title;
  final Map<T, String> options;
  final T current;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final cardBg = context.cardColor;
    final border = context.hairline;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: Tooltip(
            message: stringsOf(context)('common.back'),
            child: IconTheme.merge(
              data: IconThemeData(
                color: Theme.of(context).colorScheme.onSurface,
              ),
              child: const BackButtonIcon(),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          children: [
            DecoratedBox(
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
                                    fontSize: AppFontSize.callout,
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
            if (footer != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Text(
                  footer!,
                  style: TextStyle(
                    color: context.muted,
                    fontSize: AppFontSize.footnote,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

Future<void> openMyMasterProfile(BuildContext context, WidgetRef ref) async {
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
  if (id != null && context.mounted) unawaited(context.push(Routes.master(id)));
}
