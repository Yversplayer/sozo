# SŌZŌ : audit avant l'application Flutter (Android et iPhone)

> **Plan d'origine, du 28/12/2026.** Depuis, le propriétaire a approuvé le style, choisi le logo et demandé cinq menus : [ORGANISATION.md](ORGANISATION.md), [STYLE.md](STYLE.md), [logo](logo/LISEZ-MOI.md), [ENTREE.md](ENTREE.md), [LECTURE.md](LECTURE.md), [ESPACE-AUTEUR.md](ESPACE-AUTEUR.md). En cas de différence, ces textes comptent. L'étude du serveur, des boutiques et des coûts reste valable.

Fait le 28 décembre 2026 sur le code du dépôt (dernier changement : `82d4e3a`, 22/11/2026). Rien n'a été modifié, installé, effacé ni mis en ligne pendant cet audit.

Ce document peut être publié avec le dépôt : il ne contient ni secret ni faille. Les points de sécurité ont été donnés à part au propriétaire.

**Pour décider, lisez les parties 1, 2 et 3.** Les suivantes donnent les preuves et les détails techniques. Une preuve comme `app/lire.js:276` veut dire « fichier `app/lire.js`, ligne 276 ».

Sommaire : [1. Diagnostic](#1-le-diagnostic-en-une-page) · [2. Vos décisions](#2-ce-que-vous-seul-pouvez-décider) · [3. Plan](#3-le-plan-étape-par-étape) · [4. Fonctionnalités](#4-les-fonctionnalités--état-preuve-et-décision) · [5. Vente et boutiques](#5-vendre-dans-lapplication--ce-que-permettent-apple-et-google) · [6. Serveur](#6-le-serveur--le-garder-et-ladapter) · [7. Architecture Flutter](#7-larchitecture-flutter-proposée) · [8. Paquet Android et clé](#8-lapplication-android-actuelle--nom-de-paquet-et-clé) · [9. iPhone sans Mac](#9-construire-pour-iphone-sans-mac) · [10. SŌZŌ aujourd'hui](#10-comment-sōzō-fonctionne-aujourdhui) · [11. Vérifié ou non](#11-ce-qui-a-été-vérifié-et-ce-qui-ne-la-pas-été) · [Annexes](#annexe-a--les-155-routes-du-serveur)

---

## 1. Le diagnostic en une page

**SŌZŌ est presque complet sur le web.** Sur 73 fonctions examinées, 52 sont complètes, 13 sont partielles (dont cinq qui ne marchent bien que sur ordinateur) et 6 sont prêtes mais attendent un réglage que vous seul pouvez poser. Les 2 dernières, bloquer une personne et ranger ses livres en collections, n'existent pas encore.

**Le serveur est fiable : il faut le garder.** Il porte toutes les règles importantes : qui peut lire quelle page, qui a payé quoi, ce qui revient à chaque auteur. Il a 257 tests automatiques. La nouvelle application s'y branchera. Il faut lui ajouter quelques entrées pour les téléphones, sans toucher à celles que le site utilise.

**La partie téléphone est à refaire.** L'application Android actuelle est le site web, emballé. Elle garde quatre faiblesses :

- la lecture sans réseau est limitée, et la position ou les notes prises sans réseau ne sont pas gardées ;
- on reprend sa lecture à la page, pas à la ligne ;
- les notifications passent par le navigateur ;
- écrire un livre sur téléphone se fait dans un écran conçu pour l'ordinateur.

**Apple et Google limitent la vente dans l'application.** Aujourd'hui, une application de leur boutique ne peut pas vendre des pages par Mobile Money au Congo. Elle peut, en revanche, faire lire ce qui a été acheté ailleurs. Je recommande donc : **on lit dans l'application, on achète sur le site.** Vos règles de paiement ne changent pas et aucune commission n'est due aux boutiques.

**Quatre points n'attendent pas Flutter :**

1. **Les sauvegardes.** L'offre gratuite de Supabase n'en fait pas, et un accident pourrait effacer les textes des auteurs. Depuis le 29/12, une copie chiffrée est prête à partir chaque nuit. Il reste à l'allumer : [SAUVEGARDE.md](SAUVEGARDE.md), partie 2.
2. **Les e-mails.** Aucun e-mail ne part du site en ligne (`render.yaml:57`). « Mot de passe oublié » ne peut donc pas marcher.
3. **La date du 21 janvier 2027**, repoussée au 27 février 2027 par l'envoi du 29/12/2026. GitHub arrête les tâches automatiques d'un dépôt public après 60 jours sans changement, et le dernier datait du 22/11/2026. Sans cette tâche, la base peut se mettre en pause après une semaine calme, et SŌZŌ s'arrête, comme le 18/11/2026.
4. **Les pages légales.** Ce sont encore des brouillons avec des blancs (`app/cgu.html:25`, `app/confidentialite.html:25`). Apple et Google exigent une politique de confidentialité complète.

**Recommandation générale.** Garder le serveur et les données, construire une application neuve centrée sur la lecture, étape par étape, pendant que le site actuel reste en ligne du début à la fin.

---

## 2. Ce que vous seul pouvez décider

| N° | Question | Recommandation | Pourquoi | Avant l'étape |
|---|---|---|---|---|
| 1 | Comment vendre dans la première version ? | Lire dans l'application, acheter sur le site. | Permis par Apple et par Google, sans commission, sans changer vos règles. Détails en partie 5. | 1 |
| 2 | Quel nom de domaine et quel nom technique définitif ? | Acheter un domaine à vous, et en tirer un nom neuf. | Le nom technique ne peut plus changer après la publication. L'actuel dépend d'une adresse de Cloudflare et finit par « twa », le nom de l'emballage web. | 2 |
| 3 | Comptes Google et Apple : à votre nom ou au nom d'une organisation ? | À votre nom si SŌZŌ n'a pas de société enregistrée. | Votre nom légal sera public dans les deux boutiques. Un compte Google personnel demande un essai avec 12 personnes pendant 14 jours. Une organisation doit avoir un numéro D-U-N-S. | 7 |
| 4 | Que mettre dans les blancs des pages légales ? | Éditeur, adresse, contact, âge minimum, remboursements, durées, droit applicable. | Sans ces pages, aucune boutique n'accepte l'application. Une relecture par un juriste est conseillée. | 0 |
| 5 | Où ranger les sauvegardes, et quelle adresse enverra les e-mails ? | Un coffre Cloudflare à vous ([SAUVEGARDE.md](SAUVEGARDE.md)), et une adresse réservée à SŌZŌ. | Vous saisissez vous-même les clés et les mots de passe. | 0 |
| 6 | Publier avant ou après l'atelier de livres sur téléphone ? | Avant : lecture, Bible, notes et écrits courts d'abord. | L'atelier du site reste ouvert aux auteurs. Mais votre règle est « auteurs d'abord » : c'est à vous de dire si cet ordre vous va. | 6 |
| 7 | Le dépôt reste-t-il public ? | Oui. | Les machines Mac de GitHub sont gratuites et sans limite pour un dépôt public. Aucun secret n'y entre. | 2 |
| 8 | Quelles polices pour les couvertures ? Une photo de profil ou non ? | Des polices libres proches des actuelles. Pas de photo dans la première version. | Cinq des sept polices proposées dépendent de l'appareil. Une photo demande une modération de plus. | 3 |
| 9 | Accepter de ne pas reprendre trois choses telles quelles ? | Oui, voir la fin de la partie 4. | Une n'est qu'une démonstration, les deux autres sont remplacées par mieux. | 3 |

### Ce que cela coûte

| Dépense | Prix | Quand |
|---|---|---|
| Hébergement (Cloudflare, Render, Supabase) | 0 $ par mois, dans les limites de la partie 6 | Aujourd'hui |
| Notifications (Firebase) | 0 $ | Étape 6 |
| Compilation Android et iPhone | 0 $ dans les limites de la partie 9 | Étape 2 |
| Compte développeur Google | 25 $ une seule fois | Étape 7 |
| Compte développeur Apple | 99 $ par an | Étape 7, pas avant |
| Nom de domaine | Prix à vérifier au moment de l'achat | Avant l'étape 2 |

---

## 3. Le plan, étape par étape

**Pour démarrer, il suffit d'approuver l'étape 0 et de répondre à la question 1.** Chaque étape suivante s'approuve séparément.

**Ce qui reste vrai à chaque étape**

- Le site, l'administration, le serveur et la base restent en ligne du début à la fin. L'ancienne application Android aussi, puisqu'elle affiche le site.
- À partir de l'étape 2, chaque étape se termine par une application installable et une liste d'essais que vous pouvez faire vous-même.
- Vous voyez et validez les maquettes avant que les écrans soient codés.
- Aucun téléchargement, achat, envoi de code ou mise en ligne sans votre accord.

### Étape 0. Préparer le terrain

- **On fait :** la mise en route de la sauvegarde de nuit ([SAUVEGARDE.md](SAUVEGARDE.md)), l'activation des e-mails, la copie de secours de la clé Android, les pages légales, vos décisions de la partie 2.
- **Vous recevez :** une sauvegarde relue et restaurée sur une base d'essai, et `REPRISE.md` mis à jour.
- **C'est réussi si :** un vrai e-mail « mot de passe oublié » arrive, et si la base restaurée contient bien les livres.
- **Il faut de vous :** les mots de passe et les clés à saisir, les informations légales. Avant le 27/02/2027 : autoriser un nouvel envoi de code, ou cliquer sur « Enable workflow » dans GitHub.

### Étape 1. Adapter le serveur

- **On fait :** les ajouts de la partie 6 : connexion d'une application, catalogue par nouveautés, téléchargement par chapitre, position exacte, actions sans doublon, « Signaler » partout, « Bloquer », filtre des textes choquants, suppression de compte complète. Les tests du serveur seront aussi lancés tout seuls à chaque changement, ce qui n'est pas le cas aujourd'hui.
- **Vous recevez :** un serveur qui sait parler à une application, et un site inchangé.
- **C'est réussi si :** les 257 tests actuels et les nouveaux passent, sur SQLite et sur PostgreSQL.
- **Il faut de vous :** l'accord pour la mise en ligne, et la décision 1.

### Étape 2. Mettre en place Flutter

- **On fait :** l'installation des outils, une application vide avec les cinq onglets, vos couleurs et vos polices, les contrôles automatiques à chaque changement, et un essai du rendu d'une vraie page de livre.
- **Vous recevez :** SŌZŌ sur votre téléphone Android, encore vide mais navigable, et la page d'essai à juger.
- **C'est réussi si :** l'application s'ouvre et se parcourt sans accroc, et si la page d'essai vous plaît (lettrine, texte justifié, coupures de mots).
- **Il faut de vous :** un vrai téléphone Android avec un câble, et l'accord pour télécharger Flutter (1,87 Go, storage.googleapis.com) et Android Studio (1,52 Go, page officielle developer.android.com). Android Studio télécharge ensuite des composants : leur taille vous sera donnée avant.

### Étape 3. Entrer et trouver un livre

- **On fait :** compte, Découvrir, Rechercher, fiche de livre, couvertures, Profil, paramètres.
- **Vous recevez :** une application où l'on se connecte et où l'on trouve un livre.
- **C'est réussi si :** votre compte du site marche dans l'application, si une même couverture est identique sur deux téléphones, et si une coupure de réseau s'explique par une phrase claire.
- **Il faut de vous :** la validation des maquettes et la décision 8.

### Étape 4. Lire

- **On fait :** la liseuse complète : pages gratuites, achetées, payantes et programmées, réglages, marque-pages, passages gardés, recherche, voix, commentaires en fin de chapitre.
- **Vous recevez :** l'écran le plus important de SŌZŌ.
- **C'est réussi si :** on lit un livre entier sans attente entre les pages, si l'on ferme au milieu d'un paragraphe et que l'on y revient, et si les droits sont exactement ceux du site.
- **Il faut de vous :** plusieurs soirées de lecture réelle et vos remarques.

### Étape 5. Lire sans réseau, les notes et la Bible

- **On fait :** le téléchargement par chapitre ou par livre, chiffré sur le téléphone, la file des actions en attente, l'onglet Notes, la Bible entière dans l'application.
- **Vous recevez :** une application utile en mode avion.
- **C'est réussi si :** en mode avion on lit, on note et on cherche dans la Bible, puis si tout arrive une seule fois au serveur au retour du réseau.
- **Il faut de vous :** quelques essais en mode avion.

### Étape 6. Les écrits, la communauté et les notifications

- **On fait :** lire et publier des écrits courts, commenter, suivre, partager, signaler, bloquer, et les notifications du téléphone.
- **Vous recevez :** la vie de SŌZŌ dans l'application.
- **C'est réussi si :** entre deux téléphones, on publie, on commente, on signale et on bloque, et si une notification arrive quand l'application est fermée.
- **Il faut de vous :** la création du projet Firebase (gratuit) et la saisie de sa clé sur le serveur.

### Étape 7. Sécurité, confort, vitesse et iPhone

- **On fait :** une relecture de sécurité, les essais avec grands caractères et lecteur d'écran, sur réseau lent et sur un téléphone modeste, puis la version iPhone par TestFlight, l'outil d'essai d'Apple.
- **Vous recevez :** une version prête pour les boutiques, et SŌZŌ sur un iPhone.
- **C'est réussi si :** la liste de contrôle est entièrement verte.
- **Il faut de vous :** les comptes Google (25 $) et Apple (99 $ par an), la décision 3, et l'accès à un iPhone.

### Étape 8. Publier

- **On fait :** l'essai fermé de Google avec 12 personnes pendant 14 jours de suite (compte personnel), les fiches des boutiques, puis la publication sur Android et ensuite sur iPhone.
- **Vous recevez :** SŌZŌ dans Google Play, puis dans l'App Store.
- **C'est réussi si :** les deux boutiques acceptent l'application.
- **Il faut de vous :** 12 testeurs, et un compte de démonstration pour l'examinateur d'Apple.

### Étape 9. L'atelier et l'éditeur de livre sur téléphone

- **On fait :** écrire, corriger, mettre en page, importer, fixer les prix, programmer et suivre ses revenus depuis un téléphone.
- **Vous recevez :** une mise à jour qui donne aux auteurs tout leur atelier.
- **C'est réussi si :** un auteur crée, écrit et publie un livre sans ordinateur, et si une même page ouverte sur le site et sur le téléphone n'est jamais écrasée en silence.
- **Il faut de vous :** un ou deux auteurs pour l'essayer.

### Étape 10. Terminer la transition

- **On fait :** le retrait de l'ancienne application d'essai, et le bouton « Installer » du site qui mène aux boutiques.
- **Vous recevez :** une seule application officielle, et un site qui y conduit.
- **C'est réussi si :** le bouton du site ouvre la bonne boutique, et si les téléphones d'essai sont passés à la nouvelle application.
- **Il faut de vous :** prévenir les personnes qui ont l'ancienne application.
- **Ce qui reste sur le site :** l'achat, l'administration, l'atelier sur ordinateur, la lecture sur ordinateur.

---

## 4. Les fonctionnalités : état, preuve et décision

**Les états**

- **Complète** : la fonction marche sur le site.
- **Partielle** : une partie manque, ou ne marche bien que sur ordinateur.
- **Inactive** : le code est prêt, mais un réglage manque en ligne.
- **Absente** : rien n'existe.

**Les décisions**

- **Conserver** : même fonction, mêmes règles, écran redessiné pour le téléphone.
- **Améliorer** : on garde, et on comble un manque précis.
- **Reconstruire** : le fonctionnement lui-même est repensé pour le téléphone.

La dernière colonne donne l'étape du plan. « Site » veut dire que la fonction reste sur le site.

### Compte et arrivée

| Fonction | État | Preuve | Décision | Dans l'application | Étape |
|---|---|---|---|---|---|
| Créer un compte, se connecter | Complète | `app/connexion.js:162`, `backend/comptes.py:53`, `backend/comptes.py:95` | Conserver | Même compte que sur le site. La connexion est gardée dans le coffre sécurisé du téléphone. | 3 |
| Mot de passe oublié, changer d'adresse ou de mot de passe | Inactive | `backend/comptes.py:378`, `backend/comptes.py:341`, `render.yaml:57` | Améliorer | Tout est prêt, mais aucun e-mail ne part. Il faut activer l'envoi. | 0 |
| Voir et fermer ses appareils connectés | Complète | `backend/comptes.py:243`, `app/compte.js:228` | Conserver | Le téléphone apparaîtra dans la même liste. | 3 |
| Accueil d'un nouveau lecteur | Partielle | `app/decouvrir.js:342`, `app/decouvrir.js:217` | Reconstruire | La visite guidée s'ouvre sur ordinateur. Sur téléphone, il n'y a qu'un message. Prévoir trois écrans courts. | 3 |
| Page d'accueil publique | Complète | `index.html` | Conserver | Reste figée, comme vous l'avez décidé. | Site |
| Installer le site comme une application | Complète | `app/ui.js:621` | Conserver | Reste sur le site jusqu'à la publication. | 10 |

### Trouver un livre

| Fonction | État | Preuve | Décision | Dans l'application | Étape |
|---|---|---|---|---|---|
| Découvrir | Partielle | `app/decouvrir.js:82`, `app/decouvrir.js:268`, `app/decouvrir.js:289` | Améliorer | Ajouter sur téléphone le fil des auteurs suivis et « Paraît bientôt », réservés aujourd'hui à l'ordinateur. | 3 |
| Rechercher livres, auteurs et écrits | Partielle | `app/explorer.js:301`, `app/explorer.js:70`, `app/explorer.js:83` | Améliorer | Ajouter les filtres et le tri, absents sur téléphone. | 3 |
| Bibliothèque publique (catalogue) | Complète | `backend/catalogue.py:139`, `app/donnees.js:72` | Reconstruire | Tout le catalogue est rechargé d'un bloc. L'application en gardera une copie et ne demandera que les nouveautés. | 1 et 3 |
| Couvertures | Complète | `app/ui.js:317`, `app/ui.js:249` | Reconstruire | Cinq des sept polices viennent de l'appareil : une même couverture change d'un téléphone à l'autre. Des polices libres seront embarquées, après votre accord. | 3 |
| Fiche de livre | Complète | `app/livre.js:92` | Conserver | Même contenu. Les boutons d'achat suivent la partie 5. | 3 |
| Avis des lecteurs | Complète | `app/livre.js:309`, `backend/avis.py:66` | Améliorer | Ajouter « Signaler » sur un avis. | 3 |
| Suivre un livre (tient lieu de favoris) | Complète | `app/livre.js:355`, `backend/catalogue.py:360` | Conserver | Le mot « Favoris » n'existe pas dans SŌZŌ : on suit un livre, on garde un écrit, on marque une page. | 3 |
| Signaler un livre | Complète | `app/livre.js:296`, `backend/catalogue.py:390` | Conserver | Identique. | 3 |

### Lire

| Fonction | État | Preuve | Décision | Dans l'application | Étape |
|---|---|---|---|---|---|
| Liseuse | Complète | `app/lire.js:168`, `app/lire.js:298` | Reconstruire | Le cœur de l'application : texte dessiné par le téléphone, pages voisines prêtes d'avance, gestes fluides. | 4 |
| Reprendre là où l'on s'est arrêté | Partielle | `app/lire.js:276`, `backend/schema.sql:166` | Reconstruire | Aujourd'hui, seul le numéro de page est retenu, et il est perdu sans réseau. Demain : la ligne exacte, gardée sur le téléphone puis envoyée. | 4 |
| Réglages de lecture (taille, fond, défilement, concentration) | Complète | `app/lire.js:26`, `app/lire.js:488` | Conserver | Mêmes choix, sous le pouce. | 4 |
| Marque-pages | Complète | `app/lire.js:375`, `backend/lecture_plus.py:211` | Conserver | Marchera aussi sans réseau. | 4 |
| Passages gardés et notes personnelles | Complète | `app/lire.js:410`, `backend/catalogue.py:275` | Améliorer | Un passage est retrouvé en cherchant son texte : il se perd si l'auteur corrige la page. Retenir aussi sa place exacte. | 4 |
| Partager un passage en image | Complète | `app/lire.js:464` | Conserver | Avec la fenêtre de partage du téléphone. | 4 |
| Chercher dans un livre | Complète | `app/lire.js:565`, `backend/lecture_plus.py:161` | Améliorer | Marchera aussi sans réseau dans un livre téléchargé. | 4 et 5 |
| Écouter la page | Complète | `app/lire.js:582` | Conserver | Avec la voix du téléphone. | 4 |
| Commentaires de lecture | Complète | `app/lire.js:201`, `backend/pages_commentaires.py:82` | Améliorer | Toujours en fin de chapitre. Ajouter « Signaler » et la modération par l'équipe. | 4 |
| Protection des pages achetées | Complète | `backend/acces.py:131`, `app/lire.js:286` | Conserver | Filigrane au nom du lecteur et copie limitée à 300 signes. | 4 |
| Pages payantes et pages programmées | Complète | `backend/acces.py:86`, `app/lire.js:139` | Conserver | Le serveur décide, comme aujourd'hui. Le texte affiché suit la partie 5. | 4 |
| Télécharger et lire hors ligne | Partielle | `app/telecharger.js:44`, `app/sw.js:39` | Reconstruire | Les pages arrivent une par une, sans taille affichée ni mise à jour. Prévoir : par chapitre, chiffré, taille visible, mise à jour. L'effacement à la déconnexion existe déjà et reste. | 5 |
| Format « planche » (bande dessinée) | Partielle | `app/lire.js:190` | Reconstruire plus tard | Seule une démonstration existe : aucun écran ne permet à un auteur d'en créer. Voir la fin de cette partie. | À décider |

### Bibliothèque personnelle et notes

| Fonction | État | Preuve | Décision | Dans l'application | Étape |
|---|---|---|---|---|---|
| Bibliothèque personnelle, dans Profil | Complète | `app/profil.js:26` | Conserver | Récents, abonnements, mes écrits, téléchargements, achetés, commentaires. | 3 et 5 |
| Carnet « Notes » : passages, citations, versets, marque-pages, écrits gardés | Complète | `app/suivis.js:76`, `app/suivis.js:271` | Conserver | Consultable sans réseau. | 5 |

### Bible

| Fonction | État | Preuve | Décision | Dans l'application | Étape |
|---|---|---|---|---|---|
| Lire la Bible (Louis Segond 1910) | Complète | `app/bible.js:105`, `app/bible/index.json` | Améliorer | Toute la Bible dans l'application (1,4 Mo compressée), lisible sans réseau dès l'installation. | 5 |
| Chercher dans la Bible | Complète | `app/bible.js:144`, `backend/lecture_plus.py:85` | Améliorer | La recherche se fera sur le téléphone, sans réseau. | 5 |
| Verset du jour, versets gardés en couleur | Complète | `backend/lecture_plus.py:105`, `backend/lecture_plus.py:122` | Conserver | Les six couleurs restent. | 5 |
| Références bibliques cliquables dans les textes | Complète | `app/bible-refs.js:16` | Conserver | Identique. | 5 |

### Communauté

| Fonction | État | Preuve | Décision | Dans l'application | Étape |
|---|---|---|---|---|---|
| Lire les écrits (poèmes, récits, contes, pensées, prières) | Complète | `backend/ecrits.py:194`, `app/ecrits-ui.js:61` | Conserver | Identique. | 6 |
| J'aime, garder, partager | Complète | `backend/ecrits.py:489`, `backend/ecrits.py:499`, `app/ecrits-ui.js:87` | Conserver | Identique. | 6 |
| Commenter un écrit et répondre | Complète | `backend/ecrits.py:510`, `app/ecrit.js:57` | Conserver | Correction possible pendant 15 minutes, comme aujourd'hui. | 6 |
| Profil public d'une personne | Complète | `app/auteur.js:38`, `backend/communaute.py:85` | Améliorer | Ajouter « Signaler » et « Bloquer ». Une photo est prévue dans la base (`backend/db.py:360`), mais aucun écran ne la propose. | 6 |
| S'abonner à une personne | Complète | `backend/communaute.py:135`, `app/auteur.js:103` | Conserver | Identique. | 6 |
| Signaler un contenu | Partielle | `backend/ecrits.py:645`, `backend/schema.sql:506`, `app/charte.html:50` | Améliorer | Possible pour un livre, un écrit et ses commentaires. Impossible pour un avis, un commentaire de lecture ou une personne, alors que la charte le promet pour chaque commentaire. | 1 et 6 |
| Charte de la communauté | Complète | `backend/charte.py:36`, `app/ui.js:541` | Conserver | Google exige cet accord avant toute publication : c'est déjà fait. | 6 |

### Écrire

| Fonction | État | Preuve | Décision | Dans l'application | Étape |
|---|---|---|---|---|---|
| Composer et publier un écrit | Complète | `app/ecrits.js:132`, `backend/ecrits.py:290` | Conserver | Le brouillon reste sur le téléphone sans réseau. | 6 |
| Série d'écriture (jours de suite) | Complète | `app/ecrits.js:122`, `backend/ecrits.py:613` | Conserver | Identique. | 6 |
| Dicter son texte | Complète | `app/plume.js:309` | Améliorer | Utiliser la dictée du clavier du téléphone. Voir la fin de cette partie. | 6 |
| Assembler ses écrits en un livre | Complète | `app/ecrits.js:67`, `backend/studio.py:1060` | Conserver | Identique. | 9 |
| Éditeur de livre | Partielle | `app/ecrire.js:148`, `app/ecrire.js:191`, `app/plume-editeur.css:90` | Reconstruire | Conçu pour l'ordinateur : sur téléphone, la barre d'outils déborde et se fait glisser. Demain : une page à la fois, outils au-dessus du clavier. L'éditeur du site reste. | 9 |
| Versions, et conflit entre deux appareils | Complète | `app/ecrire.js:208`, `app/ecrire.js:275`, `backend/studio.py:896` | Conserver | Rien n'est écrasé en silence. | 9 |
| Mise en page du livre | Complète | `app/studio.js:828`, `app/ui.js:382` | Conserver | Mêmes choix de police, d'interligne, de lettrine et de séparateurs. | 9 |
| Correcteur, synonymes, conjugaison | Complète | `app/ecrire.js:373`, `app/ecrire.js:441` | Reconstruire | Même dictionnaire, moteur réécrit pour le téléphone. Licences libres à citer dans l'application. | 9 |
| Relecture par l'intelligence artificielle | Inactive | `app/ecrire.js:417`, `backend/studio.py:512` | Conserver | S'allume quand vous posez la clé Anthropic. L'accord de l'auteur reste demandé. | 9 |
| Outils d'écriture (verset, idées, objectif de mots, remplacer) | Complète | `app/plume.js:129`, `app/plume.js:415`, `app/plume.js:479`, `app/plume.js:500` | Conserver | Identique. | 9 |
| Importer un manuscrit (PDF, EPUB, Word) | Complète | `backend/studio.py:1126`, `app/studio.js:351` | Conserver | Avec le sélecteur de fichiers du téléphone. | 9 |
| Exporter en Word, imprimer | Complète | `backend/studio.py:1102`, `app/studio.js:441` | Conserver | Réservé à l'auteur du livre. | 9 |
| Atelier (pages, chapitres, prix, calendrier, actions groupées) | Partielle | `app/studio.js:912`, `app/studio.js:278`, `app/app.css:539` | Reconstruire | L'accueil et les brouillons conviennent au téléphone. Mais les accès, les dates et les actions groupées passent par un tableau large, qu'il faut faire glisser de côté. | 9 |
| Créer une couverture | Complète | `app/studio.js:686`, `app/studio.js:725` | Reconstruire | Mêmes neuf modèles, avec le nouveau dessin des couvertures. | 9 |
| Programmer une parution | Complète | `backend/acces.py:34`, `app/studio.js:459` | Conserver | Identique. | 9 |
| Corbeilles des pages, des livres et des écrits | Complète | `app/studio.js:544`, `app/studio.js:580`, `backend/ecrits.py:450` | Conserver | Identique. | 6 et 9 |

### Argent

| Fonction | État | Preuve | Décision | Dans l'application | Étape |
|---|---|---|---|---|---|
| Acheter par Mobile Money | Inactive | `app/achat.js:143`, `backend/argent.py:326`, `REPRISE.md:25` | Conserver | Sur le site. Pas dans l'application des boutiques (partie 5). | Site |
| Vérifier ou rembourser un paiement | Complète | `backend/admin.py:265`, `backend/admin.py:297` | Conserver | Travail de l'équipe, sur le site. | Site |
| Mes achats et mes reçus | Complète | `app/compte.js:44`, `app/recu.js:12` | Conserver | Visibles dans l'application. | 3 |
| Offres Plume pour les auteurs | Inactive | `backend/pro.py:26`, `app/achat.js:89` | Conserver | Vendues sur le site. L'application reconnaît l'offre active. | Site et 9 |
| Revenus et demande de reversement | Complète | `app/studio.js:480`, `backend/argent.py:513` | Conserver | C'est de l'argent versé à l'auteur, pas un achat. Rien ne l'interdit dans les règles lues. | 9 |
| Paiement confirmé par un prestataire | Inactive | `backend/argent.py:434` | Conserver | La porte est prête sur le serveur. Aucun prestataire n'est choisi. | Site |

### Notifications

| Fonction | État | Preuve | Décision | Dans l'application | Étape |
|---|---|---|---|---|---|
| Notifications dans SŌZŌ | Complète | `app/notifications.js:16`, `backend/notifications.py:119` | Conserver | Chaque notification ouvrira le bon écran. | 6 |
| Notifications du téléphone | Partielle | `app/sw.js:92`, `backend/schema.sql:384` | Reconstruire | Elles passent par le navigateur. Une vraie application utilise le service de Google et celui d'Apple. | 1 et 6 |
| Choisir ce que l'on reçoit | Complète | `backend/notifications.py:177`, `app/compte.js:380` | Conserver | Mêmes réglages. | 6 |
| E-mails | Inactive | `backend/envois.py`, `render.yaml:57` | Améliorer | Les activer. C'est aussi le moyen permis par les boutiques pour expliquer comment acheter. | 0 |

### Données personnelles et règles

| Fonction | État | Preuve | Décision | Dans l'application | Étape |
|---|---|---|---|---|---|
| Paramètres, thème clair ou nocturne | Complète | `app/compte.js:161`, `assets/theme.js:21` | Conserver | Blanc par défaut, nocturne au choix. | 3 |
| Télécharger mes données | Partielle | `backend/comptes.py:283` | Améliorer | Il manque les avis, les versets, les marque-pages, les abonnements et les commentaires de lecture. | 1 |
| Supprimer mon compte | Partielle | `backend/catalogue.py:465`, `app/compte.js:355` | Améliorer | Existe déjà. À compléter, avec la page web de demande exigée par Google. | 1 |
| Pages légales | Partielle | `app/cgu.html:25`, `app/confidentialite.html:25`, `app/charte.html:61` | Améliorer | Remplir les blancs, puis décrire l'application mobile. | 0 |

### Équipe

| Fonction | État | Preuve | Décision | Dans l'application | Étape |
|---|---|---|---|---|---|
| Administration (9 rubriques) | Complète | `admin/admin.js:106`, `backend/admin.py:140` | Conserver | Reste sur le site, avec sa double vérification. Y ajouter la modération des avis signalés, des commentaires de lecture et des personnes. | Site et 1 |

### Ce qui n'existe pas encore

| Fonction | État | Preuve | Décision | Dans l'application | Étape |
|---|---|---|---|---|---|
| Bloquer une personne | Absente | Aucune route (annexe A), aucune table (annexe B) | À construire | Exigé par Apple et par Google dès que l'on publie des textes d'utilisateurs. | 1 et 6 |
| Ranger ses livres en collections | Absente | Aucune route (annexe A), aucune table (annexe B) | Pas dans la première version | Non demandé jusqu'ici. À rediscuter après la publication. | À décider |

### Trois changements qui demandent votre accord

1. **La planche de bande dessinée.** Proposition : ne pas la reprendre pour l'instant. Aucun écran ne permet à un auteur d'en créer, et la liseuse n'affiche que des images d'exemple (`app/lire.js:192`) : c'est une démonstration. Elle reviendra avec un vrai outil d'auteur, si vous la voulez.
2. **Le bouton de dictée.** Proposition : le remplacer par la dictée du clavier. Les claviers d'Android et d'iPhone dictent déjà dans tous les champs de texte. Le bouton reste sur le site. **Décidé le 30/12 : aucune voix dans l'application**, ni dictée faite par SŌZŌ, ni lecture à voix haute.
3. **Le bouton « Installer » du site.** Proposition : après la publication, il ouvrira la boutique au lieu d'installer le site.

---

## 5. Vendre dans l'application : ce que permettent Apple et Google

Règles officielles lues le 28/12/2026. Les liens sont en annexe C.

### Ce qui est permis, canal par canal

| Canal | Vendre par Mobile Money dans l'application | Lire ce qui a été acheté sur le site | Ce que l'application peut dire | Commission |
|---|---|---|---|---|
| **iPhone** (App Store) | Non | Oui, pour une application de lecture. Les livres sont cités par la règle 3.1.3(a). | Rien qui invite à acheter ailleurs. Apple peut accorder un lien simple vers le site « pour créer ou gérer son compte », sans prix, si l'application ne vend rien. | Aucune si rien n'est vendu. 15 % sur les achats faits avec Apple, pour les petites entreprises. |
| **Android** (Google Play) | Non aujourd'hui | Oui. Google l'accepte pour toute application. | Une phrase comme « Ce livre s'achète sur notre site », sans lien et sans insister. | Aucune si rien n'est vendu. 15 % sur le premier million de dollars par an. |
| **Android** installé depuis le site | Oui | Oui | Libre | Aucune |
| **Le site** | Oui, comme aujourd'hui | Oui | Libre | Aucune |

### Le cas du Congo

- Google Play accepte les achats faits depuis le Congo-Kinshasa, en dollars, et peut y payer les développeurs. L'exception prévue pour les pays sans facturation Google ne s'applique donc pas.
- L'aide de Google ne cite pas le Congo dans sa liste de moyens de paiement. Pour les pays non cités, elle n'indique que la carte bancaire. Vendre par Google Play écarterait donc les lecteurs qui n'ont que le Mobile Money.
- Le Congo n'est dans aucun des programmes de paiement alternatif lus.
- **Cela peut changer le 30 septembre 2027.** Google annonce pour cette date, dans le « reste du monde », un choix élargi des moyens de paiement, avec 10 % de frais sur le premier million de dollars par an. Les conditions exactes pour le Congo sont à relire à ce moment-là.
- L'App Store est ouvert au Congo-Kinshasa depuis avril 2020.

### Recommandation : lire dans l'application, acheter sur le site

| Situation | Sur Android | Sur iPhone |
|---|---|---|
| Page gratuite ou achetée | Elle s'ouvre. | Elle s'ouvre. |
| Page pas encore achetée | « Cette page fait partie de la suite payante. Ce livre s'achète sur le site de Sōzō. » | « Cette page n'est pas dans votre bibliothèque. » |
| Achat confirmé sur le site | La page s'ouvre, avec une notification. | La page s'ouvre, avec une notification. |
| Offre Plume | Active si elle a été prise sur le site. | Active si elle a été prise sur le site. |

Les textes exacts seront soumis à votre accord. Les deux boutiques permettent d'expliquer l'achat en dehors de l'application, par e-mail par exemple. C'est une raison de plus d'activer les e-mails.

### Les autres possibilités, plus tard

- **Une version Android à télécharger sur le site, avec l'achat Mobile Money à l'intérieur.** Aucune règle de boutique ne l'interdit. Elle est plus difficile à installer et à mettre à jour, et il faudrait entretenir deux versions. De plus, Android prévoit d'exiger partout en 2027 un développeur vérifié (25 $), même hors de Google Play.
- **Vendre avec le paiement d'Apple ou de Google.** Utile pour des lecteurs à l'étranger qui ont une carte. Il faudrait décider qui supporte les 15 % : SŌZŌ ou l'auteur.

L'application sera construite pour que l'une ou l'autre puisse s'ajouter sans tout refaire.

### Ce que les deux boutiques exigent aussi

| Exigence | Dans SŌZŌ aujourd'hui |
|---|---|
| Accepter des règles avant de publier | Fait (charte) |
| Signaler un contenu et une personne | En partie |
| Bloquer une personne | À construire |
| Modérer et répondre aux signalements | Fait pour les livres et les écrits, à étendre |
| Filtrer les contenus choquants (Apple) | À construire : aucun filtre automatique aujourd'hui |
| Contact publié | Blanc à remplir |
| Politique de confidentialité complète | Blancs à remplir |
| Supprimer son compte dans l'application | Fait, à compléter |
| Page web pour demander la suppression (Google) | À construire |
| Limite d'âge si un contenu dépasse la classification de l'application (Apple) | À décider avec l'âge minimum |

### Trois risques à connaître avec Apple

- **Le compte obligatoire.** Apple demande de laisser lire sans compte quand l'application n'a pas de vraies fonctions liées au compte. SŌZŌ en a : notes, progression, communauté. L'examinateur peut quand même demander un accès libre. Solution de secours, avec votre accord : ouvrir les extraits gratuits sans compte.
- **Le statut d'application de lecture.** C'est Apple qui juge. Les livres de SŌZŌ sont écrits par ses utilisateurs : Apple peut les traiter comme des « contenus de créateurs » (règle 1.2.1) et demander son propre système d'achat. Solutions de secours : ne proposer sur iPhone que les livres gratuits, ou ajouter l'achat d'Apple. C'est pourquoi Android sera publié en premier.
- **L'offre Plume.** La règle sur la lecture couvre les livres, pas les outils payants des auteurs. Si les avantages de Plume servent sur iPhone, Apple peut demander qu'ils y soient aussi en vente. La question se posera à l'étape 9. D'ici là, Plume sert sur le site.

---

## 6. Le serveur : le garder et l'adapter

### Verdict

| Choix | Avis | Raison |
|---|---|---|
| Garder sans rien changer | Non | L'application marcherait, mais avec une connexion fragile, un catalogue lourd et un vrai manque hors ligne. |
| **Garder et adapter** | **Oui** | Les règles sont écrites une seule fois et testées. Les ajouts ne changent rien pour le site. |
| Remplacer (Firebase, ou l'application branchée directement sur Supabase) | Non | Il faudrait réécrire et reprouver environ 8 100 lignes de règles, dont les paiements et les droits de lecture. Le lecteur n'y gagnerait rien. |

Ce qui justifie la confiance :

- une seule source pour les droits de lecture (`backend/acces.py:86`) ;
- un achat ne peut pas être créé deux fois (`backend/argent.py:330`), et chaque vente est inscrite dans un registre dont la somme égale le montant payé (`backend/schema.sql:232`) ;
- 25 tables sur 43 ont en plus une protection posée dans la base elle-même (`backend/db.py:204`) ;
- la base ne change que par ajouts, jamais par suppression (`backend/db.py:7`) ;
- 257 tests automatiques : 232 ont été relancés avec succès pendant cet audit et aucun n'a échoué. Les 25 autres n'ont pas pu tourner sur ce PC (partie 11).

**À retenir :** Supabase n'héberge que la base. L'application ne doit jamais s'y connecter directement. Elle passe toujours par l'adresse du site, car le serveur refuse les autres chemins (`backend/app.py:239`).

### La connexion d'une application

**Aujourd'hui.** Le navigateur garde un cookie que les pages ne peuvent pas lire (`backend/security.py:143`). Chaque action envoie en plus un petit code qui prouve qu'elle vient du site (`backend/app.py:268`). Ces deux protections visent des attaques propres aux navigateurs.

**Une application pourrait déjà s'en servir** : elle sait garder un cookie et recopier un code. Mais ce serait imiter un navigateur, donc fragile.

**Recommandé : un jeton réservé aux applications.**

1. À la connexion, l'application se présente et reçoit un jeton, qu'elle envoie ensuite dans l'en-tête `Authorization`.
2. Le téléphone le garde dans son coffre sécurisé (Keychain sur iPhone, Keystore sur Android).
3. Le serveur n'en garde que l'empreinte, dans la table `sessions` qui existe déjà (`backend/schema.sql:43`). « Mes appareils » et la déconnexion à distance marchent donc tout de suite.
4. Le petit code des pages web n'est pas demandé pour ces appels, car un navigateur n'envoie jamais ce jeton de lui-même. Pour le site, rien ne change.
5. Le relais Cloudflare transmet déjà les en-têtes (`cloudflare/worker.js:48`).

### Les ajouts à faire

| Ajout | Pourquoi | Preuve du besoin |
|---|---|---|
| Jeton pour les applications | Connexion solide et révocable | `backend/app.py:248` |
| Catalogue par nouveautés, et une route pour un seul livre | Tout est envoyé d'un bloc à chaque ouverture | `backend/catalogue.py:139` |
| Téléchargement par chapitre | Une seule page par appel, et 300 pages au plus en 10 minutes | `backend/catalogue.py:204`, `backend/security.py:238` |
| Position exacte de lecture | Seul le numéro de page est gardé | `backend/schema.sql:166` |
| Place exacte des passages gardés | Seul le texte du passage est gardé | `backend/schema.sql:421` |
| Numéro unique pour chaque action | Une action renvoyée au retour du réseau ne doit pas compter deux fois. Seuls les achats ont ce numéro. | `backend/schema.sql:205` |
| Signaler un avis, un commentaire de lecture, une personne | Exigé par les boutiques | `backend/schema.sql:174`, `backend/schema.sql:506` |
| Bloquer une personne | Exigé par les boutiques | Aucune table |
| Filtrer les textes choquants avant leur publication | Exigé par Apple | Aucun filtre dans le code |
| Appareils mobiles pour les notifications | La table actuelle n'accepte que des navigateurs | `backend/schema.sql:384` |
| Suppression et export de compte complets, page web de demande | Exigé par les boutiques | `backend/catalogue.py:465`, `backend/comptes.py:283` |
| Version minimale de l'application | Pouvoir demander une mise à jour quand une ancienne version ne convient plus | `backend/comptes.py:447` |
| Limites par adresse internet à revoir | Sur les réseaux mobiles, beaucoup de lecteurs partagent la même adresse | `backend/security.py:226` |

### Les limites de l'hébergement gratuit

| Service | Limite gratuite | Conséquence |
|---|---|---|
| Render (serveur) | 512 Mo de mémoire, sommeil après 15 minutes sans visite, 750 heures par mois | SŌZŌ est tenu éveillé toutes les 10 minutes et consomme presque toutes les heures (`cloudflare/worker.js:136`). Elles sont partagées avec un autre projet du même espace. Si elles s'épuisent, le serveur s'arrête jusqu'au mois suivant. |
| Render, au réveil | Seul un vrai navigateur peut réveiller le serveur (constaté le 22/11/2026, `REPRISE.md:283`) | Ni le site ni l'application ne peuvent le réveiller. L'application doit donc rester utile quand il dort. |
| Supabase (base) | 500 Mo, 5 Go de sorties par mois, pause après une semaine sans activité, aucune sauvegarde | Sauvegardes à faire soi-même ([SAUVEGARDE.md](SAUVEGARDE.md)). Les images de couverture sont rangées dans la base et la remplissent. |
| Cloudflare (site et relais) | 100 000 demandes par jour | Large pour un début. |

Ces limites conviennent pour construire et pour lancer. Le premier service à payer, quand de vrais lecteurs en dépendront, sera le serveur : `REPRISE.md:285` note 7 $ par mois, prix à revérifier ce jour-là.

---

## 7. L'architecture Flutter proposée

### L'idée directrice

**Le téléphone d'abord, le réseau ensuite.** L'application montre tout de suite ce qu'elle a déjà, puis se met à jour. C'est ce qui convient à une connexion lente ou coupée.

La règle du projet « aucun faux succès » reste. Une action faite sans réseau s'affiche « en attente d'envoi », jamais « enregistré ».

### Un choix par sujet

| Sujet | Choix | Pourquoi, en une phrase |
|---|---|---|
| Outil | Flutter 3.50 et Dart 3.14 | Un seul code pour Android 7 et plus, et iOS 15 et plus. |
| Rangement du code | Un dossier par fonction, avec trois couches : écran, règles, données | On change un écran sans toucher aux règles, et c'est le découpage que conseille l'équipe de Flutter. |
| État des écrans | Riverpod 3 | Chaque écran sait dire « je charge », « voici » ou « problème », et se teste sans téléphone. |
| Navigation | go_router 18 | Chaque onglet se souvient d'où l'on était, et un lien du site ouvre le bon écran. |
| Échanges avec le serveur | dio 5 | Un seul endroit gère le jeton, les délais et les nouvelles tentatives. |
| Erreurs | Une seule liste d'erreurs, une seule traduction en phrases | Le lecteur lit toujours ce qui se passe et ce qu'il peut faire. |
| Données sur le téléphone | drift 2 sur SQLite, chiffré | Les pages achetées restent illisibles hors de l'application. |
| Actions sans réseau | Une file d'attente avec un numéro unique par action | Rien ne se perd et rien ne part deux fois. |
| Secrets | flutter_secure_storage 11 | Le jeton et la clé de la base locale vont dans le coffre du téléphone. |
| Texte des livres | Dessin direct à partir du format actuel (`backend/texte.py`) | Pas de page web cachée : c'est plus fluide, et la ligne exacte est connue. |
| Couvertures et images | Dessinées par l'application, polices embarquées, images gardées en réserve | La même couverture partout, et moins de données consommées. |
| Notifications | Firebase Cloud Messaging | Gratuit, et le même code sert Android et iPhone. |
| Tests | Règles, écrans, images de référence, parcours sur un vrai téléphone, accord avec le serveur | Une erreur est vue avant d'arriver chez un lecteur. |
| Contrôle à chaque changement | GitHub Actions | L'application est reconstruite et testée pour Android et iPhone à chaque envoi. |
| Suivi des pannes | Rapports de Google Play et de TestFlight | Aucun outil de pistage à ajouter ni à déclarer. |

Les paquets `sqlcipher_flutter_libs` et `sqlite3_flutter_libs`, encore cités dans beaucoup de guides, sont abandonnés. Le chiffrement passe maintenant par `sqlite3` lui-même.

### Les dossiers

```
mobile/
  lib/
    noyau/          réseau, base du téléphone, erreurs, thème, éléments communs
    fonctions/
      lecture/      le cœur : écran, règles, données
      livre/        decouvrir/      recherche/      bibliotheque/
      carnet/       bible/          ecrits/         communaute/
      notifications/  compte/       atelier/
  assets/           Bible, polices, dictionnaire
  test/
```

### La navigation

Les cinq onglets du site (`app/ui.js:657`) sont Découvrir · Rechercher · Écrire · Notes · Profil. Pour l'application, vous avez choisi le 29/12/2026 : **Accueil · Inspiration · Plume · Notes · Mon profil**. La liseuse s'ouvre en plein écran par-dessus. Les gestes de gauche à droite restent (`app/ui.js:690`).

### Comment la lecture fonctionnera

- La page ouverte et ses voisines sont prêtes avant le geste du doigt.
- La position est retenue par page, paragraphe et mot. Entre deux appareils, la lecture la plus récente gagne.
- Un livre se télécharge par chapitre. Sa taille est affichée avant, et ses corrections arrivent après.
- Les droits sont redemandés au serveur dès qu'il y a du réseau. Un achat remboursé referme donc ses pages, comme sur le site.
- Tout s'efface du téléphone à la déconnexion.

### Trois points difficiles, à prouver dès l'étape 2

1. **La belle page.** Le site utilise des lettrines, du texte justifié et des coupures de mots fournis par le navigateur (`app/app.css:1007`, `app/app.css:1008`). Il faut les refaire à la main et les juger à l'œil.
2. **La place exacte dans un texte qui change.** Un auteur peut corriger une page déjà annotée.
3. **La vitesse sur un téléphone modeste.** C'est à mesurer sur un vrai appareil, pas sur l'ordinateur.

---

## 8. L'application Android actuelle : nom de paquet et clé

| Question | Réponse |
|---|---|
| Faut-il garder le nom `dev.workers.mudeyimusimwa.sozo.twa` ? | **Non.** Rien dans le projet n'indique une publication sur Google Play : il n'y a ni public ni historique à perdre. Ce nom dépend d'une adresse de Cloudflare, et il deviendrait définitif à la première publication. |
| Faut-il garder la clé du 22/11/2026 pour la nouvelle application ? | **Non.** Google gardera la clé de signature de la nouvelle application, et la clé d'envoi pourra être remplacée si elle se perd. La perte vécue en novembre ne pourra plus bloquer SŌZŌ. |
| Faut-il la jeter ? | **Non plus.** Elle sert encore à mettre à jour l'application d'essai, jusqu'à l'étape 10. |
| Sa copie de secours est-elle faite ? | **C'est à vous de le confirmer.** |
| La bonne clé est-elle reconnue par le site ? | **Oui.** Son empreinte publique est la même dans le paquet et en ligne (`cloudflare/worker.js:154`). |

Les téléphones qui ont l'application d'essai devront installer la nouvelle à côté, puis retirer l'ancienne. Le compte garde tout ; seuls les téléchargements seront à refaire.

---

## 9. Construire pour iPhone sans Mac

Les outils d'Apple qui construisent une application iPhone ne marchent que sur un Mac. Sans Mac, on en utilise un en ligne, le temps de chaque construction.

| Service | Gratuit | Au-delà | Signature sans Mac | Avis |
|---|---|---|---|---|
| **GitHub Actions** | Illimité pour un dépôt public. Pour un dépôt privé : 12 $ de crédit par mois, soit environ 193 minutes de Mac. | 0,062 $ la minute de Mac | Possible, mais à préparer soi-même | **Retenu** pour contrôler chaque changement, dès l'étape 2 |
| **Codemagic** | 250 minutes de Mac par mois, pour un compte personnel | 0,095 $ la minute | Oui, automatique | **Retenu** pour signer et envoyer à TestFlight, à l'étape 7 |
| Bitrise | 500 minutes par mois, une application privée, carte bancaire à vérifier | À partir de 89 $ par mois, payés à l'année | Non confirmée dans l'offre gratuite | Solution de secours |
| Xcode Cloud (Apple) | 25 heures par mois, comprises dans le compte Apple | 49,99 $ par mois pour 100 heures | Le premier réglage se fait dans Xcode, donc sur un Mac | Écarté |

**Le compte Apple à 99 $ par an n'est nécessaire qu'à l'étape 7.** Avant cela, l'application iPhone peut être construite et contrôlée sans signature. On ne découvrira donc pas les problèmes à la fin.

Pour les essais, il faut un vrai iPhone, même prêté. TestFlight y installe l'application sans câble ni Mac.

---

## 10. Comment SŌZŌ fonctionne aujourd'hui

### Le chemin d'une demande

```
Téléphone ou ordinateur
   → Cloudflare : les pages du site et le relais /api       (cloudflare/worker.js)
   → Render, à Francfort : le serveur, toutes les règles    (backend/, Flask 3.1)
   → Supabase, à Francfort : la base PostgreSQL             (aucun accès direct)
```

Le site (`app/`) est écrit en JavaScript simple, sans étape de construction. L'administration (`admin/`) est à part, avec ses propres comptes et un code à usage unique.

### Les données

43 tables, dont la liste complète est en annexe B. La version actuelle de la base est la 16 (`backend/db.py:20`). Chaque mise à jour ajoute des colonnes ou des tables et n'en retire pas.

25 tables ont une protection posée dans la base elle-même (« RLS ») : même si une requête du serveur oubliait de filtrer, la base ne rendrait que les lignes de la bonne personne. Le serveur refuse de démarrer si cette protection peut être contournée (`backend/db.py:252`).

### Qui peut lire quoi

Une seule fonction décide (`backend/acces.py:86`). L'application suivra exactement ses réponses.

| Situation | Réponse du serveur |
|---|---|
| L'auteur lit son propre livre | Le texte |
| Page gratuite et publiée | Le texte |
| Page achetée | Le texte, avec le filigrane du lecteur |
| Page payante non achetée | Pas de texte, seulement les possibilités d'achat (code 402) |
| Page programmée | Pas de texte, seulement la date (code 403) |
| Page inconnue ou brouillon | Rien (code 404) |

Quand un livre est retiré du catalogue, les pages déjà achetées restent lisibles pour ceux qui les ont payées.

### Les protections déjà en place

| Protection | Preuve | Dans l'application |
|---|---|---|
| Les mots de passe ne sont jamais gardés, seulement une empreinte | `backend/security.py:48` | Identique |
| Une connexion peut être fermée à distance, et le serveur n'en garde que l'empreinte | `backend/security.py:83` | Identique |
| Une adresse oubliée par le développeur est fermée par défaut | `backend/app.py:280` | Identique |
| Le serveur n'accepte que ce qui passe par l'adresse du site | `backend/app.py:239` | Identique |
| Chaque action prouve qu'elle vient du site | `backend/app.py:268` | Remplacé par le jeton de l'application (partie 6) |
| Le nombre d'essais est limité (connexion, lecture, envois) | `backend/security.py:226` | À régler pour les réseaux mobiles |
| Le journal des actions ne peut être ni modifié ni effacé | `backend/db.py:187` | Identique |
| Les images sont reconnues par leur contenu, les manuscrits limités à 25 Mo | `backend/studio.py:126`, `backend/studio.py:1134` | Identique |
| L'administration a ses propres comptes et un code à usage unique | `backend/admin.py:140` | Reste sur le site |
| Les pages du site n'exécutent que le code prévu | `cloudflare/worker.js:30` | Propre au site |

### Les services branchés

| Service | Rôle | État en ligne |
|---|---|---|
| Cloudflare | Pages, relais, réveil du serveur toutes les 10 minutes | Actif |
| Render | Serveur | Actif, offre gratuite |
| Supabase | Base de données | Actif, offre gratuite |
| GitHub Actions | Garde la base éveillée, 4 fois par jour | Actif, dernier passage réussi le 28/12/2026 |
| Web Push | Notifications du navigateur | Actif |
| E-mail (Gmail ou Brevo) | Codes, reçus, annonces | Prêt, rien ne part |
| Anthropic | Relecture des pages | Prêt, s'allume avec une clé |
| Mobile Money | Achat vérifié à la main par l'équipe | Prêt, s'allume avec les numéros |

### Quand la documentation ne dit plus la vérité

| Document | Ce qu'il dit | Ce que fait le code |
|---|---|---|
| `app/cgu.html:55`, `app/cgu.html:62`, `REPRISE.md:145` | Plume à 4,99 $ pour 30 jours, commission de 15 % ou 10 % | Trois offres à 2, 5 et 15 $ par mois, commission de 15, 10 ou 8 % (`backend/pro.py:26`). **Les conditions générales sont à corriger avant toute vente.** |
| `app/charte.html:50` | Chaque commentaire porte un bouton « Signaler » | Faux pour les commentaires de lecture et les avis |
| `app/studio.js:440` | Les lecteurs « ne téléchargent jamais un livre » | Ils peuvent garder des pages hors ligne (`app/telecharger.js:44`). Phrase à préciser. |
| `REPRISE.md:148` | 238 tests | 257 tests dans 28 fichiers |
| `REPRISE.md:137` | Pas d'application native | Remplacé par votre décision du 28/12/2026 |

---

## 11. Ce qui a été vérifié, et ce qui ne l'a pas été

**Vérifié**

- Chaque fonction a été cherchée dans le code, et chaque ligne citée comme preuve a été relue. Les routes et les tables ont été comptées par un script.
- Les tests du serveur ont été lancés sur une copie, avec SQLite. Sur 257, 232 ont réussi et aucun n'a échoué. 25 n'ont pas pu tourner sur ce PC : 9 demandent PostgreSQL, et 16 demandent des modules absents ici (`cryptography`, `pywebpush`, `py_vapid`, `http_ece`, `asyncore`). Ces 16 tests concernent l'envoi des e-mails (8), les notifications (4) et la restauration de sauvegarde (4). Ils seront lancés à l'étape 1.
- L'empreinte publique de la clé du 22/11/2026 est la même dans l'application Android et sur le site.
- Sur le site en ligne : le serveur répond, le lien avec l'application Android est bon, et les e-mails sont bien en mode « rien ne part ».
- Les règles et les prix ont été lus le 28/12/2026 sur les pages officielles, sauf le prix du serveur payant de Render, repris de `REPRISE.md`.

**Pas vérifié**

- Les tests sur PostgreSQL, impossibles sur ce PC sans installation.
- Les écrans en ligne une fois connecté : aucun compte n'a été créé sur le vrai site.
- Les réglages secrets de Render (numéros Mobile Money, clé de l'intelligence artificielle).
- La copie de secours de la clé Android.
- L'avis d'Apple sur SŌZŌ : seul l'examen de l'application le donnera.
- La possibilité d'ouvrir un compte Apple depuis le Congo : la page officielle ne donne pas de liste de pays.
- La vitesse sur un vrai téléphone : c'est l'objet de l'étape 2.

---

## Annexe A : les 155 routes du serveur

Une route est une adresse que le site ou l'application appelle. La colonne « Application » dit ce qu'elle devient : **oui** (utilisée telle quelle), **à compléter** (ajout de la partie 6), **site** (reste réservée au site ou à l'équipe), **essai** (n'existe qu'en mode test).

### Comptes et connexion : 17 routes (`backend/comptes.py`)

| Action | Adresse | Qui | Application | Ligne |
|---|---|---|---|---|
| POST | `/api/comptes` | tout le monde | à compléter | 53 |
| POST | `/api/sessions` | tout le monde | à compléter | 95 |
| DELETE | `/api/sessions/courante` | compte | oui | 123 |
| GET | `/api/moi` | compte | oui | 137 |
| POST | `/api/moi/email/code` | compte | oui | 174 |
| POST | `/api/moi/email` | compte | oui | 209 |
| GET | `/api/moi/sessions` | compte | oui | 243 |
| DELETE | `/api/moi/sessions/<int:sid>` | compte | oui | 257 |
| POST | `/api/moi/sessions/autres` | compte | oui | 271 |
| GET | `/api/moi/donnees` | compte | à compléter | 283 |
| POST | `/api/moi/mot-de-passe/code` | compte | oui | 321 |
| POST | `/api/moi/mot-de-passe` | compte | oui | 341 |
| POST | `/api/comptes/reinitialisation` | tout le monde | oui | 378 |
| POST | `/api/comptes/reinitialisation/confirmer` | tout le monde | oui | 399 |
| POST | `/api/comptes/verification` | tout le monde | oui | 427 |
| GET | `/api/etat` | tout le monde | à compléter | 447 |
| GET | `/api/dev/boite` | tout le monde | essai | 455 |

### Catalogue, lecture et compte : 15 routes (`backend/catalogue.py`)

| Action | Adresse | Qui | Application | Ligne |
|---|---|---|---|---|
| GET | `/api/catalogue` | compte | à compléter | 139 |
| GET | `/api/livres/<livre>/pages/<int:n>` | compte | oui | 204 |
| GET | `/api/livres/<livre>/couverture` | compte | oui | 235 |
| GET | `/api/epingles` | compte | à compléter | 259 |
| POST | `/api/epingles` | compte | à compléter | 275 |
| PATCH | `/api/epingles/<int:eid>` | compte | oui | 312 |
| DELETE | `/api/epingles/<int:eid>` | compte | oui | 326 |
| PUT | `/api/moi/progression` | compte | à compléter | 339 |
| POST | `/api/suivis/<livre>` | compte | oui | 360 |
| DELETE | `/api/suivis/<livre>` | compte | oui | 376 |
| POST | `/api/signalements` | compte | à compléter | 390 |
| GET | `/api/compte` | compte | oui | 410 |
| PATCH | `/api/compte` | compte | oui | 427 |
| POST | `/api/compte/devenir-auteur` | compte | oui | 453 |
| DELETE | `/api/compte` | compte | à compléter | 465 |

### Bible, recherche et marque-pages : 9 routes (`backend/lecture_plus.py`)

| Action | Adresse | Qui | Application | Ligne |
|---|---|---|---|---|
| GET | `/api/bible/recherche` | compte | oui | 85 |
| GET | `/api/bible/jour` | compte | oui | 105 |
| GET | `/api/versets` | compte | oui | 111 |
| POST | `/api/versets` | compte | oui | 122 |
| DELETE | `/api/versets/<int:vid>` | compte | oui | 148 |
| GET | `/api/livres/<livre>/recherche` | compte | oui | 161 |
| GET | `/api/signets` | compte | oui | 197 |
| POST | `/api/signets` | compte | oui | 211 |
| DELETE | `/api/signets/<int:sid>` | compte | oui | 234 |

### Écrits et leurs commentaires : 26 routes (`backend/ecrits.py`)

| Action | Adresse | Qui | Application | Ligne |
|---|---|---|---|---|
| GET | `/api/ecrits` | compte | oui | 194 |
| GET | `/api/mes-ecrits` | compte | oui | 244 |
| GET | `/api/ecrits/gardes` | compte | oui | 255 |
| GET | `/api/ecrits/<int:eid>` | compte | oui | 269 |
| POST | `/api/ecrits` | compte | à compléter | 290 |
| PATCH | `/api/ecrits/<int:eid>` | compte | oui | 321 |
| POST | `/api/ecrits/<int:eid>/publier` | compte | oui | 399 |
| DELETE | `/api/ecrits/<int:eid>/definitif` | compte | oui | 408 |
| POST | `/api/ecrits/<int:eid>/depublier` | compte | oui | 445 |
| DELETE | `/api/ecrits/<int:eid>` | compte | oui | 450 |
| POST | `/api/ecrits/<int:eid>/restaurer` | compte | oui | 455 |
| POST | `/api/ecrits/<int:eid>/jaime` | compte | oui | 489 |
| DELETE | `/api/ecrits/<int:eid>/jaime` | compte | oui | 494 |
| POST | `/api/ecrits/<int:eid>/garde` | compte | oui | 499 |
| DELETE | `/api/ecrits/<int:eid>/garde` | compte | oui | 504 |
| POST | `/api/ecrits/<int:eid>/commentaires` | compte | à compléter | 510 |
| PATCH | `/api/commentaires/<int:cid>` | compte | oui | 553 |
| DELETE | `/api/commentaires/<int:cid>` | compte | oui | 575 |
| GET | `/api/mes-ecrits/export.docx` | compte | oui | 595 |
| GET | `/api/moi/serie` | compte | oui | 613 |
| POST | `/api/ecrits/<int:eid>/signaler` | compte | oui | 645 |
| GET | `/api/admin/signalements-ecrits` | équipe | site | 674 |
| POST | `/api/admin/signalements-ecrits/<int:sid>` | équipe | site | 689 |
| GET | `/api/admin/communaute` | équipe | site | 721 |
| POST | `/api/admin/ecrits/<int:eid>/<action>` | équipe | site | 760 |
| POST | `/api/admin/commentaires/<int:cid>/<action>` | équipe | site | 791 |

### Profils et abonnements : 5 routes (`backend/communaute.py`)

| Action | Adresse | Qui | Application | Ligne |
|---|---|---|---|---|
| GET | `/api/profils/<int:uid>` | compte | oui | 85 |
| POST | `/api/profils/<int:uid>/abonnement` | compte | oui | 135 |
| DELETE | `/api/profils/<int:uid>/abonnement` | compte | oui | 140 |
| GET | `/api/abonnements` | compte | oui | 145 |
| GET | `/api/profils` | compte | oui | 156 |

### Avis sur les livres : 5 routes (`backend/avis.py`)

| Action | Adresse | Qui | Application | Ligne |
|---|---|---|---|---|
| GET | `/api/livres/<livre>/avis` | compte | oui | 45 |
| PUT | `/api/livres/<livre>/avis` | compte | oui | 66 |
| DELETE | `/api/livres/<livre>/avis` | compte | oui | 106 |
| GET | `/api/admin/avis` | équipe | site | 124 |
| POST | `/api/admin/avis/<int:aid>/<action>` | équipe | site | 136 |

### Commentaires de lecture : 4 routes (`backend/pages_commentaires.py`)

| Action | Adresse | Qui | Application | Ligne |
|---|---|---|---|---|
| GET | `/api/moi/commentaires` | compte | oui | 38 |
| GET | `/api/livres/<livre>/pages/<int:n>/commentaires` | compte | oui | 65 |
| POST | `/api/livres/<livre>/pages/<int:n>/commentaires` | compte | à compléter | 82 |
| DELETE | `/api/pages-commentaires/<int:cid>` | compte | oui | 112 |

### Charte : 1 route (`backend/charte.py`)

| Action | Adresse | Qui | Application | Ligne |
|---|---|---|---|---|
| POST | `/api/moi/charte` | compte | oui | 36 |

### Notifications : 8 routes (`backend/notifications.py`)

| Action | Adresse | Qui | Application | Ligne |
|---|---|---|---|---|
| GET | `/api/notifications` | compte | oui | 119 |
| POST | `/api/notifications/lues` | compte | oui | 133 |
| DELETE | `/api/notifications/<int:nid>` | compte | oui | 151 |
| GET | `/api/notifications/preferences` | compte | oui | 164 |
| PUT | `/api/notifications/preferences` | compte | oui | 177 |
| POST | `/api/notifications/appareils` | compte | à compléter | 196 |
| DELETE | `/api/notifications/appareils/<int:aid>` | compte | à compléter | 232 |
| POST | `/api/notifications/test` | compte | à compléter | 244 |

### Atelier de l'auteur : 32 routes (`backend/studio.py`)

| Action | Adresse | Qui | Application | Ligne |
|---|---|---|---|---|
| GET | `/api/studio` | compte | oui | 292 |
| PUT | `/api/studio/atelier` | compte | oui | 320 |
| POST | `/api/studio/livres` | compte | oui | 338 |
| GET | `/api/studio/livres/<slug>` | compte | oui | 379 |
| PATCH | `/api/studio/livres/<slug>` | compte | oui | 391 |
| PUT | `/api/studio/livres/<slug>/couverture` | compte | oui | 434 |
| DELETE | `/api/studio/livres/<slug>/couverture` | compte | oui | 471 |
| GET | `/api/studio/livres/<slug>/textes` | compte | oui | 487 |
| POST | `/api/studio/livres/<slug>/pages/<int:n>/relecture` | compte | oui | 512 |
| PUT | `/api/studio/livres/<slug>/chapitres` | compte | oui | 546 |
| POST | `/api/studio/livres/<slug>/pages` | compte | oui | 576 |
| GET | `/api/studio/livres/<slug>/pages/<int:n>` | compte | oui | 597 |
| PUT | `/api/studio/livres/<slug>/pages/<int:n>` | compte | oui | 613 |
| POST | `/api/studio/livres/<slug>/pages/lot` | compte | oui | 650 |
| POST | `/api/studio/livres/<slug>/pages/ordre` | compte | oui | 707 |
| DELETE | `/api/studio/livres/<slug>/pages/<int:n>` | compte | oui | 752 |
| GET | `/api/studio/livres/<slug>/corbeille` | compte | oui | 776 |
| POST | `/api/studio/livres/<slug>/corbeille/<int:pid>/restaurer` | compte | oui | 793 |
| POST | `/api/studio/livres/<slug>/pages/<int:n>/dupliquer` | compte | oui | 824 |
| POST | `/api/studio/livres/<slug>/pages/<int:n>/couper` | compte | oui | 843 |
| POST | `/api/studio/livres/<slug>/pages/<int:n>/fusionner` | compte | oui | 872 |
| GET | `/api/studio/livres/<slug>/pages/<int:n>/versions/<int:ver>` | compte | oui | 896 |
| POST | `/api/studio/livres/<slug>/pages/<int:n>/versions/<int:ver>/restaurer` | compte | oui | 909 |
| DELETE | `/api/studio/livres/<slug>/corbeille/<int:pid>` | compte | oui | 936 |
| POST | `/api/studio/livres/<slug>/catalogue` | compte | oui | 956 |
| DELETE | `/api/studio/livres/<slug>` | compte | oui | 978 |
| GET | `/api/studio/corbeille` | compte | oui | 998 |
| POST | `/api/studio/corbeille/<slug>/restaurer` | compte | oui | 1009 |
| DELETE | `/api/studio/corbeille/<slug>` | compte | oui | 1024 |
| POST | `/api/studio/recueils` | compte | oui | 1060 |
| GET | `/api/studio/livres/<slug>/export.docx` | compte | oui | 1102 |
| POST | `/api/studio/livres/<slug>/import` | compte | oui | 1126 |

### Offres Plume : 1 route (`backend/pro.py`)

| Action | Adresse | Qui | Application | Ligne |
|---|---|---|---|---|
| GET | `/api/moi/pro` | compte | oui | 112 |

### Achats, reçus et reversements : 9 routes (`backend/argent.py`)

| Action | Adresse | Qui | Application | Ligne |
|---|---|---|---|---|
| GET | `/api/paiements/moyens` | compte | oui | 317 |
| POST | `/api/paiements` | compte | site | 326 |
| GET | `/api/paiements/<int:pid>` | compte | oui | 363 |
| POST | `/api/paiements/<int:pid>/declaration` | compte | site | 379 |
| POST | `/api/paiements/<int:pid>/annulation` | compte | site | 419 |
| POST | `/api/paiements/webhook/<prestataire>` | tout le monde | site | 434 |
| POST | `/api/paiements/<int:pid>/simulation` | compte | essai | 459 |
| GET | `/api/studio/ventes` | compte | oui | 484 |
| POST | `/api/studio/reversements` | compte | oui | 513 |

### Administration : 20 routes (`backend/admin.py`)

| Action | Adresse | Qui | Application | Ligne |
|---|---|---|---|---|
| POST | `/api/admin/sessions` | tout le monde | site | 140 |
| DELETE | `/api/admin/sessions/courante` | équipe | site | 178 |
| POST | `/api/admin/reauth` | équipe | site | 192 |
| GET | `/api/admin/tableau` | équipe | site | 216 |
| GET | `/api/admin/paiements` | équipe | site | 245 |
| POST | `/api/admin/paiements/<int:pid>/confirmer` | équipe | site | 265 |
| POST | `/api/admin/paiements/<int:pid>/refuser` | équipe | site | 281 |
| POST | `/api/admin/paiements/<int:pid>/rembourser` | équipe | site | 297 |
| GET | `/api/admin/reversements` | équipe | site | 317 |
| POST | `/api/admin/reversements/<int:rid>/<action>` | équipe | site | 327 |
| GET | `/api/admin/dons` | équipe | site | 367 |
| POST | `/api/admin/dons` | équipe | site | 379 |
| POST | `/api/admin/dons/<int:did>/retirer` | équipe | site | 425 |
| GET | `/api/admin/livres` | équipe | site | 442 |
| POST | `/api/admin/livres/<int:bid>/<action>` | équipe | site | 453 |
| GET | `/api/admin/signalements` | équipe | site | 478 |
| POST | `/api/admin/signalements/<int:sid>` | équipe | site | 489 |
| GET | `/api/admin/utilisateurs` | équipe | site | 510 |
| POST | `/api/admin/utilisateurs/<int:uid>/<action>` | équipe | site | 522 |
| GET | `/api/admin/audit` | équipe | site | 546 |

### Serveur et pages : 3 routes (`backend/app.py`)

| Action | Adresse | Qui | Application | Ligne |
|---|---|---|---|---|
| GET | `/api/sante` | tout le monde | site | 177 |
| GET | `/` | tout le monde | site | 183 |
| GET | `/<path:chemin>` | tout le monde | site | 188 |

## Annexe B : les 43 tables de la base

Toutes sont protégées par les règles du serveur. Pour 25 d'entre elles, la base filtre en plus les lignes par personne (`backend/db.py:204`).

| Famille | Table | Contenu | Ligne (`backend/schema.sql`) |
|---|---|---|---|
| Comptes et connexion | `users` | Les comptes | 31 |
| Comptes et connexion | `sessions` | Les connexions en cours | 43 |
| Comptes et connexion | `jetons` | Liens à usage unique (vérifier une adresse, changer de mot de passe) | 57 |
| Comptes et connexion | `codes` | Codes à 6 chiffres, valables 15 minutes | 350 |
| Comptes et connexion | `rate_limits` | Compteurs contre les abus | 67 |
| Livres | `books` | Les livres | 86 |
| Livres | `chapters` | Les chapitres | 110 |
| Livres | `pages` | Les pages | 120 |
| Livres | `page_versions` | Toutes les versions du texte de chaque page | 134 |
| Livres | `couvertures` | Les images de couverture | 410 |
| Livres | `imports` | Les manuscrits importés | 147 |
| Livres | `ia_usages` | Les relectures par l'intelligence artificielle | 433 |
| Lecture | `follows` | Les livres suivis | 159 |
| Lecture | `progress` | La page où chacun s'est arrêté | 166 |
| Lecture | `epingles` | Les passages gardés et leurs notes | 421 |
| Lecture | `signets` | Les marque-pages | 536 |
| Lecture | `versets` | Les versets gardés en couleur | 529 |
| Lecture | `avis` | Les avis sur les livres | 547 |
| Lecture | `pages_commentaires` | Les commentaires de lecture | 562 |
| Communauté | `ecrits` | Les écrits courts | 464 |
| Communauté | `ecrits_gestes` | Les j'aime et les écrits gardés | 484 |
| Communauté | `ecrits_commentaires` | Les commentaires des écrits | 495 |
| Communauté | `abonnements` | Les personnes suivies | 519 |
| Communauté | `signalements` | Les signalements de livres | 174 |
| Communauté | `signalements_ecrits` | Les signalements d'écrits et de leurs commentaires | 506 |
| Argent | `payments` | Les achats | 186 |
| Argent | `entitlements` | Les droits de lecture achetés | 211 |
| Argent | `receipts` | Les reçus | 223 |
| Argent | `ledger` | Le registre des ventes | 232 |
| Argent | `refunds` | Les remboursements | 310 |
| Argent | `payouts` | Les reversements aux auteurs | 242 |
| Argent | `subscriptions` | Les offres Plume actives | 256 |
| Argent | `dons` | Les cadeaux de l'équipe (livre ou Plume) | 444 |
| Argent | `webhook_events` | Les messages d'un prestataire de paiement | 266 |
| Messages | `notifications` | Les notifications | 366 |
| Messages | `appareils` | Les navigateurs inscrits aux notifications | 384 |
| Messages | `envois` | Les messages à envoyer | 326 |
| Messages | `emails` | Les e-mails rédigés mais non envoyés | 75 |
| Équipe et technique | `admin_users` | Les comptes de l'équipe | 274 |
| Équipe et technique | `admin_sessions` | Les connexions de l'équipe | 285 |
| Équipe et technique | `audit_log` | Le journal des actions, impossible à modifier | 13 |
| Équipe et technique | `reglages` | Les réglages créés par le serveur | 399 |
| Équipe et technique | `schema_meta` | La version de la base | 6 |

## Annexe C : les sources officielles

Lues le 28/12/2026.

**Apple**
- [Règles de l'App Store](https://developer.apple.com/app-store/review/guidelines/), version du 16/10/2026 : 1.2 et 1.2.1 (textes d'utilisateurs), 2.1 (compte de démonstration), 3.1.1 et 3.1.3 (paiements, applications de lecture), 5.1.1 (confidentialité, compte)
- [Applications de lecture et lien vers le site](https://developer.apple.com/support/reader-apps/)
- [Inscription et prix du compte développeur](https://developer.apple.com/support/enrollment/)
- [Commission réduite à 15 %](https://developer.apple.com/app-store/small-business-program/)
- [Ouverture de l'App Store au Congo-Kinshasa, avril 2020](https://www.apple.com/newsroom/2020/04/apple-services-now-available-in-more-countries-around-the-world/)
- [Xcode Cloud](https://developer.apple.com/xcode-cloud/)

**Google**
- [Règles de paiement](https://support.google.com/googleplay/android-developer/answer/9858738) et [explications](https://support.google.com/googleplay/android-developer/answer/10281818)
- [Nouveaux frais et choix élargi des paiements, avec le calendrier](https://support.google.com/googleplay/android-developer/answer/16954621)
- [Pays où l'on peut acheter](https://play.google.com/supported-locations?hl=en), version du 28/09/2026, et [pays où l'on peut vendre](https://support.google.com/googleplay/android-developer/answer/9306917)
- [Moyens de paiement acceptés](https://support.google.com/googleplay/answer/2651410)
- [Textes d'utilisateurs](https://support.google.com/googleplay/android-developer/answer/9876937) et [suppression de compte](https://support.google.com/googleplay/android-developer/answer/13327111)
- [Essai avec 12 personnes](https://support.google.com/googleplay/android-developer/answer/14151465), [compte à 25 $](https://support.google.com/googleplay/android-developer/answer/6112435) et [informations rendues publiques](https://support.google.com/googleplay/android-developer/answer/13628312)
- [Clé gardée par Google](https://support.google.com/googleplay/android-developer/answer/9842756) et [nom de paquet définitif](https://developer.android.com/build/configure-app-module)
- [Vérification des développeurs Android](https://developer.android.com/developer-verification)
- [Prix de Firebase](https://firebase.google.com/pricing)

**Flutter**
- [Téléphones pris en charge](https://docs.flutter.dev/reference/supported-platforms) et [architecture conseillée](https://docs.flutter.dev/app-architecture/guide)
- [Base locale chiffrée](https://drift.simonbinder.eu/platforms/encryption/)
- Versions relevées sur [pub.dev](https://pub.dev) : flutter_riverpod 3.5.0, go_router 18.2.1, dio 5.12.0, drift 2.36.0, sqlite3 3.9.4, flutter_secure_storage 11.2.0, firebase_messaging 17.2.0

**Hébergement et construction**
- [GitHub : tâches arrêtées après 60 jours](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule), [prix des machines](https://docs.github.com/en/billing/reference/actions-runner-pricing)
- [Codemagic](https://docs.codemagic.io/billing/pricing/), page du 16/12/2026, et [signature sans Mac](https://docs.codemagic.io/flutter-code-signing/ios-code-signing/)
- [Bitrise](https://bitrise.io/pricing)
- [Render, offre gratuite](https://render.com/docs/free), [Supabase](https://supabase.com/pricing), [Cloudflare Workers](https://developers.cloudflare.com/workers/platform/limits/)
