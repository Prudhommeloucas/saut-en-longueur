# Entraînement

Les squats remplacent la barre de traction des références. Ils donnent la puissance maximale du [[Saut]]. Voir [[Économie]] et [[HUD]].

## Le poste de squat

- Une **cage à squat** à l'avant de chaque enclos ([[Map]]). Le joueur s'y place et fait des squats. En jeu (service `PostesSquat`) : une machine de `MachinesSquat` posée au poste de squat de chaque enclos, barre parallèle à l'entrée, le joueur dos à l'enclos, face au couloir, dans un cercle de tirets blancs au sol (comme l'anneau des cabanes, sans disque dedans) ; c'est la machine de la matière de la cage du propriétaire (attribut `NiveauCage`, `Squat.CAGES`), `Simple` (bois) tant que la cage n'existe pas (T-302) ou que sa matière n'a pas encore de modèle (T-409).
- **Chacun sa machine** : on ne s'entraîne que sur la machine de son propre enclos. Celles des autres restent visibles (on voit leur niveau de cage), mais y monter ne fait rien. Le cercle de tirets n'apparaît (chez chaque joueur) qu'autour de sa propre machine.
- **Caméra fixe** pendant les squats : devant la machine, de trois quarts, tournée vers le joueur (`Config/Camera`, `SQUAT_POSITION`, `SQUAT_CIBLE`) ; rendue au joueur quand il descend.
- **Répétitions automatiques** : une toutes les 0,5 s, même sans rien faire. On peut donc laisser son personnage s'entraîner. En jeu (T-302, service `Squats`) : le serveur compte les répétitions tant que le joueur est sur le socle de sa machine, ajoute la sueur et fait monter le niveau ; niveau, sueur et cage sont sauvegardés (`squat` du profil).
- **Pastille** (petit jeu de réflexe) : toutes les 4 à 6 s, un cercle apparaît à l'écran pendant 2 s. Le toucher **double la vitesse des répétitions pendant 2,5 s**. Dix pastilles de suite sans en rater : « En feu ! », × 2,5 au lieu de × 2 jusqu'à la première ratée. Un joueur qui les touche presque toutes va environ 1,5 fois plus vite ; l'absence n'est pas punie. En jeu (2026-12-10, P1) : le service `Squats` tire les pastilles tant que le joueur est sur sa machine (événement `PastilleSquat`) et vérifie la touche (`ToucherPastille`, 0,5 s de marge pour le réseau) ; il pose `VitesseSquat` (2, ou 2,5 en feu) pendant le boost et `SeriePastille`. Contrôleur `PastilleSquat` : rond bleu « x2 » (orange « 🔥 » quand la touche donnera le feu) à une place tirée au-dessus de la barre, anneau blanc qui se resserre pendant sa durée, son `SquatBonus`, éclat de gouttes et « VITESSE x2 ! » ; ratée, elle se ternit et rétrécit. Clic, doigt, ou bouton X de la manette. Descendre de la machine efface la pastille, le boost et la série.
- **Le mouvement** (posé par le code, `PoseSquat`, vu de tous) : le joueur qui monte sur le socle se place au centre, face à l'avant de la machine, sort la barre du rack sur le haut de son dos, mains sur la barre, et enchaîne des squats complets (cuisses à l'horizontale, buste penché, regard devant), une répétition par `Squat.INTERVALLE`, plus vite avec l'attribut `VitesseSquat`. Sauter (ou le bouton « Arrêter » de `HudSquat`) repose la barre et le fait descendre devant la machine.
- Pendant l'entraînement, en bas au centre : la barre de niveau (« Niveau 412 — 1,3 K / 2 K 💧 ») et un bouton « Arrêter ». Chaque répétition fait flotter « +X 💧 » au-dessus du joueur. En jeu (2026-12-18, P3, `HudSquat`) : à chaque répétition, une goutte (icône `hud_sueur`) et la sueur gagnée jaillissent de la tête et montent en biais ; à chaque niveau gagné, le titre doré « NIVEAU UP! » tombe lettre par lettre en haut de l'écran puis ondule, « +1 FORCE » éclate dessous et bat (2 s) et le compteur de force du HUD rebondit (textes `SQUAT_GAIN_SUEUR`, `SQUAT_NIVEAU_UP` et `SQUAT_GAIN_PUISSANCE` de `Config/Textes`).

## Sueur, niveaux et puissance

L'unité de la barre est la **sueur** (icône : une goutte bleue ; en anglais *Sweat*). Chaque répétition en donne ; la barre pleine fait monter le **niveau de squat**.

- **Chaque niveau donne + 1 de puissance**, quel que soit le niveau. Puissance = 40 + niveau − 1 ; 1 point de puissance = 0,5 stud de saut ([[Saut]], T-106). C'est le nombre affiché dans le HUD à côté de l'icône de puissance.
- **Chaque niveau demande 0,579 % de sueur de plus** que le précédent (2^(1/120) : × 2 par sous-zone, autant que la cage suivante, D-43) : 4,5 pour le niveau 1, 8 au niveau 100, 1,4 K au niveau 1 000, 150 M au niveau 3 000, 15 T au niveau 5 000, 1,6 Qi au niveau 7 000 (D-58, T-308 : 6 pour le niveau 1 avant).
- Une sous-zone vaut 60 m de saut : il faut 120 niveaux pour passer à la suivante, 7 041 pour atteindre la dernière (20-3). Le détail et les raisons sont dans [[Progression]].

## La cage à squat

Elle s'améliore en pièces, **sur place** : un panneau flotte au-dessus de la cage, avec le prix du niveau suivant et la sueur par répétition qu'il donne. Le toucher l'achète, sauf quand le joueur est sur la machine : le bouton est gris (« Descends ! ») et le serveur refuse, car reposer la machine sous lui coupait son mouvement (H-028, 2026-12-22). **Chaque niveau double la sueur par répétition** du précédent.

En jeu (2026-12-05, P1, demande de KHALDI) : contrôleur `CageSquat`, panneau au-dessus de sa seule machine (« Cage : Fer, 4 disques », « 2 💧 par squat », bouton vert avec le prix, gris s'il manque de l'argent, « MAX » au dernier niveau) ; le service `Squats` encaisse (`AmeliorerCage`), monte `NiveauCage`, confettis. La machine est celle de la matière de la cage (`Squat.MACHINES`) : vingt matières, une machine par matière, donc un changement **tous les trois niveaux** (D-48, 2026-12-11) : Simple (bois), Fer, Or, Forêt, Récif, Glace, Diamant, Mécanique, Rubis, Sakura, Émeraude, Bonbon, Saphir, Obsidienne, Lave, Foudre, Néon, Arc-en-ciel, Cosmique, Galaxie. Sur la barre, trois charges par machine : 2, 4 puis 6 disques gris foncé de chaque côté (`Squat.charge`, modèles `Assets.Charges.Charge1` à `Charge3`), posées par le service `PostesSquat` à la place des disques des modèles (T-409, 2026-12-11).

Pour essayer (2026-12-07, demande de KHALDI) : en **Studio seulement**, un bouton rouge « FORCE +1000 » à gauche de l'écran (contrôleur `Triche`) ajoute 1 000 niveaux de squat à chaque clic (`Squat.TRICHE_NIVEAUX`, 500 studs de saut). Le serveur le refuse hors de Studio. Attention : en mode `reel` (`Config/Donnees`), ces niveaux sont sauvegardés dans son vrai profil. **Bouton retiré de l'écran le 2026-12-16** (demande de Mathieu : il couvrait la Boutique) : le contrôleur `Triche` n'est plus lancé (ligne en commentaire dans `init.client.luau`, à remettre pour le retrouver) ; le serveur et `Squat.TRICHE_NIVEAUX` restent.

Soixante niveaux, un par sous-zone (T-106, D-35). À chaque niveau, une **charge** plus lourde sur la barre ; tous les trois niveaux, la **machine elle-même** change de matière (D-48, 2026-12-11) : vingt machines, de plus en plus décorées, pour qu'on voie de loin qui est avancé. Chaque niveau s'appelle « matière, N disques » (« Glace, 4 disques »). Les anciennes charges de T-103, T-104 et T-106 (5 kg, Piano, Baleine… jusqu'à l'Univers) sont abandonnées : la barre ne porte que des disques.

| Niveau | Charge | Sueur / rép. | Prix | Cage |
| --- | --- | --- | --- | --- |
| 1 | Bois, 2 disques | 1 | départ | Bois |
| 2 | Bois, 4 disques | 2 | 50 | Bois |
| 3 | Bois, 6 disques | 4 | 200 | Bois |
| 4 | Fer, 2 disques | 8 | 780 | Fer |
| 5 | Fer, 4 disques | 16 | 3,1 K | Fer |
| 6 | Fer, 6 disques | 32 | 12 K | Fer |
| 7 | Or, 2 disques | 64 | 48 K | Or |
| 8 | Or, 4 disques | 128 | 190 K | Or |
| 9 | Or, 6 disques | 256 | 750 K | Or |
| 10 | Forêt, 2 disques | 512 | 3 M | Forêt |
| 11 | Forêt, 4 disques | 1,02 K | 12 M | Forêt |
| 12 | Forêt, 6 disques | 2,05 K | 46 M | Forêt |
| 13 | Récif, 2 disques | 4,1 K | 180 M | Récif |
| 14 | Récif, 4 disques | 8,19 K | 720 M | Récif |
| 15 | Récif, 6 disques | 16,4 K | 2,8 B | Récif |
| 16 | Glace, 2 disques | 32,8 K | 11 B | Glace |
| 17 | Glace, 4 disques | 65,5 K | 44 B | Glace |
| 18 | Glace, 6 disques | 131 K | 180 B | Glace |
| 19 | Diamant, 2 disques | 262 K | 690 B | Diamant |
| 20 | Diamant, 4 disques | 524 K | 2,7 T | Diamant |
| 21 | Diamant, 6 disques | 1,05 M | 11 T | Diamant |
| 22 | Mécanique, 2 disques | 2,1 M | 43 T | Mécanique |
| 23 | Mécanique, 4 disques | 4,19 M | 170 T | Mécanique |
| 24 | Mécanique, 6 disques | 8,39 M | 670 T | Mécanique |
| 25 | Rubis, 2 disques | 16,8 M | 2,6 Qa | Rubis |
| 26 | Rubis, 4 disques | 33,6 M | 10 Qa | Rubis |
| 27 | Rubis, 6 disques | 67,1 M | 41 Qa | Rubis |
| 28 | Sakura, 2 disques | 134 M | 160 Qa | Sakura |
| 29 | Sakura, 4 disques | 268 M | 640 Qa | Sakura |
| 30 | Sakura, 6 disques | 537 M | 2,5 Qi | Sakura |
| 31 | Émeraude, 2 disques | 1,07 B | 10 Qi | Émeraude |
| 32 | Émeraude, 4 disques | 2,15 B | 40 Qi | Émeraude |
| 33 | Émeraude, 6 disques | 4,29 B | 160 Qi | Émeraude |
| 34 | Bonbon, 2 disques | 8,59 B | 620 Qi | Bonbon |
| 35 | Bonbon, 4 disques | 17,2 B | 2,4 Sx | Bonbon |
| 36 | Bonbon, 6 disques | 34,4 B | 9,6 Sx | Bonbon |
| 37 | Saphir, 2 disques | 68,7 B | 38 Sx | Saphir |
| 38 | Saphir, 4 disques | 137 B | 150 Sx | Saphir |
| 39 | Saphir, 6 disques | 275 B | 590 Sx | Saphir |
| 40 | Obsidienne, 2 disques | 550 B | 2,3 Sp | Obsidienne |
| 41 | Obsidienne, 4 disques | 1,1 T | 9,3 Sp | Obsidienne |
| 42 | Obsidienne, 6 disques | 2,2 T | 37 Sp | Obsidienne |
| 43 | Lave, 2 disques | 4,4 T | 140 Sp | Lave |
| 44 | Lave, 4 disques | 8,8 T | 570 Sp | Lave |
| 45 | Lave, 6 disques | 17,6 T | 2,3 Oc | Lave |
| 46 | Foudre, 2 disques | 35,2 T | 8,9 Oc | Foudre |
| 47 | Foudre, 4 disques | 70,4 T | 35 Oc | Foudre |
| 48 | Foudre, 6 disques | 141 T | 140 Oc | Foudre |
| 49 | Néon, 2 disques | 281 T | 550 Oc | Néon |
| 50 | Néon, 4 disques | 563 T | 2,2 No | Néon |
| 51 | Néon, 6 disques | 1,13 Qa | 8,6 No | Néon |
| 52 | Arc-en-ciel, 2 disques | 2,25 Qa | 34 No | Arc-en-ciel |
| 53 | Arc-en-ciel, 4 disques | 4,5 Qa | 130 No | Arc-en-ciel |
| 54 | Arc-en-ciel, 6 disques | 9,01 Qa | 530 No | Arc-en-ciel |
| 55 | Cosmique, 2 disques | 18 Qa | 2,1 Dc | Cosmique |
| 56 | Cosmique, 4 disques | 36 Qa | 8,2 Dc | Cosmique |
| 57 | Cosmique, 6 disques | 72,1 Qa | 32 Dc | Cosmique |
| 58 | Galaxie, 2 disques | 144 Qa | 130 Dc | Galaxie |
| 59 | Galaxie, 4 disques | 288 Qa | 510 Dc | Galaxie |
| 60 | Galaxie, 6 disques | 576 Qa | 2 Ud | Galaxie |


Prix : 50 × 2,95^(niveau − 2) × remise du début (`Squat.remise`, 2026-12-10, D-45 ; × 2,95 au lieu de × 3 depuis le 2026-12-15, D-58) : 6, 17, 51, 150… ; prix pleins dès le niveau 34. Tout est dans `src/shared/Config/Squat.luau` (identifiants dans `Squat.CAGES` : nom de la machine et rang de la charge, `Glace2`). Machines : [[Direction artistique]] ; modèles : [[Contrats]].

## Achats en Robux

- Passe « Squats × 2 » : double la sueur par répétition.
- Lots de puissance : de la sueur d'un coup, calculée sur la cage du joueur ([[Monétisation]]).
