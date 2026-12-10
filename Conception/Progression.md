# Progression

L'équilibrage complet du jeu, du premier saut à la sous-zone 20-3. Fait à T-104 pour dix zones (D-26), refait à T-106 pour vingt zones (D-35), puis **refait de zéro le 2026-12-09** (P1, demande de KHALDI, D-43) pour des **15 premières minutes très récompensantes** et ~140 h jusqu'au bout. Les formules et les tables viennent du modèle `outils/equilibrage/progression.py`, qui suit les vraies règles du jeu (capture dans la sous-zone d'atterrissage, D-40 et D-41 ; anneaux ; durée réelle d'un saut ; premières captures scénarisées) et fait jouer trois joueurs automatiques ; les valeurs vivent dans `src/shared/Config/` (`Squat`, `Animaux`, `Mutations`, `Tailles`, `Chaussures`, `Enclos`). Voir [[Économie]], [[Entraînement]], [[Saut]], [[Chaussures]], [[Animaux]], [[Enclos]].

## Le principe : une porte, une monnaie

Depuis D-41, la seule porte est la **distance** : on attrape un animal de la sous-zone où l'on atterrit. Plus loin, les animaux valent plus (× 2,45 par sous-zone). La distance vient des niveaux de squat, les niveaux de la sueur, la sueur de la **cage à squat**, achetée en dollars ([[Entraînement]]). Les dollars viennent des animaux de l'enclos.

Trois achats par sous-zone environ : un niveau de **cage** (× 2 de sueur), une paire de **chaussures** (plus de chances de mutation et de taille, donc des animaux plus précieux, [[Chaussures]]) et, une sous-zone sur deux ou trois, un niveau d'**enclos** (+ 2 places). Le joueur alterne : il saute pour remplir et renouveler l'enclos, il s'entraîne pendant que l'enclos rapporte, il achète, il va plus loin.

**Ce qui fixe la durée** : la sueur demandée double à chaque sous-zone, exactement comme la cage suivante (+ 0,579 % par niveau = 2^(1/120)) ; ce sont donc les **prix** qui ralentissent le jeu : × 3,95 par niveau de cage ou de paire, contre × 2,45 pour la valeur des animaux. Chaque sous-zone dure un peu plus que la précédente : 2 à 3 min au début, une quinzaine d'heures à la fin.

**Pourquoi ce choix** : la durée totale est très sensible à la sueur. À + 0,6 % par niveau au lieu de + 0,579 %, le jeu passe de 140 h à plus de 400 h, et l'écart entre joueurs appliqués et occasionnels explose. Avec une sueur neutre (× 2 par sous-zone, comme la cage), c'est l'argent qui règle le rythme, et l'écart entre joueurs reste un facteur à peu près fixe.

## Les 15 premières minutes (objectif de D-43)

Joueur appliqué (modèle, trois parties) : un achat toutes les 25 à 95 s, une nouvelle sous-zone toutes les 2 à 3 min, plus de 600 niveaux de squat, une douzaine d'espèces nouvelles, et huit captures marquantes garanties.

| Temps | Ce qui arrive |
| --- | --- |
| 0:10 | Premier saut, premier animal (toujours le plus commun) |
| 0:45 | 2e capture : le 2e animal de la sous-zone ; cage 5 kg (50) |
| 1:10 à 1:35 | Enclos Bois II (80), Baskets (120) ; 3e capture : mutation **Dorée** |
| 2:15 à 2:45 | Cage 10 kg (200) ; 5e capture : taille **Grand** ; sous-zone **1-2** |
| 3:35 | 7e capture : le plus rare de la sous-zone |
| 5:00 à 5:25 | Sous-zone **1-3**, enclos Bois III ; 10e capture : mutation **Cristal** |
| 7:30 à 7:45 | **Zone 2** (désert) ; 14e capture : le plus rare, taille **Énorme** |
| 11:15 à 12:00 | 20e capture : mutation **Flamme** ; enclos Fer |
| **14:55** | **Zone 3** (banquise) : niveau ~650, 15 à 16 achats, 11 à 13 espèces à l'index |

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
| Prix de la cage c | 50 × 3,95^(c − 2) | `Squat.prixCage` |
| Prix de la paire p | 120 × 3,95^(p − 2) | `Chaussures.PAIRES` |
| Chances de mutation et de taille | × (1 + 0,75 × ln p) avec la paire p (× 1,52 pour la 2e, × 4,07 pour la 60e) | `Chaussures.bonus` |
| Prix du niveau d'enclos e | 80 × 25,2^(e − 2) | `Enclos.NIVEAUX` |
| Revenu du plus commun de la sous-zone s | 2,45^(s − 1) dollars / s | `Animaux.revenu` |
| Revenu d'un animal | espèce × mutation × taille | [[Animaux]] |
| Vente | 20 × revenu par seconde | `Animaux.VENTE` |
| Premières captures | garanties aux captures 1, 2, 3, 5, 7, 10, 14, 20 | `Animaux.DEBUT` |

Pourquoi 0,5 stud par point : 7 000 niveaux dans un couloir de 3 600 studs, sans allonger les sous-zones ni le vol. Les niveaux restent fréquents : plusieurs par seconde au début, quelques secondes en zone 5, quelques minutes à la fin.

## Table de la progression

Une ligne par sous-zone : le niveau de squat qui l'atteint, sa paire de chaussures et le niveau de cage qu'on achète en y arrivant. Les paires 31 à 60 sont nommées avec les biomes des zones 11 à 20 (2026-12-07, P2).

| Sous-zone | Début (studs) | Niveau de squat | Paire (prix) | Cage (prix) |
| --- | --- | --- | --- | --- |
| 1-1 | 0 | 1 | Chaussons (offerte) | 1. Barre à vide (départ) |
| 1-2 | 60 | 81 | Baskets (120) | 2. 5 kg (50) |
| 1-3 | 120 | 201 | Crampons (470) | 3. 10 kg (200) |
| 2-1 | 180 | 321 | Sandales (1,9 K) | 4. 20 kg (780) |
| 2-2 | 240 | 441 | Bottes de cowboy (7,4 K) | 5. 50 kg (3,1 K) |
| 2-3 | 300 | 561 | Babouches dorées (29 K) | 6. 100 kg (12 K) |
| 3-1 | 360 | 681 | Après-ski (120 K) | 7. 200 kg (48 K) |
| 3-2 | 420 | 801 | Raquettes (460 K) | 8. Pneu de tracteur (190 K) |
| 3-3 | 480 | 921 | Patins à glace (1,8 M) | 9. Enclume (750 K) |
| 4-1 | 540 | 1041 | Semelles de basalte (7,1 M) | 10. Coffre-fort (3 M) |
| 4-2 | 600 | 1161 | Bottes de pompier (28 M) | 11. Piano (12 M) |
| 4-3 | 660 | 1281 | Bottes magma (110 M) | 12. Voiture (46 M) |
| 5-1 | 720 | 1401 | Sabots gland (440 M) | 13. Éléphant (180 M) |
| 5-2 | 780 | 1521 | Chaussons renard (1,7 B) | 14. Camion (720 M) |
| 5-3 | 840 | 1641 | Bottes de bûcheron (6,8 B) | 15. Bus (2,8 B) |
| 6-1 | 900 | 1761 | Chaussures de safari (27 B) | 16. Baleine (11 B) |
| 6-2 | 960 | 1881 | Sandales tressées (110 B) | 17. Locomotive (44 B) |
| 6-3 | 1020 | 2001 | Bottes zèbre (420 B) | 18. Avion (180 B) |
| 7-1 | 1080 | 2121 | Bottes d'explorateur (1,7 T) | 19. Fusée (690 B) |
| 7-2 | 1140 | 2241 | Sandales feuille (6,6 T) | 20. Paquebot (2,7 T) |
| 7-3 | 1200 | 2361 | Baskets toucan (26 T) | 21. Pyramide (11 T) |
| 8-1 | 1260 | 2481 | Cuissardes de pêcheur (100 T) | 22. Gratte-ciel (43 T) |
| 8-2 | 1320 | 2601 | Sabots nénuphar (410 T) | 23. Iceberg (170 T) |
| 8-3 | 1380 | 2721 | Bottes crocodile (1,6 Qa) | 24. Montagne (670 T) |
| 9-1 | 1440 | 2841 | Chaussures de randonnée (6,3 Qa) | 25. Météorite (2,6 Qa) |
| 9-2 | 1500 | 2961 | Mocassins à franges (25 Qa) | 26. Golem de pierre (10 Qa) |
| 9-3 | 1560 | 3081 | Bottes cactus (99 Qa) | 27. Dragon (41 Qa) |
| 10-1 | 1620 | 3201 | Chaussons d'escalade (390 Qa) | 28. Château fort (160 Qa) |
| 10-2 | 1680 | 3321 | Bottes d'alpinisme (1,5 Qi) | 29. Kraken (640 Qa) |
| 10-3 | 1740 | 3441 | Bottes de glacier (6,1 Qi) | 30. Volcan (2,5 Qi) |
| 11-1 | 1800 | 3561 | Chaussons cumulus (24 Qi) | 31. Île flottante (10 Qi) |
| 11-2 | 1860 | 3681 | Bottes arc-en-ciel (95 Qi) | 32. Gâteau géant (40 Qi) |
| 11-3 | 1920 | 3801 | Bottes montgolfière (370 Qi) | 33. Cristal géant (160 Qi) |
| 12-1 | 1980 | 3921 | Tennis guimauve (1,5 Sx) | 34. Nuage d'orage (620 Qi) |
| 12-2 | 2040 | 4041 | Bottes réglisse (5,8 Sx) | 35. Arbre-monde (2,4 Sx) |
| 12-3 | 2100 | 4161 | Baskets sucre d'orge (23 Sx) | 36. Titan de fer (9,6 Sx) |
| 13-1 | 2160 | 4281 | Sabots quartz (91 Sx) | 37. Colosse de lave (38 Sx) |
| 13-2 | 2220 | 4401 | Baskets prisme (360 Sx) | 38. Ville (150 Sx) |
| 13-3 | 2280 | 4521 | Bottes diamant (1,4 Sp) | 39. Glacier (590 Sx) |
| 14-1 | 2340 | 4641 | Bottes de pluie (5,6 Sp) | 40. Continent (2,3 Sp) |
| 14-2 | 2400 | 4761 | Baskets éclair (22 Sp) | 41. Satellite (9,3 Sp) |
| 14-3 | 2460 | 4881 | Bottes tonnerre (88 Sp) | 42. Station spatiale (37 Sp) |
| 15-1 | 2520 | 5001 | Sabots champignon (350 Sp) | 43. Astéroïde (140 Sp) |
| 15-2 | 2580 | 5121 | Chaussons mousse (1,4 Oc) | 44. Comète (570 Sp) |
| 15-3 | 2640 | 5241 | Bottes lucioles (5,4 Oc) | 45. Lune (2,3 Oc) |
| 16-1 | 2700 | 5361 | Pantoufles royales (21 Oc) | 46. Planète rouge (8,9 Oc) |
| 16-2 | 2760 | 5481 | Solerets de chevalier (84 Oc) | 47. Planète à anneaux (35 Oc) |
| 16-3 | 2820 | 5601 | Bottes de sept lieues (330 Oc) | 48. Géante gazeuse (140 Oc) |
| 17-1 | 2880 | 5721 | Sabots d'obsidienne (1,3 No) | 49. Naine blanche (550 Oc) |
| 17-2 | 2940 | 5841 | Baskets de braise (5,2 No) | 50. Soleil (2,2 No) |
| 17-3 | 3000 | 5961 | Bottes cornues (21 No) | 51. Géante rouge (8,6 No) |
| 18-1 | 3060 | 6081 | Bottes lunaires (81 No) | 52. Étoile à neutrons (34 No) |
| 18-2 | 3120 | 6201 | Bottes antigravité (320 No) | 53. Pulsar (130 No) |
| 18-3 | 3180 | 6321 | Bottes-fusées (1,3 Dc) | 54. Amas d'étoiles (530 No) |
| 19-1 | 3240 | 6441 | Bottes martiennes (5 Dc) | 55. Nébuleuse (2,1 Dc) |
| 19-2 | 3300 | 6561 | Baskets à anneaux (20 Dc) | 56. Galaxie spirale (8,2 Dc) |
| 19-3 | 3360 | 6681 | Bottes astéroïde (78 Dc) | 57. Quasar (32 Dc) |
| 20-1 | 3420 | 6801 | Baskets comète (310 Dc) | 58. Trou noir (130 Dc) |
| 20-2 | 3480 | 6921 | Bottes nébuleuse (1,2 Ud) | 59. Amas de galaxies (510 Dc) |
| 20-3 | 3540 | 7041 | Chaussures supernova (4,8 Ud) | 60. Univers (2 Ud) |


Enclos : un niveau toutes les deux ou trois sous-zones, table dans [[Enclos]]. Charges et matières des cages : [[Entraînement]].

## Rythme obtenu (modèle)

Temps passé en jeu, médiane de quatre parties, sans compter les revenus hors ligne. Trois joueurs types : **appliqué** (touche presque toutes les pastilles, saute 40 % du temps, passe 3 anneaux par saut), **occasionnel** (une pastille sur deux, saute 30 % du temps, 2 anneaux), **AFK** (laisse son personnage s'entraîner, saute 12 % du temps, aucune pastille, 1 anneau). Un saut dure 10,5 à 14 s plus 0,6 s par anneau.

| Arrivée en | Appliqué | Occasionnel | AFK |
| --- | --- | --- | --- |
| 1-2 | 2 min 47 | 3 min 02 | 3 min 32 |
| 1-3 | 5 min 07 | 5 min 45 | 7 min 05 |
| Zone 2 | 7 min 30 | 8 min 25 | 10 min 42 |
| Zone 3 | 14 min 55 | 17 min 15 | 22 min 02 |
| Zone 4 | 25 min 32 | 30 min 12 | 38 min 15 |
| Zone 5 | 40 min 32 | 47 min 42 | 1 h 03 |
| Zone 6 | 1 h 00 | 1 h 12 | 1 h 37 |
| Zone 7 | 1 h 28 | 1 h 45 | 2 h 23 |
| Zone 8 | 2 h 07 | 2 h 35 | 3 h 31 |
| Zone 9 | 3 h 00 | 3 h 40 | 5 h 00 |
| Zone 10 | 4 h 09 | 5 h 16 | 7 h 15 |
| Zone 11 | 5 h 47 | 7 h 22 | 10 h 28 |
| Zone 12 | 7 h 40 | 10 h 09 | 14 h 50 |
| Zone 13 | 10 h 26 | 14 h 11 | 21 h 08 |
| Zone 14 | 14 h 27 | 20 h 05 | 30 h 27 |
| Zone 15 | 19 h 33 | 28 h 16 | 44 h 32 |
| Zone 16 | 27 h 03 | 40 h 28 | 66 h 56 |
| Zone 17 | 38 h 04 | 59 h 57 | 99 h 49 |
| Zone 18 | 53 h 44 | 86 h 37 | 146 h 49 |
| Zone 19 | 77 h 30 | 128 h 43 | 226 h 19 |
| Zone 20 | 111 h 31 | 192 h 30 | 350 h 00 |
| 20-3 (fin) | 143 h 17 | 246 h 43 | 458 h 47 |

- **15 premières minutes** : jamais plus de 1 min 35 sans achat (table plus haut).
- **Première heure** : jamais plus de 5 min sans achat (4 min 55 au plus, règle de [[Boucles de gameplay]], de justesse).
- **Les joueurs actifs sont récompensés** : l'occasionnel met 1,7 fois plus de temps, l'AFK 3 fois plus. C'est surtout le nombre de sauts : la capture se fait dans la sous-zone la plus lointaine, et un enclos se renouvelle en sautant. Les 15 premières minutes restent proches pour tous (zone 3 entre 15 et 22 min).
- Le modèle se relance avec `python outils/equilibrage/progression.py` (rythme médian) ; modes `actif`, `occasionnel`, `afk` (une partie détaillée), `debut` (les 15 premières minutes, événement par événement), `tables`.

## Après la sous-zone 20-3 : la collection

La progression principale dure 140 h (appliqué) à 250 h (occasionnel). Ensuite (et pendant), la durée de vie vient de la chasse, à chances fixes (un saut ≈ 15 s en fin de couloir ; chances de mutation et de taille × 4,07 avec la 60e paire) :

| Objectif | Chance par saut | Sauts en moyenne | Temps de saut |
| --- | --- | --- | --- |
| Index d'une zone hors secret | 5 % pour le plus rare | 20 | quelques minutes |
| Secret d'une zone | 0,1 % | 1 000 | 4 h |
| Les vingt secrets | | 20 000 | 80 h |
| Mutation Galaxie | 0,2 % (60e paire) | 500 | 2 h |
| Taille Titan | 0,08 % (60e paire) | 1 250 | 5 h |
| Titan Galaxie (le Graal) | 0,000 17 % (60e paire) | 600 000 | hors de portée sans chance du serveur ni saut chanceux |

Un enclos plein (60 places) de légendaires et de secrets mutés est l'objectif des plus acharnés ; les chances du serveur et les sauts chanceux ([[Monétisation]]) servent surtout ici.

## Pour plus tard (à décider en équipe)

- **Renaissance** : repartir de la zone 1 avec un multiplicateur permanent (idée [[Loucas - Rebirth et talents]]). Avec 140 h de progression, elle n'est utile qu'après la mise à jour qui suivra le lancement.
- Les multiplicateurs se multiplient entre eux (passes × index × chance du serveur) : chaque nouveau bonus passe d'abord par le modèle.

## À surveiller en jouant

- **Les 15 premières minutes** avec un compte neuf (T-308) : zone 3 vers 15 min, un achat au moins par minute et demie, les captures garanties au bon moment. Le modèle ne connaît pas encore la pastille réelle (T-302) : si les squats vont moins vite, baisser `Squat.SUEUR_NIVEAU_1`.
- **La durée totale** dépend beaucoup de `Squat.CROISSANCE_NIVEAU` : ne la changer qu'avec le modèle. Pour allonger ou raccourcir le jeu, jouer plutôt sur `CROISSANCE_PRIX_CAGE` et la croissance des paires (× 3,95), puis régénérer les prix de `Config/Chaussures` et `Config/Enclos`.
- La fin du jeu : un niveau toutes les 5 minutes environ en zone 20.
- La part des dollars gagnés en vendant : si les joueurs vendent tout au lieu de remplir l'enclos, baisser `VENTE`.
- L'index ne donne pas encore son bonus (+ 2 %) ni son coffre en jeu : le modèle ne les compte pas ; quand ils seront branchés, le jeu ira un peu plus vite (relancer le modèle).
- Les très grands nombres (jusqu'à 10³⁶) : vérifier l'affichage et la sauvegarde à T-308.
