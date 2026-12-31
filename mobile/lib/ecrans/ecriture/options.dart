import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../donnees/ecriture.dart';
import '../../donnees/moi.dart';
import '../../donnees/oeuvres.dart';
import '../../noyau/etat.dart';
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/icones.dart';
import '../../noyau/style/textes.dart';
import '../plume/carte.dart' show Trait;
import '../profil/elements.dart' show ChoixEnLigne;

/// Les options de l'éditeur. Chaque tuile montre sa vraie valeur du moment ; ce qui n'est pas encore fait n'y est pas.
/// Se termine quand tout est refermé, le panneau choisi compris.
Future<void> ouvrirOptions(BuildContext dessous, String oeuvre, {required VoidCallback concentrer}) async {
  Future<void>? ensuite;
  await ouvrirBas(
    dessous,
    titre: (const ['Options'], 46),
    enfant: Consumer(
      builder: (context, ref, _) {
        final e = ref.watch(etatProvider), ec = e.ecriture, mots = e.oeuvres.oeuvre(oeuvre)?.mots ?? 0;
        final faits = ec.motsDu(jourDe(ref.read(maintenantProvider)()));
        void puis(Future<void>? Function() f) {
          Navigator.of(context).pop();
          ensuite = f();
        }

        Widget deux(Widget a, Widget b) => IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: a),
              const SizedBox(width: 9),
              Expanded(child: b),
            ],
          ),
        );
        return Column(
          children: [
            deux(
              _Tuile(
                'reglages',
                'Réglages d’écriture',
                '${ec.nuit ? 'Nuit' : 'Claire'}, taille ${ec.taille.nom.toLowerCase()}',
                quand: () => puis(() => _reglages(dessous)),
              ),
              _Tuile(
                'focus',
                'Concentration',
                'Rien que le texte',
                fond: Teintes.encre,
                encre: Teintes.blanc,
                quand: () => puis(() {
                  concentrer();
                  return null;
                }),
              ),
            ),
            const SizedBox(height: 9),
            deux(
              _Tuile(
                'cible',
                'Objectif du jour',
                '${motsDe(faits)} sur ${nombre(ec.but)}',
                fond: Teintes.tilleul,
                coin: SizedBox(width: 74, child: Trait(faits / ec.but)),
                quand: () => puis(() => _objectif(dessous)),
              ),
              _Tuile('stats', 'Statistiques', motsDe(mots), quand: () => puis(() => _statistiques(dessous, oeuvre))),
            ),
          ],
        );
      },
    ),
  );
  await ensuite;
}

class _Tuile extends StatelessWidget {
  const _Tuile(this.icone, this.titre, this.valeur, {required this.quand, this.fond = Teintes.blanc, this.encre = Teintes.encre, this.coin});

  final String icone, titre, valeur;
  final VoidCallback quand;
  final Color fond, encre;
  final Widget? coin;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    // Sur un écran étroit, « Concentration » doit tenir en un seul morceau.
    maxScaleFactor: MediaQuery.sizeOf(context).width < 340 ? 1.05 : 1.25,
    child: Appui(
      nom: '$titre, $valeur',
      quand: quand,
      child: Container(
        constraints: const BoxConstraints(minHeight: 103),
        padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
        decoration: BoxDecoration(
          color: fond,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Teintes.encre, width: contour),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icone(icone, taille: 22, couleur: encre),
                ?coin,
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titre, style: archivo(15, poids: 700, couleur: encre, hauteur: 1.15)),
                  const SizedBox(height: 2),
                  Text(valeur, style: archivo(12.5, couleur: encre, hauteur: 1.25)),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _intitule(String t, {double haut = 16}) => Padding(
  padding: EdgeInsets.only(top: haut, bottom: 9),
  child: MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.4,
    child: Text(t, style: archivo(14, poids: 700, couleur: Teintes.encre, hauteur: 1.2)),
  ),
);

/// La page change derrière le panneau, pendant qu'on choisit.
Future<void> _reglages(BuildContext context) => ouvrirBas(
  context,
  titre: (const ['Écriture'], 46),
  enfant: Consumer(
    builder: (context, ref, _) {
      final ec = ref.watch(etatProvider.select((e) => e.ecriture)), etat = ref.read(etatProvider.notifier);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _intitule('Page', haut: 0),
          ChoixEnLigne(
            const [false, true],
            choisi: ec.nuit,
            nom: (n) => n ? 'Nuit' : 'Claire',
            quand: (n) => etat.ecriture((e) => e.avec(nuit: n)),
          ),
          _intitule('Taille'),
          ChoixEnLigne(
            TailleLecture.values,
            choisi: ec.taille,
            nom: (t) => t.nom,
            quand: (t) => etat.ecriture((e) => e.avec(taille: t)),
          ),
          _intitule('Caractères'),
          ChoixEnLigne(
            const [false, true],
            choisi: ec.nette,
            nom: (n) => n ? 'Nets' : 'Livre',
            quand: (n) => etat.ecriture((e) => e.avec(nette: n)),
          ),
        ],
      );
    },
  ),
);

Future<void> _objectif(BuildContext context) => ouvrirBas(
  context,
  titre: (const ['Objectif du jour'], 40),
  enfant: Consumer(
    builder: (context, ref, _) {
      final ec = ref.watch(etatProvider.select((e) => e.ecriture)), jour = jourDe(ref.read(maintenantProvider)());
      final faits = ec.motsDu(jour), suite = ec.suite(jour);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      nombre(faits),
                      textScaler: TextScaler.noScaling,
                      style: geant(104, couleur: Teintes.encre),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 11),
                    child: Text('${faits > 1 ? 'mots' : 'mot'} de plus aujourd’hui', style: archivo(14, poids: 650, couleur: Teintes.encre, hauteur: 1.2)),
                  ),
                ),
              ],
            ),
          ),
          if (suite > 1)
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
                decoration: BoxDecoration(color: Teintes.tilleul, borderRadius: BorderRadius.circular(16)),
                child: Text('$suite jours de suite', style: archivo(14.5, poids: 700, couleur: Teintes.encre)),
              ),
            ),
          const SizedBox(height: 14),
          Trait(faits / ec.but),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final n in Ecriture.buts)
                Appui(
                  nom: motsDe(n),
                  choisi: n == ec.but,
                  quand: () => ref.read(etatProvider.notifier).ecriture((e) => e.avec(but: n)),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 46),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                    decoration: BoxDecoration(
                      color: n == ec.but ? Teintes.violet : Teintes.blanc,
                      borderRadius: BorderRadius.circular(23),
                      border: Border.all(color: n == ec.but ? Teintes.violet : Teintes.encre, width: contour),
                    ),
                    child: Text(motsDe(n), style: archivo(15, poids: 700, couleur: n == ec.but ? const Color(0xFFFFFFFF) : Teintes.encre)),
                  ),
                ),
            ],
          ),
        ],
      );
    },
  ),
);

Future<void> _statistiques(BuildContext context, String oeuvre) => ouvrirBas(
  context,
  titre: (const ['Statistiques'], 44),
  enfant: Consumer(
    builder: (context, ref, _) {
      final o = ref.watch(etatProvider.select((e) => e.oeuvres.oeuvre(oeuvre))), mots = o?.mots ?? 0, n = o?.chapitres.length ?? 0;
      final pages = pagesDe(mots);
      Widget carre(String nombre, String mot, Color fond, [Color encre = Teintes.encre]) => Expanded(
        child: MergeSemantics(
          child: Container(
            constraints: const BoxConstraints(minHeight: 118),
            padding: const EdgeInsets.fromLTRB(14, 15, 14, 12),
            decoration: BoxDecoration(color: fond, borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    nombre,
                    textScaler: TextScaler.noScaling,
                    style: geant(52, couleur: encre),
                  ),
                ),
                const SizedBox(height: 8),
                Text(mot, style: archivo(13, poids: 650, couleur: encre, hauteur: 1.2)),
              ],
            ),
          ),
        ),
      );
      return MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.5,
        child: Column(
          children: [
            Row(
              children: [
                carre(nombre(mots), mots > 1 ? 'mots' : 'mot', Teintes.lilas),
                const SizedBox(width: 9),
                carre(nombre(pages), pages > 1 ? 'pages' : 'page', Teintes.tilleul),
              ],
            ),
            const SizedBox(height: 9),
            Row(
              children: [
                carre('$n', n > 1 ? 'chapitres' : 'chapitre', Teintes.or),
                const SizedBox(width: 9),
                carre(dureeDe(mots), 'de lecture', Teintes.encre, Teintes.blanc),
              ],
            ),
          ],
        ),
      );
    },
  ),
);
