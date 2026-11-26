import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../common/data/locations_repository.dart';
import '../realestate/real_estate_repository.dart';

class UzRegion {
  const UzRegion({
    required this.slug,
    required this.name,
    required this.center,
    required this.districts,
  });

  final String slug;
  final String name;
  final LatLng center;
  final List<String> districts;

  String get image => 'assets/images/regions/$slug.jpg';

  /// Localized display name; [name] stays the Uzbek key used for matching.
  String label(String Function(String) s) {
    final v = s('region.$slug');
    return v == 'region.$slug' ? name : v;
  }
}

const uzRegions = <UzRegion>[
  UzRegion(
    slug: 'tashkent_city',
    name: 'Toshkent shahri',
    center: LatLng(41.3111, 69.2797),
    districts: [
      'Bektemir',
      'Chilonzor',
      'Mirobod',
      'Mirzo Ulug‘bek',
      'Olmazor',
      'Sergeli',
      'Shayxontohur',
      'Uchtepa',
      'Yakkasaroy',
      'Yangihayot',
      'Yashnobod',
      'Yunusobod',
    ],
  ),
  UzRegion(
    slug: 'tashkent_region',
    name: 'Toshkent viloyati',
    center: LatLng(41.0, 69.6),
    districts: [
      'Nurafshon shahri',
      'Angren shahri',
      'Olmaliq shahri',
      'Ohangaron shahri',
      'Bekobod shahri',
      'Chirchiq shahri',
      'Yangiyo‘l shahri',
      'Bekobod tumani',
      'Bo‘ka',
      'Bo‘stonliq',
      'Chinoz',
      'Qibray',
      'Ohangaron tumani',
      'Oqqo‘rg‘on',
      'Parkent',
      'Piskent',
      'Quyichirchiq',
      'O‘rtachirchiq',
      'Yuqorichirchiq',
      'Toshkent tumani',
      'Yangiyo‘l tumani',
      'Zangiota',
    ],
  ),
  UzRegion(
    slug: 'andijan',
    name: 'Andijon',
    center: LatLng(40.7821, 72.3442),
    districts: [
      'Andijon shahri',
      'Xonobod shahri',
      'Andijon tumani',
      'Asaka',
      'Baliqchi',
      'Bo‘z',
      'Buloqboshi',
      'Izboskan',
      'Jalaquduq',
      'Xo‘jaobod',
      'Qo‘rg‘ontepa',
      'Marhamat',
      'Oltinko‘l',
      'Paxtaobod',
      'Shahrixon',
      'Ulug‘nor',
    ],
  ),
  UzRegion(
    slug: 'fergana',
    name: 'Farg‘ona',
    center: LatLng(40.3864, 71.7864),
    districts: [
      'Farg‘ona shahri',
      'Marg‘ilon shahri',
      'Qo‘qon shahri',
      'Quvasoy shahri',
      'Oltiariq',
      'Bag‘dod',
      'Beshariq',
      'Buvayda',
      'Dang‘ara',
      'Farg‘ona tumani',
      'Furqat',
      'Qo‘shtepa',
      'Quva',
      'Rishton',
      'So‘x',
      'Toshloq',
      'Uchko‘prik',
      'O‘zbekiston',
      'Yozyovon',
    ],
  ),
  UzRegion(
    slug: 'namangan',
    name: 'Namangan',
    center: LatLng(40.9983, 71.6726),
    districts: [
      'Namangan shahri',
      'Davlatobod',
      'Chortoq',
      'Chust',
      'Kosonsoy',
      'Mingbuloq',
      'Namangan tumani',
      'Norin',
      'Pop',
      'To‘raqo‘rg‘on',
      'Uychi',
      'Uchqo‘rg‘on',
      'Yangiqo‘rg‘on',
    ],
  ),
  UzRegion(
    slug: 'samarkand',
    name: 'Samarqand',
    center: LatLng(39.6270, 66.9750),
    districts: [
      'Samarqand shahri',
      'Kattaqo‘rg‘on shahri',
      'Bulung‘ur',
      'Ishtixon',
      'Jomboy',
      'Kattaqo‘rg‘on tumani',
      'Qo‘shrabot',
      'Narpay',
      'Nurobod',
      'Oqdaryo',
      'Paxtachi',
      'Payariq',
      'Pastdarg‘om',
      'Samarqand tumani',
      'Toyloq',
      'Urgut',
    ],
  ),
  UzRegion(
    slug: 'bukhara',
    name: 'Buxoro',
    center: LatLng(39.7680, 64.4550),
    districts: [
      'Buxoro shahri',
      'Kogon shahri',
      'Olot',
      'Buxoro tumani',
      'G‘ijduvon',
      'Jondor',
      'Kogon tumani',
      'Qorako‘l',
      'Qorovulbozor',
      'Peshku',
      'Romitan',
      'Shofirkon',
      'Vobkent',
    ],
  ),
  UzRegion(
    slug: 'khorezm',
    name: 'Xorazm (Xiva)',
    center: LatLng(41.3775, 60.3619),
    districts: [
      'Urganch shahri',
      'Xiva shahri',
      'Bog‘ot',
      'Gurlan',
      'Xonqa',
      'Hazorasp',
      'Xiva tumani',
      'Qo‘shko‘pir',
      'Shovot',
      'Urganch tumani',
      'Yangiariq',
      'Yangibozor',
      'Tuproqqal‘a',
    ],
  ),
  UzRegion(
    slug: 'navoi',
    name: 'Navoiy',
    center: LatLng(40.0844, 65.3792),
    districts: [
      'Navoiy shahri',
      'Zarafshon shahri',
      'G‘ozg‘on shahri',
      'Konimex',
      'Karmana',
      'Qiziltepa',
      'Xatirchi',
      'Navbahor',
      'Nurota',
      'Tomdi',
      'Uchquduq',
    ],
  ),
  UzRegion(
    slug: 'kashkadarya',
    name: 'Qashqadaryo',
    center: LatLng(38.8610, 65.7890),
    districts: [
      'Qarshi shahri',
      'Shahrisabz shahri',
      'Chiroqchi',
      'Dehqonobod',
      'G‘uzor',
      'Qamashi',
      'Qarshi tumani',
      'Koson',
      'Kasbi',
      'Kitob',
      'Ko‘kdala',
      'Mirishkor',
      'Muborak',
      'Nishon',
      'Shahrisabz tumani',
      'Yakkabog‘',
    ],
  ),
  UzRegion(
    slug: 'surkhandarya',
    name: 'Surxondaryo',
    center: LatLng(37.9410, 67.5710),
    districts: [
      'Termiz shahri',
      'Angor',
      'Bandixon',
      'Boysun',
      'Denov',
      'Jarqo‘rg‘on',
      'Qiziriq',
      'Qumqo‘rg‘on',
      'Muzrabot',
      'Oltinsoy',
      'Sariosiyo',
      'Sherobod',
      'Sho‘rchi',
      'Termiz tumani',
      'Uzun',
    ],
  ),
  UzRegion(
    slug: 'jizzakh',
    name: 'Jizzax',
    center: LatLng(40.1250, 67.8800),
    districts: [
      'Jizzax shahri',
      'Arnasoy',
      'Baxmal',
      'Do‘stlik',
      'Forish',
      'G‘allaorol',
      'Sharof Rashidov',
      'Mirzacho‘l',
      'Paxtakor',
      'Yangiobod',
      'Zomin',
      'Zafarobod',
      'Zarbdor',
    ],
  ),
  UzRegion(
    slug: 'syrdarya',
    name: 'Sirdaryo',
    center: LatLng(40.4830, 68.7870),
    districts: [
      'Guliston shahri',
      'Yangiyer shahri',
      'Shirin shahri',
      'Oqoltin',
      'Boyovut',
      'Guliston tumani',
      'Xovos',
      'Mirzaobod',
      'Sayxunobod',
      'Sardoba',
      'Sirdaryo tumani',
    ],
  ),
  UzRegion(
    slug: 'karakalpakstan',
    name: 'Qoraqalpog‘iston',
    center: LatLng(42.4600, 59.6100),
    districts: [
      'Nukus shahri',
      'Taxiatosh shahri',
      'Amudaryo',
      'Beruniy',
      'Bo‘zatov',
      'Chimboy',
      'Ellikqal‘a',
      'Kegeyli',
      'Mo‘ynoq',
      'Nukus tumani',
      'Qanliko‘l',
      'Qo‘ng‘irot',
      'Qorao‘zak',
      'Shumanay',
      'Taxtako‘pir',
      'To‘rtko‘l',
      'Xo‘jayli',
    ],
  ),
];

UzRegion? regionBySlug(String slug) {
  for (final r in uzRegions) {
    if (r.slug == slug) return r;
  }
  return null;
}

String _norm(String v) => v
    .toLowerCase()
    .replaceAll(RegExp("[\u2018\u2019\u02BB\u02BC'`]"), '')
    .replaceAll(RegExp(r'\b(viloyati|shahri|tumani|respublikasi)\b'), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

LatLng? regionCenterFor(String? locationName) {
  if (locationName == null || locationName.trim().isEmpty) return null;
  final parts = locationName.split(',').map(_norm).where((e) => e.isNotEmpty);
  for (final part in parts) {
    for (final r in uzRegions) {
      if (_norm(r.name).startsWith(part) || part.startsWith(_norm(r.name))) {
        return r.center;
      }
    }
    for (final r in uzRegions) {
      if (r.districts.any((d) => _norm(d) == part)) return r.center;
    }
  }
  return null;
}

/// Matches a backend region name ("Andijon viloyati", "Toshkent shahri") to
/// one of [uzRegions]. Exact names win so "Toshkent shahri" and
/// "Toshkent viloyati" never collide.
UzRegion? uzRegionForName(String name) {
  String raw(String v) => v
      .toLowerCase()
      .replaceAll(RegExp("[\u2018\u2019\u02BB\u02BC'`]"), '')
      .trim();
  final r0 = raw(name);
  for (final r in uzRegions) {
    if (raw(r.name) == r0) return r;
  }
  final n = _norm(name);
  if (n.isEmpty || n == 'toshkent') return null;
  for (final r in uzRegions) {
    final rn = _norm(r.name);
    if (rn == n || rn.startsWith('$n ') || n.startsWith('$rn ')) return r;
  }
  return null;
}

/// Tuman/shahar nomidan (`regions_data` dagi "Chilonzor tumani") server
/// joylashuv ID'sini topadi — faqat shu viloyat ichidan qidiradi.
int? districtLocationId(
  List<LocationNode> tree,
  UzRegion region,
  String district,
) {
  final want = _norm(district.replaceAll(RegExp(r'\s+(shahri|tumani)$'), ''));
  if (want.isEmpty) return null;
  LocationNode? regionNode;
  for (final country in tree) {
    for (final r in country.children) {
      if (uzRegionForName(r.name)?.slug == region.slug) regionNode = r;
    }
  }
  if (regionNode == null) return null;
  int? found;
  void walk(LocationNode n) {
    if (found != null) return;
    final name = _norm(
      n.name.replaceAll(RegExp(r'\s+(shahri|tumani|tuman)$'), ''),
    );
    if (name == want) {
      found = n.id;
      return;
    }
    n.children.forEach(walk);
  }

  regionNode.children.forEach(walk);
  return found;
}

/// Listing count per [UzRegion.slug]: per-location stats rolled up to their
/// region through the location tree.
final regionListingCountsProvider = FutureProvider<Map<String, int>>((
  ref,
) async {
  final (counts, tree) = await (
    ref.watch(realEstateRepositoryProvider).countsByLocation(),
    ref.watch(locationTreeProvider.future),
  ).wait;
  final out = <String, int>{};
  void sum(LocationNode n, String slug) {
    // Legacy data: the city "Toshkent" (CITY under Toshkent viloyati) holds
    // the capital's listings — count it for Toshkent shahri.
    final target = n.type == 'CITY' && _norm(n.name) == 'toshkent'
        ? 'tashkent_city'
        : slug;
    final c = counts[n.id];
    if (c != null) out[target] = (out[target] ?? 0) + c;
    for (final ch in n.children) {
      sum(ch, target);
    }
  }

  for (final country in tree) {
    for (final region in country.children) {
      final r = uzRegionForName(region.name);
      if (r != null) sum(region, r.slug);
    }
  }
  return out;
});
