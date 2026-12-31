import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sozo/ecrans/entree/ecran_entree.dart';
import 'package:sozo/ecrans/notes/ecran_notes.dart';
import 'package:sozo/ecrans/profil/ecran_profil.dart';
import 'package:sozo/noyau/etat.dart';

import 'outils.dart';

extension on WidgetTester {
  Future<MemoireEssai> profil([Map<String, dynamic> plus = const {}]) async {
    final m = await ouvrir(garde: {...naomi, 'jour': '2026-12-30', ...plus}, calme: true);
    await attendre(2600);
    await touche('Mon profil');
    return m;
  }

  Future<void> touche(String nom) async {
    final b = bouton(nom);
    await amener(b);
    await tap(b.hitTestable().last);
    await attendre(500);
  }
}

Etat _etat(MemoireEssai m) => Etat.lu(jsonDecode(jsonEncode(m.garde)) as Map<String, dynamic>);

void main() {
  setUpAll(polices);

  testWidgets('changer son nom et ses mots ; un nom trop court est refusé', (t) async {
    final s = t.ensureSemantics();
    final m = await t.profil();
    await t.touche('Modifier mon profil, Naomi Kalala, naomi@exemple.cd');
    await t.enterText(find.byType(EditableText).first, 'N');
    await t.touche('Enregistrer');
    expect(dit('Deux lettres au moins'), findsOneWidget);
    await t.enterText(find.byType(EditableText).first, 'Naomi  Ilunga ');
    await t.enterText(find.byType(EditableText).last, 'J’écris pour espérer.');
    await t.touche('Enregistrer');
    expect((_etat(m).compte!.nom, _etat(m).moi.bio), ('Naomi Ilunga', 'J’écris pour espérer.'));
    expect(find.text('J’écris pour espérer.'), findsOneWidget);
    expect(bouton('Votre page publique, Naomi Ilunga'), findsOneWidget);
    await t.attendre(5200); // Le dernier message s’en va.
    s.dispose();
  });

  testWidgets('sa photo : posée, gardée quand on change une couverture, retirée', (t) async {
    final s = t.ensureSemantics();
    final m = await t.profil();
    await t.touche('Changer ma photo');
    m.photoChoisie = 'c9.jpg';
    await t.touche('Ajouter une photo');
    expect(_etat(m).moi.photo, 'c9.jpg');
    expect(_etat(m).photosPosees, ['c9.jpg']);
    m.illisible = true;
    await t.touche('Changer la photo');
    expect(m.gardees.last, ['c9.jpg']);
    expect(dit('Cette image ne s’ouvre pas. Essayez-en une autre.'), findsOneWidget);
    expect(_etat(m).moi.photo, 'c9.jpg');
    await t.touche('Retirer la photo');
    expect(_etat(m).moi.photo, null);
    await t.attendre(5200); // Le dernier message s’en va.
    s.dispose();
  });

  testWidgets('les chiffres sont vrais, et ouvrent ce qu’ils comptent', (t) async {
    final s = t.ensureSemantics();
    final m = await t.profil();
    await t.touche('0 Auteur suivi');
    await t.touche('Suivre Ruth Mbuyi');
    await t.touche('Suivre Nadia Kasongo');
    await t.touche('Fermer');
    expect(_etat(m).liste('suivis'), {'ruth', 'nadia'});
    await t.touche('2 Auteurs suivis');
    await t.touche('Suivi : Nadia Kasongo');
    await t.touche('Fermer');
    expect(bouton('1 Auteur suivi'), findsOneWidget);
    await t.touche('3 Livres lus');
    expect(find.byType(EcranNotes).hitTestable(), findsOneWidget);
    expect(t.widget<Text>(find.text('Terminés')).data, 'Terminés');
    expect(find.text('Novembre'), findsOneWidget);
    await t.attendre(5200); // Le dernier message s’en va.
    s.dispose();
  });

  testWidgets('chaque réglage fait ce qu’il dit', (t) async {
    final s = t.ensureSemantics();
    final m = await t.profil({
      'textes': {
        'caches': ['main'],
        'bloques': ['samuel'],
      },
    });
    await t.touche('Ce qui me touche, Choisir');
    await t.touche('La guérison');
    await t.touche('Fermer');
    expect(_etat(m).liste('sujets'), {'La guérison'});
    await t.touche('Lecture et apparence');
    await t.touche('Brun');
    await t.touche('Grande');
    await t.tap(find.bySemanticsLabel('Moins de mouvements'));
    await t.attendre(300);
    await t.touche('Fermer');
    final moi = _etat(m).moi;
    expect((moi.page.name, moi.taille.name, moi.calme), ('brun', 'grande', true));
    await t.touche('Confidentialité, Public');
    await t.tap(find.bySemanticsLabel('Profil public'));
    await t.attendre(300);
    await t.touche('Débloquer Samuel Ilunga');
    await t.touche('Revoir le texte signalé');
    await t.touche('Fermer');
    expect(_etat(m).moi.prive, true);
    expect([..._etat(m).liste('bloques'), ..._etat(m).liste('caches')], isEmpty);
    expect(bouton('Votre page, privée, Naomi Kalala'), findsOneWidget);
    await t.attendre(5200); // Le dernier message s’en va.
    s.dispose();
  });

  testWidgets('« Moins de mouvements » calme toute l’application', (t) async {
    await t.ouvrir(
      garde: {
        ...naomi,
        'jour': '2026-12-30',
        'moi': {'calme': true},
      },
    );
    await t.attendre(2600);
    expect(
      MediaQuery.disableAnimationsOf(
        t.element(find.byType(EcranEntree, skipOffstage: false).evaluate().isEmpty ? find.byType(Navigator).first : find.byType(EcranEntree).first),
      ),
      true,
    );
  });

  testWidgets('mes données dans un fichier, puis tout supprimer', (t) async {
    final s = t.ensureSemantics();
    final m = await t.profil({
      'textes': {
        'aimes': ['guerir'],
      },
      'notes': {
        'textes': [
          {'id': 't5', 'texte': 'À moi seul.', 'etat': 'prive', 'le': 5},
        ],
      },
    });
    await t.touche('Sécurité');
    await t.touche('Télécharger mes données');
    final (nom, texte) = m.fichiers.single;
    expect(nom, 'mes-donnees-sozo.json');
    expect(jsonDecode(texte), isA<Map<String, dynamic>>());
    expect(texte, allOf(contains('À moi seul.'), contains('naomi@exemple.cd'), contains('On ne guérit pas')));
    await t.touche('Sécurité');
    await t.touche('Supprimer mon compte');
    await t.touche('Garder mon compte');
    expect(find.byType(EcranProfil).hitTestable(), findsOneWidget);
    await t.touche('Sécurité');
    await t.touche('Supprimer mon compte');
    await t.touche('Tout supprimer');
    await t.attendre(700);
    expect(find.byType(EcranEntree), findsOneWidget);
    expect((_etat(m).compte, _etat(m).notes.textes.length, m.photosEffacees), (null, 0, true));
    await t.attendre(5200); // Le dernier message s’en va.
    s.dispose();
  });

  testWidgets('l’aide : les textes de loi, la charte, les crédits, les deux statuts', (t) async {
    final s = t.ensureSemantics();
    await t.profil();
    for (final (nom, attendu) in [('La charte', 'Ni violence'), ('Crédits', 'Louis Segond')]) {
      await t.touche('Aide et conditions');
      await t.touche(nom);
      expect(find.textContaining(attendu), findsOneWidget, reason: nom);
      await t.touche('Fermer');
    }
    await t.touche('Plume d’or, Bientôt');
    expect(find.textContaining('sera annoncé ici'), findsOneWidget);
    await t.touche('Fermer');
    await t.touche('Plume, Votre statut');
    expect(find.textContaining('suit votre nom'), findsOneWidget);
    await t.attendre(5200); // Le dernier message s’en va.
    s.dispose();
  });
}
