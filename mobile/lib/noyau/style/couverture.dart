import 'dart:io';
import 'dart:math';

import 'package:flutter/widgets.dart';

import 'couleurs.dart';
import 'textes.dart';

/// Une photo de l'application, avec le point qu'il faut garder au centre (comme sur la maquette, de 0 à 100).
class Photo extends StatelessWidget {
  const Photo(this.nom, {super.key, this.x = 50, this.y = 50, this.ajuste = BoxFit.cover, this.teinte});

  Photo.de(Cadre c, {Key? key, Color? teinte}) : this(c.nom, key: key, x: c.x, y: c.y, teinte: teinte);

  final String nom;
  final double x, y;
  final BoxFit ajuste;

  /// Une couleur sur laquelle la photo est imprimée.
  final Color? teinte;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/$nom.webp',
    fit: ajuste,
    alignment: Alignment(x / 50 - 1, y / 50 - 1),
    color: teinte,
    colorBlendMode: teinte == null ? null : BlendMode.multiply,
    excludeFromSemantics: true,
    gaplessPlayback: true,
  );
}

/// Une photo, et le point à garder au centre.
class Cadre {
  const Cadre(this.nom, {this.x = 50, this.y = 50});

  final String nom;
  final double x, y;

  AssetImage get image => AssetImage('assets/images/$nom.webp');
}

/// Le dossier du téléphone où sont les photos prises pour une couverture. Connu dès l'ouverture.
String dossierCouvertures = '';

/// Le dessin d'une couverture. Les tailles sont en centièmes de sa largeur.
class DessinCouverture {
  const DessinCouverture(
    this.titre,
    this.corps,
    this.photo, {
    this.x = 50,
    this.y = 50,
    this.fond,
    this.haut = 0,
    this.imprimee = false,
    this.voile,
    this.clair = false,
    this.hauteurPhoto,
    this.enBas = false,
    this.fichier,
    this.soleil,
    this.compose = false,
  });

  final List<String> titre;
  final double corps;
  final String? photo;

  /// Une photo de la personne, à la place.
  final String? fichier;
  final double x, y;
  final Color? fond;

  /// Sans photo : un grand rond de cette couleur monte du bas.
  final Color? soleil;

  /// Composée par l'application : le titre doit tenir, quel qu'il soit.

  final bool compose;

  /// Où la photo commence, de 0 à 1.
  final double haut;
  final bool imprimee;

  /// Jusqu'où le voile reste à la moitié, de 0 à 1 : il suit le bas du titre.
  final double? voile;
  final bool clair;
  final double? hauteurPhoto;

  /// Le titre est en bas, sur un voile qui monte.
  final bool enBas;
}

/// Une couverture se compose toute seule : le titre en lignes courtes, aussi grand que possible, sur une couleur ou une photo.
DessinCouverture composerCouverture(String titre, {Color? fond, Color? soleil, bool clair = true, Cadre? photo, String? fichier}) {
  final lignes = <String>[];
  for (final mot in titre.trim().split(RegExp(r'\s+'))) {
    if (lignes.isNotEmpty && lignes.last.length + mot.length < 7) {
      lignes.last += ' $mot';
    } else {
      lignes.add(mot);
    }
  }
  final corps = min(29.0, min(148 / lignes.map((l) => l.length).reduce(max), 100 / lignes.length));
  final bas = 7 + lignes.length * corps * .88 + (lignes.length - 1) * air(lignes) * corps;
  return DessinCouverture(
    lignes,
    corps,
    photo?.nom,
    x: photo?.x ?? 50,
    y: photo?.y ?? 50,
    fichier: fichier,
    fond: fond,
    soleil: soleil,
    clair: clair,
    voile: soleil == null ? min(bas / 150, .9) : null,
    compose: true,
  );
}

class Couverture extends StatelessWidget {
  const Couverture(this.dessin, {super.key, required this.largeur, this.rayon = const BorderRadius.all(Radius.circular(9)), this.sansTitre = false});

  final DessinCouverture dessin;
  final double largeur;
  final BorderRadius rayon;
  final bool sansTitre;

  @override
  Widget build(BuildContext context) {
    final d = dessin,
        l = largeur,
        h = l * 1.5,
        photo = switch (d) {
          DessinCouverture(fichier: final f?) => Image.file(
            File('$dossierCouvertures/$f'),
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
          DessinCouverture(photo: final p?) => Photo(
            p,
            x: d.x,
            y: d.y,
            teinte: d.imprimee ? d.fond : null,
            ajuste: d.hauteurPhoto == null ? BoxFit.cover : BoxFit.fitHeight,
          ),
          _ => null,
        };
    return ExcludeSemantics(
      child: SizedBox(
        width: l,
        height: h,
        child: ClipRRect(
          borderRadius: rayon,
          child: Stack(
            children: [
              Positioned.fill(child: ColoredBox(color: d.fond ?? Teintes.sable)),
              if (photo != null) Positioned(left: 0, right: 0, bottom: 0, top: d.hauteurPhoto == null ? h * d.haut : h * (1 - d.hauteurPhoto!), child: photo),
              if (d.soleil case final s?)
                Positioned(
                  left: -l * .14,
                  right: -l * .14,
                  bottom: -l * .82,
                  height: l * 1.28,
                  child: DecoratedBox(
                    decoration: BoxDecoration(shape: BoxShape.circle, color: s),
                  ),
                ),
              if (d.voile case final v?)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: const [Color(0xA3181010), Color(0x80181010), Color(0x00181010)],
                        stops: [0, v, min(1, v + .32)],
                      ),
                    ),
                  ),
                ),
              if (d.enBas)
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Color(0xA8181010), Color(0x00181010)],
                        stops: [0, .52],
                      ),
                    ),
                  ),
                ),
              if (!sansTitre)
                Positioned(
                  left: l * .07,
                  right: d.compose ? l * .05 : null,
                  top: d.enBas ? null : l * .07,
                  bottom: d.enBas ? l * .06 : null,
                  child: MediaQuery.withNoTextScaling(
                    child: TitreGeant(d.titre, taille: l * d.corps / 100, couleur: d.clair ? Teintes.blanc : Teintes.encre, hauteur: .88, entete: false),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
