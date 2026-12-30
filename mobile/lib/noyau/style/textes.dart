import 'package:flutter/widgets.dart';

import 'couleurs.dart';

/// Archivo, la voix de l'interface. Les deux axes sont toujours fixés.
TextStyle archivo(
  double taille, {
  double poids = 500,
  double largeur = 100,
  Color? couleur,
  double hauteur = 1.4,
  double espace = 0,
  double mots = 0,
  TextDecoration? trait,
}) => TextStyle(
  fontFamily: 'Archivo',
  fontSize: taille,
  height: hauteur,
  leadingDistribution: TextLeadingDistribution.even,
  letterSpacing: espace * taille,
  wordSpacing: mots * taille,
  color: couleur,
  fontVariations: [FontVariation('wdth', largeur), FontVariation('wght', poids)],
  decoration: trait,
  decorationColor: couleur,
  decorationThickness: 1.4,
);

/// Les titres géants : serrés, noirs, en capitales.
TextStyle geant(double taille, {Color? couleur, double hauteur = .87}) =>
    archivo(taille, poids: 900, largeur: 62, couleur: couleur, hauteur: hauteur, espace: -.014, mots: .07);

/// Les grands boutons.
TextStyle bouton(double taille, {Color? couleur}) => archivo(taille, poids: 900, largeur: 72, couleur: couleur, hauteur: 1, espace: .005);

/// Les petites étiquettes en capitales.
TextStyle etiquette({Color? couleur}) => archivo(11, poids: 700, largeur: 108, couleur: couleur, hauteur: 1, espace: .035);

/// Literata, la voix des livres.
TextStyle literata(double taille, {double poids = 600, Color? couleur, double hauteur = 1.14, double espace = -.012, bool italique = false}) => TextStyle(
  fontFamily: 'Literata',
  fontSize: taille,
  height: hauteur,
  leadingDistribution: TextLeadingDistribution.even,
  letterSpacing: espace * taille,
  color: couleur,
  fontStyle: italique ? FontStyle.italic : FontStyle.normal,
  fontVariations: [FontVariation('opsz', taille.clamp(7, 72)), FontVariation('wght', poids)],
);

/// Un signe double ne commence jamais une ligne : l'espace d'avant ne se coupe pas.
String typo(String t) => t.replaceAllMapped(RegExp('[ \u00A0]([;:!?»])'), (m) => '\u00A0${m[1]}').replaceAll(RegExp('«[ \u00A0]'), '«\u00A0');

/// L'espace à ajouter au-dessus de chaque ligne sauf la première : un accent ou une queue de lettre demande de l'air.
double air(List<String> lignes) {
  var e = 0.0;
  for (var i = 1; i < lignes.length; i++) {
    if (e < .075 && RegExp('[QÇ,;]').hasMatch(lignes[i - 1].toUpperCase())) e = .075;
    if (RegExp('[ÀÂÄÉÈÊËÎÏÔÖÙÛÜŌ]').hasMatch(lignes[i].toUpperCase())) e = .15;
  }
  return e;
}

/// Un titre géant. Chaque ligne tient sur sa ligne ; s'il manque de la place, le titre entier rétrécit.
class TitreGeant extends StatelessWidget {
  const TitreGeant(
    this.lignes, {
    super.key,
    required this.taille,
    this.couleur,
    this.hauteur = .87,
    this.entete = true,
    this.alignement = Alignment.centerLeft,
  });

  final List<String> lignes;
  final double taille;
  final Color? couleur;
  final double hauteur;
  final bool entete;
  final Alignment alignement;

  @override
  Widget build(BuildContext context) {
    final e = air(lignes) * taille;
    return Semantics(
      container: entete,
      header: entete,
      label: lignes.join(' '),
      excludeSemantics: true,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: taille < 45 ? 1.15 : 1,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: alignement,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, l) in lignes.indexed)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : e),
                  child: Text(
                    l.toUpperCase(),
                    softWrap: false,
                    style: geant(taille, couleur: couleur, hauteur: hauteur),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// La largeur d'un titre géant de taille 100, en points.
final _largeurs = <String, double>{};
double largeurGeant(String t) => _largeurs.putIfAbsent(t, () {
  final p = TextPainter(
    text: TextSpan(text: t.toUpperCase(), style: geant(100)),
    textDirection: TextDirection.ltr,
  )..layout();
  final l = p.width;
  p.dispose();
  return l;
});

/// La plus grande taille où la ligne la plus longue tient dans la largeur.
double tenir(List<String> lignes, double largeur, double max) {
  final l = lignes.map(largeurGeant).reduce((a, b) => a > b ? a : b);
  return l * max / 100 > largeur ? (largeur / l * 100).floorToDouble() : max;
}

/// Le style des textes ordinaires : sans lui, Android prendrait sa propre police.
final texteCourant = archivo(15, couleur: Teintes.encre);
