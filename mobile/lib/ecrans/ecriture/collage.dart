import 'package:flutter_quill/quill_delta.dart';
import 'package:flutter_quill_delta_from_html/flutter_quill_delta_from_html.dart';

/// Le nom du petit trait qui sépare deux passages.
const separation = 'separation';

/// Une adresse qu'on accepte dans un texte. « exemple.org » devient « https://exemple.org ». Rien d'autre que le web et le courrier.
String? adresse(String t) {
  final a = t.trim();
  if (a.isEmpty || a.contains(RegExp(r'\s'))) return null;
  if (RegExp(r'^(https?://|mailto:)[^/\s]', caseSensitive: false).hasMatch(a)) return a;
  if (RegExp(r'^[^@/:]+@[^@/:]+\.[a-z]{2,}$', caseSensitive: false).hasMatch(a)) return 'mailto:$a';
  if (RegExp(r'^[a-z][a-z0-9+.-]*:', caseSensitive: false).hasMatch(a) && !RegExp(r'^[^/:]+\.[a-z]{2,}:\d+', caseSensitive: false).hasMatch(a)) return null;
  return RegExp(r'^[^/\s.]+(\.[^/\s.]+)*\.[a-z]{2,}(:\d+)?([/?#].*)?$', caseSensitive: false).hasMatch(a) ? 'https://$a' : null;
}

/// Ce qui vient d'une page web, d'un message ou d'un document.
Delta deHtml(String html) {
  // Les documents de Google mettent tout dans un gras qui n'en est pas un.
  final h = html.replaceAll(RegExp(r'<b\s[^>]*font-weight:\s*(normal|400)[^>]*>', caseSensitive: false), '');
  return HtmlToDelta().convert(h);
}

/// Garde le sens (titre, gras, italique, souligné, barré, listes, citation, lien, place) et rien de l'habillage.
Delta propre(Delta d) {
  final r = Delta();
  for (final o in d.toList()) {
    if (!o.isInsert) continue;
    final a = <String, dynamic>{
      for (final MapEntry(:key, :value) in (o.attributes ?? const <String, dynamic>{}).entries)
        ...switch (key) {
          'bold' || 'italic' || 'underline' || 'strike' || 'blockquote' when value == true => {key: true},
          'header' when value is int => {'header': 2},
          'list' when value == 'bullet' || value == 'ordered' => {'list': value},
          'align' when const ['center', 'right', 'justify'].contains(value) => {'align': value},
          'link' when value is String && adresse(value) != null => {'link': adresse(value)},
          _ => const <String, dynamic>{},
        },
    };
    switch (o.data) {
      case final String t:
        final net = t.replaceAll('\r\n', '\n').replaceAll('\r', '\n').replaceAll('\uFFFC', '');
        if (net.isNotEmpty) r.insert(net, a.isEmpty ? null : a);
      case final Map<dynamic, dynamic> m when m.containsKey(separation):
        r.insert({separation: ''});
    }
  }
  // La fin de ligne ajoutée par la conversion ne coupe pas la phrase où l'on colle.
  if (r.isNotEmpty) {
    final z = r.last;
    if (z.data case final String t when t.endsWith('\n') && z.attributes == null) {
      final l = r.toList()..removeLast();
      final s = Delta();
      l.forEach(s.push);
      final reste = t.substring(0, t.length - 1);
      if (reste.isNotEmpty) s.insert(reste);
      return s;
    }
  }
  return r;
}
