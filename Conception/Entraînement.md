# Entraînement

Les squats remplacent la barre de traction des références. Ils donnent la puissance maximale du [[Saut]]. Voir [[Économie]] et [[HUD]].

## Le poste de squat

- Une **cage à squat** à l'avant de chaque enclos ([[Map]]). Le joueur s'y place et fait des squats. En jeu (service `PostesSquat`) : une machine de `MachinesSquat` posée au poste de squat de chaque enclos, barre parallèle à l'entrée, le joueur dos à l'enclos, face au couloir, dans un cercle de tirets blancs au sol (comme l'anneau des cabanes, sans disque dedans) ; c'est la machine de la matière de la cage du propriétaire (attribut `NiveauCage`, `Squat.CAGES`), `Simple` (bois) tant que la cage n'existe pas (T-302) ou que sa matière n'a pas encore de modèle (T-409).
- **Chacun sa machine** : on ne s'entraîne que sur la machine de son propre enclos. Celles des autres restent visibles (on voit leur niveau de cage), mais y monter ne fait rien. Le cercle de tirets n'apparaît (chez chaque joueur) qu'autour de sa propre machine.
- **Caméra fixe** pendant les squats : devant la machine, de trois quarts, tournée vers le joueur (`Config/Camera`, `SQUAT_POSITION`, `SQUAT_CIBLE`) ; rendue au joueur quand il descend.
- **Répétitions automatiques** : une toutes les 0,5 s, même sans rien faire. On peut donc laisser son personnage s'entraîner. En jeu (T-302, service `Squats`) : le serveur compte les répétitions tant que le joueur est sur le socle de sa machine, ajoute la sueur et fait monter le niveau ; niveau, sueur et cage sont sauvegardés (`squat` du profil).
- **Pastille** (petit jeu de réflexe) : toutes les 4 à 6 s, un cercle apparaît à l'écran pendant 2 s. Le toucher **double la vitesse des répétitions pendant 2,5 s**. Dix pastilles de suite sans en rater : « En feu ! », × 2,5 au lieu de × 2 jusqu'à la première ratée. Un joueur qui les touche presque toutes va environ 1,5 fois plus vite ; l'absence n'est pas punie. En jeu (2026-12-10, P1) : le service `Squats` tire les pastilles tant que le joueur est sur sa machine (événement `PastilleSquat`) et vérifie la touche (`ToucherPastille`, 0,5 s de marge pour le réseau) ; il pose `VitesseSquat` (2, ou 2,5 en feu) pendant le boost et `SeriePastille`. Contrôleur `PastilleSquat` : rond bleu « x2 » (orange « 🔥 » quand la touche donnera le feu) à une place tirée au-dessus de la barre, anneau blanc qui se resserre pendant sa durée, son `SquatBonus`, éclat de gouttes et « VITESSE x2 ! » ; ratée, elle se ternit et rétrécit. Clic, doigt, ou bouton X de la manette. Descendre de la machine efface la pastille, le boost et la série.
- **Le mouvement** (posé par le code, `PoseSquat`, vu de tous) : le joueur qui monte sur le socle se place au centre, face à l'avant de la machine, sort la barre du rack sur le haut de son dos, mains sur la barre, et enchaîne des squats complets (cuisses à l'horizontale, buste penché, regard devant), une répétition par `Squat.INTERVALLE`, plus vite avec l'attribut `VitesseSquat`. Sauter (ou le bouton « Arrêter » de `HudSquat`) repose la barre et le fait descendre devant la machine.
- Pendant l'entraînement, en bas au centre : la barre de niveau (« Niveau 412 — 1,3 K / 2 K 💧 ») et un bouton « Arrêter ». Chaque répétition fait flotter « +X 💧 » au-dessus du joueur.

## Sueur, niveaux et puissance

L'unité de la barre est la **sueur** (icône : une goutte bleue ; en anglais *Sweat*). Chaque répétition en donne ; la barre pleine fait monter le **niveau de squat**.

- **Chaque niveau donne + 1 de puissance**, quel que soit le niveau. Puissance = 40 + niveau − 1 ; 1 point de puissance = 0,5 stud de saut ([[Saut]], T-106). C'est le nombre affiché dans le HUD à côté de l'icône de puissance.
- **Chaque niveau demande 0,579 % de sueur de plus** que le précédent (2^(1/120) : × 2 par sous-zone, autant que la cage suivante, D-43) : 6 pour le niveau 1, 11 au niveau 100, 1,9 K au niveau 1 000, 198 M au niveau 3 000, 20 T au niveau 5 000, 2,1 Qi au niveau 7 000.
- Une sous-zone fait 60 studs : il faut 120 niveaux pour passer à la suivante, 7 041 pour atteindre la dernière (20-3). Le détail et les raisons sont dans [[Progression]].

## La cage à squat

Elle s'améliore en pièces, **sur place** : un panneau flotte au-dessus de la cage, avec le prix du niveau suivant et la sueur par répétition qu'il donne. Le toucher l'achète. **Chaque niveau double la sueur par répétition** du précédent.

En jeu (2026-12-05, P1, demande de KHALDI) : contrôleur `CageSquat`, panneau au-dessus de sa seule machine (« Cage : 5 kg », « 2 💧 par squat », bouton vert avec le prix, gris s'il manque de l'argent, « MAX » au dernier niveau) ; le service `Squats` encaisse (`AmeliorerCage`), monte `NiveauCage`, confettis. En attendant les modèles de T-409, la machine change tous les cinq niveaux parmi les cinq déjà faits (`Squat.MACHINES`) : Simple (1 à 5), Forêt (6 à 10), Récif (11 à 15), Diamant (16 à 20), Galaxie (21 et plus).

Pour essayer (2026-12-07, demande de KHALDI) : en **Studio seulement**, un bouton rouge « FORCE +1000 » à gauche de l'écran (contrôleur `Triche`) ajoute 1 000 niveaux de squat à chaque clic (`Squat.TRICHE_NIVEAUX`, 500 studs de saut). Le serveur le refuse hors de Studio. Attention : en mode `reel` (`Config/Donnees`), ces niveaux sont sauvegardés dans son vrai profil.

Soixante niveaux, un par sous-zone (T-106, D-35). À chaque niveau, une nouvelle **charge** sur la barre, de plus en plus absurde, pour qu'on voie de loin qui est avancé ; tous les cinq niveaux, la **cage elle-même** change de matière (comme les clôtures de l'[[Enclos]]). Les seize charges de T-103 (P2, validées par Loucas) sont gardées dans leur ordre ; T-104 en a ajouté quatorze (Coffre-fort, Piano, Bus, Locomotive à Météorite) et T-106 trente-cinq : des créatures et des lieux de fantaisie pour les zones 11 à 20, puis l'espace jusqu'à l'Univers (Lune, Soleil, Nébuleuse et Trou noir reculés à 45, 50, 55 et 58, « Planète » remplacée).

| Niveau | Charge | Sueur / rép. | Prix | Cage |
| --- | --- | --- | --- | --- |
| 1 | Barre à vide | 1 | départ | Bois |
| 2 | 5 kg | 2 | 50 | Bois |
| 3 | 10 kg | 4 | 200 | Bois |
| 4 | 20 kg | 8 | 780 | Bois |
| 5 | 50 kg | 16 | 3,1 K | Bois |
| 6 | 100 kg | 32 | 12 K | Fer |
| 7 | 200 kg | 64 | 48 K | Fer |
| 8 | Pneu de tracteur | 128 | 190 K | Fer |
| 9 | Enclume | 256 | 750 K | Fer |
| 10 | Coffre-fort | 512 | 3 M | Fer |
| 11 | Piano | 1,02 K | 12 M | Or |
| 12 | Voiture | 2,05 K | 46 M | Or |
| 13 | Éléphant | 4,1 K | 180 M | Or |
| 14 | Camion | 8,19 K | 720 M | Or |
| 15 | Bus | 16,4 K | 2,8 B | Or |
| 16 | Baleine | 32,8 K | 11 B | Diamant |
| 17 | Locomotive | 65,5 K | 44 B | Diamant |
| 18 | Avion | 131 K | 180 B | Diamant |
| 19 | Fusée | 262 K | 690 B | Diamant |
| 20 | Paquebot | 524 K | 2,7 T | Diamant |
| 21 | Pyramide | 1,05 M | 11 T | Rubis |
| 22 | Gratte-ciel | 2,1 M | 43 T | Rubis |
| 23 | Iceberg | 4,19 M | 170 T | Rubis |
| 24 | Montagne | 8,39 M | 670 T | Rubis |
| 25 | Météorite | 16,8 M | 2,6 Qa | Rubis |
| 26 | Golem de pierre | 33,6 M | 10 Qa | Émeraude |
| 27 | Dragon | 67,1 M | 41 Qa | Émeraude |
| 28 | Château fort | 134 M | 160 Qa | Émeraude |
| 29 | Kraken | 268 M | 640 Qa | Émeraude |
| 30 | Volcan | 537 M | 2,5 Qi | Émeraude |
| 31 | Île flottante | 1,07 B | 10 Qi | Saphir |
| 32 | Gâteau géant | 2,15 B | 40 Qi | Saphir |
| 33 | Cristal géant | 4,29 B | 160 Qi | Saphir |
| 34 | Nuage d'orage | 8,59 B | 620 Qi | Saphir |
| 35 | Arbre-monde | 17,2 B | 2,4 Sx | Saphir |
| 36 | Titan de fer | 34,4 B | 9,6 Sx | Obsidienne |
| 37 | Colosse de lave | 68,7 B | 38 Sx | Obsidienne |
| 38 | Ville | 137 B | 150 Sx | Obsidienne |
| 39 | Glacier | 275 B | 590 Sx | Obsidienne |
| 40 | Continent | 550 B | 2,3 Sp | Obsidienne |
| 41 | Satellite | 1,1 T | 9,3 Sp | Lave |
| 42 | Station spatiale | 2,2 T | 37 Sp | Lave |
| 43 | Astéroïde | 4,4 T | 140 Sp | Lave |
| 44 | Comète | 8,8 T | 570 Sp | Lave |
| 45 | Lune | 17,6 T | 2,3 Oc | Lave |
| 46 | Planète rouge | 35,2 T | 8,9 Oc | Arc-en-ciel |
| 47 | Planète à anneaux | 70,4 T | 35 Oc | Arc-en-ciel |
| 48 | Géante gazeuse | 141 T | 140 Oc | Arc-en-ciel |
| 49 | Naine blanche | 281 T | 550 Oc | Arc-en-ciel |
| 50 | Soleil | 563 T | 2,2 No | Arc-en-ciel |
| 51 | Géante rouge | 1,13 Qa | 8,6 No | Cosmique |
| 52 | Étoile à neutrons | 2,25 Qa | 34 No | Cosmique |
| 53 | Pulsar | 4,5 Qa | 130 No | Cosmique |
| 54 | Amas d'étoiles | 9,01 Qa | 530 No | Cosmique |
| 55 | Nébuleuse | 18 Qa | 2,1 Dc | Cosmique |
| 56 | Galaxie spirale | 36 Qa | 8,2 Dc | Galaxie |
| 57 | Quasar | 72,1 Qa | 32 Dc | Galaxie |
| 58 | Trou noir | 144 Qa | 130 Dc | Galaxie |
| 59 | Amas de galaxies | 288 Qa | 510 Dc | Galaxie |
| 60 | Univers | 576 Qa | 2 Ud | Galaxie |


Prix : 50 × 3^(niveau − 2) × remise du début (`Squat.remise`, 2026-12-10, D-45) : 6, 18, 53, 160… ; prix pleins dès le niveau 34. Tout est dans `src/shared/Config/Squat.luau` (identifiants dans `Squat.CAGES`). Modèles des charges et des cages : T-409.

## Achats en Robux

- Passe « Squats × 2 » : double la sueur par répétition.
- Lots de puissance : de la sueur d'un coup, calculée sur la cage du joueur ([[Monétisation]]).
