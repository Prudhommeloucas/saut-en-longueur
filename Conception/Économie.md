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
- **Sueur** : `2 répétitions / s × 2^(cage − 1)`, × 2 pendant les boosts de pastille ; le niveau n demande `4,5 × 1,00579^(n − 1)` (6 avant D-58) (× 2 par sous-zone, comme la cage).
- **Revenu d'un animal** : `2,45^(sous-zone − 1) × rang × mutation × taille` ([[Animaux]]).
- **Vente** : 20 × revenu par seconde.
- **Prix** (D-45, D-58) : paire p = `120 × 2,95^(p − 2) × remise(p)` ; cage c = `50 × 2,95^(c − 2) × remise(c)` ; enclos e = `80 × 13,2^(e − 2) × remise(e, 8, 15)` ; la remise du début (`Squat.remise`) vaut × 0,12 au 2e niveau, × 0,1 au 18e, puis s'efface jusqu'au 34e ([[Chaussures]], [[Entraînement]], [[Enclos]]).
- **Chaussures** : chances de mutation et de taille × `(1 + 0,15 × ln p)` (D-46, [[Chaussures]]).
- **Premières captures** garanties (2e animal, Doré, Grand, le plus rare, Cristal, Énorme, Flamme) : `Animaux.DEBUT` ([[Progression]]).
- **Hors ligne** : revenus de l'enclos pendant l'absence, 2 h au plus (12 h avec le passe).
- **Index** : chaque page de zone complète donne un coffre de 30 min de revenus et + 2 % de pièces et de sueur pour toujours (pas encore branché en jeu).

## Rythme obtenu

Joueur appliqué (3 anneaux par saut), temps de jeu sans le hors ligne, d'après le modèle recalé sur une mesure en jeu (T-308, D-58 ; occasionnel, AFK et joueur sans anneau dans [[Progression]]) :

| Étape | Temps de jeu cumulé |
| --- | --- |
| Premiers achats (cage 5 kg, Baskets, enclos Bois II) | 15 à 45 s |
| Sous-zone 1-2 | 1 min 45 |
| Zone 2 | 4 min 05 |
| Zone 3 | 7 min 15 |
| Zone 5 | 15 min |
| Zone 7 | 24 min |
| Zone 10 | 50 min |
| Zone 15 | 2 h 22 |
| Zone 20 | 5 h 09 |
| Fin (20-3) | 5 h 40 (occasionnel : 8 h, AFK : 13 h 15 ; sans aucun anneau : 11 h 50) |

Pendant les 25 premières minutes, jamais plus de 1 min 15 sans achat ; pendant la première heure, jamais plus de 3 min.

## Méthode d'équilibrage

- `outils/equilibrage/progression.luau` (T-610, recalé à T-308) : modèle de tout le jeu, avec joueurs automatiques, lancé dans Studio (execute_luau, contexte Edit). Il donne les tables de [[Progression]] ; on le relance après chaque changement d'une valeur de `Config`. Ses durées (un saut ≈ 15,7 s, 75 % du temps utile) viennent de la mesure de T-308. `progression.py` (T-104 à 2026-12-09) n'est plus tenu à jour.
- `outils/equilibrage/joueur_auto.luau` (T-308) : joueur automatique qui joue la **vraie** partie dans une partie de test de la copie personnelle (mode fictif), par les mêmes événements réseau que l'interface : squat et pastilles, sauts par le bouton Auto, enclos rempli des meilleurs animaux, achat le moins cher. Il relève chaque achat, chaque nouvelle sous-zone, chaque capture et toute hausse d'argent anormale. Mode d'emploi en tête du fichier. C'est lui qui a montré que le jeu allait 40 % moins vite que le modèle, et qui a trouvé le trou entre les sous-zones 3-2 et 3-3 ([[Saut]]).
- Pour comparer le modèle au bot : profil `bot` du modèle (aucun anneau, toutes les pastilles) (les mesures de T-308 ont été faites avec `NIVEAUX_ENCLOS = 7` : les 26 niveaux sont en jeu depuis T-409).
- Les outils de l'ancien jeu (`simulation.luau`, `tableur.py`) sont retirés à T-308 : le joueur automatique les remplace.

## Grands nombres

- Les nombres montent très haut (revenus de 10²² dollars par seconde en fin de jeu, prix jusqu'à 10²⁹) : affichage abrégé partout, avec un seul module de formatage (`src/shared/Util/Nombres.luau`) et les abréviations anglaises dans toutes les langues (D-30) : K, M, B, T (10¹²), Qa (10¹⁵), Qi (10¹⁸), Sx (10²¹), Sp (10²⁴), Oc (10²⁷). Dollars en NumberValue (D-28).
- Les classements ordonnés de Roblox n'acceptent que des entiers : stocker un logarithme pour les très grandes valeurs. En jeu (T-504) : record en centimètres (`Nombres.cleDistance`), revenu en log10(1 + revenu) × 10⁹ (`Nombres.cleGrand`), voir [[Sauvegarde]].
- **Vérifié le 2026-12-15** (P2, suite de T-308) : un profil avec 1,8 × 10²⁹ pièces, 10³⁶ et 10³⁰⁰ ressort du vrai DataStore identique au chiffre près (JSON en double précision) ; affichage : 63 Oc, 1 Ud (10³⁶), 1 Vg (10⁶³), puis aa, ab… L'infini s'affiche « ∞ » (il faisait planter `Nombres.abreger`) ; il ne doit jamais être sauvegardé : le DataStore l'écrit comme un objet `{t = "numeric", v = "inf"}` et non comme un nombre.

## À surveiller

- Les multiplicateurs se multiplient entre eux (mutation × taille × passes × chance du serveur). Chaque nouveau multiplicateur entre dans la simulation avant d'entrer dans le jeu.
