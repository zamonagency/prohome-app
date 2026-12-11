// Butun ilova bo'ylab "smoke" test: har bir ekranni ochadi, oddiy
// harakatlarni bajaradi va Flutter xatolarini (overflow, exception)
// yig'ib, oxirida hisobot chiqaradi.
//
//   flutter test integration_test/smoke_test.dart -d <simulator-id>
//
// Konsolda `SHOT:<nom>` qatori chiqqanda ekran 3 soniya turadi — tashqi
// skript shu payt skrinshot olishi mumkin.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:prohome_b2c/main.dart' as app;
import 'package:prohome_b2c/src/app/app.dart';
import 'package:prohome_b2c/src/app/router.dart';

final _errors = <String>[];
String _screen = 'start';

Future<void> _wait(WidgetTester t, [int ms = 2500]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _shot(WidgetTester t, String name) async {
  // ignore: avoid_print
  print('SHOT:$name');
  await _wait(t, 3000);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('ProHome iOS smoke', (t) async {
    unawaited(app.main());
    await _wait(t, 8000);

    final prev = FlutterError.onError;
    FlutterError.onError = (d) {
      final msg = d.exceptionAsString().split('\n').first;
      _errors.add('[$_screen] $msg');
      // ignore: avoid_print
      print('APPERR [$_screen] ${d.exceptionAsString()}\n${d.stack}');
    };

    final container = ProviderScope.containerOf(
      t.element(find.byType(ProHomeApp)),
    );
    final router = container.read(routerProvider);

    Future<void> visit(String name, String path, {bool push = false}) async {
      _screen = name;
      // ignore: avoid_print
      print('VISIT:$name $path');
      try {
        push ? unawaited(router.push(path)) : router.go(path);
      } catch (e) {
        _errors.add('[$name] navigation: $e');
      }
      await _wait(t, 4000);
      await _shot(t, name);
    }

    await _shot(t, '01_home');

    // Pastki menyu — haqiqiy bosish bilan.
    for (final (label, name) in [
      ('Katalog', '02_catalog'),
      ('Xarita', '03_map'),
      ('Saqlangan', '04_favorites'),
      ('Profil', '05_profile'),
      ('Asosiy', '06_home_again'),
    ]) {
      _screen = name;
      final f = find.text(label);
      if (f.evaluate().isEmpty) {
        _errors.add('[$name] "$label" tab topilmadi');
        continue;
      }
      await t.tap(f.last);
      await _wait(t, 3000);
      await _shot(t, name);
    }

    // Bosh sahifani pastga aylantirish.
    _screen = '07_home_scroll';
    final scrollable = find.byType(Scrollable).first;
    for (var i = 0; i < 4; i++) {
      await t.drag(scrollable, const Offset(0, -600));
      await _wait(t, 1200);
    }
    await _shot(t, '07_home_scroll');

    await visit('08_search', Routes.search, push: true);
    _screen = '08_search_typing';
    final field = find.byType(EditableText);
    if (field.evaluate().isNotEmpty) {
      await t.enterText(field.first, 'kvartira');
      await t.testTextInput.receiveAction(TextInputAction.search);
      await _wait(t, 4000);
      await _shot(t, '08_search_results');
    } else {
      _errors.add('[08_search] matn maydoni topilmadi');
    }

    await visit('09_estates', Routes.estates);
    await visit('10_estate_detail', Routes.estate(1397));
    await visit('11_estate_404', Routes.estate(999999999));
    await visit('12_newbuilds', Routes.newbuilds);
    await visit('13_newbuild_detail', Routes.room(90));
    await visit('14_masters', Routes.masters);
    await visit('15_master_detail', Routes.master(21));
    await visit('16_jobs', Routes.jobs);
    await visit('17_job_404', Routes.job(999999999));
    await visit('18_companies', Routes.companies);
    await visit('19_company_detail', Routes.company(4));
    await visit('20_news', Routes.news);
    await visit('21_support', Routes.support);
    await visit('22_add_listing_guest', Routes.addListing);
    await visit('23_add_job_guest', Routes.addJob);
    await visit('24_become_master_guest', Routes.becomeMaster);
    await visit('25_notifications_guest', Routes.notifications);
    await visit('26_chats_guest', Routes.chats);
    await visit('27_wallet_guest', Routes.wallet);
    await visit('28_unknown_route', '/this/does/not/exist');

    await visit('29_login', Routes.login);
    _screen = '29_login_phone';
    final loginField = find.byType(EditableText);
    if (loginField.evaluate().isNotEmpty) {
      await t.enterText(loginField.first, '901234567');
      await _wait(t, 1500);
      await _shot(t, '29_login_phone');
    }
    await visit('30_register', Routes.registerFlow);
    await visit('31_home_end', Routes.home);

    FlutterError.onError = prev;
    // ignore: avoid_print
    print('REPORT_BEGIN');
    for (final e in _errors) {
      // ignore: avoid_print
      print('REPORT: $e');
    }
    // ignore: avoid_print
    print('REPORT_END total=${_errors.length}');
  });
}
