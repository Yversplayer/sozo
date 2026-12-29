# L'espace Auteur

> **Apparence approuvée par le propriétaire le 29/12/2026**, éditeur sombre compris : « je souhaite le conserver ». Ce qu'il a ajouté le même jour (fiche d'une œuvre, couverture libre, textes courts) est dans la **partie 13** et n'est pas encore dessiné. Le menu s'appelle maintenant **Plume**.

Cinq textes vont ensemble : [ORGANISATION.md](ORGANISATION.md) (les cinq menus), [STYLE.md](STYLE.md) (couleurs, caractères, éléments communs), [ENTREE.md](ENTREE.md) (connexion, inscription, bienvenue), celui-ci, et [LECTURE.md](LECTURE.md) (page du livre, lecteur, Mes lectures). Ils remplacent l'apparence décrite dans [FLUTTER-ETAPE-2.md](FLUTTER-ETAPE-2.md). Les parties techniques de ce fichier restent valables : limites, outils, barres du système, polices fournies avec l'application, composition du texte, essai sur le téléphone. Plan général : [AUDIT-FLUTTER.md](AUDIT-FLUTTER.md). État du travail : [JOURNAL-FLUTTER.md](JOURNAL-FLUTTER.md).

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

Les principaux sont sur une planche : [Écrire](maquettes/neo-4-ecrire.webp). Les écrans seuls font 720 × 1640, la taille du Redmi 14C.

| Écran | États |
|---|---|
| [Mes œuvres](maquettes/neo/oeuvres.webp) | [première fois](maquettes/neo/oeuvres-premiere-fois.webp), [menu d'une œuvre](maquettes/neo/oeuvres-menu.webp), [en descendant](maquettes/neo/oeuvres-en-descendant.webp) |
| [Carnet](maquettes/neo/carnet.webp) | |
| [Nouvelle œuvre](maquettes/neo/nouvelle-oeuvre.webp) | |
| [Éditeur](maquettes/neo/editeur.webp) | [page blanche](maquettes/neo/editeur-page-blanche.webp), [outils](maquettes/neo/editeur-outils.webp), [chapitres](maquettes/neo/editeur-chapitres.webp), [options](maquettes/neo/editeur-options.webp), [nuit](maquettes/neo/editeur-nuit.webp) |
| [Aperçu du livre](maquettes/neo/apercu.webp) | |
| [Notes](maquettes/neo/notes.webp), [Rechercher](maquettes/neo/rechercher.webp) | |

Les valeurs exactes (positions, tailles, tracés des icônes) sont dans [maquettes/neo/source](maquettes/neo/source/). Un état s'ouvre dans un navigateur, à 360 × 820 : `proto.html#neuf&v=ecrire`, puis `&m=menu`, `tri`, `carnet`, `vide` ou `bas`. Les autres : `v=nouvelle`, `v=editeur` (`&m=neuf`, `clair`, `outils`, `chapitres`, `options`, `nuit`), `v=apercu`, `v=notes`, `v=rechercher`. Dans la maquette (`essayer.html`), presque tout se joue : filtrer, trier, dupliquer, archiver, supprimer et annuler, créer une œuvre, écrire et mettre en forme, ajouter un chapitre, garder une idée. Trois limites, à ne pas prendre pour l'application :

- le clavier est dessiné ; sur un ordinateur, on tape avec le vrai ;
- le texte tapé dans l'éditeur n'est pas gardé quand on le quitte, même si l'écran montre « Enregistré » ;
- quelques boutons sont dessinés sans être branchés, et le disent : les lignes de Nouvelle œuvre, Image, Lien, Verset, Concentration, Objectif, Statistiques, Historique, Exporter.

**Ce que les images ne montrent pas :** les trois boutons d'Android, qui prennent 47 de haut sur le Redmi. Tout ce qui est en bas se place au-dessus, d'après la hauteur réelle (`MediaQuery.viewPaddingOf`), et la zone qui défile rend cette place.

## 3. Le système de design

Il est dans [STYLE.md](STYLE.md), et seulement là. Trois précisions pour l'écriture :

- **Le texte de l'éditeur est celui du lecteur** : Literata, interligne 1,62, un peu plus grand au départ (19,5). L'auteur voit son texte comme on le lira.
- **La nuit de l'éditeur est la page « Noir » du lecteur**, avec un curseur or.
- **Un statut est une pastille de couleur avec son mot**, jamais la couleur seule : Brouillon sable, En cours tilleul, Terminée or, Publiée violet.

## 4. La navigation

```
Barre d'onglets : Accueil · Inspiration · PLUME · Notes · Mon profil
  Plume = Mes œuvres         bascule « Œuvres | Carnet » en haut à gauche
    ├─ + Créer une nouvelle œuvre
    │    ├─ Un livre ── Nouvelle œuvre, plein écran, sans onglets
    │    │    ├─ Commencer à écrire ──────── Éditeur, page blanche
    │    │    └─ Enregistrer pour plus tard ─ Mes œuvres, l'œuvre en tête de liste
    │    └─ Un texte court ── le même éditeur, sans chapitres (13.5)
    ├─ toucher une œuvre ─── sa fiche (13.1) ── Écrire ── Éditeur, à la dernière phrase écrite
    ├─ ⋯ ─────────────────── trier, chercher, archives, corbeille, importer
    └─ ⋮ d'une œuvre ─────── panneau : Ouvrir, Modifier, Dupliquer, Archiver, Supprimer
  Éditeur (plein écran, sans onglets)
    ├─ « Chapitre 3 sur 12 » ── panneau Chapitres
    ├─ ＋ ───────────────────── outils, à la place du clavier
    ├─ œil ──────────────────── Aperçu du livre
    └─ ⋯ ────────────────────── panneau Options
```

- De l'ouverture à la page blanche : trois touchers pour un texte court (Plume, Créer, Un texte court), quatre pour un livre.
- Jamais plus d'un panneau à la fois.
- **Notes et Carnet sont deux choses.** Notes (menu) garde ce qu'on **lit** et ce qu'on note **pour soi**. Carnet garde ce qu'on prépare pour **une œuvre** : idées, citations, personnages, dialogues. Le Carnet n'entre jamais tout seul dans le manuscrit.

**Bouton retour d'Android, dans cet ordre :** il ferme le panneau ouvert, puis les outils ou le clavier, puis quitte l'éditeur. Jamais de question « Voulez-vous enregistrer ? » : c'est déjà fait.

| Adresse | Écran |
|---|---|
| `/accueil` `/inspiration` `/plume` `/notes` `/profil` | les cinq onglets, chacun garde sa place |
| `/rechercher` | la recherche, ouverte par la loupe et par « Voir tout » |
| `/oeuvre/nouvelle` | Nouvelle œuvre |
| `/oeuvre/:id` · `/oeuvre/:id/couverture` | la fiche d'une œuvre · sa couverture |
| `/texte/nouveau` · `/texte/:id` | un texte court |
| `/oeuvre/:id/ecrire` | Éditeur (le chapitre et la position viennent du téléphone) |
| `/oeuvre/:id/infos` | la même fiche que Nouvelle œuvre, remplie |
| `/oeuvre/:id/apercu` · `/oeuvre/:id/versions` | Aperçu · Historique |

Les panneaux ne sont pas des adresses : ils se ferment en glissant vers le bas, en touchant à côté, ou par le retour.

## 5. Les écrans, un par un

### 5.1 Mes œuvres

**Contenu.** Une tête lilas : bascule Œuvres / Carnet, menu ⋯, titre géant avec une photo glissée dedans, et une phrase courte (« Bonjour Naomi. Votre histoire vous attend. »), sans accord au masculin ni au féminin. À cheval sur la tête, une bande de cinq chiffres qui sert de filtre : Toutes, Brouillons, En cours, Terminées, Publiées. Le bouton violet « Nouvelle œuvre ». Puis la dernière œuvre modifiée, en plus grand, et les autres en cartes.

**Carte d'une œuvre.** Couverture, titre (deux lignes au plus, puis « … »), genre, nombre de mots, statut, date de modification (« il y a 5 min », « hier », « 18 déc. »), ⋮. Le trait de progression n'apparaît que si l'auteur s'est fixé un objectif.

| Geste | Effet |
|---|---|
| Toucher une œuvre | ouvre sa fiche (13.1) ; la flèche de la grande carte mène droit à la dernière phrase écrite. Les images ouvrent encore l'éditeur |
| Toucher un filtre | ne montre que ces œuvres ; il passe en noir |
| Toucher ⋮, ou maintenir une carte | panneau de l'œuvre |
| Descendre dans la liste | la tête se réduit, les filtres restent en haut en pastilles, le bouton devient un rond violet « + » de 60, en bas à droite |
| Tirer vers le bas | remet à jour, quand le serveur sera relié |
| ⋯ | trier, chercher dans ses titres et ses textes, archives, corbeille, importer un texte |

**Statuts.** Brouillon : rien ou presque d'écrit. En cours, Terminée : choisis par l'auteur ; « En cours » est proposé dès la première phrase. Publiée : déduite des pages parues, jamais choisie à la main.

**Panneau de l'œuvre.** Ouvrir, Modifier, Dupliquer, Archiver, Supprimer. Supprimer envoie dans la corbeille, avec « Annuler » pendant 6 secondes. Une œuvre déjà parue ne se supprime pas (règle du serveur) : la ligne devient « Retirer du catalogue ».

**Première fois.** Pas de filtres à zéro : un bloc tilleul, « La première phrase a le droit d'être mauvaise. » en géant, « Vous la changerez demain. », et le bouton.

**Carnet.** « Mes idées » : un champ « Une idée, vite », et les idées en cartes de couleur, la plus récente en haut. Une croix les retire.

**Composants.** `CustomScrollView`, `SliverPersistentHeader` pour l'en-tête et les filtres, `SliverList` pour les cartes, `Hero` pour la couverture entre la carte et la fiche, `showModalBottomSheet` pour le panneau.

### 5.2 Nouvelle œuvre

**Contenu.** La couverture en haut à droite, le titre d'abord, le genre (cinq pastilles), puis cinq lignes : sous-titre, description, catégorie, langue, nom de plume. Rien n'est obligatoire, et c'est écrit : « Tout le reste peut attendre. » Sans titre, l'œuvre s'appelle « Sans titre » et le demande gentiment plus tard.

- Le clavier s'ouvre sur le titre.
- La couverture se dessine en même temps que le titre. La toucher ouvre six modèles et « Choisir une photo » (sélecteur du système, donc sans demander l'accès à toutes les photos).
- Toucher une ligne ouvre son champ sur place, sans changer de page.
- Le nom de plume reprend celui du compte, puis le dernier utilisé.
- « Commencer à écrire » (lilas) et « Enregistrer pour plus tard » restent fixés en bas ; la fiche défile dessous. Quand le clavier est ouvert, seul « Commencer à écrire » reste visible.
- La croix ferme tout de suite si rien n'est rempli. Sinon : « Garder ce projet ? », avec « Garder » et « Jeter ».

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

**Panneau Options.** Huit tuiles, dont quatre de couleur pour se repérer : Concentration noire, Objectif tilleul, Notes de l'œuvre lilas, Aperçu violet. En tout : objectif du jour, concentration, réglages d'écriture (police, taille, interligne, marges, jour ou nuit), historique, notes de l'œuvre, statistiques, infos, aperçu, exporter. Chaque tuile montre sa vraie valeur du moment. **Une fonction pas encore faite n'apparaît pas** : pas de tuile grise, pas de « bientôt ».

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
3. clavier du téléphone en français : accents, correction automatique, écriture glissée et dictée, sans lettre perdue ni doublée ;
4. sélectionner, couper, coller, annuler vingt fois ;
5. passer du clavier aux outils sans que la ligne bouge.

Si flutter_quill échoue, refaire avec fleather. Si les deux échouent, revenir voir le propriétaire avec les chiffres.

**Longs manuscrits.** Un seul chapitre est ouvert à la fois. Le nombre de mots des autres chapitres est gardé, pas recompté. Un manuscrit de 300 000 caractères doit donc se comporter comme un texte de 30 000.

Le moteur est caché derrière une seule classe, `MoteurTexte`, pour pouvoir en changer sans refaire l'écran.

## 7. Ne jamais perdre une phrase

1. **Le téléphone d'abord.** Le texte s'écrit dans la base du téléphone 0,6 seconde après la dernière touche, toutes les 3 secondes au plus tard pendant la frappe, et aussitôt qu'on change de chapitre, ouvre un panneau ou quitte.
2. **Un état honnête.** « Sur ce téléphone » : gardé ici, pas encore envoyé. « Envoi… ». « Enregistré » : le serveur l'a. « À renvoyer » : toucher explique pourquoi. Jamais « Enregistré » quand seul le téléphone l'a.
3. **Après une coupure** (batterie, plantage) : l'éditeur rouvre le même chapitre, à la même place. Au pire, trois secondes de frappe manquent.
4. **Sans réseau** : tout marche. Les envois attendent dans une file, avec un numéro unique, et repartent seuls.
5. **Deux appareils** : le serveur refuse déjà d'écraser une version plus récente (réponse 409, code `conflit`). L'application montre alors les deux textes et laisse choisir ou garder les deux.
6. **Historique.** Une version à la fin de chaque séance et avant toute restauration ou suppression. Restaurer crée une nouvelle version : on ne perd jamais l'actuelle.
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
| Carnet, notes d'une œuvre, objectifs | non | des tables à part du manuscrit |
| Export Word | oui | rien |
| Export PDF et EPUB | non | à faire dans l'application ou sur le serveur |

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
5. **Les options, une par une :** réglages d'écriture, concentration, objectifs et statistiques, historique, notes de l'œuvre et Carnet, aperçu, export.
6. **Relier au serveur**, après la sauvegarde de la base : compte, envoi, conflits, puis publication.

Cet ordre est une proposition. Le 28/12, il voulait commencer par l'espace Auteur ; le 29/12, il demande l'entrée, la bienvenue, puis l'accueil. Depuis, il demande de finir d'abord la maquette des cinq menus ([ORGANISATION.md](ORGANISATION.md), partie 11). Lui confirmer l'ordre avant de commencer.

Le reste du parcours du lecteur (page du livre, lecteur, Mes lectures) a son propre ordre dans [LECTURE.md](LECTURE.md), partie 11.

Tant que l'étape 6 n'est pas faite, l'application est un essai : les textes n'existent que sur le téléphone. L'écran doit le dire clairement (« Sur ce téléphone »), et l'auteur ne doit pas y écrire un vrai manuscrit sans copie.

**À télécharger pour l'étape 1**, avec l'accord du propriétaire : `Archivo[wdth,wght].ttf` (658 596 octets), `Literata[opsz,wght].ttf` (955 132), `Literata-Italic[opsz,wght].ttf` (902 728) et leurs licences OFL (8 777), soit 2,5 Mo, depuis google/fonts sur GitHub. Le moteur d'édition et ses dépendances (pub.dev, au moins 8 Mo) seront annoncés avec leur taille exacte au moment de l'essai. `sqlite3_flutter_libs` est abandonné : ne pas l'utiliser.

## 10. À décider par le propriétaire, une question à la fois

| Question | Quand | Proposition |
|---|---|---|
| L'application sur son téléphone, dans ce style, en commençant par l'entrée et l'accueil ? | quand les cinq menus sont redessinés et approuvés | oui |
| Combien d'œuvres sans abonnement ? | avant l'étape 6 | écrire librement, et ne compter que les œuvres publiées |
| Quelles listes pour genre et catégorie ? | avant l'étape 3 | genre : récit, poésie, conte, témoignage, recueil ; catégorie : foi, prière, méditation, louange, spiritualité |
| Quelles langues proposer ? | avant l'étape 3 | français d'abord, les autres selon ses auteurs |

## 11. Les contrôles

- `dart format`, `flutter analyze` sans remarque, `flutter test`.
- Images de référence, titres pièges, contrastes, tailles d'écran : [STYLE.md](STYLE.md), partie 10.
- Enregistrement : fermer de force l'application pendant la frappe, éteindre le réseau, remplir la mémoire du téléphone, changer l'heure. Le texte est toujours là, et l'état affiché est vrai.
- Lecteur d'écran : chaque bouton a un nom, et l'ordre de lecture suit l'écran.
- Vitesse sur le Redmi : ouverture sous 2 secondes, 95 % des images à temps en faisant défiler 200 œuvres.
- Règle du projet : tout nouveau garde-fou doit être vu échouer quand on retire son code. Ne jamais affaiblir un test.

## 12. Sources

Lues le 29/12/2026 : [flutter_quill](https://pub.dev/packages/flutter_quill), [fleather](https://pub.dev/packages/fleather), [sa lenteur signalée](https://github.com/fleather-editor/fleather/issues/244), [appflowy_editor](https://pub.dev/packages/appflowy_editor), [super_editor](https://pub.dev/packages/super_editor), [Archivo](https://github.com/google/fonts/tree/main/ofl/archivo), [Literata](https://github.com/google/fonts/tree/main/ofl/literata). Côté SŌZŌ : `backend/studio.py`, `backend/texte.py`, `backend/pro.py`, `backend/schema.sql`.

## 13. Ce que le propriétaire a ajouté le 29/12/2026, pas encore dessiné

Le résumé est dans [ORGANISATION.md](ORGANISATION.md), partie 5. Voici le détail proposé. Tout se fait avec les éléments qui existent déjà.

### 13.1 La fiche d'une œuvre

Son « espace d'édition ». En haut, la couverture en grand, le titre, le statut, le nombre de mots et la date. En bas, toujours visible, le bouton violet **Écrire** : il rouvre le bon chapitre à la dernière phrase écrite. Entre les deux, des tuiles comme celles du panneau Options : Chapitres, Couverture, Images, Mise en page, Informations, Aperçu, Publier. Une fois l'œuvre parue, « Publier » devient « Publier les modifications », et « Retirer quelque temps » apparaît.

Ce sont les deux modes demandés. **Écriture** : l'éditeur sombre, gardé tel quel. **Édition** : cette fiche et ses outils.

### 13.2 La couverture libre

- Une photo ou une illustration du téléphone, avec le sélecteur du système. Pincer l'agrandit, glisser la place.
- Titre, sous-titre et nom : montrés ou non, en haut, au milieu ou en bas, avec leurs caractères et leurs couleurs.
- Deux tailles visibles en même temps, l'écran entier et la vignette, car une couverture se choisit d'abord en petit.
- L'image d'origine et les réglages sont gardés : tout se modifie plus tard.
- Avant d'importer : « J'ai le droit d'utiliser cette image. »

### 13.3 Les images dans un chapitre

＋, puis Image : elle se pose sous le paragraphe. La toucher donne sa taille (petite, moyenne, bord à bord), sa place (gauche, centre, droite), sa légende, remplacer et retirer. Le texte ne passe jamais à côté d'une image : la ligne serait trop courte sur un téléphone.

### 13.4 Publier

Une courte liste dit ce qui manque (titre, couverture, genre, un chapitre au moins) et y mène en un toucher. Genre, catégories et mots-clés sont trois choses séparées. Puis l'aperçu, puis « Publier ». Quand une œuvre parue est modifiée, le lecteur garde sa place ([LECTURE.md](LECTURE.md), partie 7). Quand elle est retirée, ceux qui l'ont achetée la gardent.

### 13.5 Un texte court

Le même éditeur sombre, sans chapitres ni couverture. En haut, sa nature en pastilles : Pensée, Citation, Réflexion, Texte, Message. Une citation demande son auteur et sa source. Une image et un titre si l'on veut. À la fin, deux choix : **Garder** (brouillon, rangé dans Notes, « Mes publications ») ou **Publier dans Inspiration**, après l'avoir vu tel qu'il paraîtra. On l'ouvre depuis Plume ou depuis Notes : c'est le même écran.
