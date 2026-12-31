import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sozo/ecrans/entree/regles.dart';
import 'package:sozo/ecrans/entree/ecran_entree.dart';
import 'package:sozo/noyau/etat.dart';
import 'package:sozo/noyau/style/affiche.dart';
import 'package:sozo/noyau/style/icones.dart';
import 'package:sozo/noyau/style/icones_donnees.dart';
import 'package:sozo/noyau/style/textes.dart';

import 'outils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(polices);

  test('les règles du site, avec ses mots', () {
    expect(erreurNom(' N '), 'Deux lettres au moins');
    expect(erreurNom('Io'), null);
    expect(erreurNom('a' * 61), isNotNull);
    for (final e in ['naomi', 'naomi@', 'a@b', 'a b@c.cd', 'a@b.c']) {
      expect(erreurEmail(e), 'Cette adresse ne semble pas valide', reason: e);
    }
    expect(erreurEmail(' naomi@exemple.cd '), null);
    expect(erreurMotDePasse(''), 'Choisissez un mot de passe');
    expect(erreurMotDePasse('1234567'), '8 signes au moins');
    expect(erreurMotDePasse('12345678'), null);
    expect(erreurSecond('12345678', ''), 'Écrivez-le une seconde fois');
    expect(erreurSecond('12345678', '12345679'), 'Les deux ne sont pas pareils');
  });

  test('le mot de passe proposé : quatre mots simples, jamais les mêmes', () {
    final vus = <String>{};
    for (var i = 0; i < 300; i++) {
      final m = proposerMotDePasse(), l = m.split('-');
      expect(l.toSet().length, 4);
      expect(RegExp(r'^[a-z]+(-[a-z]+){3}$').hasMatch(m), true, reason: m);
      expect(erreurMotDePasse(m), null);
      expect(force(m), greaterThan(.5));
      vus.add(m);
    }
    expect(vus.length, 300);
    expect(proposerMotDePasse(Random(1)), proposerMotDePasse(Random(1)));
  });

  test('le prénom, et les saluts selon l’heure', () {
    String p(String n) => Compte(n, '').prenom;
    expect(p('Naomi Kalala'), 'Naomi');
    expect(p('  Naomi '), 'Naomi');
    expect(p('La plume noire'), 'La plume noire');
    expect(p('Les mots'), 'Les mots');
    expect(p('Io Mukendi'), 'Io Mukendi');
    expect([4, 5, 11, 12, 17, 18, 23].map((h) => Moment.a(h).salut), [
      'Bonsoir',
      'Bonjour',
      'Bonjour',
      'Bon après-midi',
      'Bon après-midi',
      'Bonsoir',
      'Bonsoir',
    ]);
  });

  test('une journée commence à 5 heures', () {
    expect(jourDe(DateTime(2026, 12, 31, 0, 30)), jourDe(DateTime(2026, 12, 30, 23)));
    expect(jourDe(DateTime(2026, 12, 31, 4, 59)), '2026-12-30');
    expect(jourDe(DateTime(2026, 12, 31, 5)), '2026-12-31');
    expect(jourDe(DateTime(2027, 1, 1, 2)), '2026-12-31');
  });

  test('ce que le téléphone garde se relit, et rien ne casse si c’est abîmé', () {
    final e = Etat.lu(naomi).avec(favoris: {'mer'});
    final r = Etat.lu(jsonDecode(jsonEncode(e.aGarder)) as Map<String, dynamic>);
    expect((r.compte!.nom, r.ouvert, r.vuIntro), ('Naomi Kalala', true, true));
    expect(r.favoris, {'mer'});
    expect(
      Etat.lu({
        'ouvert': true,
        'nom': 3,
        'favoris': [1, 'mer'],
      }).ouvert,
      false,
    );
    expect(jsonEncode(e.aGarder).contains('mdp'), false);
  });

  test('chaque icône se trace dans son cadre', () {
    for (final MapEntry(:key, :value) in icones.entries) {
      final b = tracer(value).getBounds();
      expect(b.longestSide > 0, true, reason: '$key : un trait plat n’est pas vide');
      expect(const Rect.fromLTRB(-1, -1, 25, 25).contains(b.topLeft) && const Rect.fromLTRB(-1, -1, 25, 25).contains(b.bottomRight), true, reason: '$key $b');
    }
    final p = tracer('M0 0h10v10h-10Z m2 2 l1 1');
    expect(p.getBounds(), const Rect.fromLTWH(0, 0, 10, 10));
    expect(() => tracer('M0 0 Q1 1 2 2'), throwsFormatException);
  });

  test('un signe double ne commence jamais une ligne', () {
    expect(typo('Où vas-tu ? « Ici »'), 'Où vas-tu\u00A0? «\u00A0Ici\u00A0»');
  });

  test('une affiche tient toujours dans sa place, sans perdre un mot', () {
    const textes = [
      'Oui.',
      'Pardonner, c’est rendre la clé.',
      'Ce matin, la lumière est entrée sans frapper.',
      'On n’entre pas dans le silence. On s’y assoit.',
      'Anticonstitutionnellement',
    ];
    for (final t in textes) {
      for (final (l, h, m) in const [(98.0, 134.0, 43.0), (328.0, 520.0, 118.0), (60.0, 60.0, 30.0)]) {
        final (lignes, s) = composer(t, l, h, m);
        expect(lignes.join(' ').replaceAll('\u00A0', ' '), t);
        expect(s, inInclusiveRange(1, m));
        expect(lignes.map(largeurGeant).reduce(max) * s / 100, lessThanOrEqualTo(l + .5), reason: '$t $l');
        expect(hauteurGeant(lignes) * s, lessThanOrEqualTo(h + .5), reason: '$t $h');
      }
    }
    expect(composer('Pardonner, c’est rendre la clé.', 328, 520, 118).$1.last.startsWith('la'), true);
  });

  test('la croix ouverte couvre tout l’écran, et n’est jamais renversée', () {
    for (final s in const [Size(320, 568), Size(360, 820), Size(412, 915), Size(430, 932)]) {
      for (final c in const [Croix.nuit, Croix.violet]) {
        final p = c.ouverte(s, 1);
        for (final o in [Offset.zero, Offset(s.width - 1, 0), Offset(0, s.height - 1), Offset(s.width - 1, s.height - 1), s.center(Offset.zero)]) {
          expect(p.contains(o), true, reason: '$s $o');
        }
        expect(c.bas - c.cy, greaterThan(c.cy - c.haut));
      }
    }
  });

  test('aucune adresse ni numéro personnel dans le code', () {
    final fichiers = Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));
    expect(fichiers.length, greaterThan(15));
    for (final f in fichiers) {
      final t = f.readAsStringSync();
      expect(RegExp(r'[\w.]+@(gmail|yahoo|hotmail|outlook)\.').hasMatch(t), false, reason: f.path);
      expect(t.contains('+243'), false, reason: f.path);
    }
  });
}
