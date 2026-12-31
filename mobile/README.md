# SŌZŌ, l'application

Android d'abord, iPhone ensuite. Écrite avec Flutter 3.50.4. Où on en est : [docs/JOURNAL-FLUTTER.md](../docs/JOURNAL-FLUTTER.md). Ce qu'elle doit faire et montrer : [docs/ORGANISATION.md](../docs/ORGANISATION.md), partie 17.

**Version d'essai.** Rien n'est relié au serveur. Les livres, les auteurs et les textes sont des exemples, sauf les versets et les citations de personnes connues, relus à la source. Le compte ne garde qu'un nom et une adresse, sur le téléphone ; le mot de passe n'est gardé nulle part.

## Lancer

```bash
. /c/Users/HP/dev/outils.sh          # sur le PC du projet : les chemins
flutter pub get
flutter analyze
flutter test                         # 186 essais, une dizaine de minutes
flutter build apk --release --target-platform android-arm64 --dart-define-from-file=<fichier privé>
```

Le fichier privé reste hors du dépôt : `{"SOZO_CONTACT": "adresse"}`. Sans lui, « Nous écrire » n'apparaît pas.

Pour regarder les écrans sans téléphone : `SOZO_IMAGES=<dossier> flutter test test/images_test.dart` y écrit les images de l'entrée et de l'accueil, `test/inspiration_images_test.dart` celles d'Inspiration, `test/oeuvres_images_test.dart` celles de Mes œuvres, `test/fiche_images_test.dart` celles de Nouvelle œuvre, `test/notes_images_test.dart` celles de Notes et de Mon profil, `test/ecriture_images_test.dart` celles de l'éditeur, `test/partage_images_test.dart` les images qu'on partage.

## Où est quoi

| Dossier | Contenu |
|---|---|
| `lib/noyau/style/` | couleurs, caractères, icônes, marque, boutons, couvertures, affiches. Aucun écran n'invente les siens |
| `lib/noyau/` | ce que l'application retient, et la petite mémoire du téléphone |
| `lib/ecrans/entree/` | introduction, connexion, inscription, vague, verre, bienvenue, bonjour |
| `lib/ecrans/accueil/`, `coquille.dart` | l'accueil, la barre et les cinq menus |
| `lib/ecrans/inspiration/` | l'affiche, le fil et son ordre, la page qui glisse, les gestes et le partage |
| `lib/ecrans/plume/` | Mes œuvres : la page, la carte d'une œuvre, les panneaux ; Nouvelle œuvre et ses réglages |
| `lib/ecrans/ecriture/` | L'éditeur : le moteur (seul fichier, avec le collage, qui connaît Quill), la page, ses outils, ses options, les chapitres |
| `lib/ecrans/notes/` | Notes, ses cartes, et la page pour écrire un texte court |
| `lib/ecrans/profil/` | Mon profil et ses panneaux |
| `lib/donnees/` | les livres et les textes d'exemple, à remplacer par le serveur |
| `outils/preparer.mjs` | recopie les images, les icônes et les textes légaux depuis `docs/` et `app/`. À relancer s'ils changent |

Trois paquets en plus de Flutter : `flutter_riverpod`, `flutter_quill` (le texte de l'éditeur) et `flutter_quill_delta_from_html` (coller depuis le web). Les polices Archivo et Literata sont libres (OFL), avec leur licence dans `assets/polices/`.
