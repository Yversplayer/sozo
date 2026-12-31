import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sozo/ecrans/inspiration/pile.dart';
import 'package:sozo/noyau/style/affiche.dart';

import 'outils.dart';

/// L'image que reçoit la personne à qui l'on partage : une par mise en page.
void main() {
  setUpAll(polices);
  testWidgets('l’image partagée', (t) async {
    final s = t.ensureSemantics();
    final m = await t.ouvrir(
      garde: {
        ...naomi,
        'vus': ['fil'],
      },
    );
    await t.attendre(3200);
    await t.tap(bouton('Inspiration'));
    await t.attendre(900);
    final dossier = Platform.environment['SOZO_IMAGES'];
    for (var i = 0; i < 12; i++) {
      final TexteCourt p = t.state<PileState>(find.byType(Pile)).ici!;
      if (const {'pensee', 'temoin', 'main', 'inquiet', 'retard', 'matin', 'guerir', 'pain', 'portee'}.contains(p.id)) {
        await t.tap(bouton('Partager').hitTestable().last);
        await t.attendre(500);
        await t.tap(bouton('Image').hitTestable().last);
        for (var j = 0; j < 5; j++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
          await t.attendre(150);
        }
        expect(t.takeException(), null, reason: p.id);
        if (dossier != null) File('$dossier/partage-${p.id}.png').writeAsBytesSync(m.photos.last);
      }
      await t.fling(find.byType(Pile), const Offset(0, -260), 1600);
      await t.attendre(700);
    }
    expect(m.photos.length, greaterThan(6));
    s.dispose();
  });
}
