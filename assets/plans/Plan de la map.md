# Plan de la map (relevé de T-201, version 6)

Relevé de la planche Claude Design « Plan de la map — Lance-toi ! » (https://claude.ai/artifact/Ck9hHttmSruM9ayq97m36c), validée par KHALDI le 2026-12-01, puis corrigée le même jour dans Studio (D-23 : spawn surélevé, murs en deux étages, couloir en escalier, bandes blanc sablé), puis le 2026-12-02 (version 3 : studs en texture, étages de même hauteur, une marche par zone, murs du spawn raccordés au couloir ; version 4 : aire de saut raccourcie à 10, couleurs vives, marches de 2 ; version 5 : étage du haut des murs reculé de 24, point d'apparition centré, d'après les retouches de KHALDI dans Studio ; version 6 : spawn réduit à 150 × 300, enclos resserrés, couloir recentré). C'est la trace durable du plan ; le script `map.luau` construit exactement ces valeurs ([[Map]], [[Contrats]]).

## Repère

- 1 unité = 1 stud. **X** le long du couloir (vers +X), **Z** en travers, **Y** vers le haut.
- Origine (0, 0, 0) : coin intérieur du spawn, côté -X -Z. Y = 0 est le dessus du sol de la **zone 1** du couloir.
- Positions : coin de la forme côté -X -Z, vue de dessus. Taille : X × Z.
- Dans la place partagée, toute la map est **décalée de Z + 1000** (constante `DECALAGE` du script) tant que l'ancien jeu occupe l'origine ; à remettre à zéro après T-007.

## Spawn (biome plaine), sol à Y = 22

| Nom | Tag | Position X, Z | Taille X × Z | Hauteur | Attributs |
| --- | --- | --- | --- | --- | --- |
| `Sol` | — | 0, 0 | 150 × 300 | de 0 à 22 | damier vert vif |
| `MurNord`, `MurSud`, `MurOuest`, `MurEst1`, `MurEst2` | — | autour du spawn | voir Murs | étage à Y = 45, sommet à Y = 90 (comme la zone 1) | ouverture Z 110 → 190 en X 150 ; `MurEst1` s'arrête en Z 66, `MurEst2` part de Z 234 |
| `Enclos1` … `Enclos5` | `Enclos` | 8, 6 + 59 × (n − 1) | 60 × 52 | clôture 4, entrée de 12 au milieu du côté +X | `Numero` = n ; `Sol` invisible et sans collision (on voit le sol du spawn) |
| `PosteSquat` | `PosteSquat` | 74, haut de l'enclos + 6 | 16 × 16 | 12 | `Enclos` = n |
| `StandChaussures` | `StandChaussures` | 65, haut de l'enclos + 28 (emprise) | 22 × 22 ; cabane 9 × 9,75 au fond, anneau collé devant | dessous du toit de 7,5 à 9 | `Enclos` = n ; tourné vers −Z (vers le poste de squat), placé par KHALDI ; visible du seul propriétaire |
| `StandVente` | `StandVente` | 120,64, 196,74 (emprise) | 28 × 28 ; cabane 11,25 × 11 au fond, anneau devant | dessous du toit de 8,25 à 10,1 ; « VENDRE » flottant vers 13,8 | tourné vers −X (vers les enclos), placé par KHALDI |
| `Spawn` (SpawnLocation) | — | 105, 135 (centré en 120, 150) | 30 × 30 | 1, posé sur `RetourSpawn` (de 22,4 à 23,4) | — |
| `RetourSpawn` | `RetourSpawn` | 112, 142 (centré en 120, 150) | 16 × 16 | 0,4 | sous le point d'apparition |
| `AireSaut` | `AireSaut` | 150, 110 | 10 × 80 | de 22 à 23 | dans l'ouverture du mur, sur un socle (raccourcie par KHALDI le 2026-12-02) |

## Couloir en escalier

| Nom | Tag | Position X, Z | Taille X × Z | Hauteur | Attributs |
| --- | --- | --- | --- | --- | --- |
| Marche de la zone N (N = 1 à 20) | — | début de la zone N (tableau plus bas), 110 | 180 × 80 | dessus à Y = −2 × (N − 1), épaisseur 6 (4 + une marche) | une marche par zone, trois dalles |
| `Bande` | — | début de chaque marche | 2 × 80 | comme la marche | blanc sablé `#f3ead6` |
| `Dalle1` à `Dalle3` | — | après la bande | 58 × 80 | comme la marche | damier du biome |
| `ZoneN.SousZoneK` | `SousZone` | début de la zone N + sous-zone × (K − 1), 110 | 60 × 80 | du dessus de la marche à + 2 | `Zone` = N, `SousZone` = K ; invisible, sans collision |
| `MurGauche`, `MurDroit` (un par zone) | — | Z 110 vers −Z et Z 190 vers +Z, le long de la zone ; zone 1 dès X 150 | voir Murs | étage à 45, sommet à 90 au-dessus de la marche | couleurs du biome |
| `MurFond` | — | X 9160 → 9248 | 88 × 336 | en deux étages, 360 au-dessus de la dernière marche (Y = −38) | ferme le couloir |

**Zones de plus en plus grandes** (H-018 puis H-020, D-64, 2026-12-17) : les tailles des tableaux sont celles de la zone 1. En zone N, taille = 1 + 3 × (N − 1) / 19 (constante `AGRANDISSEMENT` de `map.luau`) : la longueur des sous-zones (arrondie à 4) et la hauteur des étages sont multipliées par cette taille ; la largeur, l'épaisseur des murs, la corniche, l'herbe et les modèles du décor par sa racine carrée. Le couloir reste centré sur Z 150.

| Zone | 1 | 5 | 10 | 15 | 20 |
| --- | --- | --- | --- | --- | --- |
| Début (X) | 160 | 1048 | 2800 | 5260 | 8440 |
| Longueur | 180 | 288 | 432 | 576 | 720 |
| Sous-zone | 60 | 96 | 144 | 192 | 240 |
| Largeur | 80 | 102 | 124 | 144 | 160 |
| Hauteur des murs | 90 | 146 | 218 | 288 | 360 |

Vingt zones (9 000 studs au total, jusqu'à X 9160 ; zones 11 à 20 ajoutées à T-204, biomes de D-39), trois sous-zones égales par zone, qui valent chacune 60 m de saut ; une marche de 2 par zone, la dernière à Y = −38. Le couloir commence en X 160, juste après l'aire de saut (constante `AIRE`), et il est centré sur la largeur du spawn. Biomes et couleurs dans [[Map]].

## Murs

- **Deux étages de même hauteur** (45 chacun au-dessus du sol de la zone) : l'étage du bas fait 44 d'épaisseur ; l'étage du haut, 20 d'épaisseur, est **reculé de 24** vers l'extérieur : entre les deux, une large corniche d'herbe (version 5).
- Les murs du spawn ont les mêmes hauteurs absolues que ceux de la zone 1 (étage à Y = 45, sommet à Y = 90) : au spawn, dont le sol est à 22, l'étage du bas ne dépasse que de 23.
- Chaque étage porte au sommet 2 studs d'herbe (ou de sable, neige, cendre selon le biome) qui **déborde d'un demi-stud** côté jeu, avec des coulures de 1 à 4 studs tous les 4 studs.
- **Raccord spawn → couloir** : les murs de la zone 1 partent de X 150 (étage du haut de X 174), là où s'arrêtent `MurEst1` et `MurEst2` ; les faces se suivent sans marche.

## Style des blocs

- **Damier de 4 studs** sur les sols et sur toutes les faces des murs : la Part a la couleur A, la texture `damier` (`rbxassetid://105654849423777`, [[Registre des images]]) teintée en couleur B pose l'autre ton.
- **Studs en texture** sur toutes les faces en damier, et sur les côtés de l'herbe en relief des murs (bord et coulures) : la texture `studs` (`rbxassetid://100845503400947`) se pose par-dessus le damier, et ces faces sont lisses (la texture du damier cachait les studs de la surface sur un ton sur deux). Les autres Parts gardent la surface `Studs`.
