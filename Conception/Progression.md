# Progression

L'équilibrage complet du jeu, du premier saut à la sous-zone 20-3. Fait à T-104 pour dix zones (2026-12-02, D-26), refait à T-106 pour **vingt zones** (2026-12-03, P1 à la demande de KHALDI, D-28 et D-35). Les formules et les tables viennent du modèle `outils/equilibrage/progression.py`, qui fait jouer des joueurs automatiques ; les valeurs vivent dans `src/shared/Config/` (`Squat`, `Animaux`, `Mutations`, `Tailles`, `Chaussures`, `Enclos`, `Saut`). Voir [[Économie]], [[Entraînement]], [[Saut]], [[Chaussures]], [[Animaux]], [[Enclos]].

## Le principe : deux portes, une monnaie

Pour attraper les animaux d'une sous-zone, il faut **les deux** :

1. **L'atteindre** : assez de puissance, donc de niveaux de squat ([[Entraînement]]). Les niveaux viennent de la sueur, et la sueur de la **cage à squat**, achetée en dollars.
2. **Avoir les bonnes chaussures** : sans la paire de la sous-zone, on n'attrape que le plus commun, et pas à chaque fois ([[Chaussures]]).

Les dollars viennent des animaux de l'enclos. Chaque sous-zone a donc **trois achats** : sa paire de chaussures, son niveau de cage, et un niveau d'enclos un peu plus souvent qu'une zone sur deux. Le joueur alterne : il saute pour remplir l'enclos, il s'entraîne pendant que l'enclos rapporte, il achète, il va plus loin.

Les prix montent un peu plus vite que les revenus (× 2,9 contre × 2,45 par sous-zone, et × 11,2 pour l'enclos) : chaque sous-zone dure environ **9 % de plus** que la précédente. Le jeu est rapide au début (dix zones en 7 h) et long à la fin (dix zones de plus en 130 h) : c'est la seconde moitié qui fait la durée de vie.

## L'échelle (D-28, D-35)

- **20 zones, 60 sous-zones** de 60 studs : le couloir fait 3 600 studs (T-204).
- **Plus de 7 000 niveaux de squat** : 1 point de puissance = 0,5 stud, donc 120 niveaux par sous-zone ; la sous-zone 20-3 demande le niveau 7 041.
- **60 niveaux de cage à squat** (un par sous-zone), **60 paires de chaussures**, **26 niveaux d'enclos** (10 à 60 places).
- Les nombres vont jusqu'à 10²⁹ (prix de la dernière cage) : dollars en NumberValue (D-28), abréviations K, M, B, T, Qa, Qi, Sx, Sp, Oc (D-30).

## Formules

| Quoi | Formule | Config |
| --- | --- | --- |
| Puissance | 40 + 1 par niveau, fixe quel que soit le niveau | `Squat.puissance` |
| Distance du saut | puissance choisie × 0,5 stud ; la jauge n'y ajoute rien (D-27) | `Squat.distance` |
| Sueur pour finir le niveau n | 6 × 1,0065^(n − 1) (chaque niveau : + 0,65 %) | `Squat.sueurNiveau` |
| Sueur par répétition | 2^(cage − 1) : chaque niveau de cage double | `Squat.sueurRepetition` |
| Répétitions | 2 par seconde, automatiques ; × 2 pendant 2,5 s par pastille touchée | `Squat` |
| Prix de la cage c | 650 × 2,9^(c − 2) | `Squat.prixCage` |
| Prix de la paire p | 160 × 2,92^(p − 2) | `Chaussures.PAIRES` |
| Prix du niveau d'enclos e | 150 × 11,2^(e − 2) | `Enclos.NIVEAUX` |
| Revenu du plus commun de la sous-zone s | 2,45^(s − 1) dollars / s | `Animaux.revenu` |
| Revenu d'un animal | espèce × mutation × taille | [[Animaux]] |
| Vente | 20 × revenu par seconde | `Animaux.VENTE` |

Pourquoi + 0,65 % par niveau et pas + 20 % (exemple de départ « 100 puis 120 ») : une sous-zone fait 120 niveaux. À + 20 % par niveau, la dernière demanderait 10³²⁰ fois plus que la première ; à + 0,65 %, chaque sous-zone demande 2,2 fois plus de sueur que la précédente, ce que le niveau de cage suivant (× 2) compense presque. Les niveaux restent fréquents : une fraction de seconde au début, quelques secondes en zone 5, une demi-minute en zone 10, environ 6 minutes à la fin.

Pourquoi 0,5 stud par point : 7 000 niveaux dans un couloir de 3 600 studs, sans allonger les sous-zones ni le vol. La puissance affichée monte donc de 40 à plus de 7 000.

## Table de la progression

Une ligne par sous-zone : le niveau de squat qui l'atteint, sa paire de chaussures et le niveau de cage qu'on achète en y arrivant. Les paires 31 à 60 sont nommées avec les biomes des zones 11 à 20 (2026-12-07, P2).

| Sous-zone | Début (studs) | Niveau de squat | Paire (prix) | Cage (prix) |
| --- | --- | --- | --- | --- |
| 1-1 | 0 | 1 | Chaussons (offerte) | 1. Barre à vide (départ) |
| 1-2 | 60 | 81 | Baskets (160) | 2. 5 kg (650) |
| 1-3 | 120 | 201 | Crampons (470) | 3. 10 kg (1,9 K) |
| 2-1 | 180 | 321 | Sandales (1,4 K) | 4. 20 kg (5,5 K) |
| 2-2 | 240 | 441 | Bottes de cowboy (4 K) | 5. 50 kg (16 K) |
| 2-3 | 300 | 561 | Babouches dorées (12 K) | 6. 100 kg (46 K) |
| 3-1 | 360 | 681 | Après-ski (34 K) | 7. 200 kg (130 K) |
| 3-2 | 420 | 801 | Raquettes (99 K) | 8. Pneu de tracteur (390 K) |
| 3-3 | 480 | 921 | Patins à glace (290 K) | 9. Enclume (1,1 M) |
| 4-1 | 540 | 1041 | Semelles de basalte (850 K) | 10. Coffre-fort (3,3 M) |
| 4-2 | 600 | 1161 | Bottes de pompier (2,5 M) | 11. Piano (9,4 M) |
| 4-3 | 660 | 1281 | Bottes magma (7,2 M) | 12. Voiture (27 M) |
| 5-1 | 720 | 1401 | Sabots nuage (21 M) | 13. Éléphant (79 M) |
| 5-2 | 780 | 1521 | Chaussons plume (61 M) | 14. Camion (230 M) |
| 5-3 | 840 | 1641 | Sandales ailées (180 M) | 15. Bus (670 M) |
| 6-1 | 900 | 1761 | Chaussures de safari (520 M) | 16. Baleine (1,9 B) |
| 6-2 | 960 | 1881 | Sandales tressées (1,5 B) | 17. Locomotive (5,6 B) |
| 6-3 | 1020 | 2001 | Bottes zèbre (4,5 B) | 18. Avion (16 B) |
| 7-1 | 1080 | 2121 | Bottes d'explorateur (13 B) | 19. Fusée (47 B) |
| 7-2 | 1140 | 2241 | Sandales feuille (38 B) | 20. Paquebot (140 B) |
| 7-3 | 1200 | 2361 | Baskets toucan (110 B) | 21. Pyramide (400 B) |
| 8-1 | 1260 | 2481 | Cuissardes de pêcheur (320 B) | 22. Gratte-ciel (1,2 T) |
| 8-2 | 1320 | 2601 | Sabots nénuphar (950 B) | 23. Iceberg (3,3 T) |
| 8-3 | 1380 | 2721 | Bottes crocodile (2,8 T) | 24. Montagne (9,7 T) |
| 9-1 | 1440 | 2841 | Chaussures de randonnée (8,1 T) | 25. Météorite (28 T) |
| 9-2 | 1500 | 2961 | Mocassins à franges (24 T) | 26. Golem de pierre (81 T) |
| 9-3 | 1560 | 3081 | Bottes cactus (69 T) | 27. Dragon (240 T) |
| 10-1 | 1620 | 3201 | Chaussons d'escalade (200 T) | 28. Château fort (680 T) |
| 10-2 | 1680 | 3321 | Bottes d'alpinisme (590 T) | 29. Kraken (2 Qa) |
| 10-3 | 1740 | 3441 | Bottes de glacier (1,7 Qa) | 30. Volcan (5,8 Qa) |
| 11-1 | 1800 | 3561 | Chaussons cumulus (5 Qa) | 31. Île flottante (17 Qa) |
| 11-2 | 1860 | 3681 | Bottes arc-en-ciel (15 Qa) | 32. Gâteau géant (48 Qa) |
| 11-3 | 1920 | 3801 | Bottes montgolfière (43 Qa) | 33. Cristal géant (140 Qa) |
| 12-1 | 1980 | 3921 | Tennis guimauve (120 Qa) | 34. Nuage d'orage (410 Qa) |
| 12-2 | 2040 | 4041 | Bottes réglisse (360 Qa) | 35. Arbre-monde (1,2 Qi) |
| 12-3 | 2100 | 4161 | Baskets sucre d'orge (1,1 Qi) | 36. Titan de fer (3,4 Qi) |
| 13-1 | 2160 | 4281 | Sabots quartz (3,1 Qi) | 37. Colosse de lave (9,9 Qi) |
| 13-2 | 2220 | 4401 | Baskets prisme (9,1 Qi) | 38. Ville (29 Qi) |
| 13-3 | 2280 | 4521 | Bottes diamant (27 Qi) | 39. Glacier (83 Qi) |
| 14-1 | 2340 | 4641 | Bottes de pluie (77 Qi) | 40. Continent (240 Qi) |
| 14-2 | 2400 | 4761 | Baskets éclair (230 Qi) | 41. Satellite (700 Qi) |
| 14-3 | 2460 | 4881 | Bottes tonnerre (660 Qi) | 42. Station spatiale (2 Sx) |
| 15-1 | 2520 | 5001 | Sabots champignon (1,9 Sx) | 43. Astéroïde (5,9 Sx) |
| 15-2 | 2580 | 5121 | Chaussons mousse (5,6 Sx) | 44. Comète (17 Sx) |
| 15-3 | 2640 | 5241 | Bottes lucioles (16 Sx) | 45. Lune (50 Sx) |
| 16-1 | 2700 | 5361 | Pantoufles royales (48 Sx) | 46. Planète rouge (140 Sx) |
| 16-2 | 2760 | 5481 | Solerets de chevalier (140 Sx) | 47. Planète à anneaux (420 Sx) |
| 16-3 | 2820 | 5601 | Bottes de sept lieues (410 Sx) | 48. Géante gazeuse (1,2 Sp) |
| 17-1 | 2880 | 5721 | Sabots d'obsidienne (1,2 Sp) | 49. Naine blanche (3,5 Sp) |
| 17-2 | 2940 | 5841 | Baskets de braise (3,5 Sp) | 50. Soleil (10 Sp) |
| 17-3 | 3000 | 5961 | Bottes cornues (10 Sp) | 51. Géante rouge (30 Sp) |
| 18-1 | 3060 | 6081 | Bottes lunaires (30 Sp) | 52. Étoile à neutrons (86 Sp) |
| 18-2 | 3120 | 6201 | Bottes antigravité (87 Sp) | 53. Pulsar (250 Sp) |
| 18-3 | 3180 | 6321 | Bottes-fusées (250 Sp) | 54. Amas d'étoiles (720 Sp) |
| 19-1 | 3240 | 6441 | Bottes martiennes (740 Sp) | 55. Nébuleuse (2,1 Oc) |
| 19-2 | 3300 | 6561 | Baskets à anneaux (2,2 Oc) | 56. Galaxie spirale (6,1 Oc) |
| 19-3 | 3360 | 6681 | Bottes astéroïde (6,3 Oc) | 57. Quasar (18 Oc) |
| 20-1 | 3420 | 6801 | Baskets comète (18 Oc) | 58. Trou noir (51 Oc) |
| 20-2 | 3480 | 6921 | Bottes nébuleuse (54 Oc) | 59. Amas de galaxies (150 Oc) |
| 20-3 | 3540 | 7041 | Chaussures supernova (160 Oc) | 60. Univers (430 Oc) |


Enclos : un niveau toutes les deux ou trois sous-zones, table dans [[Enclos]]. Charges et matières des cages : [[Entraînement]].

## Rythme obtenu (modèle)

Temps passé en jeu, sans compter les revenus hors ligne (qui raccourcissent la part « dollars » pour un vrai joueur, pas la part « niveaux »). Trois joueurs types : **appliqué** (touche presque toutes les pastilles, saute 35 % du temps), **occasionnel** (une pastille sur deux, saute 20 % du temps), **AFK** (laisse son personnage s'entraîner, saute 10 % du temps, aucune pastille).

| Arrivée en | Appliqué | Occasionnel | AFK | Revenu de l'enclos (appliqué) |
| --- | --- | --- | --- | --- |
| 1-3 | 8 min | 10 min | 12 min | 96,9 / s |
| Zone 2 | 13 min | 15 min | 18 min | 119 / s |
| Zone 3 | 30 min | 34 min | 38 min | 2,9 K / s |
| Zone 4 | 53 min | 1 h 00 | 1 h 11 | 54,7 K / s |
| Zone 5 | 1 h 21 | 1 h 31 | 1 h 52 | 826 K / s |
| Zone 6 | 1 h 56 | 2 h 08 | 2 h 40 | 17,4 M / s |
| Zone 7 | 2 h 46 | 3 h 00 | 3 h 52 | 258 M / s |
| Zone 8 | 3 h 49 | 4 h 07 | 5 h 13 | 9,89 B / s |
| Zone 9 | 5 h 04 | 5 h 36 | 6 h 54 | 83,5 B / s |
| Zone 10 | 6 h 56 | 7 h 19 | 8 h 58 | 2,91 T / s |
| Zone 11 | 9 h 08 | 9 h 49 | 11 h 14 | 39,3 T / s |
| Zone 12 | 12 h 07 | 13 h 15 | 15 h 05 | 516 T / s |
| Zone 13 | 16 h 10 | 18 h 14 | 20 h 44 | 14,1 Qa / s |
| Zone 14 | 21 h 01 | 23 h 56 | 28 h 25 | 135 Qa / s |
| Zone 15 | 28 h 05 | 31 h 25 | 37 h 19 | 1,84 Qi / s |
| Zone 16 | 36 h 49 | 40 h 51 | 49 h 31 | 44,4 Qi / s |
| Zone 17 | 47 h 48 | 53 h 25 | 65 h 50 | 588 Qi / s |
| Zone 18 | 62 h 46 | 69 h 28 | 85 h 14 | 8,79 Sx / s |
| Zone 19 | 84 h 44 | 94 h 00 | 114 h 20 | 120 Sx / s |
| Zone 20 | 113 h 27 | 125 h 45 | 150 h 28 | 1,97 Sp / s |
| 20-3 (fin) | 137 h 07 | 152 h 23 | 180 h 16 | 8,75 Sp / s |


- **Première heure** (joueur appliqué) : un achat toutes les 30 s à 5 min, jamais plus de 5 min sans rien à acheter (règle de [[Boucles de gameplay]]) : enclos 2 à 0:50, Baskets à 1:20, Crampons à 2:10, cage 2 à 3:00, Sandales à 4:40, Bois III à 5:30, cage 3 à 6:00… Diamant (enclos 6) vers 42 min.
- Le joueur AFK n'est pas puni : il met 30 % de temps en plus. Les pastilles et les sauts actifs vont plus vite, sans être obligatoires.
- Le modèle se relance avec `python outils/equilibrage/progression.py` (profils `actif`, `occasionnel`, `afk`, `achats`, `tables`).

## Après la sous-zone 20-3 : la collection

La progression principale dure 140 à 180 heures de jeu. Ensuite (et pendant), la durée de vie vient de la chasse, à chances fixes (un saut ≈ 9 s) :

| Objectif | Chance par saut | Sauts en moyenne | Temps de saut |
| --- | --- | --- | --- |
| Index d'une zone hors secret | 5 % pour le plus rare | 20 | quelques minutes |
| Secret d'une zone | 0,1 % | 1 000 | 2 h 30 |
| Les vingt secrets | | 20 000 | 50 h |
| Mutation Galaxie | 0,05 % | 2 000 | 5 h |
| Taille Titan | 0,02 % | 5 000 | 12 h 30 |
| Titan Galaxie (le Graal) | 0,000 01 % | 10 millions | hors de portée sans chance du serveur ni saut chanceux |

Un enclos plein (60 places) de légendaires et de secrets mutés est l'objectif des plus acharnés ; les chances du serveur et les sauts chanceux ([[Monétisation]]) servent surtout ici.

## Pour plus tard (à décider en équipe)

- **Renaissance** : repartir de la zone 1 avec un multiplicateur permanent (idée [[Loucas - Rebirth et talents]]). Avec 140 h de progression, elle n'est utile qu'après la mise à jour qui suivra le lancement.
- Les multiplicateurs se multiplient entre eux (passes × index × chance du serveur) : chaque nouveau bonus passe d'abord par le modèle.

## À surveiller en jouant

- La fin du jeu : un niveau toutes les 6 minutes environ en zone 20. Si c'est trop lent, baisser `CROISSANCE_NIVEAU` au-delà du niveau 5 000 (le modèle doit être relancé).
- La part des dollars gagnés en vendant : si les joueurs vendent tout au lieu de remplir l'enclos, baisser `VENTE`.
- Le premier achat de chaussures (1 min 20) : il doit arriver avant que le joueur se lasse de la zone 1-1.
- Les très grands nombres (jusqu'à 10²⁹) : vérifier l'affichage et la sauvegarde à T-308.
