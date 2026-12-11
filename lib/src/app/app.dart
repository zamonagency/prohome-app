import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/security/play_integrity_service.dart';
import '../features/notifications/push_notifications_controller.dart';
import '../features/promo/promo_gate.dart';
import '../features/rate/rate_app.dart';
import '../features/update/app_update.dart';
import '../features/wallet/wallet_repository.dart';
import '../l10n/strings.dart';
import 'router.dart';
import 'settings_controller.dart';
import 'theme.dart';

class ProHomeApp extends ConsumerWidget {
  const ProHomeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final router = ref.watch(routerProvider);
    ref.read(pushNotificationsControllerProvider).setup();
    ref.read(rateAppProvider).start();
    ref.read(walletProvider);
    ref.read(playIntegrityServiceProvider).warmUp();

    final dark =
        _resolvedBrightness(context, settings.themeMode) == Brightness.dark;
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    final overlay = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: dark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: dark
          ? Brightness.light
          : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
      systemStatusBarContrastEnforced: false,
    );
    SystemChrome.setSystemUIOverlayStyle(overlay);

    return MaterialApp.router(
      title: 'ProHome',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
      ),
      // Flutter'ning o'z yozuvlari ("Back", sana tanlash) ham ilova tilida.
      locale: Locale(settings.lang.name),
      supportedLocales: [for (final l in AppLang.values) Locale(l.name)],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      themeMode: settings.themeMode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: router,
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        minScaleFactor: 0.9,
        maxScaleFactor: 1.3,
        // Birinchi sahifaning AppBar'i yuqoridagi sozlamani bosib ketadi —
        // pastki panel uchun u butun ilovada amal qilsin.
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlay,
          child: UpdateGate(
            child: PromoGate(child: child ?? const SizedBox.shrink()),
          ),
        ),
      ),
    );
  }
}

Brightness _resolvedBrightness(BuildContext context, ThemeMode mode) {
  if (mode == ThemeMode.dark) return Brightness.dark;
  if (mode == ThemeMode.light) return Brightness.light;
  return MediaQuery.platformBrightnessOf(context);
}
