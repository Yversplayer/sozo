import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sozo/donnees/fiche.dart';
import 'package:sozo/donnees/oeuvres.dart';
import 'package:sozo/ecrans/ecriture/ecran_ecriture.dart';
import 'package:sozo/ecrans/plume/carte.dart';
import 'package:sozo/ecrans/plume/fiche.dart';
import 'package:sozo/noyau/style/couverture.dart';

import 'outils.dart';

final _midi = DateTime(2026, 12, 30, 12);

extension on WidgetTester {
  Future<MemoireEssai> plume([Map<String, dynamic> oeuvres = const {}]) async {
    final m = await ouvrir(garde: {...naomi, 'jour': '2026-12-30', 'oeuvres': oeuvres}, calme: true);
    await attendre(2600);
    await tap(bouton('Plume, écrire'));
    await attendre(300);
    return m;
  }

  List<Oeuvre> get cartes => [for (final c in widgetList<CarteOeuvre>(find.byType(CarteOeuvre))) c.oeuvre];

  Future<void> touche(String nom) async {
    await tap(bouton(nom).hitTestable().first);
    await attendre(500);
  }

  Finder get titre => find.descendant(of: find.byType(EcranFiche), matching: find.byType(EditableText));

  List<String> get couverture => widget<Couverture>(find.descendant(of: find.byType(EcranFiche), matching: find.byType(Couverture))).dessin.titre;

  /// Laisse partir la phrase du bas.
  Future<void> finir() => attendre(5300);
}

Map<String, dynamic> _oeuvres(MemoireEssai m) => (jsonDecode(jsonEncode(m.garde)) as Map<String, dynamic>)['oeuvres'] as Map<String, dynamic>;

void main() {
  setUpAll(polices);

  group('la couverture', () {
    test('coupe le titre en lignes courtes', () {
      expect(composerCouverture('Sans titre').titre, ['Sans', 'titre']);
      expect(composerCouverture('Le jour où la mer s’est tue').titre, ['Le jour', 'où la', 'mer', 's’est', 'tue']);
      expect(composerCouverture('Lumière').corps, closeTo(148 / 7, .01));
      expect(composerCouverture('Oui').corps, 29);
    });

    testWidgets('tout titre tient, dans toutes les couleurs', (t) async {
      const titres = [
        'Sans titre',
        'É',
        'Anticonstitutionnellement',
        'Là où l’été s’achève, à l’ombre de l’église près du fleuve bl',
        'a b c d e f g h i j k l m n o p q r s t u v w x y z a b c d',
        'WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW',
      ];
      for (final titre in titres) {
        for (final ton in Ton.values) {
          final d = Fond.ton(ton).dessin(titre);
          await t.pumpWidget(
            Directionality(
              textDirection: TextDirection.ltr,
              child: Center(child: Couverture(d, largeur: 138)),
            ),
          );
          expect(t.takeException(), null);
          expect(d.titre.join(' '), titre, reason: 'aucun mot ne manque');
        }
        final boite = t.getRect(find.byType(Couverture));
        for (final ligne in find.byType(Text).evaluate()) {
          final r = t.getRect(find.byWidget(ligne.widget));
          expect(boite.contains(r.topLeft) && boite.contains(r.bottomRight), true, reason: titre);
        }
      }
    });

    test('« (copie) » n’y est jamais écrit', () {
      expect(const Fiche(titre: 'Demain (copie) (copie)').dessin().titre, ['Demain']);
    });
  });

  group('la fiche', () {
    test('se garde et se relit', () {
      const f = Fiche(
        titre: 'Demain',
        genre: 'Conte',
        sousTitre: 'Un essai',
        description: 'Deux\nlignes',
        categorie: 'Foi',
        langue: 'Lingala',
        plume: 'N. K.',
        fond: Fond.photo('couv-marais'),
      );
      final lue = Fiche.lue(jsonDecode(jsonEncode(f.aGarder)) as Map<String, dynamic>);
      expect(jsonEncode(lue.aGarder), jsonEncode(f.aGarder));
      for (final fond in [const Fond.ton(Ton.prune), const Fond.mienne('c12.jpg')]) {
        expect(Fond.lu(jsonDecode(jsonEncode(fond.aGarder)))!.aGarder, fond.aGarder);
      }
    });

    test('ce qui est abîmé revient au départ', () {
      final f = Fiche.lue({
        'titre': 4,
        'genre': 'Roman',
        'langue': null,
        'fond': {'ton': 'rose'},
      });
      expect(jsonEncode(f.aGarder), jsonEncode(const Fiche().aGarder));
      expect(Fond.lu({'photo': 'inconnue'}), null);
      expect(Fond.lu({'mienne': '../../autre.jpg'}), null, reason: 'jamais hors du dossier des couvertures');
      final m = MesOeuvres.lu({
        'neuves': ['c1', 'c2', 3],
        'fiches': {
          'c1': {
            'fiche': {'titre': 'Une'},
            'le': 5,
          },
          'c2': {'fiche': 'cassée', 'le': 5},
        },
        'brouillon': 7,
      });
      expect(m.neuves, ['c1']);
      expect(m.brouillon.titre, '');
    });
  });

  group('mes œuvres', () {
    const f = Fiche(titre: 'Demain', genre: 'Poésie', plume: 'N. K.', fond: Fond.mienne('c9.jpg'));

    test('créer met en haut, vide la fiche, et retient le nom de plume', () {
      final m = const MesOeuvres(brouillon: f).creer(f, _midi).creer(const Fiche(), _midi);
      expect(m.neuves.toSet().length, 2, reason: 'deux dans la même milliseconde');
      expect([for (final o in m.liste(null, _midi).take(2)) o.titre]..sort(), ['Demain', 'Sans titre']);
      expect(const MesOeuvres().creer(f, _midi).brouillon.plume, 'N. K.');
      expect(m.brouillon.titre, '');
      expect(m.photosPosees, ['c9.jpg']);
    });

    test('copier, modifier et ranger une œuvre créée', () {
      final m = const MesOeuvres().creer(f, _midi), id = m.neuves.single;
      final o = m.visibles.firstWhere((x) => x.id == id);
      final c = m.copier(o, _midi);
      expect(c.neuves.length, 2);
      expect(c.visibles.first.titre, 'Demain (copie)');
      expect(c.visibles.first.fiche.plume, 'N. K.');
      expect(c.visibles.first.dessin.titre, ['Demain']);
      final n = c.modifier(id, f.avec(titre: 'Hier'), _midi.add(const Duration(days: 1)));
      expect(n.liste(null, _midi.add(const Duration(days: 2))).first.titre, 'Hier');
      expect(n.ranger(id, Place.corbeille).misesDeCote.single.titre, 'Hier');
      expect(jsonEncode(MesOeuvres.lu(jsonDecode(jsonEncode(n.aGarder))).aGarder), jsonEncode(n.aGarder));
    });

    test('un exemple modifié garde sa photo, et sa copie aussi', () {
      const base = MesOeuvres();
      final o = base.visibles.firstWhere((x) => x.id == 'aube');
      final genre = base.modifier('aube', o.fiche.avec(genre: 'Conte'), _midi).visibles.firstWhere((x) => x.id == 'aube');
      expect((genre.genre, identical(genre.dessin, o.dessin)), ('Conte', true));
      final m = base.modifier('aube', o.fiche.avec(titre: 'Après l’aube'), _midi), titre = m.visibles.firstWhere((x) => x.id == 'aube');
      expect(titre.dessin.photo, o.dessin.photo);
      expect(titre.dessin.titre, ['Après', 'l’aube']);
      expect(titre.mots, o.mots);
      final copie = m.copier(titre, _midi).visibles.first;
      expect((copie.titre, copie.dessin.photo, copie.mots), ('Après l’aube (copie)', o.dessin.photo, o.mots));
    });
  });

  testWidgets('le titre se dessine sur la couverture, et l’œuvre arrive en haut de la liste', (t) async {
    final s = t.ensureSemantics(), m = await t.plume();
    await t.touche('Brouillons, 3');
    await t.touche('Nouvelle œuvre');
    expect(t.widget<EditableText>(t.titre).focusNode.hasFocus, true, reason: 'le clavier s’ouvre sur le titre');
    expect(t.couverture, ['Sans', 'titre']);
    await t.enterText(t.titre, '  Demain   il fera  jour ');
    await t.pump();
    expect(t.couverture, ['Demain', 'il fera', 'jour']);
    await t.touche('Conte');
    await t.touche('Enregistrer pour plus tard');
    await t.attendre(300);
    expect(find.byType(EcranFiche), findsNothing);
    expect(dit('Gardée sur ce téléphone, en haut de la liste.'), findsOneWidget);
    final o = t.cartes.first;
    expect((o.titre, o.genre, o.statut, o.mots), ('Demain il fera jour', 'Conte', Statut.brouillon, 0));
    expect(bouton('Toutes, 8'), findsWidgets, reason: 'le filtre est revenu à toutes');
    expect((_oeuvres(m)['neuves'] as List<dynamic>).length, 1);
    await t.finir();
    s.dispose();
  });

  testWidgets('fermer ne perd rien, et sans titre on peut créer quand même', (t) async {
    final s = t.ensureSemantics(), m = await t.plume();
    await t.touche('Nouvelle œuvre');
    await t.enterText(t.titre, 'Un début');
    await t.touche('Fermer');
    expect(((_oeuvres(m)['brouillon'] as Map<String, dynamic>)['titre']), 'Un début');
    expect((_oeuvres(m)['neuves'] as List<dynamic>).length, 0);
    await t.touche('Nouvelle œuvre');
    expect(t.widget<EditableText>(t.titre).controller.text, 'Un début');
    expect(t.widget<EditableText>(t.titre).focusNode.hasFocus, false, reason: 'on relit d’abord');
    await t.enterText(t.titre, '');
    await t.binding.handlePopRoute();
    await t.attendre(500);
    expect(((_oeuvres(m)['brouillon'] as Map<String, dynamic>)['titre']), '', reason: 'le retour d’Android garde aussi');
    await t.touche('Nouvelle œuvre');
    await t.touche('Commencer à écrire');
    await t.attendre(400);
    expect(find.byType(EcranEcriture), findsOneWidget);
    await t.touche('Retour');
    expect(t.cartes.first.titre, 'Sans titre');
    await t.finir();
    s.dispose();
  });

  testWidgets('un double toucher ne crée qu’une œuvre', (t) async {
    final s = t.ensureSemantics(), m = await t.plume();
    await t.touche('Nouvelle œuvre');
    final c = t.getCenter(bouton('Commencer à écrire'));
    await t.tapAt(c);
    await t.tapAt(c);
    await t.attendre(600);
    expect((_oeuvres(m)['neuves'] as List<dynamic>).length, 1);
    await t.finir();
    s.dispose();
  });

  testWidgets('une interruption garde ce qui est tapé', (t) async {
    final s = t.ensureSemantics(), m = await t.plume();
    await t.touche('Nouvelle œuvre');
    await t.enterText(t.titre, 'Avant l’appel');
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    expect(((_oeuvres(m)['brouillon'] as Map<String, dynamic>)['titre']), 'Avant l’appel');
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.attendre(500);
    s.dispose();
  });

  testWidgets('chaque ligne ouvre son réglage', (t) async {
    final s = t.ensureSemantics(), m = await t.plume();
    await t.touche('Nouvelle œuvre');
    await t.touche('Sous-titre, Ajouter');
    await t.enterText(find.byType(EditableText).last, ' Récit  d’une traversée ');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.attendre(500);
    expect(bouton('Sous-titre, Récit d’une traversée'), findsOneWidget);
    expect(t.widget<EditableText>(t.titre).focusNode.hasFocus, false, reason: 'le clavier ne revient pas');
    await t.touche('Description, Ajouter');
    await t.enterText(find.byType(EditableText).last, 'x' * 300);
    await t.touche('Garder');
    await t.touche('Catégorie, Choisir');
    await t.touche('Méditation');
    await t.touche('Langue, Français');
    await t.touche('Swahili');
    await t.touche('Nom de plume, Naomi Kalala');
    await t.enterText(find.byType(EditableText).last, 'N. Kalala');
    await t.touche('Garder');
    final b = _oeuvres(m)['brouillon'] as Map<String, dynamic>;
    expect([b['sousTitre'], b['categorie'], b['langue'], b['plume']], ['Récit d’une traversée', 'Méditation', 'Swahili', 'N. Kalala']);
    expect((b['description'] as String).length, 240);
    await t.touche('Nom de plume, N. Kalala');
    await t.enterText(find.byType(EditableText).last, '');
    await t.touche('Garder');
    expect(bouton('Nom de plume, Naomi Kalala'), findsOneWidget);
    s.dispose();
  });

  testWidgets('la couverture : une couleur, une photo, la sienne', (t) async {
    final s = t.ensureSemantics(), m = await t.plume();
    Map<String, dynamic> fond() => (_oeuvres(m)['brouillon'] as Map<String, dynamic>)['fond'] as Map<String, dynamic>;
    await t.touche('Nouvelle œuvre');
    await t.touche('Changer la couverture');
    expect(find.byType(Couverture), findsNWidgets(2 + find.descendant(of: find.byType(EcranFiche), matching: find.byType(Couverture)).evaluate().length));
    await t.touche('Champ doré');
    expect(fond(), {'photo': 'foi-champ-dore'});
    await t.ensureVisible(bouton('Prune'));
    await t.touche('Prune');
    expect(fond(), {'ton': 'prune'});
    await t.touche('Ma photo');
    expect(fond(), {'ton': 'prune'}, reason: 'renoncer ne change rien');
    m.photoChoisie = 'c42.jpg';
    await t.touche('Ma photo');
    expect(fond(), {'mienne': 'c42.jpg'});
    m.photoChoisie = 'c43.jpg';
    await t.touche('Ma photo');
    expect(m.gardees.last, contains('c42.jpg'), reason: 'l’ancienne ne part pas avant que la nouvelle soit posée');
    m.illisible = true;
    await t.touche('Ma photo');
    expect(dit('Cette image ne s’ouvre pas. Essayez-en une autre.'), findsOneWidget);
    expect(fond(), {'mienne': 'c43.jpg'});
    await t.touche('Fermer');
    await t.touche('Fermer');
    expect(find.byType(EcranFiche), findsNothing);
    s.dispose();
  });

  testWidgets('modifier une œuvre change sa carte', (t) async {
    final s = t.ensureSemantics();
    await t.plume();
    await t.touche('Options de La maison aux lampes');
    await t.touche('Modifier, Titre, genre, couverture');
    expect(dit('INFOS'), findsWidgets);
    expect(bouton('Commencer à écrire'), findsNothing);
    await t.enterText(t.titre, 'La maison bleue');
    await t.touche('C’est bon');
    expect(t.cartes.first.titre, 'La maison bleue');
    expect(t.cartes.first.mots, greaterThan(40000), reason: 'le texte n’a pas bougé');
    s.dispose();
  });

  testWidgets('tout se touche sur 44 au moins', (t) async {
    final s = t.ensureSemantics();
    await t.plume();
    await t.touche('Nouvelle œuvre');
    await expectLater(t, meetsGuideline(const MinimumTapTargetGuideline(size: Size(44, 44), link: '')));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await t.touche('Changer la couverture');
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    s.dispose();
  });
}
