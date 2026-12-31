import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../noyau/style/couleurs.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/icones.dart';
import '../../noyau/style/textes.dart';
import 'moteur.dart';
import 'page.dart';

/// Ce que montrent les boutons. Il ne change que quand un bouton change, pas à chaque lettre.
typedef Boutons = ({int formes, bool annuler, bool retablir, bool vierge});

extension on Boutons {
  bool a(Forme f) => formes & (1 << f.index) != 0;
}

/// Les formes de tous les jours, juste au-dessus du clavier. Le dernier bouton ouvre les autres.
class BarreOutils extends StatelessWidget {
  const BarreOutils({super.key, required this.page, required this.boutons, required this.outils, required this.former, required this.basculer});

  final PageEcriture page;
  final ValueListenable<Boutons> boutons;
  final bool outils;
  final ValueChanged<Forme> former;
  final VoidCallback basculer;

  @override
  Widget build(BuildContext context) {
    TextStyle s(double taille, double poids, Color c) => archivo(taille, poids: poids, couleur: c, hauteur: 1);
    final signes = <(Forme, String, Widget Function(Color))>[
      (Forme.sousTitre, 'Sous-titre', (c) => Text('T', style: geant(29, couleur: c, hauteur: 1))),
      (Forme.gras, 'Gras', (c) => Text('G', style: s(20, 850, c))),
      (Forme.italique, 'Italique', (c) => Text('I', style: literata(22, couleur: c, hauteur: 1, italique: true))),
      (
        Forme.souligne,
        'Souligné',
        (c) => Container(
          padding: const EdgeInsets.only(bottom: 1),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c, width: 2)),
          ),
          child: Text('S', style: s(20, 600, c)),
        ),
      ),
      (
        Forme.citation,
        'Citation',
        (c) => Padding(
          padding: const EdgeInsets.only(top: 17),
          child: Text('“', style: s(40, 900, c)),
        ),
      ),
      (Forme.puces, 'Liste', (c) => Icone('puces', taille: 23, trait: 2.2, couleur: c)),
    ];
    return MediaQuery.withNoTextScaling(
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 6.5),
        decoration: BoxDecoration(
          color: page.bouton,
          borderRadius: BorderRadius.circular(27),
          border: Border.all(color: page.bord, width: contour),
        ),
        child: ValueListenableBuilder(
          valueListenable: boutons,
          builder: (_, b, _) => Row(
            children: [
              for (final (f, nom, signe) in signes)
                Expanded(
                  child: Appui(
                    nom: nom,
                    choisi: b.a(f),
                    quand: () => former(f),
                    child: Center(
                      child: OverflowBox(
                        maxWidth: 40,
                        maxHeight: 40,
                        child: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: b.a(f) ? Teintes.lilas : null),
                          child: signe(b.a(f) ? Teintes.encre : page.encre),
                        ),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: Appui(
                  nom: outils ? 'Le clavier' : 'Autres outils',
                  quand: basculer,
                  child: Center(
                    child: Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Teintes.violet),
                      child: Icone(outils ? 'clavier_' : 'plus', taille: 21, trait: outils ? 1.9 : 2.6, couleur: const Color(0xFFFFFFFF)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Les autres outils, à la place exacte du clavier.
class PanneauOutils extends StatelessWidget {
  const PanneauOutils({
    super.key,
    required this.page,
    required this.boutons,
    required this.former,
    required this.sansStyle,
    required this.lier,
    required this.separer,
  });

  final PageEcriture page;
  final ValueListenable<Boutons> boutons;
  final ValueChanged<Forme> former;
  final VoidCallback sansStyle, lier, separer;

  @override
  Widget build(BuildContext context) {
    Widget Function(Color) ic(String n, [double t = 22, double e = 2.2]) =>
        (c) => Icone(n, taille: t, trait: e, couleur: c);
    return Container(
      decoration: BoxDecoration(
        color: page.panneau,
        border: Border(
          top: BorderSide(color: page.bord, width: contour),
        ),
      ),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: ValueListenableBuilder(
          valueListenable: boutons,
          builder: (_, b, _) {
            Widget outil(String nom, Widget Function(Color) signe, VoidCallback quand, [Forme? f]) => Expanded(
              child: Appui(
                nom: nom,
                choisi: f == null ? null : b.a(f),
                quand: quand,
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: Duration(milliseconds: sobre(context) ? 0 : 200),
                      width: 62,
                      height: 47,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: f != null && b.a(f) ? Teintes.lilas : page.bouton,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: page.bord, width: contour),
                      ),
                      child: signe(f != null && b.a(f) ? Teintes.encre : page.encre),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      nom,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                      style: archivo(11.5, poids: 650, couleur: page.encre, hauteur: 1.1),
                    ),
                  ],
                ),
              ),
            );
            Widget forme(String nom, Widget Function(Color) signe, Forme f) => outil(nom, signe, () => former(f), f);
            final rangees = [
              [
                forme(
                  'Barré',
                  (c) => Text(
                    'B',
                    style: archivo(20, poids: 800, couleur: c, hauteur: 1, trait: TextDecoration.lineThrough),
                  ),
                  Forme.barre,
                ),
                forme('Numéros', ic('numeros', 23, 1.9), Forme.numeros),
                outil('Sans style', ic('gomme', 23, 1.9), sansStyle),
                outil('Lien', ic('lien', 23, 2), lier),
              ],
              [
                forme('Gauche', ic('aligner'), Forme.gauche),
                forme('Centre', ic('centrer'), Forme.centre),
                forme('Droite', ic('droite'), Forme.droite),
                forme('Justifié', ic('justifier'), Forme.justifie),
              ],
              [outil('Séparation', ic('separe', 23, 2.6), separer), const Spacer(flex: 3)],
            ];
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(marge, 13, marge, 8 + MediaQuery.viewPaddingOf(context).bottom),
              child: Column(
                children: [
                  for (final (i, r) in rangees.indexed) ...[
                    if (i > 0) const SizedBox(height: 11),
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: r),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
