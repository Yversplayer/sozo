# La lecture : page du livre, lecteur, Mes lectures, reprise

> **Apparence approuvée par le propriétaire le 29/12/2026.** Depuis, « Mes lectures » a changé de menu : elle passe de Profil à **Notes** ([ORGANISATION.md](ORGANISATION.md), partie 6). Les images montrent encore l'ancienne place. La page du livre et le lecteur ne changent pas.

Les couleurs, les caractères et les mouvements sont dans [STYLE.md](STYLE.md). Ce qui se passe avant l'accueil : [ENTREE.md](ENTREE.md). Plan général : [AUDIT-FLUTTER.md](AUDIT-FLUTTER.md), partie 7. État du travail : [JOURNAL-FLUTTER.md](JOURNAL-FLUTTER.md).

Le dépôt est public : aucun secret, aucune faille ici. Le recueil personnel « Sōzō » n'est jamais cité. Le livre des images, « Ce que garde la mer », est inventé, comme son auteur, ses chiffres et ses avis.

## 1. Ce que le propriétaire a demandé

- **Page du livre** : la couverture d'abord, seule et presque en plein écran. En glissant, elle devient le fond et le livre se raconte. « Une expérience éditoriale, pas une fiche produit. »
- **Lecteur** : deux petits boutons, « une interface presque invisible ». Surtout pas un lecteur PDF.
- **Mes lectures** : en cours, bibliothèque, favoris, terminés, avec une ligne de progression comme sur une vidéo.
- **Reprise** : retrouver l'endroit exact, toujours, sur tous ses appareils, même après une coupure.
- **Vérifier pour de vrai** : « Ne considère pas une fonctionnalité comme terminée simplement parce que son bouton apparaît à l'écran. »
- **Peu de mots, et pas trop de blanc** : son dernier message. La page de lecture est donc crème au départ ; le blanc reste un choix.

## 2. Les images et la maquette

| Planche | Écrans seuls |
|---|---|
| [Lire](maquettes/neo-2-lire.webp) : accueil et page du livre | [accueil](maquettes/neo/accueil.webp), [en descendant](maquettes/neo/accueil-en-descendant.webp), [tout en bas](maquettes/neo/accueil-bas.webp), [première fois](maquettes/neo/accueil-premiere-fois.webp) · [couverture](maquettes/neo/livre-couverture.webp), [transition](maquettes/neo/livre-transition.webp), [présentation](maquettes/neo/livre-presentation.webp), [actions](maquettes/neo/livre-actions.webp), [suite](maquettes/neo/livre-suite.webp) |
| la même : lecteur | [ouverture](maquettes/neo/lecteur-ouverture.webp), [en lisant](maquettes/neo/lecteur-en-lisant.webp), [le livre](maquettes/neo/lecteur-livre.webp), [sommaire](maquettes/neo/lecteur-sommaire.webp), [réglages](maquettes/neo/lecteur-reglages.webp), [chercher](maquettes/neo/lecteur-chercher.webp), [pages](maquettes/neo/lecteur-pages.webp), [automatique](maquettes/neo/lecteur-auto.webp), [page noire](maquettes/neo/lecteur-noir.webp), [phrase choisie](maquettes/neo/lecteur-phrase.webp) |
| [Retrouver](maquettes/neo-3-retrouver.webp) | [en cours](maquettes/neo/lectures-en-cours.webp), [bibliothèque](maquettes/neo/lectures-bibliotheque.webp), [favoris](maquettes/neo/lectures-favoris.webp), [terminés](maquettes/neo/lectures-terminees.webp), [première fois](maquettes/neo/lectures-premiere-fois.webp), [mon compte](maquettes/neo/mon-compte.webp) · [reprise](maquettes/neo/lecteur-reprise.webp), [autre téléphone](maquettes/neo/lecteur-autre-telephone.webp), [fin](maquettes/neo/lecteur-fin.webp), [à suivre](maquettes/neo/lecteur-a-suivre.webp) · [notes](maquettes/neo/notes.webp), [rechercher](maquettes/neo/rechercher.webp), [résultats](maquettes/neo/rechercher-resultats.webp) |

**La maquette marche pour de vrai** : [neo/source](maquettes/neo/source/). Ouvrir `essayer.html` dans Edge ou Chrome, au doigt ou à la souris. Elle commence à la connexion, comme une première fois, puis garde la position, les réglages et les choix. Un seul livre s'ouvre : « Ce que garde la mer ». Les polices viennent de Google Fonts, donc d'Internet. Le [film](maquettes/neo-film.mp4) et l'[animation](maquettes/neo-parcours.gif) montrent les transitions.

Un état précis s'ouvre par l'adresse, à 360 × 820 : `proto.html#neuf&v=lecteur&ch=3&b=8`. Valeurs de `v` : `entree`, `accueil`, `livre`, `lecteur`, `profil`, `ecrire`, `nouvelle`, `editeur`, `apercu`, `notes`, `rechercher`. `neuf` efface la mémoire, `ex` pose une lecture à 30 %, `vide` montre la première fois, `s=` fait défiler.

## 3. Le parcours

```
Entrée ── Accueil ── « Reprendre » ───────────────────┐
            │                                         │
            ├─ une couverture ── Page du livre ── « Lire » ── Lecteur (plein écran)
            │                    « Continuer · 30 % »   ├─ i ── panneau : Livre · Sommaire · Réglages
            └─ « Voir tout » ─┐                         ├─ appui long ── Garder · Noter · Partager · Copier
                              │                         └─ dernière page ── Fin
Notes ──┬─ Mes lectures : En cours · Bibliothèque · Favoris · Terminés
        └─ Passages ── Lecteur, à cette phrase
```

- **Deux touchers au plus entre l'ouverture de l'application et la phrase où l'on s'était arrêté.**
- Quitter le lecteur ramène là d'où l'on vient, au même endroit : page du livre, accueil, Mes lectures ou Notes.
- Dans une carte de reprise, la couverture ouvre la page du livre ; tout le reste ouvre le texte.
- Si Android a fermé l'application pendant la lecture, elle rouvre le livre directement quand moins de 30 minutes ont passé. Après, elle rouvre l'accueil, avec le bloc « Reprendre » sous la photo.

| Adresse | Écran |
|---|---|
| `/livre/:slug` | Page du livre |
| `/livre/:slug/lire` | Lecteur. La position vient du téléphone, pas de l'adresse |
| `/livre/:slug/lire?page=n` | Lecteur, à une page précise (commentaire, marque-page, notification) |
| `/notes/lectures` | Mes lectures |

**Bouton retour d'Android, dans cet ordre :** il lâche la phrase choisie, ferme le panneau, puis quitte le lecteur. Jamais de question : la place est déjà gardée.

## 4. La page du livre

**La première vue** : la couverture, la flèche de retour, le cœur, et un petit chevron qui bouge doucement. Rien d'autre.

**En glissant**, la couverture devient floue sous un voile prune et le livre se raconte, dans cet ordre :

1. le titre en géant, l'auteur, « Récit · 300 pages · ★ 4,7 » ;
2. la feuille crème, arrondie de 32 : la description, sans titre au-dessus ;
3. trois actions à contour : Bibliothèque, Télécharger, J'aime ;
4. l'auteur, sur un bloc lilas, avec « S'abonner » ;
5. une bande de quatre chiffres : pages, chapitres, heures de lecture, note ;
6. les quatre premiers chapitres, et « Tout voir » ;
7. un avis, sur un bloc tilleul, puis Donner mon avis, Partager ce livre, Signaler ce livre.

La note n'apparaît que s'il y a des avis. Passé 990 de défilement, le haut devient une barre crème avec le titre.

**Le bouton violet** (60 de haut) arrive par le bas dès 260 de défilement et ne quitte plus l'écran : « Lire le livre », puis « Continuer · 30 % », puis « Relire ».

| Action | Allumée | Ce qu'elle fait |
|---|---|---|
| Favori, le cœur en haut | cœur violet plein | privé, se retrouve dans Favoris |
| Bibliothèque | fond lilas | c'est le « suivre » d'aujourd'hui : le livre est rangé, et ses nouvelles pages sont annoncées |
| Télécharger | fond tilleul | taille affichée avant, puis « 64 % », puis « Hors connexion » |
| J'aime | fond violet | compté par SŌZŌ, mais le nombre n'est jamais affiché ; le livre se retrouve aussi dans Favoris |
| S'abonner | « Vous suivez » | suit l'auteur |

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
| Appui long | la phrase entière se colore ; quatre gestes : Garder, Noter, Partager, Copier. Des poignées l'agrandissent. Le doigt qui les ouvre ne les referme jamais en se levant, même après un long moment |
| Mode Pages : glisser, ou toucher un bord | une page, une seule. Un geste de moins de 44 revient en place |
| Mode Auto : toucher | la pastille revient (−, vitesse, +, pause) ; elle s'endort au bout de 3 secondes |
| Pincer | change la taille du texte |
| Glisser le point du trait, en bas | avance dans le livre |

**Revenir après un saut.** Un chapitre du sommaire, un résultat de recherche, un passage touché dans Notes, le point du trait : si le saut dépasse 250 mots, une pastille noire « ↩ Page 90 » propose le retour pendant 12 secondes. On ne perd jamais sa place par curiosité.

**Garder et Noter.** « Garder » range la phrase dans Notes. « Noter » ouvre un petit panneau avec la phrase et un champ ; la note de la personne se retrouve sous la phrase, dans Notes. Toucher un passage dans Notes rouvre le livre à cette phrase, marquée de violet. « Copier » et « Garder » le disent d'un mot, sans fenêtre.

### Le panneau du « i »

Trois parties, sans quitter la page, qui reste visible au-dessus.

- **Livre** : couverture, titre, auteur, genre, date, description. Puis Marquer, Chercher, Écouter.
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

Titres de chapitre (numéro géant violet, titre géant), sous-titres, paragraphes avec retrait, dialogues, citations avec leur source, images bord à bord avec légende, séparations, vers. Les quatre premiers mots d'un chapitre sont en petites capitales. En mode Pages, une image, une citation ou un sous-titre n'est jamais coupé entre deux pages. Un chapitre se termine par une ligne fine et ses commentaires.

**La fin.** Un bloc violet : « FIN » en géant, « Rangé dans vos lectures terminées. », cinq étoiles d'or pour donner sa note, et « Mes lectures ». Le livre passe tout seul d'En cours à Terminés, et le bas de page dit « Terminé · 300 sur 300 ». Pour un livre qui paraît encore : « À SUIVRE », la date si elle est connue, « Me prévenir » (qui l'ajoute à sa bibliothèque) et « Revenir à mes lectures ».

### Ce qui ne change pas

Marque-pages, passages et notes, recherche dans le livre, écoute, commentaires en fin de chapitre, partage en image, pages payantes et programmées, filigrane au nom du lecteur et copie limitée à 300 signes sur une page achetée. Le serveur décide toujours de ce qui peut se lire.

### Composants

- `CustomScrollView` avec une clé `center` sur le chapitre ouvert : on ajoute des chapitres avant et après sans que la page saute. Un `SliverList` par chapitre, un élément par paragraphe.
- Le mot sous les yeux : `RenderParagraph.getPositionForOffset`. La place d'un mot : `getBoxesForSelection`.
- Mode Pages : coupures calculées avec `TextPainter`, un chapitre à la fois, par petits morceaux entre deux images ; `PageView.builder`.
- Mode Auto : `Ticker`, arrêté dès qu'un doigt, un panneau ou l'arrière-plan intervient.
- `SelectionArea` ne suffit pas (une phrase d'un coup, menu de SŌZŌ, limite de copie) : sélection faite par SŌZŌ sur le paragraphe touché.

**Vitesse exigée sur le Redmi :** première page en moins de 500 ms ; 95 % des images à temps en faisant défiler un livre de 150 000 mots ; mémoire stable après une heure de mode Auto. Quand rien ne bouge, rien ne se redessine.

## 6. Mes lectures

Dans Notes. Tête violette avec le retour et la loupe, titre géant, puis une bande de quatre chiffres qui sert de filtre. La bascule « Lectures | Mon compte » des images disparaît.

| Filtre | Contenu |
|---|---|
| **En cours** | le dernier livre lu, en grand : couverture, titre, auteur, « 30 % », chapitre, trait, « Continuer ». Les autres en cartes plus petites, avec leur trait et une flèche lilas |
| **Bibliothèque** | les livres ajoutés ou achetés, en grille de trois. Le trait au bas d'une couverture dit où l'on en est. Quatre tris : Récents, De A à Z, À lire (pas encore commencés), Sur ce téléphone (seulement les livres téléchargés) |
| **Favoris** | aimés ou mis en favori |
| **Terminés** | avec leur date |

- Ouvert depuis l'accueil par « Voir tout », ou depuis Notes.
- Un livre entre dans En cours après sa première page lue, pas à la simple ouverture. Appui long pour l'en retirer ; sa position reste gardée.
- Le temps restant n'apparaît qu'une fois la vitesse de lecture vraiment connue (partie 7).
- Rien à montrer : « Votre premier livre se rangera ici. » et « Trouver un livre ».
- Achats, reçus, commentaires et réglages du compte vont dans Mon profil, « Réglages ».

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
| S'abonner à un auteur | oui : `abonnements` | rien |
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
- Un livre non téléchargé le dit simplement : « Ce chapitre n'est pas sur ce téléphone. » Jamais de page vide.
- Les droits sont redemandés dès que le réseau revient. Tout s'efface à la déconnexion.

## 10. Ce qui a été essayé, et ce qui reste à essayer

La maquette est jouée par un programme, au doigt, dans un vrai moteur de navigateur, à 360 × 820. Au 29/12/2026 : **157 essais au doigt, 14 essais des règles et 5 à la souris, tous réussis.** Pour les relancer, avec Edge et Internet (les caractères en viennent) : `node essai.mjs`, `node regles.mjs` et `node souris.mjs` dans `maquettes/neo/source`.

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
| Deux appareils | les règles seulement, avec deux positions simulées | deux vrais téléphones, un sans réseau, une horloge fausse |
| Hors connexion | **non** | mode avion du début à la fin |
| Cinq onglets | oui | avec le lecteur d'écran d'Android |

Dans la maquette, quelques boutons sont dessinés sans être branchés, et le disent quand on les touche : Écouter, Signaler ce livre, la cloche. Trois gestes n'y sont pas : pincer, agrandir une phrase avec ses poignées, glisser le point du trait. « Écrits » et « La Bible » mènent à des écrans qui restent à dessiner.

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
