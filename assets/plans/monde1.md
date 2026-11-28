# Relevé du plan — monde 1, place centrale

Relevé de la toile Claude Design « Plan de la place centrale » (https://claude.ai/artifact/RJpCk7VXA19GqHzLb2erWh), validée par Loucas le 2026-11-15 (T-114). Voir [[Construction du monde 1]] et [[Contrats]].

Repère : X vers l'est (la piste), Z vers le sud, nord = −Z. Dessus du sol jouable à Y = 0. Tailles en studs : largeur (X) × profondeur (Z) × hauteur (Y). Valeurs de départ, à corriger pendant le test en blocs.

| Élément | Dossier | Tag | Centre (X, Z) | Taille | Attributs |
| --- | --- | --- | --- | --- | --- |
| Sol de la place | `Spawn` | — | (−90, 0) | rond, rayon 85, épaisseur 1 | dalles claires |
| Rosace | `Spawn` | — | (−90, 0) | rond, rayon 18 | couleurs du jeu |
| Points d'apparition × 6 | `Spawn` | `PointApparition` | cercle de rayon 10 autour de (−90, 0) | 6 × 1 × 6 | `Monde` = 1, tournés vers +X |
| Arche | `Piste` | — | (−2, 0) | 8 × 30 × 28 | écran géant au-dessus (T-106) |
| Puissance Débutant | `Entrainement` | `ZoneEntrainement` | (−42, −36) | 24 × 1 × 24 | `Stat` = Puissance, `Multiplicateur` = 1, `RecordRequis` = 0 |
| Puissance Confirmé | `Entrainement` | `ZoneEntrainement` | (−66, −58) | 24 × 1 × 24 | `Stat` = Puissance, `Multiplicateur` = 5, `RecordRequis` = 25 |
| Puissance Élite | `Entrainement` | `ZoneEntrainement` | (−96, −64) | 24 × 1 × 24 | `Stat` = Puissance, `Multiplicateur` = 25, `RecordRequis` = 80 |
| Vitesse Débutant | `Entrainement` | `ZoneEntrainement` | (−42, 36) | 24 × 1 × 24 | `Stat` = Vitesse, `Multiplicateur` = 1, `RecordRequis` = 0 |
| Vitesse Confirmé | `Entrainement` | `ZoneEntrainement` | (−66, 58) | 24 × 1 × 24 | `Stat` = Vitesse, `Multiplicateur` = 5, `RecordRequis` = 25 |
| Vitesse Élite | `Entrainement` | `ZoneEntrainement` | (−96, 64) | 24 × 1 × 24 | `Stat` = Vitesse, `Multiplicateur` = 25, `RecordRequis` = 80 |
| Estrade VIP | `Entrainement` | `ZoneEntrainement` | (−90, −108) | 24 × 2 × 16 | `Stat` = Puissance, `Multiplicateur` = 40, `PasseRequis` = VIP |
| Stand Chaussures | `Boutique` | `Stand` | (−127, −52) | 12 × 8 × 12 | `Famille` = Chaussures |
| Stand Propulseur | `Boutique` | `Stand` | (−140, −40) | 12 × 8 × 12 | `Famille` = Propulseur |
| Stand Matériel | `Boutique` | `Stand` | (−149, −26) | 12 × 8 × 12 | `Famille` = Materiel |
| Stand Tenue | `Boutique` | `Stand` | (−154, −11) | 12 × 8 × 12 | `Famille` = Tenue |
| Incubateur du stade | `Oeufs` | `Incubateur` | (−126, 51) | modèle `Assets.Decor.incubateur` | `Oeuf` = oeuf_stade |
| Incubateur du champion | `Oeufs` | `Incubateur` | (−141, 36) | modèle `Assets.Decor.incubateur` | `Oeuf` = oeuf_champion |
| Coffre du groupe | `Oeufs` | (à créer, T-605) | (−152, 18) | 8 × 4 × 8 | — |
| Roue | `Oeufs` | (à créer, T-605) | (−120, 72) | 10 × 10 × 2 | — |
| Portail monde 2 | `Portails` | `Portail` | (−172, 0) | 16 × 20 × 24, sur 3 marches (Y = 3) | `VersMonde` = 2 |
| Panthéon | `Decor` | `Pantheon` | (−212, 0) | 30 × 24 × 40 | vasque sur le toit |
| Panneaux de classement | `Decor` | `PanneauClassement` | (14, −40) | 16 × 12 × 4 | `Classement` = monde |
| Podium | `Decor` | `Podium` | (14, 40) | 16 × 3 × 10 | Parts `Place1`, `Place2`, `Place3` |
| Marquages au sol | `Spawn` | — | du centre vers chaque activité | 3 de large | orange (piste), rouge (Puissance), bleu (Vitesse), jaune (stands), violet (œufs), turquoise (portail) |
| Collines et arbres | `Decor` | — | anneau de rayon 100 à 140 autour de (−90, 0), sauf vers la piste | hauteur 10 à 40 | cachent les limites |

La piste (X de 0 à 120), la planche (X = 120) et le bac ne changent pas.

## Test en blocs (2026-11-15, place Test)

Construit dans la place `Test` (n° 132609339302090), `Workspace.Mondes.Monde1`, en Parts simples avec tags et attributs : 136 objets. Captures : `monde1_place_blocs_dessus.jpg`, `monde1_place_blocs_spawn.jpg`.

Ce qui reste imparfait :
- Depuis le spawn, on voit l'arche et les zones Débutant ; stands et incubateurs sont dans le dos. **Gardé ainsi** (décision du 2026-11-15) : ne pas surcharger le joueur au spawn.
- Les collines qui recouvraient l'estrade VIP et le panthéon ont été retirées : l'anneau a donc des trous au nord et à l'ouest, où le bord de la map se voit.
- Les incubateurs, le coffre et la roue sont des blocs (pas les vrais modèles), sans prompt testé.

## Construction dans la place partagée (2026-11-17)

Reconstruit depuis ce relevé par `assets/plans/construction_t114.luau` (testé d'abord dans la copie personnelle), et non copié de la place Test. Écarts avec le tableau :
- Podium et panneaux de classement à X = −4 au lieu de 14 : les tribunes occupent X 8 à 112.
- Les trous de l'anneau de collines sont bouchés : collines à r = 150 derrière l'estrade VIP et à r = 168 derrière le panthéon. L'herbe est prolongée (`HerbeOuest`, `HerbeNord`, `HerbeSud`).
- Les incubateurs sont les vrais modèles (`Assets.Decor.incubateur`), avec leur prompt.
- Zones et stands reprennent les panneaux, étincelles et prompts des anciens ; l'arche existante est gardée (T-105).
- Panthéon (T-405 et correctif du 2026-11-17) : vrai modèle à l'échelle 1,3, posé à (−220, 30) au lieu de (−212, 0), pour qu'il ne soit plus caché par le portail depuis le centre de la place.

## Stade en blocs (T-105, 2026-11-18)

Relevé de la toile « Plan du stade » (https://claude.ai/artifact/4MmFpmq8zrvW2TiFoDanqz), validée par Loucas le 2026-11-18 (choix gardés tels que dessinés : tribunes continues, tunnel à 100 m servant d'arche au premier palier, arche bleu piste et or). Construit par `assets/plans/construction_t105.luau`, essayé d'abord dans la copie personnelle, puis dans la place partagée. Captures : `monde1_stade_blocs_spawn.jpg`, `monde1_stade_blocs_vol.jpg`.

| Élément | Dossier | Centre (X, Z) | Taille | Notes |
| --- | --- | --- | --- | --- |
| Piste | `Piste` | (60, 0) | 120 × 2 × 16 | couleur brique `#C8552D` |
| Bande de la planche | `Piste` | (119,75, 0) | 0,5 × 0,12 × 16 | rouge, sans collision ni requête (la ligne d'appel reste lue sur `PlancheAppel`) |
| Arche (2 poteaux + poutre) | `Piste.Arche` | (0, ±13) | poteaux 4 × 30 × 4, poutre 8 × 6 × 30 en haut (Y 24 à 30) | « SAUT ! » sur la poutre ; écran géant au-dessus (T-106) |
| Bordure | `Bac.Bordure` | (320, ±20,5) | cylindres 400 × 1 × 1 | sans collision |
| Panneaux 10 à 90 m | `Bac.Panneaux` | X = 120 + 4 × m, Z = −24 | petit 0,5 × 3 × 4 sur pied de 3 ; grand (50 m) 1 × 8 × 5 sur pied de 4 | côté nord seulement : le côté sud a les drapeaux animés (Z = 25) |
| Tunnel 100 m | `Bac.Tunnel` | (520, 0) | piliers 40 × 60 × 38 à Z ±41 ; linteau 40 × 12 × 120 (Y 60 à 72) | linteau sans collision ni requête : on le traverse en vol |
| Tribunes | `Decor.Tribunes` | X 20 à 480 tous les 20, avant à Z ±27 | 48 `tribune_module` (24 par côté) | côté nord tourné de 180° |

Rangés dans `ServerStorage.Modeles.BlocsT105` : 24 Parts des anciennes tribunes, les 3 blocs de l'ancienne arche, les poteaux de 10 à 100 m, 2 arbres (dans les tribunes nord et dans le tunnel).

Ce qui reste imparfait : tout est en blocs sauf les tribunes ; le texte « 50 m » passe sur deux lignes ; la coupe du plan dessinait des gradins jusqu'à Z = 54, le module de T-010 s'arrête à Z ≈ 43 (gardé). Prompts Gemini des vrais modèles dans [[Prompts IA]].

Vrais modèles posés le 2026-11-18 par `assets/plans/modeles_t105.luau` : arche (`stade_arche`, 33,6 de large), 9 panneaux (`stade_panneau_petit`, grand à 50 m), tunnel (`stade_tunnel`, 123 de large). Les blocs sont rangés dans `ServerStorage.Modeles.BlocsT105` (`ArcheBlocs`, `PanneauxBlocs`, `TunnelBlocs`). Restent en Parts, comme prévu pour les sols : piste, planche, bordure.

## Salle d'entraînement (T-206, 2026-11-24)

Relevé de la toile « Plan de la salle d'entraînement » (https://claude.ai/artifact/M7u49Lk7QE5FZzxFdgSVi6), validée par Loucas. Les six zones au sol gardent leur place et leur taille ; l'estrade VIP passe à 40 × 2 × 20 en (−90, −108) et porte deux zones 16 × 14, `VIPPuissance` (−100, −107) et `VIPVitesse` (−80, −107). Machines sur le bord extérieur de chaque zone, l'avant vers le centre de la zone (le tapis : console au bord, écran tourné vers la place). Posé directement dans la place partagée par `assets/plans/construction_t206.luau` (la copie n'a pas la place centrale). Écart avec la toile : les cages Débutant et Confirmé sont à l'échelle 0,8, écartées de 8,4, sinon leurs barres se touchent.

## Parc et lac (T-215, 2026-11-24)

Relevé de la toile « Plan du parc et du lac » (https://claude.ai/artifact/UCm6JugdAtRVrCMso3wYqU), validée par Loucas. Posé en blocs dans la place partagée par `assets/plans/construction_t215.luau` (224 Parts dans `Workspace.Mondes.Monde1.Paliers`) :

- `Arches.Arche200` et `Arche300` (X 920 et 1320) : piliers à Z ±32, poutre de Y 32 à 40 sans collision, plaque « 200 m » / « 300 m », tag `ArchePalier` avec `Distance` et `Monde`, deux `LanceurFeuArtifice` à Z ±40.
- `Parc` : 17 arbres, allée à Z −45, 4 bancs, kiosque à (700, −75) au toit qui tourne, panneau du monde 2 à X 720, 3 montgolfières à Y 70 / 95 / 110, 2 cerfs-volants, vol d'oiseaux à Y 70, collines à Z ±185 de X 560 à 1320.
- `Lac` : eau de Z ±22 à ±140 de X 920 à 1320 (dessus à Y −0,1), pilotis tous les 20 studs à Z ±21,8, roseaux, 3 voiliers, 7 canards, 4 jets d'eau.

Les 22 arbres de `Decor.ArbresPiste` entre X 520 et 1340 sont rangés dans `ServerStorage.Modeles.BlocsT215`. Rendu vérifié par captures dans Studio (parc et lac).

## Ville et collines (T-216, 2026-11-28)

Relevé de la toile « Plan de la ville et des collines » (https://claude.ai/artifact/9ywHewZEuAuHioeqBMQZTB), validée par Loucas le 2026-11-28 avec ses trois choix : route sous le bac, monument qui sert d'arche des 500 m, public des balcons en silhouettes de blocs. Posé en blocs dans la place partagée par `assets/plans/construction_t216.luau` (environ 650 Parts) :

- `Arches.Arche400` (X 1720) : copie du vrai modèle `Arche300`, `Distance` 400, lanceurs `Palier` 3.
- `Arches.Monument500` (X 2143) : piliers 14 × 80 × 14 à Z ±40, poutre sans collision de Y 73 à 85, plaque « 500 m », étoile Neon qui tourne à Y 96, socle 54 × 104, tag `ArchePalier` (`Distance` 500), 4 `LanceurFeuArtifice` (`Palier` 4).
- `Ville` : trottoirs Z ±20,5 à ±34 (dessus Y 0,4), dalles jusqu'à Z ±232 ; route en tranchée X 1500 à 1540, fond Y −14, murs dans la tranchée, pont (tablier sous le sable, trottoirs de pont à Z ±20,5 à ±26,5 qui portent le poteau des 350 m et le drapeau du vent de X 1518, rambardes à Z ±27), tunnels à Z ±195 à 215 ; 4 voitures en `Navette`. Rang 1 : 12 immeubles (I1 à I6 de chaque côté, Z ±40 à ±90, 40 à 60 de haut), bandes de fenêtres, un balcon avec un Model `Public` tagué, enseignes et linge en `Balancement`. Rang 2 : 8 immeubles à Z ±110 à ±170, 70 à 90 de haut, sans collision. Silhouettes à Z ±213.
- `Collines` : herbe prolongée (Z ±150 à ±270 de X 1320 à 2400, et X 2200 à 2400), 6 buttes, 5 éoliennes (rotor en `Rotation`), 6 statues `StatueChampion` (`Pose`) à X 1780 / 1880 / 1980, Z ±44, lueur en `Pulsation`, 20 bannières à Z ±32 (les drapeaux du vent sont à Z 25), collines de bord sur les côtés, derrière le monument et en second rang aux coins.

Rangés dans `ServerStorage.Modeles.BlocsT216` : 96 Parts d'arbres de `ArbresPiste` (X > 1320), `Herbe4` et les deux `Bordure` (remplacées dans `Decor.Sol` par leurs morceaux `…_T216`, coupés sur la largeur de la route). Captures : `monde1_ville_blocs_vol.jpg`, `monde1_collines_blocs_vol.jpg`, `monde1_ville_collines_dessus.jpg`, `monde1_ville_route.jpg`.

Vrais modèles posés le 2026-11-29 par `assets/plans/modeles_t216.luau` ([[Modèles 3D]]) : 12 immeubles du rang 1 (étroit, moyen, large, à l'échelle des blocs, public en blocs sur le balcon, 6 enseignes), 8 du rang 2 (× 1,13 à 1,875, éclaircis, sans ombre), 4 voitures, 5 éoliennes (même pied que les blocs), 6 statues (tournées de 45° vers le joueur qui arrive), 20 bannières, monument des 500 m (pivot à Y −0,6). Blocs remplacés rangés dans `BlocsT216` (`Rang1Blocs`, `Rang2Blocs`, `Voiture1Blocs`…, `Monument500Blocs`). Le linge a été sorti dans `Ville.Linge`. Captures `monde1_ville_modeles.jpg`, `monde1_ville_facade.jpg`, `monde1_collines_modeles.jpg`, `monde1_monument500.jpg`.

Ce qui reste imparfait : depuis 60 studs au-dessus du bac, un mince filet d'horizon passe encore entre les collines du lac et celles de la ville, côté nord ; restent en blocs (pas de planche) la corde à linge, l'entrée des tunnels, les silhouettes lointaines ; statues en formes simples ; fluidité sur téléphone non vérifiée (environ 330 MeshParts de plus).

## Podium et classements (T-503, 2026-11-29)

Relevé de la toile « Plan du podium et des classements » (https://claude.ai/artifact/8yLMx4hee5iqwJSTWzCESr), validée par Loucas après une retouche : podium et panneaux tournés vers le centre de la place. Blocs par `assets/plans/construction_t503.luau`, vrais modèles par `assets/plans/modeles_t503.luau` (blocs rangés dans `ServerStorage.Modeles.BlocsT503`, avec les anciens blocs de T-114).

| Élément | Dossier | Repère | Taille | Notes |
| --- | --- | --- | --- | --- |
| Podium | `Decor.Podium` | (-9,5, 42), tourné de 27° (avant vers la place) | 32 × 8,4 × 21 | `Place2` (argent) au nord, `Place1` (or) au milieu, `Place3` (bronze) au sud ; arche à médailles, deux canons |
| Panneaux | `Decor.PanneauxClassement` | (-8, -36), tourné de 24° | trois de 7,7 × 13, tous les 7,5 | `P1` Record, `P2` Distance, `P3` Concours |
| Drapeau du record | `ReplicatedStorage.Assets.Decor.drapeau_record` | planté par le code | mât de 12 | pivot au pied du mât |

Ce qui reste imparfait : le tapis rouge des blocs n'a pas été refait en modèle. Correctif du 2026-11-29 : les projecteurs `Projecteur1` et `Projecteur2` décalés de 20 studs vers la piste (mâts à X 30), leurs mâts ne passent plus derrière le podium ni les panneaux vus de la place.
