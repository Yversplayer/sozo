import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sozo/donnees/notes.dart';
import 'package:sozo/ecrans/inspiration/pile.dart';
import 'package:sozo/ecrans/notes/cartes.dart';
import 'package:sozo/ecrans/notes/ecran_notes.dart';
import 'package:sozo/ecrans/notes/ecrire.dart';
import 'package:sozo/noyau/etat.dart';

import 'outils.dart';

extension on WidgetTester {
  Future<MemoireEssai> notes({Map<String, dynamic> notes = const {}, Map<String, dynamic> plus = const {}}) async {
    final m = await ouvrir(garde: {...naomi, 'jour': '2026-12-30', 'notes': notes, ...plus}, calme: true);
    await attendre(2600);
    await touche('Notes');
    return m;
  }

  Future<void> touche(String nom) async {
    final b = bouton(nom);
    await amener(b);
    await tap(b.hitTestable().last);
    await attendre(500);
  }

  List<String> get textes => [for (final c in widgetList<CarteTexte>(find.byType(CarteTexte))) c.t.texte];
}

MesNotes _notes(MemoireEssai m) => Etat.lu(jsonDecode(jsonEncode(m.garde)) as Map<String, dynamic>).notes;

void main() {
  setUpAll(polices);

  test('les versets gardés sont ceux de la Bible du projet', () {
    for (final v in const MesNotes().gardes<Verset>()) {
      final r = RegExp(r'^Psaume (\d+)\.(\d+)$').firstMatch(v.source)!;
      final bible = jsonDecode(File('../app/bible/19.json').readAsStringSync()) as List;
      final verset = (bible[int.parse(r[1]!) - 1] as List)[int.parse(r[2]!) - 1] as String;
      expect(verset.toLowerCase().replaceAll(RegExp(r'\s+'), ' '), contains(v.texte.toLowerCase().replaceAll(RegExp(r'\.$'), '')), reason: v.source);
    }
  });

  test('une mémoire abîmée ne bloque pas l’application', () {
    final n = MesNotes.lu({
      'textes': [
        3,
        {'id': 'a'},
        {'id': 't1', 'texte': 'Oui', 'etat': 'prive', 'livre': 'inconnu', 'le': 'hier'},
      ],
      'retires': 'non',
      'tri': 'autre',
    });
    expect((n.textes.length, n.textes.first.livre, n.textes.first.le, n.tri, n.exemples), (1, null, 0, TriLivres.recents, true));
    expect(MesNotes.lu(null).textes, isEmpty);
  });

  testWidgets('écrire un texte : enregistré tout seul en brouillon, puis « Pour moi »', (t) async {
    final s = t.ensureSemantics();
    final m = await t.notes();
    await t.touche('Écrire');
    expect(find.byType(EcranEcrire), findsOneWidget);
    // Rien d'écrit : on le dit, et rien n'est gardé.
    await t.touche('Pour moi');
    expect(find.byType(EcranEcrire), findsOneWidget);
    expect(dit('Écrivez d’abord quelques mots.'), findsOneWidget);
    await t.enterText(find.byType(EditableText), 'Le pardon commence par un seul mot.');
    await t.pump(const Duration(milliseconds: 100));
    expect(_notes(m).textes, isEmpty);
    await t.attendre(500);
    expect((_notes(m).textes.single.texte, _notes(m).textes.single.etat), ('Le pardon commence par un seul mot.', EtatTexte.brouillon));
    expect(dit('Sur ce téléphone'), findsOneWidget);
    await t.touche('Sujet, ajouter');
    await t.touche('Le pardon');
    await t.touche('Livre, ajouter');
    await t.touche('Moissons, de Ruth Mbuyi');
    expect(bouton('Livre, Moissons'), findsOneWidget);
    await t.touche('Pour moi');
    expect(find.byType(EcranEcrire), findsNothing);
    final x = _notes(m).textes.single;
    expect((x.etat, x.sujet, x.livre), (EtatTexte.prive, 'Le pardon', 'moissons'));
    expect(t.textes.first, x.texte);
    // On le reprend, et il reste « Pour moi ».
    await t.touche('${x.texte}. Pour moi · Moissons');
    await t.enterText(find.byType(EditableText), 'Pardonner, c’est ouvrir la porte.');
    await t.binding.handlePopRoute();
    await t.attendre(500);
    expect((_notes(m).textes.length, _notes(m).textes.single.texte, _notes(m).textes.single.etat), (1, 'Pardonner, c’est ouvrir la porte.', EtatTexte.prive));
    await t.attendre(5200); // Le dernier message s’en va.
    s.dispose();
  });

  testWidgets('publier garde le texte et dit la vérité ; un brouillon vidé disparaît', (t) async {
    final s = t.ensureSemantics();
    final m = await t.notes();
    await t.touche('Écrire');
    await t.enterText(find.byType(EditableText), 'Espérer, c’est déjà marcher.');
    await t.touche('Publier');
    expect(dit('Publier\u00A0: quand SŌZŌ sera en ligne. Votre texte est gardé.'), findsOneWidget);
    await t.touche('Fermer');
    await t.touche('Brouillons, 1');
    expect(t.textes, ['Espérer, c’est déjà marcher.']);
    await t.touche('Espérer, c’est déjà marcher.. Brouillon');
    await t.enterText(find.byType(EditableText), '   ');
    await t.touche('Fermer');
    expect(_notes(m).textes, isEmpty);
    expect(t.textes, isEmpty);
    await t.attendre(5200); // Le dernier message s’en va.
    s.dispose();
  });

  testWidgets('quatre cents signes au plus, et le reste se compte à la fin', (t) async {
    final s = t.ensureSemantics();
    await t.notes();
    await t.touche('Écrire');
    await t.enterText(find.byType(EditableText), 'a' * 350);
    await t.attendre(500);
    expect(dit('50'), findsOneWidget);
    await t.enterText(find.byType(EditableText), 'a' * 450);
    await t.attendre(500);
    expect(t.widget<EditableText>(find.byType(EditableText)).controller.text.length, signesTexte);
    await t.attendre(5200); // Le dernier message s’en va.
    s.dispose();
  });

  testWidgets('retirer, puis Annuler : rien ne se perd', (t) async {
    final s = t.ensureSemantics();
    final m = await t.notes(
      notes: {
        'textes': [
          {'id': 't5', 'texte': 'À moi seul.', 'etat': 'prive', 'le': 5},
        ],
      },
    );
    expect(t.textes.length, 4);
    expect(t.textes.first, 'À moi seul.');
    await t.touche('Retirer : À moi seul.');
    expect(t.textes.length, 3);
    await t.touche('Annuler');
    expect(t.textes.first, 'À moi seul.');
    expect(_notes(m).textes.single.texte, 'À moi seul.');
    await t.touche('Gardés');
    await t.touche('Versets, 2');
    await t.tap(bouton('Retirer').hitTestable().first);
    await t.attendre(500);
    expect(bouton('Versets, 1'), findsOneWidget);
    await t.touche('Annuler');
    expect(bouton('Versets, 2'), findsOneWidget);
    await t.attendre(5200); // Le dernier message s’en va.
    s.dispose();
  });

  testWidgets('les exemples partent tous ensemble, et chaque liste vide montre où aller', (t) async {
    final s = t.ensureSemantics();
    final m = await t.notes();
    await t.touche('Retirer les exemples');
    expect(_notes(m).exemples, false);
    for (final p in Partie.values) {
      await t.touche(p.nom);
      for (final r in p.rayons.where((r) => r != Rayon.livres)) {
        await t.touche('${r.nom}, 0');
        expect(find.bySemanticsLabel(RegExp(RegExp.escape(r.vide.first))), findsWidgets, reason: r.nom);
      }
    }
    await t.touche('Aimés, 0');
    await t.touche('Voir Inspiration');
    expect(find.byType(EcranInspiration).hitTestable(), findsOneWidget);
    await t.attendre(5200); // Le dernier message s’en va.
    s.dispose();
  });

  testWidgets('ce qu’on aime et garde dans Inspiration, et les favoris de l’accueil, sont là', (t) async {
    final s = t.ensureSemantics();
    await t.notes(
      plus: {
        'favoris': ['mer', 'moissons'],
        'textes': {
          'aimes': ['guerir', 'barque'],
          'gardes': ['guerir'],
          'bloques': <String>[],
        },
      },
    );
    await t.touche('Gardés');
    expect(bouton('Tout, 6'), findsOneWidget);
    expect((bouton('Textes, 1').evaluate().length, bouton('Aimés, 2').evaluate().length), (1, 1));
    await t.touche('Aimés, 2');
    await t.tap(find.bySemanticsLabel(RegExp('On ne guérit pas')).hitTestable().first);
    await t.attendre(700);
    expect(find.byType(Pile), findsOneWidget);
    await t.touche('Retour');
    await t.touche('Lectures');
    await t.touche('Favoris, 2');
    await t.touche('Moissons, de Ruth Mbuyi, 10\u00A0%');
    await t.touche('Retirer des favoris');
    expect(bouton('Favoris, 1'), findsOneWidget);
    await t.attendre(5200); // Le dernier message s’en va.
    s.dispose();
  });

  testWidgets('un passage devient un texte, avec son livre', (t) async {
    final s = t.ensureSemantics();
    final m = await t.notes();
    await t.touche('Gardés');
    await t.touche('Passages, 2');
    await t.tap(bouton('En faire un texte').hitTestable().first);
    await t.attendre(600);
    expect(bouton('Tiré de, Vers le large'), findsOneWidget);
    await t.touche('Pour moi');
    expect(_notes(m).textes.single.cite, true);
    expect(_notes(m).textes.single.livre, 'large');
    await t.attendre(5200); // Le dernier message s’en va.
    s.dispose();
  });

  testWidgets('les lectures : ranger, retirer, continuer', (t) async {
    final s = t.ensureSemantics();
    final m = await t.notes();
    await t.touche('Lectures');
    await t.touche('Options de Ce que garde la mer');
    expect(bouton('Retirer d’En cours, Votre place reste gardée'), findsOneWidget);
    await t.touche('Retirer d’En cours, Votre place reste gardée');
    expect(bouton('En cours, 2'), findsOneWidget);
    await t.touche('Continuer');
    expect(dit('Le lecteur\u00A0: à une prochaine étape.'), findsOneWidget);
    await t.touche('Enregistrés, 9');
    await t.touche('Rangement : Récents');
    expect(_notes(m).tri, TriLivres.titre);
    final l = [for (final x in contenu(Rayon.enregistres, Etat.lu(jsonDecode(jsonEncode(m.garde)) as Map<String, dynamic>)).cast<Lecture>()) x.livre];
    expect(l.length, 9);
    expect(l.first, 'aube');
    await t.attendre(5200); // Le dernier message s’en va.
    s.dispose();
  });
}
