import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_quill/quill_delta.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sozo/donnees/manuscrit.dart';
import 'package:sozo/ecrans/ecriture/collage.dart';
import 'package:sozo/ecrans/ecriture/moteur.dart';

/// Un chapitre comme un vrai : un sous-titre, du gras, de l'italique, une liste, une citation, une séparation.
String chapitre() => jsonEncode([
  {'insert': 'La lampe du palier'},
  {
    'insert': '\n',
    'attributes': {'header': 2},
  },
  for (var i = 0; i < 6; i++) ...[
    {'insert': 'Personne n’avait touché à la '},
    {
      'insert': 'lampe',
      'attributes': {'bold': true},
    },
    {'insert': ' depuis l’hiver. Elle brûlait '},
    {
      'insert': 'encore',
      'attributes': {'italic': true},
    },
    {'insert': ', toute petite, au bout du couloir.\n'},
  ],
  {'insert': 'Le sel'},
  {
    'insert': '\n',
    'attributes': {'list': 'bullet'},
  },
  {'insert': 'Le pain'},
  {
    'insert': '\n',
    'attributes': {'list': 'bullet'},
  },
  {
    'insert': {separation: ''},
  },
  {'insert': '\nUne maison se souvient.'},
  {
    'insert': '\n',
    'attributes': {'blockquote': true},
  },
]);

/// Le même texte, quel que soit l’ordre où ses formes sont notées.
Object sens(String json) => Delta.fromJson(jsonDecode(json) as List<dynamic>);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Trois cents suites de gestes au hasard : tout annuler rend le premier texte, tout rétablir rend le dernier', () {
    for (var g = 0; g < 300; g++) {
      final r = Random(g), m = MoteurTexte(chapitre()), depart = m.json;
      for (var i = 0; i < 25; i++) {
        final l = m.texte.length - 1, de = r.nextInt(max(1, l)), n = min(1 + r.nextInt(80), max(0, l - de));
        m.choisir(de, r.nextBool() ? de + n : de);
        switch (r.nextInt(10)) {
          case 0 || 1:
            m.remplacer(de, 0, 'é');
          case 2:
            m.remplacer(de, n, '');
          case 3:
            m.remplacer(de, 0, '\n');
          case 4:
            m.remplacer(de, n, 'La nuit\nécoute.\n');
          case 5 || 6:
            m.former(Forme.values[r.nextInt(Forme.values.length)]);
          case 7:
            [m.separer, m.sansStyle, () => m.lier('https://exemple.org', mots: 'ici')][r.nextInt(3)]();
          case 8:
            m.annuler();
          default:
            m.retablir();
        }
      }
      final bout = m.json;
      var retires = 0;
      while (m.peutAnnuler) {
        retires++;
        m.annuler();
      }
      expect(sens(m.json), sens(depart), reason: 'suite $g');
      while (retires-- > 0) {
        m.retablir();
      }
      expect(sens(m.json), sens(bout), reason: 'suite $g');
      expect(sens(MoteurTexte(bout).json), sens(bout), reason: 'relire, suite $g');
      m.dispose();
    }
  });

  test('Annuler retire ce qui a été tapé d’affilée, pas une lettre', () {
    final m = MoteurTexte();
    for (final c in 'Il pleut sur le toit.'.split('')) {
      m.remplacer(m.curseur, 0, c);
    }
    m.annuler();
    expect(m.texte, '\n');
    m.retablir();
    expect(m.texte, 'Il pleut sur le toit.\n');
  });

  test('Effacer ne s’annule pas avec ce qu’on venait de taper', () {
    final m = MoteurTexte();
    for (final c in 'La nuit tombe'.split('')) {
      m.remplacer(m.curseur, 0, c);
    }
    for (var i = 0; i < 6; i++) {
      m.remplacer(m.curseur - 1, 1, '');
    }
    expect(m.texte, 'La nuit\n');
    m.annuler();
    expect(m.texte, 'La nuit tombe\n');
    m.annuler();
    expect(m.texte, '\n');
  });

  test('Une mise en forme s’annule seule', () {
    final m = MoteurTexte();
    m.remplacer(0, 0, 'Lumière');
    m
      ..choisir(0, 7)
      ..former(Forme.gras);
    expect(m.a(Forme.gras), true);
    m.remplacer(7, 0, ' !');
    m.annuler();
    expect(m.texte, 'Lumière\n');
    m.annuler();
    m.choisir(0, 7);
    expect((m.a(Forme.gras), m.texte), (false, 'Lumière\n'));
  });

  test('Chaque forme se met et se retire', () {
    for (final f in Forme.values.where((f) => f != Forme.gauche)) {
      final m = MoteurTexte(MoteurTexte.deTexte('Un mot\nUn autre'))..choisir(0, 6);
      m.former(f);
      expect(m.a(f), true, reason: '$f');
      expect(MoteurTexte(m.json).json, m.json);
      m.former(f.index > Forme.gauche.index ? Forme.gauche : f);
      expect(m.json, MoteurTexte.deTexte('Un mot\nUn autre'), reason: '$f');
    }
  });

  test('Le gras se demande avant d’écrire', () {
    final m = MoteurTexte()..former(Forme.gras);
    expect(m.a(Forme.gras), true);
    m.remplacer(0, 0, 'Fort');
    expect(jsonDecode(m.json), [
      {
        'insert': 'Fort',
        'attributes': {'bold': true},
      },
      {'insert': '\n'},
    ]);
  });

  test('Sans style rend un texte simple, dans tout le paragraphe', () {
    final m = MoteurTexte(chapitre())..choisir(30);
    m.sansStyle();
    m.choisir(0);
    m.sansStyle();
    final o = jsonDecode(m.json) as List;
    expect((o.first as Map)['attributes'], null);
    expect(o.first['insert'], startsWith('La lampe du palier\nPersonne n’avait touché à la lampe depuis'));
  });

  test('Une séparation se met seule sur sa ligne', () {
    final m = MoteurTexte(MoteurTexte.deTexte('Avant après'))..choisir(6);
    m.separer();
    expect(jsonDecode(m.json), [
      {'insert': 'Avant \n'},
      {
        'insert': {separation: ''},
      },
      {'insert': '\naprès\n'},
    ]);
    expect(m.curseur, 9);
    m.annuler();
    expect(m.json, MoteurTexte.deTexte('Avant après'));
  });

  test('Un lien se pose sur des mots, ou s’écrit, et se retire', () {
    final m = MoteurTexte(MoteurTexte.deTexte('Voir ici'))..choisir(5, 8);
    m.lier('https://exemple.org');
    expect(m.lien, 'https://exemple.org');
    m.lier('');
    expect(m.json, MoteurTexte.deTexte('Voir ici'));
    m
      ..choisir(8)
      ..lier('https://exemple.org', mots: ' là');
    expect(m.texte, 'Voir ici là\n');
  });

  test('Une adresse : le web et le courrier, rien d’autre', () {
    expect(adresse('exemple.org/page'), 'https://exemple.org/page');
    expect(adresse(' https://a.cd '), 'https://a.cd');
    expect(adresse('naomi@exemple.cd'), 'mailto:naomi@exemple.cd');
    for (final a in ['', 'bonjour', 'deux mots.org', 'javascript:alert(1)', 'file:///etc', 'tel:123', 'data:text/html,x']) {
      expect(adresse(a), null, reason: a);
    }
  });

  group('Coller', () {
    String? html, brut;
    void poser() {
      final b = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      b.setMockMethodCallHandler(SystemChannels.platform, (a) async => a.method == 'Clipboard.getData' && brut != null ? {'text': brut} : null);
    }

    test('Ce qui vient d’ailleurs perd ses couleurs et garde son sens', () {
      final d = propre(
        deHtml(
          '<b style="font-weight:normal"><h1 style="color:red">Titre</h1><p style="font-family:Arial;color:#f00">Du <strong>gras</strong>, de <em>l’italique</em>, un '
          '<a href="https://exemple.org">lien</a> et <a href="javascript:x()">un piège</a>.</p><ul><li>Un</li><li>Deux</li></ul><img src="https://x.org/a.png"></b>',
        ),
      );
      final o = d.toJson(), texte = o.map((x) => (x as Map)['insert']).join();
      expect(texte, contains('Du gras, de l’italique, un lien et un piège.'));
      final clefs = {for (final x in o) ...?((x as Map)['attributes'] as Map?)?.keys};
      expect(clefs, {'header', 'bold', 'italic', 'link', 'list'});
      expect(jsonEncode(o), isNot(contains('javascript')));
      expect(jsonEncode(o), isNot(contains('png')));
      expect(o.where((x) => (x as Map)['attributes']?['bold'] == true).map((x) => (x as Map)['insert']), ['gras']);
    });

    test('Le texte collé se met à sa place, le curseur après, et s’annule d’un coup', () {
      final m = MoteurTexte(MoteurTexte.deTexte('Avant après'))..choisir(6);
      m.poser(
        Delta()
          ..insert('un ', {'bold': true})
          ..insert('mot '),
      );
      expect((m.texte, m.curseur), ('Avant un mot après\n', 13));
      m.annuler();
      expect(m.json, MoteurTexte.deTexte('Avant après'));
    });

    test('Un texte simple', () async {
      brut = 'Une ligne\r\nune autre';
      poser();
      final m = MoteurTexte(MoteurTexte.deTexte('[]'))..choisir(1);
      await m.collerPourEssai();
      expect(m.texte, '[Une ligne\nune autre]\n');
      expect(html, null);
    });
  });

  test('Les mots se comptent comme on les lit', () {
    expect(compterMots(''), 0);
    expect(compterMots('L’eau, la nuit — et moi\u00A0!'), 5);
    expect(compterMots('«\u00A0Écoute\u00A0» … 3 fois.\n\nŌ'), 4);
    expect(MoteurTexte(chapitre()).mots, 4 + 6 * 17 + 4 + 4);
  });

  testWidgets('Le tour avance quand le texte change, pas quand le curseur bouge', (t) async {
    final m = MoteurTexte(MoteurTexte.deTexte('Un mot'));
    m.choisir(3);
    await t.pump();
    expect(m.tour, 0);
    m.remplacer(3, 0, 'x');
    await t.pump();
    expect(m.tour, 1);
    m.dispose();
  });
}
