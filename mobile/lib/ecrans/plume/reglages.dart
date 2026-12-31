import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../donnees/fiche.dart';
import '../../noyau/etat.dart';
import '../../noyau/style/champ.dart';
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/couverture.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/icones.dart';
import '../../noyau/style/textes.dart';

/// Un champ à remplir, dans un panneau.
Future<void> ouvrirChamp(
  BuildContext context, {
  required String titre,
  required String dit,
  required String valeur,
  required int signes,
  required ValueChanged<String> garder,
  bool long = false,
  bool nom = false,
}) => ouvrirBas(
  context,
  titre: ([titre], 46),
  dessous: 22,
  enfant: _Champ(dit: dit, valeur: valeur, signes: signes, garder: garder, long: long, nom: nom),
);

class _Champ extends StatefulWidget {
  const _Champ({required this.dit, required this.valeur, required this.signes, required this.garder, required this.long, required this.nom});

  final String dit, valeur;
  final int signes;
  final ValueChanged<String> garder;
  final bool long;

  /// Un nom de personne : une majuscule à chaque mot.
  final bool nom;

  @override
  State<_Champ> createState() => _ChampState();
}

class _ChampState extends State<_Champ> {
  late final _texte = TextEditingController(text: widget.valeur);

  @override
  void dispose() {
    _texte.dispose();
    super.dispose();
  }

  void _garder() {
    Navigator.of(context).pop();
    widget.garder(propre(_texte.text));
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ChampCadre(dit: widget.dit, texte: _texte, signes: widget.signes, long: widget.long, nom: widget.nom, ouvert: true, fini: _garder),
      SizedBox(height: MediaQuery.viewInsetsOf(context).bottom > 0 ? 12 : 24),
      GrandBouton('Garder', hauteur: 58, quand: _garder),
    ],
  );
}

/// Une chose parmi quelques-unes. La toucher suffit.
Future<void> ouvrirChoix(
  BuildContext context, {
  required String titre,
  required List<String> liste,
  required String choisi,
  required ValueChanged<String> poser,
}) => ouvrirBas(
  context,
  titre: ([titre], 46),
  enfant: Builder(
    builder: (context) => SizedBox(
      width: double.infinity,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final x in liste)
            Appui(
              nom: x,
              choisi: x == choisi,
              quand: () {
                Navigator.of(context).pop();
                poser(x);
              },
              child: Container(
                constraints: const BoxConstraints(minHeight: 46),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: x == choisi ? Teintes.violet : Teintes.blanc,
                  borderRadius: BorderRadius.circular(23),
                  border: Border.all(color: x == choisi ? Teintes.violet : Teintes.encre, width: contour),
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(x, style: archivo(15, poids: 700, couleur: x == choisi ? const Color(0xFFFFFFFF) : Teintes.encre, hauteur: 1.2)),
                ),
              ),
            ),
        ],
      ),
    ),
  ),
);

/// La couverture, en grand et en petit : elle se choisit d'abord en petit, comme les lecteurs la verront.
Future<void> ouvrirCouverture(
  BuildContext context, {
  required ValueListenable<Fiche> fiche,
  required DessinCouverture Function(Fiche) dessin,
  required ValueChanged<Fiche> poser,
}) => ouvrirBas(
  context,
  titre: (const ['Couverture'], 46),
  large: true,
  enfant: _Couverture(fiche: fiche, dessin: dessin, poser: poser),
);

class _Couverture extends ConsumerStatefulWidget {
  const _Couverture({required this.fiche, required this.dessin, required this.poser});

  final ValueListenable<Fiche> fiche;
  final DessinCouverture Function(Fiche) dessin;
  final ValueChanged<Fiche> poser;

  @override
  ConsumerState<_Couverture> createState() => _CouvertureState();
}

class _CouvertureState extends ConsumerState<_Couverture> {
  bool _illisible = false, _attend = false;

  void _fond(Fond f) {
    if (_illisible) setState(() => _illisible = false);
    widget.poser(widget.fiche.value.avec(fond: f));
  }

  Future<void> _maPhoto() async {
    if (_attend) return;
    _attend = true;
    try {
      final garder = [...ref.read(etatProvider).photosPosees, ?widget.fiche.value.fond?.mienne];
      final nom = await ref.read(memoireProvider).choisirPhoto(garder: garder);
      if (mounted && nom != null) _fond(Fond.mienne(nom));
    } on PlatformException {
      if (mounted) setState(() => _illisible = true);
    } finally {
      _attend = false;
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: widget.fiche,
    builder: (context, f, _) {
      final d = widget.dessin(f);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: marge),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Couverture(d, largeur: 138),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Couverture(d, largeur: 54),
                      const SizedBox(height: 16),
                      Appui(
                        nom: 'Ma photo',
                        quand: _maPhoto,
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 46),
                          padding: const EdgeInsets.only(left: 14, right: 17),
                          decoration: BoxDecoration(
                            color: Teintes.blanc,
                            borderRadius: BorderRadius.circular(23),
                            border: Border.all(color: Teintes.encre, width: contour),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icone('image', taille: 21, couleur: Teintes.encre),
                              const SizedBox(width: 9),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text('Ma photo', maxLines: 1, style: archivo(15, poids: 700, couleur: Teintes.encre, hauteur: 1.2)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(12, 9, 12, 11),
            child: Row(
              children: [
                for (final (c, nom) in photosEquipe) ...[
                  _Vignette(nom, choisie: f.fond?.photo == c.nom, quand: () => _fond(Fond.photo(c.nom)), child: Photo.de(c)),
                  const SizedBox(width: 2),
                ],
                for (final t in Ton.values) ...[
                  _Vignette(
                    t.nom,
                    choisie: f.fond?.ton == t || (t == Ton.tilleul && f.fond == null && d.soleil != null),
                    quand: () => _fond(Fond.ton(t)),
                    child: ColoredBox(color: t.couleur),
                  ),
                  const SizedBox(width: 2),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(marge, 2, marge, 0),
            child: Semantics(
              liveRegion: _illisible,
              child: Text(
                _illisible ? 'Cette image ne s’ouvre pas. Essayez-en une autre.' : 'Une photo à vous, ou libre de droits.',
                style: archivo(14, poids: _illisible ? 650 : 500, couleur: _illisible ? Teintes.violet : Teintes.encre, hauteur: 1.42),
              ),
            ),
          ),
        ],
      );
    },
  );
}

/// Une photo ou une couleur, en petit. Un trait violet sous celle qui est choisie.
class _Vignette extends StatelessWidget {
  const _Vignette(this.nom, {required this.choisie, required this.quand, required this.child});

  final String nom;
  final bool choisie;
  final VoidCallback quand;
  final Widget child;

  @override
  Widget build(BuildContext context) => Appui(
    nom: nom,
    choisi: choisie,
    quand: quand,
    child: SizedBox(
      width: 48,
      height: 58,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedSlide(
            offset: Offset(0, choisie ? -.044 : 0),
            duration: Duration(milliseconds: sobre(context) ? 0 : 200),
            child: Container(
              width: 36,
              height: 46,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(9)),
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: Teintes.encre, width: contour),
              ),
              child: SizedBox.expand(child: child),
            ),
          ),
          if (choisie)
            Positioned(
              left: 12,
              right: 12,
              bottom: 0,
              child: Container(
                height: 5,
                decoration: BoxDecoration(color: Teintes.violet, borderRadius: BorderRadius.circular(3)),
              ),
            ),
        ],
      ),
    ),
  );
}
