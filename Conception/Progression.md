# Progression

L'équilibrage complet du jeu, du premier saut à la sous-zone 20-3. Fait à T-104 pour dix zones (D-26), refait à T-106 pour vingt zones (D-35), puis refait de zéro le 2026-12-09 (P1, D-43, 15 premières minutes très récompensantes, ~140 h), puis **accéléré le 2026-12-10** (T-610, P2, choix de Loucas, D-45) : **25 premières minutes sans aucun blocage**, puis de plus en plus dur, **fin du couloir en 5 h 30** (joueur appliqué) ; le bonus des chaussures baissé le même jour (D-46) la porte à **6 h 20**. Les formules et les tables viennent du modèle `outils/equilibrage/progression.luau` (version Luau de `progression.py`, à lancer dans Studio), qui suit les vraies règles du jeu (capture dans la sous-zone d'atterrissage, D-40 et D-41 ; anneaux ; durée réelle d'un saut ; premières captures scénarisées) et fait jouer trois joueurs automatiques ; les valeurs vivent dans `src/shared/Config/` (`Squat`, `Animaux`, `Mutations`, `Tailles`, `Chaussures`, `Enclos`). Voir [[Économie]], [[Entraînement]], [[Saut]], [[Chaussures]], [[Animaux]], [[Enclos]].

## Le principe : une porte, une monnaie

Depuis D-41, la seule porte est la **distance** : on attrape un animal de la sous-zone où l'on atterrit. Plus loin, les animaux valent plus (× 2,45 par sous-zone). La distance vient des niveaux de squat, les niveaux de la sueur, la sueur de la **cage à squat**, achetée en dollars ([[Entraînement]]). Les dollars viennent des animaux de l'enclos.

Trois achats par sous-zone environ : un niveau de **cage** (× 2 de sueur), une paire de **chaussures** (plus de chances de mutation et de taille, donc des animaux plus précieux, [[Chaussures]]) et, une sous-zone sur deux ou trois, un niveau d'**enclos** (+ 2 places). Le joueur alterne : il saute pour remplir et renouveler l'enclos, il s'entraîne pendant que l'enclos rapporte, il achète, il va plus loin.

**Ce qui fixe la durée** : la sueur demandée double à chaque sous-zone, exactement comme la cage suivante (+ 0,579 % par niveau = 2^(1/120)) ; ce sont donc les **prix** qui ralentissent le jeu : × 3 par niveau de cage ou de paire (× 3,95 jusqu'au 2026-12-09), contre × 2,45 pour la valeur des animaux. La **remise du début** (`Squat.remise`) rend les premiers achats bien moins chers : × 0,12 au 2e niveau, × 0,1 au 18e (fin de la zone 6, vers 25 min), puis elle s'efface jusqu'au 34e (zone 12), où les prix sont pleins. Les prix grimpent donc plus vite que les revenus entre les zones 7 et 12 : c'est là que le jeu se durcit. Chaque sous-zone dure 1 à 2 min jusqu'à 25 min, puis de plus en plus : une dizaine de minutes en zone 15, une quinzaine à la fin.

**Pourquoi ce choix** : la durée totale est très sensible à la sueur. À + 0,6 % par niveau au lieu de + 0,579 %, le jeu passe de 140 h à plus de 400 h, et l'écart entre joueurs appliqués et occasionnels explose. Avec une sueur neutre (× 2 par sous-zone, comme la cage), c'est l'argent qui règle le rythme, et l'écart entre joueurs reste un facteur à peu près fixe.

## Les 25 premières minutes (objectif de D-45)

Joueur appliqué (modèle) : 46 achats, jamais plus de 1 min 05 sans achat, une nouvelle sous-zone toutes les 1 à 2 min, plus de 2 000 niveaux de squat, 25 espèces, et huit captures marquantes garanties.

| Temps | Ce qui arrive |
| --- | --- |
| 0:15 à 0:40 | Premiers achats : cage 5 kg (6), Baskets (14), enclos Bois II (10) |
| 1:35 | Sous-zone **1-2** |
| 4:00 | **Zone 2** (désert) |
| 6:55 | **Zone 3** (banquise) ; enclos Or |
| 10:35 | **Zone 4** |
| 13:05 | Enclos Rubis (le dernier en jeu aujourd'hui, 22 places) |
| 14:10 | **Zone 5** (forêt) |
| 18:45 | **Zone 6** |
| 23:55 | **Zone 7** : niveau ~2 080, revenu ~350 M/s |

Les captures garanties sont dans `Config/Animaux.DEBUT` (n° de capture du joueur → rang, mutation ou taille imposés) et comptées par le profil (`captures`). Le reste est tiré normalement.

## L'échelle (D-28, D-35)

- **20 zones, 60 sous-zones** de 60 studs : le couloir fait 3 600 studs (T-204).
- **Plus de 7 000 niveaux de squat** : 1 point de puissance = 0,5 stud, donc 120 niveaux par sous-zone ; la sous-zone 20-3 demande le niveau 7 041.
- **60 niveaux de cage à squat**, **60 paires de chaussures**, **26 niveaux d'enclos** (10 à 60 places).
- Les nombres vont jusqu'à 10³⁶ (prix des dernières paires et cages) : dollars en NumberValue (D-28) ; le jeu abrège en K, M, Md puis aa, ab… (`Util/Nombres`), les notes en K, M, B, T, Qa, Qi, Sx, Sp, Oc, No, Dc, Ud.

## Formules

| Quoi | Formule | Config |
| --- | --- | --- |
| Puissance | 40 + 1 par niveau | `Squat.puissance` |
| Distance du saut | puissance choisie × 0,5 stud, + 2 % par anneau traversé (D-40) ; la jauge n'ajoute rien (D-27) | `Squat.distance`, `Saut` |
| Sueur pour finir le niveau n | 6 × 1,00579^(n − 1) (× 2 tous les 120 niveaux) | `Squat.sueurNiveau` |
| Sueur par répétition | 2^(cage − 1) | `Squat.sueurRepetition` |
| Répétitions | 2 par seconde, automatiques ; × 2 pendant 2,5 s par pastille touchée | `Squat` |
| Remise du début au niveau n | 0,12^(1 − a) × 0,1^a jusqu'au niveau 18 (a = (n − 2) / 16), puis 0,1^((34 − n) / 16) jusqu'au niveau 34, puis 1 ; enclos : bornes 8 et 15 | `Squat.remise` |
| Prix de la cage c | 50 × 3^(c − 2) × remise(c) | `Squat.prixCage` |
| Prix de la paire p | 120 × 3^(p − 2) × remise(p) | `Chaussures.PAIRES` |
| Chances de mutation et de taille | × (1 + 0,15 × ln p) avec la paire p (× 1,1 pour la 2e, × 1,61 pour la 60e ; D-46, avant 0,75) | `Chaussures.bonus` |
| Prix du niveau d'enclos e | 80 × 13,2^(e − 2) × remise(e, 8, 15) | `Enclos.NIVEAUX` |
| Revenu du plus commun de la sous-zone s | 2,45^(s − 1) dollars / s | `Animaux.revenu` |
| Revenu d'un animal | espèce × mutation × taille | [[Animaux]] |
| Vente | 20 × revenu par seconde | `Animaux.VENTE` |
| Premières captures | garanties aux captures 1, 2, 3, 5, 7, 10, 14, 20 | `Animaux.DEBUT` |

Pourquoi 0,5 stud par point : 7 000 niveaux dans un couloir de 3 600 studs, sans allonger les sous-zones ni le vol. Les niveaux restent fréquents : plusieurs par seconde au début, quelques secondes en zone 5, quelques minutes à la fin.

## Table de la progression

Une ligne par sous-zone : le niveau de squat qui l'atteint, sa paire de chaussures et le niveau de cage qu'on achète en y arrivant. Les paires 31 à 60 sont nommées avec les biomes des zones 11 à 20 (2026-12-07, P2).

| Sous-zone | Début (studs) | Niveau de squat | Paire (prix) | Cage (prix) |
| --- | --- | --- | --- | --- |
| 1-1 | 0 | 1 | Chaussons (offerte) | 1. Bois, 2 disques (départ) |
| 1-2 | 1 min 32 | 1 min 40 | 1 min 57 | 2. Bois, 4 disques (6) |
| 1-3 | 2 min 42 | 2 min 55 | 3 min 30 | 3. Bois, 6 disques (18) |
| 2-1 | 180 | 321 | Sandales (130) | 4. Fer, 2 disques (53) |
| 2-2 | 240 | 441 | Bottes de cowboy (380) | 5. Fer, 4 disques (160) |
| 2-3 | 300 | 561 | Babouches dorées (1,1 K) | 6. Fer, 6 disques (460) |
| 3-1 | 360 | 681 | Après-ski (3,3 K) | 7. Or, 2 disques (1,4 K) |
| 3-2 | 420 | 801 | Raquettes (9,8 K) | 8. Or, 4 disques (4,1 K) |
| 3-3 | 480 | 921 | Patins à glace (29 K) | 9. Or, 6 disques (12 K) |
| 4-1 | 540 | 1041 | Semelles de basalte (86 K) | 10. Forêt, 2 disques (36 K) |
| 4-2 | 600 | 1161 | Bottes de pompier (260 K) | 11. Forêt, 4 disques (110 K) |
| 4-3 | 660 | 1281 | Bottes magma (760 K) | 12. Forêt, 6 disques (320 K) |
| 5-1 | 720 | 1401 | Sabots gland (2,3 M) | 13. Récif, 2 disques (940 K) |
| 5-2 | 780 | 1521 | Chaussons renard (6,7 M) | 14. Récif, 4 disques (2,8 M) |
| 5-3 | 840 | 1641 | Bottes de bûcheron (20 M) | 15. Récif, 6 disques (8,2 M) |
| 6-1 | 900 | 1761 | Chaussures de safari (59 M) | 16. Glace, 2 disques (24 M) |
| 6-2 | 960 | 1881 | Sandales tressées (170 M) | 17. Glace, 4 disques (73 M) |
| 6-3 | 1020 | 2001 | Bottes zèbre (520 M) | 18. Glace, 6 disques (220 M) |
| 7-1 | 1080 | 2121 | Bottes d'explorateur (1,8 B) | 19. Diamant, 2 disques (750 M) |
| 7-2 | 1140 | 2241 | Sandales feuille (6,2 B) | 20. Diamant, 4 disques (2,6 B) |
| 7-3 | 1200 | 2361 | Baskets toucan (21 B) | 21. Diamant, 6 disques (8,9 B) |
| 8-1 | 1260 | 2481 | Cuissardes de pêcheur (74 B) | 22. Mécanique, 2 disques (31 B) |
| 8-2 | 1320 | 2601 | Sabots nénuphar (260 B) | 23. Mécanique, 4 disques (110 B) |
| 8-3 | 1380 | 2721 | Bottes crocodile (890 B) | 24. Mécanique, 6 disques (370 B) |
| 9-1 | 1440 | 2841 | Chaussures de randonnée (3,1 T) | 25. Rubis, 2 disques (1,3 T) |
| 9-2 | 1500 | 2961 | Mocassins à franges (11 T) | 26. Rubis, 4 disques (4,5 T) |
| 9-3 | 1560 | 3081 | Bottes cactus (37 T) | 27. Rubis, 6 disques (15 T) |
| 10-1 | 1620 | 3201 | Chaussons d'escalade (130 T) | 28. Sakura, 2 disques (54 T) |
| 10-2 | 1680 | 3321 | Bottes d'alpinisme (450 T) | 29. Sakura, 4 disques (190 T) |
| 10-3 | 1740 | 3441 | Bottes de glacier (1,5 Qa) | 30. Sakura, 6 disques (640 T) |
| 11-1 | 1800 | 3561 | Chaussons cumulus (5,3 Qa) | 31. Émeraude, 2 disques (2,2 Qa) |
| 11-2 | 1860 | 3681 | Bottes arc-en-ciel (19 Qa) | 32. Émeraude, 4 disques (7,7 Qa) |
| 11-3 | 1920 | 3801 | Bottes montgolfière (64 Qa) | 33. Émeraude, 6 disques (27 Qa) |
| 12-1 | 1980 | 3921 | Tennis guimauve (220 Qa) | 34. Bonbon, 2 disques (93 Qa) |
| 12-2 | 2040 | 4041 | Bottes réglisse (670 Qa) | 35. Bonbon, 4 disques (280 Qa) |
| 12-3 | 2100 | 4161 | Baskets sucre d'orge (2 Qi) | 36. Bonbon, 6 disques (830 Qa) |
| 13-1 | 2160 | 4281 | Sabots quartz (6 Qi) | 37. Saphir, 2 disques (2,5 Qi) |
| 13-2 | 2220 | 4401 | Baskets prisme (18 Qi) | 38. Saphir, 4 disques (7,5 Qi) |
| 13-3 | 2280 | 4521 | Bottes diamant (54 Qi) | 39. Saphir, 6 disques (23 Qi) |
| 14-1 | 2340 | 4641 | Bottes de pluie (160 Qi) | 40. Obsidienne, 2 disques (68 Qi) |
| 14-2 | 2400 | 4761 | Baskets éclair (490 Qi) | 41. Obsidienne, 4 disques (200 Qi) |
| 14-3 | 2460 | 4881 | Bottes tonnerre (1,5 Sx) | 42. Obsidienne, 6 disques (610 Qi) |
| 15-1 | 2520 | 5001 | Sabots champignon (4,4 Sx) | 43. Lave, 2 disques (1,8 Sx) |
| 15-2 | 2580 | 5121 | Chaussons mousse (13 Sx) | 44. Lave, 4 disques (5,5 Sx) |
| 15-3 | 2640 | 5241 | Bottes lucioles (39 Sx) | 45. Lave, 6 disques (16 Sx) |
| 16-1 | 2700 | 5361 | Pantoufles royales (120 Sx) | 46. Foudre, 2 disques (49 Sx) |
| 16-2 | 2760 | 5481 | Solerets de chevalier (350 Sx) | 47. Foudre, 4 disques (150 Sx) |
| 16-3 | 2820 | 5601 | Bottes de sept lieues (1,1 Sp) | 48. Foudre, 6 disques (440 Sx) |
| 17-1 | 2880 | 5721 | Sabots d'obsidienne (3,2 Sp) | 49. Néon, 2 disques (1,3 Sp) |
| 17-2 | 2940 | 5841 | Baskets de braise (9,6 Sp) | 50. Néon, 4 disques (4 Sp) |
| 17-3 | 3000 | 5961 | Bottes cornues (29 Sp) | 51. Néon, 6 disques (12 Sp) |
| 18-1 | 3060 | 6081 | Bottes lunaires (86 Sp) | 52. Arc-en-ciel, 2 disques (36 Sp) |
| 18-2 | 3120 | 6201 | Bottes antigravité (260 Sp) | 53. Arc-en-ciel, 4 disques (110 Sp) |
| 18-3 | 3180 | 6321 | Bottes-fusées (780 Sp) | 54. Arc-en-ciel, 6 disques (320 Sp) |
| 19-1 | 3240 | 6441 | Bottes martiennes (2,3 Oc) | 55. Cosmique, 2 disques (970 Sp) |
| 19-2 | 3300 | 6561 | Baskets à anneaux (7 Oc) | 56. Cosmique, 4 disques (2,9 Oc) |
| 19-3 | 3360 | 6681 | Bottes astéroïde (21 Oc) | 57. Cosmique, 6 disques (8,7 Oc) |
| 20-1 | 3420 | 6801 | Baskets comète (63 Oc) | 58. Galaxie, 2 disques (26 Oc) |
| 20-2 | 3480 | 6921 | Bottes nébuleuse (190 Oc) | 59. Galaxie, 4 disques (79 Oc) |
| 20-3 | 3540 | 7041 | Chaussures supernova (570 Oc) | 60. Galaxie, 6 disques (240 Oc) |


Enclos : un niveau toutes les deux ou trois sous-zones, table dans [[Enclos]]. Charges et matières des cages : [[Entraînement]].

## Rythme obtenu (modèle)

Temps passé en jeu, médiane de quatre parties, sans compter les revenus hors ligne. Trois joueurs types : **appliqué** (touche presque toutes les pastilles, saute 40 % du temps, passe 3 anneaux par saut), **occasionnel** (une pastille sur deux, saute 30 % du temps, 2 anneaux), **AFK** (laisse son personnage s'entraîner, saute 12 % du temps, aucune pastille, 1 anneau). Un saut dure 10,5 à 14 s plus 0,6 s par anneau.

| Arrivée en | Appliqué | Occasionnel | AFK |
| --- | --- | --- | --- |
| 1-2 | 1 min 32 | 1 min 40 | 1 min 57 |
| 1-3 | 2 min 42 | 2 min 55 | 3 min 30 |
| Zone 2 | 3 min 45 | 4 min 10 | 4 min 57 |
| Zone 3 | 6 min 40 | 7 min 15 | 10 min 27 |
| Zone 4 | 10 min 07 | 11 min 10 | 16 min 10 |
| Zone 5 | 14 min 02 | 15 min 35 | 23 min 45 |
| Zone 6 | 19 min 25 | 21 min 37 | 30 min 32 |
| Zone 7 | 25 min 12 | 29 min 00 | 38 min 57 |
| Zone 8 | 31 min 47 | 37 min 10 | 50 min 37 |
| Zone 9 | 41 min 30 | 48 min 45 | 1 h 07 |
| Zone 10 | 50 min 52 | 1 h 02 | 1 h 27 |
| Zone 11 | 1 h 05 | 1 h 19 | 1 h 51 |
| Zone 12 | 1 h 21 | 1 h 43 | 2 h 27 |
| Zone 13 | 1 h 43 | 2 h 10 | 3 h 10 |
| Zone 14 | 2 h 07 | 2 h 42 | 4 h 02 |
| Zone 15 | 2 h 31 | 3 h 20 | 5 h 00 |
| Zone 16 | 3 h 02 | 4 h 04 | 6 h 08 |
| Zone 17 | 3 h 36 | 4 h 55 | 7 h 34 |
| Zone 18 | 4 h 13 | 5 h 51 | 9 h 11 |
| Zone 19 | 4 h 57 | 6 h 55 | 11 h 04 |
| Zone 20 | 5 h 46 | 8 h 07 | 13 h 13 |
| 20-3 (fin) | 6 h 22 | 9 h 03 | 14 h 51 |

- **25 premières minutes** : jamais plus de 1 min 15 sans achat (1 min 05 avant D-46 ; table plus haut, d'avant D-46) ; la remise efface les blocages.
- **Première heure** : jamais plus de 2 min 35 sans achat.
- **Les joueurs actifs sont récompensés** : l'occasionnel met 1,4 fois plus de temps, l'AFK 2,3 fois plus. C'est surtout le nombre de sauts : la capture se fait dans la sous-zone la plus lointaine, et un enclos se renouvelle en sautant. Les 25 premières minutes restent proches pour tous (zone 6 entre 19 et 31 min).
- Le jeu n'a que 7 niveaux d'enclos (22 places, T-409 pour la suite) : avec 7 niveaux seulement, le modèle donnait presque le même rythme (fin en 5 h 22, avant D-46).
- Le modèle se relance dans Studio : coller `outils/equilibrage/progression.luau` dans execute_luau (contexte Edit) ou la barre de commande, après avoir choisi `MODE` : `rythme` (médiane de quatre parties), `debut` (les 25 premières minutes, événement par événement), `tables`. `progression.py` garde les réglages du 2026-12-09.

## Après la sous-zone 20-3 : la collection

La progression principale dure 6 h 20 (appliqué) à 9 h (occasionnel), 15 h sans jouer activement (D-46). Ensuite (et pendant), la durée de vie vient de la chasse, à chances fixes (un saut ≈ 15 s en fin de couloir ; chances de mutation et de taille × 1,61 avec la 60e paire) :

| Objectif | Chance par saut | Sauts en moyenne | Temps de saut |
| --- | --- | --- | --- |
| Index d'une zone hors secret | 5 % pour le plus rare | 20 | quelques minutes |
| Secret d'une zone | 0,1 % | 1 000 | 4 h |
| Les vingt secrets | | 20 000 | 80 h |
| Mutation Galaxie | 0,08 % (60e paire) | 1 250 | 5 h |
| Taille Titan | 0,032 % (60e paire) | 3 100 | 13 h |
| Titan Galaxie (le Graal) | 0,000 026 % (60e paire) | 3 900 000 | hors de portée sans chance du serveur ni saut chanceux |

Un enclos plein (60 places) de légendaires et de secrets mutés est l'objectif des plus acharnés ; les chances du serveur et les sauts chanceux ([[Monétisation]]) servent surtout ici.

## Pour plus tard (à décider en équipe)

- **Renaissance** : repartir de la zone 1 avec un multiplicateur permanent (idée [[Loucas - Rebirth et talents]]). Avec 6 à 7 h de progression (D-45, D-46), elle devient utile tôt : à décider en équipe.
- Les multiplicateurs se multiplient entre eux (passes × index × chance du serveur) : chaque nouveau bonus passe d'abord par le modèle.

## À surveiller en jouant

- **Les 25 premières minutes** avec un compte neuf (T-308) : zone 7 vers 24 min, un achat au moins par minute, les captures garanties au bon moment. Le modèle ne connaît pas encore la pastille réelle (T-302) : si les squats vont moins vite, baisser `Squat.SUEUR_NIVEAU_1`.
- **La durée totale** dépend beaucoup de `Squat.CROISSANCE_NIVEAU` : ne la changer qu'avec le modèle. Pour allonger ou raccourcir le jeu, jouer plutôt sur `CROISSANCE_PRIX_CAGE` et la croissance des paires (× 3) ou sur la remise du début (`Squat.REMISE*`), puis régénérer les prix de `Config/Chaussures` et `Config/Enclos`.
- La fin du jeu : une sous-zone toutes les 10 à 15 minutes en zone 20.
- La part des dollars gagnés en vendant : si les joueurs vendent tout au lieu de remplir l'enclos, baisser `VENTE`.
- L'index ne donne pas encore son bonus (+ 2 %) ni son coffre en jeu : le modèle ne les compte pas ; quand ils seront branchés, le jeu ira un peu plus vite (relancer le modèle).
- Les très grands nombres (jusqu'à 10³⁶) : vérifier l'affichage et la sauvegarde à T-308.
