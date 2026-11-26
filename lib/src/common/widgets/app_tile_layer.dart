import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

/// Xarita plitkalari: yorug' rejimda OpenStreetMap, qorong'i rejimda
/// CARTO Dark Matter — qorong'i ekranda oq xarita ko'zni qamashtirmasin.
class AppTileLayer extends StatelessWidget {
  const AppTileLayer({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return dark
        ? TileLayer(
            urlTemplate:
                'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
            subdomains: const ['a', 'b', 'c', 'd'],
            retinaMode: RetinaMode.isHighDensity(context),
            userAgentPackageName: 'uz.prohome.b2c',
          )
        : TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'uz.prohome.b2c',
          );
  }
}
