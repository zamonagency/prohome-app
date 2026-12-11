import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/app/settings_controller.dart';
import 'package:prohome_b2c/src/app/theme.dart';
import 'package:prohome_b2c/src/common/widgets/card_grid.dart';
import 'package:prohome_b2c/src/common/widgets/common.dart';
import 'package:prohome_b2c/src/common/widgets/list_search_field.dart';
import 'package:prohome_b2c/src/core/utils/formatters.dart';
import 'package:prohome_b2c/src/features/account/account_pages.dart';
import 'package:prohome_b2c/src/features/account/account_repository.dart';
import 'package:prohome_b2c/src/features/newbuilds/newbuild_model.dart';
import 'package:prohome_b2c/src/features/newbuilds/widgets/room_card.dart';
import 'package:prohome_b2c/src/features/realestate/real_estate_model.dart';
import 'package:prohome_b2c/src/features/realestate/widgets/real_estate_card.dart';
import 'package:prohome_b2c/src/l10n/strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

RealEstate _estate({double lat = 41.3, double lng = 69.2}) =>
    RealEstate.fromJson({
      'id': 1,
      'title': 'Продаётся просторная трёхкомнатная квартира',
      'price': '80000',
      'roomCount': 3,
      'areaSize': 120.5,
      'status': 'ACTIVE',
      'contactPhone': '+998901234567',
      'latitude': lat,
      'longitude': lng,
      'location': {'id': 1, 'name': 'Мирзо-Улугбекский район'},
    });

B2CRoom _room(num price, String currency) => B2CRoom.fromJson({
  'id': 2,
  'price': price,
  'currency': currency,
  'size': 48.9,
  'floorNumber': 12,
  'roomNumber': 2,
  'projectName': 'MIG BILDING TJM',
  'projectAddress': 'fargona',
  'block': 'D1-BLOCK',
});

void main() {
  const s = AppStrings(AppLang.uz);

  Future<void> pump(WidgetTester t, Widget child, {double scale = 1}) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    t.view.physicalSize = const Size(320 * 3, 2400);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          stringsProvider.overrideWithValue(s),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: MediaQuery.withClampedTextScaling(
            minScaleFactor: scale,
            maxScaleFactor: scale,
            child: Scaffold(body: child),
          ),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 50));
  }

  Widget grid(double content, Widget Function() item) => Builder(
    builder: (context) => GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: CardGridDelegate.of(
        context,
        mediaAspect: 16 / 10,
        contentHeight: content,
        spacing: 12,
      ),
      itemCount: 2,
      itemBuilder: (_, _) => item(),
    ),
  );

  for (final scale in [1.0, 1.3]) {
    testWidgets('kartalar tugmalari bilan sig‘adi, shrift $scale', (t) async {
      await pump(
        t,
        grid(146, () => RealEstateMiniCard(item: _estate())),
        scale: scale,
      );
      expect(t.takeException(), isNull);
      for (final label in [s('common.call'), 'Telegram', s('common.share')]) {
        expect(find.bySemanticsLabel(label), findsWidgets);
      }
      await pump(
        t,
        HScroller(
          height: 272,
          itemWidth: 172,
          itemCount: 2,
          itemBuilder: (_, _) => RealEstateMiniCard(item: _estate()),
        ),
        scale: scale,
      );
      expect(t.takeException(), isNull);
    });

    testWidgets('xonadon kartasi sig‘adi, shrift $scale', (t) async {
      for (final r in [_room(562, 'USD'), _room(7250000, 'UZS')]) {
        await pump(
          t,
          grid(132, () => RoomCard(room: r, s: s)),
          scale: scale,
        );
        expect(t.takeException(), isNull);
        await pump(
          t,
          HScroller(
            height: 276,
            itemWidth: 172,
            itemCount: 2,
            itemBuilder: (_, _) => RoomCard(room: r, s: s),
          ),
          scale: scale,
        );
        expect(t.takeException(), isNull);
      }
    });
  }

  testWidgets('xonadon kartasida qisqa blok va o‘qiladigan manzil', (t) async {
    await pump(t, grid(132, () => RoomCard(room: _room(562, 'USD'), s: s)));
    expect(find.textContaining('· D1'), findsWidgets);
    expect(find.textContaining('BLOCK'), findsNothing);
    expect(find.text('Farg‘ona'), findsWidgets);
  });

  testWidgets('qidiruv yozish to‘xtagach o‘zi ishlaydi', (t) async {
    final c = TextEditingController();
    addTearDown(c.dispose);
    final got = <String>[];
    await pump(t, ListSearchField(controller: c, onSearch: got.add));
    await t.enterText(find.byType(TextField), 'ko');
    await t.pump(const Duration(milliseconds: 200));
    await t.enterText(find.byType(TextField), 'kottej ');
    await t.pump(const Duration(milliseconds: 200));
    expect(got, isEmpty);
    await t.pump(ListSearchField.debounce);
    expect(got, ['kottej']);
    await t.testTextInput.receiveAction(TextInputAction.search);
    await t.pump();
    expect(got, ['kottej'], reason: 'o‘sha so‘rov takrorlanmaydi');
    await t.tap(find.byTooltip(s('common.clear_search')));
    await t.pump();
    expect(got, ['kottej', '']);
  });

  test('shahar markaziga qo‘yilgan nuqta xaritada ko‘rsatilmaydi', () {
    expect(_estate(lat: 41.3123363, lng: 69.2787079).hasExactGeo, isFalse);
    expect(_estate(lat: 41.3401679, lng: 69.1962967).hasExactGeo, isTrue);
  });

  test('manzil nomlari bir xil yoziladi', () {
    expect(formatPlace('fargona'), 'Farg‘ona');
    expect(formatPlace("Farg'ona viloyati"), 'Farg‘ona Viloyati');
    expect(formatPlace('Toshkent sh'), 'Toshkent shahri');
  });

  test('bir xil modelning eski ulanishlari yig‘iladi', () {
    ActiveDevice d(int id, String? model, int day) => ActiveDevice(
      id: id,
      platform: 'ANDROID',
      model: model,
      createdAt: DateTime(2026, 12, day),
    );
    final g = groupDevices([
      d(1, 'Redmi Note 13', 9),
      d(2, 'Redmi Note 13', 11),
      d(3, 'Redmi Note 13', 10),
      d(4, null, 8),
      d(5, null, 7),
    ], (x) => x.id == 2);
    expect(g.map((e) => e.map((x) => x.id).toList()), [
      [2],
      [3, 1],
      [4],
      [5],
    ]);
  });
}
