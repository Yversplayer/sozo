# Améliorations de l'application

La méthode demandée par le propriétaire le 31/12/2026, et la liste de toutes les analyses. Le dépôt est public : aucun secret, aucune faille, aucun nom ici.

## Qui fait quoi

- **La fenêtre des améliorations** reçoit les idées. Elle lit tout (code, documents, journal), pose les questions, dessine s'il le faut, et écrit une fiche. Elle ne change rien au projet.
- **La fenêtre de l'application** est la seule à écrire : code, documents, GitHub.
- **Le propriétaire** décide, seul, de garder ou non.

## Le chemin d'une amélioration

1. **La fiche** : ce que la personne veut, où, pourquoi, comment on saura que c'est réussi.
2. **Le code**, dans l'application actuelle. Rien n'est retiré, l'apparence ne change pas sans accord.
3. **Les essais** : tous ceux d'avant, plus ceux de la nouveauté ; cinq tailles d'écran, textes à 200 % ; chaque bouton touché un par un (`test/toucher_test.dart`) ; la nuit ; l'enregistrement après une fermeture forcée. On regarde aussi si le reste de l'application a bougé.
4. **Le débat à cinq**. Chacun lit le code et les images, donne son avis seul, puis répond aux autres.
   - **L'auteur** : écrit chaque jour sur un petit téléphone.
   - **Le gardien du style** : la direction artistique, peu de mots, le ton, la foi.
   - **La voix des plus gênés** : vue faible, gros caractères, petit écran, première fois.
   - **Le technicien** : textes jamais perdus, vitesse, mémoire, pannes.
   - **Le contradicteur** : est-ce utile ? est-ce trop chargé ? que se passe-t-il si on l'enlève ?
5. **Corriger, essayer, débattre encore**, trois tours au plus. C'est acceptable quand personne ne bloque avec une raison vérifiée et que la moyenne atteint 4 sur 5. Un désaccord qui reste est écrit tel quel.
6. **L'analyse**, dans la liste plus bas.
7. **La décision du propriétaire** : garder, changer ou retirer.
8. **GitHub**, seulement si c'est gardé, avec les documents mis à jour. Seuls `mobile/` et `docs/` partent. Ce qui touche au site (`app/`, `admin/`, `backend/`) le mettrait en ligne : cela se demande à part.

Un avis d'agent n'est pas l'avis d'un vrai lecteur : il aide à décider, il ne remplace pas un essai avec de vraies personnes.

## Les analyses

| N° | Amélioration | Essais sur le PC | Débat | Téléphone | Décision |
|---|---|---|---|---|---|
| 1 | Options d'écriture | 186 essais, chaque bouton touché ; tous passent | 3,9 puis 4,4 sur 5 ; personne ne bloque | à faire | **Gardée le 31/12/2026** (« Je les garde ») |

### N° 1 : les options d'écriture (31/12/2026)

**Ce que c'est.** Le bouton « ••• » de l'éditeur ouvre quatre tuiles : réglages d'écriture (page claire ou nuit, trois tailles, deux caractères), concentration, objectif du jour, statistiques.

**Les notes**

| | 1er tour | 2e tour |
|---|---|---|
| L'auteur | 3,5 | 4,5 |
| Le gardien du style | 4,5 | 4,5 |
| La voix des plus gênés | 4 | 4,5 |
| Le technicien | 4 | 4,5 |
| Le contradicteur | 3,5 | 4 |
| **Moyenne** | **3,9** | **4,4** |

Au premier tour, option par option : réglages 4,1 ; concentration 3,7 ; objectif 3,4 ; statistiques 4,0.

**Trouvé avant le débat, par les essais**
- Une annulation faite en dernier n'était enregistrée qu'en quittant la page. Corrigé.

**Trouvé par le débat, et corrigé**
1. Couper 300 mots puis les coller ailleurs comptait 300 mots écrits. Le compte du jour est maintenant un vrai solde.
2. Un jour où l'on corrige sans ajouter de mots cassait la suite de jours. Il compte.
3. En concentration, « Pas enregistré » ne se voyait pas. Il s'affiche à côté de la croix.
4. Sur un petit écran, clavier ouvert, il ne se voyait pas non plus. Un message le dit.
5. Après les options, il fallait retoucher le texte pour écrire. Le clavier revient au même endroit.
6. « Page claire, normale » ne se comprenait pas : « Claire, taille normale ».
7. Sur un très petit écran avec de très gros caractères, « Concentration » allait se couper en deux.
8. En concentration, la ligne écrite pouvait être à l'étroit sur un petit écran.
9. Changer la taille au milieu d'un chapitre montrait un autre passage. On reste à peu près au même endroit.
10. La vibration prévue quand l'objectif est atteint manquait. Elle vient une fois par jour.
11. Chaque enregistrement écrivait deux fois l'état dans le téléphone. Une seule fois suffit.
12. À 200 %, les intitulés du panneau « Écriture » écrasaient les boutons.

**Laissé tel quel, en le sachant**
- Supprimer 500 vieux mots puis en écrire 300 affiche 0 mot de plus. C'est exact, mais cela peut décourager.
- La barre vide de l'objectif est pâle. Elle est la même que dans Mes œuvres, déjà approuvée, et le chiffre est écrit à côté.
- « Nets » : quatre voix pour garder le mot, une pour « Simple ».

**Décision du propriétaire, le 31/12/2026 : gardées, telles quelles.**

**Deux points ouverts, à lui demander un par un**
- **La nuit, les panneaux restent crème**, comme sur la maquette. L'auteur et la voix des plus gênés les trouvent éblouissants au lit.
- **L'objectif de départ est de 800 mots**, comme sur la maquette. Pour 800 : le style et le technicien. Pour 500 : l'auteur. Pour 200 : les plus gênés et le contradicteur.

**Pas vérifié** : le vrai clavier, la vitesse et la vibration sur le téléphone ; un chapitre de dix mille mots ; le lecteur d'écran.
