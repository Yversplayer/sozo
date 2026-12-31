import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../donnees/exemples.dart';
import '../../donnees/moi.dart';
import '../../donnees/notes.dart';
import '../../donnees/textes.dart';
import '../../noyau/etat.dart';
import '../../noyau/style/champ.dart';
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/couverture.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/marque.dart';
import '../../noyau/style/textes.dart';
import '../entree/lois.dart';
import '../entree/regles.dart';
import 'elements.dart';

/// L'adresse où l'on écrit à SŌZŌ. Donnée à la construction, jamais écrite dans le code public.
const adresseContact = String.fromEnvironment('SOZO_CONTACT');

Widget _note(String t, {double taille = 15, double haut = 16}) => Padding(
  padding: EdgeInsets.only(top: haut),
  child: Align(
    alignment: Alignment.centerLeft,
    child: Text(
      typo(t),
      style: archivo(taille, poids: taille > 16 ? 550 : 500, couleur: Teintes.encre, hauteur: 1.42),
    ),
  ),
);

Widget _intitule(String t, {double haut = 16}) => Padding(
  padding: EdgeInsets.only(top: haut, bottom: 9),
  child: Align(
    alignment: Alignment.centerLeft,
    child: Text(t, style: archivo(14, poids: 700, couleur: Teintes.encre, hauteur: 1.2)),
  ),
);

/// Le nom, la photo, quelques mots.
Future<void> ouvrirMoi(BuildContext context) => ouvrirBas(context, titre: (const ['Moi'], 46), dessous: 22, enfant: const _Moi());

class _Moi extends ConsumerStatefulWidget {
  const _Moi();

  @override
  ConsumerState<_Moi> createState() => _MoiState();
}

class _MoiState extends ConsumerState<_Moi> {
  late final _nom = TextEditingController(text: ref.read(etatProvider).compte?.nom), _bio = TextEditingController(text: ref.read(etatProvider).moi.bio);
  String? _erreur;
  bool _attend = false, _illisible = false;

  @override
  void dispose() {
    _nom.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _photo() async {
    if (_attend) return;
    _attend = true;
    final etat = ref.read(etatProvider.notifier);
    try {
      final nom = await ref.read(memoireProvider).choisirPhoto(garder: ref.read(etatProvider).photosPosees);
      if (nom != null) etat.moi((m) => m.avec(photo: () => nom));
      if (mounted) setState(() => _illisible = false);
    } on PlatformException {
      if (mounted) setState(() => _illisible = true);
    } finally {
      _attend = false;
    }
  }

  void _garder() {
    final e = erreurNom(_nom.text);
    if (e != null) return setState(() => _erreur = e);
    final etat = ref.read(etatProvider.notifier), compte = ref.read(etatProvider).compte!;
    etat
      ..compte(Compte(_nom.text.trim().replaceAll(RegExp(r'\s+'), ' '), compte.email))
      ..moi((m) => m.avec(bio: _bio.text.trim()));
    Navigator.of(context).pop();
    dire('Enregistré.');
  }

  @override
  Widget build(BuildContext context) {
    final e = ref.watch(etatProvider), photo = e.moi.photo != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Portrait(e, taille: 76),
            const SizedBox(width: 4),
            Expanded(
              child: Wrap(
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [Lien(photo ? 'Changer la photo' : 'Ajouter une photo', taille: 15, alignement: Alignment.centerLeft, quand: _photo)],
                  ),
                  if (photo)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Lien(
                          'Retirer',
                          nom: 'Retirer la photo',
                          taille: 15,
                          alignement: Alignment.centerLeft,
                          quand: () => ref.read(etatProvider.notifier).moi((m) => m.avec(photo: () => null)),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
        if (_illisible) _note('Cette image ne s’ouvre pas. Essayez-en une autre.', taille: 14, haut: 10),
        const SizedBox(height: 14),
        ChampCadre(dit: 'Nom ou pseudonyme', texte: _nom, signes: 40, nom: true),
        const SizedBox(height: 9),
        ChampCadre(dit: 'Quelques mots sur vous', texte: _bio, signes: 140, long: true),
        if (_erreur case final x?)
          Padding(
            padding: const EdgeInsets.fromLTRB(3, 9, 3, 0),
            child: Semantics(
              liveRegion: true,
              child: Text(x, style: archivo(14, poids: 650, couleur: Teintes.violet, hauteur: 1.3)),
            ),
          ),
        const SizedBox(height: 16),
        GrandBouton('Enregistrer', hauteur: 58, quand: _garder),
      ],
    );
  }
}

/// Les sujets choisis comptent tout de suite dans l'ordre d'Inspiration.
Future<void> ouvrirCentres(BuildContext context) => ouvrirBas(
  context,
  titre: (const ['Ce qui me touche'], 40),
  enfant: Consumer(
    builder: (context, ref, _) {
      final choisis = ref.watch(etatProvider).liste('sujets');
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final x in sujets)
                Appui(
                  nom: x,
                  choisi: choisis.contains(x),
                  quand: () => ref.read(etatProvider.notifier).basculer('sujets', x),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 46),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: choisis.contains(x) ? Teintes.violet : Teintes.blanc,
                      borderRadius: BorderRadius.circular(23),
                      border: Border.all(color: choisis.contains(x) ? Teintes.violet : Teintes.encre, width: contour),
                    ),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: Text(x, style: archivo(15, poids: 700, couleur: choisis.contains(x) ? const Color(0xFFFFFFFF) : Teintes.encre, hauteur: 1.2)),
                    ),
                  ),
                ),
            ],
          ),
          _note('Inspiration commence par là.'),
        ],
      );
    },
  ),
);

/// Sa page de lecture, montrée pendant qu'on la règle.
Future<void> ouvrirApparence(BuildContext context) => ouvrirBas(
  context,
  titre: (const ['Apparence'], 46),
  enfant: Consumer(
    builder: (context, ref, _) {
      final moi = ref.watch(etatProvider.select((e) => e.moi)), etat = ref.read(etatProvider.notifier);
      final (fond, encre) = couleursPage(moi.page);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedContainer(
            duration: Duration(milliseconds: sobre(context) ? 0 : 200),
            height: 132,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(
              color: fond,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Teintes.encre, width: contour),
            ),
            child: Text(
              typo('Ta parole est une lampe à mes pieds, et une lumière sur mon sentier. Psaume 119.105'),
              textScaler: TextScaler.noScaling,
              overflow: TextOverflow.fade,
              style: literata(moi.taille.points, poids: 450, couleur: encre, hauteur: 1.55, espace: 0),
            ),
          ),
          _intitule('Page de lecture'),
          ChoixEnLigne(
            PageLecture.values,
            choisi: moi.page,
            nom: (p) => p.nom,
            couleurs: couleursPage,
            quand: (p) => etat.moi((m) => m.avec(page: p)),
          ),
          _intitule('Taille du texte'),
          ChoixEnLigne(
            TailleLecture.values,
            choisi: moi.taille,
            nom: (t) => t.nom,
            quand: (t) => etat.moi((m) => m.avec(taille: t)),
          ),
          const SizedBox(height: 18),
          Lignes([LigneInter('Moins de mouvements', moi.calme, premiere: true, () => etat.moi((m) => m.avec(calme: !m.calme)))]),
        ],
      );
    },
  ),
);

/// Qui voit quoi, et les personnes qu'on ne veut plus voir.
Future<void> ouvrirConfidentialite(BuildContext context) => ouvrirBas(
  context,
  titre: (const ['Confidentialité'], 40),
  enfant: Consumer(
    builder: (context, ref, _) {
      final e = ref.watch(etatProvider), etat = ref.read(etatProvider.notifier), caches = e.liste('caches').length;
      final bloques = [
        for (final id in e.liste('bloques'))
          if (gens.containsKey(id)) id,
      ];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Lignes([LigneInter('Profil public', !e.moi.prive, premiere: true, () => etat.moi((m) => m.avec(prive: !m.prive)))]),
          if (bloques.isNotEmpty) ...[
            _intitule('Comptes bloqués'),
            Lignes([
              for (final (i, id) in bloques.indexed)
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 6, 14, 6),
                  decoration: BoxDecoration(
                    border: i == 0
                        ? null
                        : const Border(
                            top: BorderSide(color: Teintes.encre, width: contour),
                          ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(gens[id]!.nom, style: archivo(16, poids: 700, couleur: Teintes.encre, hauteur: 1.2)),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Lien('Débloquer', nom: 'Débloquer ${gens[id]!.nom}', alignement: Alignment.center, quand: () => etat.basculer('bloques', id)),
                        ],
                      ),
                    ],
                  ),
                ),
            ]),
          ],
          if (caches > 0) ...[
            _intitule('Textes signalés'),
            Lignes([
              LigneAction(
                'oeil',
                caches == 1 ? 'Revoir le texte signalé' : 'Revoir les $caches textes signalés',
                premiere: true,
                quand: () {
                  for (final id in [...e.liste('caches')]) {
                    etat.basculer('caches', id);
                  }
                },
              ),
            ]),
          ],
          _note('Vos lectures, vos notes et vos favoris ne sont visibles que par vous. Rien n’est encore en ligne\u00A0: tout reste sur ce téléphone.'),
        ],
      );
    },
  ),
);

/// Tout ce que SŌZŌ garde de la personne, dans un fichier lisible. [textes] : ce qu'elle a écrit, par œuvre et par chapitre.
String mesDonnees(Etat e, Map<String, Map<int, String>> textes) => const JsonEncoder.withIndent('  ').convert({
  'compte': {'nom': e.compte?.nom, 'email': e.compte?.email},
  'profil': {
    'mots': e.moi.bio,
    'ce qui me touche': [...e.liste('sujets')],
    'auteurs suivis': [for (final id in e.liste('suivis')) gens[id]?.nom ?? id],
  },
  'textes': [for (final t in e.notes.textes) t.aGarder],
  'oeuvres': [
    for (final o in [...e.oeuvres.visibles, ...e.oeuvres.misesDeCote])
      {
        'titre': o.titre,
        'genre': o.genre,
        'mots': o.mots,
        if (textes[o.id] case final t?)
          'chapitres': [
            for (final (i, (titre, _)) in o.chapitres.indexed) {'titre': titre, 'texte': t[i] ?? ''},
          ],
      },
  ],
  'mots écrits par jour': {for (final j in e.ecriture.jours.keys) j: e.ecriture.motsDu(j)},
  'livres favoris': [for (final id in e.favoris) livres[id]?.titre ?? id],
  for (final (nom, liste) in const [('textes aimés', 'aimes'), ('textes gardés', 'gardes')]) nom: [for (final id in e.liste(liste)) texteDe(id).corps],
});

Future<void> ouvrirSecurite(BuildContext dessous) => ouvrirBas(
  dessous,
  titre: (const ['Sécurité'], 46),
  dessous: 12,
  enfant: Consumer(
    builder: (context, ref, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BoutonSimple(
          'Télécharger mes données',
          hauteur: 54,
          quand: () async {
            final memoire = ref.read(memoireProvider), e = ref.read(etatProvider), lus = ref.read(etatProvider.notifier).tousLesTextes();
            Navigator.of(context).pop();
            final texte = mesDonnees(e, await lus);
            try {
              if (await memoire.garderFichier('mes-donnees-sozo.json', texte)) dire('Vos données sont rangées dans votre téléphone.');
            } on PlatformException {
              dire('Le fichier n’a pas pu être rangé.');
            }
          },
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lien(
              'Supprimer mon compte',
              couleur: Teintes.violet,
              taille: 14.5,
              retrait: 0,
              alignement: Alignment.center,
              quand: () {
                Navigator.of(context).pop();
                _supprimer(dessous);
              },
            ),
          ],
        ),
      ],
    ),
  ),
);

Future<void> _supprimer(BuildContext context) => ouvrirBas(
  context,
  titre: (const ['Supprimer'], 46),
  enfant: Consumer(
    builder: (context, ref, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _note('Votre compte, vos œuvres, vos textes et vos notes disparaissent de ce téléphone. On ne peut pas revenir en arrière.', haut: 0),
        const SizedBox(height: 18),
        GrandBouton(
          'Tout supprimer',
          hauteur: 58,
          quand: () {
            Navigator.of(context).pop();
            ref.read(etatProvider.notifier).toutEffacer();
          },
        ),
        const SizedBox(height: 9),
        BoutonSimple('Garder mon compte', hauteur: 54, quand: () => Navigator.of(context).pop()),
      ],
    ),
  ),
);

/// Les quatre règles de la maquette, acceptées avant la première publication.
const charte = [
  'Vos mots, ou ceux d’un auteur que vous citez.',
  'Le respect de chacun, même de qui croit autrement.',
  'Ni violence, ni publicité, ni appel à l’argent.',
  'Rien de privé sur quelqu’un.',
];

const _credits = [
  'Photos : libres de droits, CC0.',
  'Portraits d’auteurs anciens : domaine public.',
  'Bible : Louis Segond, 1910.',
  'Lettres : Archivo et Literata, licence libre.',
];

Future<void> _regles(BuildContext context, String titre, double taille, List<String> l) => ouvrirBas(
  context,
  titre: ([titre], taille),
  enfant: Lignes([
    for (final (i, x) in l.indexed)
      Container(
        constraints: const BoxConstraints(minHeight: 58),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          border: i == 0
              ? null
              : const Border(
                  top: BorderSide(color: Teintes.encre, width: contour),
                ),
        ),
        child: Text(typo(x), style: archivo(15.5, poids: 650, couleur: Teintes.encre, hauteur: 1.32)),
      ),
  ]),
);

Future<void> ouvrirAide(BuildContext dessous, VoidCallback revoirIntro) => ouvrirBas(
  dessous,
  titre: (const ['Aide'], 46),
  enfant: Consumer(
    builder: (context, ref, _) {
      void puis(VoidCallback f) {
        Navigator.of(context).pop();
        f();
      }

      return Lignes([
        if (adresseContact.isNotEmpty)
          LigneAction(
            'courriel',
            'Nous écrire',
            premiere: true,
            quand: () async {
              final memoire = ref.read(memoireProvider);
              Navigator.of(context).pop();
              if (!await memoire.ecrireA(adresseContact)) dire('Aucune application de courrier sur ce téléphone.');
            },
          ),
        LigneAction('livre', 'Conditions d’utilisation', premiere: adresseContact.isEmpty, quand: () => puis(() => ouvrirLoi(dessous, 'cgu'))),
        LigneAction('cadenas', 'Politique de confidentialité', quand: () => puis(() => ouvrirLoi(dessous, 'confidentialite'))),
        LigneAction('coeur', 'La charte', quand: () => puis(() => _regles(dessous, 'La charte', 62, charte))),
        LigneAction('info', 'Crédits', quand: () => puis(() => _regles(dessous, 'Crédits', 46, _credits))),
        LigneAction('oeil', 'Revoir l’introduction', quand: () => puis(revoirIntro)),
      ]);
    },
  ),
);

/// Les deux statuts : la plume violette, et la dorée qui viendra.
Future<void> ouvrirStatut(BuildContext context, {required bool or}) => ouvrirBas(
  context,
  titre: ([or ? 'Plume d’or' : 'Plume'], 58),
  enfant: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Container(
        height: 150,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: or ? Teintes.encre : Teintes.lilas, borderRadius: BorderRadius.circular(22)),
        child: Plume(230, couchee: true, doree: or),
      ),
      _note(
        or
            ? 'Une distinction de SŌZŌ. La plume dorée suivra votre nom. Ce qu’elle ouvre sera annoncé ici.'
            : 'Vous écrivez vos textes et vos livres. La plume violette suit votre nom.',
        taille: 17,
      ),
    ],
  ),
);

/// Les personnes qu'on suit, puis celles qu'on peut suivre. Rien ne bouge pendant qu'on touche.
Future<void> ouvrirSuivis(BuildContext context, Etat e) {
  final suivis = [
    for (final id in e.liste('suivis').toList().reversed)
      if (gens.containsKey(id)) id,
  ];
  final autres = [
    for (final MapEntry(:key, :value) in gens.entries)
      if (value.plume != Rang.aucun && !suivis.contains(key) && !e.liste('bloques').contains(key)) key,
  ];
  return ouvrirBas(
    context,
    titre: ([suivis.isEmpty ? 'Qui suivre' : 'Vous suivez'], 46),
    enfant: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, id) in suivis.indexed) _Personne(id, premiere: i == 0),
        if (suivis.isNotEmpty && autres.isNotEmpty) _intitule('À découvrir', haut: 22),
        for (final (i, id) in autres.indexed) _Personne(id, premiere: i == 0),
      ],
    ),
  );
}

class _Personne extends ConsumerWidget {
  const _Personne(this.id, {required this.premiere});

  final String id;
  final bool premiere;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = gens[id]!, suivi = ref.watch(etatProvider.select((e) => e.liste('suivis').contains(id)));
    final n = livres.values.where((l) => l.auteur == p.nom).length, t = publications.where((x) => x.de == id).length;
    return Container(
      constraints: const BoxConstraints(minHeight: 78),
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: premiere
          ? null
          : const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0x59181010))),
            ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 58,
              height: 58,
              child: p.photo == null
                  ? ColoredBox(
                      color: Teintes.lilas,
                      child: Center(
                        child: ExcludeSemantics(
                          child: Text(
                            p.nom.characters.first,
                            textScaler: TextScaler.noScaling,
                            style: geant(40, couleur: Teintes.encre),
                          ),
                        ),
                      ),
                    )
                  : Photo.de(p.photo!),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.nom, style: archivo(17, poids: 700, couleur: Teintes.encre, hauteur: 1.2)),
                const SizedBox(height: 3),
                Text(n > 0 ? '$n livre${n > 1 ? 's' : ''}' : '$t texte${t > 1 ? 's' : ''}', style: archivo(13.5, couleur: Teintes.gris, hauteur: 1.3)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Appui(
            nom: suivi ? 'Suivi : ${p.nom}' : 'Suivre ${p.nom}',
            choisi: suivi,
            quand: () => ref.read(etatProvider.notifier).basculer('suivis', id),
            child: Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: suivi ? null : Teintes.lilas,
                borderRadius: BorderRadius.circular(23),
                border: Border.all(color: Teintes.encre, width: contour),
              ),
              child: Text(
                suivi ? 'Suivi' : 'Suivre',
                textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
                style: archivo(14, poids: 700, couleur: Teintes.encre, hauteur: 1.2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
