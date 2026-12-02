# Progression

L'équilibrage complet du jeu, du premier saut à la zone 10 (T-104, 2026-12-02, P1 à la demande de KHALDI, [[Décisions]] D-26). Les formules et les tables viennent du modèle `outils/equilibrage/progression.py`, qui fait jouer des joueurs automatiques ; les valeurs vivent dans `src/shared/Config/` (`Squat`, `Animaux`, `Mutations`, `Tailles`, `Chaussures`, `Enclos`, `Saut`). Voir [[Économie]], [[Entraînement]], [[Saut]], [[Chaussures]], [[Animaux]], [[Enclos]].

## Le principe : deux portes, une monnaie

Pour attraper les animaux d'une sous-zone, il faut **les deux** :

1. **L'atteindre** : assez de puissance, donc de niveaux de squat ([[Entraînement]]). Les niveaux viennent de la sueur, et la sueur de la **cage à squat**, achetée en pièces.
2. **Avoir les bonnes chaussures** : sans la paire de la sous-zone, on n'attrape que le plus commun, et pas à chaque fois ([[Chaussures]]).

Les pièces viennent des animaux de l'enclos. Chaque sous-zone a donc **trois achats** : sa paire de chaussures, son niveau de cage, et un niveau d'enclos toutes les deux sous-zones. Le joueur alterne : il saute pour remplir l'enclos, il s'entraîne pendant que l'enclos rapporte, il achète, il va plus loin.

Les prix montent un peu plus vite que les revenus (× 3,3 contre × 2,45 par sous-zone, et × 10 contre × 6 environ pour l'enclos) : chaque sous-zone dure environ **20 % de plus** que la précédente.

## Formules

| Quoi | Formule | Config |
| --- | --- | --- |
| Puissance (1 point = 1 stud) | 20 + 1 par niveau, fixe quel que soit le niveau | `Squat.puissance` |
| Sueur pour finir le niveau n | 10 × 1,015^(n − 1) (chaque niveau : + 1,5 %) | `Squat.sueurNiveau` |
| Sueur par répétition | 2^(cage − 1) : chaque niveau de cage double | `Squat.sueurRepetition` |
| Répétitions | 2 par seconde, automatiques ; × 2 pendant 2,5 s par pastille touchée | `Squat` |
| Prix de la cage c | 200 × 3,3^(c − 2) | `Squat.prixCage` |
| Prix de la paire p | 150 × 3,3^(p − 2) | `Chaussures.PAIRES` |
| Prix du niveau d'enclos e | 150 × 10^(e − 2) | `Enclos.NIVEAUX` |
| Revenu du plus commun de la sous-zone s | 2,45^(s − 1) pièces / s | `Animaux.revenu` |
| Revenu d'un animal | espèce × mutation × taille | [[Animaux]] |
| Vente | 20 × revenu par seconde | `Animaux.VENTE` |
| Distance du saut | puissance choisie + jauge (0 à + 20) | `Saut.JAUGE_*` |

Pourquoi + 1,5 % par niveau et pas + 20 % (exemple de départ « 100 puis 120 ») : une sous-zone fait 60 studs, donc 60 niveaux. À + 20 % par niveau, la soixantième demanderait 50 000 fois plus que la première ; à + 1,5 %, 2,4 fois plus, ce que le niveau de cage suivant (× 2) compense presque. Les niveaux restent fréquents : quelques secondes au début, une quinzaine en zone 5, une minute et demie en zone 8, une dizaine de minutes à la fin.

## Table de la progression

Une ligne par sous-zone : le niveau de squat qui l'atteint (jauge moyenne, + 12), sa paire de chaussures et le niveau de cage qu'on achète en y arrivant. Abréviations : K mille, M million, Md milliard, T mille milliards (10¹²), Qa 10¹⁵.

| Sous-zone | Début (studs) | Niveau de squat | Paire (prix) | Cage (prix) |
| --- | --- | --- | --- | --- |
| 1-1 | 0 | 1 | Chaussons (offerte) | 1. Barre à vide (départ) |
| 1-2 | 60 | 29 | Baskets (150) | 2. 5 kg (200) |
| 1-3 | 120 | 89 | Crampons (500) | 3. 10 kg (660) |
| 2-1 | 180 | 149 | Sandales (1,6 K) | 4. 20 kg (2,2 K) |
| 2-2 | 240 | 209 | Bottes de cowboy (5,4 K) | 5. 50 kg (7,2 K) |
| 2-3 | 300 | 269 | Babouches dorées (18 K) | 6. 100 kg (24 K) |
| 3-1 | 360 | 329 | Après-ski (59 K) | 7. 200 kg (78 K) |
| 3-2 | 420 | 389 | Raquettes (190 K) | 8. Pneu de tracteur (260 K) |
| 3-3 | 480 | 449 | Patins à glace (640 K) | 9. Enclume (850 K) |
| 4-1 | 540 | 509 | Semelles de basalte (2,1 M) | 10. Coffre-fort (2,8 M) |
| 4-2 | 600 | 569 | Bottes de pompier (7 M) | 11. Piano (9,3 M) |
| 4-3 | 660 | 629 | Bottes magma (23 M) | 12. Voiture (31 M) |
| 5-1 | 720 | 689 | Sabots nuage (76 M) | 13. Éléphant (100 M) |
| 5-2 | 780 | 749 | Chaussons plume (250 M) | 14. Camion (330 M) |
| 5-3 | 840 | 809 | Sandales ailées (830 M) | 15. Bus (1,1 Md) |
| 6-1 | 900 | 869 | Tennis guimauve (2,7 Md) | 16. Baleine (3,6 Md) |
| 6-2 | 960 | 929 | Bottes réglisse (9 Md) | 17. Locomotive (12 Md) |
| 6-3 | 1020 | 989 | Baskets arc-en-ciel (30 Md) | 18. Avion (40 Md) |
| 7-1 | 1080 | 1049 | Bottes de pluie (98 Md) | 19. Fusée (130 Md) |
| 7-2 | 1140 | 1109 | Baskets éclair (320 Md) | 20. Paquebot (430 Md) |
| 7-3 | 1200 | 1169 | Bottes tonnerre (1,1 T) | 21. Pyramide (1,4 T) |
| 8-1 | 1260 | 1229 | Sabots quartz (3,5 T) | 22. Gratte-ciel (4,7 T) |
| 8-2 | 1320 | 1289 | Baskets prisme (12 T) | 23. Iceberg (15 T) |
| 8-3 | 1380 | 1349 | Bottes diamant (38 T) | 24. Montagne (51 T) |
| 9-1 | 1440 | 1409 | Bottes lunaires (130 T) | 25. Météorite (170 T) |
| 9-2 | 1500 | 1469 | Bottes antigravité (420 T) | 26. Lune (560 T) |
| 9-3 | 1560 | 1529 | Bottes-fusées (1,4 Qa) | 27. Planète (1,8 Qa) |
| 10-1 | 1620 | 1589 | Baskets comète (4,5 Qa) | 28. Soleil (6,1 Qa) |
| 10-2 | 1680 | 1649 | Bottes nébuleuse (15 Qa) | 29. Nébuleuse (20 Qa) |
| 10-3 | 1740 | 1709 | Chaussures supernova (49 Qa) | 30. Trou noir (66 Qa) |

Les noms des paires 16 à 30 sont ceux de T-103 : ils suivront les biomes naturels de D-23 si l'équipe les renomme. Enclos : un niveau toutes les deux sous-zones environ, table dans [[Enclos]].

## Rythme obtenu (modèle)

Temps passé en jeu, sans compter les revenus hors ligne (qui raccourcissent tout pour un vrai joueur). Trois joueurs types : **appliqué** (touche presque toutes les pastilles, saute 35 % du temps), **occasionnel** (une pastille sur deux, saute 20 % du temps), **AFK** (laisse son personnage s'entraîner, saute 10 % du temps, aucune pastille).

| Arrivée en | Appliqué | Occasionnel | AFK | Revenu de l'enclos (appliqué) |
| --- | --- | --- | --- | --- |
| 1-3 | 6 min | 6 min | 8 min | 80 / s |
| Zone 2 | 9 min | 11 min | 13 min | 170 / s |
| Zone 3 | 25 min | 29 min | 34 min | 3 K / s |
| Zone 4 | 52 min | 59 min | 1 h 13 | 60 K / s |
| Zone 5 | 1 h 36 | 1 h 50 | 2 h 15 | 1,9 M / s |
| Zone 6 | 2 h 56 | 3 h 18 | 4 h 05 | 22 M / s |
| Zone 7 | 5 h 23 | 5 h 44 | 7 h 04 | 560 M / s |
| Zone 8 | 9 h 07 | 9 h 35 | 12 h 08 | 62 Md / s |
| Zone 9 | 14 h 18 | 17 h 47 | 21 h 45 | 210 Md / s |
| Zone 10 | 27 h 15 | 31 h 35 | 38 h 43 | 2,4 T / s |
| 10-3 (fin) | 41 h 30 | 47 h 45 | 57 h 40 | 15 T / s |

- **Première heure** (joueur appliqué) : un achat toutes les 30 s à 5 min, jamais plus de 5 min sans rien à acheter (règle de [[Boucles de gameplay]]) : enclos 2 à 0:50, Baskets à 1:20, cage 2 à 1:40, Crampons à 2:30, cage 3 à 3:20, Bois III à 4:30, Sandales à 5:20… Rubis (enclos 7) vers 52 min.
- Le joueur AFK n'est pas puni : il met 40 % de temps en plus. Les pastilles et les sauts actifs vont plus vite, sans être obligatoires.
- Le modèle se relance avec `python outils/equilibrage/progression.py` (profils `actif`, `occasionnel`, `afk`, `achats`, `tables`).

## Après la zone 10 : la collection

La progression principale dure 40 à 60 heures de jeu. Ensuite, la durée de vie vient de la chasse, à chances fixes :

| Objectif | Chance par saut | Sauts en moyenne | Temps de saut |
| --- | --- | --- | --- |
| Index d'une zone hors secret | 5 % pour le plus rare | 20 | quelques minutes |
| Secret d'une zone | 0,1 % | 1 000 | 2 h 30 |
| Les dix secrets | | 10 000 | 25 h |
| Mutation Galaxie | 0,05 % | 2 000 | 5 h |
| Taille Titan | 0,02 % | 5 000 | 12 h 30 |
| Titan Galaxie (le Graal) | 0,000 01 % | 10 millions | hors de portée sans chance du serveur ni saut chanceux |

Un enclos plein (40 places) de légendaires et de secrets mutés est l'objectif des plus acharnés ; les chances du serveur et les sauts chanceux ([[Monétisation]]) servent surtout ici.

## Pour plus tard (à décider en équipe)

- **Zones après la 10** : avec + 20 % par sous-zone, une zone 11 durerait une trentaine d'heures. Pour ajouter des zones, il faut soit une **renaissance** (on repart de la zone 1 avec un multiplicateur permanent, idée [[Loucas - Rebirth et talents]]), soit ralentir la croissance des prix au-delà de la zone 10 (× 3 au lieu de × 3,3).
- Les multiplicateurs se multiplient entre eux (passes × index × chance du serveur) : chaque nouveau bonus passe d'abord par le modèle.

## À surveiller en jouant

- La fin de la zone 10 : un niveau toutes les dix minutes. Si c'est trop lent, baisser `CROISSANCE_NIVEAU` au-delà du niveau 1 000 (le modèle doit être relancé).
- La part des pièces gagnées en vendant : si les joueurs vendent tout au lieu de remplir l'enclos, baisser `VENTE`.
- Le premier achat de chaussures (1 min 20) : il doit arriver avant que le joueur se lasse de la zone 1-1.
