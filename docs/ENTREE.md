# L'entrée : connexion, inscription, bienvenue

> **Apparence approuvée par le propriétaire le 29/12/2026.** Il a demandé le même jour cinq changements qui ne sont pas encore dessinés : partie 8.

Couleurs, caractères et mouvements communs : [STYLE.md](STYLE.md). Ce que le propriétaire a demandé : deux écrans, connexion et inscription ; une vague bleue en haut de la connexion, qui descend quand on touche « S'inscrire » et change le monde ; un panneau transparent posé sur une image liée à Dieu et à la prière ; un fond noir touché de bleu et de blanc d'un côté, tout violet de l'autre ; et « Ah, ça c'est différent ». Ensuite un écran de bienvenue, puis l'accueil.

L'idée d'une vague qui change l'écran vient d'une autre application du propriétaire. Rien n'en est copié. L'image envoyée comme exemple n'a servi que pour le principe du verre.

| À regarder | |
|---|---|
| [Le mouvement](maquettes/neo-entree.gif) | connexion, vague, inscription, bienvenue, la croix s'ouvre |
| [Connexion](maquettes/neo/entree-connexion.webp) | [remplie, avec le clavier](maquettes/neo/entree-connexion-remplie.webp), [mot de passe oublié](maquettes/neo/entree-mot-de-passe-oublie.webp), [code reçu](maquettes/neo/entree-code.webp), [bonjour](maquettes/neo/entree-retour.webp) |
| [La vague, à mi-chemin](maquettes/neo/entree-vague.webp) | |
| [Inscription](maquettes/neo/entree-inscription.webp) | [une erreur](maquettes/neo/entree-erreur.webp) |
| [Bienvenue](maquettes/neo/entree-bienvenue.webp) | [la croix s'ouvre](maquettes/neo/entree-croix-ouverte.webp) |

Dans la maquette (`essayer.html`), tout se joue vraiment, sans aucun serveur : n'importe quelle adresse et n'importe quel mot de passe conviennent. **N'y écrire aucun vrai mot de passe.**

## 1. Les deux mondes

| | Connexion | Inscription |
|---|---|---|
| Couleurs | noir, bleu nuit, blanc | violet |
| Image | une croix de lumière, quelqu'un à genoux devant elle, sur l'eau | la même croix, tout près ; la même personne, debout, bras levés |
| Titre | BON RETOUR | PREMIÈRE FOIS |
| Champs | adresse e-mail, mot de passe | nom ou pseudonyme, adresse e-mail, mot de passe, conditions |
| Bouton | Se connecter | Créer mon compte |
| Vague | en haut, avec « S'inscrire » qui flotte dessus | en bas, avec « Déjà un compte ? » et « Se connecter » |

**La personne va disparaître des deux images** (partie 8). Elles ont été dessinées pour SŌZŌ : personne de réel n'y figure. La croix est toujours droite, jamais à l'envers, et son reflet dans l'eau n'est jamais une croix : un chemin de petits éclats dans la nuit, un trait brisé dans le violet. La personne prie : ce n'est jamais une crucifixion.

**Le verre.** Un panneau posé sur l'image, arrondi 34, avec un filet de lumière et un grain très léger. Derrière lui, l'image est floue. Les champs sont plus clairs que le verre. Contraste mesuré sur l'image : au moins 4,5 pour tous les textes.

## 2. La vague

- Un seul nombre commande tout : 0, la nuit ; 1, le violet. Le bouton l'emmène de l'un à l'autre en 1 150 ms ; le doigt peut aussi la tirer et la lâcher.
- Au-dessus de la vague, le monde violet ; en dessous, la nuit. La vague fait 140 de haut, se penche et se creuse pendant la descente, puis se calme. Au repos, elle flotte à peine.
- Le bouton flotte dessus. Il change de nom à mi-chemin.
- Les champs de l'inscription apparaissent un par un, dès que la vague les a dépassés.
- La face cachée ne répond pas et n'est pas lue par le lecteur d'écran.
- Lâchée après 16 % du chemin, elle continue ; avant, elle revient.
- Mouvement réduit : pas de vague, un fondu de 200 ms.

## 3. Bienvenue, puis l'accueil

1. Le compte est créé : le verre descend et s'efface, la vague coule hors de l'écran, l'image apparaît en entier.
2. « BIENVENUE NAOMI », « Je suis la porte. » (Jean 10.9), et un seul bouton : Entrer.
3. **La croix s'ouvre.** Son dessin grandit jusqu'à remplir l'écran, et l'accueil est derrière (880 ms).

Pour quelqu'un qui revient, « BONJOUR NAOMI » (ou « BONSOIR » après 18 h) reste une seconde et demie, puis la croix s'ouvre toute seule. Un toucher suffit pour passer plus vite. Déjà connecté, on verra une page de bienvenue plus simple (partie 8).

## 4. Les règles, celles du site

| Champ | Règle |
|---|---|
| Nom ou pseudonyme | 2 à 60 signes |
| Adresse e-mail | une forme valable ; en minuscules, sans espace autour |
| Mot de passe | 8 signes au moins ; une ligne se remplit pendant qu'on écrit ; l'œil le montre |
| Conditions et confidentialité | la case est obligatoire ; les deux textes s'ouvrent sans quitter l'inscription |
| Mot de passe oublié | un code à 6 chiffres, valable 15 minutes, puis un nouveau mot de passe |

- Une erreur se dit **dans le champ**, à la place de son nom, et le curseur s'y met. Pas de fenêtre, pas de liste rouge. Elle disparaît dès qu'on écrit.
- Pendant l'envoi, la flèche du bouton avance, et rien d'autre ne bouge. Le serveur gratuit peut dormir : après 3 secondes, « SŌZŌ se réveille… ». Sans réseau : « Pas de connexion. Réessayez. »
- Le téléphone peut remplir et retenir l'adresse et le mot de passe (`AutofillGroup`).
- Le clavier ouvert replie le titre : le champ et le bouton restent visibles.
- Retour d'Android : ferme le clavier, puis revient à la connexion, puis quitte.

## 5. Les composants

`EcranEntree` (un `AnimationController`, de 0 à 1) · `MondeNuit` et `MondeViolet`, chacun dans un `RepaintBoundary` · `Vague` (`CustomClipper` pour le monde violet, `CustomPainter` pour deux nappes et trois lignes) · `Verre` · `ChampVerre` · `Bienvenue` · `CroixOuverte` (`CustomClipper` : un polygone de douze points).

**Vitesse.** Aucun flou en direct. Le verre montre une copie déjà floue de l'image, au même endroit. Les quatre images pèsent 0,2 Mo en tout. Sur le Redmi : 95 % des images à temps pendant la vague, sinon une nappe et deux lignes en moins.

Tracés, positions et durées exacts : `entree.js` et `entree.css` dans [maquettes/neo/source](maquettes/neo/source/).

## 6. Ce qui doit exister avant de relier

| Besoin | État |
|---|---|
| Connexion, inscription, code | existent sur le serveur |
| Connexion avec Google | n'existe pas sur le serveur. Il faut une route, et un compte Google au nom de SŌZŌ, que le propriétaire crée lui-même. Sur iPhone, Apple demande alors une autre connexion équivalente (règle 4.8, à relire ce jour-là) |
| Envoi du code par e-mail | **aucun e-mail ne part du serveur aujourd'hui** : « Mot de passe oublié » reste caché dans l'application tant que ce n'est pas réglé |
| Textes des conditions et de la confidentialité | à compléter par le propriétaire |

L'application garde son jeton dans le coffre du téléphone (`flutter_secure_storage`), jamais le mot de passe.

## 7. Les essais

Joués sur la maquette par un programme, au doigt : erreurs une par une, œil, code, vague au bouton puis au doigt, face cachée, bienvenue, ouverture de la croix, réouverture sans se reconnecter, déconnexion. Tous réussis le 29/12/2026.

À refaire dans l'application, sur le Redmi : sans réseau, réseau lent, mauvais mot de passe, adresse déjà prise, clavier qui recouvre un champ, rotation, texte d'Android à 200 %, lecteur d'écran, remplissage automatique.

## 8. Ce qui change, demandé le 29/12/2026 et pas encore dessiné

| Demandé | Ce qui sera dessiné |
|---|---|
| **Une introduction, une seule fois** | Tout noir, comme le fond de l'icône : la plume et l'ovale s'éclairent, puis « Bienvenue dans SŌZŌ. » en blanc. Deux secondes environ ; un toucher la passe. Elle mène à la connexion et ne revient jamais. |
| **La croix, sans la personne** | Les deux images se refont avec la même croix, la même lumière et la même eau. |
| **Confirmer le mot de passe** | Un second champ, qui n'apparaît qu'une fois le premier assez long. Le téléphone peut proposer un mot de passe sûr et le retenir. |
| **Google** | Un bouton sous le formulaire, dans les deux mondes. Dans l'application, il n'apparaît que le jour où il marche. |
| **Une bienvenue au retour** | Une page presque blanche, texte noir : « Bonjour, Naomi. », « Bon après-midi, Naomi. » dès midi, « Bonsoir, Naomi. » dès 18 h, puis une petite phrase, comme « Heureux de vous retrouver parmi les mots. » Elle laisse ensuite la place à l'accueil. |

**Pour que la bienvenue ne lasse pas :** une seconde et demie au plus, et un toucher la passe. Elle paraît quand on ouvre l'application, jamais quand on revient d'une autre application, ni quand le lecteur se rouvre tout seul ([LECTURE.md](LECTURE.md), partie 3). L'heure est celle du téléphone, et le nom celui du compte.
