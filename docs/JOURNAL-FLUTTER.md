# Journal de l'application Flutter

Une session neuve reprend le travail à partir de ce fichier. Le plan complet est dans [AUDIT-FLUTTER.md](AUDIT-FLUTTER.md), partie 3. Les règles du projet sont dans [REPRISE.md](../REPRISE.md), §2 et §6.

Le dépôt est public : aucun secret, aucune faille ici.

## Où on en est

**Depuis le 31/12/2026, chaque nouveauté suit la méthode de [AMELIORATIONS.md](AMELIORATIONS.md) : essais, débat à cinq, analyse, décision du propriétaire, puis GitHub.**

**Le 30/12/2026, l'application est commencée : dossier [mobile/](../mobile/README.md).** Ordre des étapes : [ESPACE-AUTEUR.md](ESPACE-AUTEUR.md), partie 9.
- **Étape 1, le socle, l'entrée et l'accueil : approuvée par le propriétaire le 30/12** (« vraiment, j'adore les résultats »), avec deux demandes faites le même jour.
- **Les options d'écriture, première partie : gardées par le propriétaire le 31/12** (« Je les garde »), après deux tours de débat : [AMELIORATIONS.md](AMELIORATIONS.md), n° 1. 186 essais sur le PC, cinq tailles d'écran, textes à 200 %. **Pas encore vérifiées sur son téléphone par le câble.**
  - Le bouton « ••• » ouvre « Options » : quatre tuiles, chacune avec sa vraie valeur. Réglages d'écriture (page claire ou nuit, trois tailles, caractères de livre ou nets), Concentration (rien que le texte, une croix pour revenir), Objectif du jour (mots écrits ce jour, cinq buts au choix, jours de suite), Statistiques (mots, pages à 250 mots, chapitres, temps de lecture à 200 mots par minute).
  - `test/toucher_test.dart`, écrit le 31/12 à sa demande (« lance le test de vérification de toutes les autres fenêtres ») : il touche chaque bouton de chaque écran, un par un. 726 touches, aucun plantage, aucun bouton sans effet. `SOZO_DEPART` choisit un parcours, `SOZO_RAPPORT` écrit ce que chaque bouton a fait.
  - Les réglages valent pour toutes les œuvres. Le compte du jour est un solde : ce qu'on efface se retire, ce qu'on coupe puis colle ailleurs ne compte pas.
  - Défaut trouvé et réglé : une annulation faite en dernier ne s'enregistrait qu'à la sortie de la page.
- **L'éditeur, première partie : approuvé le 31/12** (« Oui, la suite »). Écrit le 31/12 dans la nuit avec flutter_quill, 158 essais sur le PC, cinq tailles d'écran, textes à 200 %. **Installé par lui le 31/12 à 1 h 12, par le Wi-Fi.**
  - Vérifié sur le téléphone, par le câble : écrire, garder, fermer de force puis retrouver la même page et la dernière phrase, passer du clavier aux outils. Un chapitre de 2 083 mots : aucune lettre perdue ; en écrivant, 3 images en retard sur 93 ; en glissant, 1 sur 196 ; aucune erreur. **Pas mesuré : un chapitre de 10 000 mots.** À essayer à la main : accents, correction, écriture glissée.
  - Corrigé ensuite, réinstallé à 1 h 28 et vérifié sur le téléphone : le menu « Couper, Copier, Coller » (nos caractères, et il s'ouvre aussi en lisant) ; la barre qui bougeait de 7 points entre les outils et le clavier.
  - L'œuvre « Essai de vitesse », faite pour ces mesures, est dans la corbeille de sa Plume.
  - Marchent : gras, italique, souligné, barré, sous-titre, citation, listes, alignement, séparation, lien, « Sans style », annuler et rétablir ; coller depuis le web ou Word, nettoyé ; les chapitres (ouvrir, ajouter, nommer, dupliquer, déplacer, supprimer avec « Annuler », remettre) ; la recherche dans tous les textes ; « Télécharger mes données » avec les chapitres.
  - L'enregistrement : 0,6 s après une pause, toutes les 3 s au plus tard, et aussitôt que l'écran s'éteint, qu'on change de chapitre ou qu'on sort. Un fichier par chapitre, `manuscrits/<œuvre>/<chapitre>.json`, écrit à côté puis renommé, avec une copie `.avant`. Si le téléphone est plein, « Pas enregistré » paraît et la page ne se ferme pas. Un chapitre illisible n'est jamais écrasé.
  - Android a fermé l'application pendant qu'on écrivait : elle rouvre la même page au même endroit, pendant 12 heures.
  - Viennent ensuite, et n'y paraissent pas : aperçu, historique, export, image, verset, remplacer un mot.
- **Notes et Mon profil : approuvés le 31/12** (« Oui, la suite »). Écrits le 30/12 dans la nuit, à sa demande (« continue d'installer les autres fonctionnalités »), pendant que l'essai des moteurs attend. Cinq tailles d'écran, textes à 200 %. 112 essais réussis sur le PC. **Installés par lui le 31/12 à 0 h 18, par le Wi-Fi, et vérifiés par le câble** : les deux écrans s'affichent, 60 images par seconde en glissant, aucune en retard, aucune erreur. Avant cela, le 31/12 vers 0 h 10, le téléphone a refusé, faute de toucher « Installer ». Trois essais de plus à 0 h 07, avec son accord : refusés au bout de 22 à 28 secondes, téléphone allumé et déverrouillé, sans que la fenêtre « Installer » soit vue à l'écran. Il a rallumé « Installer via USB » : même refus au bout de 22 secondes. Ce qui marche : une petite page servie par le PC sur le Wi-Fi de la maison, ouverte par un code QR ; il télécharge l'APK et l'installe lui-même. Reste à voir en vrai, par lui : « Ajouter une photo » et « Télécharger mes données ».
  - Notes, vraiment : écrire un texte court (400 signes, enregistré tout seul, sujet, livre), « Pour moi » et Brouillons, les favoris de l'accueil, les textes aimés et gardés d'Inspiration, les œuvres de Plume, « En faire un texte », retirer et « Annuler ». Sont des exemples, qu'on retire d'un geste : trois notes, les lectures, les passages, les versets, le marque-page.
  - Mon profil, vraiment : nom, photo, quelques mots ; suivre des auteurs ; « Ce qui me touche », qui change l'ordre d'Inspiration ; la page de lecture (le lecteur s'en servira) ; « Moins de mouvements » ; débloquer, revoir un texte signalé ; télécharger ses données ; tout supprimer ; l'aide.
  - N'y paraissent pas encore, car il faut le serveur : changer d'adresse ou de mot de passe, les notifications, « Se déconnecter partout ailleurs », « Montrer mes abonnés », « Télécharger en Wi-Fi seulement ». « Publier » garde le texte et le dit.
  - Les sujets : ceux de la maquette, sans « La mer », avec « La confiance », « La guérison », « La gratitude » et « Le repos », que les textes d'Inspiration utilisent.
- **L'éditeur : le propriétaire a donné son accord aux deux moteurs le 30/12** (« Oui, essayez-les »). flutter_quill 11.6.0 : 45 paquets, 8,2 Mo. fleather 1.28.0 : 7 paquets, 2,4 Mo. Source : pub.dev ; déjà dans `C:/Users/HP/dev/pub-cache`. **Mesuré sur son téléphone le 31/12 : flutter_quill est choisi.** Les chiffres et la raison : [ESPACE-AUTEUR.md](ESPACE-AUTEUR.md), partie 6. L'application d'essai est retirée. flutter_quill est dans `mobile/` depuis le 31/12. **Attention : `flutter pub add --dry-run` télécharge vraiment les paquets.**
- **Nouvelle œuvre : approuvée le 30/12 au soir** (« Oui, la suite »), installée à 23 h 36. 85 essais sur le PC, cinq tailles d'écran, textes à 200 %. Marchent vraiment : le titre qui se dessine sur la couverture, le genre, les cinq réglages, huit photos et neuf couleurs, « Enregistrer pour plus tard », la fiche qui attend si on ferme, et **Modifier** dans les options d'une œuvre.
  - « Commencer à écrire » crée l'œuvre et le dit : l'éditeur est l'étape 4.
  - « Ma photo » ouvre le choix de photos d'Android, sans permission. **À essayer par le propriétaire** : on n'ouvre pas ses photos à sa place.
  - Pas encore fait (ESPACE-AUTEUR.md, 13.2) : pincer et glisser la photo ; montrer le sous-titre et le nom sur la couverture.
  - « Modifier » ouvre les infos (titre, genre, couverture). La grande fiche, avec le statut, les chapitres et le prix, vient avec l'éditeur.
  - Une œuvre qu'on a touchée passe toujours devant les exemples, dont l'âge est inventé.
- **Mes œuvres : approuvée le 30/12 au soir** (« Oui, la suite »), installée à 23 h 19. Mesuré sur le téléphone : 60 images par seconde en défilant, aucune en retard ; 155 Mo. 64 essais sur le PC, cinq tailles d'écran, textes à 200 %. Marchent vraiment : les cinq filtres, l'ordre, la recherche (titres, chapitres, texte), dupliquer, archiver, supprimer, retirer, « Annuler », « Archives et corbeille », et retirer les exemples pour voir la page vide. Le téléphone s'en souvient.
  - Répondent « à une prochaine étape » : l'éditeur, Publier, la page du livre, les textes courts, Importer.
  - Un ajout à la maquette : « Des œuvres d'exemple, pour l'essai. Les retirer », en bas de la liste.
- **Inspiration : approuvée le 30/12 au soir** (« OUI ? ON PASSE à la suite »), nouveaux textes installés à 22 h 50.
- **Inspiration, avis du propriétaire le 30/12 au soir :** « j'aime bien déjà les résultats », mais trop de phrases se comprenaient mal. Les textes sont réécrits le même jour (21 sur 27), selon sa règle : [ORGANISATION.md](ORGANISATION.md), partie 4.
- **Inspiration, avancée à la demande du propriétaire (« OUI. INSPIRATION ») : écrite, essayée, installée sur son téléphone le 30/12 à 17 h 57.** 46 essais sur le PC, cinq tailles d'écran, textes à 200 %. Mesuré sur le téléphone : 60 images par seconde en glissant, au pire 1 en retard par geste ; accueil qui défile, pareil ; ouverture à froid en 1,0 à 2,2 s (3,5 s juste après une installation) ; 176 Mo de mémoire. La fenêtre de partage d'Android s'ouvre. Pas essayés sur le téléphone : l'envoi par WhatsApp et « Image » (ils toucheraient à ses contacts et à ses photos).

| Écran | État |
|---|---|
| Introduction, connexion, inscription, mot de passe, conditions, bienvenue, croix, bonjour | écrits |
| Accueil, barre des cinq menus | écrits, avec des livres d'exemple |
| Mon profil : la personne, les chiffres, les statuts, les réglages, l'aide | écrits, moins ce qui demande le serveur |
| Inspiration : les 27 textes, J'aime, Partager, Favori, Signaler, Bloquer, l'histoire du témoignage | écrits, avec des textes d'exemple |
| Plume, Mes œuvres : filtres, ordre, recherche, panneau d'une œuvre, archives et corbeille | écrits, avec sept œuvres d'exemple |
| Plume, Nouvelle œuvre et Infos : titre, genre, réglages, couverture | écrits ; ce qu'on crée est gardé sur le téléphone |
| L'éditeur : la page, ses outils, les chapitres, l'enregistrement, les quatre premières options | écrits |
| Notes : Écrits, Lectures, Gardés, et la page pour écrire un texte court | écrits, avec des exemples qu'on peut retirer |

**Prochaine action :** vérifier les options d'écriture sur son téléphone, puis l'aperçu du livre, sauf si une idée vient avant de la fenêtre des améliorations.

**Inspiration : ce qui attend le serveur**
- « Copier le lien » répond que les liens marcheront quand SŌZŌ sera en ligne : aucune fausse adresse.
- Le motif d'un signalement n'est envoyé nulle part ; le texte disparaît du téléphone, et le message ne promet pas une relecture.
- La page de l'auteur et la page du livre répondent « à une prochaine étape ».
- « Image » enregistre dans les photos à partir d'Android 10. Avant, elle renvoie vers « Applications ».

**Volontairement absent de cette version :** « Continuer avec Google » et « Mot de passe oublié » (rien derrière pour l'instant), le vrai compte. L'écran le dit : « Essai : n'écrivez pas votre vrai mot de passe. » Un bouton dont l'écran n'existe pas encore répond « à une prochaine étape ».

**À faire avant de relier l'application au serveur**
- La liste de mots de « Proposer » doit passer à 2 000 mots au moins.
- L'inscription demandera le code à 6 chiffres reçu par e-mail, dès l'inscription (choix du propriétaire, 30/12).
- La session du compte ira dans le coffre du téléphone ; aujourd'hui rien de secret n'est gardé.
- La petite mémoire (`sozo/telephone`) n'est écrite que pour Android ; il faudra la même pour l'iPhone.

**Ce que ces essais ont appris**
- Quand le clavier efface le titre, un champ sans clé fixe est recréé et perd ce qu'on écrit. Chaque champ a donc sa clé, et un essai le vérifie.
- Le câble USB peut se couper sans prévenir (30/12). `adb devices` d'abord ; s'il disparaît, changer de prise. Installer par `adb install -r` : envoyer le fichier par `adb shell pm install-write` l'abîme sous Windows.
- Pendant qu'une page glisse, un toucher est perdu. Le ressort de Flutter met près d'une seconde à se poser : le nôtre (`PoseVite`) une demi-seconde, et un essai le mesure.
- Dans un essai, une photo demandée par l'application n'arrive jamais : `outils.dart` les charge toutes d'avance. Et l'affiche voisine existe hors de l'écran : viser avec `hitTestable()`.
- Une encre posée par `ColorFiltered` déborde sur tout l'écran si elle n'est pas dans un `ClipRect`.
- `dart format` suit la largeur de 160 écrite dans `analysis_options.yaml`.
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
| 30/12/2026 | L'entrée et l'accueil sont approuvés sur son téléphone. Ensuite : Inspiration. |
| 30/12/2026 | Inspiration est approuvée. Ensuite : Mes œuvres. |
| 30/12/2026 | Mes œuvres est approuvée. Ensuite : Nouvelle œuvre. |
| 30/12/2026 | Nouvelle œuvre est approuvée. Ensuite : l'éditeur. |
| 30/12/2026 | Accord pour essayer flutter_quill et fleather sur le téléphone. En attendant, continuer les autres écrans : Notes et Mon profil. |
| 31/12/2026 | Notes, Mon profil et l'éditeur sont approuvés. Les options d'écriture sont gardées. |
| 31/12/2026 | Une fenêtre à part pour les idées, qui n'écrit rien. Chaque nouveauté passe par un débat à cinq ; le propriétaire décide à la fin. |
| 30/12/2026 | Les textes d'Inspiration : des pensées qui inspirent, avec une touche de foi, claires dès la première lecture. |
| 30/12/2026 | Le propriétaire est aussi l'administrateur du système. L'adresse de contact est réglée. |

## Décisions à demander, une par une

| Question | Quand |
|---|---|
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
