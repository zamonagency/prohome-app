import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../realestate/real_estate_model.dart';
import '../realestate/real_estate_repository.dart';

/// Birinchi marta ochilganda joylashuvga ruxsat so'raydi (agar hali
/// so'ralmagan/rad etilmagan bo'lsa) — ruxsat berilsa, atrofdagi
/// e'lonlarni ko'rsatish uchun ishlatiladi. Har qanday xatoda/rad
/// etilganda ham ilova oddiy ishlashda davom etadi (`null` qaytadi).
final currentPositionProvider = FutureProvider<Position?>((ref) async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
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

/// Joylashuv ma'lum bo'lsa — shu nuqtadan aniq 10 km radiusdagi, eng
/// yaqinidan boshlab saralangan e'lonlar (`GET /real-estates/map`).
final nearbyEstatesProvider = FutureProvider<List<RealEstate>>((ref) async {
  final pos = await ref.watch(currentPositionProvider.future);
  if (pos == null) return const [];
  try {
    // `/real-estates/map` — aniq 10 km radius (server maksimumi), masofa bo'yicha.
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
