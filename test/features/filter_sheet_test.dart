import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/app/settings_controller.dart';
import 'package:prohome_b2c/src/app/theme.dart';
import 'package:prohome_b2c/src/features/realestate/real_estate_repository.dart';
import 'package:prohome_b2c/src/features/realestate/view/filter_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final (name, size, scale) in [
    ('oddiy ekran', const Size(390, 844), 1.0),
    ('kichik ekran, katta shrift', const Size(320, 568), 1.3),
  ]) {
    testWidgets('Filtr sahifasi: $name', (t) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      t.view.physicalSize = size * 2;
      t.view.devicePixelRatio = 2;
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);

      Object? out;
      await t.pumpWidget(
        ProviderScope(
          overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Builder(
              builder: (c) => TextButton(
                onPressed: () async {
                  out = await FilterSheet.show(
                    c,
                    const RealEstateFilter(search: 'abc', rooms: 2),
                  );
                },
                child: const Text('go'),
              ),
            ),
          ),
        ),
      );

      Future<void> open() async {
        out = 'ochiq';
        await t.tap(find.text('go'));
        await t.pumpAndSettle();
      }

      final apply = find.byWidgetPredicate(
        (w) => w is CupertinoButton && w.color == AppColors.primary,
      );
      final error = find
          .byWidgetPredicate(
            (w) => w is Semantics && (w.properties.liveRegion ?? false),
          )
          .hitTestable();
      Future<void> tapApply() async {
        await t.tap(apply);
        await t.pumpAndSettle();
      }

      // Yopish — filtr o'zgarmaydi (null).
      await open();
      await t.tap(find.byIcon(CupertinoIcons.xmark));
      await t.pumpAndSettle();
      expect(out, isNull);

      // Noto'g'ri narx, keyin noto'g'ri maydon — sahifa ochiq qoladi.
      await open();
      final fields = find.byType(TextField);
      await t.enterText(fields.at(0), '900');
      await t.enterText(fields.at(1), '100');
      await tapApply();
      expect(error, findsOneWidget);
      expect(out, 'ochiq');
      await t.enterText(fields.at(1), '1000');
      await t.enterText(fields.at(2), '80');
      await t.enterText(fields.at(3), '50');
      await t.pumpAndSettle();
      expect(error, findsNothing);
      await tapApply();
      expect(error, findsOneWidget);
      expect(out, 'ochiq');
      await t.enterText(fields.at(3), '120');
      await t.pumpAndSettle();
      await tapApply();
      final f = out! as RealEstateFilter;
      expect((f.minPrice, f.maxPrice), (900, 1000));
      expect((f.minArea, f.maxArea), (80, 120));
      expect((f.rooms, f.search), (2, 'abc'));

      // Tozalash — qidiruv matni qoladi.
      await open();
      await t.tap(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(CupertinoButton),
        ),
      );
      await t.pumpAndSettle();
      final cleared = out! as RealEstateFilter;
      expect((cleared.rooms, cleared.search), (null, 'abc'));
    });
  }
}
