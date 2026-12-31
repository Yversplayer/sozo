import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_quill/flutter_quill.dart' show QuillEditor;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;
import 'package:sozo/donnees/ecriture.dart';
import 'package:sozo/donnees/moi.dart';
import 'package:sozo/ecrans/ecriture/ecran_ecriture.dart';
import 'package:sozo/ecrans/plume/carte.dart';
import 'package:sozo/noyau/style/couleurs.dart';

import 'ecriture_test.dart' show Ecriture2, aMoi, textesAMoi;
import 'outils.dart';

extension on WidgetTester {
  Color get fond => widget<Scaffold>(find.descendant(of: find.byType(EcranEcriture), matching: find.byType(Scaffold))).backgroundColor!;

  Future<MemoireEssai> dansLeTexte() async {
    final m = await plume(oeuvres: aMoi(), textes: textesAMoi);
    await entrer();
    return m;
  }

  /// La taille des lettres du texte, telle qu'elle est dessinée.
  double get corps {
    double? t;
    for (final r in widgetList<RichText>(find.descendant(of: find.byType(QuillEditor), matching: find.byType(RichText)))) {
      r.text.visitChildren((s) {
        if (s is TextSpan && (s.text ?? '').contains('puits')) t = s.style?.fontSize ?? r.text.style?.fontSize;
        return true;
      });
    }
    return t!;
  }
}

Map<String, dynamic> _ecriture(MemoireEssai m) => m.garde['ecriture'] as Map<String, dynamic>;

void main() {
  setUpAll(polices);

  group('Les mots du jour', () {
    test('couper puis coller ne fait pas des mots écrits', () {
      final e = const Ecriture().compter('2026-12-31', -300);
      expect(e.motsDu('2026-12-31'), 0);
      expect(e.compter('2026-12-31', 300).motsDu('2026-12-31'), 0);
      expect(Ecriture.lu(e.aGarder.cast<String, dynamic>()).compter('2026-12-31', 304).motsDu('2026-12-31'), 4);
    });
    test('un jour où l’on corrige compte dans la suite', () {
      final e = const Ecriture(jours: {'2026-12-30': 5}).compter('2026-12-31', 0).compter('2027-01-01', -8);
      expect((e.suite('2027-01-01'), e.motsDu('2027-01-01')), (3, 0));
    });
    test('s’ajoutent, se retirent, et ne se montrent jamais sous zéro', () {
      const e = Ecriture();
      expect(e.compter('2026-12-31', 40).compter('2026-12-31', -10).motsDu('2026-12-31'), 30);
      expect(e.compter('2026-12-31', 5).compter('2026-12-31', -900).motsDu('2026-12-31'), 0);
    });
    test('les jours de suite passent la fin du mois et de l’année', () {
      const e = Ecriture(jours: {'2026-12-30': 3, '2026-12-31': 9, '2027-01-01': 1, '2026-12-28': 5});
      expect(e.suite('2027-01-01'), 3);
      expect(e.suite('2027-01-02'), 3, reason: 'la journée commence : la suite d’hier tient');
      expect(e.suite('2027-01-03'), 0);
      expect(const Ecriture().suite('2027-01-01'), 0);
    });
    test('se relisent, même abîmés', () {
      final e = Ecriture.lu(
        const Ecriture(nuit: true, nette: true, taille: TailleLecture.grande, but: 500, jours: {'2026-12-31': 9}).aGarder.cast<String, dynamic>(),
      );
      expect((e.nuit, e.nette, e.taille, e.but, e.jours['2026-12-31']), (true, true, TailleLecture.grande, 500, 9));
      final a = Ecriture.lu(<String, dynamic>{
        'nuit': 3,
        'taille': 'énorme',
        'but': 7,
        'jours': <String, dynamic>{'hier': 4, '2026-12-31': 'x'},
      });
      expect((a.nuit, a.taille, a.but, a.jours.length), (false, TailleLecture.normale, 800, 0));
    });
    test('pages et lecture', () {
      expect([pagesDe(0), pagesDe(12), pagesDe(48210)], [0, 1, 193]);
      expect([dureeDe(0), dureeDe(12), dureeDe(2083), dureeDe(48210)], ['0 min', '1 min', '10 min', '4 h']);
    });
  });

  testWidgets('La nuit, la taille et les caractères changent la page, et restent', (t) async {
    final s = t.ensureSemantics(), m = await t.dansLeTexte();
    expect((t.fond, t.corps), (Teintes.page, 18.5));
    await t.touche('Options');
    await t.touche('Réglages d’écriture, Claire, taille normale');
    await t.touche('Nuit');
    expect(t.fond, Teintes.encre);
    await t.touche('Grande');
    expect(t.corps, 21.5);
    await t.touche('Nets');
    expect(t.corps, 21);
    await t.touche('Fermer');
    expect((_ecriture(m)['nuit'], _ecriture(m)['nette'], _ecriture(m)['taille']), (true, true, 'grande'));
    expect(m.ecritures, 0, reason: 'régler n’est pas écrire');
    await t.touche('Retour');
    await t.entrer();
    expect((t.fond, t.corps), (Teintes.encre, 21));
    s.dispose();
  });

  testWidgets('La concentration ne laisse que le texte, et le retour en sort', (t) async {
    final s = t.ensureSemantics(), m = await t.dansLeTexte();
    await t.touche('Options');
    await t.touche('Concentration, Rien que le texte');
    await t.tap(find.byType(QuillEditor));
    t.clavier(300);
    await t.attendre(300);
    for (final n in ['Retour', 'Annuler', 'Options', 'Terminer', 'Gras']) {
      expect(bouton(n), findsNothing, reason: n);
    }
    await t.ecrire('Oh ');
    await t.attendre(700);
    expect(m.textes['c1/k1'], contains('Oh '), reason: 'tout se garde quand même');
    await t.binding.handlePopRoute();
    await t.attendre(300);
    expect((bouton('Terminer').evaluate().length, bouton('Gras').evaluate().length), (1, 1));
    await t.touche('Options');
    await t.touche('Concentration, Rien que le texte');
    await t.touche('Quitter la concentration');
    expect(bouton('Options'), findsOneWidget);
    s.dispose();
  });

  testWidgets('En concentration, la ligne qu’on écrit ne descend pas au bas de la page', (t) async {
    final s = t.ensureSemantics();
    await t.dansLeTexte();
    await t.touche('Options');
    await t.touche('Concentration, Rien que le texte');
    await t.tap(find.byType(QuillEditor));
    t.clavier(300);
    await t.attendre(300);
    for (var i = 0; i < 16; i++) {
      await t.ecrire('Une ligne\n', ms: 8);
    }
    await t.attendre(900);
    final e = t.widget<QuillEditor>(find.byType(QuillEditor));
    final d = e.scrollController,
        y =
            t.getTopLeft(find.byType(QuillEditor)).dy +
            e.config.editorKey!.currentState!.renderEditor.getLocalRectForCaret(TextPosition(offset: t.curseur)).bottom -
            d.offset;
    expect(520 - y, greaterThan(120), reason: 'le clavier commence à 520, la ligne est à $y');
    s.dispose();
  });

  testWidgets('L’objectif compte les mots qu’on écrit aujourd’hui', (t) async {
    final s = t.ensureSemantics(), m = await t.dansLeTexte();
    await t.tap(find.byType(QuillEditor));
    await t.pump();
    t.auDebut();
    await t.ecrire('Un deux trois. ');
    await t.touche('Options');
    await t.touche('Objectif du jour, 3 mots sur 800');
    expect(find.textContaining('mots de plus aujourd’hui'), findsOneWidget);
    await t.touche('200 mots');
    expect((_ecriture(m)['but'], (_ecriture(m)['jours'] as Map).values.single), (200, 3));
    await t.touche('Fermer');
    await t.touche('Annuler');
    await t.attendre(800);
    expect(m.textes['c1/k1'], isNot(contains('Un deux')), reason: 'annuler s’enregistre aussi, sans attendre la sortie');
    expect((_ecriture(m)['jours'] as Map).values.single, 0, reason: 'ce qu’on efface ne compte plus');
    await t.touche('Options');
    await t.touche('Statistiques, 7 mots');
    expect(dit('chapitres'), findsOneWidget);
    s.dispose();
  });

  testWidgets('Après les options, le clavier revient ; en concentration aussi', (t) async {
    final s = t.ensureSemantics();
    await t.dansLeTexte();
    await t.tap(find.byType(QuillEditor));
    t.clavier(300);
    await t.attendre(300);
    final ou = t.curseur;
    // Le clavier d'essai suit le foyer, comme le vrai.
    Future<void> suivre() async {
      t.clavier(t.foyer ? 300 : 0);
      await t.attendre(400);
    }

    await t.touche('Options');
    await suivre();
    expect(t.foyer, false);
    await t.touche('Statistiques, 7 mots');
    expect(t.foyer, false, reason: 'le panneau est encore ouvert');
    await t.touche('Fermer');
    await suivre();
    expect((t.foyer, t.curseur), (true, ou));
    await t.touche('Options');
    await suivre();
    await t.touche('Concentration, Rien que le texte');
    await suivre();
    expect((t.foyer, t.curseur), (true, ou));
    // En lisant, rien ne monte.
    await t.touche('Quitter la concentration');
    await t.touche('Terminer');
    await suivre();
    await t.touche('Options');
    await t.touche('Fermer');
    expect(t.foyer, false);
    s.dispose();
  });

  testWidgets('En concentration, un texte pas enregistré se voit', (t) async {
    final s = t.ensureSemantics(), m = await t.dansLeTexte();
    await t.touche('Options');
    await t.touche('Concentration, Rien que le texte');
    await t.tap(find.byType(QuillEditor));
    await t.pump();
    expect(dit('Pas enregistré'), findsNothing);
    m.plein = true;
    await t.ecrire('Oh ');
    await t.attendre(800);
    expect(dit('Pas enregistré').hitTestable(), findsOneWidget);
    m.plein = false;
    await t.attendre(3200);
    expect(dit('Pas enregistré'), findsNothing);
    expect(m.textes['c1/k1'], contains('Oh '));
    s.dispose();
  });

  testWidgets('Petit écran, clavier ouvert : un texte pas enregistré se dit aussi', (t) async {
    final s = t.ensureSemantics();
    final m = await t.ouvrir(
      garde: {...naomi, 'jour': '2026-12-30', 'oeuvres': aMoi()},
      textes: textesAMoi,
      calme: true,
      taille: const Size(320, 568),
      haut: 24,
    );
    await t.attendre(2600);
    await t.touche('Plume, écrire');
    await t.amener(find.byType(CarteOeuvre).first);
    await t.entrer();
    await t.tap(find.byType(QuillEditor));
    t.clavier(280);
    await t.attendre(300);
    m.plein = true;
    await t.ecrire('Oh ');
    await t.attendre(800);
    expect(find.textContaining('Pas enregistré.'), findsOneWidget);
    m.plein = false;
    await t.attendre(8800);
    expect(m.textes['c1/k1'], contains('Oh '));
    expect(find.textContaining('Pas enregistré'), findsNothing);
    s.dispose();
  });

  testWidgets('Atteindre l’objectif fait vibrer une seule fois', (t) async {
    final s = t.ensureSemantics(), vibre = <Object?>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (c) async {
      if (c.method == 'HapticFeedback.vibrate') vibre.add(c.arguments);
      return null;
    });
    await t.dansLeTexte();
    await t.touche('Options');
    await t.touche('Objectif du jour, 0 mot sur 800');
    await t.touche('200 mots');
    await t.touche('Fermer');
    await t.tap(find.byType(QuillEditor));
    await t.pump();
    t.auDebut();
    await t.ecrire('mot ' * 199);
    await t.attendre(800);
    expect(vibre, isEmpty);
    await t.ecrire('deux mots ');
    await t.attendre(800);
    // Couper et remettre fait repasser le but : on ne le fête pas deux fois.
    await t.touche('Annuler');
    await t.attendre(800);
    await t.touche('Rétablir');
    await t.attendre(800);
    expect(vibre.length, 1);
    s.dispose();
  });

  testWidgets('Petit écran, très gros caractères : aucun titre de tuile coupé', (t) async {
    final s = t.ensureSemantics();
    await t.ouvrir(
      garde: {...naomi, 'jour': '2026-12-30', 'oeuvres': aMoi()},
      textes: textesAMoi,
      calme: true,
      taille: const Size(320, 568),
      haut: 24,
      texte: 2,
    );
    await t.attendre(2600);
    await t.touche('Plume, écrire');
    await t.amener(find.byType(CarteOeuvre).first);
    await t.entrer();
    await t.touche('Options');
    for (final mot in ['Concentration', 'Statistiques']) {
      final p = t.renderObject<RenderParagraph>(find.descendant(of: find.text(mot), matching: find.byType(RichText)).last);
      expect(p.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: mot.length)).length, 1, reason: mot);
    }
    await photo(t, '320-grand-options');
    await t.touche('Fermer');
    await t.touche('Options');
    await t.touche('Réglages d’écriture, Claire, taille normale');
    await t.touche('Nuit');
    await photo(t, '320-grand-reglages');
    expect(t.takeException(), null);
    s.dispose();
  });

  testWidgets('Reprendre un exemple ne compte que les mots ajoutés', (t) async {
    final s = t.ensureSemantics(), m = await t.plume();
    await t.entrer();
    await t.tap(find.byType(QuillEditor));
    await t.pump();
    t.auDebut();
    await t.ecrire('Oh oui ');
    await t.attendre(800);
    expect((_ecriture(m)['jours'] as Map).values.single, 2);
    s.dispose();
  });
}
