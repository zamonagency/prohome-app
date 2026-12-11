import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/common/models/paginated.dart';

void main() {
  group('Paginated and Helper parsing tests', () {
    test('Paginated.parse from List', () {
      final rawList = [
        {'id': 1, 'name': 'Item 1'},
        {'id': 2, 'name': 'Item 2'},
      ];

      final result = Paginated.parse(rawList, (j) => j['name'] as String);

      expect(result.items.length, 2);
      expect(result.items.first, 'Item 1');
      expect(result.items.last, 'Item 2');
      expect(result.page, 1);
      expect(result.total, 2);
      expect(result.hasMore, false);
    });

    test('Paginated.parse from Map with data and meta', () {
      final rawMap = {
        'data': [
          {'id': 10, 'title': 'Villa'},
        ],
        'meta': {'page': 1, 'limit': 10, 'total': 30, 'totalPages': 3},
      };

      final result = Paginated.parse(rawMap, (j) => j['title'] as String);

      expect(result.items.length, 1);
      expect(result.items.first, 'Villa');
      expect(result.page, 1);
      expect(result.limit, 10);
      expect(result.total, 30);
      expect(result.totalPages, 3);
      expect(result.hasMore, true);
    });

    test('Paginated.parse handles null or unexpected types gracefully', () {
      final result = Paginated.parse<String>(null, (j) => '');
      expect(result.items, isEmpty);
      expect(result.hasMore, false);
    });

    test('unwrap returns correct map', () {
      expect(
        unwrap({
          'data': {'foo': 'bar'},
        }),
        {'foo': 'bar'},
      );
      expect(unwrap({'foo': 'bar'}), {'foo': 'bar'});
      expect(unwrap(null), <String, dynamic>{});
    });

    test('asInt and asDouble parse numbers correctly', () {
      expect(asInt(42), 42);
      expect(asInt('123'), 123);
      expect(asInt(null), isNull);
      expect(asInt('invalid'), isNull);

      expect(asDouble(3.14), 3.14);
      expect(asDouble('12.5'), 12.5);
      expect(asDouble(100), 100.0);
      expect(asDouble(null), isNull);
    });

    test('isRecentlyCreated — "YANGI" nishon uchun 24 soatlik chegara', () {
      final now = DateTime.now();
      expect(
        isRecentlyCreated(
          now.subtract(const Duration(hours: 1)).toIso8601String(),
        ),
        isTrue,
      );
      expect(
        isRecentlyCreated(
          now.subtract(const Duration(hours: 25)).toIso8601String(),
        ),
        isFalse,
      );
      expect(isRecentlyCreated(null), isFalse);
      expect(isRecentlyCreated(''), isFalse);
      expect(isRecentlyCreated('not-a-date'), isFalse);
    });
  });
}
