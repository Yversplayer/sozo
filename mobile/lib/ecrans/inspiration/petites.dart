import 'package:flutter/widgets.dart';

import '../../donnees/textes.dart';
import '../../noyau/style/affiche.dart';
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/couverture.dart';
import '../../noyau/style/textes.dart';

/// L'affiche en petit, dans une rangée.
class PetiteAffiche extends StatelessWidget {
  const PetiteAffiche(this.t, {super.key, this.largeur = 120, this.hauteur = 156});

  final TexteCourt t;
  final double largeur, hauteur;

  @override
  Widget build(BuildContext context) {
    const m = 11.0;
    final l = largeur - 2 * m, h = hauteur - 2 * m, mise = t.mise, c = mise == Mise.photo ? Teintes.papier : t.ton.phrase;
    Widget phrase((List<String>, double) a, Color c) => TitreGeant(a.$1, taille: a.$2, couleur: c, entete: false);

    final Widget corps;
    if (mise == Mise.blocs) {
      final (un, deux) = deuxTemps(t.texte)!;
      final b = composer(deux, l, hauteur * .46, largeur * .3), hb = hauteurDe(b) + 2 * m;
      corps = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(m),
              child: Align(alignment: Alignment.topLeft, child: phrase(composer(un, l, hauteur - hb - 2 * m, largeur * .3), c)),
            ),
          ),
          Container(color: t.ton.bloc, padding: const EdgeInsets.all(m), child: phrase(b, t.ton.surBloc)),
        ],
      );
    } else {
      final k = Corps.de(t, largeur, h, m, largeur * .36, petit: true);
      corps = Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: m,
            top: m,
            width: l,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (k.geant case final g?) phrase(g, c),
                for (final x in k.vers ?? k.paragraphes ?? const <String>[])
                  Text(
                    x,
                    style: lire(k.lit, couleur: c, vers: k.vers != null),
                  ),
              ],
            ),
          ),
          if (k.mot case final mot?)
            Positioned(
              left: m - k.tailleMot * .02,
              bottom: m + k.tailleMot * .045,
              child: Text(mot.toUpperCase(), softWrap: false, style: geant(k.tailleMot, couleur: c)),
            ),
        ],
      );
    }
    return MediaQuery.withNoTextScaling(
      child: ExcludeSemantics(
        child: Container(
          width: largeur,
          height: hauteur,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: mise == Mise.photo ? Teintes.encre : t.ton.fond, borderRadius: BorderRadius.circular(14)),
          child: Stack(
            children: [
              if (mise == Mise.photo) ...[
                Positioned.fill(child: Photo.de(t.photo!)),
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xB3181010), Color(0x4D181010)]),
                    ),
                  ),
                ),
              ],
              if (mise == Mise.portrait) Positioned(left: 0, right: 0, bottom: 0, height: hauteur * .52, child: Tirage(gens[t.de]!.photo!, t.ton.encres)),
              Positioned.fill(child: corps),
            ],
          ),
        ),
      ),
    );
  }
}

/// Un portrait en deux encres.
class Tirage extends StatelessWidget {
  const Tirage(this.cadre, this.encres, {super.key});

  final Cadre cadre;
  final (Color, Color) encres;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: ColorFiltered(
      colorFilter: ColorFilter.mode(encres.$2, BlendMode.lighten),
      child: Photo.de(cadre, teinte: encres.$1),
    ),
  );
}
