# Journal de l'application Flutter

Une session neuve reprend le travail à partir de ce fichier. Le plan complet est dans [AUDIT-FLUTTER.md](AUDIT-FLUTTER.md), partie 3. Les règles du projet sont dans [REPRISE.md](../REPRISE.md), §2 et §6.

Le dépôt est public : aucun secret, aucune faille ici.

## Où on en est

**Étape 2, mettre en place Flutter : commencée le 28/12/2026.** Les outils sont installés. Une application vide a été construite sur ce PC, installée par le câble et ouverte sur le téléphone le 29/12/2026 à 0 h 02 : toute la chaîne marche. Aucun code de SŌZŌ n'existe encore.

**Nouvelle direction, donnée le 28/12/2026 vers 23 h 58 :** toute l'application prend un style néo-brutaliste, et elle commence par l'espace Auteur. La première maquette (bordeaux et or, `maquettes/etape-2-*.png`) n'est pas validée. [FLUTTER-ETAPE-2.md](FLUTTER-ETAPE-2.md) est en attente ; ses parties techniques restent utiles, dont ce que le premier essai sur le téléphone a appris (polices, barre du bas, mesures).

**Prochaine action :** attendre le nouveau cahier des charges, `ESPACE-AUTEUR.md`, et ses images, `maquettes/neo-*.png`. La session « Audit de SŌZŌ avant Flutter » les prépare. Après le oui du propriétaire à ces images, écrire l'application dans une session à part, un écran à la fois.

**À savoir :** dans le plan, l'atelier venait à l'étape 9, après le compte et le serveur. Passé en premier, il devra d'abord marcher avec des œuvres d'exemple gardées sur le téléphone. L'enregistrement sur le serveur attend toujours l'étape 1, donc la sauvegarde de la base.

## Décisions prises

| Date | Décision du propriétaire |
|---|---|
| 28/12/2026 | Reconstruire SŌZŌ en application native avec Flutter, Android d'abord, iPhone ensuite, étape par étape et sans perdre de fonction. |
| 28/12/2026 | Ordre : étape 2 d'abord, puis une sauvegarde de la base relue et restaurée avant toute modification du serveur, puis les écrans. |
| 28/12/2026 | Méthode : maquette validée, code et tests, essai sur son téléphone, puis son oui avant l'étape suivante. |
| 28/12/2026 | Accord pour télécharger les outils de l'étape 2 (environ 4 Go) et pour la licence du SDK Android de Google. |
| 28/12/2026 | Essais par câble USB sur son Redmi 14C, pas par Wi-Fi. |
| 28/12/2026 | Style néo-brutaliste pour la page d'accueil et pour toute l'application. Pour l'application, ce style passe avant l'apparence décrite dans REPRISE.md, §2. |
| 28/12/2026 | Commencer par l'espace Auteur (« Mes œuvres », « Nouvelle œuvre », éditeur de manuscrit) : d'abord la navigation, les composants et les interactions, puis un écran à la fois. |

## Décisions à demander, une par une

| Question | Quand |
|---|---|
| Les images du nouveau style et de l'espace Auteur lui plaisent-elles ? | Dès qu'elles sont prêtes, avant tout code |
| Le nouveau style vaut-il aussi pour le site, dont la page d'accueil est figée ? | Avant de toucher au site |
| Où ranger la sauvegarde chiffrée de la base ? | Avant l'étape 1 |
| Vendre comment ? (recommandé : lire dans l'application, acheter sur le site) | Avant l'étape 1 |
| Premier commit et premier envoi sur GitHub | Quand les contrôles automatiques seront prêts, et avant le 21/01/2027 |
| Nom de domaine et nom de paquet définitifs | Avant l'étape 6 |

Commit, envoi, mise en ligne, compte et paiement se demandent chaque fois.

## Outils

| Outil | Version | Où | État |
|---|---|---|---|
| Flutter (Dart 3.14.4) | 3.50.4 | `C:\Users\HP\dev\flutter` | installé, contrôlé, reconnu par `flutter doctor` |
| SDK Android : plateforme 36, build-tools 36.0.0, `adb` 37.0.3 | outils 24.0 | `C:\Users\HP\dev\android-sdk` | installés, contrôlés |
| NDK (outil Android demandé par Flutter) | 28.2.13676358 | `C:\Users\HP\dev\android-sdk\ndk` | installé, contrôlé |
| Gradle | 9.5.0 | `C:\Users\HP\dev\gradle` | reçu, contrôlé |
| Polices Inter et Cormorant Garamond (.ttf, licence OFL) | google/fonts | `C:\Users\HP\dev\telechargements\polices` | reçues, contrôlées |
| Java | Temurin 25.0.5 | déjà présent | confirmé par la première construction |

Première construction (28/12/2026) : 18 minutes, téléchargements compris. Relancée sans rien changer : 38 secondes. Après un changement : 82 secondes, puis 54 la fois suivante. Fichier APK arm64 de l'application vide : 14 Mo, sans permission Internet. Projet jetable : `C:\Users\HP\dev\essai\mobile`.

Android Studio n'est pas installé : les outils en ligne de commande suffisent, et les essais se font sur un vrai téléphone.

Pour travailler dans un terminal bash : `. /c/Users/HP/dev/outils.sh`. Ce fichier donne les chemins, sans modifier les réglages de Windows.

À retenir :
- Rien ne doit être rangé dans AppData : un dossier créé là par l'application Claude n'est visible que d'elle.
- `sdkmanager` est remplacé par `android`. Toujours l'appeler avec `--no-metrics` : le propriétaire refuse les statistiques d'utilisation. Pour Flutter et Dart, `outils.sh` coupe déjà les statistiques.
- N'accepter que la licence `android-sdk-license`.

## Téléphone d'essai

Redmi 14C (Xiaomi, 2409BRN2CA) : Android 16, processeur arm64, 3,7 Go de mémoire, écran 720 × 1640 (360 × 820 pour l'application). Appareil modeste, donc bon juge pour la vitesse.

Liaison : par câble USB, au choix du propriétaire. **Active depuis le 28/12/2026 à 23 h 29** (« Débogage USB » autorisé pour ce PC). Le Wi-Fi est écarté.

Si la liaison se perd : le téléphone s'annonce `2717:ff48` quand le débogage est actif, `2717:ff40` quand il ne l'est pas. En dernier recours, l'essai se fait avec le fichier APK installé à la main.

**Règle : la liaison avec le téléphone (`adb`) ne sert qu'à SŌZŌ.**
- Permis : installer, lancer et désinstaller SŌZŌ, lire les journaux de SŌZŌ seul, mesurer sa vitesse, faire une capture quand SŌZŌ est à l'écran, lire le modèle, la version d'Android, le processeur, la mémoire et la taille de l'écran.
- Interdit : photos, fichiers, messages, contacts, notifications, liste des applications. Chaque capture est donc rognée aussitôt : la barre du haut montre les icônes de ses notifications.
- Aucun réglage du téléphone n'est changé sans le demander au propriétaire.
- À la fin des essais, lui rappeler d'éteindre « Débogage USB » et de retirer l'autorisation donnée à ce PC.
- S'il préfère se passer du câble : lui préparer un fichier APK à installer à la main, sans insister.

**Installer par le câble** marche depuis le 29/12/2026 à 0 h 02. À chaque installation, une fenêtre s'ouvre quelques secondes sur le téléphone, et le propriétaire doit toucher « Installer » : le prévenir juste avant. Sans réponse, ou si « Installer via USB » est éteint dans « Options pour les développeurs », `adb` répond `INSTALL_FAILED_USER_RESTRICTED`. Si le téléphone demande un compte Mi, ne pas en créer : copier l'APK et l'installer à la main.

## Choix provisoires

- Nom de paquet provisoire : `essai.sozo.mobile`. Il ne sert que sur le téléphone d'essai et ne sera jamais publié.
