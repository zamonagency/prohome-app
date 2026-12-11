import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/app/settings_controller.dart';
import 'package:prohome_b2c/src/app/theme.dart';
import 'package:prohome_b2c/src/common/data/locations_repository.dart';
import 'package:prohome_b2c/src/common/models/location.dart';
import 'package:prohome_b2c/src/common/widgets/full_page.dart';
import 'package:prohome_b2c/src/common/widgets/location_picker.dart';
import 'package:prohome_b2c/src/features/auth/view/login_page.dart';
import 'package:prohome_b2c/src/features/auth/view/pending_deletion_sheet.dart';
import 'package:prohome_b2c/src/features/masters/master_model.dart';
import 'package:prohome_b2c/src/features/masters/widgets/skill_pickers.dart';
import 'package:prohome_b2c/src/features/wallet/view/wallet_sheets.dart';
import 'package:prohome_b2c/src/features/wallet/wallet_model.dart';
import 'package:prohome_b2c/src/features/wallet/wallet_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeWallet implements WalletRepository {
  int? sent;

  @override
  Future<int> boostCost(int days) async => days * 500;

  @override
  Future<dynamic> requestTopUp(int amount, {String? note}) async =>
      sent = amount;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

const _types = [
  SkillType(id: 1, name: 'Santexnik'),
  SkillType(id: 2, name: 'Elektrik'),
  SkillType(id: 3, name: 'Duradgor'),
  SkillType(id: 4, name: 'Payvandchi'),
  SkillType(id: 5, name: 'Bo‘yoqchi'),
  SkillType(id: 6, name: 'Plitkachi'),
];

final _locations = [
  const AppLocation(id: 1, name: 'O‘zbekiston', type: 'COUNTRY'),
  for (var i = 10; i < 50; i++)
    AppLocation(id: i, name: 'Tuman $i', type: 'DISTRICT', parentId: 1),
];

void main() {
  for (final (name, size, scale, dark) in [
    ('oddiy', const Size(390, 844), 1.0, false),
    ('kichik ekran, katta shrift', const Size(320, 568), 1.3, true),
  ]) {
    testWidgets('To‘liq ekranli sahifalar: $name', (t) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final wallet = _FakeWallet();
      t.view.physicalSize = size * 2;
      t.view.devicePixelRatio = 2;
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);

      late BuildContext ctx;
      late WidgetRef ref;
      SkillType? skill;
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPrefsProvider.overrideWithValue(prefs),
            allLocationsProvider.overrideWith((_) async => _locations),
            walletRepositoryProvider.overrideWithValue(wallet),
            walletProvider.overrideWith(
              (_) async => const Wallet(balance: 2000, coinPriceUzs: 100),
            ),
          ],
          child: MaterialApp(
            theme: dark ? AppTheme.dark() : AppTheme.light(),
            home: Scaffold(
              body: Consumer(
                builder: (c, r, _) {
                  ctx = c;
                  ref = r;
                  return SkillTypeSelector(
                    s: r.watch(stringsProvider),
                    selected: skill,
                    types: _types,
                    onSelected: (v) => skill = v,
                  );
                },
              ),
            ),
          ),
        ),
      );

      final page = find.byType(FullPage);
      Future<void> snap(String n) async {
        await t.pumpAndSettle();
        expect(page, findsOneWidget, reason: n);
      }

      Future<void> close() async {
        await t.tap(find.byIcon(CupertinoIcons.xmark));
        await t.pumpAndSettle();
        expect(page, findsNothing);
      }

      // Hudud: qidirish, tanlash; "✕" — null.
      var picked = showLocationPicker(ctx, currentId: 12);
      await snap('hudud');
      await t.enterText(find.byType(TextField), 'tuman 4');
      await t.pumpAndSettle();
      await t.tap(find.text('Tuman 41'));
      await t.pumpAndSettle();
      expect((await picked)?.id, 41);
      picked = showLocationPicker(ctx);
      await snap('hudud2');
      await close();
      expect(await picked, isNull);

      // Kasb.
      await t.tap(find.byIcon(CupertinoIcons.briefcase_fill));
      await snap('kasb');
      await t.tap(find.text('Elektrik'));
      await t.pumpAndSettle();
      expect(skill?.id, 2);
      expect(page, findsNothing);

      // Hamyonni to'ldirish: 0 — xato, sahifa yopilmaydi; keyin yuboriladi.
      final top = showTopUpSheet(ctx);
      await snap('hamyon');
      await t.enterText(find.byType(TextField).first, '0');
      await t.pumpAndSettle();
      final send = find.byWidgetPredicate(
        (w) => w is CupertinoButton && w.color == AppColors.primary,
      );
      await t.ensureVisible(send);
      await t.tap(send);
      await t.pumpAndSettle();
      expect(page, findsOneWidget);
      expect(wallet.sent, isNull);
      await t.enterText(find.byType(TextField).first, '300');
      await t.pumpAndSettle();
      await t.ensureVisible(send);
      await t.tap(send);
      await t.pumpAndSettle();
      await top;
      expect(wallet.sent, 300);
      await t.tap(find.text('OK'));
      await t.pumpAndSettle();
      expect(page, findsNothing);

      // TOP: mablag' yetmasa "To'ldirish" hamyon sahifasiga almashadi.
      var boost = showBoostSheet(
        ctx,
        target: BoostTarget.values.first,
        entityId: 1,
      );
      await snap('top');
      await close();
      expect(await boost, isFalse);
      boost = showBoostSheet(
        ctx,
        target: BoostTarget.values.first,
        entityId: 1,
      );
      await t.pumpAndSettle();
      final d30 = find.textContaining('30 ');
      await t.ensureVisible(d30);
      await t.tap(d30);
      await t.pumpAndSettle();
      await t.ensureVisible(find.byIcon(CupertinoIcons.plus));
      await t.tap(find.byIcon(CupertinoIcons.plus));
      await t.pumpAndSettle();
      expect(await boost, isFalse);
      expect(find.byType(TextField), findsNWidgets(2));
      await close();

      // Hisobni tiklash.
      final restored = handlePendingDeletion(ctx, ref, phone: '+998901234567');
      await t.pumpAndSettle();
      await t.tap(find.byType(CupertinoActionSheetAction).first);
      await snap('tiklash');
      await close();
      expect(await restored, isFalse);
    });

    testWidgets('Telegram kodi sahifasi: $name', (t) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      t.view.physicalSize = size * 2;
      t.view.devicePixelRatio = 2;
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      await t.pumpWidget(
        ProviderScope(
          overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            theme: dark ? AppTheme.dark() : AppTheme.light(),
            home: const LoginPage(),
          ),
        ),
      );
      await t.pumpAndSettle();
      final tg = find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName.contains('telegram'),
      );
      await t.ensureVisible(tg);
      await t.tap(tg);
      await t.pumpAndSettle();
      expect(find.byType(FullPage), findsOneWidget);
      // Bo'sh kod — hech narsa yubormasdan login sahifasiga qaytadi.
      await t.tap(find.byIcon(CupertinoIcons.xmark));
      await t.pumpAndSettle();
      expect(find.byType(FullPage), findsNothing);
      expect(find.byType(LoginPage), findsOneWidget);
    });
  }
}
