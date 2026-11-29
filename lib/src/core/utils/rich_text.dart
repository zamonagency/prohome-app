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
