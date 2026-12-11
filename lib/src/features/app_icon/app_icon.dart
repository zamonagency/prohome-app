import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Home-screen icon switcher (Android `<activity-alias>` variants).
///
/// Which icon is shown:
/// 1. Remote Config `app_icon` = `green` / `dark` / `newyear` (a campaign) —
///    always wins.
/// 2. Otherwise from 1 December to 15 January (Asia/Tashkent) — `newyear`,
///    unless Remote Config `newyear_icon` is false.
/// 3. Otherwise on Fridays (Asia/Tashkent) — `juma` ("Juma muborak"),
///    unless Remote Config `juma_icon` is false.
/// 4. Otherwise `default`.
///
/// The switch is applied when the app goes to the background — some
/// launchers restart the task or refresh the shortcut when the icon changes,
/// and that must not happen while the user is using the app.
class AppIconService with WidgetsBindingObserver {
  AppIconService._();
  static final instance = AppIconService._();

  static const campaigns = {'green', 'dark', 'newyear'};
  static const _channel = MethodChannel('uz.prohome/app_icon');

  String _campaign = 'default';
  bool _jumaEnabled = true;
  bool _newYearEnabled = true;
  bool _started = false;

  bool get _supported => !kIsWeb && Platform.isAndroid;

  /// Call once at startup; works even if Remote Config never loads.
  void start() {
    if (_started || !_supported) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
  }

  /// Remote Config values (`app_icon`, `juma_icon`, `newyear_icon`).
  void configure({String? campaign, bool? juma, bool? newYear}) {
    final v = (campaign ?? '').trim().toLowerCase();
    _campaign = campaigns.contains(v) ? v : 'default';
    if (juma != null) _jumaEnabled = juma;
    if (newYear != null) _newYearEnabled = newYear;
    start();
  }

  @visibleForTesting
  static String resolve({
    required String campaign,
    required bool jumaEnabled,
    required DateTime nowUtc,
    bool newYearEnabled = true,
  }) {
    if (campaigns.contains(campaign)) return campaign;
    final tashkent = nowUtc.toUtc().add(const Duration(hours: 5));
    final newYearSeason =
        tashkent.month == DateTime.december ||
        (tashkent.month == DateTime.january && tashkent.day <= 15);
    if (newYearEnabled && newYearSeason) return 'newyear';
    if (jumaEnabled && tashkent.weekday == DateTime.friday) return 'juma';
    return 'default';
  }

  String get _wanted {
    // Debug-only override: flutter run --dart-define=APP_ICON=juma
    const forced = String.fromEnvironment('APP_ICON');
    if (kDebugMode && forced.isNotEmpty) return forced;
    return resolve(
      campaign: _campaign,
      jumaEnabled: _jumaEnabled,
      newYearEnabled: _newYearEnabled,
      nowUtc: DateTime.now().toUtc(),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) unawaited(_apply());
  }

  Future<void> _apply() async {
    final want = _wanted;
    try {
      final current = await _channel.invokeMethod<String>('current');
      if (current != want) {
        await _channel.invokeMethod<bool>('set', {'name': want});
      }
    } catch (_) {}
  }
}
