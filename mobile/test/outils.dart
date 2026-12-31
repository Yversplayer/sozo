import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sozo/application.dart';
import 'package:sozo/donnees/textes.dart';
import 'package:sozo/ecrans/entree/verre.dart';
import 'package:sozo/ecrans/inspiration/affiche.dart';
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

  /// Ce qui est parti vers une autre application : le texte, l'image, et si c'était WhatsApp.
  final partages = <(String, Uint8List?, bool)>[];
  final photos = <Uint8List>[];
  bool whatsapp = true;

  /// La photo que la personne choisirait : un nom, rien si elle renonce, ou une image qui ne s'ouvre pas.
  String? photoChoisie;
  bool illisible = false;
  final gardees = <List<String>>[];

  @override
  Future<String?> choisirPhoto({required List<String> garder}) async {
    gardees.add(garder);
    if (illisible) throw PlatformException(code: 'photo');
    return photoChoisie;
  }

  @override
  Future<Map<String, dynamic>> lire() async => garde;
  @override
  Future<void> garder(Map<String, dynamic> m) async => garde = m;
  @override
  Future<bool> ecrireA(String adresse) async {
    adresses.add(adresse);
    return true;
  }

  @override
  Future<bool> partager(String texte, {Uint8List? image, bool whatsapp = false}) async {
    if (whatsapp && !this.whatsapp) return false;
    partages.add((texte, image, whatsapp));
    return true;
  }

  /// Les textes écrits, par « œuvre/chapitre ». [plein] : le téléphone n'a plus de place.
  Map<String, String> textes = {};
  bool plein = false;
  int ecritures = 0;

  @override
  Future<String?> lireTexte(String oeuvre, String chapitre) async => textes['$oeuvre/$chapitre'];

  @override
  Future<void> garderTexte(String oeuvre, String chapitre, String texte) async {
    if (plein) throw PlatformException(code: 'texte');
    ecritures++;
    textes['$oeuvre/$chapitre'] = texte;
  }

  @override
  Future<void> effacerTextes() async => textes.clear();

  /// Les fichiers rangés dans le téléphone, et si les photos copiées ont été retirées.
  final fichiers = <(String, String)>[];
  bool photosEffacees = false;

  @override
  Future<bool> garderFichier(String nom, String texte) async {
    fichiers.add((nom, texte));
    return true;
  }

  @override
  Future<void> effacerPhotos() async => photosEffacees = true;

  @override
  Future<bool> garderImage(Uint8List image) async {
    photos.add(image);
    return true;
  }
}

const naomi = {'nom': 'Naomi Kalala', 'email': 'naomi@exemple.cd', 'ouvert': true, 'vuIntro': true, 'favoris': <String>[]};

extension Aides on WidgetTester {
  /// Fait défiler jusqu'à lui s'il ne se touche pas déjà : au milieu, loin des bandes qui restent en haut et en bas.
  Future<void> amener(Finder f) async {
    if (f.hitTestable().evaluate().isNotEmpty) return;
    await Scrollable.ensureVisible(element(f.last), alignment: .5);
    await pump();
  }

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
    Map<String, String> textes = const {},
  }) async {
    final m = MemoireEssai()
      ..garde = garde
      ..textes = {...textes};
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
        // Une photo demandée par l'application pendant un essai n'arriverait jamais : on les a toutes d'avance.
        for (final p in [pensee, temoin, ...publications]) {
          if (photoDe(p) case final c?) await precacheImage(c.image, racine);
        }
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

/// Avec SOZO_IMAGES=un dossier, l'écran y est écrit pour être regardé. Dans tous les cas, rien ne doit déborder.
Future<void> photo(WidgetTester t, String nom) async {
  expect(t.takeException(), null, reason: nom);
  final dossier = Platform.environment['SOZO_IMAGES'];
  if (dossier == null) return;
  await t.runAsync(() async {
    final couche = t.binding.rootElement!.renderObject! as RenderView;
    final im = await (couche.debugLayer! as OffsetLayer).toImage(Offset.zero & couche.size * 2);
    final octets = await im.toByteData(format: ui.ImageByteFormat.png);
    await File('$dossier/$nom.png').writeAsBytes(octets!.buffer.asUint8List());
  });
}

const tailles = [
  ('360', Size(360, 820), 36.0, 0.0, 1.0),
  ('redmi', Size(360, 820), 40.0, 47.0, 1.0),
  ('320', Size(320, 568), 24.0, 0.0, 1.0),
  ('430', Size(430, 932), 59.0, 34.0, 1.0),
  ('grand', Size(360, 820), 40.0, 47.0, 2.0),
];
