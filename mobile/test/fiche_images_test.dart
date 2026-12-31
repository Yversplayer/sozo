import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'outils.dart';

/// Nouvelle œuvre sur chaque taille de téléphone. Rien ne doit déborder.
void main() {
  setUpAll(polices);
  final choix = Platform.environment['SOZO_TAILLE'];
  for (final (n, taille, haut, bas, texte) in tailles) {
    if (choix != null && choix != n) continue;
    testWidgets('Nouvelle œuvre, $n', (t) async {
      final s = t.ensureSemantics();
      Future<void> touche(String nom) async {
        if (bouton(nom).hitTestable().evaluate().isEmpty) await t.ensureVisible(bouton(nom).first);
        await t.attendre(100);
        await t.tap(bouton(nom).hitTestable().first);
        await t.attendre(600);
        await t.images();
      }

      await t.ouvrir(garde: {...naomi, 'jour': '2026-12-30'}, taille: taille, haut: haut, bas: bas, texte: texte);
      await t.attendre(2600);
      await touche('Plume, écrire');
      await touche('Nouvelle œuvre');
      await photo(t, '$n-n-debut');
      t.clavier(268);
      await t.attendre(400);
      await photo(t, '$n-n-clavier');
      await t.enterText(find.byType(EditableText), 'Le jour où la mer s’est tue');
      t.clavier(0);
      await touche('Conte');
      await touche('Changer la couverture');
      await photo(t, '$n-n-couverture');
      await touche('Prune');
      await photo(t, '$n-n-couleurs');
      await touche('Lecture en forêt');
      await photo(t, '$n-n-photo');
      await t.tap(bouton('Fermer').hitTestable().last);
      await t.attendre(500);
      await touche('Description, Ajouter');
      t.clavier(268);
      await t.enterText(find.byType(EditableText).last, 'Une île, un phare éteint, et une femme qui attend que la mer reparle.');
      await t.attendre(400);
      await photo(t, '$n-n-description');
      t.clavier(0);
      await touche('Garder');
      await touche('Catégorie, Choisir');
      await photo(t, '$n-n-categorie');
      await touche('Foi');
      await t.drag(find.byType(SingleChildScrollView).first, const Offset(0, 900));
      await t.attendre(300);
      await photo(t, '$n-n-remplie');
      await touche('Enregistrer pour plus tard');
      await t.attendre(300);
      await photo(t, '$n-n-liste');
      await t.attendre(4000);
      await touche('Options de Le jour où la mer s’est tue');
      await touche('Modifier, Titre, genre, couverture');
      await photo(t, '$n-n-infos');
      s.dispose();
    });
  }
}
