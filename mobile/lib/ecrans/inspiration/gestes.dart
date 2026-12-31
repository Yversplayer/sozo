import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../donnees/exemples.dart';
import '../../donnees/textes.dart';
import '../../noyau/etat.dart';
import '../../noyau/style/affiche.dart';
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/icones.dart';
import '../../noyau/style/textes.dart';
import '../notes/ecrire.dart';
import 'affiche.dart';

/// Ce que chaque toucher fait, le même partout où une affiche est montrée.
void faire(BuildContext context, WidgetRef ref, Geste g, TexteCourt p) {
  final etat = ref.read(etatProvider.notifier);
  switch (g) {
    case Geste.aimer:
      etat.basculer('aimes', p.id);
    case Geste.garder:
      if (etat.basculer('gardes', p.id) && etat.premiereFois('garde')) dire('Gardé. Vous le retrouverez dans Notes.');
    case Geste.partager:
      ouvrirPartage(context, p);
    case Geste.histoire:
      _histoire(context, p);
    case Geste.auteur:
      dire('La page de l’auteur : à une prochaine étape.');
    case Geste.livre:
      dire('La page du livre : à une prochaine étape.');
    case Geste.ecrire:
      ouvrirEcrire(context);
  }
}

/// Le texte, puis d'où il vient. Un exemple reste un exemple, même copié.
String enTexte(TexteCourt p) {
  final qui = nomDe(p), livre = p.livre == null ? null : livres[p.livre]!;
  final source = livre != null
      ? '${livre.auteur}, ${livre.titre}'
      : p.source == null || p.de == 'sozo'
      ? qui
      : '$qui, ${p.source}';
  final corps = p.chapeau == null ? '« ${p.corps} »' : '${p.chapeau}\n\n${p.corps}';
  return '$corps\n$source${p.exemple ? ' (exemple)' : ''}';
}

Future<void> ouvrirPartage(BuildContext context, TexteCourt p) =>
    ouvrirBas(context, titre: (const ['Partager'], 46), dessous: 10, enfant: _Partage(p, context));

/// L'image est l'affiche elle-même, au format d'un statut.
class _Partage extends ConsumerStatefulWidget {
  const _Partage(this.p, this.dessous);

  final TexteCourt p;

  /// L'écran d'où l'on vient : « Signaler » ouvre son panneau dessus.
  final BuildContext dessous;

  @override
  ConsumerState<_Partage> createState() => _PartageState();
}

class _PartageState extends ConsumerState<_Partage> {
  final _affiche = GlobalKey();
  bool _occupe = false;

  /// Si la photo n'est pas encore là, on l'attend : jamais une image à moitié faite.
  Future<Uint8List> _image() async {
    if (photoDe(widget.p) case final photo?) {
      await precacheImage(photo.image, context);
      await WidgetsBinding.instance.endOfFrame;
    }
    final i = await (_affiche.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 3);
    final o = await i.toByteData(format: ui.ImageByteFormat.png);
    i.dispose();
    return o!.buffer.asUint8List();
  }

  Future<void> _envoyer(String k) async {
    if (_occupe) return;
    _occupe = true;
    final tel = ref.read(memoireProvider), t = enTexte(widget.p), nav = Navigator.of(context);
    try {
      switch (k) {
        case 'lien':
          nav.pop();
          dire('Les liens marcheront quand SŌZŌ sera en ligne.');
        case 'texte':
          await Clipboard.setData(ClipboardData(text: t));
          nav.pop();
          dire('Texte copié.');
        case 'whatsapp':
          nav.pop();
          if (!await tel.partager(t, whatsapp: true)) dire('WhatsApp n’est pas sur ce téléphone.');
        case 'image':
          final i = await _image();
          if (mounted) nav.pop();
          dire(await tel.garderImage(i) ? 'Image enregistrée dans vos photos.' : 'Enregistrement impossible ici. Essayez Applications.');
        case 'autres':
          final i = await _image();
          if (mounted) nav.pop();
          if (!await tel.partager(t, image: i)) dire('Le partage n’a pas pu s’ouvrir.');
      }
    } finally {
      _occupe = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p,
        l = 166 + (MediaQuery.sizeOf(context).width - 360) * .9,
        h = l * 640 / 360,
        compte = p.qui == null && p.de != 'sozo' && gens[p.de]!.qui == null;
    Widget petit(String t, VoidCallback quand) => Appui(
      nom: t,
      quand: quand,
      child: Container(
        height: 48,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Text(
          t,
          textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15),
          style: archivo(14, poids: 650, couleur: Teintes.gris, trait: TextDecoration.underline),
        ),
      ),
    );
    return Column(
      children: [
        Row(
          children: [
            Semantics(
              image: true,
              label: 'L’image à partager',
              excludeSemantics: true,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: l,
                  height: h,
                  child: FittedBox(
                    child: RepaintBoundary(
                      key: _affiche,
                      child: Affiche(p, mesures: Mesures.image),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: h,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Teintes.blanc,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Teintes.encre, width: contour),
                ),
                child: Column(
                  children: [
                    for (final (i, (icone, nom, k)) in const [
                      ('bulle', 'WhatsApp', 'whatsapp'),
                      ('lien', 'Copier le lien', 'lien'),
                      ('image', 'Image', 'image'),
                      ('export', 'Applications', 'autres'),
                    ].indexed)
                      Expanded(
                        child: Appui(
                          nom: nom,
                          enfonce: 1,
                          quand: () => _envoyer(k),
                          child: Container(
                            padding: const EdgeInsets.only(left: 12, right: 6),
                            decoration: i == 0
                                ? null
                                : const BoxDecoration(
                                    border: Border(
                                      top: BorderSide(color: Teintes.encre, width: contour),
                                    ),
                                  ),
                            child: Row(
                              children: [
                                Icone(icone, taille: 23, couleur: Teintes.encre),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      nom,
                                      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.05),
                                      style: archivo(14.5, poids: 700, couleur: Teintes.encre),
                                    ),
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
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            petit('Copier le texte', () => _envoyer('texte')),
            petit('Signaler', () {
              Navigator.of(context).pop();
              _signaler(widget.dessous, ref.read(etatProvider.notifier), p);
            }),
            if (compte)
              petit('Bloquer', () {
                final etat = ref.read(etatProvider.notifier);
                Navigator.of(context).pop();
                etat.basculer('bloques', p.de);
                dire('Compte bloqué.', annuler: () => etat.basculer('bloques', p.de));
              }),
          ],
        ),
      ],
    );
  }
}

const _motifs = ['Propos blessants', 'Texte copié sans accord', 'Phrase mal attribuée', 'Publicité', 'Autre raison'];

/// Le motif partira au serveur quand l'application y sera reliée. Le texte, lui, s'en va tout de suite.
Future<void> _signaler(BuildContext dessous, EtatNotifier etat, TexteCourt p) => ouvrirBas(
  dessous,
  titre: (const ['Signaler'], 46),
  enfant: Builder(
    builder: (context) => Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Teintes.blanc,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Teintes.encre, width: contour),
      ),
      child: Column(
        children: [
          for (final (i, motif) in _motifs.indexed)
            LigneAction(
              null,
              motif,
              premiere: i == 0,
              fin: 'chevron',
              quand: () {
                Navigator.of(context).pop();
                etat.basculer('caches', p.id);
                dire('Ce texte ne vous sera plus montré.', annuler: () => etat.basculer('caches', p.id));
              },
            ),
        ],
      ),
    ),
  ),
);

Future<void> _histoire(BuildContext context, TexteCourt p) => ouvrirBas(
  context,
  titre: composer(p.texte, MediaQuery.sizeOf(context).width - 98, 130, 40),
  enfant: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (i, x) in p.recit!.indexed)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : 13),
          child: Text(typo(x), style: literata(19, poids: 450, couleur: Teintes.encre, hauteur: 1.5, espace: 0)),
        ),
      const SizedBox(height: 22),
      Row(
        children: [
          Text(p.qui!, style: archivo(15, poids: 700, couleur: Teintes.encre, hauteur: 1)),
          const SizedBox(width: 10),
          if (p.exemple)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                border: Border.all(color: Teintes.encre),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('Exemple', style: archivo(11, poids: 650, couleur: Teintes.encre, hauteur: 1.1)),
            ),
        ],
      ),
    ],
  ),
);
