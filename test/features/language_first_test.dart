import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/app/router.dart';
import 'package:prohome_b2c/src/app/settings_controller.dart';
import 'package:prohome_b2c/src/app/theme.dart';
import 'package:prohome_b2c/src/features/auth/view/language_page.dart';
import 'package:prohome_b2c/src/features/auth/view/login_page.dart';
import 'package:prohome_b2c/src/l10n/strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<ProviderContainer> start(
    WidgetTester t,
    Map<String, Object> saved, {
    Map<String, String> secure = const {},
    double scale = 1,
  }) async {
    SharedPreferences.setMockInitialValues(saved);
    FlutterSecureStorage.setMockInitialValues(secure);
    final prefs = await SharedPreferences.getInstance();
    t.view.physicalSize = const Size(640, 1136);
    t.view.devicePixelRatio = 2;
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    );
    addTearDown(c.dispose);
    // Bosh sahifa server so'raydi — o'rniga yengil sahifadan boshlaymiz.
    c.read(routerProvider).go('/estates/x');
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp.router(
          // app.dart dagi kabi: ro'yxatlar doim tortiladi.
          scrollBehavior: const MaterialScrollBehavior().copyWith(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
          ),
          theme: AppTheme.light(),
          routerConfig: c.read(routerProvider),
        ),
      ),
    );
    return c;
  }

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('birinchi ochilish: til → login → yopilsa havola sahifasi', (
    t,
  ) async {
    final c = await start(t, {}, scale: 1.3);
    await settle(t);
    expect(find.byType(LanguagePage), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.globe), findsNothing);

    await t.tap(find.text('Русский'));
    await settle(t);
    expect(find.byType(LanguagePage), findsNothing);
    expect(find.byType(LoginPage), findsOneWidget);
    expect(c.read(localeProvider), AppLang.ru);
    expect(c.read(sharedPrefsProvider).getString('ph_lang'), 'ru');

    await t.tap(find.byIcon(CupertinoIcons.xmark));
    await settle(t);
    expect(find.byType(LoginPage), findsNothing);
    expect(find.byType(NotFoundPage), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 30));
  });

  for (final (name, saved) in [
    ('til tanlangan', {'ph_lang': 'uz'}),
    ('hisobga kirilgan', {'ph_user': '{"id":1}'}),
  ]) {
    testWidgets('til so‘ralmaydi: $name', (t) async {
      await start(t, saved);
      await settle(t);
      expect(find.byType(LanguagePage), findsNothing);
      expect(find.byType(NotFoundPage), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 30));
    });
  }

  testWidgets('qisqa sahifa tortilganda oxirgi til kesilmaydi', (t) async {
    await start(t, {});
    t.view.physicalSize = const Size(786, 1746);
    await settle(t);
    final drag = await t.startGesture(t.getCenter(find.text('Русский')));
    await drag.moveBy(const Offset(0, 40));
    await drag.moveBy(const Offset(0, 100));
    await t.pump();

    final scroll = find.descendant(
      of: find.byType(LanguagePage),
      matching: find.byType(SingleChildScrollView),
    );
    expect(
      t.getRect(scroll).bottom,
      greaterThan(t.getRect(find.byType(CupertinoButton).last).bottom),
    );
    await drag.up();
    await settle(t);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 30));
  });
}
