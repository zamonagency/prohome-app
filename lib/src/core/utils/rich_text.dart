/// Blog matnini oddiy matnga aylantiradi: HTML teglar va asosiy Markdown
/// belgilari olib tashlanadi, paragraflar saqlanadi. Havola matni qoladi.
String richToPlain(String input) {
  var t = input.replaceAll('\r\n', '\n');
  if (RegExp(r'<[a-zA-Z/][^>]*>').hasMatch(t)) {
    t = t
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(
          RegExp(
            r'</(p|div|h[1-6]|li|ul|ol|blockquote)>',
            caseSensitive: false,
          ),
          '\n\n',
        )
        .replaceAll(RegExp(r'<li[^>]*>', caseSensitive: false), '• ')
        .replaceAll(RegExp(r'<[^>]+>'), '');
    const entities = {
      '&nbsp;': ' ',
      '&amp;': '&',
      '&lt;': '<',
      '&gt;': '>',
      '&quot;': '"',
      '&#39;': "'",
      '&apos;': "'",
    };
    entities.forEach((k, v) => t = t.replaceAll(k, v));
  }
  t = t
      // Sarlavha belgilari: "## Ipoteka" -> "Ipoteka"
      .replaceAll(RegExp(r'^[ \t]{0,3}#{1,6}[ \t]+', multiLine: true), '')
      // Qalin/kursiv: **x**, __x__, *x*
      .replaceAllMapped(RegExp(r'(\*\*|__)(.+?)\1'), (m) => m[2]!)
      .replaceAllMapped(
        RegExp(r'(?<![\w*])\*(?!\s)(.+?)\*(?!\w)'),
        (m) => m[1]!,
      )
      // Havola: [matn](url) -> matn
      .replaceAllMapped(RegExp(r'\[([^\]]+)\]\([^)]+\)'), (m) => m[1]!)
      // Ro'yxat: "- x" / "* x" -> "• x"
      .replaceAll(RegExp(r'^[ \t]*[-*][ \t]+', multiLine: true), '• ')
      .replaceAll(RegExp(r'[ \t]+\n'), '\n')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n');
  return t.trim();
}

enum RichBlockKind { heading, bullet, paragraph }

typedef RichBlock = ({RichBlockKind kind, String text});

/// Maqola matnini bloklarga ajratadi: sarlavha (`<h1-6>` / `## `), ro'yxat
/// bandi (`<li>` / `- `) va oddiy paragraf — sahifada har biri o'z uslubida
/// chiziladi (oldin sarlavha ham oddiy paragraf bo'lib ko'rinardi).
List<RichBlock> richToBlocks(String input) {
  const mark = '\u0001';
  final pre = input
      .replaceAll('\r\n', '\n')
      .replaceAllMapped(
        RegExp(
          r'<h[1-6][^>]*>(.*?)</h[1-6]>',
          caseSensitive: false,
          dotAll: true,
        ),
        (m) => '\n\n$mark${m[1]}\n\n',
      )
      .replaceAllMapped(
        RegExp(r'^[ \t]{0,3}#{1,6}[ \t]+(.+)$', multiLine: true),
        (m) => '$mark${m[1]}',
      );
  final plain = richToPlain(pre);
  final out = <RichBlock>[];
  for (final raw in plain.split(RegExp(r'\n\s*\n'))) {
    final p = raw.trim();
    if (p.isEmpty) continue;
    if (p.startsWith(mark)) {
      out.add((kind: RichBlockKind.heading, text: p.substring(1).trim()));
    } else if (p.startsWith('• ')) {
      // "• a\n• b" — har bir band alohida.
      for (final line in p.split('\n')) {
        final l = line.trim();
        if (l.isEmpty) continue;
        out.add((
          kind: l.startsWith('• ')
              ? RichBlockKind.bullet
              : RichBlockKind.paragraph,
          text: l.startsWith('• ') ? l.substring(2).trim() : l,
        ));
      }
    } else {
      out.add((kind: RichBlockKind.paragraph, text: p.replaceAll(mark, '')));
    }
  }
  return out;
}
