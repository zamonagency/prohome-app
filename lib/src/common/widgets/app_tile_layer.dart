import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

/// Xarita plitkalari: OpenStreetMap. Qorong'i rejimda plitkalar rangi
/// teskari qilinadi — qorong'i ekranda oq xarita ko'zni qamashtirmasin.
///
/// CARTO Dark Matter 26.11 dan API kalitsiz "API KEY REQUIRED" rasmini
/// qaytaradi, shuning uchun undan voz kechildi.
class AppTileLayer extends StatelessWidget {
  const AppTileLayer({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      userAgentPackageName: 'uz.prohome.b2c',
      tileBuilder: dark ? darkModeTileBuilder : null,
    );
  }
}
