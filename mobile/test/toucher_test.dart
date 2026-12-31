import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show BottomSheet;
import 'package:sozo/ecrans/ecriture/ecran_ecriture.dart';
import 'package:sozo/ecrans/plume/carte.dart';
import 'package:sozo/noyau/style/elements.dart';

import 'ecriture_test.dart' show aMoi, textesAMoi;
import 'outils.dart';

/// Touche chaque bouton de chaque écran, un par un, depuis une application neuve. Aucun ne doit planter ni rester sans effet.
/// SOZO_DEPART choisit un seul point de départ ; SOZO_RAPPORT, un fichier où écrire ce que chaque bouton a fait.
const _departs = {
  'accueil': <String>[],
  'inspiration': ['Inspiration'],
  'plume': ['Plume, écrire'],
  'notes': ['Notes'],
  'profil': ['Mon profil'],
  'editeur': ['Plume, écrire', _carte],
  'entree': <String>[],
};

/// La première œuvre de la liste.
const _carte = '(la première œuvre)';

/// Les cinq menus : chacun a son propre départ.
const _menus = {'Accueil', 'Inspiration', 'Plume, écrire', 'Notes', 'Mon profil'};

/// Un nombre, un titre entre guillemets : le même bouton.
String _nette(String s) => s.replaceAll(RegExp(r'\d+'), '#').replaceAll(RegExp('«[^»]*»'), '«»');

extension on WidgetTester {
  List<Appui> get boutons => [
    for (final e in find.byType(Appui).hitTestable().evaluate())
      if ((e.widget as Appui).quand != null) e.widget as Appui,
  ];

  /// Ce qu'on voit : les mots, les boutons, ceux qui sont choisis.
  String get vue => [
    for (final e in find.byType(RichText).hitTestable(at: Alignment.center).evaluate()) (e.widget as RichText).text.toPlainText(),
    for (final a in boutons) '${a.nom}${a.choisi}',
    for (final e in find.byType(Scrollable).evaluate()) '${((e as StatefulElement).state as ScrollableState).position.pixels.round()}',
    '${testTextInput.isVisible}',
  ].join('|');

  String get lieu {
    final feuille = find.byType(BottomSheet).evaluate();
    if (feuille.isNotEmpty) {
      final t = find.descendant(of: find.byType(BottomSheet).last, matching: find.byType(RichText)).evaluate();
      return 'panneau ${t.isEmpty ? '' : _nette((t.first.widget as RichText).text.toPlainText())}';
    }
    return find.byType(EcranEcriture).evaluate().isNotEmpty ? 'éditeur' : 'page';
  }

  Future<bool> appuyer(String nom) async {
    if (nom == _carte) {
      await tap(find.byType(CarteOeuvre).first);
      await attendre(600, pas: 100);
      return true;
    }
    final partage = lieu == 'panneau PARTAGER';
    final f = find.byWidgetPredicate((w) => w is Appui && w.nom == nom && w.quand != null).hitTestable();
    if (f.evaluate().isEmpty) return false;
    await tap(f.first);
    // L'image à partager se dessine pour de vrai.
    for (var i = 0; i < 3 && partage; i++) {
      await pump();
      await runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    }
    await attendre(500, pas: 100);
    return true;
  }
}

void main() {
  setUpAll(polices);
  final voulu = Platform.environment['SOZO_DEPART'], rapport = Platform.environment['SOZO_RAPPORT'];

  for (final MapEntry(key: nom, value: depart) in _departs.entries) {
    if (voulu != null && voulu != nom) continue;
    testWidgets('Chaque bouton fait quelque chose : $nom', (t) async {
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
      final lignes = <String>[], morts = <String>[], touches = <String>{};
      late MemoireEssai m;
      Future<bool> aller(List<String> chemin) async {
        message.value = null;
        m = await t.ouvrir(
          garde: nom == 'entree' ? const {'vuIntro': true} : {...naomi, 'jour': '2026-12-30', 'oeuvres': nom == 'editeur' ? aMoi() : const <String, dynamic>{}},
          textes: nom == 'editeur' ? textesAMoi : const {},
          taille: Size(360, nom == 'entree' || nom == 'inspiration' ? 820 : 2600),
          calme: true,
        );
        await t.attendre(nom == 'entree' ? 5600 : 2600, pas: 200);
        for (final c in chemin) {
          if (!await t.appuyer(c)) return false;
        }
        return true;
      }

      final file = <List<String>>[depart];
      while (file.isNotEmpty) {
        final chemin = file.removeAt(0);
        if (!await aller(chemin)) {
          lignes.add('? ${chemin.join(' > ')}');
          continue;
        }
        // L'éditeur a son propre départ : les autres s'arrêtent à sa porte.
        if ((nom == 'editeur') != find.byType(EcranEcriture, skipOffstage: false).evaluate().isNotEmpty) continue;
        final lieu = t.lieu;
        final ici = {
          for (final a in t.boutons)
            if ((lieu != 'page' || nom == 'entree' || !_menus.contains(a.nom)) && touches.add('$lieu/${_nette(a.nom)}')) a.nom: a.choisi,
        };
        var propre = true;
        for (final MapEntry(key: b, value: choisi) in ici.entries) {
          if (!propre && !await aller(chemin)) break;
          message.value = null;
          await t.pump();
          final avant = t.vue,
              garde = '${m.garde}',
              dehors = '${m.adresses.length}${m.partages.length}${m.photos.length}${m.fichiers.length}${m.gardees.length}';
          propre = false;
          if (!await t.appuyer(b)) {
            lignes.add('? $lieu / $b');
            continue;
          }
          expect(t.takeException(), null, reason: '${chemin.join(' > ')} > $b');
          final dit = message.value?.texte, change = t.vue != avant;
          final effet =
              change ||
              garde != '${m.garde}' ||
              dit != null ||
              dehors != '${m.adresses.length}${m.partages.length}${m.photos.length}${m.fichiers.length}${m.gardees.length}';
          lignes.add('${effet ? ' ' : '✗'} $lieu / $b${choisi == true ? ' (choisi)' : ''}${dit == null ? '' : ' → $dit'}');
          if (!effet && choisi != true) morts.add('$lieu / $b');
          if (change && chemin.length < depart.length + 4) file.add([...chemin, b]);
        }
      }
      if (rapport != null) File('$rapport-$nom.txt').writeAsStringSync(lignes.join('\n'));
      message.value = null;
      await t.pumpWidget(const SizedBox());
      await t.attendre(5400, pas: 200);
      expect(morts, isEmpty);
      expect(touches.length, greaterThan(3), reason: 'le parcours n’a pas démarré');
    }, timeout: const Timeout(Duration(minutes: 8)));
  }
}
