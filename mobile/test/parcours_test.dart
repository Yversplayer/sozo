import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sozo/ecrans/accueil/ecran_accueil.dart';
import 'package:sozo/ecrans/entree/bonjour.dart';
import 'package:sozo/ecrans/entree/ecran_entree.dart';
import 'package:sozo/ecrans/entree/introduction.dart';
import 'package:sozo/ecrans/coquille.dart';

import 'outils.dart';

void main() {
  setUpAll(polices);

  Finder champ(int i) => find.byType(EditableText).at(i);

  testWidgets('première fois : introduction, inscription, bienvenue, la croix, l’accueil ; puis le bonjour', (t) async {
    final s = t.ensureSemantics();
    final m = await t.ouvrir();
    expect(find.byType(Introduction), findsOneWidget);
    await t.attendre(5000);
    expect(find.byType(Introduction), findsNothing);
    expect(m.garde['vuIntro'], true);
    expect(bouton('Se connecter').hitTestable(), findsOneWidget);

    // Les erreurs se disent dans le champ, et s'effacent quand on écrit.
    await t.tap(bouton('Suivant'));
    await t.attendre(300);
    expect(dit('Deux lettres au moins'), findsOneWidget);
    await t.enterText(champ(2), 'Naomi Kalala');
    await t.attendre(300);
    expect(dit('Deux lettres au moins'), findsNothing);
    await t.enterText(champ(3), 'naomi.exemple');
    await t.tap(bouton('Suivant'));
    await t.attendre(300);
    expect(dit('Cette adresse ne semble pas valide'), findsOneWidget);
    await t.enterText(champ(3), 'Naomi@Exemple.cd');
    await t.tap(bouton('Suivant'));
    await t.attendre(400);

    // Le mot de passe : proposé, écrit deux fois, visible.
    await t.tap(bouton('Créer mon compte'));
    await t.attendre(300);
    expect(dit('Choisissez un mot de passe'), findsOneWidget);
    await t.tap(bouton('Proposer un mot de passe'));
    await t.attendre(300);
    final un = t.widget<EditableText>(champ(2)), deux = t.widget<EditableText>(champ(3));
    expect(un.controller.text, deux.controller.text);
    expect(un.controller.text.split('-').length, 4);
    expect(un.obscureText, false);
    await t.tap(bouton('Masquer le mot de passe'));
    await t.pump();
    expect(t.widget<EditableText>(champ(2)).obscureText, true);
    await t.tap(bouton('Créer mon compte'));
    await t.attendre(300);
    expect(dit('Acceptez les conditions pour continuer'), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Acceptez les conditions pour continuer'));
    await t.pump();
    await t.tap(bouton('Créer mon compte'));
    await t.attendre(900);
    expect(bouton('Bienvenue Naomi'), findsOneWidget);
    expect(m.garde['email'], 'naomi@exemple.cd');
    expect(m.garde.keys, containsAll(['nom', 'email', 'ouvert', 'vuIntro', 'favoris']));
    expect(m.garde.length, 12);
    expect(m.garde['jour'], '2026-12-30');

    await t.tap(bouton('Entrer'));
    await t.attendre(1100);
    expect(find.byType(EcranEntree), findsNothing);
    expect(find.byType(EcranAccueil), findsOneWidget);
    expect(dit('Bonjour, Naomi.'), findsOneWidget);

    // On ferme, on rouvre : un bonjour, puis l'accueil.
    await t.ouvrir(garde: m.garde, heure: 20, jour: 31);
    expect(find.byType(Bonjour), findsOneWidget);
    expect(find.byType(Introduction), findsNothing);
    await t.attendre(2500);
    expect(find.byType(Bonjour), findsNothing);
    expect(dit('Bonsoir, Naomi.'), findsOneWidget);
    expect(t.takeException(), null);
    s.dispose();
  });

  testWidgets('le salut de l’heure à la première visite de la journée, « Bon retour » ensuite', (t) async {
    final s = t.ensureSemantics();
    // Connecté : le grand mot de l'ouverture et le petit de l'accueil disent la même chose.
    var g = <String, dynamic>{...naomi};
    for (final (jour, heure, mots) in [
      (30, 8, 'Bonjour'),
      (30, 9, 'Bon retour'),
      (30, 21, 'Bon retour'),
      (31, 0, 'Bon retour'),
      (31, 14, 'Bon après-midi'),
      (31, 20, 'Bon retour'),
    ]) {
      final m = await t.ouvrir(garde: g, jour: jour, heure: heure);
      expect(find.bySemanticsLabel(RegExp('^$mots, Naomi. ')), findsOneWidget, reason: '$jour $heure');
      await t.attendre(2500);
      expect(dit('$mots, Naomi.'), findsOneWidget, reason: '$jour $heure');
      g = m.garde;
    }
    // Déconnecté : le titre de la page de connexion suit la même règle.
    g = {...naomi, 'ouvert': false};
    for (final (jour, heure, mots) in [(30, 8, 'Bonjour'), (30, 19, 'Bon retour'), (31, 13, 'Bon après-midi'), (31, 23, 'Bon retour')]) {
      final m = await t.ouvrir(garde: g, jour: jour, heure: heure);
      await t.attendre(700);
      expect(bouton(mots), findsOneWidget, reason: '$jour $heure');
      g = m.garde;
    }
    // Restée ouverte dans le téléphone : cinq minutes ne changent rien, trois heures si, et la nuit ramène le bonjour.
    var h = DateTime(2026, 12, 30, 8);
    await t.ouvrir(garde: naomi, horloge: () => h);
    await t.attendre(2500);
    for (final (retour, mots) in [
      (DateTime(2026, 12, 30, 8, 5), 'Bonjour'),
      (DateTime(2026, 12, 30, 11), 'Bon retour'),
      (DateTime(2026, 12, 31, 7), 'Bonjour'),
    ]) {
      for (final e in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
        t.binding.handleAppLifecycleStateChanged(e);
      }
      h = retour;
      for (final e in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
        t.binding.handleAppLifecycleStateChanged(e);
      }
      await t.attendre(100);
      expect(dit('$mots, Naomi.'), findsOneWidget, reason: '$retour');
    }
    s.dispose();
  });

  testWidgets('connexion : adresse inconnue, puis la bonne ; et se déconnecter', (t) async {
    final s = t.ensureSemantics();
    final m = await t.ouvrir(garde: {...naomi, 'ouvert': false});
    await t.attendre(700);
    await t.enterText(champ(0), 'autre@exemple.cd');
    await t.tap(bouton('Se connecter').last);
    await t.attendre(300);
    expect(dit('Indiquez votre mot de passe'), findsOneWidget);
    await t.enterText(champ(1), 'nimporte');
    await t.tap(bouton('Se connecter').last);
    await t.attendre(300);
    expect(dit('Pas de compte avec cette adresse'), findsOneWidget);
    await t.enterText(champ(0), 'naomi@exemple.cd');
    await t.tap(bouton('Se connecter').last);
    await t.attendre(3000);
    expect(find.byType(EcranEntree), findsNothing);
    expect(m.garde['ouvert'], true);
    await t.tap(bouton('Mon profil'));
    await t.attendre(500);
    await t.ensureVisible(bouton('Se déconnecter'));
    await t.tap(bouton('Se déconnecter'));
    await t.attendre(700);
    expect(find.byType(EcranEntree), findsOneWidget);
    expect(find.byType(Coquille), findsNothing);
    expect(m.garde['ouvert'], false);
    s.dispose();
  });

  testWidgets('la vague : au bouton, au doigt, et au retour d’Android', (t) async {
    final s = t.ensureSemantics();
    await t.ouvrir(garde: {'vuIntro': true});
    await t.attendre(700);
    expect(bouton('Suivant').hitTestable(), findsNothing);
    await t.tap(bouton('S’inscrire'));
    await t.attendre(1400);
    expect(bouton('Suivant').hitTestable(), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.attendre(1400);
    expect(bouton('Suivant').hitTestable(), findsNothing);
    // Un petit geste ne suffit pas ; un vrai, si.
    await t.dragFrom(const Offset(180, 200), const Offset(0, 60));
    await t.attendre(900);
    expect(bouton('Suivant').hitTestable(), findsNothing);
    await t.dragFrom(const Offset(180, 120), const Offset(0, 420));
    await t.attendre(900);
    expect(bouton('Suivant').hitTestable(), findsOneWidget);
    s.dispose();
  });

  testWidgets('le clavier qui s’ouvre ne coupe pas ce qu’on écrit', (t) async {
    await t.ouvrir(garde: {'vuIntro': true});
    await t.attendre(700);
    await t.showKeyboard(champ(0));
    final avant = t.state(champ(0));
    t.clavier(268);
    await t.attendre(300);
    expect(identical(t.state(champ(0)), avant), true);
    t.testTextInput.enterText('naomi@exemple.cd');
    await t.pump();
    expect(t.widget<EditableText>(champ(0)).controller.text, 'naomi@exemple.cd');
    await t.testTextInput.receiveAction(TextInputAction.next);
    await t.pump();
    expect(t.widget<EditableText>(champ(1)).focusNode.hasFocus, true);
    t.clavier(0);
    await t.attendre(300);
    expect(t.widget<EditableText>(champ(0)).controller.text, 'naomi@exemple.cd');
  });

  testWidgets('les conditions et la confidentialité s’ouvrent et se ferment', (t) async {
    final s = t.ensureSemantics();
    await t.ouvrir(garde: {'vuIntro': true});
    await t.tap(bouton('S’inscrire'));
    await t.attendre(1400);
    await t.enterText(champ(2), 'Naomi');
    await t.enterText(champ(3), 'n@exemple.cd');
    await t.tap(bouton('Suivant'));
    await t.attendre(500);
    for (final (lien, titre) in [('Lire : conditions', 'Conditions'), ('Lire : confidentialité', 'Confidentialité')]) {
      await t.tap(bouton(lien));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
      await t.attendre(600);
      expect(bouton(titre), findsOneWidget);
      expect(find.textContaining('SŌZŌ', findRichText: true), findsWidgets);
      await t.tap(bouton('Fermer').last);
      await t.attendre(500);
      expect(bouton(titre), findsNothing);
    }
    s.dispose();
  });

  testWidgets('l’accueil : le cœur se garde, les listes changent, les cinq menus, le retour', (t) async {
    final s = t.ensureSemantics();
    final m = await t.ouvrir(garde: naomi);
    await t.attendre(2500);
    await t.tap(bouton('Favori'));
    await t.attendre(600);
    expect(m.garde['favoris'], ['mer']);
    await t.tap(bouton('Favori'));
    await t.attendre(600);
    expect(m.garde['favoris'], isEmpty);
    await t.tap(bouton('Rechercher').first);
    await t.pump();
    expect(dit('La recherche\u00A0: à une prochaine étape.'), findsOneWidget);
    await t.attendre(3500);
    expect(dit('La recherche\u00A0: à une prochaine étape.'), findsNothing);
    await t.drag(find.byType(EcranAccueil), const Offset(0, -700));
    await t.attendre(400);
    expect(bouton('Moissons, de Ruth Mbuyi'), findsOneWidget);
    expect(bouton('Avant l’aube, de Naomi Kalala'), findsNothing);
    await t.tap(bouton('Populaires'));
    await t.attendre(500);
    expect(bouton('Avant l’aube, de Naomi Kalala'), findsOneWidget);
    for (final (nom, titre) in [('Inspiration', 'Partager'), ('Plume, écrire', 'Œuvres'), ('Notes', '(Notes)'), ('Mon profil', 'Changer ma photo')]) {
      await t.tap(bouton(nom).last);
      await t.attendre(500);
      expect(bouton(titre), findsWidgets, reason: nom);
    }
    await t.binding.handlePopRoute();
    await t.attendre(500);
    expect(find.byType(EcranAccueil).hitTestable(), findsOneWidget);
    await t.tap(bouton('Mon profil'));
    await t.attendre(500);
    await t.ensureVisible(bouton('Aide et conditions'));
    await t.tap(bouton('Aide et conditions'));
    await t.attendre(500);
    await t.tap(bouton('Revoir l’introduction'));
    await t.images();
    await t.pump();
    expect(find.byType(Introduction), findsOneWidget);
    await t.attendre(3000);
    expect(find.byType(Introduction), findsNothing);
    s.dispose();
  });

  testWidgets('sans mouvement : tout marche, rien ne glisse', (t) async {
    final s = t.ensureSemantics();
    await t.ouvrir(calme: true);
    await t.attendre(2600);
    expect(find.byType(Introduction), findsNothing);
    await t.enterText(champ(2), 'Naomi');
    await t.enterText(champ(3), 'n@exemple.cd');
    await t.tap(bouton('Suivant'));
    await t.attendre(200);
    await t.tap(bouton('Proposer un mot de passe'));
    await t.pump();
    await t.tap(find.bySemanticsLabel('J’accepte les conditions et la confidentialité'));
    await t.pump();
    await t.tap(bouton('Créer mon compte'));
    await t.attendre(200);
    await t.tap(bouton('Entrer'));
    await t.attendre(400);
    expect(find.byType(EcranEntree), findsNothing);
    s.dispose();
  });
}
