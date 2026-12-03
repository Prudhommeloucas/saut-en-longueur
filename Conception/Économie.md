# Économie

Monnaie, formules et rythme visé. Voir [[Boucles de gameplay]]. Toutes les valeurs sont des points de départ : elles vivent dans `src/shared/Config/` et se règlent par simulation puis en jouant.

## Une seule monnaie : les dollars

Affichée « $1,2 K » depuis D-34 ; « pièces » dans les notes et le code désigne la même monnaie.

| On les gagne | On les dépense |
| --- | --- |
| Revenus de l'[[Enclos]], à la seconde et hors ligne | [[Chaussures]] |
| Vente d'animaux | Niveaux de la cage à squat ([[Entraînement]]) |
| Pages complètes de l'index ([[Animaux]]) | Places d'enclos |

Des lots de pièces s'achètent en Robux, avec des montants calculés selon la progression du joueur ([[Monétisation]]).

## Formules

Le détail, les tables et le rythme sont dans [[Progression]] (T-104, refaits pour 20 zones à T-106).

- **Distance** : `puissance choisie × 0,5` studs, la jauge n'y ajoute rien (D-27) ; puissance = 40 + 1 par niveau de squat ([[Saut]], [[Entraînement]]).
- **Sueur** : `2 répétitions / s × 2^(cage − 1)`, × 2 pendant les boosts de pastille ; le niveau n demande `6 × 1,0065^(n − 1)`.
- **Revenu d'un animal** : `2,45^(sous-zone − 1) × rang × mutation × taille` ([[Animaux]]).
- **Vente** : 20 × revenu par seconde.
- **Prix** : paire p = `160 × 2,92^(p − 2)` ; cage c = `650 × 2,9^(c − 2)` ; enclos e = `150 × 11,2^(e − 2)` ([[Chaussures]], [[Entraînement]], [[Enclos]]).
- **Hors ligne** : revenus de l'enclos pendant l'absence, 2 h au plus (12 h avec le passe).
- **Index** : chaque page de zone complète donne un coffre de 30 min de revenus et + 2 % de pièces et de sueur pour toujours.

## Rythme obtenu

Joueur appliqué, temps de jeu sans le hors ligne (le modèle donne aussi un joueur occasionnel et un joueur AFK, [[Progression]]) :

| Étape | Temps de jeu cumulé |
| --- | --- |
| Deuxième paire de chaussures | 1 min 20 |
| Sous-zone 1-3 | 8 min |
| Zone 2 | 13 min |
| Zone 3 | 30 min |
| Zone 5 | 1 h 21 |
| Zone 10 | 7 h |
| Zone 13 | 16 h |
| Zone 15 | 28 h |
| Zone 18 | 63 h |
| Zone 20 | 113 h |
| Fin (20-3) | 137 h (AFK : 180 h) |

Pendant la première heure, jamais plus de 5 min sans achat. À vérifier en jouant avec un compte neuf (T-308).

## Méthode d'équilibrage

- `outils/equilibrage/progression.py` (T-104, T-106) : modèle de tout le jeu en Python (bibliothèque standard), avec joueurs automatiques. Il donne les tables de [[Progression]] ; on le relance après chaque changement d'une valeur de `Config`.
- Les outils de l'ancien projet restent dans `outils/` : `simulation.luau` (joueur automatique dans Studio, avec les vrais modules de `Config`) et `tableur.py` (classeur `.xlsx` et courbe). Ils seront adaptés au nouveau jeu à T-308 pour vérifier le code réel contre le modèle. Depuis le retrait de l'ancien saut (2026-12-03), `simulation.luau` ne tourne plus : il lisait `Saut.portee` et `APPEL_QUALITES`.

## Grands nombres

- Les nombres montent très haut (revenus de 10²² dollars par seconde en fin de jeu, prix jusqu'à 10²⁹) : affichage abrégé partout, avec un seul module de formatage (`src/shared/Util/Nombres.luau`) et les abréviations anglaises dans toutes les langues (D-30) : K, M, B, T (10¹²), Qa (10¹⁵), Qi (10¹⁸), Sx (10²¹), Sp (10²⁴), Oc (10²⁷). Dollars en NumberValue (D-28).
- Les classements ordonnés de Roblox n'acceptent que des entiers : stocker un logarithme pour les très grandes valeurs.

## À surveiller

- Les multiplicateurs se multiplient entre eux (mutation × taille × passes × chance du serveur). Chaque nouveau multiplicateur entre dans la simulation avant d'entrer dans le jeu.
