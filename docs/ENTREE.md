# L'entrée : l'introduction, la connexion, l'inscription, le bonjour

> **Apparence approuvée par le propriétaire le 29/12/2026.** Les cinq retouches qu'il a demandées le même jour sont dessinées et essayées depuis le 30/12 : l'introduction, la croix seule, le mot de passe confirmé, Google, le bonjour à chaque ouverture. Il les a approuvées le 30/12/2026.

Couleurs, caractères et mouvements communs : [STYLE.md](STYLE.md). Ce que le propriétaire a demandé d'abord : deux écrans, connexion et inscription ; une vague bleue en haut de la connexion, qui descend quand on touche « S'inscrire » et change le monde ; un panneau transparent posé sur une image liée à Dieu et à la prière ; un fond noir touché de bleu et de blanc d'un côté, tout violet de l'autre ; et « Ah, ça c'est différent ». Ensuite un écran de bienvenue, puis l'accueil.

L'idée d'une vague qui change l'écran vient d'une autre application du propriétaire. Rien n'en est copié. L'image envoyée comme exemple n'a servi que pour le principe du verre.

| À regarder | |
|---|---|
| [Le mouvement](maquettes/neo-entree.gif) | la toute première ouverture, jusqu'à l'accueil, puis le bonjour du lendemain |
| [L'introduction](maquettes/neo/entree-introduction.webp) | une seule fois |
| [Connexion](maquettes/neo/entree-connexion.webp) | [avec le clavier](maquettes/neo/entree-connexion-remplie.webp), [mot de passe oublié](maquettes/neo/entree-mot-de-passe-oublie.webp), [le code](maquettes/neo/entree-code.webp), [le nouveau mot de passe](maquettes/neo/entree-nouveau-mot-de-passe.webp) |
| [La vague, à mi-chemin](maquettes/neo/entree-vague.webp) | |
| [Inscription](maquettes/neo/entree-inscription.webp) | [le mot de passe](maquettes/neo/entree-mot-de-passe.webp), [une erreur](maquettes/neo/entree-erreur.webp) |
| [Connexion expirée](maquettes/neo/entree-connexion-expiree.webp) | l'adresse est déjà écrite ; tout est gardé sur le téléphone |
| [Google](maquettes/neo/entree-google.webp) | [le nom, pour un nouveau compte](maquettes/neo/entree-nom.webp) |
| [Bienvenue](maquettes/neo/entree-bienvenue.webp) | [la croix s'ouvre](maquettes/neo/entree-croix-ouverte.webp) |
| [Le bonjour du matin](maquettes/neo/bonjour-matin.webp) | [de l'après-midi](maquettes/neo/bonjour-apres-midi.webp), [du soir](maquettes/neo/bonjour-soir.webp), [juste après une connexion](maquettes/neo/entree-retour.webp) |

Dans la maquette (`essayer.html`), tout se joue vraiment, sans aucun serveur : n'importe quelle adresse et n'importe quel mot de passe conviennent. À gauche du téléphone, **Revoir** rejoue l'introduction et les trois bonjours. **N'y écrire aucun vrai mot de passe.**

## 1. Ce qu'on voit, et quand

| L'application s'ouvre | On voit |
|---|---|
| pour la toute première fois | l'introduction, puis l'inscription |
| sans compte ouvert | la connexion |
| avec un compte ouvert | le bonjour, puis l'accueil |
| par un lien ou une notification, ou sur un livre laissé ouvert | la page demandée, sans bonjour |
| en revenant d'une autre application | l'écran qu'on avait laissé |

**Avant notre première image**, Android affiche son propre écran de démarrage. Il est tout noir, sans dessin. Dès qu'un compte est ouvert, il prend la couleur du bonjour, pour qu'aucun éclair noir ne passe (`SplashScreen.setSplashScreenTheme`, Android 12 et plus ; ailleurs, un fondu de 150 ms). À la déconnexion, il redevient noir. L'icône vide est à vérifier sur le Redmi : la page d'Android n'en parle pas.

Dès cette première image, l'application appelle le serveur : il peut dormir, et l'introduction lui laisse le temps de se réveiller.

## 2. L'introduction, une seule fois

Tout noir, `#000000`, le noir de l'icône. Trois mots à lire, rien à toucher.

| Instant | Ce qui se passe |
|---|---|
| 0,1 s | l'ovale et la tige s'éclairent (620 ms) |
| 0,3 s | la plume paraît, de haut en bas (900 ms) |
| 0,8 s | la vague se trace, depuis la pointe de la tige (640 ms) |
| 1,0 s | le logo monte un peu, et « BIENVENUE / DANS SŌZŌ. » se lève, ligne après ligne |
| 2,4 s | la grande vague bleue descend, emporte tout et découvre l'inscription (1,5 s) |

- Un toucher, n'importe où, fait descendre la vague tout de suite.
- Elle mène à l'inscription : « BON RETOUR » ne se dit pas à quelqu'un qui arrive. « Se connecter » est en bas, pour qui a déjà un compte.
- L'application retient sur le téléphone qu'elle l'a montrée. Elle ne revient qu'après une réinstallation.
- Mouvement réduit : elle paraît, puis s'efface. Deux secondes.

Le logo est fait des trois calques de [logo/calques](logo/calques/), posés l'un sur l'autre : l'ovale, la vague, la plume. Empilés, ils redonnent le logo officiel (écart moyen mesuré : 0,3 sur 255). Ne pas les redessiner.

## 3. Les deux mondes

| | Connexion | Inscription |
|---|---|---|
| Couleurs | noir, bleu nuit, blanc | violet |
| Image | une croix de lumière, debout sur l'eau | la même croix, tout près |
| Titre | le salut de la journée (partie 8) | PREMIÈRE FOIS, puis VOTRE MOT DE PASSE |
| Champs | adresse e-mail, mot de passe | nom ou pseudonyme, adresse e-mail ; puis mot de passe, deux fois, et conditions |
| Bouton | Se connecter | Suivant, puis Créer mon compte |
| Vague | en haut, avec « S'inscrire » qui flotte dessus | en bas, avec « Déjà un compte ? » et « Se connecter » |

**La croix est seule.** Personne ne figure plus sur les images : le propriétaire l'a demandé. La croix, sa lumière et l'eau n'ont pas changé ; dans le violet, elle est revenue au milieu, à la place que la personne lui prenait. Elle est toujours droite, jamais à l'envers, et son reflet n'est jamais une croix : un chemin de petits éclats sur l'eau.

**Le verre.** Un panneau posé sur l'image, arrondi 34, avec un filet de lumière et un grain très léger. Derrière lui, l'image est floue. Les champs sont plus clairs que le verre. Il ne coupe jamais la croix à la hauteur de ses bras : quand il monte trop haut (petit téléphone, clavier ouvert), l'image devient floue et il ne reste que sa lumière. Contraste mesuré sur l'image : au moins 4,5 pour les textes, 3 pour les grands titres.

## 4. La vague

- Un seul nombre commande tout : 0, la nuit ; 1, le violet. Le bouton l'emmène de l'un à l'autre en 1 150 ms ; le doigt peut aussi la tirer et la lâcher.
- Au-dessus de la vague, le monde violet ; en dessous, la nuit. La vague fait 140 de haut, se penche et se creuse pendant la descente, puis se calme. Au repos, elle flotte à peine.
- Le bouton flotte dessus. Il change de nom à mi-chemin.
- Les champs de l'inscription apparaissent un par un, dès que la vague les a dépassés.
- La face cachée ne répond pas et n'est pas lue par le lecteur d'écran.
- Lâchée après 16 % du chemin, elle continue ; avant, elle revient.
- Mouvement réduit : pas de vague, un fondu de 200 ms.

## 5. Créer un compte, en deux moments

1. **Première fois** : le nom ou le pseudonyme, l'adresse, « Suivant ».
2. **Votre mot de passe** : l'écrire, l'écrire encore une fois, accepter les conditions, « Créer mon compte ».

C'est le même verre : son contenu change, il ne disparaît pas, et le clavier reste ouvert. La flèche revient en arrière sans rien perdre. En un seul moment, le verre cachait la moitié de la croix, et le bouton passait sous le clavier.

**Le mot de passe, partout pareil** : à l'inscription, après un oubli, et dans Mon profil.

- Tant que le champ est vide, un petit bouton : **Proposer**. Il écrit quatre mots simples dans les deux champs, en clair : `lampe-olive-nuit-sable`. Les mots sortent d'une liste d'au moins 2 000 mots français courts, sans accent ni mot blessant, tirés avec `Random.secure()`.
- Dès qu'on écrit, l'œil prend la place de « Proposer ». Il montre les deux champs ensemble.
- Une ligne se remplit pendant qu'on écrit. Une coche paraît quand les deux sont pareils.
- Le téléphone propose aussi le sien et le retient : les deux moments sont dans un seul `AutofillGroup`, avec l'adresse (`newUsername`) et les deux champs (`newPassword`).

**Mot de passe oublié**, dans le même verre : l'adresse, puis les six chiffres, puis le nouveau mot de passe. Le sixième chiffre mène à la suite. « Renvoyer » demande un autre code. Si le code est faux ou trop vieux, le verre revient aux chiffres et le dit. Ensuite, la connexion, avec l'adresse déjà écrite.

## 6. Continuer avec Google

Un bouton sous le bouton principal, dans les deux mondes. **Dans l'application, il n'apparaît que le jour où il marche.**

| Le compte choisi | Ce qui se passe |
|---|---|
| connu de SŌZŌ | le bonjour, puis la croix s'ouvre |
| inconnu | le monde violet, VOTRE NOM : le nom vient de Google, on peut le changer ; les conditions ; « Créer mon compte ». Aucun mot de passe |
| une adresse qui a déjà un mot de passe | ce mot de passe est demandé une fois, puis les deux sont reliés |

- La fenêtre qui s'ouvre est celle du téléphone. SŌZŌ ne voit jamais le mot de passe Google.
- Un compte créé ainsi n'a pas de mot de passe : Mon profil propose « Choisir un mot de passe », sans demander l'ancien. Supprimer ce compte demande de choisir Google une nouvelle fois.
- **Son apparence est imposée** : fond `#131314`, filet `#8E918F` de 1, texte `#E3E3E3`, et le « G » officiel, jamais redessiné ni recoloré. Celui de la maquette est un dessin d'attente.
- **Sur iPhone**, Apple demande alors une autre connexion qui laisse cacher son adresse (règle 4.8) : la sienne, « Continuer avec Apple ». Pas encore dessinée.

## 7. Bienvenue, puis l'accueil

1. Le compte est créé : le verre descend et s'efface, la vague coule hors de l'écran, l'image apparaît en entier.
2. « BIENVENUE NAOMI », « Je suis la porte. » (Jean 10.9), et un seul bouton : Entrer.
3. **La croix s'ouvre.** Son dessin grandit jusqu'à remplir l'écran, et l'accueil est derrière (880 ms).

Pour quelqu'un qui vient de se connecter, « BONJOUR NAOMI », selon l'heure, reste une seconde et demie, puis la croix s'ouvre toute seule. Un toucher suffit pour passer plus vite.

## 8. Le bonjour, à chaque ouverture

**Changé le 30/12 à la demande du propriétaire :** les mots du tableau valent pour la première visite de la journée. Ensuite, c'est « BON RETOUR, NAOMI. », avec « Vos pages vous attendaient. » Le titre de la page de connexion suit la même règle. Le détail est dans [ORGANISATION.md](ORGANISATION.md). La maquette et ses images montrent encore l'ancienne version.

Seulement pour qui est déjà connecté. Une page presque blanche (`#FCFAF5`), le texte noir, rien d'autre.

| Heure du téléphone | En grand | En petit |
|---|---|---|
| de 5 h à midi | BONJOUR, NAOMI. | Une nouvelle journée, de nouvelles pages à découvrir. |
| de midi à 18 h | BON APRÈS-MIDI, NAOMI. | Heureux de vous retrouver parmi les mots. |
| de 18 h à 5 h | BONSOIR, NAOMI. | Le soir est fait pour lire. |

- Les mots se lèvent ligne après ligne. À 1,6 s, **la page se replie dans le petit « Bonjour, Naomi. » de l'accueil**, au même endroit, au même mot (620 ms). Un toucher la replie tout de suite.
- L'accueil se prépare derrière : elle ne fait attendre personne.
- Elle ne vient jamais quand on revient d'une autre application, ni quand le lecteur se rouvre tout seul ([LECTURE.md](LECTURE.md), partie 3).
- Le nom est le premier mot du nom choisi. S'il a moins de trois lettres, ou si c'est un article, le nom reste entier : « La plume noire ». Trop long, il se fait plus petit : il ne sort jamais de l'écran.
- Mouvement réduit : elle paraît, puis s'efface.

## 9. Les règles, celles du site

| Champ | Règle |
|---|---|
| Nom ou pseudonyme | 2 à 60 signes |
| Adresse e-mail | une forme valable ; en minuscules, sans espace autour |
| Mot de passe | 8 signes au moins, écrit deux fois pareil |
| Conditions et confidentialité | la case est obligatoire ; les deux textes s'ouvrent sans quitter l'inscription |
| Code reçu par e-mail | 6 chiffres, valable 15 minutes |

- Une erreur se dit **dans le champ**, à la place de son nom, et le curseur s'y met. Pas de fenêtre, pas de liste rouge. Elle disparaît dès qu'on écrit.
- Une adresse déjà prise ramène au premier moment, et le champ le dit.
- Pendant l'envoi, la flèche du bouton avance, et rien d'autre ne bouge. Le serveur gratuit peut dormir : après 3 secondes, « SŌZŌ se réveille… ». Sans réseau : « Pas de réseau. Réessayez dans un instant. »
- Trop de mots de passe faux : le serveur fait attendre et dit quoi faire. Sa phrase paraît au même endroit que « Pas de réseau », et l'écran garde ce qui était écrit.
- Le clavier ouvert replie le titre et le bouton Google : le champ et le bouton principal restent visibles.
- Retour d'Android : ferme le clavier, puis revient au moment d'avant, puis à la connexion, puis quitte.

## 10. Les composants

`EcranEntree` (un `AnimationController`, de 0 à 1) · `Introduction` (trois calques, un seul contrôleur) · `MondeNuit` et `MondeViolet`, chacun dans un `RepaintBoundary` · `Vague` (`CustomClipper` pour le monde violet, `CustomPainter` pour deux nappes et trois lignes) · `Verre` · `ChampVerre` · `NouveauMotDePasse`, le même à trois endroits · `BoutonGoogle` · `Bienvenue` · `CroixOuverte` (`CustomClipper` : un polygone de douze points) · `Bonjour` (`CustomClipper` : un rectangle arrondi, de l'écran entier à la pilule de l'accueil).

**Sur tous les téléphones.** L'image couvre l'écran, accrochée en haut. La vague, « Déjà un compte ? » et le bouton se placent d'après le bas de l'écran, jamais d'après le haut. Sous 720 de haut, le titre tient sur une ligne, sans la plume : la croix garde sa place. Sous 620, il se fait plus petit et le mot SŌZŌ s'efface à l'inscription.

**La croix, ou seulement sa lumière.** Si le haut du verre est à moins de 205 du haut de l'écran dans la nuit, de 160 dans le violet, la copie floue recouvre l'image en 250 ms, agrandie 2,2 fois depuis le haut. Quand le verre s'en va, l'image redevient nette. Ces deux nombres valent pour une image de 360 × 820 ; les multiplier par son agrandissement. Dans l'application, compter avec la vraie hauteur du clavier.

Vu à l'œil et mesuré de 320 × 568 à 430 × 932, avec et sans clavier : aucun texte ne dépasse, la croix n'est jamais coupée au mauvais endroit.

**Vitesse.** Aucun flou en direct. Le verre montre une copie déjà floue de l'image, au même endroit. Les quatre images pèsent 0,2 Mo en tout. Sur le Redmi : 95 % des images à temps pendant la vague, sinon une nappe et deux lignes en moins.

Tracés, positions et durées exacts : `entree.js` et `entree.css` dans [maquettes/neo/source](maquettes/neo/source/).

## 11. Ce qui doit exister avant de relier

| Besoin | État |
|---|---|
| Connexion, inscription, code | existent sur le serveur |
| Connexion avec Google | n'existe pas sur le serveur. Il faut une route, un compte Google au nom de SŌZŌ, que le propriétaire crée lui-même, et le fichier officiel du bouton |
| Envoi du code par e-mail | **aucun e-mail ne part du serveur aujourd'hui** : « Mot de passe oublié » reste caché dans l'application tant que ce n'est pas réglé. La marche à suivre est dans [REPRISE.md](../REPRISE.md), §4 |
| Téléphone reconnu | un appareil où le compte a déjà été ouvert garde ses propres essais de mot de passe ([REPRISE.md](../REPRISE.md), §21). Sur le site, c'est un cookie. Pour l'application, le serveur donnera ce repère à la connexion ; elle le garde dans le coffre, même après une déconnexion, et le renvoie à la connexion suivante |
| Textes des conditions et de la confidentialité | à compléter par le propriétaire : les passages entre crochets sont surlignés. Les deux mots s'ouvrent sur place à l'inscription ([image](maquettes/neo/entree-conditions.webp)), sans rien perdre de ce qui est rempli ; ils sont aussi dans Mon profil, « Aide et conditions ». Ce sont les projets du site, copiés mot pour mot, avec leur mention « Projet à valider » |
| La charte | elle n'est pas demandée ici, mais avant la première publication ([ESPACE-AUTEUR.md](ESPACE-AUTEUR.md), partie 13) |

L'application garde son jeton dans le coffre du téléphone (`flutter_secure_storage`), jamais le mot de passe.

## 12. Les essais

Joués sur la maquette par un programme, au doigt : l'introduction une seule fois, la passer, son chemin jusqu'à l'inscription ; la vague au bouton puis au doigt, la face cachée ; chaque erreur, une par une ; les deux moments et le retour ; « Proposer », l'œil, la coche ; le code ; Google connu, inconnu, annulé, sans réseau ; bienvenue, ouverture de la croix, déconnexion ; le bonjour à quatre heures du jour, son repli, un nom long, un nom de plume, le mouvement réduit. Tous réussis le 30/12/2026.

À refaire dans l'application, sur le Redmi : sans réseau, réseau lent, mauvais mot de passe, adresse déjà prise, clavier qui recouvre un champ, rotation, texte d'Android à 200 %, lecteur d'écran, remplissage automatique, mot de passe proposé par le téléphone.

Lu le 30/12/2026 : [le bouton de Google](https://developers.google.com/identity/branding-guidelines), [les règles d'Apple](https://developer.apple.com/app-store/review/guidelines/#login-services), [l'écran de démarrage d'Android](https://developer.android.com/reference/android/window/SplashScreen).
