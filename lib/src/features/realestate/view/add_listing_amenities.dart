library;

import '../../../l10n/strings.dart';

class AmenityOption {
  const AmenityOption(this.value, this.icon);
  final String value;
  final String icon;
}

const repairOptions = [
  'Ta’mirsiz',
  'Yangi ta’mir',
  'Qora suvoq',
  'Oq suvoq',
  'Evro ta’mir',
  'Dizayner ta’mir',
  'O‘rtacha',
];
const gasOptions = ['Yo‘q', 'Magistral', 'Gaz balloni'];
const heatingOptions = ['Yo‘q', 'Markaziy', 'Avtonom', 'Elektr'];
const sewageOptions = ['Yo‘q', 'Markaziy', 'Septik'];
const waterOptions = ['Yo‘q', 'Markaziy', 'Quduq', 'Doimiy'];
const electricityOptions = ['Yo‘q', 'Markaziy', 'Quyosh batareyalik'];
const parkingOptions = ['Yer usti', 'Yer osti', 'Yo‘q'];
const buildingTypeOptions = ['Panel', 'G‘isht', 'Monolit', 'Blok'];

/// Qulayliklar qiymati serverga o'zbekcha matn sifatida ketadi (avtomatik
/// tavsif ham shundan tuziladi) — ekranda esa tanlangan tilda ko'rsatamiz.
const _amenityRu = {
  'Ta’mirsiz': 'Без ремонта',
  'Yangi ta’mir': 'Свежий ремонт',
  'Qora suvoq': 'Черновая отделка',
  'Oq suvoq': 'Предчистовая отделка',
  'Evro ta’mir': 'Евроремонт',
  'Dizayner ta’mir': 'Дизайнерский ремонт',
  'O‘rtacha': 'Средний',
  'Yo‘q': 'Нет',
  'Magistral': 'Магистральный',
  'Gaz balloni': 'Газовый баллон',
  'Markaziy': 'Центральное',
  'Avtonom': 'Автономное',
  'Elektr': 'Электрическое',
  'Septik': 'Септик',
  'Quduq': 'Колодец',
  'Doimiy': 'Постоянно',
  'Quyosh batareyalik': 'Солнечные панели',
  'Yer usti': 'Наземная',
  'Yer osti': 'Подземная',
  'Panel': 'Панельный',
  'G‘isht': 'Кирпичный',
  'Monolit': 'Монолитный',
  'Blok': 'Блочный',
};
const _amenityEn = {
  'Ta’mirsiz': 'No renovation',
  'Yangi ta’mir': 'New renovation',
  'Qora suvoq': 'Rough finish',
  'Oq suvoq': 'Pre-finish',
  'Evro ta’mir': 'Euro renovation',
  'Dizayner ta’mir': 'Designer renovation',
  'O‘rtacha': 'Average',
  'Yo‘q': 'None',
  'Magistral': 'Mains',
  'Gaz balloni': 'Gas cylinder',
  'Markaziy': 'Central',
  'Avtonom': 'Autonomous',
  'Elektr': 'Electric',
  'Septik': 'Septic tank',
  'Quduq': 'Well',
  'Doimiy': 'Constant',
  'Quyosh batareyalik': 'Solar panels',
  'Yer usti': 'Surface',
  'Yer osti': 'Underground',
  'Panel': 'Panel',
  'G‘isht': 'Brick',
  'Monolit': 'Monolithic',
  'Blok': 'Block',
};

String amenityLabel(String value, AppLang lang) => switch (lang) {
  AppLang.ru => _amenityRu[value] ?? value,
  AppLang.en => _amenityEn[value] ?? value,
  AppLang.uz => value,
};

class PropertyCategory {
  const PropertyCategory(this.label, this.propertyType, this.key);

  /// O'zbekcha nom — avtomatik tavsif va eski qoralamalar uchun.
  final String label;
  final String propertyType;

  /// Ekranda ko'rsatiladigan tarjima kaliti (`add_listing.cat_*`).
  final String key;

  /// Sutkalik ijara faqat "Ijaraga" bitimida ma'noli.
  bool get rentOnly => propertyType == 'DAILY_RENTAL';
}

const propertyCategories = [
  PropertyCategory('Yangi binoda kvartira', 'NEW_BUILDING', 'cat_new_apt'),
  PropertyCategory('Ikkilamchi kvartira', 'APARTMENT', 'cat_secondary_apt'),
  PropertyCategory('Hovli-uy', 'HOUSE', 'cat_house'),
  PropertyCategory('Kottej', 'HOUSE', 'cat_cottage'),
  PropertyCategory('Dacha', 'DACHA', 'cat_dacha'),
  PropertyCategory('Sutkalik ijara', 'DAILY_RENTAL', 'cat_daily'),
  PropertyCategory('Yer uchastkasi', 'LAND', 'cat_land'),
  PropertyCategory('Ofis', 'OFFICE', 'cat_office'),
  PropertyCategory('Bino', 'RETAIL', 'cat_building'),
  PropertyCategory('Garaj / ombor', 'GARAGE_WAREHOUSE', 'cat_garage'),
  PropertyCategory('Savdo maydoni', 'RETAIL', 'cat_retail'),
];

String buildAutoDescription({
  required String categoryLabel,
  required String dealType,
  required String areaSize,
  required String roomCount,
  String? floor,
  String? totalFloors,
  String? livingArea,
  String? repairType,
  String? gas,
  String? heating,
  String? sewage,
  String? water,
  String? electricity,
  String? parking,
  String? buildingType,
  String? locationName,
}) {
  final deal = dealType == 'RENT' ? 'ijaraga beriladi' : 'sotiladi';
  final floorText =
      (floor?.isNotEmpty ?? false) || (totalFloors?.isNotEmpty ?? false)
      ? '${floor?.isNotEmpty ?? false ? floor : '-'}${totalFloors?.isNotEmpty ?? false ? '/$totalFloors' : ''}'
      : '';
  final lines = <String>[
    '$categoryLabel $deal.',
    if (areaSize.isNotEmpty) 'Maydoni: $areaSize m².',
    if (livingArea?.isNotEmpty ?? false) 'Yashash maydoni: $livingArea m².',
    if (roomCount.isNotEmpty) 'Xonalar soni: $roomCount.',
    if (floorText.isNotEmpty) 'Qavat: $floorText.',
    if (buildingType?.isNotEmpty ?? false) 'Uy turi: $buildingType.',
    if (repairType?.isNotEmpty ?? false) 'Ta’mirlash holati: $repairType.',
    if (gas?.isNotEmpty ?? false) 'Gaz: $gas.',
    if (heating?.isNotEmpty ?? false) 'Isitish tizimi: $heating.',
    if (water?.isNotEmpty ?? false) 'Suv ta’minoti: $water.',
    if (sewage?.isNotEmpty ?? false) 'Kanalizatsiya: $sewage.',
    if (electricity?.isNotEmpty ?? false) 'Elektr ta’minoti: $electricity.',
    if (parking?.isNotEmpty ?? false) 'Avtoturargoh: $parking.',
    if (locationName?.isNotEmpty ?? false) 'Manzil: $locationName.',
    'Qo‘shimcha savollar bo‘lsa, telefon orqali bog‘lanishingiz mumkin.',
  ];
  return lines.join('\n');
}
