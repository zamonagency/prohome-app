import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/security/play_integrity_service.dart';
import '../features/notifications/push_notifications_controller.dart';
import '../features/promo/promo_gate.dart';
import '../features/rate/rate_app.dart';
import '../features/update/app_update.dart';
import '../features/wallet/wallet_repository.dart';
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
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: dark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness: dark
            ? Brightness.light
            : Brightness.dark,
        systemNavigationBarContrastEnforced: false,
      ),
    );

    return MaterialApp.router(
      title: 'ProHome',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
      ),
      themeMode: settings.themeMode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: router,
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        minScaleFactor: 0.9,
        maxScaleFactor: 1.3,
        child: UpdateGate(
          child: PromoGate(child: child ?? const SizedBox.shrink()),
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
