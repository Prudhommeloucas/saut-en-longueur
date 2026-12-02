# Économie

Monnaie, formules et rythme visé. Voir [[Boucles de gameplay]]. Toutes les valeurs sont des points de départ : elles vivent dans `src/shared/Config/` et se règlent par simulation puis en jouant.

## Une seule monnaie : les pièces

| On les gagne | On les dépense |
| --- | --- |
| Revenus de l'[[Enclos]], à la seconde et hors ligne | [[Chaussures]] |
| Vente d'animaux | Charges de squat ([[Entraînement]]) |
| Pages complètes de l'index ([[Animaux]]) | Places d'enclos |

Des lots de pièces s'achètent en Robux, avec des montants calculés selon la progression du joueur ([[Monétisation]]).

## Formules

- **Distance** : `portée (niveau de squat) × qualité de la jauge` ([[Saut]]).
- **Revenu d'un animal** : `revenu de l'espèce × mutation × taille` ([[Animaux]]).
- **Vente** : environ 20 × revenu par seconde.
- **Prix** : chaque paire de chaussures coûte de 5 à 10 fois la précédente ; chaque charge environ 6 fois la précédente ; chaque amélioration d'enclos environ 5 fois la précédente (250 pour Bois II jusqu'à 1,5 M pour Rubis, [[Enclos]]).

## Rythme visé

| Étape | Temps de jeu cumulé |
| --- | --- |
| Deuxième paire de chaussures | 1 min |
| Sous-zone 3 de la zone 1 | 5 min |
| Zone 2 | 10 à 15 min |
| Zone 3 | 45 min |
| Zone 4 | 2 h |
| Zone 5 | 5 h |

À vérifier par simulation, puis en jouant avec un compte neuf.

## Méthode d'équilibrage

Les outils de l'ancien projet sont gardés dans `outils/` et seront adaptés au nouveau jeu :

- `outils/equilibrage/simulation.luau` : se lance dans Studio avec les vrais modules de `Config` et fait jouer un joueur automatique (squats, sauts, achats). Il renvoie un JSON.
- `outils/equilibrage/tableur.py` : en tire un classeur `.xlsx` et une courbe de progression. Il se lance avec le Python de Blender par `outils/blender/lanceur_blender.py`.

Ce qu'il faut simuler en premier : le temps pour atteindre chaque sous-zone, le revenu de l'enclos à chaque étape, l'attente entre deux achats.

## Grands nombres

- Les revenus montent vite : affichage abrégé partout (1,2 K, 3,4 M, 5,6 Md, puis notation en lettres), avec un seul module de formatage. L'ancien `src/shared/Util/Nombres.luau` le fait peut-être déjà.
- Les classements ordonnés de Roblox n'acceptent que des entiers : stocker un logarithme pour les très grandes valeurs.

## À surveiller

- Les multiplicateurs se multiplient entre eux (mutation × taille × passes × chance du serveur). Chaque nouveau multiplicateur entre dans la simulation avant d'entrer dans le jeu.
