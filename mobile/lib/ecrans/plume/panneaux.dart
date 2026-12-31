import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../donnees/oeuvres.dart';
import '../../noyau/etat.dart';
import '../../noyau/recherche.dart';
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/couverture.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/icones.dart';
import '../../noyau/style/textes.dart';
import '../accueil/ecran_accueil.dart' show bientot;
import '../ecriture/ecran_ecriture.dart';
import 'carte.dart';
import 'fiche.dart';

/// Le panneau d'une œuvre. Rien ne s'y perd : ce qui part se remet d'un toucher.
Future<void> ouvrirMenu(BuildContext context, WidgetRef ref, Oeuvre o, DateTime maintenant) {
  final etat = ref.read(etatProvider.notifier), paru = o.statut == Statut.publiee;
  void puis(VoidCallback f) {
    Navigator.of(context).pop();
    f();
  }

  void ranger(Place p) => puis(() {
    etat.oeuvres((m) => m.ranger(o.id, p));
    dire('${p.nom}.', annuler: () => etat.oeuvres((m) => m.remettre(o.id)));
  });

  return ouvrirBas(
    context,
    tete: Row(
      children: [
        Couverture(o.dessin, largeur: 64),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  o.titre,
                  textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: literata(22, couleur: Teintes.encre),
                ),
              ),
              const SizedBox(height: 8),
              LigneStatut(o.statut, quandDe(o.depuis(maintenant), maintenant)),
            ],
          ),
        ),
      ],
    ),
    enfant: Lignes([
      LigneAction(
        'livre',
        'Ouvrir',
        note: o.mots > 0 ? 'Au chapitre ${o.ouvert + 1}, là où vous étiez' : null,
        premiere: true,
        quand: () => puis(() => unawaited(ouvrirEcriture(context, o.id))),
      ),
      LigneAction(
        'crayon',
        'Modifier',
        note: 'Titre, genre, couverture',
        quand: () => puis(() => unawaited(ouvrirFiche(context, oeuvre: o))),
      ),
      if (paru)
        LigneAction('oeil', 'Voir la page', note: 'Comme les lecteurs', quand: () => puis(() => bientot('La page du livre')))
      else
        LigneAction('fleche', 'Publier', quand: () => puis(() => bientot('Publier'))),
      LigneAction(
        'copier',
        'Dupliquer',
        quand: () => puis(() {
          unawaited(etat.dupliquer(o).then((bien) => dire(bien ? 'La copie est en haut de la liste.' : 'La copie n’a pas pu se faire. Rien n’a changé.')));
        }),
      ),
      if (paru)
        LigneAction(
          'archive',
          'Retirer',
          note: 'Ceux qui l’ont le gardent',
          quand: () => puis(() {
            etat.oeuvres((m) => m.retirer(o.id));
            dire('Retirée. Ceux qui l’ont la gardent.', annuler: () => etat.oeuvres((m) => m.republier(o.id)));
          }),
        )
      else ...[
        LigneAction('archive', 'Archiver', quand: () => ranger(Place.archive)),
        LigneAction('corbeille', 'Supprimer', note: 'Va dans la corbeille', couleur: Teintes.violet, quand: () => ranger(Place.corbeille)),
      ],
    ]),
  );
}

void montrerExemples(EtatNotifier etat, bool montrer) {
  etat.oeuvres((m) => m.avec(exemples: montrer));
  dire(montrer ? 'Les exemples sont revenus.' : 'Exemples retirés.', annuler: montrer ? null : () => etat.oeuvres((m) => m.avec(exemples: true)));
}

/// Les trois points : l'ordre de la liste, ce qui est rangé, et importer.
Future<void> ouvrirTri(BuildContext context) => ouvrirBas(
  context,
  titre: (const ['Trier'], 46),
  enfant: Consumer(
    builder: (dedans, ref, _) {
      final m = ref.watch(etatProvider).oeuvres, etat = ref.read(etatProvider.notifier), cote = m.misesDeCote.length;
      void puis(VoidCallback f) {
        Navigator.of(dedans).pop();
        f();
      }

      return Column(
        children: [
          Lignes([
            for (final (i, t) in Tri.values.indexed)
              LigneAction(
                null,
                t.nom,
                premiere: i == 0,
                choisi: t == m.tri,
                fin: t == m.tri ? 'coche' : null,
                quand: () => puis(() => etat.oeuvres((m) => m.avec(tri: t))),
              ),
            if (cote > 0)
              LigneAction(null, 'Archives et corbeille', valeur: '$cote', fin: 'chevron', quand: () => puis(() => unawaited(ouvrirRangees(context)))),
            if (!m.exemples) LigneAction(null, 'Remettre les exemples', quand: () => puis(() => montrerExemples(etat, true))),
          ]),
          const SizedBox(height: 12),
          BoutonSimple('Importer un texte', icone: 'entrer_', hauteur: 54, quand: () => puis(() => bientot('Importer un texte'))),
        ],
      );
    },
  ),
);

/// Ce qui est archivé ou jeté n'est jamais perdu.
Future<void> ouvrirRangees(BuildContext context) => ouvrirBas(
  context,
  titre: (const ['Rangées'], 46),
  enfant: Consumer(
    builder: (context, ref, _) {
      final m = ref.watch(etatProvider).oeuvres, cote = m.misesDeCote;
      return Lignes([
        for (final (i, o) in cote.indexed)
          Container(
            padding: const EdgeInsets.fromLTRB(14, 9, 16, 9),
            decoration: BoxDecoration(
              border: i == 0
                  ? null
                  : const Border(
                      top: BorderSide(color: Teintes.encre, width: contour),
                    ),
            ),
            child: Row(
              children: [
                Couverture(o.dessin, largeur: 36, rayon: const BorderRadius.all(Radius.circular(5))),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(o.titre, style: literata(15, poids: 500, couleur: Teintes.encre, hauteur: 1.34)),
                      Text(m.rangees[o.id]!.nom, style: archivo(13, couleur: Teintes.gris, hauteur: 1.3)),
                    ],
                  ),
                ),
                Appui(
                  nom: 'Remettre ${o.titre}',
                  quand: () {
                    if (cote.length == 1) Navigator.of(context).pop();
                    ref.read(etatProvider.notifier).oeuvres((m) => m.remettre(o.id));
                    dire('Elle est revenue.');
                  },
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsets.only(left: 12),
                    alignment: Alignment.center,
                    child: Text(
                      'Remettre',
                      style: archivo(14, poids: 700, couleur: Teintes.encre, trait: TextDecoration.underline),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ]);
    },
  ),
);

/// La loupe : un mot dans ses titres, ses chapitres, ou ce qu'on a écrit.
Future<void> ouvrirRecherche(BuildContext context) => ouvrirBas(context, titre: (const ['Chercher'], 46), dessous: 14, enfant: _Recherche(context));

class _Recherche extends ConsumerStatefulWidget {
  const _Recherche(this.dessous);

  /// La page sous le panneau : c'est elle qui ouvre ce qu'on a trouvé.
  final BuildContext dessous;

  @override
  ConsumerState<_Recherche> createState() => _RechercheState();
}

class _RechercheState extends ConsumerState<_Recherche> {
  final _mot = TextEditingController();
  Timer? _attente;
  String _cherche = '';
  Map<String, Map<int, String>> _textes = const {};

  @override
  void initState() {
    super.initState();
    unawaited(_lireTextes());
  }

  /// Tout ce qui est écrit, pour chercher dans les chapitres entiers.
  Future<void> _lireTextes() async {
    final t = await ref.read(etatProvider.notifier).tousLesTextes();
    if (mounted) setState(() => _textes = t);
  }

  @override
  void dispose() {
    _attente?.cancel();
    _mot.dispose();
    super.dispose();
  }

  void _tape(String t) {
    _attente?.cancel();
    _attente = Timer(const Duration(milliseconds: 120), () => setState(() => _cherche = t));
  }

  @override
  Widget build(BuildContext context) {
    final trouves = chercher(ref.watch(etatProvider).oeuvres.visibles, _cherche, _textes), h = MediaQuery.sizeOf(context).height;
    final reste = h * .88 - 200 - max(MediaQuery.viewInsetsOf(context).bottom, MediaQuery.viewPaddingOf(context).bottom);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.only(left: 18, right: 6),
          decoration: BoxDecoration(
            color: Teintes.blanc,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Teintes.encre, width: contour),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  contextMenuBuilder: menuChamp,
                  controller: _mot,
                  autofocus: true,
                  onChanged: _tape,
                  textInputAction: TextInputAction.search,
                  cursorColor: Teintes.violet,
                  style: archivo(16, poids: 600, couleur: Teintes.encre),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Un titre, un mot',
                    hintStyle: archivo(16, poids: 550, couleur: Teintes.gris),
                  ),
                ),
              ),
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Teintes.violet),
                child: const Icone('loupe', taille: 21, trait: 2.3, couleur: Color(0xFFFFFFFF)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: reste.clamp(90.0, 300.0),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              if (trouves.isEmpty && plier(_cherche.trim()).$1.length > 1)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: TitreGeant(['Rien trouvé.'], taille: 36, couleur: Teintes.encre),
                ),
              for (final (i, t) in trouves.take(40).indexed)
                Appui(
                  nom: '${t.ou} : ${t.texte.avant}${t.texte.mot}${t.texte.apres}',
                  enfonce: 1,
                  quand: () {
                    Navigator.of(context).pop();
                    unawaited(ouvrirEcriture(widget.dessous, t.oeuvre.id, rang: t.rang));
                  },
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(0, 13, 0, 14),
                    decoration: BoxDecoration(
                      border: i == 0 ? null : const Border(top: BorderSide(color: Color(0x59181010))),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.ou, style: archivo(15, poids: 750, couleur: Teintes.violet, hauteur: 1.2)),
                        const SizedBox(height: 5),
                        _Surligne(t.texte),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Le mot trouvé, sur un fond lilas arrondi, même s'il passe à la ligne.
class _Surligne extends StatelessWidget {
  const _Surligne(this.e);

  final Extrait e;

  @override
  Widget build(BuildContext context) {
    final s = literata(17, poids: 450, couleur: Teintes.encre, hauteur: 1.42, espace: 0);
    final texte = TextSpan(
      style: s,
      children: [
        TextSpan(text: e.avant),
        TextSpan(
          text: e.mot,
          style: literata(17, poids: 650, couleur: Teintes.encre, hauteur: 1.42, espace: 0),
        ),
        TextSpan(text: e.apres),
      ],
    );
    return CustomPaint(painter: _FondMot(texte, e.avant.length, e.avant.length + e.mot.length, MediaQuery.textScalerOf(context)), child: Text.rich(texte));
  }
}

class _FondMot extends CustomPainter {
  const _FondMot(this.texte, this.de, this.a, this.echelle);

  final TextSpan texte;
  final int de, a;
  final TextScaler echelle;

  @override
  void paint(Canvas c, Size s) {
    final p = TextPainter(text: texte, textDirection: TextDirection.ltr, textScaler: echelle)..layout(maxWidth: s.width);
    for (final b in p.getBoxesForSelection(TextSelection(baseOffset: de, extentOffset: a))) {
      c.drawRRect(RRect.fromRectAndRadius(b.toRect().inflate(1.5), const Radius.circular(4)), Paint()..color = Teintes.lilas);
    }
    p.dispose();
  }

  @override
  bool shouldRepaint(_FondMot o) => o.texte != texte || o.echelle != echelle;
}
