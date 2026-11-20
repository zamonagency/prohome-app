import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/app/settings_controller.dart';
import 'package:prohome_b2c/src/common/models/paginated.dart';
import 'package:prohome_b2c/src/common/widgets/paged_list.dart';
import 'package:prohome_b2c/src/l10n/strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  testWidgets('AppPagedList displays items correctly', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          stringsProvider.overrideWithValue(const AppStrings(AppLang.uz)),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: AppPagedList<String>(
              fetch: (page) async => Paginated(
                items: ['Item 1', 'Item 2', 'Item 3'],
                total: 3,
                page: page,
                limit: 20,
              ),
              itemBuilder: (ctx, item, i) => Text(item),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Item 1'), findsOneWidget);
    expect(find.text('Item 2'), findsOneWidget);
    expect(find.text('Item 3'), findsOneWidget);
  });

  testWidgets('AppPagedList displays error and allows retry without loop', (
    tester,
  ) async {
    var callCount = 0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          stringsProvider.overrideWithValue(const AppStrings(AppLang.uz)),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: AppPagedList<String>(
              fetch: (page) async {
                callCount++;
                throw Exception('Network failed');
              },
              itemBuilder: (ctx, item, i) => Text(item),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pumpAndSettle();

    // Should display ErrorView with retry button
    expect(callCount, 1);
    expect(find.text('Qayta urinish'), findsOneWidget);

    // Tap retry
    await tester.tap(find.text('Qayta urinish'));
    await tester.pump();
    await tester.pumpAndSettle();

    // Should have incremented callCount exactly once more
    expect(callCount, 2);
  });
}
