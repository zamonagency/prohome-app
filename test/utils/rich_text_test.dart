import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/core/utils/rich_text.dart';

void main() {
  test('HTML teglar olib tashlanadi, paragraflar qoladi', () {
    expect(
      richToPlain(
        '<p>Uy tanlashda <b>hujjatlarni</b> tekshiring.</p>'
        '<p><a href="https://x.uz">Batafsil</a> &amp; boshqa</p>',
      ),
      'Uy tanlashda hujjatlarni tekshiring.\n\nBatafsil & boshqa',
    );
  });

  test('Markdown belgilari olib tashlanadi', () {
    expect(
      richToPlain(
        '## Ipoteka\n\n**Bank** shartlarini [solishtiring](https://a.b).\n\n- Narx\n- Joylashuv',
      ),
      'Ipoteka\n\nBank shartlarini solishtiring.\n\n• Narx\n• Joylashuv',
    );
  });

  test('oddiy matn o\'zgarmaydi', () {
    expect(richToPlain('Oddiy matn 5*3 = 15'), 'Oddiy matn 5*3 = 15');
  });

  test('richToBlocks: sarlavha, band va paragraf ajraladi', () {
    final b = richToBlocks(
      '<p>Kirish.</p><h3>Nimalar o\'zgaradi</h3><ul><li>Foiz</li><li>Muddat</li></ul>',
    );
    expect(b.map((e) => e.kind).toList(), [
      RichBlockKind.paragraph,
      RichBlockKind.heading,
      RichBlockKind.bullet,
      RichBlockKind.bullet,
    ]);
    expect(b[1].text, 'Nimalar o\'zgaradi');
    expect(b[3].text, 'Muddat');
  });

  test('richToBlocks: Markdown', () {
    final b = richToBlocks('## Sarlavha\n\nMatn\n\n- bir\n- ikki');
    expect(b.first, (kind: RichBlockKind.heading, text: 'Sarlavha'));
    expect(b.where((e) => e.kind == RichBlockKind.bullet).length, 2);
  });
}
