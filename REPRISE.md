# REPRISE — Sōzō (état au 21/10/2026)

À lire en entier avant de toucher au code. Puis lire `README.md` (lancement, tests, garanties, architecture). **Pour l'application Flutter, aller droit au §20.**

## 0. En ligne depuis le 16/10/2026

| | |
|---|---|
| Site (pages + relais /api) | https://sozo.mudeyimusimwa.workers.dev — Worker Cloudflare `sozo`, build `sh cloudflare/construire.sh`, redéployé à chaque push |
| Serveur (API) | https://sozo-api.onrender.com — Render `sozo-api` (srv-db9a7kvbtjjs73av7mi0), Francfort, offre GRATUITE (0,1 CPU, veille après 15 min). Dépôt public : **Manual Deploy après chaque push backend** |
| Base | Supabase, organisation « Sozo » (gratuite), projet `sozo` (dcbbvcvnpdllxjyefzln), Francfort, Data API coupé, pooler MODE SESSION (5432) |
| Rôle | `sozo_app` NOLOGIN NOBYPASSRLS, accordé à `postgres` (qui, lui, a BYPASSRLS — vérifié). Le serveur refuse de démarrer sans lui |
| Secrets | `SOZO_DATABASE_URL` (Render, saisi par le propriétaire) ; `SOZO_SECRET_PROXY` (généré par Render, recopié en Secret dans le Worker) |

Vérifié en ligne le 16/10 : 26/26 contrôles de bout en bout (lecture protégée, brouillon, isolation des achats, CSRF, corps non-JSON, session inventée, administration, limite anti-abus) ; IP réelle du visiteur reçue par le serveur (secret partagé effectif). Comptes d'essai supprimés, livre d'essai retiré.

Ajouts du 17/10/2026 (déployés) :
- compte d'administration du propriétaire créé (`backend/tools/admin_en_ligne.py`, adresse de la base collée au clavier) ; console à `/admin/` ;
- audit de l'administration sur une copie conforme de la production (PostgreSQL + RLS + pooler transaction + gunicorn + secret du relais) : 30/30 (rôles, CSRF, TOTP à usage unique, réauthentification, audit immuable, désactivation) ;
- thème nocturne par défaut, clair au choix dans Mon compte (users.theme), plus de bouton sur la landing ni dans la barre ;
- API joignable seulement par le Worker (403 en direct, sauf /api/sante) ; livres d'un auteur supprimé retirés ;
- import : 40 Mo décompressés au plus (pic mesuré ~170 Mo au lieu de 300) ;
- notifications d'appareil ACTIVES : `SOZO_VAPID_AUTO=1` sur Render, paire générée par le serveur et gardée dans `reglages` (ne pas la supprimer : tous les téléphones devraient se réinscrire).

Pas encore actif en ligne : e-mails (mot de passe d'application Gmail → `SOZO_EMAIL_MODE=smtp` + `SOZO_SMTP_PASSWORD`), sauvegarde de nuit chiffrée hors site (prête, §19 : il manque le coffre, la clé et les secrets du propriétaire), paiements (numéros Mobile Money `SOZO_PAIEMENT_NUMEROS`), nom de domaine.
Limite connue de l'offre gratuite Render : un PDF de 2 000 pages prend ~13 s sur un Mac ; sur 0,1 CPU il peut dépasser les 30 s de l'analyse et être refusé (« a pris trop de temps »).

Ajouts du 17-18/10/2026 (déployés, commit b29e2e5) :
- bandeau « VERSION D'ESSAI », mentions « fictifs » / « démonstration » retirés de l'application (demande du propriétaire) ;
- Découvrir plantait sur un catalogue VIDE (« Sōzō n'a pas pu se charger ») : corrigé, états vides partout, vérifié en ligne et sur toutes les pages ;
- serveur gratuit en veille : catalogue et /api/moi réessayés ~70 s avec « Sōzō se réveille… ».

## ⏭ Où on s'est arrêté — À FAIRE EN PREMIER

000. **Refonte velours (§8) et lots A à E (§9) — EN LIGNE depuis le 21/10/2026, 9 h 10** (go du propriétaire ; push `efe2262`, Worker Cloudflare republié seul en ~30 s, Manual Deploy Render `dep-dbc769rbc2fs73bhgflg` lancé depuis le tableau de bord, en ligne en ~50 s). Schéma **v12** appliqué au démarrage sans aucune erreur au journal. Vérifié en ligne sans compte : `/api/sante` 200 ; toutes les nouvelles routes existent et répondent 401 sans session (Bible, versets, marque-pages, abonnements, profils, charte, modération, tableau) ; l'API reste fermée hors du Worker (403) ; charte, conditions et confidentialité servies, liées depuis la landing et l'inscription. **Pas vérifié en ligne** (il faudrait créer un compte sur la production) : le parcours connecté — au propriétaire de l'essayer : accepter la charte, publier un écrit, commenter celui d'un autre compte, suivre un auteur. Restent à sa décision : réduire le catalogue en ligne à un livre (`demo.py --un-seul --en-ligne`, item 00 ; en ligne il y a toujours les 14 livres d'exemple), et relire puis COMPLÉTER `app/charte.html`, `app/cgu.html`, `app/confidentialite.html` (passages entre crochets : éditeur, adresse, contact, âge minimum, remboursements, durées de conservation, droit applicable, prestataire d'e-mail).

00. **Refonte du 21/10/2026, « Sōzō plus modeste, calme et sérieux, tourné vers l'écriture » — EN LIGNE le 21/10 (voir 000 et §8).** Reste, sur le « go » du propriétaire seulement, réduire le catalogue en ligne à un livre : `backend_venv/bin/python backend/tools/demo.py --un-seul --en-ligne --projet dcbbvcvnpdllxjyefzln` (adresse collée au clavier, taper CONFIRMER ; `--remettre` annule).

0. **Refonte du 19/10/2026 (retours du propriétaire après son test), en ligne depuis le 19/10** — voir §7. À faire tester par le propriétaire. Pour activer la relecture IA : `ANTHROPIC_API_KEY` sur Render (sans elle, le bouton dit honnêtement « pas encore activée »).

1. **Catalogue en ligne : décision A (18/10/2026), « des livres de religion, d'inspiration, de Dieu et de foi, dans le christianisme ».** **Chargé EN LIGNE le 19/10/2026** (Render redéployé avant, sur 05b1cab ; chargement ~7 min depuis Kinshasa). Vérifié en ligne : 14 livres / 12 auteurs au catalogue, tous `demo` ; page gratuite servie ; achat d'une page payante refusé (400 « Ce livre est un exemple : il ne se vend pas. »).
   - `backend/tools/demo_catalogue.py` écrit `demo.json` : 12 auteurs et 14 livres chrétiens INVENTÉS (méditations, prière, poésie de louange, romans, jeunesse, essai, biographie de Paul…). Les versets sont lus dans la Bible LSG 1910 intégrée, jamais recopiés à la main. Nawezi N. n'y est plus : auteur réel, il publie ses vrais livres lui-même ;
   - étiquette « Exemple » sur chaque couverture et sur la fiche (`ui.js` `cv-exemple`, `livre.js`) ; une page payante d'un livre d'exemple l'explique au lieu de proposer l'achat (`lire.js`) ;
   - **un livre d'exemple ne se vend pas** : refus du serveur (`argent._calculer`), test `test_livre_d_exemple_jamais_vendu`, vu tomber sans le correctif ;
   - `demo.py --en-ligne --projet <ref>` : adresse collée au clavier, puis taper EXEMPLE.
   Pour recommencer ailleurs : pousser, Manual Deploy de Render (le refus de vente doit être en ligne AVANT les livres), puis `demo.py --en-ligne`. La base de développement locale garde l'ancien catalogue (les comptes d'essai y ont des achats) : pour voir le nouveau, charger une base neuve (`SOZO_DB_PATH=…`).
   Tuiles vides : réglé le 19/10 — Explorer n'affiche que les catégories qui ont des livres, avec leur nombre.
2. **Paiements (19/10/2026)** : les DEUX, dans l'ordre. (a) **Fait** : l'administration « Cadeaux » offre un livre entier ou Plume (table `dons`, rôle finance + code frais, motif, audit, notification, retirable ; aucun argent : ni paiement, ni reçu, ni revenu pour l'auteur ; tests `test_dons.py`, vus tomber). (b) **Reste** : quand le propriétaire donne ses numéros Mobile Money (`SOZO_PAIEMENT_NUMEROS` sur Render), les vraies ventes s'ouvrent ; il confirme chaque paiement dans l'admin.
3. Le propriétaire teste le logiciel ce week-end : traiter ses retours en priorité.

## 12. Version web du 22/10/2026 (images du propriétaire) — EN LIGNE le 22/10 (Render `dep-dbd52jkipgvc73d8c400`, commit fea671d, schémas v14 à v16, aucune erreur au journal)

Le propriétaire : on s'inspirait trop des applications de téléphone ; le web peut avoir son propre visage (même identité, autre composition). Il a envoyé des images (Pinterest : « Mark Twain », « Harry Potter », « Haiku », « S.O.A.P. », « My Library », une liseuse « Secret Project »). Commits `af77602`, `7118afd` et suivant.
- **Les images reviennent** (« je t'ai dit de diminuer les images, là tu as abusé ») : couverture = la photo choisie à la création (`books.couverture`, photos CC0 de `images/`) sous la mise en page velours et un voile bordeaux ; l'éditeur de couverture retrouve « Photo » (modèle par défaut). Un écrit peut porter une photo de la bibliothèque (`apparence.image`, liste fermée lue sur le disque, `test_images.py`).
- **Explorer** (`explorer.js`, préfixe `xp-`) : grande une sur la photo du livre (titre en très grand, « Lire « titre » », couvertures à droite qui changent la une), rangées qui défilent vers la gauche (Netflix), écrits posés sur leur photo, puis le catalogue et sa recherche.
- **Fiche d'un livre** sur ordinateur : bandeau photo, couverture inclinée à gauche, accroche, bouton « Lire « titre » ».
- **Accueil « votre monde »** (`decouvrir.js`, préfixe `mo-`) : photo selon l'heure, prénom, date, verset du jour, lecture en cours, raccourcis ; puis « Vos lectures », « Pour vous », « Le meilleur de Sōzō », « Les écrits les plus aimés » (briques partagées `S.rangee`, `S.xpEcrit`).
- **Liseuse** (lecture continue, ordinateur) : grand numéro de page qui reste à gauche (« 01 »), texte à droite, paragraphes qui apparaissent en entrant dans l'écran (seulement sous `body.rd-anim`, jamais en mouvement réduit) ; la concentration garde la main sur l'opacité.
- **Bible** : « Lire seulement » (le texte seul, les chapitres s'enchaînent au défilement, le verset lu éclairé) ; versets gardés **surlignés à la couleur choisie** (or, rose, ciel, menthe, lavande, pêche — `versets.couleur`, schéma **v16**, liste fermée côté serveur), petite palette sous le verset.
- **Bibliothèque en piles** (`suivis.js`, préfixe `bp-`) : En cours, À commencer, Mes achats, Écrits gardés, Mes versets — éventails de couvertures sous une bande de verre teintée.
- Données LOCALES pour concevoir : les 13 livres d'exemple remis (`demo.py --remettre`, local seulement ; en ligne il en reste un) et quelques écrits d'essai. Le catalogue local est l'ANCIEN (romans, manga) : ne pas l'utiliser pour des captures destinées au propriétaire.
- Ne pas mettre en ligne avant son go : pousser, Manual Deploy Render (schémas v14, v15, v16).

## 11. Refonte « lecteur puis Plume » du 22/10/2026 — EN LIGNE le 22/10 (avec §12)

Décidée par le propriétaire après le conseil de 5 conseillers du 21/10 (verdict : on entre lecteur, on « passe Pro » pour devenir auteur ; on fait évoluer, on ne refait pas) et les retours de ses testeurs (« trop côté écriture »). Ordre voulu : d'abord le logiciel connecté (fait ici), puis la personnalisation de chaque onglet (il donnera ses consignes), puis la refonte de la landing (avec images, prix présentés comme sur celle de Klassio).
- **Inscription sans question** : on entre LECTEUR (`comptes.py` ignore « role »). Un premier livre, ou Plume, fait l'auteur (`users.role` = « auteur »).
- **Plume en trois offres** (`backend/pro.py`, schéma **v14**) : Plume 2 $/mois (3 livres, commission 15 %), Plume d'or 5 $/mois (10 livres, 10 %), Scriptorium 15 $/mois (sans limite, 8 % — églises, ministères) ; **l'année = 10 mois**. La Plume d'avant (4,99 $) et les cadeaux « Plume » valent Plume d'or. La plus haute offre en cours l'emporte ; renouveler la même offre la prolonge.
- **Sans Plume** : lire, aimer, commenter, publier des écrits courts — gratuit pour toujours ; **un livre gratuit offert** (un à la fois, jamais en vente) ; essais offerts une fois pour toutes : 2 relectures IA, 1 import. Vendre (accès payant, prix, pages payantes), d'autres livres, corriger une page publiée : Plume. Rien d'existant ne casse (un livre déjà en vente le reste).
- **Discret, sans prix imposés** : refus serveur `403 code « pro_requis »` → une **petite note dans un coin** (`achat.js` `avisPro`, branchée dans `SOZO_API`) ; les prix ne s'affichent que si la personne ouvre la fenêtre Plume (pastille « Devenir auteur » en haut, « Mon offre » une fois Pro, menu du compte, Mon compte).
- **La lecture d'abord** : menu « Lire » avant « Écrire » ; accueil « Que voulez-vous lire aujourd'hui ? », reprendre, à la une, raccourcis (genres, écrits courts, Bible), nouveautés, écrits du jour ; « Écrire un mot » plus bas, plus calme ; bienvenue tournée vers la lecture.
- **Lecture à la manière d'un webtoon** : défilement continu par défaut ; **commentaires sous chaque page** (`pages_commentaires.py`, schéma **v15** : page lisible seulement, charte, auteur prévenu, retrait par son auteur ou celui du livre).
- **Partager un passage à la manière de Spotify** : sélection → « Partager » → carte velours et or (titre du livre, citation, auteur), dessinée sur l'appareil (`ecrits-ui.js` `carteImage`). Un site ne voit pas une capture d'écran du téléphone : la carte se fait par le bouton.
- Tests : `test_pro.py` (7), `test_pages_commentaires.py` (2), règles changées réécrites (`test_un_lecteur_a_un_livre_offert`, `test_un_lecteur_devient_auteur_en_prenant_plume`) ; les auteurs de test reçoivent l'offre « Plume » (`aide._offrir_pro`), `pro=False` pour un auteur sans Plume. Gardes vues tomber : Pro 11/11, commentaires 4/4. La garde « 2 relectures IA offertes » n'est pas couverte (l'IA est inactive sans clé, le 503 vient avant).
- À faire au « go » : pousser, Manual Deploy Render (schémas v14 et v15). Pas encore : modération des commentaires de pages dans la console (ils se retirent par leur auteur ou celui du livre).

## 10. Backlog du 21/10/2026 — avis et dictée (« go go go, passe au backlog ») — EN LIGNE le 21/10 (Render `dep-dbcggkmea8bs73b14a00`, schéma v13, aucune erreur au journal ; routes des avis vérifiées 401 sans session)

- **Avis sur les livres** (`backend/avis.py`, `test_avis.py`, schéma **v13**) : note de 1 à 5 et quelques lignes, onglet « Avis » de la fiche (`livre.js`, `livre.html#avis`). Un avis par personne et par livre ; seulement si l'on peut LIRE au moins une page (gratuite, achetée, offerte), jamais sur son livre ; charte exigée ; l'auteur est prévenu ; la modération retire et rétablit depuis l'onglet « Communauté » de la console (rien n'est détruit, un avis retiré ne se remplace ni ne s'efface). La moyenne ne compte que les avis visibles ; sous PostgreSQL, un visiteur les voit tous (RLS en lecture). Gardes vues tomber : 7 sur 8 — « pas son propre livre » est doublée par « une page lisible » (l'auteur n'a que des pages « auteur »), il reste toujours une garde.
- **Dictée dans la Plume** (`plume.js`) : bouton micro, seulement si le navigateur sait dicter (API Web Speech). Avant la première dictée, la Plume dit que la voix peut partir chez le service du navigateur (Google pour Chrome, Apple pour Safari) — mention ajoutée à `confidentialite.html`. Ponctuation dite (« virgule », « point final », « point d'interrogation »…), « à la ligne », majuscule en début de phrase. Testée avec une reconnaissance simulée : le micro du volet de prévisualisation ne parle pas. **À essayer sur un vrai téléphone.**

## 9. Lots A à E du 21/10/2026 — compléter le logiciel (liste approuvée par le propriétaire)

Le propriétaire : « la suppression d'une page, tu n'avais prévu que la création ». Liste détaillée approuvée (« Go pour tous les lots, dans l'ordre »), points à décider tranchés selon les recommandations. Commits `7b3a83e` à lot E. Suites : **235 tests, verts sous SQLite (9 réservés à PostgreSQL sautés) ET sous PostgreSQL 16**. Chaque garde-fou des lots a été vu tomber une fois neutralisé (A 20/20, B 7/7, C 9/9, D 5/5, E 10/10, correctifs RLS 9/9 sous PostgreSQL). Pas fait, par choix : dictée vocale, avis sur les livres.
- **Leçon (21/10) — la suite PostgreSQL a trouvé ce que SQLite ne pouvait pas voir** (elle n'avait pas tourné depuis la refonte) : sous RLS, la connexion d'une personne n'écrit et ne lit que SES lignes. (1) Commenter, répondre, aimer, suivre quelqu'un rendait **500** : la notification de l'AUTRE était écrite dans la transaction de celui qui agit → `notifications.emettre_chez_autrui` (connexion globale, après validation du fait). (2) La garde « un écrit signalé ne s'efface pas » ne voyait pas les signalements des autres : **l'effacement passait** → `studio._signale` (lecture globale, oui/non) ; même chose pour `_sans_lecteur` (droits et cadeaux des lecteurs). (3) Le profil affichait 0 ou 1 abonné → `communaute.nb_abonnes`. (4) Effacer un livre ou un compte laissait les lignes des autres (suivis, j'aime, abonnés). **Règle : tout code qui lit ou écrit chez un AUTRE compte passe par `db.connecter(globale=True)`, explicitement, et la suite PostgreSQL tourne avant chaque commit serveur.** Nouvelle garde au passage : un livre visé par un signalement ouvert ne s'efface pas (comme un écrit).
- **A — le cycle complet de chaque objet** (`studio.py`, `ecrits.py`, `comptes.py`, `catalogue.py`, `notifications.py`) : livre retiré du catalogue par son auteur (`cache_le`, ses lecteurs gardent leurs pages) ou mis à la corbeille (jamais publié), restauré, effacé ; pages insérées, dupliquées, coupées, fusionnées (seulement les brouillons après la dernière page sortie), version ancienne rétablie, effacement définitif depuis la corbeille ; écrits programmés, effacés pour de bon (refusé si un signalement est ouvert) ; réponses aux commentaires, correction pendant 15 min ; note sur une épingle ; signaler un livre ; changer d'adresse e-mail (code envoyé à la NOUVELLE adresse, l'ancienne prévenue, autres sessions fermées), appareils connectés, export « Mes données » ; supprimer une notification ; reçu imprimable (`recu.html`).
- **B — écrire mieux** : recueil (plusieurs écrits → un livre en brouillons), carte image à partager (canvas 1080 × 1350), 12 thèmes sur liste fermée, listes à puces et numérotées dans la Plume, série d'écriture, export Word (`export_docx.py`, écrit à la main, sans dépendance) et « Imprimer ou PDF » (`imprimer.html`).
- **C — la communauté** (`communaute.py`) : suivre un auteur, profils pour tous (un profil n'existe que pour qui a publié, ou pour soi-même : sinon on énumérait noms et villes), notifications sociales (commentaire, réponse, j'aime regroupés par jour, nouvel écrit d'un auteur suivi, une seule fois), fil « Abonnements », recherche globale (écrits et auteurs). Deux types de notification ajoutés (`communaute`, `abonnements`) : contrainte remplacée sous PostgreSQL, table reconstruite sous SQLite (`db._types_de_notification`, testé sans perte).
- **D — lire** (`lecture_plus.py`) : recherche dans toute la Bible (côté serveur), verset du jour, versets gardés ; recherche dans un livre (SEULEMENT les pages lisibles : une page payante non achetée ne laisse fuir ni un mot ni son numéro), marque-pages (page lisible seulement), lecture à voix haute (voix française de l'appareil). **Application installable** (icônes PNG, `manifest.json`) et **lecture hors ligne** (`sw.js`) : les données personnelles ne sont gardées que pour le compte qui les a lues (`sozo-u<id>`), servies seulement sans réseau, retirées sur 401/402/403/404, vidées à la déconnexion.
- **E — modérer et encadrer** : **charte de la communauté** (`charte.py`, `app/charte.html`) acceptée avant le premier écrit public ou le premier commentaire, tenue par le SERVEUR (403 `code: charte` ; l'écran montre la charte puis rejoue la demande), versionnée (`charte.VERSION` : la changer fait accepter de nouveau) ; **modération directe** (onglet « Communauté » de la console : écrits et commentaires récents, retirer avec motif, rétablir — seulement ce que la modération a retiré, jamais un commentaire retiré par son auteur) ; **tableau** : écrits en ligne, commentaires, abonnements, charte acceptée, écrits retirés ; **textes en projet** `cgu.html` et `confidentialite.html` (publics, sans compte, décrivent ce que le logiciel fait réellement ; bandeau « Projet à valider »), liés depuis l'inscription, le pied de l'application et la landing.

## 8. Refonte du 21/10/2026 — ce qui a changé (image envoyée par le propriétaire)

Commits `b19060e` (serveur) puis la refonte des écrans. Suites : 188 tests SQLite (+16), 188 PostgreSQL, verts.
- **Identité « velours »** (`app/velours.css`, chargé en dernier par chaque écran, préfixe `vl-`) : papier ivoire, bordeaux, or, titres en serif, mode sombre bordeaux presque noir. **Plus aucune photo** dans le logiciel ni sur la landing : couvertures typographiques sur velours (`ui.js` `cover`, l'ancien fond « photo » devient un dégradé), monogrammes à la place des portraits, velours derrière la fiche d'un livre, la connexion, la page d'un auteur. Les dossiers `images/` restent dans le dépôt mais ne sont plus appelés par le logiciel.
- **Navigation** : téléphone = Accueil · Explorer · la plume (Écrire) · Bibliothèque · Profil ; ordinateur = Écrire (Écrire, Mes écrits, Mes livres, Importer) puis Lire.
- **Accueil** (`decouvrir.js`) sur le modèle de l'image : « Bonjour », recherche, la plume (pensée, poème, prière, récit, conte, un livre), à la une sur velours, nouveautés, écrits du jour.
- **Écrits** : `ecrits.html` (mes écrits façon Notes : brouillons, publiés, corbeille ; et la plume pour écrire), `ecrit.html` (lire, j'aimer, garder, partager, commenter, signaler), `ecrits-ui.js` (la carte et ses gestes, partagée). Explorer a une vue « Écrits », la bibliothèque un onglet « Écrits gardés », l'administration une section « Écrits et commentaires » dans Signalements. Serveur : `ecrits.py` (enregistrement sur 3 s de calme, pas de versions).
- **La Plume, le mini-Word** (`app/plume.js` + `plume-editeur.css`, préfixe `pl-`) : feuilles éditables, gras, italique, titre, sous-titre, citation, séparateur, insérer un verset (Bible intégrée), caractères spéciaux, police et alignement (réglage DU LIVRE, vu par le lecteur), taille d'affichage, rechercher / remplacer dans toutes les pages, inspiration (idée + verset), objectif de mots, machine à écrire, concentration, papiers (ivoire, blanc, sépia, nuit), casse, plein écran. Annuler = celui du navigateur (tout passe par `execCommand`). Les fautes sont soulignées par l'API Highlight de CSS, sans toucher au texte ; un clic sur un mot souligné ouvre sa remarque.
- **Écrire un livre** (`ecrire.js` réécrit) : toutes les pages défilent de haut en bas et se modifient sur place (chargées par lots de 24) ; chaque page garde ses garde-fous (version attendue, copie de secours, Plume, correcteur et IA page par page). Ajouter une page ; **mettre à la corbeille** (brouillons de fin de livre) avec « Annuler » qui remet la page à SA place ; corbeille aussi dans l'atelier (bouton « Corbeille » des pages).
- **Genres** : Poésie, Foi, Prière, Méditation, Louange, Témoignage, Spiritualité, Recueil, Récit, Conte (un livre d'avant garde son ancien genre tant qu'il n'en change pas).
- **Un seul livre** : `demo.py` ne charge plus que « Psaumes de la terre rouge » ; `--un-seul` retire les autres livres d'exemple (rien n'est effacé, les livres des vrais auteurs ne sont jamais touchés), `--remettre` annule. Fait sur la base LOCALE le 21/10 ; **pas en ligne** (attend le go).
- **Liseuse** : la concentration éclaire le premier paragraphe dès le haut de la page, puis suit une ligne de lecture au tiers de l'écran ; un toucher ou ↑ / ↓ choisit le paragraphe.
- **Landing** : toujours rouge ; plus de photo (le pan qui s'ouvrait entre les mots est du velours ; les cartes portent un verset LSG vérifié dans la Bible intégrée ; les catégories sont des tuiles) ; accroche « Écrivez votre foi, mot après mot. » ; plus de roman, polar ni manga. La devise du propriétaire est inchangée.
- **Versions des fichiers** : `python3 tools/versions.py` pose dans chaque page une version tirée du CONTENU de chaque .js / .css (plus de ?v=N à incrémenter à la main).

## 7. Refonte du 19/10/2026 — ce qui a changé (retours du propriétaire)

Commits `563625a` (serveur) puis la refonte des écrans. Suites : 168 tests SQLite (+13), PostgreSQL vert.
- **Couleurs** (`app/app.css` `:root`, `atelier.css`, `plume.css`) : `--forest` neutre, nocturne `#121011`, bordeaux en accent (`--wine`).
- **Navigation** (`ui.js` `shell`) : barre latérale à gauche sur ordinateur (icônes, dépliée au survol, au clavier ou épinglée par le bouton menu ; `aria-expanded` exact ; mouvement réduit = sans animation) ; barre du bas à 5 onglets sur téléphone, « Écrire » doré au centre. Sections : Écrire (atelier, nouveau livre, écrire une page, importer) puis Lire (accueil, Explorer, bibliothèque, Bible). Raccourcis : `studio.html?action=nouveau|ecrire|importer|couverture|mise|publier`.
- **Se repérer** : inscription → auteur par défaut → `studio.html?bienvenue=1` (3 gestes) ; lecteur → `decouvrir.html?bienvenue=1`. Visite guidée (`SOZO.visite`, 4 bulles sur le vrai menu, rejouable). Accueil refait (`decouvrir.js`) : salutation, portes Écrire/Lire, « Premiers pas » cochés d'après les VRAIES données, vos livres, reprendre la lecture, à la une, nouveautés, paraît bientôt. Catalogue déplacé dans **Explorer** (`explorer.html`). « Mes suivis » → **Ma bibliothèque** (onglets En cours / Épingles / Notifications).
- **Personnalisation du livre** (`studio.js` `dessinerCouverture`, `miseEnPage`) : modèles + fond (photo, image ENVOYÉE, couleur, dégradé), cadrage, zoom, voile, police, taille, épaisseur, capitales, italique, espacement, alignement, position, couleurs, sous-titre, ornements, « image seule ». Mise en page intérieure : police, interligne, alignement, lettrine, séparateur (« *** »), titre de chapitre, accent. Serveur : `books.apparence` (JSON reconstruit clé par clé, couleurs `#RRGGBB` seulement), table `couvertures` (en base : le disque Render est effacé), image reconnue par sa SIGNATURE (JPEG/PNG/WebP, jamais SVG), servie par `/api/livres/<slug>/couverture` à qui peut voir le livre. L'image est réduite sur l'appareil (1 200 × 1 800, JPEG) avant l'envoi.
- **Atelier** : bande « Que voulez-vous faire ? » ; Pages en **pages entières** par défaut (`/api/studio/livres/<slug>/textes`, 24 par appel, chargées en descendant), tableau toujours disponible.
- **Liseuse** (`lire.js`) : défilement page à page (et glisser du doigt), « Glisser ⇆ » (une page par écran), « Continu ⇅ » (comme un document) ; mode concentration (touche F, paragraphe lu éclairé) ; épingles (sélection → « Épingler » ; `/api/epingles`, un extrait n'est accepté que s'il figure dans une page LISIBLE, 300 signes sur une page achetée) ; page payante = page floutée de MOTS DE REMPLISSAGE + cadenas (le vrai texte n'est jamais envoyé) ; mise en page de l'auteur (désactivable par le lecteur).
- **Correcteur** (`app/langue/correcteur.js`) : mesuré sur 40 pages justes des livres d'exemple, **224 fausses remarques → 4** (répétitions de style). Apostrophes droites et espaces fines : harmonisées sans être signalées (bouton « Harmoniser la typographie ») ; « ne » explétif, « ni… ne », « aucun… ne », « ne savent » ; majuscule après un point seulement ; noms propres et 3 523 noms bibliques (`noms-bibliques.txt`, tirés de la Bible intégrée) ; répétition = 3 fois en 50 mots.
- **Relecture par l'IA** (`backend/ia_correcteur.py`, bouton dans l'éditeur) : Claude (`claude-opus-5-5` par défaut, `SOZO_IA_MODELE` pour changer), à la demande de l'auteur et après son accord (le texte part chez Anthropic). Chaque proposition est vérifiée dans le texte par le serveur ; rien ne change sans un clic « Appliquer ». Plafond `SOZO_IA_PLAFOND_JOUR` (40). **Inactive sans `ANTHROPIC_API_KEY`** — coût estimé ~0,02 $ par page relue.
- **Landing** : boutons mis en avant (or ; « Ouvrir le studio » en bordeaux), rien d'autre.

## 1. Le projet
- **Sōzō** : plateforme de lecture et de publication page par page, pour un ami du propriétaire (l'auteur Nawezi N., « Nard »). Les livres sont gratuits, payants ou mixtes, avec parutions programmées, Bible intégrée (LSG 1910), correcteur du français, atelier d'auteur, paiement Mobile Money et administration.
- **Propriétaire** : il vit à Kinshasa et parle français. Il juge le résultat et veut un logiciel complet et solide. Il dit « go go go » pour avancer.
- **Dossier** : `/Users/macbookpro/sozo`. Git branche `main`, remote `git@github.com:Yversplayer/sozo.git`. Dépôt public sur GitHub : https://github.com/Yversplayer/sozo.
- **Pile** :
  - JS natif sans compilation, CSP stricte (`script-src 'self'`), polices hébergées dans `assets/fonts` ;
  - Flask 3.1, SQLite en développement, PostgreSQL 16 en production (prévu : Supabase + Render + Cloudflare, comme Klassio) ;
  - Python 3.9, environnement `backend_venv`.
- La sécurité s'inspire de Klassio (`INSPIRATION_SECURITE_BACKEND.md` du dépôt klassio-saas).

## 2. Décisions du propriétaire (ne pas rouvrir)
- **Identité visuelle** : bordeaux #6B0F1A, blanc cassé #F8F5EB, or #D4AF37. Logo « Sōzō » en serif avec une plume dorée. Devise « Heal your heart · Grown your faith · Glow your spirit » (le « Grown » est probablement une faute de frappe : il reste tel quel, signalé). « Plus qu'une application, un chemin. »
- **La landing (`index.html`, `styles.css`, `sozo.css`, `sozo.js`, `content.js`, `app.js`) est FIGÉE**, sauf sur demande expresse du propriétaire : boutons (19/10), toujours rouge (19/10), plus de photo et textes tournés vers l'écriture (21/10, §8).
- **Une fois connecté (21/10, image du propriétaire)** : papier ivoire, bordeaux, or, plume, velours pour ce qui compte ; aucune photo. Sōzō est « plus modeste, calme et sérieux », tourné vers l'écriture (écrits courts ET livres).
- **On développe d'abord pour les AUTEURS (19/10)** : « Écrire » vient en premier partout (menu, barre du bas au centre, inscription), l'outillage auteur à un ou deux clics.
- **Le recueil « Sōzō » de Nawezi N. est PERSONNEL** : jamais dans le catalogue, jamais cité.
- Il faut un compte pour entrer dans le logiciel. Les livres de la landing servent de vitrine.
- Web d'abord (SaaS). « Pas d'application native pour l'instant » est remplacé depuis le 28/12/2026 : voir §20.
- Le propriétaire veut être consulté sur ce qui change l'apparence. Il a laissé « libre arbitre » pour le reste.
- **Décisions prises le 16/10, modifiables sur sa demande** :
  - un remboursement retire le droit de lecture ;
  - un achat non payé expire après 48 h ;
  - les frais du prestataire sont à la charge de Sōzō ;
  - pas de portefeuille de crédits ;
  - trois rôles d'administration (`lecture`, `finance`, `moderation`).
- Tarifs proposés, **non confirmés par le propriétaire** : commission de 15 % (10 % avec Plume), Plume à 4,99 $ pour 30 jours, reversement minimum de 1 $.

## 3. Ce qui fonctionne (testé)
**Tests** : 238 sur SQLite (9 réservés à PostgreSQL y sont sautés) et 238 sur PostgreSQL 16 (RLS active), tous verts au 21/10/2026 (avis compris). Chaque garde-fou a été vu tomber quand on retire le code qui le porte.
```bash
cd /Users/macbookpro/sozo && backend_venv/bin/python -m unittest discover -s backend/tests -t backend
cd /Users/macbookpro/sozo && backend_venv/bin/python backend/tools/pg_tests.py
```

- **Comptes** :
  - inscription, connexion, mot de passe oublié ;
  - « Mon compte » (`app/compte.html`) : profil, achats et reçus, changement de mot de passe, suppression du compte ;
  - sessions en cookie HttpOnly, jeton CSRF, limitation du nombre d'essais.
- **Lecture** :
  - `acces.py` est la seule source de vérité : 402 pour une page fermée, 403 + date pour une page à venir, 404 pour un brouillon ou le livre d'un autre ;
  - filigrane nominatif et marque invisible sur les pages achetées ;
  - un balayage de toutes les routes paramétrées (`test_lecture.Balayage`) : **toute nouvelle route paramétrée doit y être ajoutée**.
- **Studio** (`app/studio.js` + `app/atelier.css`, préfixe `at-`) :
  - atelier 3D personnalisé : ambiance, photo, nom, phrase ; étagère 3D avec feuilletage ;
  - livres : pages, actions groupées, import PDF/EPUB/DOCX → brouillons, réglages, chapitres, calendrier, revenus, reversements, Plume.
- **Éditeur** (`app/ecrire.js`) :
  - enregistrement sur le serveur avec versions et copie de secours locale ;
  - détection des conflits entre onglets (`version_attendue`, réponse 409) ;
  - aperçu lecteur ; page publiée en lecture seule sans Plume ; rappel dans l'atelier quand Plume finit dans moins de 5 jours ;
  - correcteur dans un Web Worker (`app/langue/`).
- **Argent** (`backend/argent.py`) :
  - le lecteur paie par Mobile Money, déclare sa référence, et un administrateur confirme ;
  - prix calculé par le serveur ; idempotence ; confirmation atomique (droit + reçu `SZ-AAAA-NNNNNN` + registre) ;
  - une référence ne paie qu'un achat ; expiration à 48 h ;
  - notification de prestataire signée, avec montant et devise vérifiés ;
  - frais au registre ; remboursement par lignes correctrices.
- **Prestataires** (`backend/prestataires.py`) : le contrat des futurs agrégateurs, plus un **simulateur réservé au mode test** (`POST /api/paiements/<id>/simulation`).
- **E-mails** (`mailer.py`, `envois.py`, `gabarits.py`) : file transactionnelle, reprises, Gmail SMTP ou Brevo. Contact et réponse : mudeyimusimwa@gmail.com.
- **Mot de passe** : code à 6 chiffres (15 min, 5 essais, usage unique) pour l'oubli et pour le changement (avec le mot de passe actuel).
- **Notifications** : cloche, appareil (Web Push, `app/sw.js`, clés VAPID) et e-mail selon les préférences (Mon compte → Notifications). Tâches périodiques : `taches.py`, `tools/taches.py`.
- **Plume** : carte de membre dorée en 3D et comparaison animée (`app/plume.css`, `S.buy.plume`).
- **Sauvegardes** : `tools/sauvegarde.py`. Restauration exercée sur SQLite et PostgreSQL le 16/10. Copie de nuit hors site prête, pas active (§19).
- **Manuscrits d'origine** : effacés 90 jours après l'import ou à la suppression du compte (`manuscrits.py`).
- **Administration** (`admin/`) :
  - comptes séparés, créés uniquement en ligne de commande ;
  - mot de passe + TOTP à usage unique ; rôles ; code frais (moins de 10 min) pour rembourser, verser de l'argent ou désactiver un compte ;
  - paiements, reversements, livres, signalements, utilisateurs, journal d'audit inaltérable.
  - Commandes : `backend/tools/admin.py creer|roles|reinitialiser-totp|desactiver`.

## 4. Ce qui n'est PAS fait — ne jamais le présenter comme fait
- **Aucun agrégateur Mobile Money réel.** Plume n'est pas un abonnement récurrent.
- **Les e-mails sont prêts mais en mode capture** : il faut le « mot de passe d'application » Gmail du propriétaire (`SOZO_SMTP_PASSWORD`) pour qu'ils partent. SMS et WhatsApp : aucun fournisseur.
- **Déployé le 16/10/2026** (§0). La restauration a été exercée en local (SQLite et PostgreSQL), pas sur une base de production. **La sauvegarde de nuit est écrite mais ne tourne pas** : tant que le propriétaire n'a pas fait la mise en place (`docs/SAUVEGARDE.md`, partie 2), il n'existe AUCUNE copie de la base (§19).
- **Notifications d'appareil** : chiffrement vérifié par un test, mais jamais reçues sur un vrai téléphone (le navigateur intégré les bloque). À essayer sur un téléphone après le déploiement (HTTPS obligatoire).
- Réorganisation des pages limitée aux brouillons placés APRÈS la dernière page sortie (`/pages/ordre`) : les droits d'achat sont liés aux numéros, une page sortie ne bouge jamais.
- **Pour le bas de page et la mise en ligne, il manque les informations du propriétaire** : éditeur légal (nom, adresse, RCCM), numéros Mobile Money par opérateur, nom de domaine, réseaux sociaux, e-mail de l'administrateur. Les textes (charte, CGU, confidentialité) existent en PROJET depuis le 21/10 : ils n'ont pas de valeur juridique tant que le propriétaire ne les a pas validés et complétés.

## 5. Environnement local
- **Aperçu** : entrée « sozo » dans `/Users/macbookpro/klassio-saas/.claude/launch.json`, sur le port 4385, avec `SOZO_MODE_TEST=1`. **Relancer le serveur après toute modification du code Python** : il ne se recharge pas tout seul.
- **Comptes d'essai locaux** (lecteur, auteur, admin avec son secret TOTP) : `backend/stockage/comptes-essai.json`. Clés VAPID de développement : `backend/stockage/vapid.json` (lues seulement avec `SOZO_VAPID_DEV=1`). Ce dossier est ignoré par git ; ne jamais recopier ces valeurs ailleurs.
- **Base de développement** : `backend/sozo.db`, avec les données de démonstration de `backend/tools/demo.py`.
- **Cache du navigateur** : après toute modification d'un .js ou d'un .css, lancer `python3 tools/versions.py` (version tirée du contenu, posée dans chaque page). Une nouvelle page doit appeler ses fichiers avec `?v=0` pour que le script la prenne en charge.

## 6. Règles de travail
- **Ne jamais affaiblir ni supprimer un test.** Tout nouveau garde-fou doit être vu échouer quand on retire son code, puis restauré.
- **Les deux suites doivent être vertes avant de rendre la main.**
- **Migrations additives uniquement** (`db._migrer`, `VERSION_SCHEMA = 16`). Pour toute table qui contient des données d'un utilisateur, ajouter sa règle dans `db.RLS`.
- **Aucun faux succès à l'écran** : l'interface ne change qu'après la réponse du serveur. Tout texte venant de la base passe par `S.esc()`.
- **Commits successifs**, avec une ligne `Co-Authored-By` en fin de message. Ne pousser que si le propriétaire le demande et une fois le dépôt créé. Vérifier l'absence de secrets avant.
- **Fin de chaque rapport** : 🔴 BLOQUANTS / 🟠 NON-BLOQUANTS / 🟢 BACKLOG / 🚦 DÉCISION.

## 13. Allègement du 28/10/2026 (conseil du 23/10) — EN LIGNE le 28/10 (Render `dep-dbh2d2cipgvc73dis89g`, commit 821c843)

Le propriétaire veut un logiciel « simple et léger telle une plume » avant de penser à l'application.
- **Une seule navigation par appareil.** Téléphone : cinq onglets fixes (Accueil, Bible, plume, Bibliothèque, Moi), rien ne défile ; tiroir et bande horizontale retirés ; Explorer par la loupe, notifications par la cloche ; « Se déconnecter » ajouté au compte. Ordinateur : la barre latérale seule (le bouton « Écrire » du haut est retiré).
- **Commentaires** : un petit mot (280 signes) à la FIN d'un chapitre, ou du livre s'il n'a pas de chapitres ; plus rien sous chaque page. Côté serveur, rien ne change (le mot reste attaché à la dernière page).
- **« Publier tout le livre »** (atelier) : publie vraiment tous les brouillons écrits, d'un geste, via le lot (tout ou rien) ; les brouillons vides restent de côté.
- **Photos en WebP** (≤ 120 Ko, ≤ 35 Ko en 480 px ; quelques couvertures très détaillées un peu au-dessus) : `images/` passe de 10,9 Mo de JPEG à 4,5 Mo. Les JPEG remplacés sont supprimés (hero-crepuscule.jpg reste pour la landing). La liste fermée des photos (`_photos`, `_images_permises`) lit les `.webp`.

## 14. L'application, sur le Sōzō actuel (30/10/2026) — EN LIGNE le 30/10

La version de l'ami (monorepo NestJS) n'arrivera pas. L'application = le Sōzō actuel, même serveur et mêmes données, avec un écran téléphone refait d'après ses captures. Toujours installable (PWA) ; l'emballage pour le Play Store viendra après, avec l'accord du propriétaire (compte Google payant).
- **`app/appli.css`** (préfixe `ap-`, téléphone ≤ 899 px seulement) : barre du haut effacée, barre d'onglets flottante, pied de page masqué.
- **Cinq onglets** (`ui.js`) : Découvrir · Bibliothèque · **Écrire** (rond doré, mène à l'atelier) · Notes · Profil (cercle aux initiales). La pilule de la plume est retirée.
- **Découvrir** (`decouvrir.js`, branche `tel`) : bonjour avec avatar, Bible et cloche en ronds, recherche, verset du jour, Continuer la lecture, Nouveautés, Pour vous, Explorer par catégories, Écrits aimés. L'ordinateur garde l'accueil « votre monde ».
- **Notes** = `suivis.html?vue=notes` (passages épinglés, versets, marque-pages, écrits gardés) ; **Bibliothèque** = livres, abonnements, notifications. « Mes notes » ajouté à la barre latérale de l'ordinateur.
- **Écrire** (`studio.js`, `accueilAppli`) : sur téléphone sans livre choisi, « Nouveau livre », un écrit court, Mes écrits, puis Mes livres en cartes (Brouillon / Publié).
- **Liseuse** : le chapitre et le pourcentage sous le titre, un bouton « Chapitre suivant » (tous écrans).
- **Profil** : liens Charte / Conditions / Confidentialité (le pied de page n'existe plus sur téléphone).
- **D'après les images du dossier Téléchargements** : « À la une » et catégories en ronds (Stoody, Modern Book Reading App) ; compteurs sur les pastilles de Bibliothèque et Notes (My Library) ; Notes en liste avec la petite couverture (Apple Notes) ; fiche du livre centrée, chiffres en carte, bouton court « Commencer la lecture » (Epicplot, Tsundoku). Écartés : l'étagère en bois et ses objets (trop lourde en 3G), notes et étoiles (n'existent pas dans Sōzō).
- **iPhone** : `viewport-fit=cover` ; s'installe par Safari → Partager → « Sur l'écran d'accueil ».
- Corrigé au passage : la fiche du livre débordait de 100 % en largeur sur ordinateur (bandeau `-100vw`), `overflow-x: clip`.

## 15. L'application façon Netflix et Webtoon (03/11/2026) — commits locaux, PAS ENCORE EN LIGNE

Sur 7 captures du propriétaire (Netflix, Webtoon, ses propres écrans). « Simple et épuré, l'accent sur les œuvres et l'écriture », « évite les cases ».
- **Rester connecté** : la session GLISSE (`security.DUREE_SESSION` = 365 j, `prolonger_si_besoin`, au plus une écriture par jour ; cookies reposés dans `app.entetes`). Ce qui coupe encore : déconnexion, mot de passe changé, révocation dans Mon compte, compte désactivé, un an sans ouvrir Sōzō. Tests `SessionGlissante` (vus tomber). → **Manual Deploy Render**.
- **Téléphone en nocturne par défaut** (`assets/theme.js`, choix propre au téléphone `sozo-theme-tel` ; le thème du serveur ne l'écrase plus). L'ordinateur reste clair. Barres Android sombres : `theme_color`/`background_color` = `#14090C` (manifeste et pages).
- **Logo = la plume dorée seule** : `assets/plume.svg`, `plume-192/512/masque-512/180.png` (anciennes icônes « Sōzō » supprimées). L'APK Android doit être **refabriqué** (PWABuilder, AVEC la même clé `signing.keystore`, sinon l'empreinte de `cloudflare/worker.js` ASSETLINKS change). iPhone : retirer l'icône de l'écran d'accueil et la rajouter.
- **Onglets** : Découvrir · Rechercher · Écrire · Notes · Profil (Bibliothèque supprimée sur téléphone). L'onglet actif ressort, les autres sont estompés et un peu flous. **Glisser du doigt** (`ui.js`, `glisser`) : onglet voisin ; sur une œuvre, vers la gauche = son auteur, vers la droite = retour. Jamais dans une rangée qui défile, un champ, la liseuse ou l'éditeur.
- **Accueil** (`decouvrir.js`, branche `tel`) : plume, téléchargements, cloche ; Livres · Écrits · La Bible ; l'œuvre du jour en grand (rotation quotidienne parmi les couvertures à photo) avec « Aller lire » et « S'abonner » ; le fond prend la teinte de sa couverture (`S.teinte`, lue en 16 × 16 sur l'appareil, assombrie) ; rangées de couvertures ; entre elles des **mots** (écrits ≤ 280 signes) avec cœur, commentaires, partage et leurs vrais nombres ; verset du jour ; « Et vous, qu'avez-vous sur le cœur ? ».
- **Fiche du livre** (`livre.js`, branche `TEL`) : plus de bandeau rouge, la couverture flotte seule ; titre, auteur, description ; « Commencer à lire » / « Reprendre · chap. 2 · page 7 » ; chapitres ligne par ligne (« Chap. 1 · nom donné par l'auteur ») ; **i** = feuille de tous les détails (présentation, détails, parutions, prix, auteur, avis, signaler) ; **⋮** = Partager, Ajouter à mes abonnements, Télécharger.
- **Télécharger** (`app/telecharger.js`) : les pages LISIBLES seulement, gardées par le service worker dans le cache du compte (vidé à la déconnexion) ; comptées une fois relues dans le cache, jamais avant.
- **Profil** (`profil.html/js`, façon « Mes séries ») : Récents (« Lu il y a 15 jours », `reader.lu_le`), Abonnements, Téléchargements, Achetés, Commentaires (`GET /api/moi/commentaires` : les siens, encore en ligne). La roue mène aux Paramètres (`compte.html`).
- **Notifications** : `notifications.html/js` sous la cloche (téléphone et ordinateur) ; retirées de la Bibliothèque ; `suivis.html#notifications` y redirige.
- **Notes** = un carnet (passages surlignés au feutre, versets dans leur couleur, marque-pages, écrits gardés) ; **Écrire** = « Qu'allez-vous écrire aujourd'hui ? » et la liste des manières d'écrire ; **Rechercher** = Explorer avec la recherche en haut.
- **Citations** : `backend/tools/demo_ecrits.py` — 8 citations du domaine public (Augustin, Pascal, Thérèse de Lisieux, François de Sales, Jean de la Croix) publiées par le compte « Trésors de la foi » avec leur auteur réel, et 6 pensées d'auteurs INVENTÉS, marquées « Exemple » (`ecrit.exemple`). Aucun « j'aime » créé. En ligne, sur décision du propriétaire seulement : `backend_venv/bin/python backend/tools/demo_ecrits.py --en-ligne --projet dcbbvcvnpdllxjyefzln` (adresse collée au clavier, taper CITATIONS). Local : `demo.py --tous` charge les 14 livres comme en ligne.
- Corrigé au passage : le titre des couvertures de style « c » était invisible (bandeau bordeaux sous un titre bordeaux), `velours.css`.

## 16. Lot 1 des retours du 08/11/2026 — « une application, pas un site » — EN LIGNE le 08/11 (avec §17)

Retours du propriétaire sur l'APK : écran noir entre les onglets, reflet bleu au toucher, « Retour » inerte dans les commentaires, tout rouge, ouverture qui semble ne pas marcher.
- **Blanc par défaut sur téléphone aussi** (`assets/theme.js`) ; blanc pur, pas ivoire (`appli.css`, jetons sous `html:not([data-theme="dark"])`) ; seul l'accueil prend la teinte du livre présenté. Le nocturne reste au choix dans Paramètres. La couleur des barres (`meta theme-color`) suit le thème ; manifeste en `#FFFFFF` (l'APK doit être refabriqué pour que les barres Android changent).
- **Plus de reflet bleu** au toucher : `-webkit-tap-highlight-color: transparent` sur `html` (`app.css`) ; l'anneau du clavier reste.
- **« Retour »** (écrit + commentaires) : c'était `javascript:history.back()`, bloqué par la CSP. Lien vers l'accueil marqué `data-retour`, transformé en retour arrière par `ui.js` quand une page de Sōzō a déjà été ouverte dans l'onglet (`sessionStorage` `sozo-vu` : `document.referrer` est toujours vide, Referrer-Policy no-referrer). Il flotte en haut de l'écran sur téléphone.
- **« Sōzō » en gras à côté de la plume** sur l'accueil (`decouvrir.js`, `.ap-logo-t`).
- **« Sōzō se réveille… » dès 3 s** : au réveil, Render ne renvoie pas d'erreur, il garde la demande ~50 s ; la page restait cachée (`auth.js` cache `<html>` tant que /api/moi n'a pas répondu) et l'application paraissait morte. `auth.js` montre un écran `.sz-reveil-ecran` (seul élément visible de la page cachée) ; `donnees.js` montre son message dans `#main` après 3 s d'attente du catalogue. Vérifié avec un relais local qui retarde /api/moi et /api/catalogue de 8 s.

**Lots 2 et 3 : faits le jour même (voir §17).** ~~Reste (lot 2, le gros) : les onglets rechargent encore une page entière et redemandent `/api/catalogue` (~2 s depuis Kinshasa) — c'est l'écran vide entre les onglets. À faire : un seul écran où les onglets se remplacent, données gardées en mémoire ; clavier ouvert d'office dans Rechercher ; Profil qu'on fait glisser du doigt entre ses rubriques sans changer d'onglet en bas.~~ **Lot 3** : Notes, sur les photos du propriétaire. **À voir sur capture** : la barre bleue en haut et la ligne rouge en bas (APK ou page ?). **Couvertures** : images Pinterest seulement comme modèles de style (droits d'auteur).

## 17. Les écrans des maquettes Stitch (08/11/2026) — EN LIGNE le 08/11 (push 58142e9, Worker Cloudflare republié ; Render inchangé : il avait déjà les routes du §15)

Le propriétaire a fait dessiner l'application dans Google Stitch (projet « Sozo »), puis : « tu as les écrans, apporte toi-même les modifications voulues ; un logiciel beau et complet ». Écrans revus avant d'être recopiés : AUCUNE fonction inventée par Stitch n'a été reprise (connexion Google/Apple, code SMS, écrans d'accueil après inscription, audio, dons « Encourager l'auteur », journal spirituel, code PIN, hashtags, publication anonyme, « vocation »).

**Socle « une application, pas un site »**
- `donnees.js` : le dernier `/api/catalogue` est gardé pour l'ONGLET (`sessionStorage` `sozo-catalogue`, au nom du compte, 30 min) ; l'écran se construit aussitôt, le serveur répond en arrière-plan (`sozo:catalogue`). Toute écriture réussie de `SOZO_API` le périme (+ `localStorage` `sozo-ecrit`) ; la déconnexion l'efface (`auth.js garder(null)`). Le texte des pages reste servi page par page par le serveur.
- Onglets préparés d'avance : règles de spéculation `app/vitesse.json` (prérendu des 4 autres onglets de `.tabs`, préchargement des liens de `/app/`), envoyées par l'en-tête `Speculation-Rules` (Flask `entetes()` et `cloudflare/worker.js`). Pas de `<script>` en ligne : la CSP reste `script-src 'self'` (test_socle). Une page préparée ne fait ses appels secondaires (`/api/moi`, cloche, récents) qu'une fois montrée, et se recharge si quelque chose a été écrit entre-temps ou après 5 min (`ui.js quandVisible`). Vérifié : règles lues, cibles justes ; le prérendu lui-même n'est pas observable sous Chrome piloté (« PrerenderingDisabledByDevTools »).
- Fondu entre pages : `@view-transition` (app.css), barre d'onglets fixe (`view-transition-name`), sens choisi dans `theme.js` (`pagereveal`, `navigation.activation`) ; `partir()` n'attend plus 140 ms. Mouvement réduit : aucune animation.
- Service worker : fichiers versionnés (`?v=`) depuis la copie ; une page attend le réseau 1,5 s au plus.

**`app/ecrans.css` (préfixe `sx-`)** : le vocabulaire des maquettes (barre d'écran, pastilles, cartes, boutons, rangées, lignes, défilement horizontal natif `.sx-pager`). Les composants valent à toute largeur (Profil, Auteur, Notifications, Écrit servent aussi l'ordinateur, où la barre `sx-barre` est masquée) ; ce qui touche les pièces partagées reste au téléphone.

**Écrans refaits** : Découvrir (livre du jour, reprise, pensée du moment, verset), Rechercher (clavier prêt, recherches récentes SUR L'APPAREIL, catégories en ronds avec leur nombre réel), Fiche du livre (note des vrais avis, « Livre intégral », chapitres en cartes), Profil (6 rubriques qu'on glisse, dont Mes écrits ; le geste n'atteint jamais l'onglet du bas : `[data-sans-glisse]`), Mon carnet (Notes), Écrire (Psaume 45:2 lu dans la Bible intégrée), Auteur, Écrit et commentaires, Notifications (familles, groupes par jour), Paramètres (rubriques groupées, sections ouvertes en feuilles plein écran, retour du téléphone compris ; formulaires DÉPLACÉS, pas recopiés), Liseuse (« Poursuivre la lecture » avec les vraies options d'achat), Bible (choix du livre dans une feuille du bas), Connexion (en-tête blanc). Sur téléphone, toutes les fenêtres `S.modal` montent du bas.

**Vérification** : outil de capture hors fenêtre (Chrome sans tête piloté par CDP, compte d'essai local, session réutilisée — la connexion est limitée à 6 par 15 min) ; balayage sans erreur JavaScript de 15 écrans téléphone et 8 écrans ordinateur, thème clair et nocturne.

**Vérifié en ligne** : `/app/ecrans.css` servi, en-tête `Speculation-Rules` et type `application/speculationrules+json` posés par le Worker, page de connexion au nouveau dessin. Pas vérifié en ligne : les écrans connectés (aucun compte créé sur la production). Ajouts du même jour : paiement Mobile Money en trois étapes et reçu (`achat.js`), liseuse en une ligne + menu « ⋯ » + « Précédente · Page n / N · Suivante ». `recu.html` (reçu imprimable) n'a pas été redessiné.
**Reste** : Manual Deploy Render au prochain changement du serveur (le §17 ne touche Flask que pour les pages, servies en production par le Worker) ; refabriquer l'APK (couleurs blanches du manifeste) ; captures du propriétaire pour la barre bleue en haut et la ligne rouge en bas ; couvertures (modèles Pinterest = style seulement).

## 18. Remise en route du 22/11/2026 (nouvel ordinateur Windows) — réveil automatique du serveur

Le propriétaire a changé d'ordinateur (Mac → PC Windows, dépôt cloné dans `Bureau\Projets\sozo`). Sōzō ne répondait plus :
- **Supabase** : projet `sozo` mis en pause le 18/11 (offre gratuite, 7 jours sans activité). Relancé depuis le tableau de bord le 22/11.
- **Render** : `sozo-api` endormi, journaux vides depuis 7 jours. Render ne réveille plus un service gratuit pour une requête venue du relais : le Worker reçoit une vérification anti-robot (**429**, « Just a moment… »), le serveur ne voit rien. Seul un vrai navigateur sur `https://sozo-api.onrender.com/api/sante` le réveille (page « Application loading », ~50 s). Documenté par Render : « Render displays a loading page to connecting browsers while a service is spinning up ».
- **Correctif** (`cloudflare/worker.js` `garderEveille`, `wrangler.jsonc` `triggers.crons`) : le Worker appelle `/api/sante` toutes les 10 minutes, le serveur ne s'endort plus. Il ne peut pas réveiller un serveur déjà endormi : après une suspension ou une pause, ouvrir une fois l'adresse Render dans un navigateur.
- **Quota Render** : 750 h gratuites par mois et par ESPACE ; `sozo-api` et `klassio-api` sont dans le même espace (« Yvon's workspace »). Sōzō éveillé en permanence = ~744 h un mois de 31 jours : Klassio reste endormi ; le réveiller plus de ~6 h un tel mois épuiserait le quota et Render suspendrait les DEUX jusqu'au mois suivant. Choix fait le 22/11 (le propriétaire n'avait pas de préférence) : Sōzō éveillé, Klassio endormi jusqu'à l'école pilote (Render Starter, 7 $/mois, prévu de toute façon).
- **Base Supabase gardée active** : `/api/sante` n'interroge pas la base, et Supabase met en pause un projet gratuit sans assez de vraies requêtes sur 7 jours. Tâche GitHub Actions `.github/workflows/supabase-actif.yml` : lit une ligne de `books` quatre fois par jour, directement dans Supabase (secret de dépôt `SUPABASE_DB_URL` = même valeur que `SOZO_DATABASE_URL` sur Render, posé par le propriétaire). Rien n'est affiché (dépôt et journaux publics). GitHub suspend les tâches planifiées d'un dépôt public après 60 jours sans commit : un commit ou « Enable workflow » les relance. Même tâche dans klassio-saas.
- **Application Android refaite le 22/11/2026** (PWABuilder, même paquet `dev.workers.mudeyimusimwa.sozo.twa`, version 1.0.0.0) : icône plume seule, barres blanches `#FFFFFF` (l'APK du 30/10 avait l'ancienne icône et des barres bordeaux `#6B0F1A`). La clé du 30/10 (empreinte `2B:49:AE…4C:FB`) est restée sur le Mac, introuvable : **nouvelle clé**, empreinte `22:9A:D3:3D:62:74:0D:FA:78:62:80:3A:58:E5:8B:C1:3F:14:BF:E8:29:F5:FC:E2:E7:FD:EC:7F:FB:6F:C2:63`, ajoutée à `ASSETLINKS` (`cloudflare/worker.js`) à côté de l'ancienne. Les téléphones qui ont l'ancienne application doivent la DÉSINSTALLER avant d'installer la nouvelle (clé différente). Le zip PWABuilder (`signing.keystore` + `signing-key-info.txt`) est chez le propriétaire : à garder en lieu sûr (Google Drive + Bitwarden), jamais dans le dépôt.

## 19. Sauvegarde de nuit (29/12/2026) — PRÊTE, PAS ACTIVE : aucune copie n'existe encore

- **Ce que c'est** : `.github/workflows/sauvegarde-nuit.yml`, chaque nuit vers 3 h 17 (Kinshasa). Tâche `copie` : export chiffré, relu, puis rangé dans un compartiment privé Cloudflare R2 (`quotidien/` 31 nuits, `mensuel/` un an). Tâche `essai`, sur une autre machine : reprend la copie DANS le coffre, la restaure dans un PostgreSQL 17 vierge et compare chaque table. L'adresse de la base réelle n'est jamais donnée à `essai`.
- **Reste au propriétaire** (`docs/SAUVEGARDE.md`, partie 2) : compartiment R2, jeton, clé, cinq secrets GitHub, *Run workflow*, puis la variable `SAUVEGARDE_ACTIVE` = `oui`. Sans elle, rien ne part la nuit. Ensuite, répéter une fois la restauration réelle (partie 3).
- **Ajouts au moteur** (`backend/sauvegarde.py`) : une seule photo de la base pendant toute la copie (`_figer` ; sinon un livre créé pendant la copie partait sans son auteur, et la restauration échouait) ; refus d'une base sans aucun compte (une copie vide ne prend pas la place d'une bonne). `--discret` (`backend/tools/sauvegarde.py`) : ni nombre de lignes ni texte d'erreur, car les journaux du dépôt sont publics. Aucun changement de schéma ; le serveur n'importe pas ce module : **pas de Manual Deploy**.
- **Vérifié sur le PC Windows** : deux suites vertes (262 tests ; sautés : 9 sous SQLite, 4 sous PostgreSQL, ceux du pooler, qui demandent un socket Unix) ; chaque nouveau garde-fou vu tomber sur les deux moteurs ; la vraie tâche répétée étape par étape avec un faux R2, une connexion chiffrée et treize pannes ; les commandes du guide jouées telles quelles vers une base où `postgres` n'est pas super-utilisateur, comme chez Supabase.
- **Pas vérifié** : GitHub lui-même (horaire, `apt-get`, actions officielles), le vrai R2, la vraie base. Le premier *Run workflow* le dira.
- **Piège** : sur un Windows en français, `pip install -r requirements.txt` s'arrête sur les accents du fichier. Poser `$env:PYTHONUTF8 = '1'` avant.

## 20. L'application Flutter (28 au 30/12/2026) — dessinée, commencée

Le 28/12, le propriétaire a décidé de refaire l'application en natif avec Flutter : Android d'abord, iPhone ensuite, sans perdre une fonction. **Le site et le serveur ne changent pas** ; l'identité bordeaux et or (§2) reste celle du site. L'application a son propre style.

| À lire | Ce qu'on y trouve |
|---|---|
| [docs/ORGANISATION.md](docs/ORGANISATION.md) | **par où commencer** : les cinq menus (Accueil, Inspiration, Plume, Notes, Mon profil), les pages d'auteurs, la recherche, le partage, les notifications, le réseau ; où va chaque fonction ; ce qui manque au serveur ; ce qui reste à décider |
| [docs/STYLE.md](docs/STYLE.md) | l'apparence, approuvée le 29/12 : crème, blocs de couleur, violet et noir |
| [docs/logo/LISEZ-MOI.md](docs/logo/LISEZ-MOI.md) | le logo officiel, choisi le 29/12, et ses fichiers d'icône |
| [docs/ENTREE.md](docs/ENTREE.md), [docs/LECTURE.md](docs/LECTURE.md), [docs/ESPACE-AUTEUR.md](docs/ESPACE-AUTEUR.md) | les écrans, un par un |
| [docs/AUDIT-FLUTTER.md](docs/AUDIT-FLUTTER.md) | l'audit du 28/12 : fonctions, serveur, boutiques, coûts, étapes |
| `docs/JOURNAL-FLUTTER.md` | l'état du développement |
| [docs/maquettes/neo/source](docs/maquettes/neo/source/) | la maquette qui marche : ouvrir `essayer.html` dans Edge ou Chrome |

- **Fait** : l'audit, le style, le logo, TOUS les écrans en maquette (156 images) et leurs essais (550 au doigt). **En Flutter, dossier `mobile/`** : l'entrée et l'accueil, écrits et essayés le 30/12 sur le PC, installés sur le téléphone du propriétaire, pas encore approuvés.
- **Où on en est** : le 30/12, le propriétaire a refusé la voix (« NON, il n'y aura pas de voix »), demandé de finir tous les écrans, puis de passer à Flutter. La voix est retirée ; les derniers écrans sont dessinés et essayés ; la relecture complète est faite. La suite est dans [docs/ORGANISATION.md](docs/ORGANISATION.md), partie 17, « Pour passer à Flutter ».
- **La maquette copie** la Bible et les textes légaux du site : si `app/bible/` ou `app/cgu.html`, `charte.html`, `confidentialite.html` changent, relancer `node docs/maquettes/neo/source/extraits.mjs`.
- **Avant de toucher au serveur** : une sauvegarde de la base, relue et restaurée. Celle de nuit est prête, à allumer par le propriétaire (§19).
- **GitHub** : l'envoi du 29/12/2026 repousse au 27/02/2027 l'arrêt automatique des tâches planifiées (§18 et §19).
