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

/// E'lon qo'shishda xarita nuqtasini (latitude/longitude) tanlash —
/// backendda bu ikkalasi ham MAJBURIY. Xaritani surib, markazdagi
/// pin bilan aniq nuqtani belgilaydi; "Joylashuvim" tugmasi GPS orqali
/// tezda o'sha yerga o'tkazadi.
class LocationPointPickerPage extends ConsumerStatefulWidget {
  const LocationPointPickerPage({super.key, this.initial});
  final LatLng? initial;

  static Future<LatLng?> show(BuildContext context, {LatLng? initial}) {
    return Navigator.of(context).push<LatLng>(
      CupertinoPageRoute(
        builder: (_) => LocationPointPickerPage(initial: initial),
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
      widget.initial ?? const LatLng(41.311081, 69.240562); // Toshkent
  bool _locating = false;

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  Future<void> _useMyLocation() async {
    HapticFeedback.lightImpact();
    setState(() => _locating = true);
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (mounted) {
          showAppErrorDialog(
            context,
            ref.read(stringsProvider)('map.location_permission_denied'),
          );
        }
        return;
      }
      if (!await Geolocator.isLocationServiceEnabled()) {
        if (mounted) {
          showAppErrorDialog(
            context,
            ref.read(stringsProvider)('map.location_service_disabled'),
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
      setState(() => _center = p);
      _map.move(p, 16);
    } catch (_) {
      if (mounted) {
        showAppErrorDialog(
          context,
          ref.read(stringsProvider)('map.location_detect_failed'),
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
            onPressed: () {
              HapticFeedback.mediumImpact();
              Navigator.of(context).pop(_center);
            },
            child: Text(
              s('map.pick_point_select'),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: context.primaryText,
                fontSize: 15,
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
              initialZoom: 14,
              onPositionChanged: (pos, hasGesture) {
                if (hasGesture) _center = pos.center;
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'uz.prohome.b2c',
              ),
            ],
          ),
          // Markazda qotib turadigan pin — xarita surilganda shu nuqta tanlanadi.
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
                    ? const CupertinoActivityIndicator(
                        color: AppColors.primary,
                        radius: 10,
                      )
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
