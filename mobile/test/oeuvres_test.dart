import 'dart:convert';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sozo/donnees/oeuvres.dart';
import 'package:sozo/ecrans/accueil/ecran_accueil.dart';
import 'package:sozo/ecrans/plume/carte.dart';
import 'package:sozo/ecrans/plume/mes_oeuvres.dart';
import 'package:sozo/noyau/recherche.dart';
import 'package:sozo/noyau/style/elements.dart';
import 'package:sozo/noyau/style/textes.dart' show literata;

import 'outils.dart';

final _midi = DateTime(2026, 12, 30, 12);

extension on WidgetTester {
  Future<MemoireEssai> plume([Map<String, dynamic> oeuvres = const {}]) async {
    final m = await ouvrir(garde: {...naomi, 'jour': '2026-12-30', 'oeuvres': oeuvres}, calme: true);
    await attendre(2600);
    await tap(bouton('Plume, écrire'));
    await attendre(300);
    await images();
    return m;
  }

  List<String> get titres => [for (final c in widgetList<CarteOeuvre>(find.byType(CarteOeuvre))) c.oeuvre.titre];

  Future<void> touche(String nom) async {
    await tap(bouton(nom).hitTestable().first);
    await attendre(500);
  }
}

Map<String, dynamic> _oeuvres(MemoireEssai m) => (jsonDecode(jsonEncode(m.garde)) as Map<String, dynamic>)['oeuvres'] as Map<String, dynamic>;

void main() {
  setUpAll(polices);

  group('les règles', () {
    test('la date se dit en peu de mots', () {
      String q(DateTime d) => quandDe(d, _midi);
      expect(q(_midi), 'À l’instant');
      expect(q(_midi.add(const Duration(minutes: 3))), 'À l’instant');
      expect(q(DateTime(2026, 12, 30, 11, 55)), 'Il y a 5 min');
      expect(q(DateTime(2026, 12, 30, 1)), 'Aujourd’hui');
      expect(q(DateTime(2026, 12, 29, 23)), 'Hier');
      expect(q(DateTime(2026, 12, 18)), '18 déc.');
      expect(q(DateTime(2026, 11)), '1er nov.');
      expect(q(DateTime(2025, 3, 4)), '4 mars 2025');
      expect(quandDe(DateTime(2026, 12, 18), DateTime(2027, 1, 5)), '18 déc.');
    });

    test('les nombres se lisent à la française', () {
      expect(nombre(7), '7');
      expect(nombre(48210), '48\u202F210');
      expect(nombre(1234567), '1\u202F234\u202F567');
      expect((motsDe(0), motsDe(1), motsDe(2)), ('0 mot', '1 mot', '2 mots'));
    });

    test('chercher ignore accents, capitales et apostrophes', () {
      List<String> ou(String q) => [for (final t in chercher(exemplesOeuvres, q)) t.ou];
      expect(ou('LAMPE'), ['Œuvre', 'La maison aux lampes, chapitre 3']);
      expect(ou('eglise'), ['Petits dimanches, chapitre 3']);
      expect(ou('oeufs'), ['Minuit, rue Lowa, chapitre 1']);
      expect(ou("L'ombre"), ['Œuvre', 'L’ombre du tamarin, chapitre 2']);
      expect(ou('l'), isEmpty);
      expect(ou('  '), isEmpty);
      expect(ou('zèbre'), isEmpty);
      final e = extrait('Le vendeur d’œufs et son réchaud', 'OEUFS')!;
      expect((e.avant, e.mot, e.apres), ('Le vendeur d’', 'œufs', ' et son réchaud'));
      expect(
        extrait('${'mot ' * 20}cible${' suite' * 20}', 'cible'),
        isA<Extrait>().having((e) => e.avant[0] + e.apres.characters.last, 'coupé des deux côtés', '……'),
      );
    });

    test('ce qui est gardé se relit, et rien ne casse si c’est abîmé', () {
      final m = const MesOeuvres().copier(exemplesOeuvres.first, _midi).ranger('lowa', Place.corbeille).retirer('aube').avec(tri: Tri.mots);
      final r = MesOeuvres.lu(jsonDecode(jsonEncode(m.aGarder)));
      expect(jsonEncode(r.aGarder), jsonEncode(m.aGarder));
      for (final x in [
        null,
        3,
        'x',
        <String, dynamic>{'copies': 4, 'rangees': [], 'retirees': {}, 'tri': 9, 'exemples': 'x'},
        <String, dynamic>{
          'copies': [
            {'id': 'a', 'de': 'inconnue', 'titre': 't', 'le': 1},
            {'id': 'a'},
            null,
          ],
          'rangees': {'lowa': 'ailleurs', 'aube': 3},
        },
      ]) {
        expect(MesOeuvres.lu(x).visibles.length, 7, reason: '$x');
      }
    });

    test('deux copies faites au même instant restent deux', () {
      final une = const MesOeuvres().copier(exemplesOeuvres.first, _midi), deux = une.copier(une.visibles.first, _midi);
      expect(deux.visibles.map((o) => o.id).toSet().length, 9);
      expect(deux.visibles.first.titre, 'La maison aux lampes (copie) (copie)');
      expect(deux.visibles.first.mots, exemplesOeuvres.first.mots);
    });
  });

  testWidgets('les filtres comptent juste et ne montrent que les leurs', (t) async {
    final s = t.ensureSemantics();
    await t.plume();
    expect(t.widget<CarteOeuvre>(find.byType(CarteOeuvre).first).grande, true);
    for (final (nom, l) in [
      ('Brouillons, 3', ['Huit lettres à Judith', 'Petits dimanches', 'Minuit, rue Lowa']),
      ('En cours, 2', ['La maison aux lampes', 'Le fleuve sait']),
      ('Terminées, 1', ['L’ombre du tamarin']),
      ('Publiées, 1', ['Avant l’aube']),
    ]) {
      await t.touche(nom);
      expect(t.titres, l.take(t.titres.length), reason: nom);
      expect(t.titres, isNotEmpty);
      expect(t.widget<CarteOeuvre>(find.byType(CarteOeuvre).first).grande, false);
      expect(t.getSemantics(bouton(nom).first), isSemantics(isSelected: true, isButton: true));
    }
    await t.touche('Options de Avant l’aube');
    await t.touche('Retirer, Ceux qui l’ont le gardent');
    expect(dit('Rien ici pour l’instant.'), findsOneWidget);
    await t.touche('Annuler');
    expect(t.titres, ['Avant l’aube']);
    await t.touche('Toutes, 7');
    expect(t.titres.first, 'La maison aux lampes');
    await t.attendre(5200, pas: 400);
    s.dispose();
  });

  testWidgets('trier change l’ordre, et le téléphone s’en souvient', (t) async {
    final s = t.ensureSemantics();
    var m = await t.plume();
    await t.touche('Trier, ranger, importer');
    await t.touche('Par titre');
    expect(t.titres.first, 'Avant l’aube');
    await t.touche('Trier, ranger, importer');
    await t.touche('Les plus longues');
    expect(t.titres.take(2), ['La maison aux lampes', 'Huit lettres à Judith']);
    m = await t.plume(_oeuvres(m));
    expect(t.titres[1], 'Huit lettres à Judith');
    await t.attendre(5200, pas: 400);
    s.dispose();
  });

  testWidgets('dupliquer, archiver, jeter : rien ne se perd', (t) async {
    final s = t.ensureSemantics();
    var m = await t.plume();
    await t.touche('Options de La maison aux lampes');
    await t.touche('Dupliquer');
    expect(t.titres.first, 'La maison aux lampes (copie)');
    expect(bouton('Toutes, 8'), findsWidgets);
    await t.touche('Options de La maison aux lampes (copie)');
    await t.touche('Archiver');
    expect(t.titres.first, 'La maison aux lampes');
    await t.touche('Annuler');
    expect(t.titres.first, 'La maison aux lampes (copie)');
    await t.touche('Options de La maison aux lampes (copie)');
    await t.touche('Archiver');
    // Un appui long ouvre le même panneau.
    await t.longPress(bouton('La maison aux lampes, Récit, 48\u202F210 mots, En cours, Il y a 5 min'));
    await t.attendre(500);
    await t.touche('Supprimer, Va dans la corbeille');
    expect(bouton('Toutes, 6'), findsWidgets);

    m = await t.plume(_oeuvres(m));
    expect(t.titres.first, 'Avant l’aube');
    await t.touche('Trier, ranger, importer');
    await t.touche('Archives et corbeille, 2');
    expect(dit('Archivée'), findsOneWidget);
    expect(dit('Dans la corbeille'), findsOneWidget);
    await t.touche('Remettre La maison aux lampes');
    expect(dit('Dans la corbeille'), findsNothing);
    await t.touche('Remettre La maison aux lampes (copie)');
    expect(bouton('Fermer').hitTestable(), findsNothing);
    expect(t.titres.first, 'La maison aux lampes (copie)');
    expect(bouton('Toutes, 8'), findsWidgets);
    await t.attendre(5200, pas: 400);
    s.dispose();
  });

  testWidgets('chercher un mot', (t) async {
    final s = t.ensureSemantics();
    await t.plume();
    await t.touche('Chercher dans mes œuvres');
    await t.enterText(find.byType(EditableText), 'LAMPE');
    await t.attendre(300);
    expect(bouton('Œuvre : La maison aux lampes'), findsOneWidget);
    expect(bouton('La maison aux lampes, chapitre 3 : La lampe du palier'), findsOneWidget);
    await t.enterText(find.byType(EditableText), 'zèbre');
    await t.attendre(300);
    expect(bouton('Rien trouvé.'), findsOneWidget);
    await t.enterText(find.byType(EditableText), 'z');
    await t.attendre(300);
    expect(bouton('Rien trouvé.'), findsNothing);
    // Fermer pendant qu'on tape ne casse rien.
    await t.enterText(find.byType(EditableText), 'fleuve');
    await t.touche('Fermer');
    await t.attendre(400);
    expect(find.byType(EditableText).hitTestable(), findsNothing);
    await t.attendre(5200, pas: 400);
    s.dispose();
  });

  testWidgets('en descendant, la tête se réduit et le rond apparaît', (t) async {
    final s = t.ensureSemantics();
    await t.plume();
    final defile = t.widget<EcranOeuvres>(find.byType(EcranOeuvres)).defile;
    expect(bouton('Nouvelle œuvre'), findsOneWidget);
    expect(bouton('Brouillons, 3'), findsOneWidget);
    await t.drag(find.byType(EcranOeuvres), const Offset(0, -420));
    await t.attendre(400);
    expect(bouton('Nouvelle œuvre').hitTestable(), findsOneWidget);
    await t.tap(bouton('En cours, 2').hitTestable().last);
    await t.attendre(400);
    expect(t.titres, ['La maison aux lampes', 'Le fleuve sait']);
    await t.tap(bouton('Toutes, 7').hitTestable().last);
    await t.attendre(400);
    await t.drag(find.byType(EcranOeuvres), const Offset(0, -3000));
    await t.attendre(400);
    final lien = t.getRect(bouton('Retirer les œuvres d’exemple')), rond = t.getRect(bouton('Nouvelle œuvre').hitTestable());
    expect(lien.overlaps(rond), false);
    // Toucher le menu déjà ouvert remonte ; le retour d'Android ramène à l'accueil.
    await t.tap(bouton('Plume, écrire'));
    await t.attendre(300);
    expect(defile.offset, 0);
    await t.binding.handlePopRoute();
    await t.attendre(400);
    expect(find.byType(EcranAccueil).hitTestable(), findsOneWidget);
    expect(find.byType(EcranOeuvres).hitTestable(), findsNothing);
    await t.attendre(5200, pas: 400);
    s.dispose();
  });

  testWidgets('sans exemples, la première phrase a le droit d’être mauvaise', (t) async {
    final s = t.ensureSemantics();
    var m = await t.plume();
    await t.drag(find.byType(EcranOeuvres), const Offset(0, -3000));
    await t.attendre(300);
    await t.touche('Retirer les œuvres d’exemple');
    expect(bouton('La première phrase a le droit d’être mauvaise.'), findsOneWidget);
    expect(find.byType(CarteOeuvre), findsNothing);
    m = await t.plume(_oeuvres(m));
    expect(find.byType(CarteOeuvre), findsNothing);
    await t.touche('Trier, ranger, importer');
    await t.touche('Remettre les exemples');
    expect(t.titres.first, 'La maison aux lampes');
    await t.attendre(5200, pas: 400);
    s.dispose();
  });

  testWidgets('un titre s’équilibre sans jamais couper un mot', (t) async {
    Future<List<String>> lignes(String titre, double l, [double echelle = 1]) async {
      await t.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(echelle)),
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(width: l, child: Equilibre(titre, literata(23, hauteur: 1.1))),
            ),
          ),
        ),
      );
      final p = t.renderObject<RenderParagraph>(find.byType(RichText)), r = <double, String>{};
      for (var i = 0; i < titre.length; i++) {
        final b = p.getBoxesForSelection(TextSelection(baseOffset: i, extentOffset: i + 1));
        if (b.isNotEmpty) r.update(b.first.top.roundToDouble(), (s) => s + titre[i], ifAbsent: () => titre[i]);
      }
      return [for (final x in r.values) x.trim()];
    }

    expect(await lignes('La maison aux lampes', 158), ['La maison', 'aux lampes']);
    expect(await lignes('Avant l’aube', 158), ['Avant l’aube']);
    for (final o in exemplesOeuvres) {
      for (final (l, e) in const [(158.0, 1.0), (118.0, 1.0), (158.0, 2.0), (90.0, 1.3), (60.0, 2.0)]) {
        final r = await lignes(o.titre, l, e), mots = o.titre.split(' ');
        expect(r.join(' ').split(' ').every(mots.contains), true, reason: '$r, $l, $e');
      }
    }
  });

  testWidgets('tout se touche sur 44 au moins', (t) async {
    final s = t.ensureSemantics();
    await t.plume();
    void mesurer(String ou) {
      for (final e in find.byType(Appui).hitTestable().evaluate()) {
        final r = (e.renderObject! as RenderBox).size;
        expect(r.width >= 44 && r.height >= 44, true, reason: '$ou : ${(e.widget as Appui).nom} $r');
      }
    }

    mesurer('la page');
    await t.touche('Options de La maison aux lampes');
    mesurer('le panneau');
    await t.touche('Fermer');
    await t.touche('Trier, ranger, importer');
    mesurer('trier');
    await t.attendre(5200, pas: 400);
    s.dispose();
  });
}
