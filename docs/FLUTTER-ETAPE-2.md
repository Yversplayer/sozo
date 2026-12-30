# Étape 2 : cahier des charges de l'application vide et de la page d'essai

> **REMPLACÉ, mis à jour le 30/12/2026 : ne pas écrire l'application d'après ce texte.** La maquette bordeaux et or décrite ici n'a pas été retenue. Pour les menus, les adresses, les couleurs, les polices et l'icône, ce sont ces textes qui comptent : [ORGANISATION.md](ORGANISATION.md) (les cinq menus : Accueil, Inspiration, Plume, Notes, Mon profil ; à lire en premier), [STYLE.md](STYLE.md), [ENTREE.md](ENTREE.md), [LECTURE.md](LECTURE.md), [ESPACE-AUTEUR.md](ESPACE-AUTEUR.md) et [le logo](logo/LISEZ-MOI.md).
>
> Restent utiles, quel que soit le style : les limites, les outils, l'organisation du projet, les barres du système, la règle des polices fournies avec l'application, la composition du texte, les contrôles et l'essai sur le téléphone.

Écrit le 28/12/2026 par la session « SŌZŌ : développer l'application Flutter ». Gardé pour ses parties techniques et comme trace du premier essai.

Références : [les cinq onglets](maquettes/etape-2-onglets.png), [la page d'essai](maquettes/etape-2-page.png) et [ses trois ambiances](maquettes/etape-2-ambiances.png), non retenus ; [la méthode de mise en lignes](maquettes/etape-2-composer.js), déjà vérifiée dans la maquette (chaque ligne finit exactement au bord). Plan : [AUDIT-FLUTTER.md](AUDIT-FLUTTER.md), parties 3 et 7. État : [JOURNAL-FLUTTER.md](JOURNAL-FLUTTER.md).

## But

Une application Android qui s'ouvre vite, avec cinq onglets encore vides et une page de livre à juger. Le propriétaire doit pouvoir dire : « elle s'ouvre et se parcourt sans accroc, et la page me plaît ».

## Limites

- Écrire seulement dans `sozo/mobile/`, `sozo/.github/workflows/application.yml` et `sozo/docs/JOURNAL-FLUTTER.md`. Ne pas toucher au site, au serveur ni au fichier `supabase-actif.yml`.
- Aucun commit, envoi, mise en ligne, compte ni paiement. Ni stash, ni reset, ni changement de branche : d'autres sessions travaillent dans ce dossier.
- Aucun appel au serveur : l'application d'essai n'a pas la permission Internet en version finale.
- Dépôt public : aucun secret, aucun numéro de série, aucune faille décrite. Ne jamais ouvrir la clé Android de production ; la version d'essai se signe avec la clé de débogage du PC.
- Ne jamais citer le recueil personnel « Sōzō ». Les textes d'essai ci-dessous sont inventés.
- Téléchargements permis (tous reçus, sauf les règles de coupure) : Gradle 9.5.0, moteur Flutter arm64, bibliothèques de construction, paquets `go_router` 18.2.1 et `flutter_riverpod` 3.5.0 avec leurs dépendances, polices Inter et Cormorant Garamond en .ttf (google/fonts), règles de coupure `hyph-fr.pat.txt` si le propriétaire a dit oui (9 674 octets, licence MIT, hyphenation/tex-hyphen sur GitHub). Tout autre téléchargement demande son accord, avec la taille et la source.

## Outils

`. /c/Users/HP/dev/outils.sh` dans bash. Il coupe les statistiques de Flutter et de Dart ; pour `android`, ajouter `--no-metrics`. Ne pas lancer `android init`. Java 25 convient, la première construction l'a montré.

## Projet

- Dossier `sozo/mobile`, Android et iOS seulement. Identifiant provisoire `essai.sozo.mobile`, nom du paquet Dart `sozo`, nom affiché « Sōzō essai » (l'ancienne application « Sōzō » reste sur le téléphone).
- Version 0.1.0. Android 7 au minimum, iOS 15 au minimum. Portrait. `android:allowBackup="false"`.
- Icône : la plume dorée du site (`assets/plume-masque-512.png`, `assets/plume-512.png`). Ouverture sur fond blanc, sans éclair.
- Dossiers : `lib/noyau/` (thème, icônes, éléments communs, composition du texte), `lib/fonctions/accueil/` (les cinq onglets), `lib/fonctions/lecture/` (page d'essai). Riverpod pour les réglages de lecture, go_router pour les onglets et la page plein écran. Pas de paquet pour les icônes : les tracés du site sont dessinés par l'application.
- Noms et commentaires en français, comme dans le reste du dépôt.

## Apparence (valeurs du site, thème clair, par défaut sur téléphone)

| Élément | Valeur |
|---|---|
| Fond, surface, surface 2 | `#FFFFFF`, `#F3F0EB`, `#E9E4DC` |
| Encre, gris | `#241C1D`, `#66595A` |
| Bordeaux, texte dessus, texte bordeaux | `#6B0F1A`, `#F8F5EB`, `#7A1A26` |
| Or, texte dessus, texte or | `#D4AF37`, `#2A1A06`, `#7A5C17` |
| Trait fin | encre à 9 % |
| Titre d'écran | Cormorant 600, 34, interligne 1,05, resserré de 1 % |
| Titre d'un état vide | Cormorant 600, 25 |
| Texte | Inter 15,5, interligne 1,5, centré, 27 caractères de large au plus |

**Barre d'onglets** : flottante, à 10 des bords et du bas (au-dessus de la zone des gestes Android), coins 26, trait fin, ombre douce. Icônes 22, pastille active 14 × 5 de marge, coins 13, bordeaux à 9 %. Libellés Inter 600, 11. Actif `#7A1A26`. Inactif : encre à 64 % (58 % sur le site ne suffit pas pour un texte de 11 : contraste 4,2 au lieu de 4,5). « Écrire » : rond doré de 52, remonté de 30, dégradé `#F2D98C` → `#D4AF37` → `#9C7426`, plume `#3A2410`, anneau blanc de 5. Fond blanc opaque : pas de flou, trop coûteux sur un téléphone modeste et invisible ici.

**Carte de la page d'essai** (Découvrir) : coins 24, dégradé bordeaux `#5C0E1B` → `#2E060D` avec lueur en haut à gauche, titre Cormorant 600 27 en `#FFF7EA`, bouton doré de 50 de haut, coins 15.

**Textes exacts** : voir l'image. Découvrir « Les livres arriveront ici / Cette première version sert à essayer l'application. » · Rechercher « La recherche arrivera ici / Livres, écrits, auteurs et Bible, au même endroit. » · Écrire « Votre atelier arrivera ici / Une pensée, un poème, ou un livre entier, page après page. » · Notes « Vos notes arriveront ici / Passages, versets et marque-pages, rangés ensemble. » · Profil « Votre compte arrivera ici / Vos lectures, vos abonnements et vos réglages. » et « Version d'essai 0.1 ».

**Barres du système** (vu sur le téléphone le 29/12/2026) : en bas, les trois boutons d'Android prennent 47 de haut, sur un fond gris foncé que l'application doit remplacer. Dessiner jusqu'aux bords, barre du système transparente et sans voile (`systemNavigationBarContrastEnforced: false`), boutons foncés sur fond clair, clairs en ambiance sombre. La barre d'onglets et les boutons de la page se placent au-dessus, d'après la hauteur réelle (`MediaQuery.viewPaddingOf`), jamais d'après une valeur fixe : un téléphone à gestes a une barre plus basse. La maquette ne montre pas ces boutons.

**Polices :** un thème du téléphone peut remplacer la police du système (vu au premier essai). Chaque texte utilise donc Inter ou Cormorant fournies avec l'application, y compris les messages de Flutter et les textes par défaut. Un test vérifie que chaque caractère affiché existe dans la police fournie ; sinon Android prendrait la sienne.

## Gestes

- Toucher un onglet ou glisser du doigt vers l'onglet voisin. La barre ne bouge pas. Chaque onglet garde sa place.
- Bouton retour d'Android : depuis un autre onglet, revenir à Découvrir ; depuis Découvrir, quitter.
- « Ouvrir la page » ouvre la page en plein écran ; retour par la flèche ou par Android.
- Dans la page : glisser ou « Précédente / Suivante ». Une page plus longue que l'écran défile. Mouvement réduit respecté.

## La page d'essai

Fonds et encres : clair `#FFFDF8` / `#2A1014`, sépia `#F1E3C8` / `#3B2C1C`, sombre `#15120F` / `#E9E1D4`. Gris : `#6E5A57`, `#6E5A43`, `#A79E91`. Lettrine et repères dorés : `#7A5C17` en clair et sépia, `#E3C76A` en sombre. Boutons du bas : encre à 7 %, jamais une couleur fixe (sur le site, « Suivante » devient illisible en sombre).

Texte : Cormorant 400, taille 21, interligne 1,62, espace entre paragraphes 0,62 fois la taille, marges de 16. Chiffres alignés dans « Page 1 ».

Mesures lues dans les fichiers de polices, pour 1 000 unités : Cormorant Garamond a des capitales de 625, une hauteur d'x de 386, une ascendante de 924 et une descendante de 287. Taille de la lettrine sur deux lignes : `(interligne + 0,625 × corps) / 0,625`, soit 75,4 pour un corps de 21. **Attention :** ce sont des polices variables, et Cormorant commence à la graisse 300. Fixer l'axe `wght` à 400 ou 600 et vérifier par une image que le texte n'est pas trop fin. Fichiers déjà reçus et contrôlés : `C:\Users\HP\dev\telechargements\polices` ; copier aussi les licences `OFL.txt`.

**Composer comme un livre**
1. Une seule mesure du paragraphe sur une ligne infinie (`TextPainter`), puis la position de chaque point de coupure possible. Ne pas mesurer chaque mot : trop lent sur ce téléphone.
2. Points de coupure : espaces, et règles françaises (`hyph-fr`). Au moins 2 lettres avant et 3 après, jamais devant une finale muette, jamais dans un mot de moins de 5 lettres.
3. Choisir toutes les lignes ensemble (Knuth et Plass, voir `maquettes/etape-2-composer.js`) : pas deux coupures de suite, pas de bout de mot seul en dernière ligne.
4. Répartir l'espace restant : d'abord un peu entre les lettres (1,2 % de la taille au plus), le reste entre les mots.
5. Espace fine insécable devant `: ; ! ?` et dans les guillemets.
6. Lettrine sur deux lignes : haut calé sur les capitales de la première ligne, pied sur la ligne de base de la deuxième, bord gauche de la lettre sur la marge. Seulement si le texte commence par une lettre. Prévoir É, À, Q, J.
7. Garder pour chaque ligne sa place dans le texte d'origine : les passages gardés en auront besoin.
8. Le lecteur d'écran lit le paragraphe entier, sans les traits de coupe.

Le calcul (pur Dart, sans écran) est séparé du dessin, pour être testé seul. La page voisine est préparée avant le geste.

**« Aa »** : A− et A+ (de 17 à 29, par pas de 2), et l'ambiance Clair, Sépia, Sombre. Gardé en mémoire seulement. La taille de texte choisie dans Android doit aussi marcher, sans casser les écrans.

**Page 1** : le texte de l'image.

**Page 2**

> — Vous écrivez un livre ? demanda le gardien en rallumant la lampe.
>
> Elle hésita. Un livre, c'était un grand mot. Elle avait quelques pages, des ratures, une histoire de grand-mère racontée tant de fois qu'elle craignait de la perdre.
>
> — J'écris pour ne pas oublier, répondit-elle.
>
> Le gardien hocha la tête, comme s'il comprenait parfaitement. Puis il posa devant elle un cahier neuf, à la couverture bordeaux, et s'éloigna sans faire de bruit.

**Page 3** (poème : ni justifié, ni coupé, sans lettrine)

> Une lampe, une table, / un mot qui revient, / la nuit, formidable, / tient dans une main.
>
> Demain, sous une autre / lampe, un inconnu / lira cette page / comme un mot reçu.

## Contrôles

- `dart format`, `flutter analyze` sans remarque, `flutter test`.
- Coupures : une soixantaine de mots français vérifiés, dont « bibliothèque », « extraordinaire », « patiemment », « recommençait ».
- Composition, à toutes les tailles et de 300 à 420 de large : chaque ligne pleine finit au bord (à 0,5 près), aucun mot perdu ni doublé, aucun espace démesuré.
- Écrans : cinq onglets, geste, retour d'Android, ouverture et fermeture de la page, taille, ambiances, contraste du bouton « Suivante » au moins 4,5 dans les trois, texte Android agrandi à 200 % sans débordement.
- Images de référence (cinq onglets, page en trois ambiances, 360 × 820, avec une barre du système de 47 puis de 24 en bas), comparées à la maquette. Elles tournent sur ce PC seulement.
- Règle du projet : tout nouveau garde-fou doit être vu échouer quand on retire son code. Ne jamais affaiblir un test.
- `application.yml` : sur un changement dans `mobile/`, trois tâches (vérifier, construire Android, construire iPhone sans signature sur macOS). Droits `contents: read`, aucun secret, aucun paquet publié, Flutter pris par son étiquette officielle 3.50.4 plutôt que par une action d'un tiers. Il ne tournera qu'après un envoi, donc avec l'accord du propriétaire : ne pas annoncer que l'iPhone passe avant de l'avoir vu.

## Essai sur le téléphone

Redmi 14C. `adb` ne sert qu'à SŌZŌ (règle complète dans le journal). L'installation par le câble marche depuis le 29/12/2026. Prévenir le propriétaire juste avant chaque installation : une fenêtre s'ouvre quelques secondes sur son téléphone, et il doit toucher « Installer ». Sans réponse, `adb` dit `INSTALL_FAILED_USER_RESTRICTED` : le prévenir, puis relancer. En dernier recours, copier le fichier APK et l'installer à la main ; ne pas lui faire créer de compte Mi. Rogner aussitôt chaque capture de 80 pixels en haut, car cette barre montre ses notifications. Mesurer en mode profil : temps d'ouverture, images perdues en changeant d'onglet et de page. But : ouverture sous 2 secondes, au moins 95 % des images à temps pour 60 par seconde, paquet arm64 sous 20 Mo. Repère, avec l'application vide : ouverture en 0,7 et 0,8 s, 1,7 s la première fois, paquet de 14 Mo. Les lignes d'erreur « Miui », « HWUI » ou « perfctl » du journal viennent du système, pas de l'application.

## Fini quand

1. Les contrôles locaux passent, et l'APK arm64 est construit.
2. Il est installé sur le Redmi 14C, avec une capture réelle comparée à la maquette et les mesures de vitesse. Sans téléphone relié : APK prêt, et le dire.
3. Le journal est à jour (outils confirmés, état, prochaine action), sans rien de commité.
4. Le rapport dit ce qui est vérifié, ce qui ne l'est pas, et finit par 🔴 🟠 🟢 🚦.
