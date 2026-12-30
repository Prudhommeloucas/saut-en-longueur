# Map

La structure de la map, inspirée des captures de `inspiration/` (structure seulement, pas leurs visuels). Le plan à l'échelle se dessine avec [[Claude Design]] avant toute construction ; les noms d'objets sont dans [[Contrats]]. Style : [[Direction artistique]].

## Vue d'ensemble

```
   ┌──────────────── grands murs ────────────────┐
   │                                              │
   │  [Enclos 1] ▣squat                           │
   │  [Enclos 2] ▣squat                           │
   │  [Enclos 3] ▣squat     stand vente           │     couloir de saut (ligne droite)
   │                              ▶ AIRE DE SAUT ═╪═ Zone 1 ══╪══ Zone 2 ══╪══ Zone 3 ══ …
   │  [Enclos 4] ▣squat     stand chaussures      │     1-1 │1-2│ 1-3
   │  [Enclos 5] ▣squat                           │
   │                                              │
   │  spawn                                       │
   └──────────────────────────────────────────────┘
```

Le schéma ne donne que les positions relatives ; les distances viennent du plan.

## Le spawn

- **Biome plaine**, le même que la zone 1, sol et murs en cubes à studs.
- **Grands murs** tout autour (falaises de terre et d'herbe, arbres en cubes au sommet) : le seul passage visible est le couloir, ce qui guide le regard vers l'aire de saut.
- **Cinq enclos côte à côte**, clôturés, alignés perpendiculairement au couloir. Chaque joueur du serveur (5 joueurs) reçoit un enclos à son arrivée ([[Enclos]]).
- Au-dessus de chaque enclos, un panneau flottant : avatar, nom du joueur, revenu par seconde.
- **Un poste de squat à l'avant de chaque enclos**, avec un panneau flottant pour la charge suivante ([[Entraînement]]). Un panneau sur la clôture permet d'agrandir l'enclos.
- **Un stand de chaussures par enclos**, à côté de son poste de squat ([[Chaussures]]). Seul le propriétaire de l'enclos le voit et peut s'en servir : les autres joueurs ne voient rien à cet endroit (affiché côté client). Décision de KHALDI, 2026-12-01 (D-22).
- **Le stand de vente**, commun à tous, entre les enclos et l'aire de saut, reconnaissable au mot « VENDRE » qui flotte au-dessus, à son store rouge, à son vendeur et à l'anneau rouge au sol devant le comptoir ([[Enclos]], [[Direction artistique]]).
- **Quatre panneaux de classement** (T-504, D-33 ; H-026, 2026-12-22) contre les deux pans du mur est, deux de chaque côté de l'ouverture du couloir, face au point d'apparition : « Temps de jeu » (bleu, z 1024) et « Meilleurs sauts » (cadre orange, z 1060) contre le pan nord, « Plus gros revenus » (vert, z 1240) et « Robux dépensés » (violet, z 1276) contre le pan sud. Dix premiers mondiaux avec la tête de l'avatar. Cadres en cubes à studs, 24 × 30 studs, 10 studs entre deux panneaux ; les deux paires sont symétriques par rapport au couloir et rapprochées de l'ouverture jusqu'au stand de vente (H-027, demande de Mathieu) (`assets/plans/classements.luau`).
- **Déco** (H-022, 2026-12-22, demande de Mathieu, revient sur « pas de décor au spawn ») : les arbres, buissons, fleurs, rochers et souches de la plaine sur les corniches à mi-hauteur, de grands arbres espacés au sommet des murs, des fleurs et buissons derrière les enclos contre le mur ouest et deux peupliers aux coins est (contre les murs nord et sud depuis H-026, x 140, pour laisser le mur est aux panneaux). Le passage devant les enclos, les stands et l'aire de saut restent libres. 117 modèles, 2 928 Parts, sans collision (`assets/plans/deco_spawn.luau`).
- **Spawn plus vivant** (H-053, 2026-12-28, idée de Mathieu) : une fontaine avec un poisson contre le mur est, au nord de l'aire de saut, neuf lanternes, des touffes d'herbe qui bougent, sept papillons et six nuages qui tournent lentement au-dessus des murs. 253 pièces ; seule la fontaine est solide (`assets/plans/decor/98_spawn_vivant.luau`). Pas de son d'eau pour l'instant.
- Plus tard : stand d'événement, calendrier de cadeaux.

## L'aire de saut

Un sol d'une autre couleur à l'entrée du couloir. Le joueur qui y entre voit apparaître la jauge ([[Saut]]).

## Le couloir

- Une longue ligne droite entre deux grands murs, qui part de l'aire de saut. On le voit depuis le spawn, de plus en plus loin. Le joueur ne le parcourt jamais à pied : il y vole puis revient au spawn.
- Il est découpé en **zones**, une par biome, de plus en plus longues.
- **Zones de plus en plus grandes** (D-64, remplace D-63) : de la zone 1 à la zone 20, par paliers égaux, la longueur passe de 180 à 720 studs et la hauteur des murs de 90 à 360 (× 4) ; la largeur passe de 80 à 160 (× 2). Le couloir fait 9 000 studs. Le décor grandit comme la largeur, avec le même nombre de modèles.
- Chaque zone est découpée en **trois sous-zones de même taille** (D-22) : 3, 2 et 3 animaux. La sous-zone 1 donne les animaux les moins rares de la zone, la sous-zone 3 les plus rares ([[Animaux]]).
- **Une sous-zone vaut toujours 60 m de saut**, quelle que soit sa longueur sur la map (1 m = 1 stud en zone 1, 4 studs en zone 20 ; `Map.atterrissage`) : agrandir une zone ne change ni la progression ni les records ([[Progression]]).
- Le sol change de teinte d'une sous-zone à l'autre, et un panneau au début de chacune indique son numéro.
- Les animaux de chaque sous-zone se promènent sur place, en décor, pour donner envie d'y aller.

## Zones

Fixées à T-101 (2026-12-01, P1, [[Décisions]] D-21). Zones 11 à 20 fixées à T-107 (2026-12-05, P2, D-39) : fantaisie permise (D-29), du ciel jusqu'au cosmos, en suivant les charges de squat 31 à 60 ([[Entraînement]]) ; couloir allongé à 20 zones à T-204 (2026-12-05, P2, sol, murs et sous-zones taguées, couleurs dans `assets/plans/map.luau`) ; animaux, décor, chaussures et sons à T-611 à T-620. Le lancement vise **10 zones**, soit 30 sous-zones et 80 animaux, plus 10 secrets. Tous les biomes restent **simples et naturels**, sans fantaisie (D-23). Le couloir descend en escalier, 3 studs par sous-zone : le joueur voit loin devant lui.

Chaque biome a **sa colorimétrie** (deux tons de damier pour le sol, une couleur de murs, une couleur d'accent) et **beaucoup de petits modèles** qui lui sont propres, pour qu'on le reconnaisse au premier coup d'œil, même en plein vol. Les modèles restent en cubes à studs, comme dans les captures.

| Zone | Biome | Damier du sol | Murs | Accent | Détails (modèles) |
| --- | --- | --- | --- | --- | --- |
| 1 | Plaine (comme le spawn) | vert vif / vert clair (palette dans [[Direction artistique]]) | terre brune en damier, herbe en gradins | jaune | arbres en cubes, buissons, fleurs, souches, rochers, clôtures |
| 2 | Désert | sable / sable clair | grès orange | turquoise | cactus, palmiers, dunes, crânes, petites pyramides, oasis |
| 3 | Banquise | blanc / bleu glace | glace bleue, neige au sommet | bleu nuit | sapins enneigés, igloos, blocs de glace, stalactites, bonhommes de neige |
| 4 | Volcan | basalte gris foncé / rouge brique | roche noire, veines de lave | orange lave | rivières de lave, geysers, rochers fumants, os, obsidienne |
| 5 | Forêt | vert sapin / vert moyen | terre sombre, herbe foncée | brun | grands arbres en cubes, souches, champignons, fougères, rochers moussus |
| 6 | Savane | ocre jaune / paille | terre ocre, herbe sèche | orange | acacias, hautes herbes, termitières, rochers plats |
| 7 | Jungle | vert vif / vert émeraude | terre brune, herbe dense | rouge fleur | palmiers, lianes, grandes feuilles, fleurs, cascades |
| 8 | Marais | vert olive / kaki | boue, herbe olive | vert d'eau | roseaux, nénuphars, troncs morts, flaques |
| 9 | Canyon | terre cuite / orange clair | roche rouge en strates | sable | piliers rocheux, arches, buissons secs, cactus bas |
| 10 | Montagne | gris roche / gris clair | roche grise, neige au sommet | bleu glace | sapins, rochers, plaques de neige, petits cairns |
| 11 | Nuages | blanc / bleu ciel | nuages en cubes | or | îles flottantes, arcs-en-ciel, montgolfières, plumes |
| 12 | Bonbons | rose / crème | biscuit et glaçage | menthe | sucettes, beignets, cornets de glace, sucres d'orge |
| 13 | Cristaux | violet / lilas | améthyste | cyan | géodes, prismes lumineux, stalagmites de quartz |
| 14 | Orage | gris ardoise / bleu nuit | nuages noirs | jaune éclair | éclairs en Neon, paratonnerres, flaques, girouettes |
| 15 | Forêt enchantée | vert mousse / turquoise | racines géantes | rose lumineux | champignons géants lumineux, lucioles, arbre-monde |
| 16 | Royaume des géants | pierre / herbe | remparts | rouge | tours de château, bottes et épées géantes, ponts-levis |
| 17 | Enfers de lave | noir / rouge sombre | obsidienne | orange vif | colonnes de lave, cristaux de feu, ossements de dragon |
| 18 | Lune | gris lunaire / blanc | cratères | bleu pâle | cratères, drapeaux, fusées, satellites |
| 19 | Planètes | ocre / rouge Mars | anneaux | violet | planètes en orbite, astéroïdes, comètes |
| 20 | Galaxie | violet nuit / bleu profond | ciel étoilé | blanc étoile | nébuleuses, étoiles filantes, trou noir au bout |
| Plus tard | Plage, prairie fleurie, toundra, grottes… | | | | |

**Décor des faces des murs** (H-050, 2026-12-28, P3, demande de Mathieu : « des cascades, petites décorations… pas trop gros pour pas saturer le jeu ») : `assets/plans/decor/97_murs.luau` habille les grandes faces nues, les corniches et les sommets gardant leur décor. Par mur : une cascade à deux étages (sommet → corniche, ruisseau, corniche → sol, bassins) dans la matière du biome (eau, sable, glace figée, lave, eau du marais, lumière cyan ou rose, poussière d'étoiles), quatre lianes (lierre, racines, mousse, stalactites de glace ou de cristal) et trois à cinq incrustations (rochers, fleurs, champignons, fossiles, strates, cristaux, veines de lave, bonbons, éclairs, torches, cratères, étoiles) ; une grotte par zone au pied d'un mur, parfois avec deux yeux qui brillent (porte au Royaume des géants, sas sur la Lune, portail dans la Galaxie) ; un vol de trois oiseaux dans les biomes naturels et les Nuages. Les biomes qui avaient déjà des cascades ou des lianes sur leurs faces n'en reçoivent pas d'autres. Pas d'arche entre les zones (choix de Mathieu). L'eau qui coule, les yeux, les flammes et les oiseaux bougent par le tag `DecorAnime` ([[Contrats]]), sans code nouveau. 2 284 pièces en tout, au plus 174 par zone (moins de 3 % de la map), sans collision ni ombre pour les petites.

**Décor du ciel et des bords** (H-059, 2026-12-28, P3, demande de Mathieu : « améliorer la map comme les nuages du spawn ») : `assets/plans/decor/96_ciel.luau`, rien sur le sol du couloir ni dans le vol. Par zone : nuages du biome au-dessus des murs (cubes blancs, sable qui flotte au Désert, glaçons à la Banquise, fumée noire au Volcan et aux Enfers, nuages d'orage, barbe à papa aux Bonbons, brume rose ou lilas, astéroïdes qui tournent dans l'espace) ; un pont d'un étage du haut à l'autre, au-dessus du vol (cordes, pierre, glace, cristal, bonbons, obsidienne, passerelle spatiale) ; mâts et fanions de la couleur de la zone en haut des murs, qui flottent ; une cascade qui tombe d'un nuage dans le vide, derrière un mur. Selon le biome : un grand arc-en-ciel qui enjambe le couloir (Jungle, Nuages, Bonbons, Forêt enchantée ; pas en Plaine, trop près du départ), des montgolfières qui se balancent et un dirigeable qui tourne en grand cercle, un moulin ou une éolienne aux pales qui tournent, des planètes géantes avec anneau et lune qui tournent (Lune, Planètes, Galaxie). Tout bouge par le tag `DecorAnime` ; les grands objets lointains portent l'attribut `Distance` ([[Contrats]]). Rayons de soleil et aurores boréales essayés puis retirés (choix de Mathieu : « c'est moche »). Environ 4 000 pièces (10 % de la map), sans collision ni ombre.

**Couloir visible de loin** (H-059, 2026-12-29, P3, demande de Mathieu : « ça ne charge pas au loin ») : le streaming ne charge le couloir que jusqu'à 1 024 studs, au-delà c'était le vide. Les dossiers `Sol`, `Murs` et `Decor` de chaque zone sont devenus des Models réglés en **SLIM** (`assets/plans/decor/95_lointain.luau`) : Roblox affiche une version légère des zones non chargées, et regroupe leurs pièces en moins d'appels de dessin. Ponts et arcs-en-ciel de `DecorCiel` sont aussi en SLIM ; planètes et anneaux restent toujours chargés (`Persistent`). Ce qui bouge (DecorMurs, Surprises, nuages, montgolfières) n'est pas en SLIM. Un plan qui recrée ces dossiers en Folder (`99_placement.luau`, `map.luau`) fait perdre le réglage : relancer `95_lointain.luau` après. Les images SLIM se calculent au premier lancement (une à deux minutes) ; essayé en Play le 2026-12-29 : couloir visible jusqu'à la zone 20, aucune erreur.

**Surprises à repérer en vol** (H-054, 2026-12-28, idée de Mathieu) : un détail animé par zone, sur la corniche, jamais sur le sol (219 pièces en tout, sans collision, `assets/plans/decor/99_surprises.luau`). Dans l'ordre des zones : taupe, serpent dans une jarre, bonhomme de neige qui fait coucou, poisson de lave, hibou qui cligne, suricates, singe qui se balance, poisson du marais, wagonnet d'or, chèvre qui bondit, baleine de nuage, bonhomme de pain d'épice, golem de cristal, œil géant dans une grotte, fée, géant qui se redresse, poisson des enfers, fusée qui décolle, soucoupe volante, astronaute. Sans son pour l'instant. Lancer ce plan après `99_placement.luau` et `97_murs.luau` : il évite leur décor.

**Allègement sans changement visible** (H-023, 2026-12-22, P3) : `assets/plans/optimisation_map.luau` retire les textures des faces entièrement cachées contre une autre pièce (4 617 sur 12 644), enlève l'ombre des pièces très fines ou minuscules (2 655) et le contact des pièces sans collision, sur le spawn, le couloir et les stands. **À relancer après toute reconstruction de la map ou du décor.**

Beaucoup de détails, mais le jeu doit tourner sur téléphone : modèles réutilisés d'une sous-zone à l'autre, peu de pièces par modèle, et chargement par distance (`StreamingEnabled`) ; à vérifier dès la construction de la zone 1 (T-202).

## Règles

- Chaque sous-zone est une Part marquée par un tag et des attributs ([[Contrats]]) : on ajoute une zone sans toucher au code.
- Le décor du couloir est riche mais économe (voir plus haut) : le joueur le traverse très vite et le jeu doit tourner sur téléphone.
- **Décor des biomes** (2026-12-02) : par biome, 3 arbres et 5 éléments de décor en cubes à studs, avec des variantes tirées au sort (scripts `assets/plans/decor/`). **2/3 sur le sol, 1/3 sur les murs** (choix de KHALDI) : 66 modèles par zone, dont 44 sur le sol du couloir, dans une bande de 26 studs le long de chaque mur (le milieu du couloir, environ 28 studs, reste libre pour les atterrissages et les animaux) ; le reste sur les corniches, le sommet des murs et, pour la jungle, accroché à la face des murs (lianes, cascades). Pas de décor au spawn au départ (choix de KHALDI) ; depuis le 2026-12-22, une déco de plaine au spawn (H-022, voir « Le spawn »). Sans collision. Total : 660 modèles, 16 124 Parts ; les quantités se règlent en tête de `99_placement.luau`, à baisser si le jeu rame sur téléphone.
- Style : **damier à deux tons de 4 studs** sur les sols et les murs, avec des studs sur les deux tons, comme dans les captures de `inspiration/` (textures `damier` et `studs`, [[Registre des images]]).
- **Spawn surélevé** de 22 studs au-dessus du début du couloir. **Murs en deux étages de même hauteur** : l'étage du haut recule de 24 studs, ce qui laisse une large corniche d'herbe entre les deux. Les murs du spawn sont à la hauteur de ceux de la zone 1 et s'y raccordent sans marche. L'herbe (ou le sable, la neige) des sommets déborde d'un demi-stud sur le mur, avec des coulures.
- **Spawn moins profond** (2026-12-09, demande de KHALDI) : le mur du fond est à 120 studs de l'aire de saut (au lieu de 150) ; enclos, postes de squat et stands de chaussures ont avancé de 30. Le point d'apparition et le retour sont à 15 studs de l'aire de saut, **invisibles** (plus de plaque au sol). Le joueur marche à 45 studs/s depuis T-610 (`Config/Personnage`, Roblox : 16 ; 24 avant le 2026-12-10) : environ 3 s de l'enclos le plus loin à l'aire de saut.
- **Couloir en escalier** : chaque **zone** est 2 studs plus bas que la précédente ; chaque sous-zone commence par une **bande blanc sablé** de 2 studs. Valeurs exactes dans `assets/plans/Plan de la map.md`.
