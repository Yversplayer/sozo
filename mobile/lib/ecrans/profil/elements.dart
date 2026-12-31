import 'dart:io';

import 'package:flutter/widgets.dart';

import '../../donnees/moi.dart';
import '../../noyau/etat.dart';
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/couverture.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/textes.dart';

/// La photo choisie par la personne, copiée dans le dossier de l'application.
class MaPhoto extends StatelessWidget {
  const MaPhoto(this.nom, {super.key, required this.sinon});

  final String nom;

  /// Ce qu'on montre si le fichier a disparu.
  final Widget sinon;

  @override
  Widget build(BuildContext context) => Image.file(
    File('$dossierCouvertures/$nom'),
    fit: BoxFit.cover,
    alignment: const Alignment(0, -.4),
    gaplessPlayback: true,
    excludeFromSemantics: true,
    errorBuilder: (_, _, _) => sinon,
  );
}

/// Sa photo, ou la première lettre de son nom.
class Portrait extends StatelessWidget {
  const Portrait(this.etat, {super.key, this.taille = 58});

  final Etat etat;
  final double taille;

  @override
  Widget build(BuildContext context) {
    final lettre = Center(
      child: Text(
        (etat.compte?.nom.trim() ?? '').characters.take(1).toString().toUpperCase(),
        textScaler: TextScaler.noScaling,
        style: geant(taille * .69, couleur: const Color(0xFFFFFFFF)),
      ),
    );
    return ExcludeSemantics(
      child: Container(
        width: taille,
        height: taille,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: Teintes.violet, borderRadius: BorderRadius.circular(14)),
        child: switch (etat.moi.photo) {
          final n? => MaPhoto(n, sinon: lettre),
          _ => lettre,
        },
      ),
    );
  }
}

/// Un réglage qu'on allume ou qu'on éteint. Toute la ligne se touche.
class LigneInter extends StatelessWidget {
  const LigneInter(this.texte, this.oui, this.quand, {super.key, this.premiere = false});

  final String texte;
  final bool oui, premiere;
  final VoidCallback quand;

  @override
  Widget build(BuildContext context) {
    final d = Duration(milliseconds: sobre(context) ? 0 : 200);
    return Semantics(
      container: true,
      toggled: oui,
      label: texte,
      excludeSemantics: true,
      onTap: quand,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: quand,
        child: Container(
          constraints: const BoxConstraints(minHeight: 58),
          padding: const EdgeInsets.fromLTRB(16, 8, 14, 8),
          decoration: BoxDecoration(
            border: premiere
                ? null
                : const Border(
                    top: BorderSide(color: Teintes.encre, width: contour),
                  ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(texte, style: archivo(16, poids: 700, couleur: Teintes.encre, hauteur: 1.25)),
              ),
              const SizedBox(width: 12),
              AnimatedContainer(
                duration: d,
                width: 50,
                height: 30,
                padding: const EdgeInsets.all(1.5),
                decoration: BoxDecoration(
                  color: oui ? Teintes.violet : Teintes.sable,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Teintes.encre, width: contour),
                ),
                child: AnimatedAlign(
                  duration: d,
                  curve: Courbes.lumiere,
                  alignment: oui ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    width: 23,
                    height: 23,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Teintes.blanc,
                      border: Border.all(color: Teintes.encre, width: contour),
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

/// Quelques choix côte à côte, un seul à la fois. Chaque case peut avoir sa propre couleur.
class ChoixEnLigne<T> extends StatelessWidget {
  const ChoixEnLigne(this.choix, {super.key, required this.choisi, required this.quand, required this.nom, this.couleurs});

  final List<T> choix;
  final T choisi;
  final ValueChanged<T> quand;
  final String Function(T) nom;

  /// Le fond et l'encre de chaque case. Sans elles, celle qu'on a choisie devient lilas.
  final (Color, Color) Function(T)? couleurs;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.3,
    child: Container(
      height: 50,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: Teintes.blanc, borderRadius: BorderRadius.circular(15)),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Teintes.encre, width: contour),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, x) in choix.indexed)
            Expanded(
              child: Appui(
                nom: nom(x),
                choisi: x == choisi,
                enfonce: 1,
                quand: () => quand(x),
                child: Container(
                  decoration: BoxDecoration(
                    color: couleurs?.call(x).$1 ?? (x == choisi ? Teintes.lilas : null),
                    border: i == 0
                        ? null
                        : const Border(
                            left: BorderSide(color: Teintes.encre, width: contour),
                          ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(nom(x), style: archivo(13.5, poids: 650, couleur: couleurs?.call(x).$2 ?? Teintes.encre, hauteur: 1.2)),
                      ),
                      if (couleurs != null && x == choisi)
                        Positioned(
                          bottom: 6,
                          child: Container(
                            width: 18,
                            height: 4,
                            decoration: BoxDecoration(color: Teintes.orchidee, borderRadius: BorderRadius.circular(2)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Le fond et l'encre d'une page de lecture.
(Color, Color) couleursPage(PageLecture p) => switch (p) {
  PageLecture.papier => (Teintes.page, Teintes.encre),
  PageLecture.blanc => (const Color(0xFFFFFFFF), Teintes.encre),
  PageLecture.brun => (Teintes.brun, const Color(0xFFEADFE0)),
  PageLecture.noir => (Teintes.encre, const Color(0xFFEDE5DA)),
};
