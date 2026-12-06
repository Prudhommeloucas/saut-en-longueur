# Entraînement

Les squats remplacent la barre de traction des références. Ils donnent la puissance maximale du [[Saut]]. Voir [[Économie]] et [[HUD]].

## Le poste de squat

- Une **cage à squat** à l'avant de chaque enclos ([[Map]]). Le joueur s'y place et fait des squats. En jeu (service `PostesSquat`) : une machine de `MachinesSquat` posée au poste de squat de chaque enclos, barre parallèle à l'entrée, le joueur dos à l'enclos, face au couloir, dans un cercle de tirets blancs au sol (comme l'anneau des cabanes, sans disque dedans) ; c'est la machine de la matière de la cage du propriétaire (attribut `NiveauCage`, `Squat.CAGES`), `Simple` (bois) tant que la cage n'existe pas (T-302) ou que sa matière n'a pas encore de modèle (T-409).
- **Chacun sa machine** : on ne s'entraîne que sur la machine de son propre enclos. Celles des autres restent visibles (on voit leur niveau de cage), mais y monter ne fait rien. Le cercle de tirets n'apparaît (chez chaque joueur) qu'autour de sa propre machine.
- **Caméra fixe** pendant les squats : devant la machine, de trois quarts, tournée vers le joueur (`Config/Camera`, `SQUAT_POSITION`, `SQUAT_CIBLE`) ; rendue au joueur quand il descend.
- **Répétitions automatiques** : une toutes les 0,5 s, même sans rien faire. On peut donc laisser son personnage s'entraîner. En jeu (T-302, service `Squats`) : le serveur compte les répétitions tant que le joueur est sur le socle de sa machine, ajoute la sueur et fait monter le niveau ; niveau, sueur et cage sont sauvegardés (`squat` du profil).
- **Pastille** (petit jeu de réflexe) : toutes les 4 à 6 s, un cercle apparaît à l'écran pendant 2 s. Le toucher **double la vitesse des répétitions pendant 2,5 s**. Dix pastilles de suite sans en rater : « En feu ! », × 2,5 au lieu de × 2 jusqu'à la première ratée. Un joueur qui les touche presque toutes va environ 1,5 fois plus vite ; l'absence n'est pas punie.
- **Le mouvement** (posé par le code, `PoseSquat`, vu de tous) : le joueur qui monte sur le socle se place au centre, face à l'avant de la machine, sort la barre du rack sur le haut de son dos, mains sur la barre, et enchaîne des squats complets (cuisses à l'horizontale, buste penché, regard devant), une répétition par `Squat.INTERVALLE`, plus vite avec l'attribut `VitesseSquat`. Sauter (ou le bouton « Arrêter » de `HudSquat`) repose la barre et le fait descendre devant la machine.
- Pendant l'entraînement, en bas au centre : la barre de niveau (« Niveau 412 — 1,3 K / 2 K 💧 ») et un bouton « Arrêter ». Chaque répétition fait flotter « +X 💧 » au-dessus du joueur.

## Sueur, niveaux et puissance

L'unité de la barre est la **sueur** (icône : une goutte bleue ; en anglais *Sweat*). Chaque répétition en donne ; la barre pleine fait monter le **niveau de squat**.

- **Chaque niveau donne + 1 de puissance**, quel que soit le niveau. Puissance = 40 + niveau − 1 ; 1 point de puissance = 0,5 stud de saut ([[Saut]], T-106). C'est le nombre affiché dans le HUD à côté de l'icône de puissance.
- **Chaque niveau demande 0,65 % de sueur de plus** que le précédent : 6 pour le niveau 1, 11 au niveau 100, 3,9 K au niveau 1 000, 1,6 B au niveau 3 000, 700 T au niveau 5 000, 300 Qi au niveau 7 000.
- Une sous-zone fait 60 studs : il faut 120 niveaux pour passer à la suivante, 7 041 pour atteindre la dernière (20-3). Le détail et les raisons sont dans [[Progression]].

## La cage à squat

Elle s'améliore en pièces, **sur place** : un panneau flotte au-dessus de la cage, avec le prix du niveau suivant et la sueur par répétition qu'il donne. Le toucher l'achète. **Chaque niveau double la sueur par répétition** du précédent.

En jeu (2026-12-05, P1, demande de KHALDI) : contrôleur `CageSquat`, panneau au-dessus de sa seule machine (« Cage : 5 kg », « 2 💧 par squat », bouton vert avec le prix, gris s'il manque de l'argent, « MAX » au dernier niveau) ; le service `Squats` encaisse (`AmeliorerCage`), monte `NiveauCage`, confettis. En attendant les modèles de T-409, la machine change tous les cinq niveaux parmi les cinq déjà faits (`Squat.MACHINES`) : Simple (1 à 5), Forêt (6 à 10), Récif (11 à 15), Diamant (16 à 20), Galaxie (21 et plus).

Pour essayer (2026-12-07, demande de KHALDI) : en **Studio seulement**, un bouton rouge « FORCE +1000 » à gauche de l'écran (contrôleur `Triche`) ajoute 1 000 niveaux de squat à chaque clic (`Squat.TRICHE_NIVEAUX`, 500 studs de saut). Le serveur le refuse hors de Studio. Attention : en mode `reel` (`Config/Donnees`), ces niveaux sont sauvegardés dans son vrai profil.

Soixante niveaux, un par sous-zone (T-106, D-35). À chaque niveau, une nouvelle **charge** sur la barre, de plus en plus absurde, pour qu'on voie de loin qui est avancé ; tous les cinq niveaux, la **cage elle-même** change de matière (comme les clôtures de l'[[Enclos]]). Les seize charges de T-103 (P2, validées par Loucas) sont gardées dans leur ordre ; T-104 en a ajouté quatorze (Coffre-fort, Piano, Bus, Locomotive à Météorite) et T-106 trente-cinq : des créatures et des lieux de fantaisie pour les zones 11 à 20, puis l'espace jusqu'à l'Univers (Lune, Soleil, Nébuleuse et Trou noir reculés à 45, 50, 55 et 58, « Planète » remplacée).

| Niveau | Charge | Sueur / rép. | Prix | Cage |
| --- | --- | --- | --- | --- |
| 1 | Barre à vide | 1 | départ | Bois |
| 2 | 5 kg | 2 | 650 | Bois |
| 3 | 10 kg | 4 | 1,9 K | Bois |
| 4 | 20 kg | 8 | 5,5 K | Bois |
| 5 | 50 kg | 16 | 16 K | Bois |
| 6 | 100 kg | 32 | 46 K | Fer |
| 7 | 200 kg | 64 | 130 K | Fer |
| 8 | Pneu de tracteur | 128 | 390 K | Fer |
| 9 | Enclume | 256 | 1,1 M | Fer |
| 10 | Coffre-fort | 512 | 3,3 M | Fer |
| 11 | Piano | 1,02 K | 9,4 M | Or |
| 12 | Voiture | 2,05 K | 27 M | Or |
| 13 | Éléphant | 4,1 K | 79 M | Or |
| 14 | Camion | 8,19 K | 230 M | Or |
| 15 | Bus | 16,4 K | 670 M | Or |
| 16 | Baleine | 32,8 K | 1,9 B | Diamant |
| 17 | Locomotive | 65,5 K | 5,6 B | Diamant |
| 18 | Avion | 131 K | 16 B | Diamant |
| 19 | Fusée | 262 K | 47 B | Diamant |
| 20 | Paquebot | 524 K | 140 B | Diamant |
| 21 | Pyramide | 1,05 M | 400 B | Rubis |
| 22 | Gratte-ciel | 2,1 M | 1,2 T | Rubis |
| 23 | Iceberg | 4,19 M | 3,3 T | Rubis |
| 24 | Montagne | 8,39 M | 9,7 T | Rubis |
| 25 | Météorite | 16,8 M | 28 T | Rubis |
| 26 | Golem de pierre | 33,6 M | 81 T | Émeraude |
| 27 | Dragon | 67,1 M | 240 T | Émeraude |
| 28 | Château fort | 134 M | 680 T | Émeraude |
| 29 | Kraken | 268 M | 2 Qa | Émeraude |
| 30 | Volcan | 537 M | 5,8 Qa | Émeraude |
| 31 | Île flottante | 1,07 B | 17 Qa | Saphir |
| 32 | Gâteau géant | 2,15 B | 48 Qa | Saphir |
| 33 | Cristal géant | 4,29 B | 140 Qa | Saphir |
| 34 | Nuage d'orage | 8,59 B | 410 Qa | Saphir |
| 35 | Arbre-monde | 17,2 B | 1,2 Qi | Saphir |
| 36 | Titan de fer | 34,4 B | 3,4 Qi | Obsidienne |
| 37 | Colosse de lave | 68,7 B | 9,9 Qi | Obsidienne |
| 38 | Ville | 137 B | 29 Qi | Obsidienne |
| 39 | Glacier | 275 B | 83 Qi | Obsidienne |
| 40 | Continent | 550 B | 240 Qi | Obsidienne |
| 41 | Satellite | 1,1 T | 700 Qi | Lave |
| 42 | Station spatiale | 2,2 T | 2 Sx | Lave |
| 43 | Astéroïde | 4,4 T | 5,9 Sx | Lave |
| 44 | Comète | 8,8 T | 17 Sx | Lave |
| 45 | Lune | 17,6 T | 50 Sx | Lave |
| 46 | Planète rouge | 35,2 T | 140 Sx | Arc-en-ciel |
| 47 | Planète à anneaux | 70,4 T | 420 Sx | Arc-en-ciel |
| 48 | Géante gazeuse | 141 T | 1,2 Sp | Arc-en-ciel |
| 49 | Naine blanche | 281 T | 3,5 Sp | Arc-en-ciel |
| 50 | Soleil | 563 T | 10 Sp | Arc-en-ciel |
| 51 | Géante rouge | 1,13 Qa | 30 Sp | Cosmique |
| 52 | Étoile à neutrons | 2,25 Qa | 86 Sp | Cosmique |
| 53 | Pulsar | 4,5 Qa | 250 Sp | Cosmique |
| 54 | Amas d'étoiles | 9,01 Qa | 720 Sp | Cosmique |
| 55 | Nébuleuse | 18 Qa | 2,1 Oc | Cosmique |
| 56 | Galaxie spirale | 36 Qa | 6,1 Oc | Galaxie |
| 57 | Quasar | 72,1 Qa | 18 Oc | Galaxie |
| 58 | Trou noir | 144 Qa | 51 Oc | Galaxie |
| 59 | Amas de galaxies | 288 Qa | 150 Oc | Galaxie |
| 60 | Univers | 576 Qa | 430 Oc | Galaxie |


Prix : 650 × 2,9^(niveau − 2). Tout est dans `src/shared/Config/Squat.luau` (identifiants dans `Squat.CAGES`). Modèles des charges et des cages : T-409.

## Achats en Robux

- Passe « Squats × 2 » : double la sueur par répétition.
- Lots de puissance : de la sueur d'un coup, calculée sur la cage du joueur ([[Monétisation]]).
