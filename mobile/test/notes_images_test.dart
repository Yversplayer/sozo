import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sozo/ecrans/notes/ecran_notes.dart';
import 'package:sozo/ecrans/profil/ecran_profil.dart';

import 'outils.dart';

/// Notes, l'écriture d'un texte et Mon profil, sur chaque taille de téléphone. Rien ne doit déborder.
void main() {
  setUpAll(polices);
  final choix = Platform.environment['SOZO_TAILLE'];
  for (final (n, taille, haut, bas, texte) in tailles) {
    if (choix != null && choix != n) continue;
    Future<void> ouvrir(WidgetTester t) async {
      await t.ouvrir(
        garde: {
          ...naomi,
          'jour': '2026-12-30',
          'favoris': ['mer', 'moissons'],
          'textes': {
            'aimes': ['guerir', 'barque', 'main'],
            'gardes': ['guerir'],
            'suivis': ['ruth', 'nadia'],
            'sujets': ['La foi', 'La guérison'],
            'bloques': ['samuel'],
          },
        },
        taille: taille,
        haut: haut,
        bas: bas,
        texte: texte,
        calme: true,
      );
      await t.attendre(2600);
    }

    Future<void> touche(WidgetTester t, String nom) async {
      await t.amener(bouton(nom));
      await t.tap(bouton(nom).hitTestable().last);
      await t.attendre(500);
      await t.images();
    }

    testWidgets('Notes, $n', (t) async {
      final s = t.ensureSemantics();
      await ouvrir(t);
      await touche(t, 'Notes');
      await photo(t, '$n-notes-debut');
      for (final p in Partie.values) {
        await touche(t, p.nom);
        for (final r in p.rayons) {
          await t.amener(find.text(r.nom));
          await t.tap(find.text(r.nom).hitTestable().first);
          await t.attendre(400);
          await t.images();
          await photo(t, '$n-notes-${r.name}');
          if (r == Rayon.tout) {
            await t.drag(find.byType(EcranNotes), const Offset(0, -900));
            await t.attendre(300);
            await photo(t, '$n-notes-tout-bas');
          }
        }
      }
      await touche(t, 'Écrits');
      await t.amener(find.text('Pour moi'));
      await t.tap(find.text('Pour moi').hitTestable().first);
      await t.attendre(300);
      await touche(t, 'Écrire');
      t.clavier(268);
      await t.attendre(300);
      await photo(t, '$n-notes-ecrire');
      await t.enterText(
        find.byType(EditableText),
        'On ne guérit pas en oubliant. On guérit en laissant Dieu entrer là où ça fait mal, et en lui rendant ce qu’on ne peut plus porter.',
      );
      await t.attendre(500);
      await photo(t, '$n-notes-ecrit');
      t.clavier(0);
      await t.attendre(300);
      await photo(t, '$n-notes-ecrit-ferme');
      s.dispose();
    });

    testWidgets('Mon profil, $n', (t) async {
      final s = t.ensureSemantics();
      await ouvrir(t);
      await touche(t, 'Mon profil');
      await photo(t, '$n-profil-debut');
      await t.drag(find.byType(EcranProfil), const Offset(0, -2000));
      await t.attendre(300);
      await photo(t, '$n-profil-bas');
      for (final (i, nom) in [
        'Changer ma photo',
        '2 Auteurs suivis',
        'Plume d’or, Bientôt',
        'Ce qui me touche, 2',
        'Lecture et apparence',
        'Confidentialité, Public',
        'Sécurité',
        'Aide et conditions',
      ].indexed) {
        await touche(t, nom);
        await photo(t, '$n-profil-panneau$i');
        if (i == 0) {
          await t.showKeyboard(find.byType(EditableText).first);
          t.clavier(268);
          await t.attendre(400);
          await photo(t, '$n-profil-moi-clavier');
          t.clavier(0);
          await t.attendre(300);
        }
        await touche(t, 'Fermer');
      }
      s.dispose();
    });
  }
}
