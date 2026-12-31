import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sozo/ecrans/inspiration/pile.dart';
import 'package:sozo/noyau/style/affiche.dart';

import 'outils.dart';

/// Toutes les affiches d'Inspiration et leurs panneaux, sur les cinq tailles d'écran.
void main() {
  setUpAll(polices);
  final choix = Platform.environment['SOZO_TAILLE'];
  for (final (n, taille, haut, bas, texte) in tailles) {
    if (choix != null && choix != n) continue;
    testWidgets('Inspiration, $n', (t) async {
      final s = t.ensureSemantics();
      await t.ouvrir(
        garde: {
          ...naomi,
          'vus': ['fil'],
        },
        taille: taille,
        haut: haut,
        bas: bas,
        texte: texte,
      );
      await t.attendre(3200);
      await t.tap(bouton('Inspiration'));
      await t.attendre(200);
      TexteCourt ici() => t.state<PileState>(find.byType(Pile)).ici!;
      final vus = <String>{};
      for (var i = 0; i < 27; i++) {
        await t.images();
        await t.attendre(800);
        expect(vus.add(ici().id), true, reason: 'deux fois ${ici().id}');
        await photo(t, '$n-i-${ici().id}');
        if (const {'pensee', 'matin', 'inquiet'}.contains(ici().id)) {
          await t.tap(bouton('Partager').hitTestable().last);
          await t.attendre(500);
          await t.images();
          await photo(t, '$n-p-${ici().id}');
          if (i == 0) {
            await t.ensureVisible(bouton('Signaler'));
            await t.tap(bouton('Signaler'));
            await t.attendre(700);
            await photo(t, '$n-p-signaler');
          }
          await t.tap(bouton('Fermer').last);
          await t.attendre(500);
        }
        if (ici().id == 'temoin') {
          await t.tap(bouton('Lire son histoire').hitTestable());
          await t.attendre(500);
          await photo(t, '$n-p-histoire');
          await t.tap(bouton('Fermer').last);
          await t.attendre(500);
        }
        await t.fling(find.byType(Pile), Offset(0, -taille.height * .4), 1500);
        await t.attendre(700);
      }
      s.dispose();
    });
  }
}
