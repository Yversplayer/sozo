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

/// Les couleurs d'une affiche : le fond, la phrase, le bloc du bas et ce qu'on y écrit.
enum Ton {
  noir(Teintes.encre, Teintes.papier, Teintes.or, Teintes.encre),
  prune(Teintes.prune, Color(0xFFCF86E4), Teintes.orchidee, Teintes.encre),
  brun(Teintes.brun, Teintes.or, Teintes.or, Teintes.encre),
  tilleul(Teintes.tilleul, Teintes.encre, Teintes.prune, Teintes.papier),
  lilas(Teintes.lilas, Teintes.prune, Teintes.violet, Teintes.blanc);

  const Ton(this.fond, this.phrase, this.bloc, this.surBloc);

  final Color fond, phrase, bloc, surBloc;
}

enum Mise { uni, mot, blocs, photo, portrait }

/// Un texte d'Inspiration.
class TexteCourt {
  const TexteCourt(this.texte, {required this.auteur, required this.genre, required this.ton, required this.mise, this.photo, this.x = 50, this.y = 50});

  final String texte, auteur, genre;
  final Ton ton;
  final Mise mise;
  final String? photo;
  final double x, y;
}

/// L'affiche en petit, dans une rangée.
class PetiteAffiche extends StatelessWidget {
  const PetiteAffiche(this.t, {super.key, this.largeur = 120, this.hauteur = 156});

  final TexteCourt t;
  final double largeur, hauteur;

  @override
  Widget build(BuildContext context) {
    const m = 11.0;
    final l = largeur - 2 * m, h = hauteur - 2 * m, c = t.ton.phrase;
    Widget phrase(String s, double l, double h, double max, Color c) {
      final (lignes, taille) = composer(s, l, h, max);
      return TitreGeant(lignes, taille: taille, couleur: c, entete: false);
    }

    final Widget corps;
    switch (t.mise) {
      case Mise.blocs:
        final i = t.texte.lastIndexOf(RegExp(r'(?<=[.!?…]) '));
        final (lignes, taille) = composer(t.texte.substring(i + 1), l, hauteur * .46, largeur * .3);
        final hb = hauteurGeant(lignes) * taille + 2 * m;
        corps = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(m),
                child: Align(alignment: Alignment.topLeft, child: phrase(t.texte.substring(0, i), l, hauteur - hb - 2 * m, largeur * .3, c)),
              ),
            ),
            Container(
              color: t.ton.bloc,
              padding: const EdgeInsets.all(m),
              child: TitreGeant(lignes, taille: taille, couleur: t.ton.surBloc, entete: false),
            ),
          ],
        );
      case Mise.mot:
        final mots = _mots(t.texte), mot = mots.removeLast().replaceAll(RegExp(r'[.…]+$'), '');
        final s = [largeur * .86, h * .5, (largeur * 1.05 - m) / largeurGeant(mot) * 100].reduce(min);
        corps = Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(left: m, top: m, child: phrase(mots.join(' '), l, h - s * 1.02, min(largeur * .36 * .76, s * .62), c)),
            Positioned(
              left: m - s * .02,
              bottom: m + s * .045,
              child: Text(mot.toUpperCase(), softWrap: false, style: geant(s, couleur: c)),
            ),
          ],
        );
      case Mise.uni || Mise.photo || Mise.portrait:
        corps = Padding(
          padding: const EdgeInsets.all(m),
          child: Align(alignment: Alignment.topLeft, child: phrase(t.texte, l, h, largeur * .36, t.mise == Mise.photo ? Teintes.papier : c)),
        );
    }
    return MediaQuery.withNoTextScaling(
      child: ExcludeSemantics(
        child: Container(
          width: largeur,
          height: hauteur,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: t.mise == Mise.photo ? Teintes.encre : t.ton.fond, borderRadius: BorderRadius.circular(14)),
          child: Stack(
            children: [
              if (t.mise == Mise.photo) ...[
                Positioned.fill(
                  child: Photo(t.photo!, x: t.x, y: t.y),
                ),
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xB3181010), Color(0x4D181010)]),
                    ),
                  ),
                ),
              ],
              // Un portrait en deux encres : la couleur de la phrase, puis celle du fond.
              if (t.mise == Mise.portrait)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: hauteur * .52,
                  child: ColorFiltered(
                    colorFilter: ColorFilter.mode(t.ton.fond, BlendMode.lighten),
                    child: Photo(t.photo!, x: t.x, y: t.y, teinte: t.ton.phrase),
                  ),
                ),
              Positioned.fill(child: corps),
            ],
          ),
        ),
      ),
    );
  }
}
