import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/app/settings_controller.dart';
import 'package:prohome_b2c/src/app/theme.dart';
import 'package:prohome_b2c/src/common/widgets/common.dart';
import 'package:prohome_b2c/src/features/home/recently_viewed_controller.dart';
import 'package:prohome_b2c/src/features/home/widgets/home_recent_card.dart';
import 'package:prohome_b2c/src/features/jobs/job_model.dart';
import 'package:prohome_b2c/src/features/jobs/widgets/job_card.dart';
import 'package:prohome_b2c/src/features/masters/master_model.dart';
import 'package:prohome_b2c/src/features/masters/widgets/master_card.dart';
import 'package:prohome_b2c/src/features/news/news_model.dart';
import 'package:prohome_b2c/src/features/news/widgets/news_card.dart';
import 'package:prohome_b2c/src/features/realestate/real_estate_model.dart';
import 'package:prohome_b2c/src/features/realestate/widgets/real_estate_card.dart';
import 'package:prohome_b2c/src/l10n/strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _longTitle =
    'Продаётся просторная трёхкомнатная квартира с евроремонтом в центре города';

final _estate = RealEstate.fromJson({
  'id': 1,
  'title': _longTitle,
  'price': '1250000',
  'dealType': 'SALE',
  'propertyType': 'APARTMENT',
  'roomCount': '3',
  'areaSize': 120.5,
  'floor': 12,
  'totalFloors': 16,
  'location': {'id': 1, 'name': 'Мирзо-Улугбекский район, Ташкент'},
  'images': <Map<String, dynamic>>[],
});

final _master = Master.fromJson({
  'id': 2,
  'experience': 12,
  'salary': 3500000,
  'isFree': true,
  'likeCount': 120,
  'viewCount': 4500,
  'user': {
    'id': 3,
    'firstName': 'Абдурахмонбек',
    'lastName': 'Исмоилжонов',
    'phone': '+998901234567',
  },
  'skills': [
    {
      'skill': {'id': 1, 'name': 'Электромонтажные работы'},
    },
    {
      'skill': {'id': 2, 'name': 'Сантехника и отопление'},
    },
  ],
});

final _job = Job.fromJson({
  'id': 4,
  'title': _longTitle,
  'description': _longTitle,
  'price': 2500000,
  'contactPhone': '+998901234567',
  'location': {'id': 1, 'name': 'Мирзо-Улугбекский район'},
  'skillType': {'name': 'Строительные и отделочные работы'},
  'createdAt': '2026-11-20T10:00:00Z',
});

final _news = NewsPost.fromJson({
  'id': 5,
  'title': _longTitle,
  'excerpt': _longTitle,
  'category': {'id': 1, 'name': 'Строительство и недвижимость'},
  'publishedAt': '2026-11-20T10:00:00Z',
  'viewCount': 12000,
  'company': {'name': 'ООО «Строительная компания Ташкент»'},
});

const _recent = RecentEntry(
  kind: RecentKind.estate,
  id: 1,
  title: _longTitle,
  subtitle: '1 250 000 \$',
  image: '',
);

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  Future<void> pumpAtWidth(
    WidgetTester tester,
    double scale,
    Widget child, {
    double width = 360,
  }) async {
    tester.view.physicalSize = Size(width * 3, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          stringsProvider.overrideWithValue(const AppStrings(AppLang.ru)),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: MediaQuery.withClampedTextScaling(
            minScaleFactor: scale,
            maxScaleFactor: scale,
            child: Scaffold(body: SingleChildScrollView(child: child)),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }

  for (final width in [320.0, 360.0]) {
    for (final scale in [1.0, 1.3]) {
      group('text scale $scale, ${width.toInt()}dp, ru', () {
        Future<void> pumpAt(WidgetTester t, double sc, Widget c) =>
            pumpAtWidth(t, sc, c, width: width);

        testWidgets('NewsCard in home HScroller', (tester) async {
          await pumpAt(
            tester,
            scale,
            HScroller(
              height: 292,
              itemWidth: 264,
              itemCount: 2,
              itemBuilder: (_, _) => NewsCard(post: _news),
            ),
          );
          expect(tester.takeException(), isNull);
        });

        testWidgets('RealEstateMiniCard in home HScroller', (tester) async {
          await pumpAt(
            tester,
            scale,
            HScroller(
              height: 264,
              itemWidth: 172,
              itemCount: 2,
              itemBuilder: (_, _) => RealEstateMiniCard(item: _estate),
            ),
          );
          expect(tester.takeException(), isNull);
        });

        testWidgets('HomeRecentCard in home HScroller', (tester) async {
          await pumpAt(
            tester,
            scale,
            HScroller(
              height: 176,
              itemWidth: 152,
              itemCount: 2,
              itemBuilder: (_, _) => const HomeRecentCard(entry: _recent),
            ),
          );
          expect(tester.takeException(), isNull);
        });

        testWidgets('RealEstateCard full width', (tester) async {
          await pumpAt(
            tester,
            scale,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: RealEstateCard(item: _estate),
            ),
          );
          expect(tester.takeException(), isNull);
        });

        testWidgets('MasterGridCard in grid tile', (tester) async {
        final tileWidth = (width - 32 - 14) / 2;
        await pumpAt(
          tester,
          scale,
          SizedBox(
            width: tileWidth,
            height: tileWidth / 0.92 + 132 * (scale > 1 ? scale : 1),
            child: MasterGridCard(master: _master),
          ),
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('MasterCard full width', (tester) async {
          await pumpAt(
            tester,
            scale,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: MasterCard(master: _master),
            ),
          );
          expect(tester.takeException(), isNull);
        });

        testWidgets('JobCard full width', (tester) async {
          await pumpAt(
            tester,
            scale,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: JobCard(job: _job),
            ),
          );
          expect(tester.takeException(), isNull);
        });
      });
    }
  }
}
