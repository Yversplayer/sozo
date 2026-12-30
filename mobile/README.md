# SŌZŌ, l'application

Android d'abord, iPhone ensuite. Écrite avec Flutter 3.50.4. Où on en est : [docs/JOURNAL-FLUTTER.md](../docs/JOURNAL-FLUTTER.md). Ce qu'elle doit faire et montrer : [docs/ORGANISATION.md](../docs/ORGANISATION.md), partie 17.

**Version d'essai.** Rien n'est relié au serveur. Les livres, les auteurs et les textes sont des exemples, sauf la citation de Victor Hugo et les versets. Le compte ne garde qu'un nom et une adresse, sur le téléphone ; le mot de passe n'est gardé nulle part.

## Lancer

```bash
. /c/Users/HP/dev/outils.sh          # sur le PC du projet : les chemins
flutter pub get
flutter analyze
flutter test                         # 21 essais, environ une minute
flutter build apk --release --target-platform android-arm64 --dart-define-from-file=<fichier privé>
```

Le fichier privé reste hors du dépôt : `{"SOZO_CONTACT": "adresse"}`. Sans lui, « Nous écrire » n'apparaît pas.

Pour regarder les écrans sans téléphone : `SOZO_IMAGES=<dossier> flutter test test/images_test.dart` y écrit vingt images par taille de téléphone.

## Où est quoi

| Dossier | Contenu |
|---|---|
| `lib/noyau/style/` | couleurs, caractères, icônes, marque, boutons, couvertures, affiches. Aucun écran n'invente les siens |
| `lib/noyau/` | ce que l'application retient, et la petite mémoire du téléphone |
| `lib/ecrans/entree/` | introduction, connexion, inscription, vague, verre, bienvenue, bonjour |
| `lib/ecrans/accueil/`, `coquille.dart` | l'accueil, la barre et les cinq menus |
| `lib/donnees/exemples.dart` | les exemples, à remplacer par le serveur |
| `outils/preparer.mjs` | recopie les images, les icônes et les textes légaux depuis `docs/` et `app/`. À relancer s'ils changent |

Un seul paquet en plus de Flutter : `flutter_riverpod`. Les polices Archivo et Literata sont libres (OFL), avec leur licence dans `assets/polices/`.
