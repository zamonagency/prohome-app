import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/app/theme.dart';
import 'package:prohome_b2c/src/features/auth/view/auth_widgets.dart';

void main() {
  setUpAll(() async {
    // Ahem har belgini kvadrat chizadi — haqiqiy kenglik uchun ilova shriftlari.
    for (final (family, file) in [
      ('Inter', 'assets/fonts/Inter.ttf'),
      ('PlusJakartaSans', 'assets/fonts/PlusJakartaSans.ttf'),
    ]) {
      final bytes = File(file).readAsBytesSync();
      await (FontLoader(
        family,
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  for (final scale in [1.0, 1.3, 1.6, 2.0]) {
    testWidgets('telefon raqami to‘liq sig‘adi (shrift x$scale, 360 dp)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final c = TextEditingController(text: '87 468 00 67');
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(360, 800),
              textScaler: TextScaler.linear(scale),
            ),
            child: Scaffold(
              body: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AuthPhoneRow(controller: c, hint: ''),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final editable = tester.allRenderObjects
          .whereType<RenderEditable>()
          .single;
      // Matn maydon kengligiga sig'adi — gorizontal skroll kerak emas.
      expect(
        editable.getMaxIntrinsicWidth(double.infinity),
        lessThanOrEqualTo(editable.size.width + 1),
      );
    });
  }
}
