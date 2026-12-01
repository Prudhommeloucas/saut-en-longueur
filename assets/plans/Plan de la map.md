# Plan de la map (relevé de T-201, version 2)

Relevé de la planche Claude Design « Plan de la map — Lance-toi ! » (https://claude.ai/artifact/Ck9hHttmSruM9ayq97m36c), validée par KHALDI le 2026-12-01, puis corrigée le même jour dans Studio (D-23 : spawn surélevé, murs en deux étages, couloir en escalier, bandes blanc sablé). C'est la trace durable du plan ; le script `map.luau` construit exactement ces valeurs ([[Map]], [[Contrats]]).

## Repère

- 1 unité = 1 stud. **X** le long du couloir (vers +X), **Z** en travers, **Y** vers le haut.
- Origine (0, 0, 0) : coin intérieur du spawn, côté -X -Z. Y = 0 est le dessus du sol de la **première marche** du couloir.
- Positions : coin de la forme côté -X -Z, vue de dessus. Taille : X × Z.
- Dans la place partagée, toute la map est **décalée de Z + 1000** (constante `DECALAGE` du script) tant que l'ancien jeu occupe l'origine ; à remettre à zéro après T-007.

## Spawn (biome plaine), sol à Y = 22

| Nom | Tag | Position X, Z | Taille X × Z | Hauteur | Attributs |
| --- | --- | --- | --- | --- | --- |
| `Sol` | — | 0, 0 | 180 × 400 | de 0 à 22 | damier vert vif / vert clair |
| `MurNord`, `MurSud`, `MurOuest`, `MurEst1`, `MurEst2` | — | autour du spawn | voir Murs | jusqu'à 22 + 80 | ouverture Z 160 → 240 en X 180 |
| `Enclos1` … `Enclos5` | `Enclos` | 10, 8 + 78 × (n − 1) | 60 × 64 | clôture 4 | `Numero` = n |
| `PosteSquat` | `PosteSquat` | 78, haut de l'enclos + 12 | 16 × 16 | 12 | `Enclos` = n |
| `StandChaussures` | `StandChaussures` | 78, haut de l'enclos + 38 | 22 × 22 | 10 | `Enclos` = n ; visible du seul propriétaire |
| `StandVente` | `StandVente` | 140, 280 | 28 × 28 | 14 | — |
| `Spawn` (SpawnLocation) | — | 106, 184 | 30 × 30 | 1 | — |
| `RetourSpawn` | `RetourSpawn` | 146, 192 | 16 × 16 | 0,4 | — |
| `AireSaut` | `AireSaut` | 180, 160 | 20 × 80 | de 22 à 23 | dans l'ouverture du mur, sur un socle |

## Couloir en escalier

| Nom | Tag | Position X, Z | Taille X × Z | Hauteur | Attributs |
| --- | --- | --- | --- | --- | --- |
| Marche i (i = 0 à 29) | — | 200 + 60 × i, 160 | 60 × 80 | dessus à Y = −3 × i, épaisseur 4 | une marche par sous-zone |
| `Bande` | — | début de chaque marche | 2 × 80 | comme la marche | blanc sablé `#f3ead6` |
| `Dalle1` à `Dalle3` | — | après la bande | 58 × 80 | comme la marche | damier du biome |
| `ZoneN.SousZoneK` | `SousZone` | 200 + 180 × (N − 1) + 60 × (K − 1), 160 | 60 × 80 | du dessus de la marche à + 2 | `Zone` = N, `SousZone` = K ; invisible, sans collision |
| `MurGaucheK`, `MurDroitK` | — | Z 160 vers −Z et Z 240 vers +Z, le long de chaque marche | voir Murs | 60 au-dessus de la marche | couleurs du biome |
| `MurFond` | — | X 2000 → 2020 | 20 × 136 | 60 au-dessus de la dernière marche (Y = −87) | ferme le couloir |

Dix zones de 180 studs (1 800 au total), trois sous-zones égales de 60 ; la dernière marche est à Y = −87. Biomes et couleurs dans [[Map]].

## Murs

- **Deux étages** : l'étage du bas monte jusqu'aux 3/4 de la hauteur (60 sur 80 au spawn, 45 sur 60 au couloir) et fait 28 d'épaisseur ; l'étage du haut, 20 d'épaisseur, est **reculé de 8** vers l'extérieur.
- Chaque étage porte au sommet 2 studs d'herbe (ou de sable, neige, cendre selon le biome) qui **déborde d'1 stud** côté jeu, avec des coulures de 1 à 4 studs tous les 4 studs.
- Les murs du couloir commencent en X 208, là où finit le mur du spawn.

## Style des blocs

- **Damier de 4 studs** sur les sols et sur toutes les faces des murs : la Part a la couleur A, la texture `damier` (`rbxassetid://105654849423777`, [[Registre des images]]) teintée en couleur B pose l'autre ton.
- Surfaces à studs (`Studs` en haut et sur les côtés des murs).
