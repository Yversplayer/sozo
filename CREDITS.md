# Sōzō — crédits et statut du brouillon

## Identité
Palette (bordeaux #6B0F1A, blanc cassé #F8F5EB, or #D4AF37), logo à la plume
et devise repris des maquettes fournies par le propriétaire (13/10/2026).
Logo vectoriel : Cormorant Garamond 600 (licence SIL OFL), plume dessinée à la main.

## Photos
Toutes les photos de `images/` viennent de StockSnap et du répertoire photo
WordPress, via l'API publique Openverse, sous licence **CC0** (domaine public,
usage commercial autorisé, sans attribution obligatoire). Elles illustrent :
aucune ne représente un auteur, un lecteur ou un livre réel.
Résolution limitée à 960 px de large pour la plupart : à remplacer
(Higgsfield ou photos propres) avant une mise en ligne.

## Maquette et logo de l'application Flutter
`docs/maquettes/` : les photos sont celles de `images/` (CC0). Celle de l'accueil
vient de `images/lecteur-livre-rouge.webp` : livre recoloré en violet, fond
assombri, visage non retouché. Les images de l'entrée (croix, eau, lumière) et
le logo (`docs/logo/`) ont été dessinés pour SŌZŌ. Polices : Archivo et Literata
(licence SIL OFL), chargées depuis Google Fonts dans la maquette seulement.
Livres, auteurs, prix, chiffres et avis des images sont inventés, comme les personnes et
les textes du fil d'Inspiration ; son témoignage porte la mention « Exemple ». Les
versets sont lus dans `app/bible/`.

**Les citations de personnalités sont vraies**, chacune relue à la source le 29/12/2026.
Une phrase dont la source n'a pas été trouvée n'est pas utilisée.

| Personne | Œuvre | Relue sur |
|---|---|---|
| Augustin | *Les Confessions*, I, 1, traduction Moreau, 1864 (la phrase entière dans l'application) | Wikisource |
| Pascal | *Pensées* : « Le cœur a ses raisons… » dans la maquette, « C'est le cœur qui sent Dieu… » dans l'application | Wikisource (Hachette, 1871, article 24), le 30/12/2026 |
| La Fontaine | *Le Lion et le Rat* | Wikisource |
| Victor Hugo | *Les Châtiments* dans la maquette ; *Les Misérables*, IV, 5, 4, dans l'application | Wikisource, le 30/12/2026 |
| Thérèse de Lisieux | *Pourquoi je t'aime, ô Marie !*, mai 1897 | Wikisource |
| Thérèse de Lisieux | *Histoire d'une âme*, chapitre 10, dans l'application | Wikisource, le 30/12/2026 |
| Simone Weil | *La Pesanteur et la Grâce* | Wikisource |
| Charles de Foucauld | biographie du Vatican, béatification de 2005 | vatican.va |
| Pape François | *Evangelii gaudium*, n° 86, 2013 : texte protégé, une seule phrase courte, avec sa source | vatican.va |

**Trois portraits**, du domaine public, pris sur Wikimedia Commons (852 Ko en tout, réduits
ensuite) et passés en deux encres. Le crédit est aussi écrit sur la page de chaque personne.

| Personne | Auteur du portrait | Fichier sur Commons |
|---|---|---|
| Augustin | Philippe de Champaigne (1602-1674), LACMA | `Saint Augustine by Philippe de Champaigne.jpg` |
| Victor Hugo | Étienne Carjat, 1876 | `Victor Hugo by Étienne Carjat 1876 - full.jpg` |
| Charles de Foucauld | anonyme, vers 1910 | `Charles de Foucauld in hat.jpg` |

Les autres personnalités n'ont pas de portrait : aucun aux droits assez sûrs.

## Données
**Catalogue d'exemple de l'application** (`backend/tools/demo.json`, écrit par
`demo_catalogue.py`, 18/10/2026) : 12 auteurs et 14 livres de foi chrétienne,
tous INVENTÉS, textes originaux. Les versets cités sont lus dans la Bible
Louis Segond 1910 intégrée (domaine public), jamais recopiés à la main.
Chaque livre porte l'étiquette « Exemple » et ne se vend pas.

**Vitrine de la landing** (`app/data.js`, figée) : livres, auteurs, prix, dates, achats et lecteurs sont fictifs, sauf
« Croix de bois, Actes de foi » (Nawezi N.), dont le titre, les chapitres et
les premières lignes viennent des maquettes du propriétaire. Le recueil
personnel « Sōzō » n'est PAS dans le catalogue : il inspire, il n'est pas publié.
Aucun serveur, aucun paiement : les achats affichent un récapitulatif réel
et un bouton « Payer » désactivé.

## Bible
`app/bible/` : Bible Louis Segond 1910 (domaine public), source getbible.net
(« ls1910 »), découpée en un fichier par livre (4,4 Mo au total).

## Langue française
`app/langue/lexique.txt` : dérivé du lexique des formes fléchies de Grammalecte
v7.7 (Olivier R., Dicollecte) — licence MPL 2.0. 476 088 formes, étiquettes
grammaticales réduites, lemmes et fréquences.
`app/langue/synonymes.txt` : dérivé du thésaurus myThes 2.3 (Frédéric Labbé,
Dicollecte) — licence LGPL 2.1 ou ultérieure.
