# Animaux

Ce qu'on attrape en atterrissant. Les animaux vont dans le sac à dos, puis dans l'[[Enclos]] où ils rapportent des pièces. Voir [[Chaussures]], [[Map]] et [[Effets visuels]].

## Répartition

- **Huit animaux par zone** : trois dans la sous-zone 1, deux dans la sous-zone 2, trois dans la sous-zone 3, rangés du moins rare au plus rare.
- **Un animal secret** de plus dans chaque sous-zone 3, très rare.
- Chaque espèce a un **revenu de base par seconde**. Il augmente avec le rang dans la zone, puis d'une zone à l'autre.
- Les espèces de chaque zone vont avec son biome. La liste est à écrire par l'utilisateur ; l'exemple ci-dessous sert seulement à fixer la forme.

| Sous-zone | Rang | Rareté | Exemple (plaine) |
| --- | --- | --- | --- |
| 1 | 1, 2, 3 | Commun, Commun, Peu commun | Poussin, lapin, mouton |
| 2 | 4, 5 | Peu commun, Rare | Cochon, vache |
| 3 | 6, 7, 8 | Rare, Épique, Légendaire | Âne, cheval, cerf |
| 3 (secret) | — | Secret | À inventer |

À partir de la zone 3, le rang 8 devient Mythique. Raretés dans l'ordre : Commun, Peu commun, Rare, Épique, Légendaire, Mythique, Secret.

## Tirage

Fait par le serveur à l'atterrissage, en trois tirages indépendants.

1. **L'espèce**, parmi celles de la sous-zone que permettent les [[Chaussures]]. Chances de base : 75 %, 20 %, 5 % dans les sous-zones à trois animaux ; 80 %, 20 % dans la sous-zone 2 ; 0,1 % pour le secret de la sous-zone 3.
2. **La mutation** (une au plus).
3. **La taille**.

Les noms sont fixés ([[Décisions]], D-18) ; les chances et valeurs sont des valeurs de départ, à régler par simulation ([[Économie]]). Les noms sont les nôtres : chaque mutation est d'abord un **effet visuel** ([[Effets visuels]]).

| Mutation | Chance | Valeur |
| --- | --- | --- |
| Doré | 10 % | × 1,5 |
| Cristal | 3 % | × 3 |
| Flamme | 1 % | × 5 |
| Foudre | 0,3 % | × 10 |
| Galaxie | 0,05 % | × 25 |

| Taille | Chance | Valeur | Échelle du modèle |
| --- | --- | --- | --- |
| Normale | le reste | × 1 | × 1 |
| Grand | 15 % | × 1,5 | × 1,3 |
| Énorme | 3 % | × 2,5 | × 1,7 |
| Géant | 0,8 % | × 4 | × 2,2 |
| Colossal | 0,15 % | × 8 | × 3 |
| Titan | 0,02 % | × 20 | × 4 |

`revenu par seconde = revenu de l'espèce × mutation × taille`

**Saut chanceux** (Robux) : mutation garantie (au moins Doré) et chances des tailles × 10 pour ce saut ([[Monétisation]]). Comme c'est un tirage payant, ses chances sont affichées avant l'achat.

## Index

- Deux onglets : **Zones** et **Limités** (animaux d'événement et d'œufs payants).
- Une page par zone : l'image du biome et le pourcentage complété à gauche, la grille des huit animaux (et du secret) au centre, une barre « 4 / 8 », la récompense à droite. En bas : le total débloqué sur tout le jeu.
- Chaque case porte la couleur de sa rareté. Un animal pas encore attrapé apparaît en silhouette noire avec « ??? ».
- **Récompense d'une zone complète** : une traînée pour les chaussures, aux couleurs du biome, avec un petit bonus permanent (par exemple + 0,5 % d'expérience de squat). Elle reste « verrouillée » tant que la page n'est pas complète.

## Œufs payants (plus tard)

Œufs en Robux avec des animaux exclusifs, comme les œufs d'événement des références. Le nom, le contenu et l'apparence restent à inventer. Chances toujours affichées, et rien n'est proposé là où `PolicyService` interdit les tirages payants ([[Monétisation]]).

## Apparence

Chaque animal est un assemblage de quelques cubes : corps, tête, pattes, oreilles ou cornes, deux yeux. Il se reconnaît à sa silhouette et à ses couleurs. Ses mouvements (petits bonds, rotation sur place, joie à la capture) sont faits par le code ([[Animations]], [[Direction artistique]]).
