import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/settings_controller.dart';
import '../../app/theme.dart';
import '../../common/widgets/app_pressable.dart';
import '../realestate/real_estate_repository.dart';
import 'regions_data.dart';

class RegionDetailPage extends ConsumerStatefulWidget {
  const RegionDetailPage({super.key, required this.slug});
  final String slug;

  @override
  ConsumerState<RegionDetailPage> createState() => _RegionDetailPageState();
}

class _RegionDetailPageState extends ConsumerState<RegionDetailPage> {
  final _map = MapController();
  String? _selectedDistrict;

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  UzRegion? get region => regionBySlug(widget.slug);

  GeoBounds get _currentBounds {
    final b = _map.camera.visibleBounds;
    return GeoBounds(
      swLat: b.southWest.latitude,
      swLng: b.southWest.longitude,
      neLat: b.northEast.latitude,
      neLng: b.northEast.longitude,
    );
  }

  void _searchEstatesHere() {
    context.push(Routes.estates, extra: RealEstateFilter(bbox: _currentBounds));
  }

  void _searchJobsHere() {
    context.push(Routes.jobs, extra: _currentBounds);
  }

  void _focusDistrict(String name) {
    setState(() => _selectedDistrict = name);
    final query = name.replaceAll(RegExp(r'\s+(shahri|tumani)$'), '').trim();
    context.push(Routes.estates, extra: RealEstateFilter(search: query));
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final r = region;
    if (r == null) return const NotFoundPage();

    return Scaffold(
      appBar: AppBar(title: Text(r.name)),
      body: Column(
        children: [
          SizedBox(
            height: 280,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _map,
                  options: MapOptions(
                    initialCenter: r.center,
                    initialZoom: 9,
                    interactionOptions: const InteractionOptions(
                      flags:
                          InteractiveFlag.pinchZoom |
                          InteractiveFlag.drag |
                          InteractiveFlag.doubleTapZoom,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'uz.prohome.b2c',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: r.center,
                          width: 44,
                          height: 44,
                          child: const Icon(
                            CupertinoIcons.location_solid,
                            color: AppColors.danger,
                            size: 40,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: _MapActionButton(
                          icon: CupertinoIcons.building_2_fill,
                          label: s('map.search_here'),
                          onTap: _searchEstatesHere,
                          filled: true,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: _MapActionButton(
                          icon: CupertinoIcons.briefcase_fill,
                          label: s('cat.jobs'),
                          onTap: _searchJobsHere,
                          filled: false,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                s('map.pick_district'),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: AppFontSize.footnote,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: r.districts.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final d = r.districts[i];
                final sel = d == _selectedDistrict;
                return AppPressable(
                  onTap: () => _focusDistrict(d),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: sel
                          ? AppColors.primary.withValues(alpha: 0.10)
                          : context.colors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: sel ? AppColors.primary : context.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          CupertinoIcons.location_solid,
                          size: 16,
                          color: sel ? AppColors.primary : context.muted,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            d,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: sel ? AppColors.primary : null,
                            ),
                          ),
                        ),
                        Icon(
                          CupertinoIcons.chevron_right,
                          size: 15,
                          color: context.muted,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MapActionButton extends StatelessWidget {
  const _MapActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.filled,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : context.colors.onSurface;
    final content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 17, color: fg),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w700,
              fontSize: AppFontSize.caption,
            ),
          ),
        ),
      ],
    );
    return SizedBox(
      height: 48,
      child: CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        color: filled ? AppColors.primary : (context.cardColor),
        borderRadius: BorderRadius.circular(14),
        onPressed: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: content,
      ),
    );
  }
}
