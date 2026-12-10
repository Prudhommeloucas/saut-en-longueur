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

Le détail, les tables et le rythme sont dans [[Progression]] (T-104, refaits pour 20 zones à T-106, puis de zéro le 2026-12-09, D-43).

- **Distance** : `puissance choisie × 0,5` studs, la jauge n'y ajoute rien (D-27) ; puissance = 40 + 1 par niveau de squat ([[Saut]], [[Entraînement]]).
- **Sueur** : `2 répétitions / s × 2^(cage − 1)`, × 2 pendant les boosts de pastille ; le niveau n demande `6 × 1,00579^(n − 1)` (× 2 par sous-zone, comme la cage).
- **Revenu d'un animal** : `2,45^(sous-zone − 1) × rang × mutation × taille` ([[Animaux]]).
- **Vente** : 20 × revenu par seconde.
- **Prix** (D-45) : paire p = `120 × 3^(p − 2) × remise(p)` ; cage c = `50 × 3^(c − 2) × remise(c)` ; enclos e = `80 × 13,2^(e − 2) × remise(e, 8, 15)` ; la remise du début (`Squat.remise`) vaut × 0,12 au 2e niveau, × 0,1 au 18e, puis s'efface jusqu'au 34e ([[Chaussures]], [[Entraînement]], [[Enclos]]).
- **Chaussures** : chances de mutation et de taille × `(1 + 0,15 × ln p)` (D-46, [[Chaussures]]).
- **Premières captures** garanties (2e animal, Doré, Grand, le plus rare, Cristal, Énorme, Flamme) : `Animaux.DEBUT` ([[Progression]]).
- **Hors ligne** : revenus de l'enclos pendant l'absence, 2 h au plus (12 h avec le passe).
- **Index** : chaque page de zone complète donne un coffre de 30 min de revenus et + 2 % de pièces et de sueur pour toujours (pas encore branché en jeu).

## Rythme obtenu

Joueur appliqué, temps de jeu sans le hors ligne (le modèle donne aussi un joueur occasionnel et un joueur AFK, [[Progression]]) :

| Étape | Temps de jeu cumulé |
| --- | --- |
| Premier achat (cage 5 kg) | 45 s |
| Deuxième paire de chaussures | 1 min 35 |
| Sous-zone 1-2 | 2 min 47 |
| Zone 2 | 7 min 30 |
| Zone 3 | 15 min |
| Zone 5 | 41 min |
| Zone 10 | 4 h 09 |
| Zone 15 | 19 h 30 |
| Zone 20 | 111 h |
| Fin (20-3) | 143 h (occasionnel : 247 h, AFK : 460 h) |

Pendant les 15 premières minutes, jamais plus de 1 min 35 sans achat ; pendant la première heure, jamais plus de 5 min. À vérifier en jouant avec un compte neuf (T-308).

## Méthode d'équilibrage

- `outils/equilibrage/progression.py` (T-104, T-106, refait le 2026-12-09 sur les vraies règles : D-40, D-41, durée réelle d'un saut, captures garanties) : modèle de tout le jeu en Python (bibliothèque standard), avec joueurs automatiques. Il donne les tables de [[Progression]] ; on le relance après chaque changement d'une valeur de `Config`.
- Les outils de l'ancien projet restent dans `outils/` : `simulation.luau` (joueur automatique dans Studio, avec les vrais modules de `Config`) et `tableur.py` (classeur `.xlsx` et courbe). Ils seront adaptés au nouveau jeu à T-308 pour vérifier le code réel contre le modèle. Depuis le retrait de l'ancien saut (2026-12-03), `simulation.luau` ne tourne plus : il lisait `Saut.portee` et `APPEL_QUALITES`.

## Grands nombres

- Les nombres montent très haut (revenus de 10²² dollars par seconde en fin de jeu, prix jusqu'à 10²⁹) : affichage abrégé partout, avec un seul module de formatage (`src/shared/Util/Nombres.luau`) et les abréviations anglaises dans toutes les langues (D-30) : K, M, B, T (10¹²), Qa (10¹⁵), Qi (10¹⁸), Sx (10²¹), Sp (10²⁴), Oc (10²⁷). Dollars en NumberValue (D-28).
- Les classements ordonnés de Roblox n'acceptent que des entiers : stocker un logarithme pour les très grandes valeurs. En jeu (T-504) : record en centimètres (`Nombres.cleDistance`), revenu en log10(1 + revenu) × 10⁹ (`Nombres.cleGrand`), voir [[Sauvegarde]].

## À surveiller

- Les multiplicateurs se multiplient entre eux (mutation × taille × passes × chance du serveur). Chaque nouveau multiplicateur entre dans la simulation avant d'entrer dans le jeu.
