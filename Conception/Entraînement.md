# Entraînement

Les squats remplacent la barre de traction des références. Ils donnent la puissance maximale du [[Saut]]. Voir [[Économie]] et [[HUD]].

## Le poste de squat

- Une **cage à squat** à l'avant de chaque enclos ([[Map]]). Le joueur s'y place et fait des squats.
- **Répétitions automatiques** : une toutes les 0,5 s, même sans rien faire. On peut donc laisser son personnage s'entraîner.
- **Pastille** (petit jeu de réflexe) : toutes les 4 à 6 s, un cercle apparaît à l'écran pendant 2 s. Le toucher **double la vitesse des répétitions pendant 2,5 s**. Dix pastilles de suite sans en rater : « En feu ! », × 2,5 au lieu de × 2 jusqu'à la première ratée. Un joueur qui les touche presque toutes va environ 1,5 fois plus vite ; l'absence n'est pas punie.
- Pendant l'entraînement, en bas au centre : la barre de niveau (« Niveau 412 — 1,3 K / 2 K 💧 ») et un bouton « Arrêter ». Chaque répétition fait flotter « +X 💧 » au-dessus du joueur.

## Sueur, niveaux et puissance

L'unité de la barre est la **sueur** (icône : une goutte bleue ; en anglais *Sweat*). Chaque répétition en donne ; la barre pleine fait monter le **niveau de squat**.

- **Chaque niveau donne + 1 de puissance**, quel que soit le niveau. Puissance = 20 + niveau − 1 ; 1 point de puissance = 1 stud de saut ([[Saut]]). C'est le nombre affiché dans le HUD à côté de l'icône de puissance.
- **Chaque niveau demande 1,5 % de sueur de plus** que le précédent : 10 pour le niveau 1, 44 au niveau 100, 17 K au niveau 500, 29 M au niveau 1 000, près de 1 000 Md au niveau 1 700.
- Une sous-zone fait 60 studs : il faut 60 niveaux pour passer à la suivante. Le détail et les raisons sont dans [[Progression]].

## La cage à squat

Elle s'améliore en pièces, **sur place** : un panneau flotte au-dessus de la cage, avec le prix du niveau suivant et la sueur par répétition qu'il donne. Le toucher l'achète. **Chaque niveau double la sueur par répétition** du précédent.

Trente niveaux, un par sous-zone. À chaque niveau, une nouvelle **charge** sur la barre, de plus en plus absurde, pour qu'on voie de loin qui est avancé ; tous les cinq niveaux, la **cage elle-même** change de matière (comme les clôtures de l'[[Enclos]]). Les seize charges de T-103 (P2, validées par Loucas) sont gardées dans leur ordre ; quatorze sont ajoutées à T-104 (en italique).

| Niveau | Charge | Sueur / rép. | Prix | Cage |
| --- | --- | --- | --- | --- |
| 1 | Barre à vide | 1 | départ | Bois |
| 2 | 5 kg | 2 | 200 | Bois |
| 3 | 10 kg | 4 | 660 | Bois |
| 4 | 20 kg | 8 | 2,2 K | Bois |
| 5 | 50 kg | 16 | 7,2 K | Bois |
| 6 | 100 kg | 32 | 24 K | Fer |
| 7 | 200 kg | 64 | 78 K | Fer |
| 8 | Pneu de tracteur | 128 | 260 K | Fer |
| 9 | Enclume | 256 | 850 K | Fer |
| 10 | *Coffre-fort* | 512 | 2,8 M | Fer |
| 11 | *Piano* | 1 024 | 9,3 M | Or |
| 12 | Voiture | 2 048 | 31 M | Or |
| 13 | Éléphant | 4 096 | 100 M | Or |
| 14 | Camion | 8 192 | 330 M | Or |
| 15 | *Bus* | 16 K | 1,1 Md | Or |
| 16 | Baleine | 33 K | 3,6 Md | Diamant |
| 17 | *Locomotive* | 66 K | 12 Md | Diamant |
| 18 | *Avion* | 131 K | 40 Md | Diamant |
| 19 | *Fusée* | 262 K | 130 Md | Diamant |
| 20 | *Paquebot* | 524 K | 430 Md | Diamant |
| 21 | *Pyramide* | 1 M | 1,4 T | Rubis |
| 22 | *Gratte-ciel* | 2,1 M | 4,7 T | Rubis |
| 23 | *Iceberg* | 4,2 M | 15 T | Rubis |
| 24 | *Montagne* | 8,4 M | 51 T | Rubis |
| 25 | Météorite | 16,8 M | 170 T | Rubis |
| 26 | Lune | 33,6 M | 560 T | Cosmique |
| 27 | Planète | 67 M | 1,8 Qa | Cosmique |
| 28 | *Soleil* | 134 M | 6,1 Qa | Cosmique |
| 29 | *Nébuleuse* | 268 M | 20 Qa | Cosmique |
| 30 | *Trou noir* | 537 M | 66 Qa | Cosmique |

Prix : 200 × 3,3^(niveau − 2). Tout est dans `src/shared/Config/Squat.luau` (identifiants dans `Squat.CAGES`).

## Achats en Robux

- Passe « Squats × 2 » : double la sueur par répétition.
- Lots de puissance : de la sueur d'un coup, calculée sur la cage du joueur ([[Monétisation]]).
