import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';

/// Tuman/shahar nomidan taxminiy markaz (OpenStreetMap Nominatim).
/// Serverda tumanlar koordinatasi yo'q — xaritada nuqta tanlash oynasi
/// shahar markazida emas, tanlangan tumanda ochilishi uchun. Natija
/// xotirada saqlanadi; xato yoki javob bo'lmasa `null`.
class AreaGeocoder {
  AreaGeocoder._();
  static final instance = AreaGeocoder._();

  final _cache = <String, LatLng?>{};
  final _dio = Dio(
    BaseOptions(
      baseUrl: 'https://nominatim.openstreetmap.org',
      connectTimeout: const Duration(seconds: 4),
      receiveTimeout: const Duration(seconds: 4),
      // Nominatim siyosati: ilovani tanituvchi User-Agent majburiy.
      headers: {'User-Agent': 'ProHome-mobile (uz.prohome.b2c)'},
    ),
  );

  Future<LatLng?> center(String? name) async {
    final q = name?.trim() ?? '';
    if (q.isEmpty) return null;
    if (_cache.containsKey(q)) return _cache[q];
    LatLng? out;
    try {
      final res = await _dio.get<List<dynamic>>(
        '/search',
        queryParameters: {
          'q': q,
          'countrycodes': 'uz',
          'format': 'json',
          'limit': 1,
        },
      );
      final first = (res.data ?? const []).cast<Map<dynamic, dynamic>>();
      if (first.isNotEmpty) {
        final lat = double.tryParse('${first.first['lat']}');
        final lon = double.tryParse('${first.first['lon']}');
        if (lat != null && lon != null) out = LatLng(lat, lon);
      }
    } catch (_) {}
    _cache[q] = out;
    return out;
  }
}
