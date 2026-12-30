import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sozo/application.dart';
import 'package:sozo/ecrans/entree/verre.dart';
import 'package:sozo/noyau/etat.dart';
import 'package:sozo/noyau/memoire.dart';

/// Les vraies polices : sans elles, un essai mesure des carrés.
Future<void> polices() async {
  Future<ByteData> lire(String f) async => ByteData.sublistView(await File('assets/polices/$f.ttf').readAsBytes());
  await (FontLoader('Archivo')..addFont(lire('Archivo'))).load();
  await (FontLoader('Literata')
        ..addFont(lire('Literata'))
        ..addFont(lire('Literata-Italic')))
      .load();
}

/// Retient ce que l'application garde, comme le ferait le téléphone.
class MemoireEssai extends Memoire {
  Map<String, dynamic> garde = {};
  final adresses = <String>[];

  @override
  Future<Map<String, dynamic>> lire() async => garde;
  @override
  Future<void> garder(Map<String, dynamic> m) async => garde = m;
  @override
  Future<bool> ecrireA(String adresse) async {
    adresses.add(adresse);
    return true;
  }
}

const naomi = {'nom': 'Naomi Kalala', 'email': 'naomi@exemple.cd', 'ouvert': true, 'vuIntro': true, 'favoris': <String>[]};

extension Aides on WidgetTester {
  /// Ouvre l'application comme au premier jour, ou avec ce que le téléphone a gardé.
  Future<MemoireEssai> ouvrir({
    Map<String, dynamic> garde = const {},
    Size taille = const Size(360, 820),
    double haut = 36,
    double bas = 0,
    double texte = 1,
    bool calme = false,
    int heure = 9,
    int jour = 30,
    DateTime Function()? horloge,
  }) async {
    final m = MemoireEssai()..garde = garde;
    view
      ..devicePixelRatio = 2
      ..physicalSize = taille * 2
      ..padding = FakeViewPadding(top: haut * 2, bottom: bas * 2)
      ..viewPadding = FakeViewPadding(top: haut * 2, bottom: bas * 2);
    platformDispatcher
      ..textScaleFactorTestValue = texte
      ..accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: calme);
    addTearDown(view.reset);
    addTearDown(platformDispatcher.clearAllTestValues);
    await runAsync(ImagesVerre.charger);
    await pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          departProvider.overrideWithValue(Etat.lu(garde)),
          memoireProvider.overrideWithValue(m),
          maintenantProvider.overrideWithValue(horloge ?? () => DateTime(2026, 12, jour, heure)),
        ],
        child: const ApplicationSozo(),
      ),
    );
    await images();
    return m;
  }

  /// Laisse le temps aux images de se décoder.
  Future<void> images() async {
    for (var i = 0; i < 2; i++) {
      await runAsync(() async {
        final racine = element(find.byType(ApplicationSozo));
        for (final n in ['ovale', 'vague', 'plume']) {
          await precacheImage(AssetImage('assets/logo/$n.png'), racine);
        }
        for (final e in find.byType(Image, skipOffstage: false).evaluate().toList()) {
          await precacheImage((e.widget as Image).image, e);
        }
      });
      await pump();
    }
  }

  Future<void> attendre(int ms, {int pas = 50}) async {
    for (var t = 0; t < ms; t += pas) {
      await pump(Duration(milliseconds: pas));
    }
  }

  void clavier(double h) => view.viewInsets = FakeViewPadding(bottom: h * 2);
}

Finder bouton(String nom) => find.bySemanticsLabel(nom);
Finder dit(String t) => find.text(t, findRichText: true);
