import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';

import '../../app/router.dart';
import '../../app/settings_controller.dart';

class RateAppController {
  RateAppController(this._ref);
  final Ref _ref;

  static const _afterTime = Duration(minutes: 2);
  static const _afterScreens = 6;
  static const _snooze = Duration(days: 3);
  // Yangi foydalanuvchidan birinchi kunlardayoq baho so'ralmaydi.
  static const _minAge = Duration(days: 3);

  static const _kDone = 'ph_rate_done';
  static const _kNextAt = 'ph_rate_next_at';
  static const _kFirstSeen = 'ph_rate_first_seen';

  bool _started = false;
  bool _shown = false;
  int _screens = 0;
  String? _lastPath;
  Timer? _timer;

  void start() {
    if (_started) return;
    _started = true;
    final prefs = _ref.read(sharedPrefsProvider);
    if (prefs.getBool(_kDone) ?? false) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final firstSeen = prefs.getInt(_kFirstSeen);
    if (firstSeen == null) {
      prefs.setInt(_kFirstSeen, now);
      return;
    }
    if (now - firstSeen < _minAge.inMilliseconds) return;
    final nextAt = prefs.getInt(_kNextAt) ?? 0;
    if (now < nextAt) return;

    _timer = Timer(_afterTime, _maybeShow);
    _ref.read(routerProvider).routerDelegate.addListener(_onNavigate);
  }

  void _onNavigate() {
    final path = _currentPath();
    if (path == null || path == _lastPath) return;
    _lastPath = path;
    if (++_screens >= _afterScreens) _maybeShow();
  }

  String? _currentPath() {
    try {
      return _ref
          .read(routerProvider)
          .routerDelegate
          .currentConfiguration
          .uri
          .path;
    } catch (_) {
      return null;
    }
  }

  void _stop() {
    _timer?.cancel();
    _ref.read(routerProvider).routerDelegate.removeListener(_onNavigate);
  }

  Future<void> _maybeShow() async {
    if (_shown) return;
    final path = _currentPath() ?? '';
    if (path.startsWith(Routes.language) ||
        path.startsWith(Routes.login) ||
        path.startsWith(Routes.registerFlow)) {
      return;
    }
    _shown = true;
    _stop();

    final prefs = _ref.read(sharedPrefsProvider);
    try {
      final review = InAppReview.instance;
      if (await review.isAvailable()) {
        await review.requestReview();
        await prefs.setBool(_kDone, true);
        return;
      }
    } catch (_) {}
    await prefs.setInt(
      _kNextAt,
      DateTime.now().add(_snooze).millisecondsSinceEpoch,
    );
  }
}

final rateAppProvider = Provider<RateAppController>(RateAppController.new);
