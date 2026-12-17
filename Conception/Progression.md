# Progression

L'équilibrage complet du jeu, du premier saut à la sous-zone 20-3. Fait à T-104 pour dix zones (D-26), refait à T-106 pour vingt zones (D-35), puis refait de zéro le 2026-12-09 (P1, D-43, 15 premières minutes très récompensantes, ~140 h), puis **accéléré le 2026-12-10** (T-610, P2, choix de Loucas, D-45) : **25 premières minutes sans aucun blocage**, puis de plus en plus dur, **fin du couloir en 5 h 30** (joueur appliqué) ; le bonus des chaussures baissé le même jour (D-46) la porte à **6 h 20**. **Mesuré en jeu le 2026-12-15** (T-308, P2, D-58) avec un joueur automatique : le vrai jeu allait bien plus lentement que le modèle (un saut dure ~16 s et non 10,5 s, et un quart du temps part en gestes) ; avec le modèle recalé sur cette mesure, sueur et prix ont été baissés pour retrouver l'objectif : **zone 7 à 24 min, fin du couloir en 5 h 40** (joueur appliqué). Les formules et les tables viennent du modèle `outils/equilibrage/progression.luau` (version Luau de `progression.py`, à lancer dans Studio), qui suit les vraies règles du jeu (capture dans la sous-zone d'atterrissage, D-40 et D-41 ; anneaux ; durée réelle d'un saut ; premières captures scénarisées) et fait jouer trois joueurs automatiques ; les valeurs vivent dans `src/shared/Config/` (`Squat`, `Animaux`, `Mutations`, `Tailles`, `Chaussures`, `Enclos`). Voir [[Économie]], [[Entraînement]], [[Saut]], [[Chaussures]], [[Animaux]], [[Enclos]].

## Le principe : une porte, une monnaie

Depuis D-41, la seule porte est la **distance** : on attrape un animal de la sous-zone où l'on atterrit. Plus loin, les animaux valent plus (× 2,45 par sous-zone). La distance vient des niveaux de squat, les niveaux de la sueur, la sueur de la **cage à squat**, achetée en dollars ([[Entraînement]]). Les dollars viennent des animaux de l'enclos.

Trois achats par sous-zone environ : un niveau de **cage** (× 2 de sueur), une paire de **chaussures** (plus de chances de mutation et de taille, donc des animaux plus précieux, [[Chaussures]]) et, une sous-zone sur deux ou trois, un niveau d'**enclos** (+ 2 places). Le joueur alterne : il saute pour remplir et renouveler l'enclos, il s'entraîne pendant que l'enclos rapporte, il achète, il va plus loin.

**Ce qui fixe la durée** : la sueur demandée double à chaque sous-zone, exactement comme la cage suivante (+ 0,579 % par niveau = 2^(1/120)) ; ce sont donc les **prix** qui ralentissent le jeu : × 2,95 par niveau de cage ou de paire (× 3,95 jusqu'au 2026-12-09, × 3 jusqu'au 2026-12-15), contre × 2,45 pour la valeur des animaux. La **remise du début** (`Squat.remise`) rend les premiers achats bien moins chers : × 0,12 au 2e niveau, × 0,1 au 18e (fin de la zone 6, vers 25 min), puis elle s'efface jusqu'au 34e (zone 12), où les prix sont pleins. Les prix grimpent donc plus vite que les revenus entre les zones 7 et 12 : c'est là que le jeu se durcit. Chaque sous-zone dure 1 à 2 min jusqu'à 25 min, puis de plus en plus : une dizaine de minutes en zone 15, une quinzaine à la fin.

**Pourquoi ce choix** : la durée totale est très sensible à la sueur. À + 0,6 % par niveau au lieu de + 0,579 %, le jeu passe de 140 h à plus de 400 h, et l'écart entre joueurs appliqués et occasionnels explose. Avec une sueur neutre (× 2 par sous-zone, comme la cage), c'est l'argent qui règle le rythme, et l'écart entre joueurs reste un facteur à peu près fixe.

## Les 25 premières minutes (objectif de D-45)

Joueur appliqué (modèle recalé à T-308, D-58) : 43 achats, jamais plus de 1 min 15 sans achat, une nouvelle sous-zone toutes les 1 à 2 min, près de 2 000 niveaux de squat, 22 espèces, et huit captures marquantes garanties.

| Temps | Ce qui arrive |
| --- | --- |
| 0:15 à 0:45 | Premiers achats : cage 5 kg (6), Baskets (14), enclos Bois II (10) |
| 1:45 | Sous-zone **1-2** |
| 4:10 | **Zone 2** (désert) |
| 7:15 | **Zone 3** (banquise) ; enclos Or |
| 11:05 | **Zone 4** |
| 14:50 | Enclos Rubis (le dernier en jeu aujourd'hui, 22 places) |
| 15:25 | **Zone 5** (forêt) |
| 20:35 | **Zone 6** |
| 24:05 | **Zone 7** : niveau ~1 960, revenu ~15 M/s |

Les captures garanties sont dans `Config/Animaux.DEBUT` (n° de capture du joueur → rang, mutation ou taille imposés) et comptées par le profil (`captures`). Le reste est tiré normalement.

## L'échelle (D-28, D-35)

- **20 zones, 60 sous-zones** de 60 m : le couloir fait 3 600 m (T-204). Ces mètres sont ceux du saut ; sur la map, les sous-zones s'allongent (D-64, [[Map]]), sans effet sur l'équilibrage.
- **Plus de 7 000 niveaux de squat** : 1 point de puissance = 0,5 m, donc 120 niveaux par sous-zone ; la sous-zone 20-3 demande le niveau 7 041.
- **60 niveaux de cage à squat**, **60 paires de chaussures**, **26 niveaux d'enclos** (10 à 60 places).
- Les nombres vont jusqu'à 10³⁶ (prix des dernières paires et cages) : dollars en NumberValue (D-28) ; le jeu abrège en K, M, Md puis aa, ab… (`Util/Nombres`), les notes en K, M, B, T, Qa, Qi, Sx, Sp, Oc, No, Dc, Ud.

## Formules

| Quoi | Formule | Config |
| --- | --- | --- |
| Puissance | 40 + 1 par niveau | `Squat.puissance` |
| Distance du saut | puissance choisie × 0,5 stud, + 2 % par anneau traversé (D-40) ; la jauge n'ajoute rien (D-27) | `Squat.distance`, `Saut` |
| Sueur pour finir le niveau n | 4,5 × 1,00579^(n − 1) (× 2 tous les 120 niveaux ; 6 avant D-58) | `Squat.sueurNiveau` |
| Sueur par répétition | 2^(cage − 1) | `Squat.sueurRepetition` |
| Répétitions | 2 par seconde, automatiques ; × 2 pendant 2,5 s par pastille touchée (× 2,5 après dix de suite), une pastille toutes les 4 à 6 s | `Squat` |
| Remise du début au niveau n | 0,12^(1 − a) × 0,1^a jusqu'au niveau 18 (a = (n − 2) / 16), puis 0,1^((34 − n) / 16) jusqu'au niveau 34, puis 1 ; enclos : bornes 8 et 15 | `Squat.remise` |
| Prix de la cage c | 50 × 2,95^(c − 2) × remise(c) (× 3 avant D-58) | `Squat.prixCage` |
| Prix de la paire p | 120 × 2,95^(p − 2) × remise(p) (× 3 avant D-58) | `Chaussures.PAIRES` |
| Chances de mutation et de taille | × (1 + 0,15 × ln p) avec la paire p (× 1,1 pour la 2e, × 1,61 pour la 60e ; D-46, avant 0,75) | `Chaussures.bonus` |
| Prix du niveau d'enclos e | 80 × 13,2^(e − 2) × remise(e, 8, 15) | `Enclos.NIVEAUX` |
| Revenu du plus commun de la sous-zone s | 2,45^(s − 1) dollars / s | `Animaux.revenu` |
| Revenu d'un animal | espèce × mutation × taille | [[Animaux]] |
| Vente | 20 × revenu par seconde | `Animaux.VENTE` |
| Premières captures | garanties aux captures 1, 2, 3, 5, 7, 10, 14, 20 | `Animaux.DEBUT` |

Pourquoi 0,5 m par point : 7 000 niveaux dans un couloir de 3 600 m, sans allonger les sous-zones ni le vol. Les niveaux restent fréquents : plusieurs par seconde au début, quelques secondes en zone 5, quelques minutes à la fin.

## Table de la progression

Une ligne par sous-zone : le niveau de squat qui l'atteint, sa paire de chaussures et le niveau de cage qu'on achète en y arrivant. Les paires 31 à 60 sont nommées avec les biomes des zones 11 à 20 (2026-12-07, P2).

| Sous-zone | Début (studs) | Niveau de squat | Paire (prix) | Cage (prix) |
| --- | --- | --- | --- | --- |
| 1-1 | 0 | 1 | Chaussons (offerte) | 1. Bois, 2 disques (départ) |
| 1-2 | 60 | 81 | Baskets (14) | 2. Bois, 4 disques (6) |
| 1-3 | 120 | 201 | Crampons (42) | 3. Bois, 6 disques (17) |
| 2-1 | 180 | 321 | Sandales (120) | 4. Fer, 2 disques (51) |
| 2-2 | 240 | 441 | Bottes de cowboy (360) | 5. Fer, 4 disques (150) |
| 2-3 | 300 | 561 | Babouches dorées (1 K) | 6. Fer, 6 disques (430) |
| 3-1 | 360 | 681 | Après-ski (3 K) | 7. Or, 2 disques (1,3 K) |
| 3-2 | 420 | 801 | Raquettes (8,9 K) | 8. Or, 4 disques (3,7 K) |
| 3-3 | 480 | 921 | Patins à glace (26 K) | 9. Or, 6 disques (11 K) |
| 4-1 | 540 | 1041 | Semelles de basalte (75 K) | 10. Forêt, 2 disques (31 K) |
| 4-2 | 600 | 1161 | Bottes de pompier (220 K) | 11. Forêt, 4 disques (92 K) |
| 4-3 | 660 | 1281 | Bottes magma (640 K) | 12. Forêt, 6 disques (270 K) |
| 5-1 | 720 | 1401 | Sabots gland (1,9 M) | 13. Récif, 2 disques (780 K) |
| 5-2 | 780 | 1521 | Chaussons renard (5,5 M) | 14. Récif, 4 disques (2,3 M) |
| 5-3 | 840 | 1641 | Bottes de bûcheron (16 M) | 15. Récif, 6 disques (6,6 M) |
| 6-1 | 900 | 1761 | Chaussures de safari (46 M) | 16. Glace, 2 disques (19 M) |
| 6-2 | 960 | 1881 | Sandales tressées (140 M) | 17. Glace, 4 disques (56 M) |
| 6-3 | 1020 | 2001 | Bottes zèbre (390 M) | 18. Glace, 6 disques (160 M) |
| 7-1 | 1080 | 2121 | Bottes d'explorateur (1,3 B) | 19. Diamant, 2 disques (560 M) |
| 7-2 | 1140 | 2241 | Sandales feuille (4,6 B) | 20. Diamant, 4 disques (1,9 B) |
| 7-3 | 1200 | 2361 | Baskets toucan (16 B) | 21. Diamant, 6 disques (6,5 B) |
| 8-1 | 1260 | 2481 | Cuissardes de pêcheur (53 B) | 22. Mécanique, 2 disques (22 B) |
| 8-2 | 1320 | 2601 | Sabots nénuphar (180 B) | 23. Mécanique, 4 disques (75 B) |
| 8-3 | 1380 | 2721 | Bottes crocodile (620 B) | 24. Mécanique, 6 disques (260 B) |
| 9-1 | 1440 | 2841 | Chaussures de randonnée (2,1 T) | 25. Rubis, 2 disques (880 B) |
| 9-2 | 1500 | 2961 | Mocassins à franges (7,2 T) | 26. Rubis, 4 disques (3 T) |
| 9-3 | 1560 | 3081 | Bottes cactus (24 T) | 27. Rubis, 6 disques (10 T) |
| 10-1 | 1620 | 3201 | Chaussons d'escalade (83 T) | 28. Sakura, 2 disques (35 T) |
| 10-2 | 1680 | 3321 | Bottes d'alpinisme (280 T) | 29. Sakura, 4 disques (120 T) |
| 10-3 | 1740 | 3441 | Bottes de glacier (960 T) | 30. Sakura, 6 disques (400 T) |
| 11-1 | 1800 | 3561 | Chaussons cumulus (3,3 Qa) | 31. Émeraude, 2 disques (1,4 Qa) |
| 11-2 | 1860 | 3681 | Bottes arc-en-ciel (11 Qa) | 32. Émeraude, 4 disques (4,7 Qa) |
| 11-3 | 1920 | 3801 | Bottes montgolfière (38 Qa) | 33. Émeraude, 6 disques (16 Qa) |
| 12-1 | 1980 | 3921 | Tennis guimauve (130 Qa) | 34. Bonbon, 2 disques (54 Qa) |
| 12-2 | 2040 | 4041 | Bottes réglisse (380 Qa) | 35. Bonbon, 4 disques (160 Qa) |
| 12-3 | 2100 | 4161 | Baskets sucre d'orge (1,1 Qi) | 36. Bonbon, 6 disques (470 Qa) |
| 13-1 | 2160 | 4281 | Sabots quartz (3,3 Qi) | 37. Saphir, 2 disques (1,4 Qi) |
| 13-2 | 2220 | 4401 | Baskets prisme (9,8 Qi) | 38. Saphir, 4 disques (4,1 Qi) |
| 13-3 | 2280 | 4521 | Bottes diamant (29 Qi) | 39. Saphir, 6 disques (12 Qi) |
| 14-1 | 2340 | 4641 | Bottes de pluie (86 Qi) | 40. Obsidienne, 2 disques (36 Qi) |
| 14-2 | 2400 | 4761 | Baskets éclair (250 Qi) | 41. Obsidienne, 4 disques (110 Qi) |
| 14-3 | 2460 | 4881 | Bottes tonnerre (740 Qi) | 42. Obsidienne, 6 disques (310 Qi) |
| 15-1 | 2520 | 5001 | Sabots champignon (2,2 Sx) | 43. Lave, 2 disques (920 Qi) |
| 15-2 | 2580 | 5121 | Chaussons mousse (6,5 Sx) | 44. Lave, 4 disques (2,7 Sx) |
| 15-3 | 2640 | 5241 | Bottes lucioles (19 Sx) | 45. Lave, 6 disques (8 Sx) |
| 16-1 | 2700 | 5361 | Pantoufles royales (56 Sx) | 46. Foudre, 2 disques (24 Sx) |
| 16-2 | 2760 | 5481 | Solerets de chevalier (170 Sx) | 47. Foudre, 4 disques (69 Sx) |
| 16-3 | 2820 | 5601 | Bottes de sept lieues (490 Sx) | 48. Foudre, 6 disques (200 Sx) |
| 17-1 | 2880 | 5721 | Sabots d'obsidienne (1,4 Sp) | 49. Néon, 2 disques (600 Sx) |
| 17-2 | 2940 | 5841 | Baskets de braise (4,3 Sp) | 50. Néon, 4 disques (1,8 Sp) |
| 17-3 | 3000 | 5961 | Bottes cornues (13 Sp) | 51. Néon, 6 disques (5,3 Sp) |
| 18-1 | 3060 | 6081 | Bottes lunaires (37 Sp) | 52. Arc-en-ciel, 2 disques (15 Sp) |
| 18-2 | 3120 | 6201 | Bottes antigravité (110 Sp) | 53. Arc-en-ciel, 4 disques (46 Sp) |
| 18-3 | 3180 | 6321 | Bottes-fusées (320 Sp) | 54. Arc-en-ciel, 6 disques (130 Sp) |
| 19-1 | 3240 | 6441 | Bottes martiennes (950 Sp) | 55. Cosmique, 2 disques (400 Sp) |
| 19-2 | 3300 | 6561 | Baskets à anneaux (2,8 Oc) | 56. Cosmique, 4 disques (1,2 Oc) |
| 19-3 | 3360 | 6681 | Bottes astéroïde (8,3 Oc) | 57. Cosmique, 6 disques (3,5 Oc) |
| 20-1 | 3420 | 6801 | Baskets comète (25 Oc) | 58. Galaxie, 2 disques (10 Oc) |
| 20-2 | 3480 | 6921 | Bottes nébuleuse (72 Oc) | 59. Galaxie, 4 disques (30 Oc) |
| 20-3 | 3540 | 7041 | Chaussures supernova (210 Oc) | 60. Galaxie, 6 disques (89 Oc) |


Enclos : un niveau toutes les deux ou trois sous-zones, table dans [[Enclos]]. Charges et matières des cages : [[Entraînement]].

## Rythme obtenu (modèle recalé, T-308)

Temps passé en jeu, médiane de quatre parties, sans compter les revenus hors ligne. Trois joueurs types : **appliqué** (touche presque toutes les pastilles, saute 40 % du temps, passe 3 anneaux par saut), **occasionnel** (une pastille sur deux, saute 30 % du temps, 2 anneaux), **AFK** (laisse son personnage s'entraîner, saute 12 % du temps, aucune pastille, 1 anneau) ; la colonne **sans anneau** est le joueur automatique de T-308 (toutes les pastilles, 40 % du temps à sauter, aucun anneau). Depuis la mesure de T-308, un saut dure 15,7 s plus 0,6 s par anneau (plus jusqu'à 3,5 s pour les longs vols), et un quart du temps part en gestes (poser, vendre, acheter, aller d'un endroit à l'autre).

| Arrivée en | Appliqué | Occasionnel | AFK | Sans anneau |
| --- | --- | --- | --- | --- |
| 1-2 | 1 min 45 | 1 min 57 | 2 min 07 | 1 min 42 |
| 1-3 | 2 min 57 | 3 min 15 | 3 min 45 | 2 min 50 |
| Zone 2 | 4 min 05 | 4 min 32 | 5 min 05 | 3 min 57 |
| Zone 3 | 7 min 15 | 8 min 42 | 10 min 45 | 7 min 32 |
| Zone 4 | 11 min 10 | 13 min 02 | 16 min 30 | 11 min 55 |
| Zone 5 | 15 min 00 | 18 min 22 | 22 min 55 | 16 min 00 |
| Zone 6 | 19 min 17 | 23 min 25 | 31 min 27 | 21 min 47 |
| Zone 7 | 24 min 07 | 29 min 50 | 39 min 15 | 29 min 10 |
| Zone 8 | 31 min 27 | 37 min 55 | 50 min 05 | 38 min 57 |
| Zone 9 | 40 min 25 | 48 min 32 | 1 h 05 | 51 min 15 |
| Zone 10 | 49 min 45 | 1 h 02 | 1 h 22 | 1 h 07 |
| Zone 11 | 1 h 02 | 1 h 20 | 1 h 48 | 1 h 29 |
| Zone 12 | 1 h 17 | 1 h 42 | 2 h 22 | 1 h 56 |
| Zone 13 | 1 h 37 | 2 h 09 | 3 h 06 | 2 h 32 |
| Zone 14 | 2 h 00 | 2 h 39 | 3 h 54 | 3 h 12 |
| Zone 15 | 2 h 22 | 3 h 13 | 4 h 49 | 3 h 58 |
| Zone 16 | 2 h 50 | 3 h 50 | 5 h 58 | 4 h 54 |
| Zone 17 | 3 h 19 | 4 h 34 | 7 h 12 | 6 h 00 |
| Zone 18 | 3 h 52 | 5 h 21 | 8 h 38 | 7 h 17 |
| Zone 19 | 4 h 28 | 6 h 13 | 10 h 09 | 8 h 44 |
| Zone 20 | 5 h 09 | 7 h 14 | 11 h 50 | 10 h 30 |
| 20-3 (fin) | 5 h 40 | 8 h 02 | 13 h 14 | 11 h 53 |

- **25 premières minutes** : jamais plus de 1 min 15 sans achat ; la remise efface les blocages.
- **Première heure** : jamais plus de 2 min 55 sans achat.
- **Les joueurs actifs sont récompensés** : l'occasionnel met 1,4 fois plus de temps, l'AFK 2,3 fois plus. C'est surtout le nombre de sauts : la capture se fait dans la sous-zone la plus lointaine, et un enclos se renouvelle en sautant.
- **Les anneaux comptent beaucoup** (T-308) : + 2 % de distance chacun, soit une sous-zone d'avance de temps en temps, qui se cumule. Sans aucun anneau, la fin du couloir prend deux fois plus de temps (11 h 50 au lieu de 5 h 40). Le nombre d'anneaux que passent vraiment les joueurs reste à observer (T-804, bêta).
- **Mesure en jeu (T-308, 2026-12-15)** : avec l'ancien réglage (sueur 6, prix × 3), le joueur automatique (`outils/equilibrage/joueur_auto.luau`, voir [[Économie]]) arrivait en 3-1 à 8 min 54, en 4-1 à 13 min 33 et en 4-2 à 15 min 10 ; le modèle recalé (saut 15,7 s, 75 % de temps utile) donne 8 min 40, 13 min 20 et 14 min 50, à 3 % près. Le joueur appliqué y aurait atteint la zone 7 en 30 min 30 et la fin en 7 h 45 ; le joueur sans anneau, la zone 7 en 34 min et la fin en 16 h 45. **Contrôle après réglage** (même bot, 23 min) : 3-1 à 6 min 42, 4-1 à 11 min 29, 5-1 à 16 min 22, 6-1 à 22 min 11, pour 7 min 32, 11 min 55, 16 min 00 et 21 min 47 au modèle (colonne sans anneau) : à 11 % près au début, 2 % ensuite ; jamais plus de 1 min 19 sans achat.
- Les 26 niveaux d'enclos (10 à 60 places) sont en jeu depuis T-409 (2026-12-15) ; le bot de T-308 n'en avait que 7.
- Le modèle se relance dans Studio : coller `outils/equilibrage/progression.luau` dans execute_luau (contexte Edit) ou la barre de commande, après avoir choisi `MODE` : `rythme` (médiane de quatre parties), `debut` (les 25 premières minutes, événement par événement), `tables`. Pour un essai sans toucher au fichier : `_G.PROGRESSION_REGLAGES = { SUEUR_NIVEAU_1 = 4, PROFILS = { "actif", "bot" }, … }` avant de le lancer. `progression.py` garde les réglages du 2026-12-09.

## Après la sous-zone 20-3 : la collection

La progression principale dure 5 h 40 (appliqué) à 8 h (occasionnel), 13 h sans jouer activement (D-58). Ensuite (et pendant), la durée de vie vient de la chasse, à chances fixes (un saut ≈ 15 s en fin de couloir ; chances de mutation et de taille × 1,61 avec la 60e paire) :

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

- **Renaissance** : repartir de la zone 1 avec un multiplicateur permanent (idée [[Loucas - Rebirth et talents]]). Avec 6 à 8 h de progression (D-45, D-46, D-58), elle devient utile tôt : à décider en équipe.
- Les multiplicateurs se multiplient entre eux (passes × index × chance du serveur) : chaque nouveau bonus passe d'abord par le modèle.

## À surveiller en jouant

- **Les 25 premières minutes** : mesurées par le joueur automatique à T-308 (voir plus haut). Reste à les jouer à la main avec un compte neuf, pour le ressenti et les anneaux réellement passés (T-801, T-804).
- **La durée totale** dépend beaucoup de `Squat.CROISSANCE_NIVEAU` : ne la changer qu'avec le modèle. Pour allonger ou raccourcir le jeu, jouer plutôt sur `CROISSANCE_PRIX_CAGE` et la croissance des paires (× 2,95) ou sur la remise du début (`Squat.REMISE*`), puis régénérer les prix de `Config/Chaussures` et `Config/Enclos`.
- La fin du jeu : une sous-zone toutes les 10 à 15 minutes en zone 20.
- La part des dollars gagnés en vendant : si les joueurs vendent tout au lieu de remplir l'enclos, baisser `VENTE`.
- L'index ne donne pas encore son bonus (+ 2 %) ni son coffre en jeu : le modèle ne les compte pas ; quand ils seront branchés, le jeu ira un peu plus vite (relancer le modèle).
- Les très grands nombres (jusqu'à 10³⁶) : argent jusqu'à 10²⁴ manié sans erreur par le joueur automatique (T-308) ; sauvegarde et affichage vérifiés jusqu'à 10³⁰⁰ le 2026-12-15 ([[Économie]]).
