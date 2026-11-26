import '../../common/models/paginated.dart';

const _latToCyr = <String, String>{
  "o'": 'у',
  'o‘': 'у',
  'o’': 'у',
  'oʻ': 'у',
  "g'": 'г',
  'g‘': 'г',
  'g’': 'г',
  'gʻ': 'г',
  'sh': 'ш',
  'ch': 'ч',
  'yo': 'ё',
  'yu': 'ю',
  'ya': 'я',
  'ts': 'ц',
  'a': 'а',
  'b': 'б',
  'd': 'д',
  'e': 'е',
  'f': 'ф',
  'g': 'г',
  'h': 'х',
  'i': 'и',
  'j': 'ж',
  'k': 'к',
  'l': 'л',
  'm': 'м',
  'n': 'н',
  'o': 'о',
  'p': 'п',
  'q': 'к',
  'r': 'р',
  's': 'с',
  't': 'т',
  'u': 'у',
  'v': 'в',
  'x': 'х',
  'y': 'й',
  'z': 'з',
};

const _cyrToLat = <String, String>{
  'ў': 'o‘',
  'ғ': 'g‘',
  'қ': 'q',
  'ҳ': 'h',
  'ш': 'sh',
  'щ': 'sh',
  'ч': 'ch',
  'ё': 'yo',
  'ю': 'yu',
  'я': 'ya',
  'ц': 'ts',
  'а': 'a',
  'б': 'b',
  'в': 'v',
  'г': 'g',
  'д': 'd',
  'е': 'e',
  'ж': 'j',
  'з': 'z',
  'и': 'i',
  'й': 'y',
  'к': 'k',
  'л': 'l',
  'м': 'm',
  'н': 'n',
  'о': 'o',
  'п': 'p',
  'р': 'r',
  'с': 's',
  'т': 't',
  'у': 'u',
  'ф': 'f',
  'х': 'x',
  'ы': 'i',
  'э': 'e',
  'ъ': '’',
  'ь': '',
};

final _cyrillic = RegExp('[а-яёўғқҳ]', caseSensitive: false);
final _latin = RegExp('[a-z]', caseSensitive: false);

String _convert(String input, Map<String, String> table) {
  final src = input.toLowerCase();
  final keys = table.keys.toList()..sort((a, b) => b.length - a.length);
  final out = StringBuffer();
  var i = 0;
  while (i < src.length) {
    String? hit;
    for (final k in keys) {
      if (src.startsWith(k, i)) {
        hit = k;
        break;
      }
    }
    if (hit == null) {
      out.write(src[i]);
      i++;
    } else {
      out.write(table[hit]);
      i += hit.length;
    }
  }
  return out.toString();
}

String? alternateScript(String? query) {
  final q = query?.trim() ?? '';
  if (q.length < 2) return null;
  final hasCyr = _cyrillic.hasMatch(q);
  final hasLat = _latin.hasMatch(q);
  if (hasCyr == hasLat) return null;
  final alt = hasLat ? _convert(q, _latToCyr) : _convert(q, _cyrToLat);
  return alt == q.toLowerCase() ? null : alt;
}

Future<Paginated<T>> searchInBothScripts<T>(
  String? search,
  Future<Paginated<T>> Function(String? search) fetch,
  Object Function(T item) idOf,
) async {
  final alt = alternateScript(search);
  if (alt == null) return fetch(search);
  final results = await Future.wait([
    fetch(search),
    fetch(alt).catchError((_) => Paginated<T>(items: const [])),
  ]);
  final seen = <Object>{};
  final items = [
    for (final r in results)
      for (final item in r.items)
        if (seen.add(idOf(item))) item,
  ];
  final a = results[0];
  final b = results[1];
  return Paginated<T>(
    items: items,
    page: a.page,
    limit: a.limit,
    // Server o'zi ham ikkala yozuvda qidiradi (26.11: "kvartira" va
    // "квартира" ikkalasi 116) — yig'indi sonni ikki barobar qilardi.
    total: a.total > b.total ? a.total : b.total,
    totalPages: a.totalPages > b.totalPages ? a.totalPages : b.totalPages,
  );
}
