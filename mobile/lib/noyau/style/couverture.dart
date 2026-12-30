import 'package:flutter/widgets.dart';

import 'couleurs.dart';
import 'textes.dart';

/// Une photo de l'application, avec le point qu'il faut garder au centre (comme sur la maquette, de 0 à 100).
class Photo extends StatelessWidget {
  const Photo(this.nom, {super.key, this.x = 50, this.y = 50, this.ajuste = BoxFit.cover, this.teinte});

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

/// Le dessin d'une couverture d'exemple. Les tailles sont en centièmes de sa largeur.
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
  });

  final List<String> titre;
  final double corps;
  final String photo;
  final double x, y;
  final Color? fond;

  /// Où la photo commence, de 0 à 1.
  final double haut;
  final bool imprimee;

  /// Jusqu'où le voile reste à la moitié, de 0 à 1 : il suit le bas du titre.
  final double? voile;
  final bool clair;
  final double? hauteurPhoto;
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
        photo = Photo(d.photo, x: d.x, y: d.y, teinte: d.imprimee ? d.fond : null, ajuste: d.hauteurPhoto == null ? BoxFit.cover : BoxFit.fitHeight);
    return ExcludeSemantics(
      child: SizedBox(
        width: l,
        height: h,
        child: ClipRRect(
          borderRadius: rayon,
          child: Stack(
            children: [
              Positioned.fill(child: ColoredBox(color: d.fond ?? Teintes.sable)),
              Positioned(left: 0, right: 0, bottom: 0, top: d.hauteurPhoto == null ? h * d.haut : h * (1 - d.hauteurPhoto!), child: photo),
              if (d.voile case final v?)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: const [Color(0xA3181010), Color(0x80181010), Color(0x00181010)],
                        stops: [0, v, v + .32],
                      ),
                    ),
                  ),
                ),
              if (!sansTitre)
                Positioned(
                  left: l * .07,
                  top: l * .07,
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
