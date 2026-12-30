import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../noyau/etat.dart';
import '../noyau/style/couleurs.dart';
import '../noyau/style/couverture.dart';
import '../noyau/style/elements.dart';
import '../noyau/style/icones.dart';
import '../noyau/style/marque.dart';
import '../noyau/style/textes.dart';
import 'accueil/ecran_accueil.dart';

const _onglets = [('maison', 'Accueil'), ('citation', 'Inspiration'), ('', 'Plume'), ('note', 'Notes'), ('personne', 'Mon profil')];

/// L'adresse où l'on écrit à SŌZŌ. Donnée à la construction, jamais écrite dans le code public.
const adresseContact = String.fromEnvironment('SOZO_CONTACT');

/// Les cinq menus, et la barre qui flotte au-dessus d'eux. Chaque menu garde sa place.
class Coquille extends ConsumerStatefulWidget {
  const Coquille({super.key, required this.barre, required this.revoirIntro});

  /// La barre attend que la croix se soit ouverte.
  final bool barre;
  final VoidCallback revoirIntro;

  @override
  ConsumerState<Coquille> createState() => CoquilleState();
}

class CoquilleState extends ConsumerState<Coquille> {
  final _defile = ScrollController();
  int _ou = 0;

  @override
  void dispose() {
    _defile.dispose();
    super.dispose();
  }

  void aller(int i) {
    if (i == _ou && i == 0 && _defile.hasClients) {
      sobre(context) ? _defile.jumpTo(0) : _defile.animateTo(0, duration: const Duration(milliseconds: 420), curve: Courbes.douce);
    }
    setState(() => _ou = i);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _ou == 0,
    onPopInvokedWithResult: (fait, _) {
      if (!fait) aller(0);
    },
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: signes(hautClair: _ou == 0 || _ou >= 3, basClair: _ou == 3),
      child: Stack(
        children: [
          Positioned.fill(
            child: IndexedStack(
              index: _ou,
              children: [
                EcranAccueil(defile: _defile, versInspiration: () => aller(1)),
                const _APreparer(titre: ['Inspiration'], tete: Teintes.tilleul, phrase: 'Un texte par écran, trois gestes.'),
                const _APreparer(titre: ['Mes', 'Œuvres'], photo: 'trail-ecriture', tete: Teintes.lilas, phrase: 'Vos livres et vos textes courts.'),
                const _APreparer(titre: ['(Notes)'], tete: Teintes.encre, phrase: 'Ce que vous écrivez, lisez et gardez.', noir: true),
                _Profil(revoirIntro: widget.revoirIntro),
              ],
            ),
          ),
          AnimatedPositioned(
            duration: Duration(milliseconds: sobre(context) ? 0 : 350),
            curve: Courbes.douce,
            left: 0,
            right: 0,
            bottom: widget.barre ? 0 : -160,
            child: BarreOnglets(ou: _ou, aller: aller, fond: _ou == 3 ? Teintes.encre : Teintes.papier),
          ),
        ],
      ),
    ),
  );
}

/// La pastille noire. La lumière violette glisse d'un onglet à l'autre ; le propriétaire y tient.
class BarreOnglets extends StatelessWidget {
  const BarreOnglets({super.key, required this.ou, required this.aller, required this.fond});

  final int ou;
  final void Function(int) aller;
  final Color fond;

  @override
  Widget build(BuildContext context) {
    final bas = MediaQuery.viewPaddingOf(context).bottom, l = MediaQuery.sizeOf(context).width, c = (l - 110) / 4, calme = sobre(context);
    final x = [6 + c / 2, 6 + c * 1.5, 43 + c * 2, 80 + c * 2.5, 80 + c * 3.5][ou];
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: SizedBox(
        height: 104 + bas,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 92 + bas,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [fond.withValues(alpha: 0), fond, fond],
                      stops: const [0, .56, 1],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 14 + bas,
              height: 66,
              child: Container(
                decoration: BoxDecoration(color: ou == 3 ? const Color(0xFF2D2622) : Teintes.encre, borderRadius: BorderRadius.circular(25)),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedPositioned(
                      duration: Duration(milliseconds: calme ? 0 : 420),
                      curve: Courbes.lumiere,
                      left: x - 28,
                      top: 0,
                      width: 56,
                      height: 66,
                      child: AnimatedOpacity(
                        opacity: ou == 2 ? 0 : 1,
                        duration: Duration(milliseconds: calme ? 0 : 200),
                        child: const CustomPaint(painter: _Lumiere()),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final (i, (icone, nom)) in _onglets.indexed)
                            if (i == 2) SizedBox(width: 74, child: _bouton(i, icone, nom, calme)) else Expanded(child: _bouton(i, icone, nom, calme)),
                        ],
                      ),
                    ),
                    // Le disque de la plume dépasse de la barre : il se touche aussi là où il dépasse.
                  ],
                ),
              ),
            ),
            Positioned(
              left: 12 + 6 + 2 * c + 8,
              bottom: 14 + bas + 66 + 21 - 58,
              child: Appui(
                nom: 'Plume, écrire',
                choisi: ou == 2,
                quand: () => aller(2),
                child: AnimatedContainer(
                  duration: Duration(milliseconds: calme ? 0 : 250),
                  width: 58,
                  height: 58,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ou == 2 ? const Color(0xFFFFFFFF) : Teintes.lilas,
                    boxShadow: [BoxShadow(color: ou == 2 ? Teintes.orchidee : fond, spreadRadius: 4)],
                  ),
                  child: const Plume(51),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bouton(int i, String icone, String nom, bool calme) {
    final choisi = i == ou, couleur = choisi ? const Color(0xFFFFFFFF) : Teintes.grisBarre;
    final corps = Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (icone.isNotEmpty)
          AnimatedScale(
            scale: choisi ? 1.06 : 1,
            duration: Duration(milliseconds: calme ? 0 : 300),
            child: Icone(icone, taille: 21, trait: 1.9, couleur: couleur),
          ),
        const SizedBox(height: 6),
        Text(
          nom,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.visible,
          style: archivo(11, poids: choisi ? 750 : 600, couleur: couleur, hauteur: 1, espace: -.01),
        ),
        const SizedBox(height: 10),
      ],
    );
    return i == 2
        ? ExcludeSemantics(
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => aller(i), child: corps),
          )
        : Appui(nom: nom, choisi: choisi, quand: () => aller(i), enfonce: 1, child: corps);
  }
}

class _Lumiere extends CustomPainter {
  const _Lumiere();

  @override
  void paint(Canvas c, Size s) {
    c
      ..drawRRect(
        RRect.fromRectAndCorners(const Rect.fromLTWH(14, 0, 28, 5), bottomLeft: const Radius.circular(4), bottomRight: const Radius.circular(4)),
        Paint()..color = Teintes.orchidee,
      )
      ..drawPath(
        Path()..addPolygon(const [Offset(14, 5), Offset(42, 5), Offset(56, 51), Offset(0, 51)], true),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x75BF70D7), Color(0x00BF70D7)],
          ).createShader(const Rect.fromLTWH(0, 5, 56, 46)),
      );
  }

  @override
  bool shouldRepaint(_Lumiere o) => false;
}

/// Un menu dont l'écran n'est pas encore construit : sa couleur, son titre, et la vérité.
class _APreparer extends StatelessWidget {
  const _APreparer({required this.titre, required this.tete, required this.phrase, this.photo, this.noir = false});

  final List<String> titre;
  final Color tete;
  final String phrase;
  final String? photo;
  final bool noir;

  @override
  Widget build(BuildContext context) {
    final haut = max(36.0, MediaQuery.viewPaddingOf(context).top),
        l = MediaQuery.sizeOf(context).width,
        k = min(1.15, l / 360),
        encre = noir ? Teintes.papier : Teintes.encre;
    return ColoredBox(
      color: noir ? Teintes.encre : Teintes.papier,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(marge, haut + 32, marge, 30),
            decoration: BoxDecoration(
              color: tete,
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (photo != null)
                  Row(
                    children: [
                      TitreGeant([titre.first], taille: 79 * k, couleur: encre),
                      const SizedBox(width: 11),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(30),
                          child: SizedBox(height: 60, child: Photo(photo!, x: 64, y: 66)),
                        ),
                      ),
                    ],
                  ),
                TitreGeant(photo == null ? titre : titre.sublist(1), taille: 79 * k, couleur: encre),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(marge, 26, marge, 130),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(phrase, style: literata(23, couleur: encre, hauteur: 1.24)),
                const SizedBox(height: 10),
                Text('Cet écran arrive à une prochaine étape.', style: archivo(14, couleur: noir ? Teintes.grisBarre : Teintes.gris)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Profil extends ConsumerWidget {
  const _Profil({required this.revoirIntro});

  final VoidCallback revoirIntro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final compte = ref.watch(etatProvider).compte, haut = max(36.0, MediaQuery.viewPaddingOf(context).top);
    const blanc = Color(0xFFFFFFFF);
    return ColoredBox(
      color: Teintes.papier,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(marge, haut + 32, marge, 30),
            decoration: const BoxDecoration(
              color: Teintes.violet,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TitreGeant((compte?.nom ?? 'Mon profil').split(RegExp(r'\s+')).take(3).toList(), taille: 79, couleur: blanc),
                const SizedBox(height: 14),
                Text(compte?.email ?? '', style: archivo(15, poids: 600, couleur: blanc)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(marge, 18, marge, 130),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Teintes.blanc,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Teintes.encre, width: contour),
                  ),
                  child: Column(
                    children: [
                      if (adresseContact.isNotEmpty)
                        LigneAction(
                          'courriel',
                          'Nous écrire',
                          premiere: true,
                          quand: () async {
                            if (!await ref.read(memoireProvider).ecrireA(adresseContact)) dire('Aucune application de courrier sur ce téléphone.');
                          },
                        ),
                      LigneAction('oeil', 'Revoir l’introduction', premiere: adresseContact.isEmpty, quand: revoirIntro),
                      LigneAction('retour', 'Se déconnecter', quand: () => ref.read(etatProvider.notifier).fermer()),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text('Version d’essai. Tout reste sur ce téléphone.', style: archivo(14, couleur: Teintes.gris)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
