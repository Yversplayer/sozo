# Journal de l'application Flutter

Une session neuve reprend le travail à partir de ce fichier. Le plan complet est dans [AUDIT-FLUTTER.md](AUDIT-FLUTTER.md), partie 3. Les règles du projet sont dans [REPRISE.md](../REPRISE.md), §2 et §6.

Le dépôt est public : aucun secret, aucune faille ici.

## Où on en est

**Le 30/12/2026, l'application est commencée : dossier [mobile/](../mobile/README.md).** Première étape de [ESPACE-AUTEUR.md](ESPACE-AUTEUR.md), partie 9 : le socle, l'entrée et l'accueil. Écrits, essayés sur le PC (23 essais, cinq tailles d'écran, textes à 200 %), comparés aux images de la maquette. **Installés sur le téléphone du propriétaire le 30/12 à 16 h 59, pas encore approuvés.** L'écran d'inscription y est identique à la maquette. Mesures : ouverture à froid en 0,9 à 2,3 s ; pendant que la vague flotte, 60 images par seconde, 2 en retard sur 122 ; 208 Mo de mémoire. Seconde version installée à 17 h 16, avec la plume fine et le salut de la journée : l'accueil et la mémoire du téléphone sont vérifiés dessus (première ouverture « Bon après-midi », la suivante « Bon retour »). Pas encore mesurés sur le téléphone : le clavier et le défilement de l'accueil.

| Écran | État |
|---|---|
| Introduction, connexion, inscription, mot de passe, conditions, bienvenue, croix, bonjour | écrits |
| Accueil, barre des cinq menus | écrits, avec des livres d'exemple |
| Mon profil | trois boutons seulement : nous écrire, revoir l'introduction, se déconnecter |
| Inspiration, Plume, Notes | la couleur, le titre, et « Cet écran arrive à une prochaine étape. » |

**Prochaine action :** l'avis du propriétaire, qui l'essaie. Son premier avis, le 30/12 : « vraiment, j'adore les résultats », avec deux demandes, faites le même jour : une plume aussi fine que celle du logo, et un salut qui suit la journée. Après son oui, l'écran suivant : Inspiration.

**Volontairement absent de cette version :** « Continuer avec Google » et « Mot de passe oublié » (rien derrière pour l'instant), le vrai compte. L'écran le dit : « Essai : n'écrivez pas votre vrai mot de passe. » Un bouton dont l'écran n'existe pas encore répond « à une prochaine étape ».

**À faire avant de relier l'application au serveur**
- La liste de mots de « Proposer » doit passer à 2 000 mots au moins.
- L'inscription demandera le code à 6 chiffres reçu par e-mail, dès l'inscription (choix du propriétaire, 30/12).
- La session du compte ira dans le coffre du téléphone ; aujourd'hui rien de secret n'est gardé.
- La petite mémoire (`sozo/telephone`) n'est écrite que pour Android ; il faudra la même pour l'iPhone.

**Ce que ces essais ont appris**
- Quand le clavier efface le titre, un champ sans clé fixe est recréé et perd ce qu'on écrit. Chaque champ a donc sa clé, et un essai le vérifie.
- Le câble USB peut se couper sans prévenir (30/12). `adb devices` d'abord ; s'il disparaît, changer de prise. Installer par `adb install -r` : envoyer le fichier par `adb shell pm install-write` l'abîme sous Windows.
- Une barre système de 47 points (les trois boutons d'Android) remonte la vague, la carte et les menus d'autant.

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
| 30/12/2026 | L'entrée et tous les écrans de la maquette sont finis. « Il n'y aura pas de voix », sous aucune forme. Ensuite : « on va passer à Flutter ». |
| 30/12/2026 | La plume dessinée dans les écrans est celle du logo, plus fine. Le salut change : « Bonjour » (ou l'après-midi, ou le soir) à la première visite de la journée, « Bon retour » ensuite. La maquette montre encore l'ancienne plume : l'application fait foi. |
| 30/12/2026 | Accord pour télécharger les polices Archivo et Literata, puis pour écrire l'application. |
| 30/12/2026 | Le propriétaire est aussi l'administrateur du système. L'adresse de contact est réglée. |

## Décisions à demander, une par une

| Question | Quand |
|---|---|
| L'entrée et l'accueil, sur son téléphone : oui, ou quoi changer ? | Maintenant |
| Vendre comment ? (recommandé : lire dans l'application, acheter sur le site) | Avant de relier les livres au serveur |
| Combien d'œuvres sans abonnement ? (recommandé : écrire est libre, seules les œuvres publiées comptent) | Avant l'étape Plume |
| Envoi du travail sur GitHub | Quand il le voudra, et avant le 27/02/2027 |
| Nom de domaine et nom de paquet définitifs | Avant les boutiques |

Commit, envoi, mise en ligne, compte et paiement se demandent chaque fois.

## Outils

| Outil | Version | Où | État |
|---|---|---|---|
| Flutter (Dart 3.14.4) | 3.50.4 | `C:\Users\HP\dev\flutter` | installé, contrôlé, reconnu par `flutter doctor` |
| SDK Android : plateforme 36, build-tools 36.0.0, `adb` 37.0.3 | outils 24.0 | `C:\Users\HP\dev\android-sdk` | installés, contrôlés |
| NDK (outil Android demandé par Flutter) | 28.2.13676358 | `C:\Users\HP\dev\android-sdk\ndk` | installé, contrôlé |
| Gradle | 9.5.0 | `C:\Users\HP\dev\gradle` | reçu, contrôlé |
| Polices Inter et Cormorant Garamond (.ttf, licence OFL) | google/fonts | `C:\Users\HP\dev\telechargements\polices` | reçues, contrôlées |
| Polices Archivo et Literata (.ttf, licence OFL), celles de l'application | google/fonts | `mobile/assets/polices` | reçues le 30/12, contrôlées |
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
