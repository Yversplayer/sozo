# Le logo de SŌZŌ

> **Logo officiel de SŌZŌ, choisi par le propriétaire le 29/12/2026.** Il sera l'icône de l'application sur les téléphones. Il n'est encore posé nulle part. Le site garde son logo actuel tant que le propriétaire ne demande pas de le changer.

![Le logo](presentation.webp)

## Ce que c'est

Un carré entièrement noir, un ovale et une vague violets, une plume de verre blanc. La tige de la plume sort de l'ovale et trace la vague.

| Élément | Valeur |
|---|---|
| Noir | `#000000`, partout, sans dégradé |
| Violet | de `#AD1FB5` en haut à `#9C13A2` en bas : le violet de l'application (`#900F95`), un peu éclairci pour rester visible sur le noir |
| Blanc de la plume | blanc pur, transparent : environ 10 % au centre, la moitié au plus du côté opposé à la lumière, comme dans une goutte d'eau |
| Contour de la plume | blanc, fin : 6 pour 1024 en grand |
| Coins | 17 % du côté. Les téléphones appliquent ensuite leur propre découpe |

## Les fichiers

| Fichier | Pour quoi |
|---|---|
| `sozo-icone-1024.png`, `sozo-icone.svg` | montrer le logo, coins arrondis déjà faits |
| `sozo-marque-violet.svg`, `-noir.svg`, `-blanc.svg` | le dessin seul, d'une couleur, pour un document ou un fond clair |
| `ios/` | les 15 tailles de l'iPhone et de l'iPad, aux noms attendus par Flutter (`ios/Runner/Assets.xcassets/AppIcon.appiconset/`). Carrés pleins, sans transparence |
| `android/res/` | à fusionner avec `android/app/src/main/res/` : icône simple, icône en calques, version d'une couleur (icônes à thème d'Android 13) et icône de notification `ic_stat_sozo` |
| `android/play-store-512.png` | la fiche du Play Store |
| `calques/` | le même logo en trois images transparentes de 832 × 832. L'introduction de l'application les fait paraître l'une après l'autre. Empilées, `ovale`, puis `vague`, puis `plume` redonnent le logo |
| `source/` | le dessin et la fabrique : `node fabrique.mjs` refait tout |

## Les règles

1. **Une taille, un réglage.** Plus l'icône s'affiche petite, plus le contour épaissit et plus la plume s'éclaire. Ne jamais réduire la grande image : prendre le fichier de la bonne taille, ou demander la taille à `logo.mjs`.
2. Autour du logo, laisser vide au moins un dixième de sa largeur.
3. Jamais plus petit que 24 pixels pour l'icône, 12 millimètres imprimée.
4. Ne pas changer les couleurs, ne pas remplir la plume de blanc, ne pas incliner, ne pas ajouter d'ombre dans l'icône.

## Avant la sortie

Avant de publier dans une boutique ou de déposer la marque, faire vérifier qu'aucun logo trop proche n'existe déjà. Cette recherche n'a pas été faite.

## Les contrôles faits

37 images : dimensions, transparence, centrage et coins justes. L'icône n'a pas encore été vue sur un vrai téléphone. Sous Android, le dessin tient dans un rayon de 29,7 pour 33 permis : aucune découpe (ronde, carrée, goutte) ne le touche. Contrastes : violet sur noir 3,0 à 3,6 ; contour sur violet 4,6 à 6,9.
