# Plan de la map (relevé de T-201)

Relevé de la planche Claude Design « Plan de la map — Lance-toi ! » (https://claude.ai/artifact/Ck9hHttmSruM9ayq97m36c), validée par KHALDI le 2026-12-01. C'est la trace durable du plan ; le script `map.luau` construit exactement ces valeurs ([[Map]], [[Contrats]]).

## Repère

- 1 unité = 1 stud. **X** le long du couloir (vers +X), **Z** en travers, **Y** vers le haut.
- Origine (0, 0, 0) : coin intérieur du spawn, côté -X -Z, au niveau du sol (le dessus du sol est à Y = 0).
- Positions : coin de la forme côté -X -Z, vue de dessus. Taille : X × Z.
- Dans la place partagée, toute la map est **décalée de Z + 1000** (constante `DECALAGE` du script) tant que l'ancien jeu occupe l'origine ; à remettre à zéro après T-007.

## Spawn (biome plaine)

| Nom | Tag | Position X, Z | Taille X × Z | Hauteur | Attributs |
| --- | --- | --- | --- | --- | --- |
| `SolSpawn` | — | 0, 0 | 180 × 400 | sol | damier vert vif / vert clair |
| `MurSpawn` | — | autour, épaisseur 20 | -20 → 200 × -20 → 420 | 80 | ouverture Z 160 → 240 en X 180 → 200 |
| `Enclos1` … `Enclos5` | `Enclos` | 10, 8 + 78 × (n − 1) | 60 × 64 | clôture 4 | `Numero` = n |
| `PosteSquat` | `PosteSquat` | 78, haut de l'enclos + 12 | 16 × 16 | 12 | `Enclos` = n |
| `StandChaussures` | `StandChaussures` | 78, haut de l'enclos + 38 | 22 × 22 | 10 | `Enclos` = n ; visible du seul propriétaire |
| `StandVente` | `StandVente` | 140, 280 | 28 × 28 | 14 | — |
| `Spawn` (SpawnLocation) | — | 106, 184 | 30 × 30 | 1 | — |
| `RetourSpawn` | `RetourSpawn` | 146, 192 | 16 × 16 | 1 | — |
| `AireSaut` | `AireSaut` | 180, 160 | 20 × 80 | +1 | dans l'ouverture du mur |

## Couloir

| Nom | Tag | Position X, Z | Taille X × Z | Hauteur | Attributs |
| --- | --- | --- | --- | --- | --- |
| `MurCouloir` | — | Z 140 → 160 et Z 240 → 260, de X 200 à 2000 | épaisseur 20 | 60 | couleur du biome de la zone |
| `ZoneN.SousZoneK` | `SousZone` | 200 + 180 × (N − 1) + 60 × (K − 1), 160 | 60 × 80 | sol | `Zone` = N, `SousZone` = K |
| `MurFond` | — | X 2000 → 2020, Z 140 → 260 | 20 × 120 | 60 | ferme le couloir |

Dix zones de 180 studs (1 800 au total), trois sous-zones égales de 60 ; biomes et couleurs dans [[Map]].

## Style des blocs

- Sols en **damier** à deux tons, cases de 10 studs, surface à studs (`TopSurface = Studs`).
- Murs de la couleur du biome, avec une bande d'herbe ou d'accent de 2 studs au sommet.
- La Part taguée `SousZone` est invisible (toute la surface, 2 de haut, sans collision) ; le sol visible est fait des cases du damier.
