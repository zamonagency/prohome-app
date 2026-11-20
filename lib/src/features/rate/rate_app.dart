import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';

import '../../app/router.dart';
import '../../app/settings_controller.dart';

/// "Ilovani baholang" — foydalanuvchi ilovada biroz vaqt o'tkazgach
/// ([_afterTime]) yoki bir nechta sahifani ko'rib chiqqach ([_afterScreens])
/// Google Play'ning standart baholash oynasi bir marta so'raladi.
class RateAppController {
  RateAppController(this._ref);
  final Ref _ref;

  static const _afterTime = Duration(minutes: 2);
  static const _afterScreens = 6;
  static const _snooze = Duration(days: 3);

  static const _kDone = 'ph_rate_done';
  static const _kNextAt = 'ph_rate_next_at';

  bool _started = false;
  bool _shown = false;
  int _screens = 0;
  String? _lastPath;
  Timer? _timer;

  /// Ilova ochilganda bir marta chaqiriladi.
  void start() {
    if (_started) return;
    _started = true;
    final prefs = _ref.read(sharedPrefsProvider);
    if (prefs.getBool(_kDone) ?? false) return;
    final nextAt = prefs.getInt(_kNextAt) ?? 0;
    if (DateTime.now().millisecondsSinceEpoch < nextAt) return;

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
    // Login / ro'yxatdan o'tish jarayonini bo'lmaymiz — keyingi sahifada.
    final path = _currentPath() ?? '';
    if (path.startsWith(Routes.login) || path.startsWith(Routes.registerFlow)) {
      return;
    }
    _shown = true;
    _stop();

    // Google Play'ning o'z (ilova ichidagi) baholash oynasi — boshqa
    // ilovalardagi kabi. Ko'rsatish-ko'rsatmaslikni Google o'zi hal qiladi
    // (kvota), shuning uchun bir marta so'raymiz va qayta urinmaymiz.
    final prefs = _ref.read(sharedPrefsProvider);
    try {
      final review = InAppReview.instance;
      if (await review.isAvailable()) {
        await review.requestReview();
        await prefs.setBool(_kDone, true);
        return;
      }
    } catch (_) {}
    // Hozir imkoni bo'lmadi (masalan, Play Store yo'q) — keyinroq qayta.
    await prefs.setInt(
      _kNextAt,
      DateTime.now().add(_snooze).millisecondsSinceEpoch,
    );
  }
}

final rateAppProvider = Provider<RateAppController>(
  (ref) => RateAppController(ref),
);
