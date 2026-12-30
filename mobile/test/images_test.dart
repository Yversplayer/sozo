import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sozo/application.dart';
import 'package:sozo/ecrans/accueil/ecran_accueil.dart';

import 'outils.dart';

/// Chaque écran, sur les tailles de téléphone qui comptent. Rien ne doit déborder.
/// Avec SOZO_IMAGES=un dossier, les images y sont écrites pour être regardées.
void main() {
  setUpAll(polices);
  final dossier = Platform.environment['SOZO_IMAGES'];

  Future<void> photo(WidgetTester t, String nom) async {
    expect(t.takeException(), null, reason: nom);
    if (dossier == null) return;
    await t.runAsync(() async {
      final couche = t.binding.rootElement!.renderObject! as RenderView;
      final im = await (couche.debugLayer! as OffsetLayer).toImage(Offset.zero & couche.size * 2);
      final octets = await im.toByteData(format: ui.ImageByteFormat.png);
      await File('$dossier/$nom.png').writeAsBytes(octets!.buffer.asUint8List());
    });
  }

  Finder champ(int i) => find.byType(EditableText).at(i);

  Future<void> tour(WidgetTester t, String n, {required Size taille, double haut = 36, double bas = 0, double texte = 1}) async {
    final s = t.ensureSemantics();
    Future<void> ouvrir(Map<String, dynamic> g, {int heure = 9}) => t.ouvrir(garde: g, heure: heure, taille: taille, haut: haut, bas: bas, texte: texte);
    await ouvrir({});
    await t.attendre(700);
    await photo(t, '$n-01-intro-debut');
    await t.attendre(1700);
    await photo(t, '$n-02-intro');
    await t.attendre(700);
    await photo(t, '$n-03-vague');
    await t.attendre(2000);
    await photo(t, '$n-04-inscription');
    t.clavier(268);
    await t.tap(champ(2));
    await t.attendre(400);
    await photo(t, '$n-05-inscription-clavier');
    t.clavier(0);
    await t.enterText(champ(2), 'Naomi Kalala');
    await t.enterText(champ(3), 'naomi@exemple.cd');
    await t.attendre(400);
    await t.ensureVisible(bouton('Suivant'));
    await t.tap(bouton('Suivant'));
    await t.attendre(500);
    await t.ensureVisible(bouton('Créer mon compte'));
    await t.tap(bouton('Créer mon compte'));
    await t.attendre(500);
    await photo(t, '$n-06-mot-de-passe-erreur');
    await t.ensureVisible(bouton('Proposer un mot de passe'));
    await t.tap(bouton('Proposer un mot de passe'));
    final coche = find.bySemanticsLabel('J’accepte les conditions et la confidentialité');
    await t.ensureVisible(coche);
    await t.tap(coche);
    await t.attendre(500);
    await photo(t, '$n-07-mot-de-passe');
    await t.ensureVisible(bouton('Créer mon compte'));
    await t.tap(bouton('Créer mon compte'));
    await t.attendre(1000);
    await photo(t, '$n-08-bienvenue');
    await t.images();
    await t.tap(bouton('Entrer'));
    await t.attendre(420);
    await photo(t, '$n-09-croix');
    await t.attendre(900);
    await t.images();
    await photo(t, '$n-10-accueil');
    await t.drag(find.byType(EcranAccueil), Offset(0, -taille.height * .7));
    await t.attendre(400);
    await t.images();
    await photo(t, '$n-11-accueil-milieu');
    await t.drag(find.byType(EcranAccueil), const Offset(0, -3000));
    await t.attendre(400);
    await t.images();
    await photo(t, '$n-12-accueil-bas');
    for (final (i, m) in ['Inspiration', 'Plume, écrire', 'Notes', 'Mon profil'].indexed) {
      await t.tap(bouton(m).last);
      await t.attendre(500);
      await t.images();
      await photo(t, '$n-${13 + i}-menu');
    }
    await ouvrir(naomi);
    await t.attendre(1300);
    await photo(t, '$n-17-bonjour');
    await t.attendre(650);
    await photo(t, '$n-18-bonjour-pli');
    await ouvrir({...naomi, 'jour': '2026-12-30'});
    await t.attendre(1300);
    await photo(t, '$n-21-retour');
    for (final (i, jour, heure) in [(22, '2026-12-30', 9), (23, '', 14), (24, '', 20)]) {
      await ouvrir({...naomi, 'ouvert': false, 'jour': jour}, heure: heure);
      await t.attendre(900);
      await photo(t, '$n-$i-connexion');
    }
    await ouvrir({...naomi, 'ouvert': false});
    await t.attendre(900);
    await photo(t, '$n-19-connexion');
    await t.tap(bouton('S’inscrire'));
    await t.attendre(600);
    await photo(t, '$n-20-vague');
    s.dispose();
    expect(find.byType(ApplicationSozo), findsOneWidget);
  }

  final choix = Platform.environment['SOZO_TAILLE'];
  for (final (n, taille, haut, bas, texte) in const [
    ('360', Size(360, 820), 36.0, 0.0, 1.0),
    ('redmi', Size(360, 820), 40.0, 47.0, 1.0),
    ('320', Size(320, 568), 24.0, 0.0, 1.0),
    ('430', Size(430, 932), 59.0, 34.0, 1.0),
    ('grand', Size(360, 820), 40.0, 47.0, 2.0),
  ]) {
    if (choix != null && choix != n) continue;
    testWidgets('tous les écrans, $n', (t) => tour(t, n, taille: taille, haut: haut, bas: bas, texte: texte));
  }
}
