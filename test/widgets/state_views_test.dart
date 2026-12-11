import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/app/settings_controller.dart';
import 'package:prohome_b2c/src/common/widgets/state_views.dart';
import 'package:prohome_b2c/src/l10n/strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  group('State views widget tests', () {
    testWidgets('LoadingView displays CupertinoActivityIndicator', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: LoadingView())),
      );

      expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
    });

    testWidgets('EmptyView displays custom message and icon', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPrefsProvider.overrideWithValue(prefs),
            stringsProvider.overrideWithValue(const AppStrings(AppLang.uz)),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: EmptyView(
                icon: CupertinoIcons.search,
                message: 'Hech narsa topilmadi',
              ),
            ),
          ),
        ),
      );

      expect(find.text('Hech narsa topilmadi'), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.search), findsOneWidget);
    });

    testWidgets('ErrorView displays retry button and triggers callback', (
      tester,
    ) async {
      var retried = false;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPrefsProvider.overrideWithValue(prefs),
            stringsProvider.overrideWithValue(const AppStrings(AppLang.uz)),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: ErrorView(error: 'Xatolik', onRetry: () => retried = true),
            ),
          ),
        ),
      );

      expect(find.byType(CupertinoButton), findsOneWidget);
      await tester.tap(find.byType(CupertinoButton));
      expect(retried, isTrue);
    });
  });
}
