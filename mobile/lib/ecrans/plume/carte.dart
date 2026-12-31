import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../donnees/oeuvres.dart';
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/couverture.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/icones.dart';
import '../../noyau/style/textes.dart';
import '../ecriture/ecran_ecriture.dart';
import 'panneaux.dart';

/// Une œuvre dans la liste. La dernière touchée est en grand.
class CarteOeuvre extends ConsumerWidget {
  const CarteOeuvre(this.oeuvre, {super.key, required this.maintenant, required this.grande});

  final Oeuvre oeuvre;
  final DateTime maintenant;
  final bool grande;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = oeuvre, l = grande ? 106.0 : 74.0, quand = quandDe(o.depuis(maintenant), maintenant);
    void menu() => ouvrirMenu(context, ref, o, maintenant);
    return Stack(
      children: [
        Appui(
          nom: '${o.titre}, ${o.genre}, ${motsDe(o.mots)}, ${o.statut.nom}, $quand',
          quand: () => ouvrirEcriture(context, o.id),
          maintenu: menu,
          enfonce: .985,
          child: Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: Teintes.blanc,
              borderRadius: BorderRadius.circular(grande ? 24 : 20),
              border: Border.all(color: Teintes.encre, width: contour),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Couverture(o.dessin, largeur: l),
                SizedBox(width: grande ? 14 : 13),
                Expanded(
                  child: Container(
                    constraints: BoxConstraints(minHeight: l * 1.5),
                    padding: const EdgeInsets.only(top: 4, bottom: 3),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(right: grande ? 30 : 32),
                              child: Equilibre(o.titre, literata(grande ? 23 : 19, couleur: Teintes.encre, hauteur: grande ? 1.1 : 1.14)),
                            ),
                            SizedBox(height: grande ? 5 : 4),
                            Text(
                              grande ? o.genre : '${o.genre} · ${motsDe(o.mots)}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: archivo(13.5, couleur: Teintes.gris, hauteur: 1.35),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              LigneStatut(o.statut, quand),
                              if (grande) ...[
                                const SizedBox(height: 11),
                                Text.rich(
                                  TextSpan(
                                    text: motsDe(o.mots),
                                    style: archivo(12.5, poids: 700, couleur: Teintes.encre),
                                    children: [
                                      if (o.objectif > 0)
                                        TextSpan(
                                          text: ' sur ${nombre(o.objectif)}',
                                          style: archivo(12.5, couleur: Teintes.gris),
                                        ),
                                    ],
                                  ),
                                ),
                                if (o.objectif > 0) ...[const SizedBox(height: 6), Trait(o.mots / o.objectif)],
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: 1,
          top: 1,
          child: Appui(
            nom: 'Options de ${o.titre}',
            quand: menu,
            child: const SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: Icone('pointsv', taille: 21, trait: .1, couleur: Teintes.encre, plein: Teintes.encre),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Le statut en couleur, et depuis quand.
class LigneStatut extends StatelessWidget {
  const LigneStatut(this.statut, this.quand, {super.key});

  final Statut statut;
  final String quand;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 5,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Container(
        constraints: const BoxConstraints(minHeight: 23),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(color: statut.fond, borderRadius: BorderRadius.circular(12)),
        child: Text(statut.nom, style: archivo(11.5, poids: 700, couleur: statut == Statut.publiee ? const Color(0xFFFFFFFF) : Teintes.encre, hauteur: 1.3)),
      ),
      Text(quand, style: archivo(12.5, couleur: Teintes.gris, hauteur: 1.35)),
    ],
  );
}

/// Le chemin déjà fait vers le but qu'on s'est donné.
class Trait extends StatelessWidget {
  const Trait(this.part, {super.key});

  final double part;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 7,
        child: ColoredBox(
          color: const Color(0x24181010),
          child: TweenAnimationBuilder(
            tween: Tween(begin: 0.0, end: part.clamp(0.0, 1.0)),
            duration: Duration(milliseconds: sobre(context) ? 0 : 700),
            curve: Courbes.douce,
            builder: (_, v, _) => FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: v,
              child: DecoratedBox(
                decoration: BoxDecoration(color: Teintes.violet, borderRadius: BorderRadius.circular(4)),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Un titre sur deux lignes au plus (plus quand la place manque ou que le texte est agrandi), de longueurs proches :
/// « La maison / aux lampes », pas « La maison aux / lampes ». Un mot n'est jamais coupé.
class Equilibre extends StatelessWidget {
  const Equilibre(this.texte, this.style, {super.key});

  final String texte;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final place = c.maxWidth;
      var echelle = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4);
      TextPainter peintre(String t) => TextPainter(
        text: TextSpan(text: t, style: style),
        textDirection: TextDirection.ltr,
        textScaler: echelle,
      );
      double motLePlusLong() => texte.split(' ').fold(0, (m, mot) {
        final p = peintre(mot)..layout();
        final l = p.width.ceilToDouble() + 1;
        p.dispose();
        return max(m, l);
      });
      var mot = motLePlusLong();
      if (mot > place) {
        echelle = TextScaler.linear(echelle.scale(100) / 100 * (place - 2) / mot);
        mot = motLePlusLong();
      }
      final p = peintre(texte);
      int lignes(double l) => (p..layout(maxWidth: l)).computeLineMetrics().length;
      final n = lignes(place), permis = echelle.scale(1) > 1.1 || place < 150 ? 4 : 2;
      var l = place;
      if (n > 1 && n <= permis) {
        for (var essai = l - 4; essai >= mot && lignes(essai) == n; essai -= 4) {
          l = essai;
        }
      }
      p.dispose();
      return SizedBox(
        width: l,
        child: Text(texte, maxLines: permis, overflow: TextOverflow.ellipsis, textScaler: echelle, style: style),
      );
    },
  );
}
