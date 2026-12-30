# Le style de l'application

> **Approuvé par le propriétaire le 29/12/2026**, sur les images : « déjà très satisfaisante visuellement ». Les couleurs, les composants et les animations se gardent. Les écrans ajoutés depuis suivent les mêmes règles, et attendent son accord. La place des fonctions : [ORGANISATION.md](ORGANISATION.md). Ce texte remplace l'apparence décrite dans [FLUTTER-ETAPE-2.md](FLUTTER-ETAPE-2.md).

Ses messages, dans l'ordre :

1. **28/12** : un style néo-brutaliste doux, sur fond crème, avec des blocs de couleur et de grandes images. C'est celui qu'il préfère.
2. **29/12, matin** : sa palette de violets et de noirs. Le bordeaux disparaît.
3. **29/12, après avoir vu une version blanche** : « beaucoup trop blanches […] beaucoup d'écrits ». Revenir au premier style, garder les notes de violet, le noir et toutes les fonctions ajoutées.
4. **29/12, sur les écrans de ce style** : le travail « correspond globalement à la direction artistique recherchée ». Ne pas recommencer ; ranger les fonctions dans cinq menus.
5. **29/12, au soir** : enrichir sans reconstruire. Inspiration devient un texte par écran, aux mots immenses.

Ses textes de ce jour-là citent encore « rouge, noir et blanc » et des « fonds blancs ». Le violet et la crème restent : il les a choisis, et le dernier texte demande de garder l'apparence. Seul le bonjour, à l'ouverture, est blanc ([ENTREE.md](ENTREE.md), partie 8).

Ce style vaut pour toute l'application, et pour elle seule : **le site ne change pas**. Où se trouve chaque fonction : [ORGANISATION.md](ORGANISATION.md). Les écrans : [ENTREE.md](ENTREE.md), [LECTURE.md](LECTURE.md) et [ESPACE-AUTEUR.md](ESPACE-AUTEUR.md).

Le dépôt est public : aucune image d'un tiers ici. Les références du propriétaire ont donné l'esprit, jamais une copie. Noms, titres, textes et chiffres des images sont inventés.

| À regarder | Contenu |
|---|---|
| [Accueil](maquettes/menu-1-accueil.webp) · [Inspiration](maquettes/menu-2-inspiration.webp) · [Plume, les textes](maquettes/menu-3-plume.webp) · [Plume, les livres](maquettes/neo-4-ecrire.webp) · [Notes](maquettes/menu-4-notes.webp) · [Mon profil](maquettes/menu-5-profil.webp) | les cinq menus |
| [Entrer](maquettes/neo-1-entrer.webp) · [Lire](maquettes/neo-2-lire.webp) · [Les auteurs](maquettes/auteurs.webp) | l'entrée, la lecture, les pages publiques |
| [Le réseau et l'attente](maquettes/etats.webp) · [Petits et grands téléphones](maquettes/telephones.webp) | les moments difficiles, et les tailles |
| [L'entrée](maquettes/neo-entree.gif) | en mouvement, à jour au 30/12 |
| [Le parcours](maquettes/neo-parcours.gif) | en mouvement : Accueil, Inspiration, Notes, Plume, l'éditeur, l'aperçu |
| [Règles](maquettes/neo-5-regles.webp) | couleurs, caractères, boutons, onglets |
| [Le logo](logo/presentation.webp) · [Sur un téléphone](logo/telephone.webp) | l'icône de l'application, partie 11 |

Chaque écran seul est dans [maquettes/neo](maquettes/neo/), 126 images à 720 × 1640, la taille du Redmi 14C. **La maquette qui marche** est dans [maquettes/neo/source](maquettes/neo/source/) : ouvrir `essayer.html` dans Edge ou Chrome.

## 1. Les six règles qui décident

1. **La crème est le fond, la couleur est un bloc.** Chaque écran commence par une grande forme de couleur, ou une grande photo, arrondie en bas. Le reste se pose sur la crème.
2. **Une couleur, un lieu.** Lilas : écrire. Tilleul : chercher, et la parole. Violet : lire, continuer, et soi. Noir : garder. Or : reprendre, finir, prévenir. On sait où l'on est sans lire. Seules les affiches d'Inspiration prennent toutes les couleurs.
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
| violet | `#900F95` | bouton principal, progression, plume, Mon profil, fin d'un livre |
| orchidée | `#BF70D7` | le violet quand le fond est noir |
| prune | `#390B3E` | voile sur une couverture, ombre du livre violet |
| lilas | `#CDB5EA` | écrire, élément choisi dans une liste |
| tilleul | `#D5E37F` | chercher, verset, « En cours » |
| or | `#EBB93F` | reprendre, valider, « Terminée », notifications, un prix |

Sur le violet et la photo, un bouton rond est translucide : `rgba(255,255,255,.14)`, contour blanc à 75 %. Derrière un panneau : `rgba(24,16,16,.5)`. Phrase choisie : orchidée à 36 %. La palette du propriétaire contient aussi `#191213`, trop proche du noir pour avoir un rôle à part. Le bleu n'existe qu'à l'entrée, dans la vague.

**Contrastes calculés** (minimum : 4,5 pour un texte, 3 pour un dessin ou un titre géant)

| Couple | Valeur | | Couple | Valeur |
|---|---|---|---|---|
| encre sur papier | 16,2 | | blanc sur violet | 7,8 |
| encre sur lilas | 10,2 | | violet sur papier | 6,8 |
| encre sur tilleul | 13,5 | | gris sur papier | 5,6 |
| encre sur or | 10,3 | | orchidée sur noir | 5,8 |

Dessins seulement, jamais un texte : violet sur lilas (4,2, la plume), or sur violet (4,3, étoiles et progression). Interdits : violet sur noir (2,4), orchidée sur papier (2,8).

Les contrastes ont aussi été **mesurés sur les images**, photos et verre compris : aucun texte sous 4,5, aucun titre géant sous 3. Seule exception, voulue : sur deux couvertures d'exemple, un détail du dessin passe derrière une lettre (la flamme de « La veilleuse », le vêtement de « Lettres à mon père »).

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
2. Une tête de couleur, ou un bloc qui porte un titre géant, grandit avec lui.
3. L'espace entre les lignes est le même du début à la fin du titre. Un accent, un Q ou un Ç agrandit tous les espaces, pas un seul.
4. Le lecteur d'écran lit le titre en minuscules normales, pas lettre par lettre.
5. La taille de texte d'Android agrandit les titres géants de 15 % au plus, et tous les autres textes jusqu'à 200 %.

**Un signe ne commence jamais une ligne.** Devant `: ; ! ? »`, et après `«`, l'espace est insécable, dans les textes de l'application comme dans ceux que les personnes écrivent. C'est l'affichage qui s'en charge : ce qu'elles ont tapé n'est pas modifié, et la recherche les trouve avec un espace ordinaire.

## 4. Les formes

- Marges de page 16. Espaces : 4, 7, 9, 12, 14, 16, 20, 26.
- Arrondis : tête d'écran, photo de l'accueil et panneau 32 ; bloc 26 ; tuile et carte 20 à 22 ; bande de chiffres 18 ; couverture 9 ; barre des onglets 25 ; verre de l'entrée 34 ; pilule pour les boutons.
- Contour : 1,5, encre. Aucune ligne grise entre deux cartes : le contour suffit.
- Zone à toucher : 44 au moins, 48 quand la place le permet, même si le dessin est plus petit.
- Un texte posé sur une photo reçoit toujours un voile sombre, **et le voile suit le texte** : noir à 50 % au moins derrière tout le titre, puis il s'efface sur un tiers de la hauteur. Un titre blanc se lit alors même sur une photo toute blanche. Sur la photo d'une personne, la petite ligne du statut a sa pastille noire.
- **Une feuille** qui monte du bas ne dépasse jamais 88 % de l'écran. Au-delà, son contenu défile, et son titre reste.
- **Rien ne passe sous l'heure.** Dès qu'on défile, une bande de 52 prend la couleur de l'écran derrière la barre d'état.

**Les boutons, du plus fort au plus discret :** grand bouton violet (54, ou 60 en bas d'écran) · grand bouton lilas ou or · bouton simple à contour (48) · rond (46) · texte souligné. Bascule 46, pastilles 44, interrupteur 50 × 30.

## 5. Les signatures

1. **La plume violette.** Totalement violette, partout : au centre des onglets, dans les titres, à l'entrée. Deux violets au plus dans son dessin. Deux exceptions : la plume de verre du logo (partie 11) et la petite plume dorée du statut Plume d'or.
2. **Le mot SŌZŌ debout**, en blanc sur la photo de l'accueil. Ses deux barres sont en orchidée. Une lumière violette part du Z et descend jusqu'au livre ouvert.
3. **Le trait du Ō.** La même ligne de 7 pour toutes les progressions : lecture, objectif, page de l'aperçu. Au bas d'une petite couverture, elle fait comme sur une vidéo.
4. **La lumière de l'onglet.** Voir partie 7. Le propriétaire y tient.
5. **La vague et la croix**, à l'entrée seulement : [ENTREE.md](ENTREE.md).

## 6. L'accueil

Ce qu'il contient, et pourquoi il est court : [ORGANISATION.md](ORGANISATION.md), partie 3.

- **La photo**, 494 de haut, presque noire, avec un livre violet. Dessus : SŌZŌ debout ; à droite, la loupe puis la cloche ; le bonjour, dans une pilule tilleul de 34 ; le titre géant du livre du jour, le cœur et la grande flèche. Elle glisse un peu moins vite que le reste.
- **La barre noire** de 92 la remplace à partir de 402 de défilement : le mot SŌZŌ, la loupe, la cloche. Un point sur la cloche quand il y a du nouveau.
- **Reprendre** : bloc violet, couverture entière, flèche or. À la première visite, le même bloc montre trois couvertures empilées.
- **Nouveautés et Populaires** : deux titres de 25 côte à côte. Celui qu'on regarde est noir, souligné d'un trait violet de 5 ; l'autre est gris `#857A70`. La rangée change en 300 ms, la page ne bouge pas.
- **Auteurs** : six portraits, le nom géant en bas de la photo, sur un voile sombre.
- **La pensée du jour** : bloc tilleul, texte géant, une flèche ↗ en haut et Partager en bas.
- **Quelques mots** : cinq petites affiches de 120 × 156, les mêmes qu'en grand dans Inspiration.

## 7. Les cinq onglets

Accueil · Inspiration · **Plume** · Notes · Mon profil, toujours dans cet ordre. Les icônes : maison, guillemets, plume, feuille, personne. Les noms sont en 11.

- Une pastille noire de 66 qui flotte : 12 sur les côtés, 14 en bas, plus la hauteur des boutons d'Android. Arrondi 25.
- **L'onglet ouvert reçoit une lumière violette** : un trait orchidée de 28 × 5 collé en haut, et un faisceau qui s'éteint vers le bas. Elle glisse d'un onglet à l'autre en 420 ms, avec un très léger dépassement.
- Plume, au centre : disque lilas de 58 qui dépasse, avec la plume violette. Quand on y est, il devient blanc avec un anneau orchidée, et la lumière s'éteint.
- Chaque onglet garde sa place. Toucher l'onglet déjà ouvert ramène à son premier écran, puis en haut.
- Rechercher n'a pas d'onglet : il s'ouvre par-dessus, et laisse allumé l'onglet d'où l'on vient.
- **Dans Inspiration, la barre et l'heure prennent la couleur de l'affiche** qu'on regarde.
- La barre se retire à l'entrée, dans la page du livre, le lecteur, la page d'un auteur, l'écriture d'un texte, la fiche d'une œuvre, Nouvelle œuvre, l'éditeur et l'aperçu.

## 8. Les mouvements

| Moment | Durée | Ce qui se passe |
|---|---|---|
| L'introduction, une seule fois | 2,4 puis 1,5 s | le logo s'éclaire, les mots se lèvent, la vague emporte tout |
| Le bonjour, à l'ouverture | 1,6 s puis 620 ms | les mots se lèvent, puis la page se replie dans la pilule de l'accueil |
| Ouvrir un livre | 460 ms | la couverture touchée grandit jusqu'à remplir l'écran |
| Revenir | 200 puis 400 ms | le texte s'efface, la couverture retourne à sa place |
| Descendre dans la page du livre | suit le doigt | flou de 0 à 16, voile prune, agrandissement de 9 % |
| Texte qui apparaît | 500 ms | opacité, et 14 vers le haut |
| Ouvrir le lecteur | 260 puis 520 ms | la page arrive, puis le texte se pose |
| Quitter le lecteur | 260 ms | la page s'efface en descendant de 18, la progression avance sur la carte |
| Panneau | 340 ms, puis 220 | glisse depuis le bas ; se ferme par la croix, à côté, ou en le tirant |
| Changer d'onglet | 420 ms | la lumière glisse ; l'icône s'abaisse de 1 et grandit de 6 % |
| Ouvrir Rechercher | 420 ms | un rond grandit depuis le doigt |
| Fermer Rechercher | 340 ms | il se referme dans la croix, l'écran d'avant est dessous |
| J'aime, Favori | 420 ms | le pouce ou le cœur se remplit et bat une fois |
| Une affiche arrive | 550 ms | les lignes montent l'une après l'autre, à 40 ms d'écart, la première fois seulement |
| La pensée du jour, de l'Accueil à Inspiration | 400 ms | le bloc tilleul grandit jusqu'à devenir l'affiche |
| Un texte caché, signalé, ou d'une personne bloquée | 320 ms | il se replie, le suivant prend sa place, « Annuler » le ramène |
| La toute première visite d'Inspiration | 1,1 s | la page se soulève de 74 puis redescend, une seule fois |
| Une page se charge | 1,1 s | les blocs respirent, de 16 à 28 % d'encre, sans fin |
| Boutons du lecteur | 220 ms | apparaissent ou s'effacent |
| Toucher un bouton | 140 ms | léger enfoncement (0,96), sans onde de couleur |

Courbe : `Cubic(.2, .7, .2, 1)` partout ; `Cubic(.3, .6, .1, 1)` pour la couverture ; `Cubic(.34, 1.32, .5, 1)` pour la lumière des onglets. Rien ne bouge pendant qu'on lit ou qu'on écrit. Une petite vibration quand une phrase se colore, quand on prend un chapitre pour le déplacer et quand l'objectif du jour est atteint ; nulle part ailleurs. **Moins de mouvements**, réglé dans Mon profil ou dans le téléphone : aucune transition, tout paraît d'un coup. Une transition seulement raccourcie laissait une page blanche un dixième de seconde.

**Vitesse.** Jamais de `BackdropFilter` ni de flou calculé en direct sur tout l'écran : trop lourd pour le Redmi. Une image déjà floue, préparée une fois, passe de l'une à l'autre par transparence.

## 9. Les éléments à écrire une seule fois

Tout est dans `lib/noyau/style/`, sous forme de `ThemeExtension`. Aucun écran n'écrit une couleur, une taille ou un arrondi en dur, et un test le vérifie.

`TitreGeant`, `TeteCouleur`, `GrandBouton`, `BoutonSimple`, `BoutonRond`, `Bascule`, `Pastilles`, `BandeDeChiffres`, `Carte`, `Lignes`, `Interrupteur`, `BarreOnglets`, `BandeHeure`, `Trait`, `Couverture`, `BlocReprise`, `RangeeLivres`, `GrilleLivres`, `Panneau`, `Choix`, `Curseur`, `Statut`, `Message`, `Plume`, `PetitePlume`, `Affiche`, `Publication`, `PetiteAffiche`, `Gestes`, `PanneauPartager`, `ImageAPartager`, `TuileAuteur`, `Etiquette` (prix, statut), `ListeVide`, `FormeQuiAttend`, `PanneauReseau`, `SignatureSozo`, `Verre`, `Vague`.

Icônes : tracés de l'application, dans `maquettes/neo/source/base.js`. Traits de 1,6 à 3, bouts ronds. Aucun paquet d'icônes. Chaque icône seule a un nom lu à voix haute.

**Couvertures.** Dessinée par SŌZŌ, une couverture se recompose à toutes les proportions, de 58 de large à l'écran entier. Envoyée par l'auteur, elle est toujours montrée entière : à l'écran entier, elle se pose sur son propre agrandissement flou. Jamais recadrée.

## 10. Les contrôles

- Contraste d'au moins 4,5 pour tout texte, 3 pour un titre géant, sur toutes les pages du lecteur et sur les deux verres de l'entrée.
- **Un texte posé sur une photo se mesure sur l'image elle-même**, lettres cachées : neuf points sur dix au-dessus de la limite. L'essai se refait avec une photo toute blanche, car chacun enverra la sienne : page d'un auteur, sa carte, une couverture, l'image à partager.
- Barres du système : dessiner jusqu'aux bords, et placer les éléments d'après la hauteur réelle (`MediaQuery.viewPaddingOf`). Sur le Redmi, 47 en bas et environ 40 en haut. Les images ne montrent pas les trois boutons d'Android.
- Images de référence à 320 × 568, 320 × 640, 360 × 640, 360 × 740, 360 × 820, 375 × 667, 390 × 844, 412 × 915 et 430 × 932, avec une barre de 0, 24 et 47, et le texte d'Android à 100, 130 et 200 %. Aucun débordement, aucun mot coupé. Dans la maquette, les affiches d'Inspiration passent déjà sur ces neuf tailles, et tous les écrans sur quatre d'entre elles (320 × 568, 360 × 820, 375 × 667, 430 × 932), sans les barres du système ni les textes agrandis. Les règles : [ORGANISATION.md](ORGANISATION.md), partie 13.
- Titres pièges : « L'ÉDITEUR », « QUELQU'UN », « ÇA IRA », un titre de 120 caractères, un seul mot très long, un titre vide.
- **Aucun bouton muet** : un essai les touche tous, un par un. Dans l'application, un bouton dont la fonction n'est pas faite n'apparaît pas.

Les photos viennent du site et sont libres (voir `CREDITS.md`). Celle de l'accueil est une photo libre dont on a recoloré le livre et assombri le fond ; le visage n'est pas retouché. Les deux images de l'entrée ont été dessinées pour SŌZŌ. Les photos font 960 de large au plus : pour une couverture en plein écran, prévoir de plus grands fichiers avant la sortie, avec l'accord du propriétaire.

## 11. Le logo

**Choisi par le propriétaire le 29/12/2026.** Un carré entièrement noir, un ovale et une vague violets, une plume de verre blanc. Fichiers, couleurs et règles : [logo/LISEZ-MOI.md](logo/LISEZ-MOI.md).

- **Où il paraît :** l'icône du téléphone, l'écran de démarrage, la première ouverture, les notifications (version d'une couleur), les boutiques.
- **La plume de verre n'appartient qu'au logo.** Dans les écrans, la plume reste totalement violette (partie 5).
- **Une taille, un réglage :** chaque taille a son propre fichier. Le contour épaissit et la plume s'éclaire quand l'icône rapetisse. Ne jamais réduire la grande image.
- Le violet y est un peu plus clair que celui des écrans (de `#AD1FB5` à `#9C13A2`), pour rester visible sur le noir.

## 12. Les affiches d'Inspiration

Une couleur, une phrase immense, trois gestes. « Le contenu écrit doit toujours dominer visuellement. » Ce qu'on y trouve et dans quel ordre : [ORGANISATION.md](ORGANISATION.md), partie 4. Le code qui sert de modèle : `maquettes/neo/source/fil.js` et `fil.css`. L'image envoyée par le propriétaire a donné l'esprit : le mot géant, le bloc de couleur, presque rien d'autre. Ni ses mots, ni ses photos, ni ses pages ne sont repris.

**La même affiche sert partout** : dans Inspiration, dans la mise en page de Plume, sur l'image partagée, et en petit dans l'Accueil, la recherche, Notes et les pages d'auteurs. Elle s'écrit une seule fois.

**La page, de haut en bas**, sur 360 × 820 : à 47, une ligne de 20 avec SŌZŌ (17 de haut) et la nature du texte en 11 ; la phrase, avec 16 de marge ; dessous, une ligne en 11 pour le sujet ou la date ; le nom, sur une ligne de 54, en géant de 23 ; les trois gestes, sur une ligne de 52 ; puis 104 pour la barre. La phrase prend tout ce qui reste : la hauteur de l'écran moins 294.

| Mise en page | Pour | Réglage |
|---|---|---|
| Uni | une phrase | titre géant, 124 au plus |
| Grand mot | une phrase qui finit par un mot de 8 lettres au plus | ce mot immense, coupé par le bord de l'écran ; le reste au-dessus |
| Deux blocs | deux phrases, ou une phrase coupée par une virgule | la seconde dans un bloc d'une autre couleur ; 112 au plus |
| Page | plus de 170 signes, un poème, un verset long | Literata, de 33 à 12 ; interligne 1,36 ; un vers ne se coupe jamais |
| Photo | une phrase | une photo de l'équipe, un voile sombre, la phrase dessus |

Un texte qui ne tient pas dans sa mise en page passe seul en Uni ou en Page. S'y ajoutent, posés par SŌZŌ : le **portrait** en deux encres d'une personnalité citée (92 au plus), le **chiffre** géant du psaume dans l'angle, et le bloc du bas : « Dans le livre », « Lire son histoire », « Écrire ».

| Couleur | Fond | Phrase | Contraste | Bloc du bas |
|---|---|---|---|---|
| Lilas | `#CDB5EA` | prune | 8,8 | violet |
| Violet | `#900F95` | blanc cassé | 7,5 | lilas |
| Prune | `#390B3E` | `#CF86E4` | 6,3 | orchidée |
| Noir | `#181010` | crème | 16,2 | or |
| Brun | `#271211` | or | 9,8 | or |
| Or | `#EBB93F` | encre | 10,3 | noir |
| Tilleul | `#D5E37F` | encre | 13,5 | prune |
| Sable | `#E3D9CA` | encre | 13,4 | or |
| Crème | `#F3EEE5` | violet | 6,8 | violet |

- **L'affiche se compose seule** (`Affiche`) : la plus grande taille qui tient. Les lignes sont équilibrées, une ponctuation finit volontiers une ligne, **un petit mot jamais** (le, de, et, dans, on…). Le calcul est dans `affiche()`, à réécrire tel quel.
- **Jamais deux affiches de la même couleur à la suite.** À la mise en page, la couleur proposée n'est pas celle du dernier texte publié.
- **La petite plume** suit le nom, dans un disque de 21 : violette sur lilas pour Plume, dorée sur noir pour Plume d'or.
- **Un geste, un texte** : la page s'arrête toujours juste (`PageView` vertical). Un geste allumé se remplit ; il ne change ni de taille ni de place.
- **L'image partagée** est l'affiche en 1080 × 1920, sans les gestes ni la barre (`RepaintBoundary.toImage`). Les deux encres d'un portrait : `ColorFilter.matrix`.
- **En petit**, on lit le début du texte, jamais tout le texte en minuscule.
