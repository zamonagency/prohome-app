import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/common/models/paginated.dart';
import 'package:prohome_b2c/src/core/utils/translit.dart';

void main() {
  test('lotindan kirillga', () {
    expect(alternateScript('Fargona'), 'фаргона');
    expect(alternateScript("Farg'ona"), 'фаргона');
    expect(alternateScript('Chilonzor'), 'чилонзор');
    expect(alternateScript('hovli'), 'ховли');
  });

  test('kirilldan lotinga', () {
    expect(alternateScript('Фаргона'), 'fargona');
    expect(alternateScript('Ўзбекистон'), 'o‘zbekiston');
  });

  test('aralash, qisqa yoki raqam uchun null', () {
    expect(alternateScript('a'), isNull);
    expect(alternateScript('123'), isNull);
    expect(alternateScript('Fargona шахар'), isNull);
    expect(alternateScript(null), isNull);
  });

  test('ikki natija birlashtiriladi, takrorlar olib tashlanadi', () async {
    final calls = <String?>[];
    final r = await searchInBothScripts<int>('Fargona', (q) async {
      calls.add(q);
      return q == 'Fargona'
          ? const Paginated(items: [1, 2], total: 2)
          : const Paginated(items: [2, 3, 4], total: 3, totalPages: 2);
    }, (i) => i);
    expect(calls, ['Fargona', 'фаргона']);
    expect(r.items, [1, 2, 3, 4]);
    expect(r.hasMore, isTrue);
  });
}
