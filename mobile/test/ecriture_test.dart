import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_quill/flutter_quill.dart' show ChangeSource, QuillEditor;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sozo/ecrans/ecriture/ecran_ecriture.dart';
import 'package:sozo/ecrans/ecriture/moteur.dart';
import 'package:sozo/ecrans/plume/carte.dart';
import 'package:sozo/ecrans/profil/panneaux.dart';
import 'package:sozo/noyau/etat.dart';

import 'outils.dart';

/// Une œuvre à soi, de deux chapitres.
Map<String, dynamic> aMoi({Map<String, dynamic>? enEcriture, int curseur = 0, String ouvert = 'k1'}) => {
  'exemples': false,
  'neuves': ['c1'],
  'fiches': {
    'c1': {
      'fiche': {'titre': 'Le puits', 'genre': 'Récit'},
      'le': DateTime(2026, 12, 29).millisecondsSinceEpoch,
    },
  },
  'manuscrits': {
    'c1': {
      'chapitres': [
        {'id': 'k1', 'titre': 'La corde', 'mots': 5, 'debut': 'Le puits était à sec.', 'curseur': curseur},
        {'id': 'k2', 'titre': '', 'mots': 2, 'debut': 'Puis rien.', 'curseur': 0},
      ],
      'ouvert': ouvert,
      'le': DateTime(2026, 12, 29).millisecondsSinceEpoch,
    },
  },
  'enEcriture': ?enEcriture,
};
final textesAMoi = {'c1/k1': MoteurTexte.deTexte('Le puits était à sec.'), 'c1/k2': MoteurTexte.deTexte('Puis rien.')};

extension Ecriture2 on WidgetTester {
  Future<MemoireEssai> plume({Map<String, dynamic> oeuvres = const {}, Map<String, String> textes = const {}, DateTime Function()? horloge}) async {
    final m = await ouvrir(garde: {...naomi, 'jour': '2026-12-30', 'oeuvres': oeuvres}, calme: true, textes: textes, horloge: horloge);
    await attendre(2600);
    if (find.byType(EcranEcriture).evaluate().isEmpty) {
      await tap(bouton('Plume, écrire'));
      await attendre(300);
    }
    return m;
  }

  Future<void> touche(String nom) async {
    await tap(bouton(nom).hitTestable().first);
    await attendre(500);
  }

  QuillEditor get _editeur => widget<QuillEditor>(find.byType(QuillEditor));
  String get texte => _editeur.controller.document.toPlainText();
  int get curseur => _editeur.controller.selection.extentOffset;
  bool get foyer => _editeur.focusNode.hasFocus;
  void auDebut() => _editeur.controller.updateSelection(const TextSelection.collapsed(offset: 0), ChangeSource.local);

  /// Écrit comme le clavier du téléphone : il envoie tout le texte, avec la lettre en plus.
  Future<void> ecrire(String t, {int ms = 40}) async {
    for (final c in t.characters) {
      final de = curseur, v = texte;
      testTextInput.updateEditingValue(
        TextEditingValue(
          text: v.replaceRange(de, de, c),
          selection: TextSelection.collapsed(offset: de + c.length),
        ),
      );
      await pump(Duration(milliseconds: ms));
    }
  }

  Future<void> entrer() async {
    await tap(find.byType(CarteOeuvre).first);
    await attendre(600);
  }
}

Map<String, dynamic> oeuvres(MemoireEssai m) => (jsonDecode(jsonEncode(m.garde)) as Map<String, dynamic>)['oeuvres'] as Map<String, dynamic>;
Map<String, dynamic> manuscrit(MemoireEssai m, String id) => (oeuvres(m)['manuscrits'] as Map<String, dynamic>)[id] as Map<String, dynamic>;
List<Map<String, dynamic>> chapitres(MemoireEssai m, [String id = 'c1']) => (manuscrit(m, id)['chapitres'] as List<dynamic>).cast();

void main() {
  setUpAll(polices);

  testWidgets('« Commencer à écrire » mène à la page, et les premiers mots sont gardés', (t) async {
    final s = t.ensureSemantics(), m = await t.plume();
    await t.touche('Nouvelle œuvre');
    await t.enterText(find.byType(EditableText), 'Le puits');
    await t.touche('Commencer à écrire');
    await t.attendre(500);
    expect(find.byType(EcranEcriture), findsOneWidget);
    expect(find.textContaining('La première phrase a le droit d’être mauvaise.'), findsOneWidget);
    expect((t.foyer, t.testTextInput.isVisible), (true, true), reason: 'le clavier est prêt');
    await t.ecrire('Le puits était à sec');
    expect(find.textContaining('La première phrase'), findsNothing);
    expect(dit('…'), findsOneWidget);
    await t.attendre(700);
    expect(dit('Sur ce téléphone'), findsOneWidget);
    final id = (oeuvres(m)['neuves'] as List<dynamic>).first as String;
    expect(m.textes['$id/k1'], MoteurTexte.deTexte('Le puits était à sec'));
    expect((chapitres(m, id).single['mots'], chapitres(m, id).single['curseur']), (5, 20));
    expect((oeuvres(m)['enEcriture'] as Map)['id'], id);
    await t.touche('Retour');
    expect(find.byType(EcranEcriture), findsNothing);
    expect(oeuvres(m)['enEcriture'], null);
    final c = t.widget<CarteOeuvre>(find.byType(CarteOeuvre).first).oeuvre;
    expect((c.titre, c.statut.nom, c.mots), ('Le puits', 'En cours', 5));
    s.dispose();
  });

  testWidgets('Sans pause, le texte part quand même toutes les trois secondes', (t) async {
    final s = t.ensureSemantics(), m = await t.plume(oeuvres: aMoi(), textes: textesAMoi);
    await t.entrer();
    await t.runAsync(() async {});
    await t.tap(find.byType(QuillEditor));
    await t.attendre(100);
    // L'horloge de ces pauses est la vraie : on tape vraiment pendant trois secondes et demie.
    final fin = DateTime.now().add(const Duration(milliseconds: 3500));
    while (DateTime.now().isBefore(fin)) {
      await t.ecrire('a', ms: 50);
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    }
    expect(m.ecritures, greaterThan(0));
    await t.attendre(700);
    s.dispose();
  });

  testWidgets('L’écran s’éteint : tout part tout de suite', (t) async {
    final s = t.ensureSemantics(), m = await t.plume(oeuvres: aMoi(), textes: textesAMoi);
    await t.entrer();
    await t.tap(find.byType(QuillEditor));
    await t.pump();
    await t.ecrire('Oh ');
    expect(m.ecritures, 0);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.pump();
    expect(texteDe(m, 'c1/k1'), contains('Oh '));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.attendre(700);
    s.dispose();
  });

  testWidgets('L’application a été fermée pendant qu’on écrivait : on revient au même endroit', (t) async {
    final s = t.ensureSemantics();
    final quand = DateTime(2026, 12, 30, 8).millisecondsSinceEpoch;
    await t.plume(
      oeuvres: aMoi(enEcriture: {'id': 'c1', 'le': quand}, curseur: 8),
      textes: textesAMoi,
    );
    await t.attendre(400);
    expect(find.byType(EcranEcriture), findsOneWidget);
    expect((t.texte, t.curseur, t.foyer), ('Le puits était à sec.\n', 8, false));
    s.dispose();
  });

  testWidgets('Le lendemain, c’est l’accueil qui s’ouvre', (t) async {
    final s = t.ensureSemantics();
    final quand = DateTime(2026, 12, 29, 8).millisecondsSinceEpoch;
    await t.plume(
      oeuvres: aMoi(enEcriture: {'id': 'c1', 'le': quand}),
      textes: textesAMoi,
    );
    expect(find.byType(EcranEcriture), findsNothing);
    s.dispose();
  });

  testWidgets('Le téléphone est plein : on le dit, et on ne sort pas en perdant le texte', (t) async {
    final s = t.ensureSemantics(), m = await t.plume(oeuvres: aMoi(), textes: textesAMoi);
    await t.entrer();
    await t.tap(find.byType(QuillEditor));
    await t.pump();
    m.plein = true;
    await t.ecrire('Oh ');
    await t.attendre(700);
    expect(dit('Pas enregistré'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.attendre(500);
    expect(find.byType(EcranEcriture), findsOneWidget);
    expect(bouton('Copier le texte'), findsOneWidget);
    m.plein = false;
    await t.touche('Réessayer');
    await t.attendre(300);
    expect(find.byType(EcranEcriture), findsNothing);
    expect(texteDe(m, 'c1/k1'), contains('Oh '));
    s.dispose();
  });

  testWidgets('Un chapitre qui ne se lit pas n’est jamais écrasé', (t) async {
    final s = t.ensureSemantics(), m = await t.plume(oeuvres: aMoi(), textes: {...textesAMoi, 'c1/k1': '[{"insert":"cou'});
    await t.entrer();
    expect(find.byType(QuillEditor), findsNothing);
    expect(bouton('Réessayer'), findsOneWidget);
    await t.touche('Retour');
    expect((m.textes['c1/k1'], m.ecritures), ('[{"insert":"cou', 0));
    s.dispose();
  });

  testWidgets('Annuler, rétablir, et les formes au-dessus du clavier', (t) async {
    final s = t.ensureSemantics();
    await t.plume(oeuvres: aMoi(), textes: textesAMoi);
    await t.entrer();
    expect(bouton('Gras'), findsNothing, reason: 'la barre vient avec le clavier');
    await t.tap(find.byType(QuillEditor));
    t.clavier(300);
    await t.attendre(300);
    final avant = t.texte;
    await t.ecrire('Oh ');
    await t.touche('Annuler');
    expect(t.texte, avant);
    await t.touche('Rétablir');
    expect(t.texte, contains('Oh '));
    await t.touche('Sous-titre');
    expect(jsonEncode(t.widget<QuillEditor>(find.byType(QuillEditor)).controller.document.toDelta().toJson()), contains('"header":2'));
    expect(t.getSemantics(bouton('Sous-titre').first).flagsCollection.isSelected.toString(), contains('rue'));
    for (final f in ['Gras', 'Italique', 'Souligné', 'Citation', 'Liste']) {
      await t.touche(f);
    }
    expect(t.takeException(), null);
    await t.attendre(700);
    s.dispose();
  });

  testWidgets('Les outils prennent la place du clavier, et le clavier la leur', (t) async {
    final s = t.ensureSemantics(), m = await t.plume(oeuvres: aMoi(), textes: textesAMoi);
    await t.entrer();
    await t.tap(find.byType(QuillEditor));
    t.clavier(300);
    await t.attendre(300);
    final y = t.getRect(bouton('Gras')).top;
    await t.touche('Autres outils');
    t.clavier(0);
    await t.attendre(400);
    expect((t.getRect(bouton('Gras')).top, t.foyer), (y, true), reason: 'rien ne bouge');
    for (final f in ['Barré', 'Numéros', 'Centre', 'Justifié', 'Droite', 'Gauche', 'Sans style', 'Séparation']) {
      await t.touche(f);
      expect(bouton('Sans style'), findsOneWidget, reason: '$f laisse les outils ouverts');
    }
    await t.touche('Le clavier');
    t.clavier(300);
    await t.attendre(400);
    expect(bouton('Sans style'), findsNothing);
    expect(t.getRect(bouton('Gras')).top, y);
    await t.touche('Autres outils');
    await t.binding.handlePopRoute();
    await t.attendre(300);
    expect((bouton('Sans style').evaluate().length, find.byType(EcranEcriture).evaluate().length), (0, 1), reason: 'le retour ferme d’abord les outils');
    await t.attendre(700);
    expect(m.textes['c1/k1'], contains('separation'));
    s.dispose();
  });

  testWidgets('Choisir un mot ouvre un menu dans nos caractères', (t) async {
    final s = t.ensureSemantics();
    await t.plume(oeuvres: aMoi(), textes: textesAMoi);
    await t.entrer();
    await t.longPressAt(t.getTopLeft(find.byType(QuillEditor)) + const Offset(70, 72));
    await t.attendre(400);
    await photo(t, '360-ecr-menu');
    final c = find.text('Copier');
    expect(c, findsOneWidget);
    expect(t.widget<Text>(c).style!.fontFamily, 'Archivo');
    await photo(t, '360-ecr-menu');
    await t.tap(find.text('Couper'));
    await t.attendre(700);
    expect(t.texte, isNot(contains('puits')));
    s.dispose();
  });

  testWidgets('Un lien : posé, refusé s’il est faux, puis enlevé', (t) async {
    final s = t.ensureSemantics();
    await t.plume(oeuvres: aMoi(), textes: textesAMoi);
    await t.entrer();
    await t.tap(find.byType(QuillEditor));
    t.clavier(300);
    await t.attendre(300);
    await t.touche('Autres outils');
    t.clavier(0);
    await t.attendre(300);
    await t.touche('Lien');
    await t.enterText(find.byType(EditableText).first, 'javascript:alert(1)');
    await t.touche('Poser le lien');
    expect(dit('Une adresse comme exemple.org'), findsOneWidget);
    await t.enterText(find.byType(EditableText).first, 'exemple.org');
    await t.enterText(find.byType(EditableText).last, 'ici');
    await t.touche('Poser le lien');
    expect(t.texte, contains('ici'));
    final json = jsonEncode(t.widget<QuillEditor>(find.byType(QuillEditor)).controller.document.toDelta().toJson());
    expect(json, contains('"link":"https://exemple.org"'));
    await t.attendre(700);
    s.dispose();
  });

  testWidgets('Terminer ferme le clavier, puis la page', (t) async {
    final s = t.ensureSemantics();
    await t.plume(oeuvres: aMoi(), textes: textesAMoi);
    await t.entrer();
    await t.tap(find.byType(QuillEditor));
    t.clavier(300);
    await t.attendre(300);
    await t.touche('Terminer');
    expect((t.foyer, find.byType(EcranEcriture).evaluate().length), (false, 1));
    t.clavier(0);
    await t.attendre(300);
    await t.touche('Terminer');
    expect(find.byType(EcranEcriture), findsNothing);
    s.dispose();
  });

  group('Les chapitres', () {
    const liste = 'Le puits, Chapitre 1 sur 2. Voir les chapitres';

    testWidgets('en ouvrir un autre garde le premier, et chacun son retour en arrière', (t) async {
      final s = t.ensureSemantics(), m = await t.plume(oeuvres: aMoi(), textes: textesAMoi);
      await t.entrer();
      await t.tap(find.byType(QuillEditor));
      await t.pump();
      await t.ecrire('Oh ');
      await t.touche(liste);
      expect(texteDe(m, 'c1/k1'), contains('Oh '), reason: 'gardé avant de changer');
      await t.touche('Chapitre 2, Sans titre, 2 mots');
      expect(t.texte, 'Puis rien.\n');
      expect(bouton('Le puits, Chapitre 2 sur 2. Voir les chapitres'), findsOneWidget);
      await t.touche('Le puits, Chapitre 2 sur 2. Voir les chapitres');
      await t.touche('Chapitre 1, La corde, 5 mots');
      await t.touche('Annuler');
      expect(t.texte, 'Le puits était à sec.\n');
      await t.attendre(700);
      s.dispose();
    });

    testWidgets('ajouter, nommer, écrire', (t) async {
      final s = t.ensureSemantics(), m = await t.plume(oeuvres: aMoi(), textes: textesAMoi);
      await t.entrer();
      await t.touche(liste);
      await t.touche('Ajouter un chapitre');
      await t.enterText(find.byType(EditableText), '  Le   retour ');
      await t.touche('Garder ce titre');
      expect(chapitres(m).map((c) => c['titre']), ['La corde', '', 'Le retour']);
      await t.touche('Fermer');
      await t.attendre(600);
      expect((t.texte, t.foyer), ('\n', true));
      await t.ecrire('Un pas.');
      await t.attendre(700);
      expect((texteDe(m, 'c1/k3'), chapitres(m).last['mots']), ('Un pas.\n', 2));
      s.dispose();
    });

    testWidgets('un titre commencé n’est pas perdu si le panneau se ferme', (t) async {
      final s = t.ensureSemantics(), m = await t.plume(oeuvres: aMoi(), textes: textesAMoi);
      await t.entrer();
      await t.touche(liste);
      await t.touche('Renommer, dupliquer ou supprimer La corde');
      await t.enterText(find.byType(EditableText), 'La corde usée');
      await t.binding.handlePopRoute();
      await t.attendre(500);
      expect(chapitres(m).first['titre'], 'La corde usée');
      s.dispose();
    });

    testWidgets('dupliquer, supprimer, annuler, remettre', (t) async {
      final s = t.ensureSemantics(), m = await t.plume(oeuvres: aMoi(), textes: textesAMoi);
      await t.entrer();
      await t.touche(liste);
      await t.touche('Renommer, dupliquer ou supprimer La corde');
      await t.touche('Dupliquer');
      expect(chapitres(m).map((c) => (c['id'], c['titre'])), [('k1', 'La corde'), ('k3', 'La corde (copie)'), ('k2', '')]);
      expect(m.textes['c1/k3'], m.textes['c1/k1']);
      await t.touche('Renommer, dupliquer ou supprimer La corde');
      await t.touche('Supprimer');
      expect((chapitres(m).length, manuscrit(m, 'c1')['ouvert']), (2, 'k3'));
      await t.tap(bouton('Annuler').last);
      await t.attendre(300);
      expect((chapitres(m).first['id'], manuscrit(m, 'c1')['ouvert'], manuscrit(m, 'c1')['retires']), ('k1', 'k1', null));
      await t.touche('Renommer, dupliquer ou supprimer La corde (copie)');
      await t.touche('Supprimer');
      await t.attendre(5200);
      await t.touche('Chapitres retirés, 1');
      await t.touche('Remettre La corde (copie)');
      expect(chapitres(m).last['id'], 'k3');
      expect(m.textes.containsKey('c1/k3'), true, reason: 'le texte n’est jamais parti');
      s.dispose();
    });

    testWidgets('il en reste toujours un', (t) async {
      final s = t.ensureSemantics(), m = await t.plume(oeuvres: aMoi(), textes: textesAMoi);
      await t.entrer();
      await t.touche(liste);
      await t.touche('Renommer, dupliquer ou supprimer Sans titre');
      await t.touche('Supprimer');
      await t.touche('Renommer, dupliquer ou supprimer La corde');
      await t.touche('Supprimer');
      expect(dit('Il en faut au moins un.'), findsWidgets);
      expect(chapitres(m).length, 1);
      await t.attendre(5200);
      s.dispose();
    });

    testWidgets('se déplacent avec la poignée', (t) async {
      final s = t.ensureSemantics(),
          m = await t.plume(
            oeuvres: aMoi(ouvert: 'k2'),
            textes: textesAMoi,
          );
      await t.entrer();
      await t.touche('Le puits, Chapitre 2 sur 2. Voir les chapitres');
      final g = await t.startGesture(t.getCenter(bouton('Renommer, dupliquer ou supprimer La corde')) + const Offset(44, 0));
      for (var i = 0; i < 10; i++) {
        await g.moveBy(const Offset(0, 9));
        await t.pump(const Duration(milliseconds: 40));
      }
      await g.up();
      await t.attendre(600);
      expect((chapitres(m).map((c) => c['id']).join(' '), manuscrit(m, 'c1')['ouvert']), ('k2 k1', 'k2'));
      s.dispose();
    });
  });

  testWidgets('Un exemple prête son début ; ses autres chapitres disent qu’ils sont vides', (t) async {
    final s = t.ensureSemantics(), m = await t.plume();
    await t.tap(find.byType(CarteOeuvre).first);
    await t.attendre(600);
    expect(t.texte, startsWith('Personne n’avait touché à la lampe'));
    await t.touche('Retour');
    expect(((oeuvres(m)['manuscrits'] as Map<String, dynamic>)['lampes'] as Map?)?['le'] ?? 0, 0, reason: 'regarder n’est pas écrire');
    expect(t.widget<CarteOeuvre>(find.byType(CarteOeuvre).first).oeuvre.mots, 48210);
    await t.entrer();
    await t.touche('La maison aux lampes, Chapitre 3 sur 12. Voir les chapitres');
    await t.touche('Chapitre 2, Le trousseau de clés, 4\u202F310 mots');
    expect(find.textContaining('Un chapitre d’exemple, sans texte.'), findsOneWidget);
    expect(t.foyer, false);
    s.dispose();
  });

  testWidgets('Mes données contiennent tout ce qui est écrit, et effacer le compte efface les textes', (t) async {
    final s = t.ensureSemantics(), m = await t.plume(oeuvres: aMoi(), textes: textesAMoi);
    final etat = ProviderScope.containerOf(t.element(find.byType(CarteOeuvre).first));
    final tout = await etat.read(etatProvider.notifier).tousLesTextes();
    final d = jsonDecode(mesDonnees(etat.read(etatProvider), tout)) as Map<String, dynamic>;
    expect(((d['oeuvres'] as List<dynamic>).first as Map)['chapitres'], [
      {'titre': 'La corde', 'texte': 'Le puits était à sec.\n'},
      {'titre': '', 'texte': 'Puis rien.\n'},
    ]);
    etat.read(etatProvider.notifier).toutEffacer();
    await t.attendre(600);
    expect((m.textes.isEmpty, m.garde.containsKey('oeuvres') && (oeuvres(m)['neuves'] as List<dynamic>? ?? []).isNotEmpty), (true, false));
    s.dispose();
  });

  testWidgets('Dupliquer une œuvre copie ses textes, et la recherche lit tout', (t) async {
    final s = t.ensureSemantics();
    final long = MoteurTexte.deTexte('${'La nuit tombe. ' * 60}Une chouette appelle.');
    final m = await t.plume(oeuvres: aMoi(), textes: {...textesAMoi, 'c1/k2': long});
    await t.longPress(find.byType(CarteOeuvre).first);
    await t.attendre(500);
    await t.touche('Dupliquer');
    final copie = (oeuvres(m)['neuves'] as List<dynamic>).first as String;
    expect(copie, isNot('c1'));
    expect((m.textes['$copie/k1'], m.textes['$copie/k2']), (m.textes['c1/k1'], long));
    await t.touche('Chercher dans mes œuvres');
    await t.enterText(find.byType(EditableText), 'chouette');
    await t.attendre(300);
    await t.tap(find.bySemanticsLabel(RegExp('^Le puits, chapitre 2.*chouette')).first);
    await t.attendre(700);
    expect(t.texte, contains('chouette'));
    await t.attendre(5200);
    s.dispose();
  });
}

String texteDe(MemoireEssai m, String clef) => [for (final o in jsonDecode(m.textes[clef]!) as List<dynamic>) (o as Map)['insert']].whereType<String>().join();
