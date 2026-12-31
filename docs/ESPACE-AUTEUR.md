# L'espace Auteur

> **Apparence approuvée par le propriétaire le 29/12/2026**, éditeur sombre compris : « je souhaite le conserver ». Le menu s'appelle maintenant **Plume**. Ce qu'il a ajouté le même jour (fiche d'une œuvre, couverture, publication, textes courts) est dans la **partie 13**. C'est dessiné, ça se joue dans la maquette, et ça attend son accord.

Cinq textes vont ensemble : [ORGANISATION.md](ORGANISATION.md) (les cinq menus), [STYLE.md](STYLE.md) (couleurs, caractères, éléments communs), [ENTREE.md](ENTREE.md) (introduction, connexion, inscription, bonjour), celui-ci, et [LECTURE.md](LECTURE.md) (page du livre, lecteur, Mes lectures). Ils remplacent l'apparence décrite dans [FLUTTER-ETAPE-2.md](FLUTTER-ETAPE-2.md). Les parties techniques de ce fichier restent valables : limites, outils, barres du système, polices fournies avec l'application, composition du texte, essai sur le téléphone. Plan général : [AUDIT-FLUTTER.md](AUDIT-FLUTTER.md). État du travail : [JOURNAL-FLUTTER.md](JOURNAL-FLUTTER.md).

Le dépôt est public : aucun secret, aucune faille, aucune image d'un tiers ici. Le recueil personnel « Sōzō » n'est jamais cité. Les noms, titres, textes et chiffres des images sont inventés.

## 1. Ce que le propriétaire a demandé

**Le 28/12**

- Commencer par l'espace Auteur, sur téléphone seulement, et non une version réduite d'un écran d'ordinateur.
- Trois écrans d'abord : **Mes œuvres**, **Nouvelle œuvre**, **Éditeur**. Présenter la navigation, les composants Flutter et les interactions, puis développer un écran à la fois.
- Un style « soft neo-brutalism » pour toute l'application : audacieux, jamais agressif.
- Un vrai système de design avant les autres pages. Les fonctions qui existent et les règles du métier ne changent pas pour une raison d'apparence.
- « Je veux que l'espace Auteur de SŌZŌ donne réellement envie d'écrire. »

**Le 29/12**

- Sa palette de violets et de noirs remplace le bordeaux.
- Après avoir vu une version blanche : « beaucoup trop blanches », trop de textes. Revenir au style du 28/12, sans perdre une seule fonction.
- La plume « totalement violet[te] », et la lumière violette au-dessus de l'onglet ouvert : « c'est vraiment bien ».

Le site ne change pas : ce style vaut pour l'application seulement.

## 2. Les images

Quatre planches : [les livres](maquettes/neo-4-ecrire.webp), [les textes courts](maquettes/menu-3-plume.webp), [les boutons de l'éditeur](maquettes/neo-6-boutons.webp) et [les derniers écrans](maquettes/neo-7-derniers.webp). Les écrans seuls font 720 × 1640, la taille du Redmi 14C.

| Écran | États |
|---|---|
| [Mes œuvres](maquettes/neo/oeuvres.webp) | [première fois](maquettes/neo/oeuvres-premiere-fois.webp), [menu d'une œuvre](maquettes/neo/oeuvres-menu.webp), [en descendant](maquettes/neo/oeuvres-en-descendant.webp), [chercher](maquettes/neo/oeuvres-chercher.webp), [trier et importer](maquettes/neo/oeuvres-importer.webp) |
| [La fiche d'une œuvre](maquettes/neo/oeuvre.webp) | [description](maquettes/neo/oeuvre-description.webp), [couverture](maquettes/neo/oeuvre-couverture.webp), [prix](maquettes/neo/oeuvre-prix.webp), [historique](maquettes/neo/oeuvre-historique.webp), [publier](maquettes/neo/oeuvre-publier.webp), [choisir le jour](maquettes/neo/publier-un-jour.webp), [prévue](maquettes/neo/oeuvre-prevue.webp) et [son menu](maquettes/neo/oeuvre-prevue-menu.webp), [avec Plume](maquettes/neo/avec-plume.webp), [une fois parue](maquettes/neo/oeuvre-parue.webp), [sa page](maquettes/neo/livre-paru.webp) |
| [Nouvelle œuvre](maquettes/neo/nouvelle-oeuvre.webp) | |
| [Éditeur](maquettes/neo/editeur.webp) | [page blanche](maquettes/neo/editeur-page-blanche.webp), [outils](maquettes/neo/editeur-outils.webp), [chapitres](maquettes/neo/editeur-chapitres.webp), [options](maquettes/neo/editeur-options.webp), [nuit](maquettes/neo/editeur-nuit.webp), [image](maquettes/neo/editeur-image.webp) et [sa taille](maquettes/neo/editeur-image-taille.webp), [remplacer un mot](maquettes/neo/editeur-remplacer.webp), [lien](maquettes/neo/editeur-lien.webp), [verset](maquettes/neo/editeur-verset.webp), [dupliquer un chapitre](maquettes/neo/editeur-dupliquer.webp), [exporter](maquettes/neo/editeur-exporter.webp) |
| [Aperçu du livre](maquettes/neo/apercu.webp) | |
| [Mes textes](maquettes/neo/textes.webp) | [écrire](maquettes/neo/texte-ecrire.webp), [parti d'un livre](maquettes/neo/texte-depuis-un-livre.webp), [mise en page](maquettes/neo/texte-mise-en-page.webp), [avec une photo](maquettes/neo/texte-mise-en-page-photo.webp), [la charte](maquettes/neo/texte-charte.webp), [publié](maquettes/neo/texte-publie.webp), [un livre avec ses textes](maquettes/neo/textes-un-livre.webp) |

Les valeurs exactes (positions, tailles, tracés des icônes) sont dans [maquettes/neo/source](maquettes/neo/source/). Un état s'ouvre dans un navigateur, à 360 × 820 : `proto.html#neuf&v=ecrire`, puis `&m=textes`, `menu`, `tri`, `vide` ou `bas`. Les autres : `v=oeuvre&m=tamarin` (ou `fleuve`, `aube`, `lampes`), `v=nouvelle`, `v=editeur` (`&m=neuf`, `clair`, `outils`, `chapitres`, `options`, `nuit`), `v=apercu`, `v=court`, `v=pose`.

Dans la maquette (`essayer.html`), presque tout se joue : créer une œuvre, écrire et mettre en forme, poser une image, un lien ou un verset, ajouter, déplacer, dupliquer et retirer un chapitre, exporter en PDF, Word et EPUB, reprendre une ancienne version, publier, corriger, retirer, dupliquer, archiver, jeter et annuler, écrire un texte court et le publier. **Le texte tapé est gardé**, même en changeant de chapitre ou en rechargeant la page. Trois limites, à ne pas prendre pour l'application :

- tout reste dans le navigateur : rien ne part vers un serveur, et « En ligne » veut dire « dans cette maquette » ;
- le clavier est dessiné ; sur un ordinateur, on tape avec le vrai ;
- le PDF exporté utilise des lettres d'imprimerie ordinaires ; l'application y mettra celles de SŌZŌ.

**Ce que les images ne montrent pas :** les trois boutons d'Android, qui prennent 47 de haut sur le Redmi. Tout ce qui est en bas se place au-dessus, d'après la hauteur réelle (`MediaQuery.viewPaddingOf`), et la zone qui défile rend cette place.

## 3. Le système de design

Il est dans [STYLE.md](STYLE.md), et seulement là. Trois précisions pour l'écriture :

- **Le texte de l'éditeur est celui du lecteur** : Literata, interligne 1,62, un peu plus grand au départ (19,5). L'auteur voit son texte comme on le lira.
- **La nuit de l'éditeur est la page « Noir » du lecteur**, avec un curseur or.
- **Un statut est une pastille de couleur avec son mot**, jamais la couleur seule : Brouillon sable, En cours tilleul, Terminée or, En ligne violet.

## 4. La navigation

```
Barre d'onglets : Accueil · Inspiration · PLUME · Notes · Mon profil
  Plume                      bascule « Œuvres | Textes » en haut à gauche
    ├─ Œuvres
    │    ├─ + Nouvelle œuvre, plein écran, sans onglets
    │    │    ├─ Commencer à écrire ──────── Éditeur, page blanche
    │    │    └─ Enregistrer pour plus tard ─ Mes œuvres, l'œuvre en tête de liste
    │    ├─ toucher une œuvre ─── Éditeur, à la dernière phrase écrite
    │    ├─ ⋯ ─────────────────── trier, voir ce qui est rangé
    │    └─ ⋮ d'une œuvre ─────── Ouvrir, Modifier (sa fiche), Publier, Dupliquer, Archiver, Supprimer
    │         Sa fiche (13.1) ── Écrire · Publier · description, chapitres, prix, aperçu, infos, couverture
    └─ Textes
         ├─ Une idée, vite ────── gardée « Pour moi »
         └─ Nouveau texte ─────── Écrire ── « Pour moi » ou « Publier » ── Mise en page ── Inspiration
  Éditeur (plein écran, sans onglets)
    ├─ « Chapitre 3 sur 12 » ── panneau Chapitres
    ├─ ＋ ───────────────────── outils, à la place du clavier
    ├─ œil ──────────────────── Aperçu du livre
    └─ ⋯ ────────────────────── panneau Options
```

- De l'ouverture à la page blanche : trois touchers pour un texte court (Plume, Textes, Nouveau texte), trois pour un livre (Plume, Nouvelle œuvre, Commencer à écrire).
- Jamais plus d'un panneau à la fois.
- **Le Carnet est devenu « Textes ».** Une idée notée en une ligne est un texte « Pour moi » : on la retrouve dans Plume, dans Notes et dans l'éditeur (Options, « Mes idées »). C'est une seule liste, vue de trois endroits. Une idée n'entre jamais toute seule dans un manuscrit, et ne devient publique que par « Publier ».

**Bouton retour d'Android, dans cet ordre :** il ferme le panneau ouvert, puis les outils ou le clavier, puis quitte l'éditeur. Jamais de question « Voulez-vous enregistrer ? » : c'est déjà fait.

| Adresse | Écran |
|---|---|
| `/accueil` `/inspiration` `/plume` `/notes` `/profil` | les cinq onglets, chacun garde sa place |
| `/rechercher` | la recherche, ouverte par la loupe et par « Voir tout » |
| `/oeuvre/nouvelle` | Nouvelle œuvre |
| `/oeuvre/:id` · `/oeuvre/:id/couverture` | la fiche d'une œuvre · sa couverture |
| `/texte/nouveau` · `/texte/:id` | un texte court |
| `/oeuvre/:id/ecrire` | Éditeur (le chapitre et la position viennent du téléphone) |
| `/oeuvre/:id/infos` | Infos : le même écran que Nouvelle œuvre, rempli |
| `/oeuvre/:id/apercu` · `/oeuvre/:id/versions` | Aperçu · Historique |

Les panneaux ne sont pas des adresses : ils se ferment en glissant vers le bas, en touchant à côté, ou par le retour.

## 5. Les écrans, un par un

### 5.1 Mes œuvres

**Contenu.** Une tête lilas : bascule Œuvres / Textes, menu ⋯, titre géant avec une photo glissée dedans, et une phrase courte (« Bonjour Naomi. Votre histoire vous attend. »), sans accord au masculin ni au féminin. À cheval sur la tête, une bande de cinq chiffres qui sert de filtre : Toutes, Brouillons, En cours, Terminées, Publiées. Le bouton violet « Nouvelle œuvre ». Puis la dernière œuvre modifiée, en plus grand, et les autres en cartes.

**Carte d'une œuvre.** Couverture, titre (deux lignes au plus, puis « … »), genre, nombre de mots, statut, date de modification (« il y a 5 min », « hier », « 18 déc. »), ⋮. Le trait de progression n'apparaît que si l'auteur s'est fixé un objectif.

| Geste | Effet |
|---|---|
| Toucher une œuvre | ouvre l'éditeur à la dernière phrase écrite |
| ⋮, puis Modifier | ouvre sa fiche (13.1) |
| Toucher un filtre | ne montre que ces œuvres ; il passe en noir |
| Toucher ⋮, ou maintenir une carte | panneau de l'œuvre |
| Descendre dans la liste | la tête se réduit, les filtres restent en haut en pastilles, le bouton devient un rond violet « + » de 60, en bas à droite |
| Tirer vers le bas | remet à jour, quand le serveur sera relié |
| ⋯ | trier (les plus récentes, par titre, les plus longues), revoir ce qui est archivé ou jeté, importer un texte (13.9) |
| La loupe | chercher dans ses titres, ses chapitres et ses textes ; toucher un résultat ouvre le bon chapitre, au bon mot |

**Statuts.** Brouillon : rien ou presque d'écrit. En cours, Terminée : choisis par l'auteur ; « En cours » est proposé dès la première phrase. En ligne : posé par « Publier », jamais choisi à la main.

**Panneau de l'œuvre.** Ouvrir, Modifier, Publier (ou « Voir la page »), Dupliquer, Archiver, Supprimer. Supprimer envoie dans la corbeille, avec « Annuler » ; ce qui est rangé se retrouve par ⋯, « Rangées », et se remet d'un toucher. « Prévue », en orchidée, quand un jour de parution est choisi (13.4). Une œuvre en ligne ne se supprime pas (règle du serveur) : la ligne devient « Retirer ».

**Première fois.** Pas de filtres à zéro : un bloc tilleul, « La première phrase a le droit d'être mauvaise. » en géant, « Vous la changerez demain. », et le bouton.

**Textes.** Un champ « Une idée, vite », le bouton violet « Nouveau texte », les textes publiés en petites affiches, puis « Pour moi » : les notes et les brouillons en cartes de couleur, la plus récente en haut. Une croix les retire, « Annuler » les ramène.

**Composants.** `CustomScrollView`, `SliverPersistentHeader` pour l'en-tête et les filtres, `SliverList` pour les cartes, `Hero` pour la couverture entre la carte et la fiche, `showModalBottomSheet` pour le panneau.

### 5.2 Nouvelle œuvre

**Contenu.** La couverture en haut à droite, le titre d'abord, le genre (cinq pastilles), puis cinq lignes : sous-titre, description, catégorie, langue, nom de plume. Rien n'est obligatoire, et c'est écrit : « Tout le reste peut attendre. » Sans titre, l'œuvre s'appelle « Sans titre » et le demande gentiment plus tard.

- Le clavier s'ouvre sur le titre.
- La couverture se dessine en même temps que le titre. La toucher ouvre le panneau de 13.2.
- Toucher une ligne ouvre son champ sur place, sans changer de page.
- Le nom de plume reprend celui du compte, puis le dernier utilisé.
- « Commencer à écrire » (lilas) et « Enregistrer pour plus tard » restent fixés en bas ; la fiche défile dessous. Quand le clavier est ouvert, seul « Commencer à écrire » reste visible.
- La croix ferme tout de suite. Ce qui était rempli reste là quand on revient.

**Composants.** `CustomScrollView`, `TextField`, `Choix`, `Couverture` (la même que dans les listes), `SafeArea` pour les boutons du bas.

### 5.3 Éditeur

**En haut.** Retour à gauche. À droite : annuler, rétablir, aperçu, options. Puis le ✓ or : il ferme le clavier, et au second toucher revient à Mes œuvres. Il n'enregistre pas : le texte l'est déjà. Noms lus à voix haute : « Annuler », « Rétablir », « Aperçu », « Options », « Terminer ».

**Dessous.** Une tuile lilas, le titre de l'œuvre et « Chapitre 3 sur 12 », qui ouvrent les chapitres, et l'état de l'enregistrement. Cette ligne s'efface pendant la frappe et revient dès qu'on remonte ou qu'on ferme le clavier.

**Au centre.** Le texte, avec des marges de 20. La ligne en cours reste toujours visible, au moins 24 au-dessus de la barre d'outils.

**Barre au-dessus du clavier.** Une pastille à contour de 54 : titre, gras, italique, souligné, citation, liste, ＋ violet. Un outil actif à l'endroit du curseur passe en lilas.

**Le bouton ＋.** Les autres outils prennent la place du clavier, à la même hauteur : le texte ne bouge pas. Sous-titre, barré, numéros, sans style · gauche, centre, droite, justifié · image, lien, verset, séparation. Le ＋ devient un clavier pour revenir. Chaque outil n'existe qu'à un seul endroit.

| Geste | Effet |
|---|---|
| Pincer la page | change la taille du texte, de 15 à 26, comme dans le lecteur |
| Toucher deux fois un mot | sélection normale du téléphone, avec gras, italique, lien |
| Coller depuis Word ou WhatsApp | garde titres, gras, italique et listes ; retire couleurs et polices |
| Quitter, verrouiller, recevoir un appel | enregistre aussitôt |

**Panneau Chapitres.** Ajouter, ouvrir, renommer, dupliquer, supprimer (corbeille et « Annuler »), et déplacer en maintenant la poignée. Un chapitre garde son texte, sa position et son propre « Annuler ». Le panneau s'ouvre centré sur le chapitre en cours.

**Panneau Options.** Huit tuiles, dont quatre de couleur pour se repérer : Concentration noire, Objectif tilleul, Mes idées lilas, Aperçu violet. En tout : réglages d'écriture (page claire ou nuit, trois tailles, deux polices), concentration, objectif du jour (de 200 à 1 500 mots), statistiques, historique, mes idées, aperçu, exporter ; puis « L'œuvre », « Publier » et « Remplacer un mot » en bas. Chaque tuile montre sa vraie valeur du moment. **Une fonction pas encore faite n'apparaît pas** : pas de tuile grise, pas de « bientôt ».

**Mode concentration.** Rien que le texte et le curseur. La ligne en cours reste à mi-hauteur. Toucher le haut de l'écran fait revenir les boutons.

**Aperçu.** Le texte composé comme un livre, en poche ou en grand format, justifié, avec les coupures françaises (règles de FLUTTER-ETAPE-2.md). Glisser tourne les pages.

**Composants.** Éditeur du moteur choisi (partie 6) avec une barre faite par SŌZŌ, `resizeToAvoidBottomInset: false` et hauteur du clavier lue dans `MediaQuery.viewInsetsOf`, `ReorderableListView`, `DraggableScrollableSheet`, `PopScope` pour le retour, `AppLifecycleListener` pour enregistrer en quittant.

## 6. Le moteur d'édition

On ne réécrit pas un moteur de texte riche. Lu sur pub.dev le 29/12/2026 :

| Moteur | Version | Licence | Usage en 30 jours | À savoir |
|---|---|---|---|---|
| **flutter_quill** | 11.6.0, 16/09/2026 | MIT | 382 749 | le plus utilisé ; Flutter 3.44 au moins ; une question de vitesse ouverte (n° 997) |
| **fleather** | 1.28.0, 24/08/2026 | MIT et BSD | 23 444 | bonne note de qualité ; lenteur signalée puis close vers 45 000 caractères (n° 244) |
| appflowy_editor | 6.2.0, 08/12/2025 | MPL et AGPL | 34 296 | conçu pour les longs textes, mais aucune version depuis un an et licence contraignante |
| super_editor | 0.2.7, 11/06/2024 | MIT | non relevé | très souple, mais pas de version stable récente |

**Proposition : flutter_quill, avec fleather en secours.** Le choix se fait par une mesure, pas sur la réputation.

**L'essai, dans le projet jetable décrit par le journal, avant d'écrire l'éditeur.** Un chapitre de 60 000 caractères (la limite d'une page du serveur), sur le Redmi, en mode profil :
1. écrire à la fin, au milieu et au début : au moins 95 % des images à temps, aucune pause de plus de 100 ms ;
2. ouvrir le chapitre en moins de 500 ms ;
3. clavier du téléphone en français : accents, correction automatique, écriture glissée, sans lettre perdue ni doublée ;
4. sélectionner, couper, coller, annuler vingt fois ;
5. passer du clavier aux outils sans que la ligne bouge.

Si flutter_quill échoue, refaire avec fleather. Si les deux échouent, revenir voir le propriétaire avec les chiffres.

**Le résultat, le 31/12/2026 : flutter_quill.** Deux passages sur le Redmi 14C, 60 000 signes, en version finale (et non en mode profil).

| | flutter_quill 11.6.0 | fleather 1.28.0 |
|---|---|---|
| Ouvrir le chapitre | environ 300 ms | environ 290 ms |
| Images à temps, frappe simulée (fin, milieu, début) | **57 à 89 %** | 92 à 100 % |
| Images à temps, lettres envoyées par Android | 96 % | 98 % |
| Image la plus lente en écrivant | 63 ms | 33 ms |
| Accents, correction, mot glissé (simulés) | exacts | exacts |
| Annuler et rétablir : image la plus lente | 443 ms | 231 ms |
| 300 suites de gestes au hasard, annulées aussitôt (sur le PC) | **aucune panne** | **150 pannes**, et 28 textes faux |
| Les mêmes, en attendant une demi-seconde avant d'annuler | aucune panne | aucune panne |

fleather range la frappe toutes les demi-secondes : annuler avant abîme le texte ou arrête l'annulation. Il a aussi échoué sur le téléphone, aux deux passages, à 20 000 signes. On pourrait faire attendre le bouton, mais un moteur qui peut perdre du texte ne convient pas ici.

**flutter_quill n'atteint pas les 95 % voulus** en frappe simulée : une lettre sur trois environ arrive une image plus tard. À reprendre dans la vraie page, et à mesurer de nouveau. **Pas encore essayé :** l'écriture glissée et la correction du vrai clavier, à la main ; le passage du clavier aux outils ; « effacer », où une lettre sur deux seulement a été vue partir, chez les deux moteurs.

**Longs manuscrits.** Un seul chapitre est ouvert à la fois. Le nombre de mots des autres chapitres est gardé, pas recompté. Un manuscrit de 300 000 caractères doit donc se comporter comme un texte de 30 000.

Le moteur est caché derrière une seule classe, `MoteurTexte`, pour pouvoir en changer sans refaire l'écran.

## 7. Ne jamais perdre une phrase

1. **Le téléphone d'abord.** Le texte s'écrit dans la base du téléphone 0,6 seconde après la dernière touche, toutes les 3 secondes au plus tard pendant la frappe, et aussitôt qu'on change de chapitre, ouvre un panneau ou quitte.
2. **Un état honnête.** « Sur ce téléphone » : gardé ici, pas encore envoyé. « Envoi… ». « Enregistré » : le serveur l'a. « À renvoyer » : toucher explique pourquoi. Jamais « Enregistré » quand seul le téléphone l'a.
3. **Après une coupure** (batterie, plantage) : l'éditeur rouvre le même chapitre, à la même place. Au pire, trois secondes de frappe manquent.
4. **Sans réseau** : tout marche. Les envois attendent dans une file, avec un numéro unique, et repartent seuls.
5. **Deux appareils** : le serveur refuse déjà d'écraser une version plus récente (réponse 409, code `conflit`). L'application montre alors les deux textes et laisse choisir ou garder les deux.
6. **Historique.** Une version à chaque pause de dix minutes, vingt gardées sur le téléphone, et une avant toute restauration ou suppression. Restaurer crée une nouvelle version : on ne perd jamais l'actuelle.
7. **Envois groupés.** Le serveur garde une version à chaque enregistrement. L'application envoie donc un chapitre au plus toutes les 10 minutes et en quittant, pour ne pas remplir la base gratuite.
8. **Déconnexion.** Refusée tant qu'un texte n'est pas envoyé, sauf si l'auteur l'exporte ou confirme sa perte.

## 8. Ce que le serveur sait déjà, et ce qui manque

L'application parle au serveur existant, jamais directement à Supabase : c'est lui qui vérifie les droits.

| Besoin | Aujourd'hui | À ajouter |
|---|---|---|
| Titre, description, couverture | oui (120 et 1 500 caractères au plus) | envoyer « Sans titre » si le titre est vide |
| Genre et catégorie | une seule liste | séparer les deux |
| Sous-titre, langue, nom de plume par œuvre | non | trois champs |
| En cours, Terminée, Archivée | non | un champ d'avancement, une date d'archivage |
| Corbeille d'une œuvre jamais parue | oui, récupérable sans limite de temps | rien |
| Dupliquer une œuvre | non, une page seulement | une route |
| Chapitres | oui, comme des plages de pages ; la liste entière est remplacée à chaque fois | un identifiant stable par chapitre |
| Gras, italique, titres, citations, listes, séparation | oui | rien |
| Souligné, barré, alignement, liens, images | non | étendre le format du texte, **avant** tout envoi |
| Versions, restauration, conflits | oui, par page | rien |
| Idées et textes « Pour moi » | les écrits en brouillon | les distinguer d'un brouillon à publier |
| Objectif du jour | non | rien : il reste sur le téléphone |
| Prix d'un livre | oui, en cents ; demande Plume | rien |
| Charte | oui pour un texte, pas exigée pour un livre | l'application la demande une fois, avant la première publication |
| Export Word | oui | rien |
| Export PDF et EPUB | non | dans l'application, sans serveur (13.7) |

**Chapitre et pages.** Sur le serveur, un livre est une suite de pages, et chacune peut paraître, se vendre et se corriger seule. Dans l'éditeur, l'auteur voit un chapitre continu. Proposition, à éprouver avant de relier : pour une œuvre née dans l'application, un chapitre est une seule page de brouillon jusqu'à 50 000 caractères, puis se coupe à la fin d'un paragraphe. Pour une œuvre du site, un repère discret montre où finit chaque page, et chacune garde son identité et son historique. Le découpage pour paraître reste celui d'aujourd'hui.

**Pages déjà parues.** Corriger une page publiée demande Plume (réponse 403, code `plume_requis`), et une page programmée ne peut pas être vidée. Dans ces cas, le texte reste sur le téléphone, et l'application dit pourquoi il n'est pas envoyé.

**Nombre d'œuvres.** Aujourd'hui, un auteur sans abonnement peut créer **une** œuvre, brouillons et corbeille compris. Plume en permet 3, Plume d'or 10, Scriptorium sans limite. C'est une règle du métier : le propriétaire décide (partie 10).

Rien n'est modifié sur le serveur avant une sauvegarde de la base relue et restaurée.

## 9. L'ordre de développement

Chaque étape finit par des tests, un essai sur le Redmi et le oui du propriétaire. Une étape à la fois.

1. **Le socle, l'entrée et l'accueil.** Projet `mobile/`, système de design ([STYLE.md](STYLE.md)), polices, connexion, inscription et bienvenue ([ENTREE.md](ENTREE.md)), accueil, les cinq onglets. Livres d'exemple, aucun compte réel : l'écran le dit. C'est ce que le propriétaire verra d'abord sur son téléphone.
2. **Mes œuvres.** Au complet, avec des œuvres d'exemple. Pendant ce temps, l'essai du moteur (partie 6).
3. **Nouvelle œuvre.** Créer, garder pour plus tard, modifier, dupliquer, archiver, corbeille. Tout reste dans la base du téléphone.
4. **L'éditeur.** Écrire, mettre en forme, enregistrement automatique, reprise après coupure, puis les chapitres.
5. **Les options, une par une :** réglages d'écriture, concentration, objectif et statistiques, historique, aperçu, export. Puis les textes courts (13.5).
6. **Relier au serveur**, après la sauvegarde de la base : compte, envoi, conflits, puis publication.

Cet ordre est une proposition. Le 28/12, il voulait commencer par l'espace Auteur ; le 29/12, il demande l'entrée, la bienvenue, puis l'accueil. Depuis, il a demandé de finir d'abord la maquette des cinq menus : c'est fait, et le 30/12 il a dit : « on va passer à Flutter » ([ORGANISATION.md](ORGANISATION.md), partie 17).

Le reste du parcours du lecteur (page du livre, lecteur, Mes lectures) a son propre ordre dans [LECTURE.md](LECTURE.md), partie 11.

Tant que l'étape 6 n'est pas faite, l'application est un essai : les textes n'existent que sur le téléphone. L'écran doit le dire clairement (« Sur ce téléphone »), et l'auteur ne doit pas y écrire un vrai manuscrit sans copie.

**À télécharger pour l'étape 1**, avec l'accord du propriétaire : `Archivo[wdth,wght].ttf` (658 596 octets), `Literata[opsz,wght].ttf` (955 132), `Literata-Italic[opsz,wght].ttf` (902 728) et leurs licences OFL (8 777), soit 2,5 Mo, depuis google/fonts sur GitHub. Le moteur d'édition et ses dépendances (pub.dev, au moins 8 Mo) seront annoncés avec leur taille exacte au moment de l'essai. `sqlite3_flutter_libs` est abandonné : ne pas l'utiliser.

## 10. À décider par le propriétaire, une question à la fois

| Question | Quand | Proposition |
|---|---|---|
| L'application sur son téléphone, dans ce style, en commençant par l'entrée et l'accueil ? | quand les cinq menus sont redessinés et approuvés | oui |
| Combien d'œuvres sans abonnement ? | avant l'étape 6 | écrire librement, et ne compter que les œuvres publiées |
| Que peut-on faire sans Plume : mettre un prix, corriger un livre paru ? | avant l'étape 6 | comme sur le site : non ; l'application le dit au moment où on le demande |
| Quelles listes pour genre et catégorie ? | avant l'étape 3 | genre : récit, poésie, conte, témoignage, recueil ; catégorie : foi, prière, méditation, louange, spiritualité |
| Quelles langues proposer ? | avant l'étape 3 | la maquette montre français, lingala, swahili, kikongo, tshiluba et anglais |

## 11. Les contrôles

- `dart format`, `flutter analyze` sans remarque, `flutter test`.
- Images de référence, titres pièges, contrastes, tailles d'écran : [STYLE.md](STYLE.md), partie 10.
- Enregistrement : fermer de force l'application pendant la frappe, éteindre le réseau, remplir la mémoire du téléphone, changer l'heure. Le texte est toujours là, et l'état affiché est vrai.
- Lecteur d'écran : chaque bouton a un nom, et l'ordre de lecture suit l'écran.
- Vitesse sur le Redmi : ouverture sous 2 secondes, 95 % des images à temps en faisant défiler 200 œuvres.
- Règle du projet : tout nouveau garde-fou doit être vu échouer quand on retire son code. Ne jamais affaiblir un test.

## 12. Sources

Lues le 29/12/2026 : [flutter_quill](https://pub.dev/packages/flutter_quill), [fleather](https://pub.dev/packages/fleather), [sa lenteur signalée](https://github.com/fleather-editor/fleather/issues/244), [appflowy_editor](https://pub.dev/packages/appflowy_editor), [super_editor](https://pub.dev/packages/super_editor), [Archivo](https://github.com/google/fonts/tree/main/ofl/archivo), [Literata](https://github.com/google/fonts/tree/main/ofl/literata). Côté SŌZŌ : `backend/studio.py`, `backend/texte.py`, `backend/pro.py`, `backend/schema.sql`.

## 13. Ce que le propriétaire a ajouté le 29/12/2026

Dessiné et jouable dans la maquette. Le résumé est dans [ORGANISATION.md](ORGANISATION.md), partie 5. Tout se fait avec les éléments qui existaient déjà.

### 13.1 La fiche d'une œuvre

Son « espace d'édition ». En haut : la couverture, le statut, le titre géant, le nombre de mots et la date. En dessous, la description, puis quatre tuiles : Chapitres, Prix, Aperçu, Infos. En bas, toujours visibles, **Écrire** et **Publier**.

- Toucher la couverture, le statut, le titre ou une tuile ouvre son réglage. Tout s'enregistre seul.
- **Infos** : titre, genre, sous-titre, description, catégorie, langue, nom de plume.
- **Prix** : Gratuit, 1, 2, 3 ou 5 $.

Ce sont les deux modes demandés. **Écriture** : l'éditeur sombre, gardé tel quel. **Édition** : cette fiche.

### 13.2 La couverture

**Dans la maquette :** huit photos de l'équipe, neuf couleurs, ou « Ma photo » (réduite à 720 de large sur le téléphone). Le titre se compose tout seul dessus ; sur une photo, un voile sombre le suit, qu'il ait une ligne ou cinq. Deux tailles visibles en même temps, car une couverture se choisit d'abord en petit. Une phrase rappelle le droit : « Une photo à vous, ou libre de droits. »

**À ajouter dans l'application :** pincer et glisser la photo ; montrer ou non le titre, le sous-titre et le nom, en haut, au milieu ou en bas. L'image d'origine et les réglages sont gardés. Le sélecteur de photos est celui du système, donc sans demander l'accès à toutes les photos.

### 13.3 Les images dans un chapitre

＋, puis Image : on la choisit dans le téléphone, elle se pose sous le paragraphe et reste sous les yeux. La toucher donne sa légende et « Retirer l'image », avec « Annuler ». La légende sert aussi de description pour le lecteur d'écran. Trois tailles : petite, moyenne, bord à bord ; elles suivent dans les fichiers exportés. Une image se place entre deux paragraphes, là où l'on écrit. L'image est réduite avant d'être gardée, 640 points au plus dans la maquette. Le texte ne passe jamais à côté d'une image : la ligne serait trop courte sur un téléphone.

### 13.4 Publier, corriger, retirer

« Publier » demande ce qui manque, une chose à la fois : quelques mots, une description, puis la charte la première fois. Ensuite un dernier panneau : la couverture, le nombre de chapitres et de pages, le prix, « Publier maintenant ». Un chapitre vide reste caché.

| Après la parution | Ce qui se passe |
|---|---|
| On corrige | les lecteurs gardent l'ancienne version ; la fiche dit « Modifiée, pas encore en ligne » et propose **Mettre à jour** |
| On met à jour | chacun garde sa place ([LECTURE.md](LECTURE.md), partie 7), et ceux qui ont enregistré le livre sont prévenus |
| On retire | le livre quitte l'Accueil, la recherche et la page publique ; ceux qui l'ont le gardent. « Annuler » le remet |

**Choisir le jour.** Le dernier panneau propose Maintenant, Demain, Dans 7 jours ou Un autre jour (dans l'année, à 6 h du matin). L'œuvre devient « Prévue » : personne ne la voit, on peut encore la corriger, changer le jour, la publier tout de suite ou y renoncer. Le jour venu, elle paraît seule. Dans l'application, c'est le serveur qui la fait paraître, téléphone éteint.

**Sans Plume.** Écrire et publier gratuitement restent libres. Mettre un prix, ou corriger un livre déjà en ligne, ouvre le panneau « Avec Plume » : il dit la règle, sans prix ni lien d'achat. La correction n'est jamais perdue.

Sans réseau, « Publier » dit : « Publier un livre demande Internet. Tout est gardé. »

### 13.5 Un texte court

« Permettre à l'utilisateur de rédiger rapidement une pensée ou une réflexion destinée à Inspiration. » On l'ouvre depuis Plume, Notes, Inspiration ou une phrase gardée : c'est le même écran, une page de couleur, « Qu'avez-vous sur le cœur ? ».

- **400 signes au plus.** Le compteur n'apparaît qu'aux 60 derniers. Les lettres rapetissent en quatre tailles, de 34 à 20.
- **Sujet** et **Livre** : deux lignes facultatives. Avec un livre et une phrase exacte, le texte dit « Tiré de » ; si on change la phrase, ce n'est plus un extrait.
- **Il s'enregistre seul** 0,4 seconde après la dernière touche. Fermer le garde dans les brouillons.
- **Pour moi**, avec un cadenas : personne ne le voit. **Publier** : la mise en page, puis la parution.
- **La mise en page** montre la vraie affiche. Une est déjà choisie ; seules celles où le texte tient sont proposées. Les réglages : [STYLE.md](STYLE.md), partie 12.
- **Avant de paraître**, il est lu par le serveur : il paraît, il est à corriger, ou une personne le lit d'abord ([ORGANISATION.md](ORGANISATION.md), partie 10).
- **Corriger un texte publié** : les autres lisent l'ancien jusqu'à « Publier ». **Retirer** le rend privé.
- **La nature se calcule :** Extrait, Lecture, Réflexion ou Pensée. Le premier texte du propriétaire la faisait choisir par des pastilles, dans l'éditeur sombre ; le dernier dit « Ne pas créer un éditeur graphique complexe », et demande que publier soit rapide.
- **Citer quelqu'un d'autre** : la charte le permet, avec le nom de l'auteur dans le texte. Une phrase mal attribuée se signale, c'est un des cinq motifs. Un champ « De qui ? » pourra venir plus tard.

### 13.6 La charte

Avant la toute première publication, texte ou livre, un panneau : quatre règles, « J'accepte », « La lire en entier ». Fermer ne publie rien, et tout reste gardé. On la relit dans Mon profil, « Aide et conditions ». Le texte complet du site est encore un projet, que le propriétaire doit relire ; il s'ouvre sur place, avec cette mention.

### 13.7 Exporter

Dessiné et jouable depuis le 30/12/2026. Image : [les trois formats](maquettes/neo/editeur-exporter.webp).

- **Deux entrées :** la tuile « Exporter » des options, et le bouton en haut de l'aperçu. Un panneau, trois lignes : **PDF** pour imprimer, **Word** pour continuer ailleurs, **EPUB** pour une liseuse.
- **Le fichier est fait dans le téléphone.** Rien n'est envoyé, et cela marche sans réseau. Dans l'application, il s'ouvre ensuite dans la fenêtre de partage d'Android.
- **Il contient** le titre, le nom de plume, les chapitres écrits, la mise en forme, les listes, les citations, les versets, les liens et les images avec leur légende. Si des chapitres sont vides, le panneau dit combien partent.
- **Le PDF** est en A5, un chapitre par page nouvelle, numéroté. Celui de la maquette ne sait pas écrire certaines lettres (« ɔ », « ɛ » du lingala) : il le dit et propose Word ou EPUB. **L'application doit les écrire**, avec Archivo et Literata dans le fichier.
- **Essayé le 30/12 :** le fichier Word s'ouvre dans Microsoft Word avec ses titres, ses listes et son image ; le PDF a été relu page par page ; l'EPUB est contrôlé dans sa forme seulement, pas encore sur une liseuse.

### 13.8 Lien et verset

Dessinés et jouables depuis le 30/12/2026. Images : [un lien](maquettes/neo/editeur-lien.webp), [un verset](maquettes/neo/editeur-verset.webp).

- **Lien :** les mots choisis, et l'adresse. « exemple.org » suffit ; tout ce qui n'est pas une adresse de site est refusé. Toucher un lien permet de le changer ou de l'ôter ; les mots restent.
- **Verset :** une référence ou un mot, le texte exact apparaît, un toucher le pose en citation avec sa référence. Le texte vient de la Bible du téléphone : on ne peut pas se tromper en le recopiant.
- **L'endroit où l'on écrit est retenu** quand un panneau s'ouvre : tout se pose là, et « Annuler » suit.
- **Dupliquer un chapitre :** dans le panneau Chapitres, ⋮, à côté de « Supprimer ». La copie se range juste après.

### 13.9 Importer, remplacer, assembler

- **Importer un texte :** Word, EPUB, .txt ou .md, choisi dans le téléphone, lu sur place, 20 Mo au plus. Les grands titres deviennent des chapitres ; gras, italique, listes et citations restent ; couleurs et polices partent. Les images ne suivent pas dans la maquette, qui le dit (« Les images sont à reposer ») ; **l'application doit les reprendre**. L'œuvre arrive « En cours ». Un fichier abîmé ou d'un autre genre : on le dit, rien ne change. Le PDF s'importe sur le site.
- **Remplacer un mot :** dans toute l'œuvre. On voit combien de fois il y est avant de toucher « Remplacer partout », puis « Annuler ».
- **En faire un livre :** au bas de « Pour moi ». On touche ses textes dans l'ordre voulu, chacun devient un chapitre. Les textes de départ restent où ils sont.
- **Les jours de suite :** « Objectif du jour » dit combien de jours de suite on a écrit, à partir de deux. Un jour manqué ne se reproche pas.
- **Essayé le 30/12 :** un livre exporté en Word puis en EPUB, et réimporté, revient avec ses chapitres et sa mise en forme. Un vrai manuscrit écrit dans Word reste à essayer.
