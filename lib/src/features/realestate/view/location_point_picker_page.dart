import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/common.dart';

class LocationPointPickerPage extends ConsumerStatefulWidget {
  const LocationPointPickerPage({super.key, this.initial, this.approximate});
  final LatLng? initial;

  final LatLng? approximate;

  static Future<LatLng?> show(
    BuildContext context, {
    LatLng? initial,
    LatLng? approximate,
  }) {
    return Navigator.of(context, rootNavigator: true).push<LatLng>(
      CupertinoPageRoute(
        builder: (_) =>
            LocationPointPickerPage(initial: initial, approximate: approximate),
      ),
    );
  }

  @override
  ConsumerState<LocationPointPickerPage> createState() =>
      _LocationPointPickerPageState();
}

class _LocationPointPickerPageState
    extends ConsumerState<LocationPointPickerPage> {
  late final _map = MapController();
  late LatLng _center =
      widget.initial ??
      widget.approximate ??
      const LatLng(41.311081, 69.240562);
  late bool _confirmed = widget.initial != null;
  bool _locating = false;

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  Future<void> _useMyLocation() async {
    unawaited(HapticFeedback.lightImpact());
    setState(() => _locating = true);
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (mounted) {
          unawaited(
            showAppErrorDialog(
              context,
              ref.read(stringsProvider)('map.location_permission_denied'),
            ),
          );
        }
        return;
      }
      if (!await Geolocator.isLocationServiceEnabled()) {
        if (mounted) {
          unawaited(
            showAppErrorDialog(
              context,
              ref.read(stringsProvider)('map.location_service_disabled'),
            ),
          );
        }
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      final p = LatLng(pos.latitude, pos.longitude);
      setState(() {
        _center = p;
        _confirmed = true;
      });
      _map.move(p, 16);
    } catch (_) {
      if (mounted) {
        unawaited(
          showAppErrorDialog(
            context,
            ref.read(stringsProvider)('map.location_detect_failed'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(s('map.pick_point_title')),
        actions: [
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            minimumSize: const Size(0, 32),
            onPressed: _confirmed
                ? () {
                    HapticFeedback.mediumImpact();
                    Navigator.of(context).pop(_center);
                  }
                : null,
            child: Text(
              s('map.pick_point_select'),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: _confirmed ? context.primaryText : context.muted,
                fontSize: AppFontSize.body,
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        alignment: Alignment.center,
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: widget.initial != null ? 16 : 12,
              onPositionChanged: (pos, hasGesture) {
                if (!hasGesture) return;
                _center = pos.center;
                if (!_confirmed) setState(() => _confirmed = true);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'uz.prohome.b2c',
              ),
            ],
          ),
          const IgnorePointer(
            child: Padding(
              padding: EdgeInsets.only(bottom: 36),
              child: Icon(
                CupertinoIcons.location_solid,
                color: AppColors.danger,
                size: 40,
              ),
            ),
          ),
          if (!_confirmed)
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: context.cardColor,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: context.softShadow,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        CupertinoIcons.hand_draw,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          s('map.pick_point_hint'),
                          style: const TextStyle(
                            fontSize: AppFontSize.footnote,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Positioned(
            right: 16,
            bottom: 24,
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFDDE1E8), width: 0.5),
              ),
              child: CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: _locating ? null : _useMyLocation,
                child: _locating
                    ? const CupertinoActivityIndicator(color: AppColors.primary)
                    : const Icon(
                        CupertinoIcons.location_fill,
                        color: AppColors.primary,
                        size: 22,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
