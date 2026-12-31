import 'dart:convert';
import 'dart:io';

import 'package:flutter_quill/flutter_quill.dart' show QuillEditor;
import 'package:flutter_test/flutter_test.dart';
import 'package:sozo/ecrans/ecriture/collage.dart';
import 'package:sozo/ecrans/plume/carte.dart';

import 'ecriture_test.dart' show aMoi, textesAMoi;
import 'outils.dart';

/// Un chapitre avec toutes les formes.
final _toutes = jsonEncode([
  {'insert': 'Personne n’avait touché à la '},
  {
    'insert': 'lampe',
    'attributes': {'bold': true},
  },
  {'insert': ' depuis l’hiver. Elle brûlait '},
  {
    'insert': 'encore, toute petite',
    'attributes': {'italic': true},
  },
  {'insert': ', au bout du couloir.\nMa grand-mère disait qu’une maison '},
  {
    'insert': 'se souvient',
    'attributes': {'underline': true},
  },
  {'insert': '.\nÀ l’étage'},
  {
    'insert': '\n',
    'attributes': {'header': 2},
  },
  {'insert': 'Heureux ceux qui veillent.'},
  {
    'insert': '\n',
    'attributes': {'blockquote': true},
  },
  {'insert': 'Le sel'},
  {
    'insert': '\n',
    'attributes': {'list': 'bullet'},
  },
  {'insert': 'Le pain, et de quoi tenir jusqu’au matin si la pluie dure'},
  {
    'insert': '\n',
    'attributes': {'list': 'bullet'},
  },
  {
    'insert': {separation: ''},
  },
  {'insert': '\nVoir '},
  {
    'insert': 'la lettre',
    'attributes': {'link': 'https://exemple.org'},
  },
  {'insert': ', puis '},
  {
    'insert': 'ce mot',
    'attributes': {'strike': true},
  },
  {'insert': '.\nEnfin'},
  {
    'insert': '\n',
    'attributes': {'align': 'center'},
  },
  {'insert': 'Frapper'},
  {
    'insert': '\n',
    'attributes': {'list': 'ordered'},
  },
  {'insert': 'Attendre'},
  {
    'insert': '\n',
    'attributes': {'list': 'ordered'},
  },
]);

/// La page d'écriture, sur chaque taille de téléphone. Rien ne doit déborder.
void main() {
  setUpAll(polices);
  final choix = Platform.environment['SOZO_TAILLE'];
  for (final (n, taille, haut, bas, texte) in tailles) {
    if (choix != null && choix != n) continue;
    final clavier = taille.height < 600 ? 230.0 : 300.0 + bas;
    Future<void> ouvrir(WidgetTester t, {Map<String, dynamic> oeuvres = const {}, Map<String, String> textes = const {}}) async {
      await t.ouvrir(
        garde: {...naomi, 'jour': '2026-12-30', 'oeuvres': oeuvres},
        taille: taille,
        haut: haut,
        bas: bas,
        texte: texte,
        calme: true,
        textes: textes,
      );
      await t.attendre(2600);
      await t.tap(bouton('Plume, écrire'));
      await t.attendre(300);
      await t.amener(find.byType(CarteOeuvre).first);
      await t.tap(find.byType(CarteOeuvre).first);
      await t.attendre(600);
    }

    Future<void> touche(WidgetTester t, String nom) async {
      await t.tap(bouton(nom).hitTestable().last);
      await t.attendre(500);
    }

    testWidgets('Écrire, $n', (t) async {
      final s = t.ensureSemantics();
      await ouvrir(t);
      await photo(t, '$n-ecr-lire');
      await t.tapAt(t.getTopLeft(find.byType(QuillEditor)) + const Offset(120, 60));
      t.clavier(clavier);
      await t.attendre(300);
      await photo(t, '$n-ecr-clavier');
      await touche(t, 'Autres outils');
      t.clavier(0);
      await t.attendre(300);
      await photo(t, '$n-ecr-outils');
      await touche(t, 'Lien');
      t.clavier(clavier);
      await t.attendre(400);
      await photo(t, '$n-ecr-lien');
      await t.binding.handlePopRoute();
      t.clavier(0);
      await t.attendre(500);
      await t.tap(find.bySemanticsLabel(RegExp('^La maison aux lampes, Chapitre')).hitTestable());
      await t.attendre(500);
      await photo(t, '$n-ecr-chapitres');
      await touche(t, 'Renommer, dupliquer ou supprimer La lampe du palier');
      t.clavier(clavier);
      await t.attendre(700);
      await photo(t, '$n-ecr-renommer');
      s.dispose();
    });

    testWidgets('Les options et la nuit, $n', (t) async {
      final s = t.ensureSemantics();
      await ouvrir(t, oeuvres: aMoi(), textes: {...textesAMoi, 'c1/k1': _toutes});
      await touche(t, 'Options');
      await photo(t, '$n-opt-options');
      await touche(t, 'Réglages d’écriture, Claire, taille normale');
      await photo(t, '$n-opt-reglages');
      await touche(t, 'Nuit');
      await touche(t, 'Fermer');
      await photo(t, '$n-opt-nuit');
      await t.tapAt(t.getTopLeft(find.byType(QuillEditor)) + const Offset(120, 60));
      t.clavier(clavier);
      await t.attendre(300);
      await photo(t, '$n-opt-nuit-clavier');
      await touche(t, 'Autres outils');
      t.clavier(0);
      await t.attendre(300);
      await photo(t, '$n-opt-nuit-outils');
      await touche(t, 'Options');
      await touche(t, 'Concentration, Rien que le texte');
      await photo(t, '$n-opt-seul');
      await touche(t, 'Quitter la concentration');
      await touche(t, 'Options');
      await touche(t, 'Objectif du jour, 0 mot sur 800');
      await photo(t, '$n-opt-objectif');
      await touche(t, 'Fermer');
      await touche(t, 'Options');
      await t.tap(find.bySemanticsLabel(RegExp('^Statistiques')).hitTestable());
      await t.attendre(500);
      await photo(t, '$n-opt-stats');
      s.dispose();
    });

    testWidgets('Toutes les formes et la page neuve, $n', (t) async {
      final s = t.ensureSemantics();
      await ouvrir(t, oeuvres: aMoi(), textes: {...textesAMoi, 'c1/k1': _toutes});
      await photo(t, '$n-ecr-formes');
      final d = t.widget<QuillEditor>(find.byType(QuillEditor)).scrollController;
      d.jumpTo(d.position.maxScrollExtent);
      await t.pump();
      await photo(t, '$n-ecr-formes-bas');
      await touche(t, 'Le puits, Chapitre 1 sur 2. Voir les chapitres');
      await touche(t, 'Ajouter un chapitre');
      await touche(t, 'Fermer');
      t.clavier(clavier);
      await t.attendre(600);
      await photo(t, '$n-ecr-vide');
      s.dispose();
    });
  }
}
