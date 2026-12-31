import 'dart:math';

import 'package:flutter/widgets.dart';

import 'couleurs.dart';
import 'couverture.dart';
import 'textes.dart';

/// Un petit mot ne finit pas une ligne.
final _faible = RegExp(
  r'^(le|la|les|un|une|des|du|de|à|au|aux|et|ou|en|dans|sur|par|sans|que|qu’il|qu’elle|qui|ce|ces|ne|se|sa|son|ses|ma|mon|mes|on|il|elle|ils|elles|je|tu|c’est|n’est|est|a|s’y|y|d’un|d’une)$',
  caseSensitive: false,
);

/// La hauteur d'un titre géant, en fois sa taille, accents compris.
double hauteurGeant(List<String> l) => l.length * .87 + (l.length - 1) * air(l);

List<String> _mots(String t) => typo(t).trim().split(RegExp(r'[ \n]+'));

final _gardees = <(String, double, double, double), (List<String>, double)>{};

/// Une phrase devient une affiche : la taille et les coupes se choisissent toutes seules.
/// Le même calcul que « affiche() » dans la maquette (docs/STYLE.md, partie 12).
(List<String>, double) composer(String t, double largeur, double hauteur, double max) => _gardees.putIfAbsent((t, largeur, hauteur, max), () {
  final m = _mots(t), n = m.length;
  final w = [
    for (var i = 0; i < n; i++) [for (var j = 0; j < n; j++) j < i ? 0.0 : largeurGeant(m.sublist(i, j + 1).join(' '))],
  ];
  int faible(int j) {
    if (j >= n || !_faible.hasMatch(m[j - 1])) return 0;
    return j >= 2 && RegExp(r'[.!?]$').hasMatch(m[j - 2]) ? 2 : 1;
  }

  const infini = 1e9;
  var taille = 0.0, note = 0.0, lignes = [t];
  for (var k = 1; k <= min(n, 12); k++) {
    // 1. La plus petite largeur possible en k lignes.
    var f = List.filled(n + 1, infini)..[0] = 0;
    for (var q = 1; q <= k; q++) {
      final g = List.filled(n + 1, infini);
      for (var j = q; j <= n; j++) {
        for (var i = q - 1; i < j; i++) {
          g[j] = min(g[j], max_(f[i], w[i][j - 1]));
        }
      }
      f = g;
    }
    // 2. Avec un peu d'aise, les coupes les mieux équilibrées.
    for (final aise in [1.03, 1.12, 1.24, 1.4]) {
      final large = f[n] * aise;
      var c = List.filled(n + 1, infini)..[0] = 0;
      final d = List.generate(k + 1, (_) => List.filled(n + 1, 0));
      for (var q = 1; q <= k; q++) {
        final g = List.filled(n + 1, infini);
        for (var j = q; j <= n; j++) {
          for (var i = q - 1; i < j; i++) {
            final x = w[i][j - 1];
            if (x > large) continue;
            final v = c[i] + pow(1 - x / large, 2) + .55 * faible(j) - (j < n && RegExp(r'[.,;:!?]$').hasMatch(m[j - 1]) ? .14 : 0);
            if (v < g[j]) {
              g[j] = v;
              d[q][j] = i;
            }
          }
        }
        c = g;
      }
      if (c[n] > 1e8) continue;
      final l = <String>[];
      var petits = 0;
      for (var q = k, j = n; q > 0; q--) {
        petits += faible(j);
        l.insert(0, m.sublist(d[q][j], j).join(' '));
        j = d[q][j];
      }
      final s = [max, largeur / l.map(largeurGeant).reduce(max_) * 100, hauteur / hauteurGeant(l)].reduce(min);
      final v = s * (1 - .3 * petits);
      if (v > note * 1.02) (taille, note, lignes) = ((s * 2).floorToDouble() / 2, v, l);
    }
  }
  return (lignes, taille);
});

double max_(double a, double b) => a > b ? a : b;

/// La hauteur que prend une phrase composée.
double hauteurDe((List<String>, double) a) => hauteurGeant(a.$1) * a.$2;

const _c = Teintes.papier, _e = Teintes.encre, _b = Teintes.blanc;

/// Les couleurs d'une affiche : le fond, ce qui se lit, la phrase, l'accent ; puis le bloc du bas et ce qu'on y écrit.
/// Les deux encres d'un portrait vont de la plus claire à la plus foncée.
enum Ton {
  noir(_e, _c, _c, Teintes.orchidee, Teintes.or, _e, .5, (_c, _e)),
  prune(Teintes.prune, _c, Color(0xFFCF86E4), Teintes.orchidee, Teintes.orchidee, _e, .45, (_c, Teintes.prune)),
  brun(Teintes.brun, _c, Teintes.or, Teintes.or, Teintes.or, _e, .45, (Teintes.or, Teintes.brun)),
  violet(Teintes.violet, _b, _b, Teintes.lilas, Teintes.lilas, _e, .6, (Color(0xFFF0C9F6), Teintes.violet)),
  creme(_c, _e, Teintes.violet, Teintes.violet, Teintes.violet, _b, .62, (_c, _e)),
  sable(Teintes.sable, _e, _e, Teintes.violet, Teintes.or, _e, .62, (Teintes.sable, _e)),
  or(Teintes.or, _e, _e, _e, _e, _c, .66, (Teintes.or, _e)),
  tilleul(Teintes.tilleul, _e, _e, Teintes.violet, Teintes.prune, _c, .62, (Teintes.tilleul, Teintes.prune)),
  lilas(Teintes.lilas, _e, Teintes.prune, Teintes.violet, Teintes.violet, _b, .58, (Teintes.lilas, Teintes.prune));

  const Ton(this.fond, this.texte, this.phrase, this.accent, this.bloc, this.surBloc, this.force, this.encres);

  final Color fond, texte, phrase, accent, bloc, surBloc;

  /// La force des filets.
  final double force;
  final (Color, Color) encres;
}

enum Mise { uni, mot, blocs, page, photo, portrait }

/// Un texte d'Inspiration.
class TexteCourt {
  const TexteCourt({
    required this.id,
    required this.de,
    required this.genre,
    required this._mise,
    required this.ton,
    this.texte = '',
    this.titre,
    this.paragraphes,
    this.vers,
    this.sujet,
    this.source,
    this.livre,
    this.numero,
    this.photo,
    this.qui,
    this.recit,
    this.exemple = false,
    this.invite = false,
  });

  final String id, de, genre, texte;
  final Mise _mise;
  final Ton ton;
  final String? titre, sujet, source, livre, numero, qui;
  final List<String>? paragraphes, vers, recit;
  final Cadre? photo;
  final bool exemple, invite;

  /// La mise en page qui convient : un texte qui ne s'y prête pas passe seul en Uni ou en Page.
  Mise get mise {
    final long = texte.length > 170 || paragraphes != null || vers != null || texte.contains('\n');
    if (long) return Mise.page;
    if (_mise == Mise.blocs && deuxTemps(texte) == null) return Mise.uni;
    if (_mise == Mise.mot && dernierMot(texte) == null) return Mise.uni;
    return _mise;
  }

  /// Ce que l'œil retient : deux voisines ne l'ont jamais en commun.
  Object get couleur => mise == Mise.photo ? Mise.photo : ton;
  bool get surPhoto => mise == Mise.photo;

  /// Tout ce qui se lit, pour la voix et pour « Copier le texte ».
  String get corps => recit?.join('\n') ?? vers?.join('\n') ?? paragraphes?.join('\n') ?? texte;
  String? get chapeau => titre ?? (recit == null ? null : texte);
}

/// Deux phrases, ou une phrase coupée par la virgule la plus proche du milieu.
(String, String)? deuxTemps(String t) {
  final s = [for (final m in RegExp(r'[^.!?…]+[.!?…]+[»\s]*').allMatches(t)) m[0]!];
  if (s.length > 1) return (s.sublist(0, s.length - 1).join().trim(), s.last.trim());
  final v = [for (final m in ', '.allMatches(t)) m.start]..sort((a, b) => (a - t.length / 2).abs().compareTo((b - t.length / 2).abs()));
  return v.isEmpty ? null : (t.substring(0, v.first + 1), t.substring(v.first + 2));
}

/// Le dernier mot, s'il est assez court pour devenir immense.
(String, String)? dernierMot(String t) {
  final m = _mots(t), d = m.removeLast().replaceAll(RegExp(r'[.…]+$'), '').replaceAll(RegExp('\u00A0(?=[!?])'), '');
  return m.isNotEmpty && d.replaceAll(RegExp(r'[^\p{L}]', unicode: true), '').length <= 8 ? (m.join(' '), d) : null;
}

/// Un texte à lire, en Literata.
TextStyle lire(double s, {Color? couleur, bool vers = false}) =>
    literata(s, poids: vers ? 550 : 500, couleur: couleur, hauteur: vers ? 1.3 : 1.36, espace: -.008);

double _hautLit(List<String> p, double l, double s) {
  final t = TextPainter(textDirection: TextDirection.ltr);
  var h = (p.length - 1) * .56 * s;
  for (final x in p) {
    t
      ..text = TextSpan(text: x, style: lire(s))
      ..layout(maxWidth: l);
    h += t.height;
  }
  t.dispose();
  return h;
}

/// La phrase dans sa mise en page : tout ce qui se calcule, une seule fois par texte et par taille d'écran.
class Corps {
  const Corps({this.geant, this.mot, this.tailleMot = 0, this.paragraphes, this.vers, this.lit = 0});

  factory Corps.de(TexteCourt p, double largeur, double hauteur, double m, double max, {bool petit = false}) {
    final l = largeur - 2 * m;
    switch (p.mise) {
      case Mise.page:
        if (p.vers case final v?) {
          final large = v
              .where((x) => x.isNotEmpty)
              .map((x) {
                final t = TextPainter(
                  text: TextSpan(text: x, style: lire(100, vers: true)),
                  textDirection: TextDirection.ltr,
                )..layout();
                final w = t.width;
                t.dispose();
                return w;
              })
              .reduce(max_);
          return Corps(vers: v, lit: ([max * .3, l / large * 98, (hauteur - 8) / (v.length * 1.3)].reduce(min) * 2).floorToDouble() / 2);
        }
        final titre = p.titre == null ? null : composer(p.titre!, l, hauteur * .3, max * .62);
        final h = hauteur - (titre == null ? 2 : hauteurDe(titre) + 15);
        final q = p.paragraphes ?? [...typo(p.texte).split(RegExp(r'\n+')).where((x) => x.isNotEmpty)];
        // La plus grande taille qui tient, au demi-point près.
        var bas = 22, haut = (max * .54).floor();
        while (bas < haut) {
          final s = (bas + haut + 1) ~/ 2;
          _hautLit(q, l, s / 2) <= h ? bas = s : haut = s - 1;
        }
        return Corps(geant: titre, paragraphes: q, lit: bas / 2);
      case Mise.mot:
        final (r, d) = dernierMot(p.texte)!;
        final s = [largeur * .86, hauteur * .5, (largeur * 1.05 - m) / largeurGeant(d) * 100].reduce(min);
        final place = petit ? hauteur - s * 1.02 : min(hauteur - s * .92, hauteur + 26 - s * 1.02);
        return Corps(geant: composer(r, l, place, min(max * .76, s * .62)), mot: d, tailleMot: s);
      default:
        return Corps(geant: composer(p.texte, l, hauteur, max));
    }
  }

  final (List<String>, double)? geant;
  final String? mot;
  final double tailleMot;
  final List<String>? paragraphes, vers;
  final double lit;
}
