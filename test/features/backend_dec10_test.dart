import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/app/settings_controller.dart';
import 'package:prohome_b2c/src/app/theme.dart';
import 'package:prohome_b2c/src/common/widgets/favorite_button.dart';
import 'package:prohome_b2c/src/core/network/api_client.dart';
import 'package:prohome_b2c/src/core/network/api_exception.dart';
import 'package:prohome_b2c/src/core/providers.dart';
import 'package:prohome_b2c/src/features/favorites/favorites_controller.dart';
import 'package:prohome_b2c/src/features/favorites/view/favorites_page.dart';
import 'package:prohome_b2c/src/features/home/recently_viewed_controller.dart';
import 'package:prohome_b2c/src/features/mortgage/view/mortgage_entry_card.dart';
import 'package:prohome_b2c/src/features/mortgage/view/mortgage_page.dart';
import 'package:prohome_b2c/src/features/newbuilds/newbuild_repository.dart';
import 'package:prohome_b2c/src/features/newbuilds/view/room_detail_page.dart';
import 'package:prohome_b2c/src/features/wallet/view/referrals_page.dart';
import 'package:prohome_b2c/src/features/wallet/wallet_model.dart';
import 'package:prohome_b2c/src/l10n/strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeApi extends Fake implements ApiClient {
  _FakeApi(this.routes);
  final Map<String, dynamic> routes;
  final calls = <String>[];
  final bodies = <Object?>[];

  Future<dynamic> _hit(String method, String path, [Object? body]) async {
    calls.add('$method $path');
    if (body != null) bodies.add(body);
    final r = routes['$method $path'];
    if (r is Exception) throw r;
    return r;
  }

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    String? baseUrl,
    bool auth = true,
  }) => _hit('GET', query?['id'] == null ? path : '$path?id=${query!['id']}');

  @override
  Future<dynamic> post(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    String? baseUrl,
    bool auth = true,
    Map<String, String>? headers,
  }) => _hit('POST', path, body);

  @override
  Future<dynamic> put(String path, {Object? body, bool auth = true}) =>
      _hit('PUT', path);

  @override
  Future<dynamic> delete(String path, {Object? body, bool auth = true}) =>
      _hit('DELETE', path);
}

const _room = {
  'id': 5538,
  'roomNumber': 12,
  'floorNumber': 3,
  'price': 9500000,
  'currency': 'UZS',
  'size': 64.5,
  'status': 'EMPTY',
  'projectName': 'Echo House',
  'projectAddressDisplay': 'Toshkent',
};

Map<String, dynamic> _calc({num price = 500000000}) => {
  'currency': 'UZS',
  'propertyPrice': price,
  'downPayment': 75000000,
  'principal': 425000000,
  'termMonths': 240,
  'annualInterestRate': 16.99,
  'rateReference': {
    'bank': 'Ipoteka Bank',
    'product': 'Oson',
    'checkedOn': '2026-12-09',
  },
  'monthlyPayment': 6230671,
  'totalInterest': 1070360942,
  'totalCost': 1570360942,
  'schedule': [
    for (var i = 1; i <= 240; i++)
      {
        'month': i,
        'principalPayment': 213379,
        'interestPayment': 6017292,
        'payment': 6230671,
        'remainingBalance': 424786621,
      },
  ],
};

const _options = {
  'annualInterestRate': 16.99,
  'downPaymentPercent': 15,
  'termMonths': 240,
  'termMonthsRange': {'min': 1, 'max': 360},
  'downPaymentPresets': [10, 15, 20, 25, 30],
};

void main() {
  late SharedPreferences prefs;

  Future<void> login({Map<String, Object> saved = const {}}) async {
    FlutterSecureStorage.setMockInitialValues({'ph_access_token': 't'});
    SharedPreferences.setMockInitialValues(saved);
    prefs = await SharedPreferences.getInstance();
  }

  ProviderContainer container(_FakeApi api) {
    final c = ProviderContainer(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        apiClientProvider.overrideWithValue(api),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  group('Sevimlilar: yangi bino va xonadon', () {
    test('PUT/DELETE /b2b/me/favorites ga yuboriladi', () async {
      await login();
      final api = _FakeApi({});
      final n = container(api).read(favoritesProvider.notifier);
      expect(await n.toggle(FavKind.room, 5), isTrue);
      expect(await n.toggle(FavKind.room, 5), isFalse);
      expect(await n.toggle(FavKind.project, 5), isTrue);
      expect(api.calls.where((c) => !c.startsWith('GET')), [
        'PUT /b2b/me/favorites/ROOM/5',
        'DELETE /b2b/me/favorites/ROOM/5',
        'PUT /b2b/me/favorites/PROJECT/5',
      ]);
      expect(n.contains(FavKind.room, 5), isFalse);
    });

    test('server xato bersa lokal holat qaytariladi', () async {
      await login();
      final api = _FakeApi({
        'PUT /b2b/me/favorites/ROOM/5': ApiException('x', statusCode: 500),
      });
      final n = container(api).read(favoritesProvider.notifier);
      expect(await n.toggle(FavKind.room, 5), isFalse);
      expect(n.contains(FavKind.room, 5), isFalse);
    });

    test('/favorites xato bersa ham b2b sevimlilar qo‘shiladi', () async {
      await login();
      final api = _FakeApi({
        'GET /favorites': ApiException('x', statusCode: 500),
        'GET /b2b/me/favorites': {
          'data': [
            {'entity': 'PROJECT', 'entityId': 82},
            {'entity': 'ROOM', 'entityId': 5537},
            {'entity': 'OTHER', 'entityId': 1},
          ],
          'meta': {'page': 1, 'totalPages': 1},
        },
      });
      final c = container(api);
      await c.read(favoritesProvider.notifier).pullFromServer();
      expect(c.read(favoritesProvider), {'project:82', 'room:5537'});
    });

    test('mehmon saqlaganlari kirgandan keyin yuboriladi', () async {
      await login(
        saved: {
          'ph_favorites': ['estate:1', 'room:2', 'project:3', 'master:4'],
        },
      );
      final api = _FakeApi({});
      await container(api).read(favoritesProvider.notifier).syncLocalToServer();
      expect(
        api.calls.where((c) => !c.startsWith('GET')),
        unorderedEquals([
          'POST /real-estates/1/favorite',
          'PUT /b2b/me/favorites/ROOM/2',
          'PUT /b2b/me/favorites/PROJECT/3',
        ]),
      );
    });
  });

  group('Ko‘rish tarixi', () {
    test(
      'serverdagi tarix vaqt bo‘yicha qo‘shiladi, yo‘qolgani tashlanadi',
      () async {
        await login();
        final api = _FakeApi({
          'GET /real-estates/view-history': {
            'data': [
              {'propertyId': 1, 'viewedAt': '2026-12-09T10:00:00Z'},
              {'propertyId': 2, 'viewedAt': '2026-12-08T10:00:00Z'},
            ],
          },
          'GET /b2b/me/view-history': {
            'data': [
              {
                'entity': 'ROOM',
                'entityId': 5538,
                'updatedAt': '2026-12-10T10:00:00Z',
              },
              {
                'entity': 'PROJECT',
                'entityId': 82,
                'updatedAt': '2026-12-08T12:00:00Z',
              },
            ],
          },
          'GET /real-estates/1': {'id': 1, 'title': 'Uy'},
          'GET /real-estates/2': ApiException('yo‘q', statusCode: 404),
          'GET /b2b/room-detail?id=5538': {'data': _room},
          'GET /b2b/projects': [
            {'id': 82, 'name': 'MIG'},
          ],
        });
        final c = container(api);
        c.read(recentlyViewedProvider);
        await c.read(recentlyViewedProvider.notifier).pullFromServer();
        final list = c.read(recentlyViewedProvider);
        expect(list.map((e) => e.key), ['room:5538', 'estate:1', 'project:82']);
        expect(list.first.title, 'Echo House · № 12');
        // Saqlanib, qayta o'qiladi.
        final again = container(_FakeApi({})).read(recentlyViewedProvider);
        expect(again.map((e) => e.key), [
          'room:5538',
          'estate:1',
          'project:82',
        ]);
      },
    );

    test('mehmonda so‘rov yuborilmaydi', () async {
      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      final api = _FakeApi({});
      await container(
        api,
      ).read(recentlyViewedProvider.notifier).pullFromServer();
      expect(api.calls, isEmpty);
    });
  });

  test('room-detail {"data": null} — 404 sifatida ko‘rsatiladi', () async {
    final api = _FakeApi({
      'GET /b2b/room-detail?id=9': {'data': null},
    });
    await expectLater(
      NewBuildRepository(api).roomDetail(id: 9),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 404)),
    );
  });

  test('voucherBalance: bor bo‘lsa o‘qiladi, bo‘lmasa 0', () {
    expect(Wallet.fromJson({'voucherBalance': 10}).voucherBalance, 10);
    expect(Wallet.fromJson({}).voucherBalance, 0);
  });

  Future<void> pump(
    WidgetTester tester,
    _FakeApi api,
    Widget page, {
    double scale = 1,
    AppLang lang = AppLang.uz,
  }) async {
    tester.view.physicalSize = const Size(360 * 3, 780 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          apiClientProvider.overrideWithValue(api),
          stringsProvider.overrideWithValue(AppStrings(lang)),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: MediaQuery.withClampedTextScaling(
            minScaleFactor: scale,
            maxScaleFactor: scale,
            child: page,
          ),
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  group('Ipoteka kalkulyatori', () {
    testWidgets('e’lon bo‘yicha hisoblaydi va narxni to‘ldiradi', (t) async {
      await login();
      final api = _FakeApi({
        'GET /mortgage/options': _options,
        'POST /mortgage/calculate': _calc(),
      });
      await pump(t, api, const MortgagePage(listingId: 1397));
      expect(api.bodies.single, {
        'listingId': 1397,
        'downPaymentPercent': 15.0,
        'termMonths': 240,
      });
      expect(find.text('6 230 671 so‘m'), findsOneWidget);
      expect(find.text('500 000 000'), findsOneWidget);
      expect(find.text('75 000 000'), findsOneWidget);

      // Narx qo'lda o'zgarsa, e'lon emas, kiritilgan narx yuboriladi.
      await t.enterText(find.byType(TextField).first, '600000000');
      await t.pump(const Duration(milliseconds: 500));
      await t.pump();
      expect(api.bodies.last, {
        'propertyPrice': 600000000,
        'downPaymentPercent': 15.0,
        'termMonths': 240,
      });
    });

    testWidgets('boshlang‘ich to‘lov narxdan katta — so‘rovsiz xato', (
      t,
    ) async {
      await login();
      final api = _FakeApi({
        'GET /mortgage/options': _options,
        'POST /mortgage/calculate': _calc(),
      });
      await pump(t, api, const MortgagePage(price: 500000000));
      await t.enterText(find.byType(TextField).at(1), '600000000');
      await t.pump(const Duration(milliseconds: 500));
      expect(api.bodies, hasLength(1));
      expect(
        find.text('Boshlang‘ich to‘lov uy narxidan katta bo‘lmasin'),
        findsOneWidget,
      );
    });

    testWidgets('katta shrift, ruscha: grafik bilan sig‘adi', (t) async {
      await login();
      final api = _FakeApi({
        'GET /mortgage/options': _options,
        'POST /mortgage/calculate': _calc(),
      });
      await pump(
        t,
        api,
        const MortgagePage(price: 500000000),
        scale: 1.3,
        lang: AppLang.ru,
      );
      final button = find.text('График платежей');
      await t.scrollUntilVisible(
        button,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.ensureVisible(button);
      await t.pump();
      await t.tap(button);
      await t.pump();
      await t.drag(find.byType(CustomScrollView), const Offset(0, -400));
      await t.pump();
      expect(find.textContaining('Основной долг'), findsWidgets);
      expect(t.takeException(), isNull);
    });
  });

  testWidgets('Saqlanganlar: "Yangi binolar" bo‘limi (katta shrift)', (
    t,
  ) async {
    await login(
      saved: {
        'ph_favorites': ['project:82', 'room:5538'],
      },
    );
    final api = _FakeApi({
      'GET /users/me': ApiException('x', statusCode: 403),
      'GET /b2b/projects': [
        {'id': 82, 'name': 'MIG', 'address': 'fargona'},
        {'id': 90, 'name': 'Boshqa'},
      ],
      'GET /b2b/room-detail?id=5538': {'data': _room},
    });
    await pump(t, api, const FavoritesPage(), scale: 1.3);
    await t.ensureVisible(find.text('Yangi binolar'));
    await t.pump();
    await t.tap(find.text('Yangi binolar'));
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('MIG'), findsOneWidget);
    expect(find.text('Boshqa'), findsNothing);
    expect(find.text('Echo House'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('Xonadon sahifasi: ipoteka kartasi, yurakcha va tarix', (
    t,
  ) async {
    await login();
    final api = _FakeApi({
      'GET /users/me': ApiException('x', statusCode: 403),
      'GET /b2b/room-detail?id=5538': {'data': _room},
    });
    await pump(t, api, const RoomDetailPage(id: 5538), scale: 1.3);
    expect(find.byType(FavoriteButton), findsOneWidget);
    expect(
      prefs.getString(RecentlyViewedController.storageKey),
      contains('"kind":"room","id":5538'),
    );
    await t.scrollUntilVisible(
      find.text('Ipoteka kalkulyatori'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      t.widget<MortgageEntryCard>(find.byType(MortgageEntryCard)).price,
      612750000,
    );
    expect(t.takeException(), isNull);
  });

  testWidgets('Taklif qilinganlar: ismsiz foydalanuvchi ham chiqadi', (
    t,
  ) async {
    await login();
    final api = _FakeApi({
      'GET /wallet/referrals': {
        'data': [
          {'userId': 1, 'firstName': 'Ali', 'joinedAt': '2026-12-09T10:00:00Z'},
          {'userId': 2, 'firstName': null, 'joinedAt': '2026-12-09T10:00:00Z'},
        ],
        'meta': {'page': 1, 'totalPages': 1},
      },
    });
    await pump(t, api, const ReferralsPage());
    expect(find.text('Ali'), findsOneWidget);
    expect(find.text('Foydalanuvchi'), findsOneWidget);
  });
}
