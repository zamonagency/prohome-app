import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../realestate/real_estate_model.dart';
import '../realestate/real_estate_repository.dart';

final locationPermissionProvider = FutureProvider<LocationPermission>((
  ref,
) async {
  try {
    return await Geolocator.checkPermission();
  } catch (_) {
    return LocationPermission.unableToDetermine;
  }
});

Future<void> requestNearbyLocation(WidgetRef ref) async {
  try {
    await Geolocator.requestPermission();
  } catch (_) {}
  ref
    ..invalidate(locationPermissionProvider)
    ..invalidate(currentPositionProvider);
}

final currentPositionProvider = FutureProvider<Position?>((ref) async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    final perm = await ref.watch(locationPermissionProvider.future);
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      return null;
    }
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 8),
      ),
    );
  } catch (_) {
    return null;
  }
});

final nearbyEstatesProvider = FutureProvider<List<RealEstate>>((ref) async {
  final pos = await ref.watch(currentPositionProvider.future);
  if (pos == null) return const [];
  try {
    final res = await ref
        .watch(realEstateRepositoryProvider)
        .mapSearch(
          limit: 10,
          near: GeoPoint(pos.latitude, pos.longitude),
          radiusMeters: 10000,
        );
    return res.items;
  } catch (_) {
    return const [];
  }
});
