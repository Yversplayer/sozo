# Le style de l'application

> **Approuvé par le propriétaire le 29/12/2026**, sur les images : « déjà très satisfaisante visuellement ». Les couleurs, les composants et les animations se gardent. Seule la place des fonctions change : [ORGANISATION.md](ORGANISATION.md). Ce texte remplace l'apparence décrite dans [FLUTTER-ETAPE-2.md](FLUTTER-ETAPE-2.md).

Ses messages, dans l'ordre :

1. **28/12** : un style néo-brutaliste doux, sur fond crème, avec des blocs de couleur et de grandes images. C'est celui qu'il préfère.
2. **29/12, matin** : sa palette de violets et de noirs. Le bordeaux disparaît.
3. **29/12, après avoir vu une version blanche** : « beaucoup trop blanches […] beaucoup d'écrits ». Revenir au premier style, garder les notes de violet, le noir et toutes les fonctions ajoutées.
4. **29/12, sur les écrans de ce style** : le travail « correspond globalement à la direction artistique recherchée ». Ne pas recommencer ; ranger les fonctions dans cinq menus.

Ses textes de ce jour-là citent encore « rouge, noir et blanc » et des « fonds blancs ». Le violet et la crème restent : il les a choisis, et le dernier texte demande de garder l'apparence. Seul l'écran de bienvenue au retour est blanc ([ENTREE.md](ENTREE.md), partie 8).

Ce style vaut pour toute l'application, et pour elle seule : **le site ne change pas**. Où se trouve chaque fonction : [ORGANISATION.md](ORGANISATION.md). Les écrans : [ENTREE.md](ENTREE.md), [LECTURE.md](LECTURE.md) et [ESPACE-AUTEUR.md](ESPACE-AUTEUR.md).

Le dépôt est public : aucune image d'un tiers ici. Les références du propriétaire ont donné l'esprit, jamais une copie. Noms, titres, textes et chiffres des images sont inventés.

| À regarder | Contenu |
|---|---|
| [Film complet](maquettes/neo-film.mp4) | tout le parcours, à la vraie vitesse |
| [L'entrée](maquettes/neo-entree.gif) · [Le parcours](maquettes/neo-parcours.gif) | les mêmes moments, en images animées |
| [Entrer](maquettes/neo-1-entrer.webp) · [Lire](maquettes/neo-2-lire.webp) · [Retrouver](maquettes/neo-3-retrouver.webp) · [Écrire](maquettes/neo-4-ecrire.webp) | les écrans principaux |
| [Règles](maquettes/neo-5-regles.webp) | couleurs, caractères, boutons, onglets |
| [Le logo](logo/presentation.webp) · [Sur un téléphone](logo/telephone.webp) | l'icône de l'application, partie 11 |

Chaque écran seul est dans [maquettes/neo](maquettes/neo/), à 720 × 1640, la taille du Redmi 14C. **La maquette qui marche** est dans [maquettes/neo/source](maquettes/neo/source/) : ouvrir `essayer.html` dans Edge ou Chrome.

## 1. Les six règles qui décident

1. **La crème est le fond, la couleur est un bloc.** Chaque écran commence par une grande forme de couleur, ou une grande photo, arrondie en bas. Le reste se pose sur la crème.
2. **Une couleur, un lieu.** Lilas : écrire. Tilleul : chercher, et la parole. Violet : lire, et continuer. Noir : garder. Or : reprendre et finir. On sait où l'on est sans lire.
3. **Un titre géant par écran**, avec une petite photo ou la plume glissée entre les mots.
4. **Peu de mots.** Un bouton fait un à trois mots. Une seule phrase d'aide par écran, au plus. Si l'écran se comprend sans elle, elle n'entre pas.
5. **Un contour noir veut dire « ça se touche ».** Aucune ombre portée.
6. **Le violet mène.** Bouton principal, progression, plume, onglet ouvert. Un seul bouton violet par écran.

## 2. Les couleurs

| Nom | Valeur | Rôle |
|---|---|---|
| papier | `#F3EEE5` | fond de tous les écrans |
| blanc | `#FCFAF5` | cartes, champs, boutons ronds. Jamais un fond d'écran |
| page | `#FBF8F1` | page de lecture et d'écriture |
| sable | `#E3D9CA` | brouillon, fond de l'aperçu |
| encre, noir | `#181010` | textes, contours, barre des onglets, Notes |
| brun | `#271211` | page « Brun » du lecteur |
| gris | `#665C54` | textes secondaires |
| violet | `#900F95` | bouton principal, progression, plume, Mes lectures, fin d'un livre |
| orchidée | `#BF70D7` | le violet quand le fond est noir |
| prune | `#390B3E` | voile sur une couverture, ombre du livre violet |
| lilas | `#CDB5EA` | écrire, élément choisi dans une liste |
| tilleul | `#D5E37F` | chercher, verset, « En cours » |
| or | `#EBB93F` | reprendre, valider, « Terminée » |

Sur le violet et la photo, un bouton rond est translucide : `rgba(255,255,255,.14)`, contour blanc à 75 %. Derrière un panneau : `rgba(24,16,16,.5)`. Phrase choisie : orchidée à 36 %. La palette du propriétaire contient aussi `#191213`, trop proche du noir pour avoir un rôle à part. Le bleu n'existe qu'à l'entrée, dans la vague.

**Contrastes calculés** (minimum : 4,5 pour un texte, 3 pour un dessin ou un titre géant)

| Couple | Valeur | | Couple | Valeur |
|---|---|---|---|---|
| encre sur papier | 16,2 | | blanc sur violet | 7,8 |
| encre sur lilas | 10,2 | | violet sur papier | 6,8 |
| encre sur tilleul | 13,5 | | gris sur papier | 5,6 |
| encre sur or | 10,3 | | orchidée sur noir | 5,8 |

Dessins seulement, jamais un texte : violet sur lilas (4,2, la plume), or sur violet (4,3, étoiles et progression). Interdits : violet sur noir (2,4), orchidée sur papier (2,8).

Les contrastes ont aussi été **mesurés sur les images**, photos et verre compris : aucun texte sous 4,5, aucun titre géant sous 3.

**Les quatre pages du lecteur.** L'éditeur utilise la première le jour, la dernière la nuit.

| Page | Fond | Texte | Secondaire | Lignes | Progression |
|---|---|---|---|---|---|
| Papier (départ) | `#FBF8F1` | `#181010` | `#665C54` | `#DDD3C4` | violet |
| Blanc | `#FFFFFF` | `#181010` | `#665C54` | `#E4DDE6` | violet |
| Brun | `#271211` | `#EADFE0` | `#B7A3A5` | `#4A302F` | orchidée |
| Noir | `#181010` | `#EDE5DA` | `#A89C8F` | `#3B302C` | orchidée |

## 3. Les caractères

| Police | Usage | Réglage |
|---|---|---|
| Archivo | titres géants, chiffres | largeur 62, graisse 900, capitales, interligne 0,87, resserré de 1,4 %, mots espacés de 0,07 |
| Archivo | grands boutons | largeur 72, graisse 900, capitales |
| Archivo | tout le reste de l'interface | largeur 100, graisses 500 à 760 |
| Literata | titres d'œuvres, texte lu ou écrit, versets | 600 pour un titre, 400 pour le texte |

Titres géants : 176 (FIN), 150 (numéro de chapitre), 86 (bienvenue), 79 (têtes d'écran), 62, 60, 58, 47, 45, 42, 34, 27. Literata : 28, 23, 21, 19, 18,5 (texte), 17. Archivo : 21 et 23 (grands boutons), 16, 15, 14,5, 14, 13,5, 13, 12,5, 11,5, 11. **Rien sous 11.**

Les deux polices sont variables : fixer `wdth` et `wght` avec `FontVariation`, et vérifier par une image. Elles sont fournies avec l'application, jamais demandées au réseau ni au téléphone.

**Règles des titres géants** (`TitreGeant`)

1. La taille suit la largeur : `valeur × largeur / 360`, au plus 1,15 fois la valeur. La plus longue ligne tient toujours ; sinon le titre rétrécit. Il ne se coupe jamais au milieu d'un mot.
2. L'espace entre les lignes est le même du début à la fin du titre. Un accent, un Q ou un Ç agrandit tous les espaces, pas un seul.
3. Le lecteur d'écran lit le titre en minuscules normales, pas lettre par lettre.
4. La taille de texte d'Android agrandit les titres géants de 15 % au plus, et tous les autres textes jusqu'à 200 %.

## 4. Les formes

- Marges de page 16. Espaces : 4, 7, 9, 12, 14, 16, 20, 26.
- Arrondis : tête d'écran, photo de l'accueil et panneau 32 ; bloc 26 ; tuile et carte 20 à 22 ; bande de chiffres 18 ; couverture 9 ; barre des onglets 25 ; verre de l'entrée 34 ; pilule pour les boutons.
- Contour : 1,5, encre. Aucune ligne grise entre deux cartes : le contour suffit.
- Zone à toucher : 44 au moins, 48 quand la place le permet, même si le dessin est plus petit.
- Un texte posé sur une photo reçoit toujours un voile sombre de son côté.
- **Rien ne passe sous l'heure.** Dès qu'on défile, une bande de 52 prend la couleur de l'écran derrière la barre d'état.

**Les boutons, du plus fort au plus discret :** grand bouton violet (54, ou 60 en bas d'écran) · grand bouton lilas ou or · bouton simple à contour (48) · rond (46) · texte souligné. Bascule 46, pastilles 44, interrupteur 50 × 30.

## 5. Les signatures

1. **La plume violette.** Totalement violette, partout : au centre des onglets, dans les titres, à l'entrée. Deux violets au plus dans son dessin. Deux exceptions : la plume de verre du logo (partie 11) et la petite plume dorée du statut Plume d'or.
2. **Le mot SŌZŌ debout**, en blanc sur la photo de l'accueil. Ses deux barres sont en orchidée. Une lumière violette part du Z et descend jusqu'au livre ouvert.
3. **Le trait du Ō.** La même ligne de 7 pour toutes les progressions : lecture, objectif, page de l'aperçu. Au bas d'une petite couverture, elle fait comme sur une vidéo.
4. **La lumière de l'onglet.** Voir partie 7. Le propriétaire y tient.
5. **La vague et la croix**, à l'entrée seulement : [ENTREE.md](ENTREE.md).

## 6. L'accueil

> Il va se raccourcir : [ORGANISATION.md](ORGANISATION.md), partie 3. Ce qui suit décrit les images actuelles ; la photo, la barre noire et le bloc « Reprendre » restent.

Une photo de 494 de haut, presque noire, avec un livre violet : le livre « à la une », son titre géant, le cœur et la grande flèche. Elle glisse un peu moins vite que le reste. En descendant, elle laisse place à une barre noire de 92 avec le mot SŌZŌ et la cloche, à partir de 402 de défilement.

Ordre : à la une, **Reprendre** (s'il y a une lecture : bloc violet, couverture entière, flèche or), Nouveautés, Livres · Écrits · La Bible, le verset du jour (bloc tilleul), Pour vous. À la première visite, « Reprendre » n'existe pas : pas de bloc vide.

Trois choses ont maintenant leur place ailleurs : les catégories dans Rechercher, l'invitation « Et vous, qu'avez-vous sur le cœur ? » dans Inspiration, les téléchargements dans Notes.

## 7. Les cinq onglets

Accueil · Inspiration · **Plume** · Notes · Mon profil, toujours dans cet ordre. Les images montrent encore les anciens noms : Découvrir, Rechercher, Écrire, Notes, Profil.

- Une pastille noire de 66 qui flotte : 12 sur les côtés, 14 en bas, plus la hauteur des boutons d'Android. Arrondi 25.
- **L'onglet ouvert reçoit une lumière violette** : un trait orchidée de 28 × 5 collé en haut, et un faisceau qui s'éteint vers le bas. Elle glisse d'un onglet à l'autre en 420 ms, avec un très léger dépassement.
- Plume, au centre : disque lilas de 58 qui dépasse, avec la plume violette. Quand on y est, il devient blanc avec un anneau orchidée, et la lumière s'éteint.
- Chaque onglet garde sa place. Toucher l'onglet déjà ouvert remonte en haut.
- La barre se retire à l'entrée, dans la page du livre, le lecteur, Nouvelle œuvre, l'éditeur et l'aperçu.

**Mes lectures** quitte Profil pour **Notes**. Depuis l'accueil, on y arrive toujours en un toucher : « Voir tout ».

## 8. Les mouvements

| Moment | Durée | Ce qui se passe |
|---|---|---|
| Ouvrir un livre | 460 ms | la couverture touchée grandit jusqu'à remplir l'écran |
| Revenir | 200 puis 400 ms | le texte s'efface, la couverture retourne à sa place |
| Descendre dans la page du livre | suit le doigt | flou de 0 à 16, voile prune, agrandissement de 9 % |
| Texte qui apparaît | 500 ms | opacité, et 14 vers le haut |
| Ouvrir le lecteur | 260 puis 520 ms | la page arrive, puis le texte se pose |
| Quitter le lecteur | 260 ms | la page s'efface en descendant de 18, la progression avance sur la carte |
| Panneau | 340 ms | glisse depuis le bas |
| Changer d'onglet | 420 ms | la lumière glisse ; l'icône s'abaisse de 1 et grandit de 6 % |
| Favori | 420 ms | le cœur bat une fois |
| Boutons du lecteur | 220 ms | apparaissent ou s'effacent |
| Toucher un bouton | 140 ms | léger enfoncement (0,96), sans onde de couleur |

Courbe : `Cubic(.2, .7, .2, 1)` partout ; `Cubic(.3, .6, .1, 1)` pour la couverture ; `Cubic(.34, 1.32, .5, 1)` pour la lumière des onglets. Rien ne bouge pendant qu'on lit ou qu'on écrit. Une petite vibration quand une phrase se colore, quand on prend un chapitre pour le déplacer et quand l'objectif du jour est atteint ; nulle part ailleurs. Mouvement réduit d'Android et d'iOS : tout apparaît sans glisser.

**Vitesse.** Jamais de `BackdropFilter` ni de flou calculé en direct sur tout l'écran : trop lourd pour le Redmi. Une image déjà floue, préparée une fois, passe de l'une à l'autre par transparence.

## 9. Les éléments à écrire une seule fois

Tout est dans `lib/noyau/style/`, sous forme de `ThemeExtension`. Aucun écran n'écrit une couleur, une taille ou un arrondi en dur, et un test le vérifie.

`TitreGeant`, `TeteCouleur`, `GrandBouton`, `BoutonSimple`, `BoutonRond`, `Bascule`, `Pastilles`, `BandeDeChiffres`, `Carte`, `Lignes`, `Interrupteur`, `BarreOnglets`, `BandeHeure`, `Trait`, `Couverture`, `BlocReprise`, `RangeeLivres`, `GrilleLivres`, `Panneau`, `Choix`, `Curseur`, `Statut`, `Message`, `Plume`, `SignatureSozo`, `Verre`, `Vague`.

Icônes : tracés de l'application, dans `maquettes/neo/source/base.js`. Traits de 1,6 à 3, bouts ronds. Aucun paquet d'icônes. Chaque icône seule a un nom lu à voix haute.

**Couvertures.** Dessinée par SŌZŌ, une couverture se recompose à toutes les proportions, de 58 de large à l'écran entier. Envoyée par l'auteur, elle est toujours montrée entière : à l'écran entier, elle se pose sur son propre agrandissement flou. Jamais recadrée.

## 10. Les contrôles

- Contraste d'au moins 4,5 pour tout texte, sur toutes les pages du lecteur et sur les deux verres de l'entrée.
- Barres du système : dessiner jusqu'aux bords, et placer les éléments d'après la hauteur réelle (`MediaQuery.viewPaddingOf`). Sur le Redmi, 47 en bas et environ 40 en haut. Les images ne montrent pas les trois boutons d'Android.
- Images de référence à 360 × 820, 320 × 640 et 412 × 915, avec une barre de 0, 24 et 47, et le texte d'Android à 100, 130 et 200 %. Aucun débordement, aucun mot coupé.
- Titres pièges : « L'ÉDITEUR », « QUELQU'UN », « ÇA IRA », un titre de 120 caractères, un seul mot très long, un titre vide.
- **Aucun bouton muet** : un essai les touche tous, un par un. Dans l'application, un bouton dont la fonction n'est pas faite n'apparaît pas.

Les photos viennent du site et sont libres (voir `CREDITS.md`). Celle de l'accueil est une photo libre dont on a recoloré le livre et assombri le fond ; le visage n'est pas retouché. Les deux images de l'entrée ont été dessinées pour SŌZŌ. Les photos font 960 de large au plus : pour une couverture en plein écran, prévoir de plus grands fichiers avant la sortie, avec l'accord du propriétaire.

## 11. Le logo

**Choisi par le propriétaire le 29/12/2026.** Un carré entièrement noir, un ovale et une vague violets, une plume de verre blanc. Fichiers, couleurs et règles : [logo/LISEZ-MOI.md](logo/LISEZ-MOI.md).

- **Où il paraît :** l'icône du téléphone, l'écran de démarrage, la première ouverture, les notifications (version d'une couleur), les boutiques.
- **La plume de verre n'appartient qu'au logo.** Dans les écrans, la plume reste totalement violette (partie 5).
- **Une taille, un réglage :** chaque taille a son propre fichier. Le contour épaissit et la plume s'éclaire quand l'icône rapetisse. Ne jamais réduire la grande image.
- Le violet y est un peu plus clair que celui des écrans (de `#AD1FB5` à `#9C13A2`), pour rester visible sur le noir.
