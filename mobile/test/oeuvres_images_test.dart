import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sozo/ecrans/plume/mes_oeuvres.dart';

import 'outils.dart';

/// Mes œuvres sur chaque taille de téléphone. Rien ne doit déborder.
void main() {
  setUpAll(polices);
  final choix = Platform.environment['SOZO_TAILLE'];
  for (final (n, taille, haut, bas, texte) in tailles) {
    if (choix != null && choix != n) continue;
    testWidgets('Mes œuvres, $n', (t) async {
      final s = t.ensureSemantics();
      await t.ouvrir(
        garde: {
          ...naomi,
          'jour': '2026-12-30',
          'oeuvres': {
            'rangees': {'lowa': 'archive'},
          },
        },
        taille: taille,
        haut: haut,
        bas: bas,
        texte: texte,
      );
      await t.attendre(2600);
      await t.tap(bouton('Plume, écrire'));
      await t.attendre(1000);
      await t.images();
      await photo(t, '$n-o-debut');
      for (final (i, nom) in ['Trier, ranger, importer', 'Chercher dans mes œuvres'].indexed) {
        await t.tap(bouton(nom).hitTestable());
        await t.attendre(500);
        await photo(t, '$n-o-panneau$i');
        if (i == 0) {
          await t.tap(bouton('Archives et corbeille, 1'));
          await t.attendre(700);
          await t.images();
          await photo(t, '$n-o-rangees');
        } else {
          t.clavier(268);
          await t.enterText(find.byType(EditableText), 'lampe');
          await t.attendre(400);
          await photo(t, '$n-o-chercher');
          t.clavier(0);
        }
        await t.tap(bouton('Fermer').hitTestable().last);
        await t.attendre(500);
      }
      await t.ensureVisible(bouton('Options de La maison aux lampes'));
      await t.tap(bouton('Options de La maison aux lampes'));
      await t.attendre(500);
      await t.images();
      await photo(t, '$n-o-menu');
      await t.tap(bouton('Fermer').hitTestable().last);
      await t.attendre(500);
      await t.drag(find.byType(EcranOeuvres), Offset(0, -taille.height * .52));
      await t.attendre(400);
      await t.images();
      await photo(t, '$n-o-descendant');
      await t.drag(find.byType(EcranOeuvres), const Offset(0, -4000));
      await t.attendre(400);
      await t.images();
      await photo(t, '$n-o-bas');
      await t.tap(bouton('Retirer les œuvres d’exemple'));
      await t.attendre(6000);
      await t.images();
      await photo(t, '$n-o-premiere');
      s.dispose();
    });
  }
}
