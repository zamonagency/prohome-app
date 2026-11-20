import 'dart:async';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/router.dart';

/// Reklama (promo) oynasi — ilova har ochilganda (har bir ishga tushishda,
/// sessiyada bir marta) to'liq ekran ustida ko'rsatiladi.
///
/// Firebase Remote Config orqali reliz qilmasdan boshqarish mumkin:
///   * `promo_enabled` (bool, standart `true`) — o'chirish uchun `false`.
///   * `promo_link` (string, standart bo'sh) — rasm bosilganda ochiladigan
///     manzil: `https://...` tashqi havola yoki `/newbuilds` kabi ilova
///     ichidagi yo'l. Bo'sh bo'lsa, rasm bosilganda hech narsa qilmaydi.
const _promoAsset = 'assets/images/promo_qir_guli_city.jpg';

/// `MaterialApp.builder` ichida (Navigator'dan tashqarida) qo'yiladi —
/// shuning uchun dialog emas, o'zimizning qatlam.
class PromoGate extends ConsumerStatefulWidget {
  const PromoGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<PromoGate> createState() => _PromoGateState();
}

class _PromoGateState extends ConsumerState<PromoGate> {
  bool _visible = false;
  String _link = '';

  @override
  void initState() {
    super.initState();
    unawaited(_init());
  }

  Future<void> _init() async {
    // Rasmni oldindan keshlaymiz — oyna "sakrab" chiqmasin.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) precacheImage(const AssetImage(_promoAsset), context);
    });
    var enabled = true;
    try {
      final rc = FirebaseRemoteConfig.instance;
      // fetchAndActivate'ni AppUpdateController bajaradi; bu yerda faqat
      // oxirgi faollashtirilgan qiymatlar o'qiladi (kutib qolmaslik uchun).
      // setDefaults chaqirilmaydi — u AppUpdateController'ning standart
      // qiymatlarini almashtirib yuborishi mumkin. Konsolda kalit yo'q
      // bo'lsa (static), standart: yoqilgan.
      final v = rc.getValue('promo_enabled');
      enabled = v.source == ValueSource.valueStatic || v.asBool();
      _link = rc.getString('promo_link').trim();
    } catch (_) {
      // Firebase yo'q — standart: ko'rsatiladi.
    }
    // Ilova birinchi kadrni chizib olsin, keyin oyna chiqadi.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (mounted && enabled) setState(() => _visible = true);
  }

  void _close() => setState(() => _visible = false);

  Future<void> _open() async {
    final link = _link;
    if (link.isEmpty) return;
    _close();
    if (link.startsWith('/')) {
      ref.read(routerProvider).push(link);
    } else {
      final uri = Uri.tryParse(link);
      if (uri != null) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: _visible
                ? _PromoOverlay(onClose: _close, onTap: _open)
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}

class _PromoOverlay extends StatelessWidget {
  const _PromoOverlay({required this.onClose, required this.onTap});
  final VoidCallback onClose;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.75),
      child: GestureDetector(
        // Fon bosilganda yopiladi.
        behavior: HitTestBehavior.opaque,
        onTap: onClose,
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    GestureDetector(
                      onTap: onTap,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: AspectRatio(
                          aspectRatio: 941 / 1672,
                          child: Image.asset(_promoAsset, fit: BoxFit.cover),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Semantics(
                        button: true,
                        label: MaterialLocalizations.of(
                          context,
                        ).closeButtonLabel,
                        child: GestureDetector(
                          onTap: onClose,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.55),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.4),
                              ),
                            ),
                            child: const Icon(
                              CupertinoIcons.xmark,
                              color: Colors.white,
                              size: 18,
                            ),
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
      ),
    );
  }
}
