/// Chercher sans se soucier des accents, des capitales ni des apostrophes.
const _simples = {
  'àâäáãå': 'a',
  'éèêë': 'e',
  'îïíì': 'i',
  'ôöóòõō': 'o',
  'ùûüú': 'u',
  'ÿý': 'y',
  'ç': 'c',
  'ñ': 'n',
  'œ': 'oe',
  'æ': 'ae',
  '’ʼ': "'",
  '\u00A0\u202F': ' ',
};
final _plis = {
  for (final MapEntry(:key, :value) in _simples.entries)
    for (final c in key.split('')) c: value,
};

/// Le texte plié, et pour chaque signe plié, sa place dans le texte d'origine.
(String, List<int>) plier(String t) {
  final s = StringBuffer(), places = <int>[];
  for (var i = 0; i < t.length; i++) {
    final u = t.codeUnitAt(i);
    if (u >= 0x300 && u <= 0x36F) continue;
    final c = t[i].toLowerCase(), p = _plis[c] ?? c;
    s.write(p);
    places.addAll(List.filled(p.length, i));
  }
  return ('$s', places);
}

/// Le mot trouvé, et ce qui l'entoure.
typedef Extrait = ({String avant, String mot, String apres});

Extrait? extrait(String texte, String cherche) {
  final (s, places) = plier(texte);
  final q = plier(cherche.trim()).$1, i = q.isEmpty ? -1 : s.indexOf(q);
  if (i < 0) return null;
  final a = places[i], fin = i + q.length, z = fin < places.length ? places[fin] : texte.length, d = a > 34 ? a - 34 : 0;
  final suite = texte.length > z + 58 ? '${texte.substring(z, z + 58).replaceFirst(RegExp(r'\s\S*$'), '')}…' : texte.substring(z);
  final avant = texte.substring(d, a);
  return (avant: d > 0 ? '…${avant.replaceFirst(RegExp(r'^\S*\s'), '')}' : avant, mot: texte.substring(a, z), apres: suite);
}
