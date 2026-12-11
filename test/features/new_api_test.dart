import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/common/data/locations_repository.dart';
import 'package:prohome_b2c/src/core/network/api_client.dart';
import 'package:prohome_b2c/src/core/network/image_upload.dart';
import 'package:prohome_b2c/src/core/utils/formatters.dart';
import 'package:prohome_b2c/src/core/utils/thousands_formatter.dart';
import 'package:prohome_b2c/src/features/app_icon/app_icon.dart';
import 'package:prohome_b2c/src/features/companies/company_model.dart';
import 'package:prohome_b2c/src/features/jobs/job_model.dart';
import 'package:prohome_b2c/src/features/jobs/job_repository.dart';
import 'package:prohome_b2c/src/features/map/regions_data.dart';
import 'package:prohome_b2c/src/l10n/strings.dart';

class _FakeApi extends Fake implements ApiClient {
  final calls = <String>[];
  FormData? form;

  @override
  Future<dynamic> multipart(
    String path, {
    required FormData form,
    String method = 'POST',
  }) async {
    calls.add('$method $path');
    this.form = form;
    return {'id': 7, 'title': 'Santexnik kerak'};
  }

  @override
  Future<dynamic> delete(String path, {Object? body, bool auth = true}) async {
    calls.add('DELETE $path');
    return null;
  }
}

void main() {
  group('JobRepository', () {
    test(
      'create sends multipart like the web client (arrays as JSON)',
      () async {
        final api = _FakeApi();
        final job = await JobRepository(api).create(
          {
            'title': 'Santexnik kerak',
            'skillTypeId': 3,
            'skillIds': [1, 2],
            'isRemote': false,
            'price': null,
          },
          fileBytes: [1, 2, 3],
          filename: 'a.jpg',
        );
        expect(job.id, 7);
        expect(api.calls, ['POST /jobs']);
        final fields = {
          for (final f in api.form!.fields) '${f.key}=${f.value}',
        };
        expect(fields, contains('title=Santexnik kerak'));
        expect(fields, contains('isRemote=false'));
        expect(fields, contains('skillIds=[1,2]'));
        expect(fields, contains('skillTypeId=3'));
        expect(fields.any((f) => f.startsWith('price=')), isFalse);
        expect(api.form!.files.single.key, 'file');
      },
    );

    test('uploadImage / deleteImage hit the image endpoints', () async {
      final api = _FakeApi();
      final repo = JobRepository(api);
      await repo.uploadImage(7, [1], 'b.png');
      await repo.deleteImage(7, 'x y.webp');
      expect(api.calls, [
        'POST /jobs/7/images',
        'DELETE /jobs/7/images/x%20y.webp',
      ]);
    });
  });

  group('Job images', () {
    test('parses imageUrls, images (strings or maps) and filename', () {
      expect(
        Job.fromJson({
          'id': 1,
          'imageUrls': ['https://x/a.webp'],
        }).images,
        ['https://x/a.webp'],
      );
      expect(
        Job.fromJson({
          'id': 1,
          'images': [
            {'url': 'image/b.webp'},
          ],
        }).images,
        ['image/b.webp'],
      );
      expect(
        Job.fromJson({
          'id': 1,
          'images': ['u.webp'],
        }).imageUrls.single,
        endsWith('/image/u.webp'),
      );
      expect(Job.fromJson({'id': 1}).images, isEmpty);
      expect(Job.fileNameOf('https://api/image/c.webp?x=1'), 'c.webp');
    });
  });

  group('uzRegionForName', () {
    test('keeps Toshkent shahri and viloyati apart', () {
      expect(uzRegionForName('Toshkent shahri')?.slug, 'tashkent_city');
      expect(uzRegionForName('Toshkent viloyati')?.slug, 'tashkent_region');
      expect(uzRegionForName('Toshkent'), isNull);
    });

    test('matches suffixed backend names', () {
      expect(uzRegionForName('Andijon viloyati')?.name, 'Andijon');
      expect(uzRegionForName('Farg‘ona viloyati')?.name, 'Farg‘ona');
      expect(uzRegionForName('Xorazm viloyati')?.name, 'Xorazm (Xiva)');
      expect(
        uzRegionForName('Qoraqalpog‘iston Respublikasi')?.name,
        'Qoraqalpog‘iston',
      );
      expect(uzRegionForName('Osh viloyati'), isNull);
    });
  });

  test('Company.projectCount prefers server count', () {
    expect(Company.fromJson({'id': 4, 'projectCount': 3}).projectCount, 3);
    expect(Company.fromJson({'id': 4}).projectCount, 0);
  });

  group('imageFileName', () {
    const jpeg = [0xFF, 0xD8, 0xFF, 0xE0, 0, 0, 0, 0, 0, 0, 0, 0];
    const png = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
    test('renames JPEG bytes saved as .png (image_picker re-encode)', () {
      expect(imageFileName(jpeg, 'scaled_photo.png'), 'scaled_photo.jpg');
      expect(imageMultipart(jpeg, 'a.png').contentType?.mimeType, 'image/jpeg');
    });
    test('keeps matching names', () {
      expect(imageFileName(png, 'a.png'), 'a.png');
      expect(imageFileName(jpeg, 'a.jpeg'), 'a.jpeg');
      expect(imageFileName([1, 2, 3], 'a.heic'), 'a.heic');
    });
  });

  group('AppIconService.resolve', () {
    // 2026-11-27 is a Friday.
    String at(String iso, {String campaign = 'default', bool juma = true}) =>
        AppIconService.resolve(
          campaign: campaign,
          jumaEnabled: juma,
          nowUtc: DateTime.parse(iso),
        );
    test('Friday in Tashkent → juma', () {
      expect(at('2026-11-27T10:00:00Z'), 'juma');
      // Thu 19:30 UTC = Fri 00:30 Tashkent.
      expect(at('2026-11-26T19:30:00Z'), 'juma');
      // Fri 19:30 UTC = Sat 00:30 Tashkent.
      expect(at('2026-11-27T19:30:00Z'), 'default');
    });
    test('other days → default; switch off → default', () {
      expect(at('2026-11-25T10:00:00Z'), 'default');
      expect(at('2026-11-27T10:00:00Z', juma: false), 'default');
    });
    test('campaign wins over Friday', () {
      expect(at('2026-11-27T10:00:00Z', campaign: 'green'), 'green');
      expect(at('2026-11-27T10:00:00Z', campaign: 'bogus'), 'juma');
    });
    test('1 Dec – 15 Jan (Tashkent) → newyear, even on Fridays', () {
      // 2026-12-04 is a Friday; 30 Nov 19:30 UTC = 1 Dec 00:30 Tashkent.
      expect(at('2026-12-04T10:00:00Z'), 'newyear');
      expect(at('2026-11-30T19:30:00Z'), 'newyear');
      expect(at('2027-01-15T10:00:00Z'), 'newyear');
      expect(at('2027-01-15T19:30:00Z'), 'default');
      expect(at('2026-12-07T10:00:00Z', campaign: 'green'), 'green');
      expect(
        AppIconService.resolve(
          campaign: 'default',
          jumaEnabled: true,
          newYearEnabled: false,
          nowUtc: DateTime.parse('2026-12-04T10:00:00Z'),
        ),
        'juma',
      );
    });
  });

  group('AppStrings.count', () {
    const ru = AppStrings(AppLang.ru);
    const en = AppStrings(AppLang.en);
    const uz = AppStrings(AppLang.uz);
    test('russian plural forms', () {
      expect(ru.count('map.listings_count', 1), '1 объявление');
      expect(ru.count('map.listings_count', 4), '4 объявления');
      expect(ru.count('map.listings_count', 12), '12 объявлений');
      expect(ru.count('map.listings_count', 22), '22 объявления');
      expect(ru.count('map.listings_count', 88), '88 объявлений');
      expect(ru.count('map.listings_count', 121), '121 объявление');
      expect(ru.count('master.years', 3), '3 года');
    });
    test('english and uzbek', () {
      expect(en.count('map.listings_count', 1), '1 listing');
      expect(en.count('map.listings_count', 5), '5 listings');
      expect(uz.count('map.listings_count', 5), '5 ta e’lon');
    });
    test('region labels are localized', () {
      final r = uzRegions.first;
      expect(r.label(ru.call), 'Ташкент');
      expect(r.label(uz.call), 'Toshkent shahri');
    });
  });

  group('UX fixes', () {
    test('cleanServerText makes wallet history readable', () {
      expect(
        cleanServerText('JOB #1 — 7 kunga boost'),
        'Ish e’loni №1 — 7 kun TOPda',
      );
      expect(
        cleanServerText('REAL_ESTATE #1403 — 1 kunga boost'),
        'Ko‘chmas mulk e’loni №1403 — 1 kun TOPda',
      );
      expect(
        cleanServerText("Top-up tasdiqlandi (so'rov #12)"),
        'To‘lov tasdiqlandi',
      );
    });

    test('districtLocationId finds a district inside its region', () {
      final tree = [
        LocationNode.fromJson({
          'id': 1,
          'name': 'O‘zbekiston',
          'type': 'COUNTRY',
          'children': [
            {
              'id': 324,
              'name': 'Toshkent shahri',
              'type': 'REGION',
              'children': [
                {'id': 400, 'name': 'Chilonzor tumani', 'type': 'DISTRICT'},
                {'id': 401, 'name': 'Bektemir tumani', 'type': 'DISTRICT'},
              ],
            },
          ],
        }),
      ];
      final tashkent = uzRegions.first;
      expect(districtLocationId(tree, tashkent, 'Chilonzor'), 400);
      expect(districtLocationId(tree, tashkent, 'Bektemir tumani'), 401);
      expect(districtLocationId(tree, tashkent, 'Yunusobod'), isNull);
    });
  });

  group('ThousandsFormatter', () {
    TextEditingValue type(String text) =>
        const ThousandsFormatter().formatEditUpdate(
          TextEditingValue.empty,
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: text.length),
          ),
        );

    test('groups digits and keeps cursor at end', () {
      final v = type('45000');
      expect(v.text, '45 000');
      expect(v.selection.end, 6);
      expect(type('1234567').text, '1 234 567');
      expect(type('12a3').text, '123');
      expect(type('').text, '');
    });

    test('digitsOf / groupThousands round trip', () {
      expect(digitsOf('45 000'), '45000');
      expect(groupThousands('007500'), '7 500');
    });
  });
}
