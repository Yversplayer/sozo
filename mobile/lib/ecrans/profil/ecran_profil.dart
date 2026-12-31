import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../donnees/textes.dart';
import '../../noyau/etat.dart';
import '../../noyau/style/affiche.dart' show composer;
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/icones.dart';
import '../../noyau/style/marque.dart';
import '../../noyau/style/textes.dart';
import '../accueil/ecran_accueil.dart' show bientot;
import '../notes/ecran_notes.dart';
import 'elements.dart';
import 'panneaux.dart';

/// Mon profil : la personne, ses vrais chiffres, son statut, ses réglages. Chaque réglage fait ce qu'il dit.
/// Ce qui demande le serveur (adresse, mot de passe, notifications) paraîtra quand l'application y sera reliée.
class EcranProfil extends ConsumerWidget {
  const EcranProfil({super.key, required this.defile, required this.revoirIntro, required this.aller});

  final ScrollController defile;
  final VoidCallback revoirIntro;
  final void Function(int onglet) aller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sur = MediaQuery.viewPaddingOf(context),
        dh = max(0.0, sur.top - 36),
        l = MediaQuery.sizeOf(context).width,
        k = min(1.15, l / 360),
        e = ref.watch(etatProvider),
        nom = e.compte?.nom ?? '';
    final lus = e.notes.termines.length, suivis = e.liste('suivis').where(gens.containsKey).length;
    void notes(Partie p, Rayon r) {
      ref.read(ouNotesProvider.notifier).aller(p, r);
      aller(3);
    }

    final page = composer(nom, l - 2 * marge - 36, 76, 62), touche = e.liste('sujets').length;
    return ColoredBox(
      color: Teintes.papier,
      child: SingleChildScrollView(
        controller: defile,
        physics: const ClampingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                const Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  bottom: 29,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Teintes.violet,
                      borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Tete(dh: dh, k: k, etat: e),
                    const SizedBox(height: 20),
                    _Chiffres([
                      ('$lus', lus > 1 ? 'Livres lus' : 'Livre lu', () => notes(Partie.lectures, Rayon.termines)),
                      ('$suivis', suivis > 1 ? 'Auteurs suivis' : 'Auteur suivi', () => ouvrirSuivis(context, e)),
                      ('0', 'Texte publié', () => notes(Partie.ecrits, Rayon.publies)),
                    ]),
                  ],
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(marge, 10, marge, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Carte(e),
                  const SizedBox(height: 10),
                  Appui(
                    nom: '${e.moi.prive ? 'Votre page, privée' : 'Votre page publique'}, $nom',
                    enfonce: .985,
                    quand: () => bientot('Votre page'),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(18, 13, 15, 19),
                      decoration: BoxDecoration(color: Teintes.tilleul, borderRadius: BorderRadius.circular(26)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text((e.moi.prive ? 'Votre page, privée' : 'Votre page publique').toUpperCase(), style: etiquette())),
                              const Icone('fleche2', taille: 26, trait: 2.3, couleur: Teintes.encre),
                            ],
                          ),
                          const SizedBox(height: 9),
                          TitreGeant(page.$1, taille: page.$2, couleur: Teintes.encre, entete: false),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _Statut('Plume', 'Votre statut', k, or: false)),
                      const SizedBox(width: 10),
                      Expanded(child: _Statut('Plume d’or', 'Bientôt', k, or: true)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Lignes([
                    LigneAction(
                      'coeur',
                      'Ce qui me touche',
                      premiere: true,
                      valeur: touche == 0 ? 'Choisir' : '$touche',
                      fin: 'chevron',
                      quand: () => ouvrirCentres(context),
                    ),
                    LigneAction('soleil', 'Lecture et apparence', fin: 'chevron', quand: () => ouvrirApparence(context)),
                    LigneAction(
                      'oeil',
                      'Confidentialité',
                      valeur: e.moi.prive ? 'Privé' : 'Public',
                      fin: 'chevron',
                      quand: () => ouvrirConfidentialite(context),
                    ),
                    LigneAction('tel', 'Sécurité', fin: 'chevron', quand: () => ouvrirSecurite(context)),
                    LigneAction('info', 'Aide et conditions', fin: 'chevron', quand: () => ouvrirAide(context, revoirIntro)),
                  ]),
                  const SizedBox(height: 12),
                  BoutonSimple('Se déconnecter', hauteur: 54, quand: () => ref.read(etatProvider.notifier).fermer()),
                  const SizedBox(height: 14),
                  Text(
                    'Version d’essai. Tout reste sur ce téléphone.',
                    textAlign: TextAlign.center,
                    style: archivo(13, couleur: Teintes.gris, hauteur: 1.4),
                  ),
                  SizedBox(height: 118 + sur.bottom),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tete extends StatelessWidget {
  const _Tete({required this.dh, required this.k, required this.etat});

  final double dh, k;
  final Etat etat;

  @override
  Widget build(BuildContext context) {
    const blanc = Color(0xFFFFFFFF);
    const plume = Center(
      child: FittedBox(
        child: Padding(padding: EdgeInsets.symmetric(horizontal: 14), child: Plume(150, couchee: true)),
      ),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(marge, 42 + dh, marge, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text((etat.moi.prive ? 'Profil privé' : 'Profil public').toUpperCase(), style: etiquette(couleur: blanc)),
              ),
              Rond(
                'loupe',
                nom: 'Rechercher',
                trait: 2.1,
                fond: const Color(0x2EFFFFFF),
                bord: const Color(0x99FFFFFF),
                couleur: blanc,
                quand: () => bientot('La recherche'),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Transform.translate(
                offset: const Offset(-1, 0),
                child: TitreGeant(const ['Mon'], taille: 79 * k, couleur: blanc, entete: false),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Appui(
                  nom: 'Changer ma photo',
                  quand: () => ouvrirMoi(context),
                  child: Container(
                    height: 60,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(color: Teintes.lilas, borderRadius: BorderRadius.circular(30)),
                    foregroundDecoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: const Color(0x99FFFFFF), width: contour),
                    ),
                    child: switch (etat.moi.photo) {
                      final n? => MaPhoto(n, sinon: plume),
                      _ => plume,
                    },
                  ),
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Transform.translate(
              offset: const Offset(-1, 0),
              child: TitreGeant(const ['Profil'], taille: 79 * k, couleur: blanc, entete: false),
            ),
          ),
        ],
      ),
    );
  }
}

/// Trois vrais chiffres. Chacun ouvre ce qu'il compte.
class _Chiffres extends StatelessWidget {
  const _Chiffres(this.l);

  final List<(String, String, VoidCallback)> l;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.15,
    child: Container(
      height: 58,
      margin: const EdgeInsets.symmetric(horizontal: marge),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: Teintes.blanc, borderRadius: BorderRadius.circular(18)),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Teintes.encre, width: contour),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (n, nom, quand)) in l.indexed)
            Expanded(
              child: Appui(
                nom: '$n $nom',
                quand: quand,
                enfonce: 1,
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: i == 0
                      ? null
                      : const BoxDecoration(
                          border: Border(
                            left: BorderSide(color: Teintes.encre, width: contour),
                          ),
                        ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(n, style: archivo(28, poids: 900, largeur: 62, couleur: Teintes.encre, hauteur: .9)),
                        const SizedBox(height: 3),
                        Text(nom, style: archivo(11.5, poids: 650, couleur: Teintes.encre, hauteur: 1, espace: -.01)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _Carte extends StatelessWidget {
  const _Carte(this.e);

  final Etat e;

  @override
  Widget build(BuildContext context) => Appui(
    nom: 'Modifier mon profil, ${e.compte?.nom}, ${e.compte?.email}',
    enfonce: .985,
    quand: () => ouvrirMoi(context),
    child: Container(
      padding: const EdgeInsets.fromLTRB(9, 9, 15, 9),
      decoration: BoxDecoration(
        color: Teintes.blanc,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Teintes.encre, width: contour),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Portrait(e),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.compte?.nom ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: literata(21, couleur: Teintes.encre),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      e.compte?.email ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: archivo(13.5, couleur: Teintes.gris, hauteur: 1.3),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              const Icone('crayon', taille: 22, trait: 1.9, couleur: Teintes.encre),
            ],
          ),
          if (e.moi.bio.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(5, 11, 0, 5),
              child: Text(typo(e.moi.bio), style: archivo(15, couleur: Teintes.encre, hauteur: 1.42)),
            ),
        ],
      ),
    ),
  );
}

class _Statut extends StatelessWidget {
  const _Statut(this.titre, this.note, this.k, {required this.or});

  final String titre, note;
  final double k;
  final bool or;

  @override
  Widget build(BuildContext context) {
    final encre = or ? Teintes.papier : Teintes.encre;
    return Appui(
      nom: '$titre, $note',
      quand: () => ouvrirStatut(context, or: or),
      child: Container(
        height: 138,
        padding: const EdgeInsets.fromLTRB(11, 11, 11, 13),
        decoration: BoxDecoration(color: or ? Teintes.encre : Teintes.lilas, borderRadius: BorderRadius.circular(24)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 50,
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, color: or ? const Color(0xFF3A302B) : Teintes.blanc),
              child: Plume(46, doree: or),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: TitreGeant([titre], taille: 29 * k, couleur: encre, entete: false),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 4, top: 6),
              child: Text(
                note,
                textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
                style: archivo(13, poids: 600, couleur: encre, hauteur: 1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
