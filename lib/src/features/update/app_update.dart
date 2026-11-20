import 'dart:async';
import 'dart:io' show Platform;

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/settings_controller.dart';
import '../../app/theme.dart';

/// Ilova yangilanishi ikki manbadan boshqariladi:
///   1) Firebase Remote Config — `min_version`/`latest_version` orqali
///      o'zimiz belgilagan majburiy/ixtiyoriy yangilash (konsolda qo'lda
///      yozilishi kerak, lekin "min_version"ni majburan oshirish imkonini
///      beradi — masalan API breaking change bo'lsa).
///   2) Play Store'ning o'zi (`in_app_update`, faqat Android) — hech qanday
///      qo'lda sozlashsiz, Play'da yangi versiya chiqishi bilanoq fon
///      rejimida yuklab oladi ("flexible update"), shunda konsolni
///      yangilashni unutib qo'ysak ham foydalanuvchi baribir taklif ko'radi.
enum UpdateKind { none, optional, required }

class UpdateState {
  const UpdateState({
    this.kind = UpdateKind.none,
    this.url = _playUrl,
    this.flexibleReady = false,
  });
  final UpdateKind kind;
  final String url;

  /// Play Store orqali fon rejimida yuklab olingan yangilanish o'rnatishga
  /// tayyor ("flexible update" bosqichi tugadi).
  final bool flexibleReady;
}

const _playUrl = 'https://play.google.com/store/apps/details?id=uz.prohome.b2c';

class AppUpdateController extends Notifier<UpdateState> {
  StreamSubscription<RemoteConfigUpdate>? _sub;

  @override
  UpdateState build() {
    ref.onDispose(() => _sub?.cancel());
    unawaited(_init());
    return const UpdateState();
  }

  Future<void> _init() async {
    try {
      final rc = FirebaseRemoteConfig.instance;
      await rc.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: kDebugMode
              ? Duration.zero
              : const Duration(hours: 1),
        ),
      );
      await rc.setDefaults(const {
        'min_version': '0.0.0',
        'latest_version': '0.0.0',
        'update_url': _playUrl,
      });
      await rc.fetchAndActivate();
      await _evaluate();
      _sub = rc.onConfigUpdated.listen((_) async {
        await rc.activate();
        await _evaluate();
      });
    } catch (_) {
      // Firebase sozlanmagan yoki internet yo'q — ilova oddiy davom etadi.
    }
    unawaited(_checkPlayStore());
  }

  /// Play Store'dan to'g'ridan-to'g'ri so'raydi: agar nashr qilingan versiya
  /// hoziridan yangiroq bo'lsa, fonda yuklab olishni boshlaydi. Faqat
  /// Android'da ishlaydi (iOS'da bunday API yo'q) va faqat qurilmada Play
  /// Store orqali o'rnatilgan bo'lsa natija beradi (sideload/emulyatorda
  /// xatolik qaytaradi — shuning uchun hech narsani buzmasligi uchun
  /// butunlay jim yutiladi).
  Future<void> _checkPlayStore() async {
    if (kIsWeb || !Platform.isAndroid) return;
    // Remote Config allaqachon majburiy yangilashni ko'rsatayotgan bo'lsa,
    // foydalanuvchi baribir do'konga yo'naltiriladi — qo'shimcha fon
    // yuklashga hojat yo'q.
    if (state.kind == UpdateKind.required) return;
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability != UpdateAvailability.updateAvailable) {
        return;
      }
      await InAppUpdate.startFlexibleUpdate();
      state = UpdateState(
        kind: state.kind,
        url: state.url,
        flexibleReady: true,
      );
    } catch (_) {
      // Play Store mavjud emas (sideload/emulyator) yoki tarmoq xatosi —
      // Remote Config'ga asoslangan taklif baribir ishlayveradi.
    }
  }

  /// "O'rnatish" — fonda yuklangan yangilanishni o'rnatib, ilovani
  /// qayta ishga tushiradi.
  Future<void> completeFlexibleUpdate() async {
    try {
      await InAppUpdate.completeFlexibleUpdate();
    } catch (_) {
      // Foydalanuvchi keyinroq qayta ochganda ham amalga oshadi.
    }
  }

  Future<void> _evaluate() async {
    final rc = FirebaseRemoteConfig.instance;
    final current = (await PackageInfo.fromPlatform()).version;
    final url = rc.getString('update_url').trim();
    final kind = _compare(current, rc.getString('min_version')) < 0
        ? UpdateKind.required
        : _compare(current, rc.getString('latest_version')) < 0
        ? UpdateKind.optional
        : UpdateKind.none;
    state = UpdateState(
      kind: kind,
      url: url.isEmpty ? _playUrl : url,
      flexibleReady: state.flexibleReady,
    );
  }

  /// "Keyinroq" — faqat shu sessiya uchun yashiriladi.
  void dismiss() {
    state = UpdateState(url: state.url);
  }
}

/// `1.2.10` > `1.2.9` — raqamli, qism-qism taqqoslash.
int _compare(String a, String b) {
  List<int> parts(String v) => v
      .split('+')
      .first
      .split('-')
      .first
      .trim()
      .split('.')
      .map((p) => int.tryParse(p) ?? 0)
      .toList();
  final x = parts(a), y = parts(b);
  for (var i = 0; i < 3; i++) {
    final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
    if (d != 0) return d.sign;
  }
  return 0;
}

final appUpdateProvider = NotifierProvider<AppUpdateController, UpdateState>(
  AppUpdateController.new,
);

/// `MaterialApp.builder` ichida ilova ustiga qo'yiladi (Navigator'dan
/// tashqarida — shuning uchun dialog emas, o'zimizning qatlam).
class UpdateGate extends ConsumerWidget {
  const UpdateGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final update = ref.watch(appUpdateProvider);
    final s = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    Future<void> open() =>
        launchUrl(Uri.parse(update.url), mode: LaunchMode.externalApplication);

    if (update.kind == UpdateKind.required) {
      return Material(
        color: theme.scaffoldBackgroundColor,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          CupertinoIcons.arrow_down_circle_fill,
                          size: 56,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      s('update.title'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      s('update.required_body'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isDark ? Colors.white70 : Colors.black54,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: CupertinoButton(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(16),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        onPressed: open,
                        child: Text(
                          s('update.action'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Fonda yuklab olingan Play Store yangilanishi bo'lsa, u ustun turadi;
    // aks holda Remote Config'ning ixtiyoriy taklifi ko'rsatiladi.
    final showBanner = update.flexibleReady || update.kind == UpdateKind.optional;
    final bannerText = update.flexibleReady
        ? s('update.flexible_ready_body')
        : s('update.optional_body');
    final bannerActionLabel = update.flexibleReady
        ? s('update.install')
        : s('update.action');
    final bannerAction = update.flexibleReady
        ? () => ref.read(appUpdateProvider.notifier).completeFlexibleUpdate()
        : open;

    return Stack(
      children: [
        child,
        if (showBanner)
          Positioned(
            left: 16,
            right: 16,
            bottom: 0,
            child: SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 84),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E2638) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.16)
                            : Colors.black.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(
                                  alpha: 0.12,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Center(
                                child: Icon(
                                  CupertinoIcons.arrow_down_circle_fill,
                                  color: AppColors.primary,
                                  size: 24,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                bannerText,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            CupertinoButton(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              minimumSize: Size.zero,
                              onPressed: () => ref
                                  .read(appUpdateProvider.notifier)
                                  .dismiss(),
                              child: Text(
                                s('update.later'),
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white70
                                      : Colors.black54,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            CupertinoButton(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              minimumSize: Size.zero,
                              onPressed: bannerAction,
                              child: Text(
                                bannerActionLabel,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
