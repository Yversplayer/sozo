import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sozo/donnees/textes.dart';
import 'package:sozo/ecrans/accueil/ecran_accueil.dart';
import 'package:sozo/ecrans/inspiration/affiche.dart';
import 'package:sozo/ecrans/inspiration/fil.dart';
import 'package:sozo/ecrans/inspiration/pile.dart';
import 'package:sozo/noyau/etat.dart';
import 'package:sozo/noyau/style/affiche.dart';

import 'outils.dart';

const _dedans = {
  ...naomi,
  'vus': ['fil', 'garde'],
};

extension on WidgetTester {
  PileState get pile => state<PileState>(find.byType(Pile).last);
  String get ici => pile.ici!.id;

  /// Un geste vers le haut, vif, qui part du milieu.
  Future<void> glisser([int fois = 1]) async {
    for (var i = 0; i < fois; i++) {
      await fling(find.byType(Pile).last, const Offset(0, -260), 1600);
      await attendre(700);
    }
  }

  Future<MemoireEssai> inspiration({Map<String, dynamic> garde = _dedans, bool calme = false}) async {
    final m = await ouvrir(garde: garde, calme: calme);
    await attendre(3200);
    await tap(bouton('Inspiration'));
    await attendre(900);
    return m;
  }

  Future<void> toucher(String nom) async {
    await tap(bouton(nom).hitTestable().last);
    await attendre(600);
  }
}

Set<String> _liste(MemoireEssai m, String nom) => Etat.lu(m.garde).liste(nom);

void main() {
  setUpAll(polices);

  group('l’ordre des textes', () {
    test('la pensée, le témoignage, puis l’équipe ; jamais deux voisines de la même couleur', () {
      for (final e in [
        const Etat(),
        const Etat(
          textes: {
            'aimes': {'inquiet', 'paix'},
            'gardes': {'priere'},
          },
        ),
        const Etat(
          textes: {
            'caches': {'guerir', 'voler'},
            'bloques': {'samuel'},
          },
        ),
      ]) {
        final f = Fil(() => e), l = [...f.debut(), ...f.suite(80)];
        expect([l[0].id, l[1].id], ['pensee', 'temoin']);
        for (var i = 1; i < l.length; i++) {
          expect(l[i].couleur == l[i - 1].couleur, false, reason: '${l[i - 1].id} puis ${l[i].id}');
        }
        expect(l.where((p) => !visible(p, e)), isEmpty);
        expect(l.skip(2).take(20).map((p) => p.id).toSet().length, 20, reason: 'un texte revient trop tôt');
      }
    });

    test('ce qu’on aime vient plus tôt, avec une découverte sur trois', () {
      const e = Etat(
        textes: {
          'gardes': {'priere'},
        },
      );
      final f = Fil(() => e), l = [...f.debut(), ...f.suite(6)].skip(2).toList();
      final sujet = publications.firstWhere((p) => p.id == 'priere').sujet;
      final combien = publications.where((p) => p.sujet == sujet).length;
      expect(l.take(4).where((p) => p.sujet == sujet).length, greaterThanOrEqualTo(combien > 2 ? 2 : combien));
      expect(l.any((p) => p.sujet != sujet), true);
    });

    test('tout caché : le fil s’arrête sans se bloquer', () {
      final e = Etat(
        textes: {
          'bloques': {...gens.keys},
        },
      );
      expect(Fil(() => e).debut(), isEmpty);
    });
  });

  testWidgets('un geste, un texte ; ni recherche, ni commentaire, ni nombre', (t) async {
    final s = t.ensureSemantics();
    await t.inspiration();
    expect(t.ici, 'pensee');
    for (final rien in ['Rechercher', 'Notifications', 'Commenter', 'Retour', 'Écouter']) {
      expect(bouton(rien).hitTestable(), findsNothing, reason: rien);
    }
    await t.glisser();
    expect(t.ici, 'temoin');
    // Le plus fort des gestes n'en saute pas un.
    await t.fling(find.byType(Pile), const Offset(0, -500), 9000);
    await t.attendre(900);
    expect(t.ici, 'main');
    // La page se pose vite : tant qu'elle glisse, un toucher serait perdu.
    for (final v in [600.0, 1600.0, 5000.0]) {
      await t.fling(find.byType(Pile), Offset(0, v > 1000 && v < 2000 ? 200 : -200), v);
      var ms = 0;
      while (t.state<ScrollableState>(find.descendant(of: find.byType(Pile), matching: find.byType(Scrollable))).position.isScrollingNotifier.value) {
        await t.pump(const Duration(milliseconds: 10));
        ms += 10;
      }
      expect(ms, lessThan(560), reason: 'à $v');
    }
    await t.fling(find.byType(Pile), const Offset(0, 200), 1600);
    await t.attendre(700);
    expect(t.ici, 'main');
    // Un petit geste hésitant revient à sa place.
    await t.drag(find.byType(Pile), const Offset(0, -60));
    await t.attendre(700);
    expect(t.ici, 'main');
    await t.fling(find.byType(Pile), const Offset(0, 260), 1600);
    await t.attendre(700);
    expect(t.ici, 'temoin');
    s.dispose();
  });

  testWidgets('J’aime et Favori restent, même après avoir fermé', (t) async {
    final s = t.ensureSemantics();
    final m = await t.inspiration(
      garde: {
        ...naomi,
        'vus': ['fil'],
      },
    );
    final avant = t.getRect(bouton('Favori').hitTestable());
    await t.toucher('Favori');
    expect(dit('Gardé. Vous le retrouverez dans Notes.'), findsOneWidget);
    expect(t.getRect(bouton('Favori').hitTestable()), avant);
    await t.toucher('J’aime');
    expect(_liste(m, 'gardes'), {'pensee'});
    expect(_liste(m, 'aimes'), {'pensee'});
    await t.attendre(3500);
    await t.glisser();
    await t.toucher('Favori');
    expect(find.textContaining('Gardé'), findsNothing, reason: 'dit une seule fois');
    expect(_liste(m, 'gardes'), {'pensee', 'temoin'});
    await t.toucher('Favori');
    expect(_liste(m, 'gardes'), {'pensee'});
    // On ferme, on rouvre.
    await t.inspiration(garde: m.garde);
    expect(
      t.getSemantics(bouton('Favori').hitTestable()),
      matchesSemantics(label: 'Favori', isButton: true, isSelected: true, hasSelectedState: true, hasEnabledState: true, isEnabled: true, hasTapAction: true),
    );
    s.dispose();
  });

  testWidgets('on retrouve sa place, et retoucher l’onglet remonte', (t) async {
    final s = t.ensureSemantics();
    await t.inspiration();
    await t.glisser(3);
    final la = t.ici;
    await t.toucher('Notes');
    await t.toucher('Inspiration');
    expect(t.ici, la);
    await t.toucher('Inspiration');
    await t.attendre(600);
    expect(t.ici, 'pensee');
    s.dispose();
  });

  testWidgets('signaler : parti tout de suite, Annuler le ramène, et il ne revient plus', (t) async {
    final s = t.ensureSemantics();
    final m = await t.inspiration();
    await t.glisser(2);
    expect(t.ici, 'main');
    Future<void> signaler() async {
      await t.toucher('Partager');
      await t.toucher('Signaler');
      await t.toucher('Propos blessants');
      await t.attendre(400);
    }

    await signaler();
    expect(t.ici, 'inquiet');
    expect(_liste(m, 'caches'), {'main'});
    await t.toucher('Annuler');
    expect(t.ici, 'main');
    expect(_liste(m, 'caches'), isEmpty);
    await signaler();
    await t.attendre(5200);
    expect(bouton('Annuler'), findsNothing);
    await t.fling(find.byType(Pile), const Offset(0, 260), 1600);
    await t.attendre(700);
    expect(t.ici, 'temoin');
    await t.inspiration(garde: m.garde);
    await t.glisser(2);
    expect(t.ici, 'inquiet');
    s.dispose();
  });

  testWidgets('bloquer : tous ses textes partent, partout', (t) async {
    final s = t.ensureSemantics();
    final m = await t.inspiration();
    await t.toucher('Partager');
    expect(bouton('Bloquer'), findsNothing, reason: 'on ne bloque pas SŌZŌ');
    await t.toucher('Fermer');
    await t.glisser(2);
    await t.toucher('Partager');
    await t.toucher('Bloquer');
    await t.attendre(400);
    expect(dit('Compte bloqué.'), findsOneWidget);
    expect(t.ici, 'inquiet');
    expect(_liste(m, 'bloques'), {'joel'});
    await t.toucher('Accueil');
    await t.drag(find.byType(EcranAccueil), const Offset(0, -3000));
    await t.attendre(400);
    await t.drag(find.bySemanticsLabel(RegExp('^Pensée, Samuel Ilunga')), const Offset(-600, 0));
    await t.attendre(300);
    expect(find.bySemanticsLabel(RegExp('^Extrait, David Mukendi')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('La foi n’efface')), findsNothing);
    await t.tap(bouton('Annuler'));
    await t.attendre(600);
    await t.drag(find.bySemanticsLabel(RegExp('^Extrait, David Mukendi')), const Offset(-600, 0));
    await t.attendre(300);
    expect(find.bySemanticsLabel(RegExp('La foi n’efface')), findsOneWidget);
    await t.attendre(5200);
    s.dispose();
  });

  testWidgets('partager : chaque ligne fait ce qu’elle dit', (t) async {
    final s = t.ensureSemantics();
    String? copie;
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (c) async {
      if (c.method == 'Clipboard.setData') copie = (c.arguments as Map)['text'] as String;
      return null;
    });
    final m = await t.inspiration();
    await t.glisser();
    const texte = 'Béatrice K. (exemple)';
    await t.toucher('Partager');
    await t.toucher('WhatsApp');
    expect(m.partages.single.$1, endsWith(texte));
    expect(m.partages.single.$3, true);
    await t.toucher('Partager');
    await t.toucher('Copier le texte');
    expect(copie, endsWith(texte));
    expect(dit('Texte copié.'), findsOneWidget);
    await t.toucher('Partager');
    await t.toucher('Copier le lien');
    expect(find.textContaining('en ligne'), findsOneWidget, reason: 'pas de faux lien');
    for (final ligne in ['Image', 'Applications']) {
      await t.toucher('Partager');
      await t.tap(bouton(ligne).hitTestable().last);
      for (var i = 0; i < 6; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
        await t.attendre(200);
      }
    }
    final i = m.photos.single;
    // L'en-tête d'une image PNG porte sa taille : 1080 sur 1920.
    expect([ByteData.sublistView(i).getUint32(16), ByteData.sublistView(i).getUint32(20)], [1080, 1920]);
    expect(m.partages.last.$2!.length, i.length);
    m.whatsapp = false;
    await t.toucher('Partager');
    await t.toucher('WhatsApp');
    expect(find.textContaining('WhatsApp n’est pas'), findsOneWidget);
    // Le panneau se ferme aussi en le tirant vers le bas.
    await t.attendre(3500);
    await t.toucher('Partager');
    await t.drag(bouton('Fermer').last, const Offset(0, 420));
    await t.attendre(600);
    expect(bouton('Copier le texte'), findsNothing);
    s.dispose();
  });

  testWidgets('le témoignage : un exemple, marqué comme tel, et son histoire', (t) async {
    final s = t.ensureSemantics();
    await t.inspiration();
    await t.glisser();
    expect(dit('Exemple'), findsWidgets);
    await t.toucher('Lire son histoire');
    expect(find.textContaining(temoin.recit!.first.substring(0, 12)), findsOneWidget);
    expect(dit('Exemple').hitTestable(), findsOneWidget);
    s.dispose();
  });

  testWidgets('de l’accueil : la carte devient l’affiche, les petites s’ouvrent', (t) async {
    final s = t.ensureSemantics();
    await t.ouvrir(garde: _dedans);
    await t.attendre(3200);
    await t.drag(find.byType(EcranAccueil), const Offset(0, -3000));
    await t.attendre(400);
    final silence = find.bySemanticsLabel(RegExp('^Pensée, Samuel Ilunga'));
    await t.ensureVisible(silence);
    await t.attendre(100);
    await t.tap(silence);
    await t.attendre(700);
    expect(t.ici, 'paix');
    expect(bouton('Retour'), findsOneWidget);
    await t.glisser();
    expect(t.ici, 'matin');
    await t.toucher('Favori');
    await t.toucher('Retour');
    expect(find.byType(Pile), findsNothing);
    final carte = find.bySemanticsLabel(RegExp('^Pensée du jour : '));
    await t.ensureVisible(carte);
    await t.attendre(100);
    await t.tap(carte);
    await t.attendre(200);
    expect(find.byType(Affiche), findsWidgets);
    await t.attendre(400);
    expect(t.ici, 'pensee');
    expect(find.byType(EcranAccueil).hitTestable(), findsNothing);
    // Et la carte se partage sans s'ouvrir.
    await t.toucher('Accueil');
    await t.tap(bouton('Partager').hitTestable());
    await t.attendre(600);
    expect(bouton('Copier le texte'), findsOneWidget);
    s.dispose();
  });

  testWidgets('la première fois, la page se soulève, une seule fois', (t) async {
    final s = t.ensureSemantics();
    double haut() => t.getTopLeft(find.byType(Affiche).first).dy;
    final m = await t.inspiration(garde: naomi);
    var max = 0.0;
    for (var i = 0; i < 50; i++) {
      await t.pump(const Duration(milliseconds: 50));
      if (-haut() > max) max = -haut();
    }
    expect(max, closeTo(74, 3));
    expect(haut(), 0);
    expect(t.ici, 'pensee');
    expect(Etat.lu(m.garde).vus, contains('fil'));
    s.dispose();
  });

  testWidgets('sans mouvement : tout est là tout de suite', (t) async {
    final s = t.ensureSemantics();
    await t.inspiration(garde: naomi, calme: true);
    await t.attendre(2000);
    expect(t.getTopLeft(find.byType(Affiche).first).dy, 0);
    await t.glisser();
    expect(t.ici, 'temoin');
    s.dispose();
  });

  test('un vieux souvenir, ou un souvenir abîmé, n’empêche pas d’ouvrir', () {
    expect(Etat.lu(naomi).textes, isEmpty);
    expect(Etat.lu({...naomi, 'textes': 3, 'vus': 'x'}).vus, isEmpty);
    expect(
      Etat.lu({
        ...naomi,
        'textes': {
          'aimes': 'x',
          'gardes': ['mer', 4],
        },
      }).liste('gardes'),
      {'mer'},
    );
  });

  test('chaque verset est mot pour mot celui de la Bible du projet', () {
    const livres = {'Psaume': '19', 'Ésaïe': '23', 'Matthieu': '40'};
    for (final p in [pensee, ...publications.where((p) => p.genre == 'Verset')]) {
      final r = RegExp(r'^(\D+) (\d+)\.(\d+)$').firstMatch(p.source!)!;
      final bible = jsonDecode(File('../app/bible/${livres[r[1]]}.json').readAsStringSync()) as List;
      final verset = (bible[int.parse(r[2]!) - 1] as List)[int.parse(r[3]!) - 1] as String;
      final texte = p.texte.replaceAll(RegExp(r'\.$'), '');
      expect(verset.toLowerCase(), contains(texte.toLowerCase()), reason: p.source);
    }
  });

  test('chaque texte tient dans ses couleurs et a de quoi être signé', () {
    for (final p in [pensee, temoin, ...publications]) {
      expect(gens.containsKey(p.de), true, reason: p.id);
      if (gens[p.de]!.qui != null) expect(p.source, isNotNull, reason: 'une citation sans source : ${p.id}');
      if (p.mise == Mise.portrait) expect(gens[p.de]!.photo, isNotNull, reason: p.id);
    }
  });
}
