# La lecture : page du livre, lecteur, Mes lectures, reprise

> **Apparence approuvée par le propriétaire le 29/12/2026.** Depuis, « Mes lectures » a changé de menu : elle est dans **Notes**, sous « Lectures » ([ORGANISATION.md](ORGANISATION.md), partie 6), et les images la montrent à sa place. Le lecteur n'a pas changé. La page du livre a gagné un prix, un partage et la page de son auteur : ces ajouts attendent son accord.

Les couleurs, les caractères et les mouvements sont dans [STYLE.md](STYLE.md). Ce qui se passe avant l'accueil : [ENTREE.md](ENTREE.md). Plan général : [AUDIT-FLUTTER.md](AUDIT-FLUTTER.md), partie 7. État du travail : [JOURNAL-FLUTTER.md](JOURNAL-FLUTTER.md).

Le dépôt est public : aucun secret, aucune faille ici. Le recueil personnel « Sōzō » n'est jamais cité. Le livre des images, « Ce que garde la mer », est inventé, comme son auteur, ses chiffres et ses avis.

## 1. Ce que le propriétaire a demandé

- **Page du livre** : la couverture d'abord, seule et presque en plein écran. En glissant, elle devient le fond et le livre se raconte. « Une expérience éditoriale, pas une fiche produit. »
- **Lecteur** : deux petits boutons, « une interface presque invisible ». Surtout pas un lecteur PDF.
- **Mes lectures** : en cours, enregistrés, favoris, téléchargés, terminés, historique, avec une ligne de progression comme sur une vidéo.
- **Reprise** : retrouver l'endroit exact, toujours, sur tous ses appareils, même après une coupure.
- **Vérifier pour de vrai** : « Ne considère pas une fonctionnalité comme terminée simplement parce que son bouton apparaît à l'écran. »
- **Peu de mots, et pas trop de blanc** : son dernier message. La page de lecture est donc crème au départ ; le blanc reste un choix.

## 2. Les images et la maquette

| Planche | Écrans seuls |
|---|---|
| [Lire](maquettes/neo-2-lire.webp) : accueil et page du livre | [accueil](maquettes/neo/accueil.webp), [en descendant](maquettes/neo/accueil-en-descendant.webp), [tout en bas](maquettes/neo/accueil-bas.webp), [première fois](maquettes/neo/accueil-premiere-fois.webp) · [couverture](maquettes/neo/livre-couverture.webp), [transition](maquettes/neo/livre-transition.webp), [présentation](maquettes/neo/livre-presentation.webp), [actions](maquettes/neo/livre-actions.webp), [suite](maquettes/neo/livre-suite.webp) · [livre payant](maquettes/neo/livre-payant.webp), [acheter](maquettes/neo/livre-acheter.webp), [partager](maquettes/neo/livre-partager.webp), [son propre livre](maquettes/neo/livre-paru.webp) |
| la même : lecteur | [ouverture](maquettes/neo/lecteur-ouverture.webp), [en lisant](maquettes/neo/lecteur-en-lisant.webp), [le livre](maquettes/neo/lecteur-livre.webp), [sommaire](maquettes/neo/lecteur-sommaire.webp), [réglages](maquettes/neo/lecteur-reglages.webp), [chercher](maquettes/neo/lecteur-chercher.webp), [pages](maquettes/neo/lecteur-pages.webp), [automatique](maquettes/neo/lecteur-auto.webp), [page noire](maquettes/neo/lecteur-noir.webp), [phrase choisie](maquettes/neo/lecteur-phrase.webp) |
| [Notes](maquettes/menu-4-notes.webp) : Mes lectures | [en cours](maquettes/neo/notes-lectures.webp), [enregistrés](maquettes/neo/notes-enregistres.webp), [terminés](maquettes/neo/notes-termines.webp), [passages gardés](maquettes/neo/notes-gardes.webp), [première fois](maquettes/neo/notes-premiere-fois.webp) · [reprise](maquettes/neo/lecteur-reprise.webp), [autre téléphone](maquettes/neo/lecteur-autre-telephone.webp), [fin](maquettes/neo/lecteur-fin.webp), [à suivre](maquettes/neo/lecteur-a-suivre.webp) |

Les écrans des cinq menus, de la recherche et des pages d'auteurs sont listés dans [ORGANISATION.md](ORGANISATION.md), parties 3 à 12.

**La maquette marche pour de vrai** : [neo/source](maquettes/neo/source/). Ouvrir `essayer.html` dans Edge ou Chrome, au doigt ou à la souris. Elle commence par l'introduction, comme une première fois ; aux ouvertures suivantes, par le bonjour, à l'heure de l'ordinateur. À gauche du téléphone, **Revoir** rejoue l'introduction et les trois bonjours sans rien effacer. Elle garde la position, les réglages et les choix. Tous les livres ont leur page ; un seul s'ouvre à la lecture : « Ce que garde la mer ». Les polices viennent de Google Fonts, donc d'Internet. L'[animation](maquettes/neo-parcours.gif) montre les cinq menus en mouvement.

Un état précis s'ouvre par l'adresse, à 360 × 820 : `proto.html#neuf&v=lecteur&ch=3&b=8`. `neuf` efface la mémoire, `ex` pose une lecture à 30 %, `vide` montre la première fois, `s=` fait défiler, `h=` choisit l'heure (10 h 30 sinon, ou l'heure de l'ordinateur avec `vrai`), `ecran=320x568` change de téléphone.

| `v=` | Avec |
|---|---|
| `entree` | `m=intro`, `inscription`, `cle` (le mot de passe), `nom`, `oubli`, `code`, `neuf`, `expiree`, `bienvenue`, `retour` ; `rempli=1`, `clav`, `fen` (Google) |
| `bonjour` | `h=8`, `15`, `21` |
| `arret` | `m=maj` (version trop ancienne), `panne` (service arrêté), `perdu:t:nadia` (lien mort) |
| `accueil`, `avis` | |
| `inspiration` | `de=` et le nom du texte ; `bas=partager`, `signaler`, `histoire` ; `sanstemoin` pour un jour sans témoignage |
| `rechercher` | `m=auteurs`, `recommandes`, `nouveautes`, `populaires`, `foi` ; `q=` et des mots |
| `livre`, `auteur` | `x=` et son nom ; pour un livre, `achat` ; pour un auteur, `volet=livres` ou `textes` |
| `lecteur` | `ch=`, `b=` |
| `bible` | `t=ancien`, `q=` et une référence ou des mots, `bib=Psaume 23` pour la reprise |
| `passage` | `x=Jean 3.16`, `pris=16,17` pour des versets touchés |
| `notes` | `p=ecrits`, `lectures`, `gardes` ; `r=` et la liste |
| `profil` | `reg=` et le panneau |
| `ecrire`, `oeuvre`, `nouvelle`, `editeur`, `apercu`, `court`, `pose` | [ESPACE-AUTEUR.md](ESPACE-AUTEUR.md), partie 2 |

Pour les moments difficiles : `lien=https://sozo.example/t/…` (un lien reçu), `sansplume`, `prevue=aube` (parution choisie), `reponse=oui` ou `non` (un texte lu par SŌZŌ), `sansreseau`, `panne` (rien ne répond), `attente` (la forme qui respire).

## 3. Le parcours

```
Entrée ── Accueil ── « Reprendre » ───────────────────┐
            │                                         │
            ├─ une couverture ── Page du livre ── « Lire » ── Lecteur (plein écran)
            │                    « Continuer · 30 % »   ├─ i ── panneau : Livre · Sommaire · Réglages
            └─ « Voir tout » ─┐                         ├─ appui long ── Garder · Noter · Partager · Copier
                              │                         └─ dernière page ── Fin
Notes ──┬─ Lectures : En cours · Enregistrés · Favoris · Téléchargés · Terminés · Historique
        └─ Gardés ── un passage ── Lecteur, à cette phrase
Inspiration ── « Dans le livre » ── Lecteur, à cette phrase. Quitter ramène au même texte
```

- **Deux touchers au plus entre l'ouverture de l'application et la phrase où l'on s'était arrêté.**
- Quitter le lecteur ramène là d'où l'on vient, au même endroit : page du livre, Accueil, Notes, ou le texte d'Inspiration qu'on regardait.
- Dans une carte de reprise, la couverture ouvre la page du livre ; tout le reste ouvre le texte.
- Si Android a fermé l'application pendant la lecture, elle rouvre le livre directement quand moins de 30 minutes ont passé. Après, elle rouvre l'accueil, avec le bloc « Reprendre » sous la photo.

| Adresse | Écran |
|---|---|
| `/livre/:slug` | Page du livre |
| `/livre/:slug/lire` | Lecteur. La position vient du téléphone, pas de l'adresse |
| `/livre/:slug/lire?page=n` | Lecteur, à une page précise (commentaire, marque-page, notification) |
| `/notes/lectures` | Notes, sur « Lectures » |

**Bouton retour d'Android, dans cet ordre :** il lâche la phrase choisie, ferme le panneau, puis quitte le lecteur. Jamais de question : la place est déjà gardée.

## 4. La page du livre

**La première vue** : la couverture, la flèche de retour, le cœur, et un petit chevron qui bouge doucement. Rien d'autre.

**En glissant**, la couverture devient floue sous un voile prune et le livre se raconte, dans cet ordre :

1. le titre en géant, l'auteur, « Gratuit » en tilleul ou le prix en or, « Récit · 300 pages · ★ 4,7 » ;
2. la feuille crème, arrondie de 32 : la description, sans titre au-dessus ;
3. trois actions à contour : Bibliothèque, Télécharger, J'aime ;
4. l'auteur, sur un bloc lilas, avec « Suivre » : toucher son nom ouvre sa page publique ;
5. une bande de quatre chiffres : pages, chapitres, heures de lecture, note ;
6. les quatre premiers chapitres, et « Voir tout » ;
7. un avis, sur un bloc tilleul, puis Donner mon avis, Partager ce livre, Signaler ce livre.

La note n'apparaît que s'il y a des avis. Passé 990 de défilement, le haut devient une barre crème avec le titre.

**Le bouton violet** (60 de haut) arrive par le bas dès 260 de défilement et ne quitte plus l'écran : « Lire le livre », puis « Continuer · 30 % », puis « Relire ». Pour un livre payant qu'on n'a pas : « Acheter · 3 $ ». Sur son propre livre : « Modifier ».

**Un livre payant.** « Acheter » ouvre un panneau : la couverture, le prix, « Payer sur le site ». Aucun paiement dans l'application. Ce modèle attend l'accord du propriétaire ([AUDIT-FLUTTER.md](AUDIT-FLUTTER.md), partie 5).

**Partager** ouvre le même panneau que pour un texte, avec la couverture comme image. **Signaler** demande un motif parmi cinq ([ORGANISATION.md](ORGANISATION.md), partie 10).

| Action | Allumée | Ce qu'elle fait |
|---|---|---|
| Favori, le cœur en haut | cœur violet plein | privé, se retrouve dans Favoris |
| Bibliothèque | fond lilas | c'est le « suivre » d'aujourd'hui : le livre est rangé dans Notes, « Enregistrés », et ses nouvelles pages sont annoncées |
| Télécharger | fond tilleul | taille affichée avant, puis « 64 % », puis « Hors connexion » |
| J'aime | fond violet | compté par SŌZŌ, mais le nombre n'est jamais affiché ; le livre se retrouve aussi dans Favoris |
| Suivre | « Suivi » | suit l'auteur ; ses textes passent devant dans Inspiration, et la cloche prévient de ses livres et de ses textes |

« Favoris » réunit donc « les livres qu'il a aimés ou enregistrés », comme demandé.

**À garder du site**, même si l'image ne le montre pas : prochaines parutions, accès et prix, « Vous possédez ce livre », tri des chapitres, mention « Livre d'exemple ».

**Composants.** `Hero` pour la couverture (de la vignette à l'écran entier), `CustomScrollView` avec `SliverToBoxAdapter`, un seul `ScrollController` qui pilote flou, voile et barre, `AnimatedSwitcher` pour l'état des boutons. Le flou est préparé une fois à l'ouverture (voir STYLE.md, partie 8).

## 5. Le lecteur

### À l'écran

- Page « Papier », texte noir, Literata 18,5, interligne 1,62, marges de 26. Aligné à gauche : sur 36 signes par ligne, un texte justifié se troue.
- **Deux boutons de 44, sans contour ni fond** : « i » à gauche, retour à droite. En bas, « Chapitre 4 · 30 % » et « 90 sur 300 » au-dessus du trait. Le « i » ouvre le panneau, et le referme.
- Tout s'efface dès que le texte bouge, et la barre d'état d'Android aussi (`SystemUiMode.immersiveSticky`). Un toucher ramène tout. Un second toucher efface.
- En haut et en bas, le texte se fond dans la page : aucune ligne ne passe nette sous la caméra ni sous les boutons.
- L'écran reste allumé pendant la lecture : cinq minutes après le dernier geste, et tout le temps en mode Auto.

### Les gestes

| Geste | Effet |
|---|---|
| Glisser de haut en bas | le texte suit, sans fin de page ; le chapitre suivant est déjà là |
| Toucher | montre ou efface les boutons |
| Appui long | la phrase entière se colore ; quatre gestes : Garder, Noter, Partager, Copier. Des poignées l'agrandissent. Le menu s'ouvre à côté du doigt, jamais dessous. Le doigt qui l'ouvre ne le referme pas en se levant, et n'appuie sur aucun de ses boutons |
| Mode Pages : glisser, ou toucher un bord | une page, une seule. Un geste de moins de 44 revient en place ; sous 8, c'est un doigt qui tremble. Deux touchers rapides tournent deux pages. On vise toujours un numéro de page, jamais « là où l'on est, plus une » : la page finit droite, même si on la touche en plein mouvement |
| Mode Auto : toucher | la pastille revient (−, vitesse, +, pause) ; elle s'endort au bout de 3 secondes |
| Pincer | change la taille du texte |
| Glisser le point du trait, en bas | avance dans le livre |

**Revenir après un saut.** Un chapitre du sommaire, un résultat de recherche, un passage touché dans Notes, le point du trait : si le saut dépasse 250 mots, une pastille noire « ↩ Page 90 » propose le retour pendant 12 secondes, comptées depuis le dernier saut. On ne perd jamais sa place par curiosité.

**Garder et Noter.** « Garder » range la phrase dans Notes. « Noter » ouvre un petit panneau avec la phrase et un champ ; la note de la personne se retrouve sous la phrase, dans Notes. Toucher un passage dans Notes rouvre le livre à cette phrase, marquée de violet. « Copier » et « Garder » le disent d'un mot, sans fenêtre.

### Le panneau du « i »

Trois parties, sans quitter la page, qui reste visible au-dessus.

- **Livre** : couverture, titre, auteur, genre, date, description. Puis Marquer et Chercher.
- **Sommaire** : chapitres et leur première page. Le chapitre en cours est lilas, avec « Ici ».
- **Réglages** : effet immédiat sur la page visible.

**Chercher dans le livre** : à partir de deux lettres, sans tenir compte des accents ni des majuscules ; le mot est surligné dans sa phrase, avec le chapitre et la page ; 40 résultats au plus. Toucher un résultat y va.

| Réglage | Choix | Départ |
|---|---|---|
| Taille | de 15 à 26, par demi-point | 18,5 |
| Police | Livre (Literata), Nette (Archivo), Lisible (à choisir, partie 11) | Livre |
| Interligne | 1,46 · 1,62 · 1,82 | 1,62 |
| Marges | 18 · 26 · 38 | 26 |
| Luminosité | dans SŌZŌ seulement, jamais celle du téléphone | celle du téléphone |
| Page | Papier, Blanc, Brun, Noir | Papier |
| Défilement | Continu, Pages, Auto | Continu |
| Vitesse (mode Auto) | de 80 à 320 mots par minute | 180 |

Deux réglages du site se rangent au bas du panneau : « Éclairer le paragraphe lu » et « Mise en page de l'auteur ». Les réglages valent pour tous les livres et restent sur le téléphone.

Luminosité : sur Android, celle de la fenêtre, sans aucune permission. Sur iPhone, ce réglage toucherait tout le téléphone : poser un voile noir de 62 % au plus.

### Le texte

Titres de chapitre (numéro géant violet, titre géant), sous-titres, paragraphes avec retrait, dialogues, citations avec leur source, images bord à bord avec légende, séparations, vers. Les quatre premiers mots d'un chapitre sont en petites capitales. En mode Pages, une image, une citation ou un sous-titre n'est jamais coupé entre deux pages, et la dernière page du livre garde ses marges comme les autres. Un chapitre se termine par une ligne fine et le titre du suivant.

**La fin.** Un bloc violet : « FIN » en géant, « Rangé dans vos lectures terminées. », cinq étoiles d'or pour donner sa note, et « Mes lectures ». Le livre passe tout seul d'En cours à Terminés, et le bas de page dit « Terminé · 300 sur 300 ». Pour un livre qui paraît encore : « À SUIVRE », la date si elle est connue, « Me prévenir » (qui l'ajoute à sa bibliothèque) et « Revenir à mes lectures ».

### Ce qui ne change pas

Marque-pages, passages et notes, recherche dans le livre, partage en image, pages payantes et programmées, filigrane au nom du lecteur et copie limitée à 300 signes sur une page achetée. Le serveur décide toujours de ce qui peut se lire. **Aucune voix** : l'application ne lit rien à voix haute, ni livre ni Bible (décision du propriétaire, 30/12) ; le bouton du site reste sur le site. Les commentaires en fin de chapitre restent sur le site aussi ; l'application n'en montre pas (« Pas de commentaires », 29/12).

### Composants

- `CustomScrollView` avec une clé `center` sur le chapitre ouvert : on ajoute des chapitres avant et après sans que la page saute. Un `SliverList` par chapitre, un élément par paragraphe.
- Le mot sous les yeux : `RenderParagraph.getPositionForOffset`. La place d'un mot : `getBoxesForSelection`.
- Mode Pages : coupures calculées avec `TextPainter`, un chapitre à la fois, par petits morceaux entre deux images ; `PageView.builder`.
- Mode Auto : `Ticker`, arrêté dès qu'un doigt, un panneau ou l'arrière-plan intervient.
- `SelectionArea` ne suffit pas (une phrase d'un coup, menu de SŌZŌ, limite de copie) : sélection faite par SŌZŌ sur le paragraphe touché.

**Vitesse exigée sur le Redmi :** première page en moins de 500 ms ; 95 % des images à temps en faisant défiler un livre de 150 000 mots ; mémoire stable après une heure de mode Auto. Quand rien ne bouge, rien ne se redessine.

## 6. Mes lectures

Dans **Notes**, sous « Lectures ». On y arrive aussi en un toucher depuis l'Accueil : « Voir tout », à côté de Reprendre. L'écran noir de Notes, puis six listes en pastilles, chacune avec son nombre.

| Liste | Contenu |
|---|---|
| **En cours** | le dernier livre lu, en grand : couverture, titre, auteur, « 30 % », chapitre, trait, « Continuer ». Les autres en cartes plus petites, avec leur trait et une flèche lilas |
| **Enregistrés** | les livres ajoutés ou achetés, en grille de trois. Le trait au bas d'une couverture dit où l'on en est. Trois rangements, un toucher pour passer au suivant : Récents, De A à Z, À lire d'abord (pas encore commencés) |
| **Favoris** | aimés ou mis en favori |
| **Téléchargés** | ceux qui s'ouvrent sans réseau |
| **Terminés** | avec leur date |
| **Historique** | tout ce qu'on a ouvert, du plus récent au plus ancien |

- Un livre entre dans En cours après sa première page lue, pas à la simple ouverture. Appui long : Continuer, la page du livre, ou « Retirer d'En cours », avec « Annuler » ([l'image](maquettes/neo/lectures-retirer.webp)). Sa position reste gardée ; il revient dès qu'on le relit.
- Le temps restant n'apparaît qu'une fois la vitesse de lecture vraiment connue (partie 7).
- Rien à montrer : « Votre premier livre se rangera ici. » et « Trouver un livre ». Chaque liste a sa phrase.
- Le nombre de livres lus est dans Mon profil, et mène à Terminés. Achats, reçus et ventes restent sur le site.

## 7. La position : la règle la plus importante

### Ce qu'on garde

| Donnée | Pourquoi |
|---|---|
| livre, page de l'auteur (`pages.id`) | cette page ne change jamais de numéro une fois parue ; le chapitre s'en déduit |
| paragraphe, signe | l'endroit exact |
| les 32 signes qui suivent | retrouver l'endroit si l'auteur a corrigé son texte |
| part de la page déjà lue | dernier recours si le passage a disparu |
| heure de lecture, appareil | choisir entre deux téléphones |

**Jamais une page affichée ni une hauteur en pixels** : elles changent avec la police et l'écran.

### L'ancre

L'ancre est le premier mot de la première ligne lue, sous les boutons. **Seule la lecture la déplace. Un réglage, une rotation, un panneau ou un changement de mode, jamais.** Après un réglage, la page se remet en place pour que ce mot reste en haut. Dans la maquette, 34 réglages de suite laissent le même mot en haut de la page.

À la reprise, une marque violette de 5 montre la ligne pendant 2,6 secondes, puis disparaît.

### Les règles, déjà écrites

[`position.js`](maquettes/neo/source/position.js) contient les trois règles, sans aucun écran, et [`regles.mjs`](maquettes/neo/source/regles.mjs) leurs 14 essais. À réécrire telles quelles en Dart, avec les mêmes essais.

1. **Retrouver.** Les 32 signes sont au même endroit : on y va. Sinon on les cherche, du chapitre le plus proche au plus lointain. Sinon les 18 premiers. Sinon la même part de la page. Jamais le début du livre.
2. **Choisir entre deux appareils.** La lecture la plus récente gagne. Si l'autre est plus loin de plus d'une page (250 mots), une ligne discrète le propose : « Sur votre autre téléphone, vous étiez plus loin : page 106. » Y aller, ou Rester ici. On ne saute jamais tout seul.
3. **Mesurer la vitesse.** Seules comptent les séances de plus de 20 secondes, entre 60 et 600 mots par minute. Sous dix minutes mesurées, le temps restant ne s'affiche pas. La vitesse ne quitte pas le téléphone.

### Quand on enregistre

| Moment | Où |
|---|---|
| à chaque arrêt du défilement (250 ms) | base du téléphone |
| en quittant, en verrouillant, en changeant d'application, à l'arrivée d'un appel | base du téléphone, aussitôt |
| 30 secondes après un changement, en quittant, et au retour du réseau | serveur |

L'écriture sur le téléphone passe toujours en premier. L'envoi attend dans une file, et seule la dernière position de chaque livre y reste. Au pire, une fermeture brutale fait perdre un quart de seconde de défilement.

### La progression

- Elle se compte en **mots lus sur mots parus**, d'après la position, jamais en pages affichées.
- Le numéro affiché est celui de la page de l'auteur, le même que sur le site et sur tous les téléphones : les achats, les commentaires et les marque-pages s'en servent déjà. Dans la maquette, une page vaut 250 mots.
- Si l'auteur publie de nouvelles pages, le pourcentage baisse : c'est juste. Un livre lu jusqu'à la dernière page parue mais inachevé reste dans En cours, avec « À jour ».
- Terminé : la dernière page est lue et l'auteur a fini le livre. Le relire ne l'enlève pas de Terminés.

### L'heure

Un téléphone peut être mal réglé. L'application compare son heure à celle du serveur à chaque échange et corrige l'écart. Le serveur ramène à son heure toute date venue du futur.

## 8. Ce que le serveur sait déjà, et ce qui manque

| Besoin | Aujourd'hui | À ajouter |
|---|---|---|
| Dernière page d'un livre | oui : `progress`, `PUT /api/moi/progression`, un numéro de page seulement | garder cette route pour le site |
| Position exacte, par appareil | non | table `positions` : une ligne par lecteur, livre et appareil |
| Ne pas écraser une lecture plus récente | non : le dernier envoi gagne, même s'il est ancien | comparer l'heure de lecture ; répondre avec les positions connues |
| Nombre de mots de chaque page | non | l'ajouter à la fiche du livre |
| Bibliothèque | oui : `follows` | rien |
| Suivre un auteur | oui : `abonnements` | rien |
| Favori | non | table privée |
| J'aime un livre | non, pour les écrits seulement | table et compteur |
| Terminé le | non | une date dans `progress` |
| Note et avis, signalement | oui | rien |
| Télécharger | oui, page par page | par chapitre, taille connue avant, corrections ensuite |

Les nouvelles tables suivent la même protection que `progress` : chacun ne voit que ses lignes. Elles s'effacent avec le livre et avec le compte. Une position envoyée par le site n'a qu'une page : elle vaut pour le début de cette page.

**Rien n'est modifié sur le serveur avant une sauvegarde de la base relue et restaurée.**

## 9. Hors connexion

- Un livre ouvert garde déjà le chapitre en cours et le suivant. « Télécharger » garde tout ce qui est lisible, chiffré.
- Sans réseau, on ouvre, on lit, on change les réglages, on garde une phrase, on quitte et on reprend. Tout part au retour du réseau.
- Un livre non téléchargé le dit simplement : « Pas de réseau. Ce livre n'est pas encore sur ce téléphone. », avec « Réessayer » et « Mes livres téléchargés ». Jamais de page vide. Les autres cas : [ORGANISATION.md](ORGANISATION.md), partie 12.
- « Télécharger en Wi-Fi seulement » se règle dans Mon profil.
- Les droits sont redemandés dès que le réseau revient. Tout s'efface à la déconnexion.

## 10. Ce qui a été essayé, et ce qui reste à essayer

La maquette est jouée par un programme, au doigt, dans un vrai moteur de navigateur, à 360 × 820. Au 30/12/2026 : **550 essais au doigt, en 34 histoires, 14 essais des règles et 5 à la souris, tous réussis.** Pour les relancer, avec Edge et Internet (les caractères en viennent) : `node essai.mjs`, `node regles.mjs` et `node souris.mjs` dans `maquettes/neo/source`. Pour aller plus vite, jouer les histoires en trois vagues de trois groupes : `LAMR`, `12NK`, `VGDH`, puis `QWPU`, `EOSX3Z`, `BIJTCFY4`, puis `5`, `6`, `78`. Jamais plus de trois à la fois : l'ordinateur ralentit, et des essais échouent à tort.

Une maquette prouve le dessin, les gestes et les règles. **Elle ne prouve pas l'application** : chaque ligne se refait sur le Redmi.

| À vérifier (liste du propriétaire) | Maquette | Dans l'application |
|---|---|---|
| Ouvrir un livre | oui | sans image perdue pendant la transition |
| Commencer à lire | oui | première page en moins de 500 ms |
| Sauvegarde automatique | oui, fermeture brutale comprise | tuer l'application, appel entrant, batterie vide |
| Sortie et retour | oui | geste retour, notification, autre application |
| Reprise exacte | oui, au même mot | livre de 300 pages, texte corrigé entre-temps, après une mise à jour |
| Progression | oui | livre qui grandit |
| Mes lectures | oui | avec 200 livres |
| Acheter un livre | le panneau seulement ; rien n'est payé | sur le site, puis retour dans l'application |
| Deux appareils | les règles seulement, avec deux positions simulées | deux vrais téléphones, un sans réseau, une horloge fausse |
| Hors connexion | avec une coupure imitée : ouvrir, garder, publier plus tard, réessayer | mode avion du début à la fin |
| Cinq onglets, chacun à sa place | oui, recherche ouverte comprise | avec le lecteur d'écran d'Android |
| L'Accueil court, et tous ses chemins | oui | avec de grands caractères |
| Neuf tailles de téléphone, de 320 × 568 à 430 × 932 | oui | sur de vrais appareils, iPhone compris |
| Inspiration : défiler sans fin, aimer, garder, partager, signaler, bloquer | oui, avec des textes d'exemple | avec 500 textes et un réseau lent |
| Écrire un texte court, le garder pour soi ou le publier | oui | avec un vrai compte, et une seconde personne qui le lit |
| Écrire, publier, corriger et retirer un livre | oui | la même chose, avec le serveur |
| Un texte refusé, ou lu par une personne avant de paraître | oui, avec quelques règles imitées | avec le vrai serveur : 400, 409, puis la notification |
| Un texte privé reste privé | oui : absent d'Inspiration, de la recherche et de la page publique | vérifié aussi côté serveur, avec un second compte |
| D'un seul trait : introduction, compte, écrire, publier, chercher, ouvrir | oui, histoire 7 | la même chose, avec un vrai compte et un second téléphone |
| Un lien reçu : texte, livre, auteur, verset, ou disparu | oui | ouvert depuis WhatsApp, application fermée puis ouverte |
| La Bible : chercher, lire, garder un verset | oui, le texte entier | sans réseau, ouverte en moins de 500 ms |
| Partager une image ou un texte | l'image oui ; l'envoi est simulé | par la fenêtre de partage d'Android |

Depuis le 30/12, plus aucun bouton de la maquette ne reste sans effet ; « Nous écrire » dit seulement qu'il attend l'adresse de contact. Deux gestes n'y sont pas : pincer, et agrandir une phrase avec ses poignées.

Une fonction n'est terminée que quand sa case de droite est faite. Règle du projet : tout nouveau garde-fou doit être vu échouer quand on retire son code. Ne jamais affaiblir un essai.

## 11. L'ordre proposé, et les questions pour plus tard

L'accueil arrive avec le socle et l'entrée ([ESPACE-AUTEUR.md](ESPACE-AUTEUR.md), partie 9, étape 1). Ensuite, un écran à la fois, avec un livre d'exemple gardé dans l'application :

1. Page du livre.
2. Lecteur : défilement continu, réglages, position gardée sur le téléphone.
3. Mode Pages, mode Auto, phrase choisie, recherche.
4. Mes lectures et téléchargement.
5. Serveur, après la sauvegarde de la base : positions, favoris, j'aime, deux appareils.

| Question au propriétaire, une à la fois | Quand | Proposition |
|---|---|---|
| Quelle police « Lisible » ? | avant l'étape 2 | Atkinson Hyperlegible, libre, faite pour les vues fatiguées ; téléchargement à demander. La maquette montre Verdana à la place |
| Que voit-on à la fin des pages gratuites ? | avant l'étape 5 | selon sa décision sur la vente, déjà dans le journal |

## 12. Plus tard : la lecture mise en scène

Demandé le 29/12/2026 : « une représentation visuelle du passage ou du chapitre en cours de lecture, comme une séquence de film ». Le propriétaire la place dans la dernière phase, quand les bases sont approuvées. Rien n'est conçu. À régler avant de dessiner : qui fait les images (l'auteur, ou SŌZŌ avec son accord), ce qu'elles coûtent, leur poids sur un téléphone modeste, et le droit de lire sans elles.

Le reste de ce qu'il demande au lecteur est déjà prévu ici : reprise exacte, sauvegarde seule, chapitres, taille, page sombre, marque-pages, passages gardés, téléchargement.

## 13. La Bible

Déjà sur le site ; dessinée et jouable depuis le 30/12/2026. Planche : [La Bible, écrire](maquettes/neo-6-boutons.webp).

Images : [les livres](maquettes/neo/bible.webp), [chercher un mot](maquettes/neo/bible-chercher.webp), [les chapitres](maquettes/neo/bible-chapitres.webp), [un chapitre](maquettes/neo/bible-chapitre.webp), [des versets touchés](maquettes/neo/bible-verset.webp).

- **Le chemin :** la recherche, puis « La Bible ». Écrire « Ps 23 » dans la recherche mène aussi au passage. Un verset gardé dans Notes le rouvre.
- **Un seul champ :** une référence (« Jean 3.16 », « 1 Co 13:4-7 », les mêmes façons d'écrire que sur le site) ou des mots. Les mots se cherchent dans toute la Bible, sans se soucier des accents ; 40 versets montrés, le nombre total dit.
- **Nouveau et Ancien Testament,** les livres en grandes lettres, puis leurs chapitres. « Reprendre » ramène au dernier chapitre lu.
- **Un chapitre** prend la page, la couleur, la police et la taille choisies dans le lecteur. Au bas : le chapitre suivant, d'un livre à l'autre.
- **Toucher un ou plusieurs versets :** Garder (dans Notes), Écrire (un texte court qui part du verset), Partager (en affiche ou en texte), Copier. La référence suit toujours : « Jean 3.16-17 ».
- **Le texte :** Louis Segond 1910, domaine public, le même que sur le site, copié par un programme (`extraits.mjs`) et comparé à chaque fois. Une seule retouche : le fichier du site a une espace en trop devant une virgule ou un point dans 579 versets ; elle est ôtée.
- **Dans l'application :** le texte entier est dans l'application, 1,3 Mo une fois serré. Rien à télécharger, tout marche sans réseau.
