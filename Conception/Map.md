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
- **Le stand de vente**, commun à tous, entre les enclos et l'aire de saut, signalé par un grand mot « VENDRE » ([[Enclos]]).
- Plus tard : stand d'événement, calendrier de cadeaux.

## L'aire de saut

Un sol d'une autre couleur à l'entrée du couloir. Le joueur qui y entre voit apparaître la jauge ([[Saut]]).

## Le couloir

- Une longue ligne droite entre deux grands murs, qui part de l'aire de saut. On le voit depuis le spawn, de plus en plus loin. Le joueur ne le parcourt jamais à pied : il y vole puis revient au spawn.
- Il est découpé en **zones**, une par biome, de même longueur, à fixer avec le plan (de l'ordre de 150 à 200 studs).
- Chaque zone est découpée en **trois sous-zones de même taille** (60 studs chacune, D-22) : 3, 2 et 3 animaux. La sous-zone 1 donne les animaux les moins rares de la zone, la sous-zone 3 les plus rares ([[Animaux]]).
- Le sol change de teinte d'une sous-zone à l'autre, et un panneau au début de chacune indique son numéro.
- Les animaux de chaque sous-zone se promènent sur place, en décor, pour donner envie d'y aller.

## Zones

Fixées à T-101 (2026-12-01, P1, [[Décisions]] D-21). Le lancement vise **10 zones**, soit 30 sous-zones et 80 animaux, plus 10 secrets. Les cinq premières restent au sol, les cinq suivantes montent dans le ciel puis dans l'espace : le joueur sent qu'il saute de plus en plus loin.

Chaque biome a **sa colorimétrie** (deux tons de damier pour le sol, une couleur de murs, une couleur d'accent) et **beaucoup de petits modèles** qui lui sont propres, pour qu'on le reconnaisse au premier coup d'œil, même en plein vol. Les modèles restent en cubes à studs, comme dans les captures.

| Zone | Biome | Damier du sol | Murs | Accent | Détails (modèles) |
| --- | --- | --- | --- | --- | --- |
| 1 | Plaine (comme le spawn) | vert vif / vert clair | terre brune en damier, herbe en gradins | jaune | arbres en cubes, buissons, fleurs, souches, rochers, clôtures |
| 2 | Désert | sable / sable clair | grès orange | turquoise | cactus, palmiers, dunes, crânes, petites pyramides, oasis |
| 3 | Banquise | blanc / bleu glace | glace bleue, neige au sommet | bleu nuit | sapins enneigés, igloos, blocs de glace, stalactites, bonhommes de neige |
| 4 | Volcan | basalte gris foncé / rouge brique | roche noire, veines de lave | orange lave | rivières de lave, geysers, rochers fumants, os, obsidienne |
| 5 | Nuages | blanc / bleu ciel pâle | nuages en cubes | or | colonnes, montgolfières, arcs-en-ciel, îlots flottants |
| 6 | Bonbons | rose / violet pastel | gaufrette et chocolat | menthe | sucettes, sucres d'orge, gâteaux, guimauves |
| 7 | Orage | violet sombre / gris ardoise | nuages noirs | jaune éclair | éclairs, paratonnerres, tourbillons, pluie |
| 8 | Cristaux | turquoise / mauve | roche cristalline | rose néon | cristaux géants, aurore, champignons lumineux |
| 9 | Lune | gris lunaire / gris clair | roche grise criblée de cratères | blanc | cratères, fusée, drapeau, satellites, rochers flottants |
| 10 | Galaxie | bleu nuit / violet étoilé | vide étoilé | cyan | planètes, anneaux, étoiles, comètes, nébuleuses |
| Plus tard | Forêt, jungle, marais, canyon… | | | | |

Beaucoup de détails, mais le jeu doit tourner sur téléphone : modèles réutilisés d'une sous-zone à l'autre, peu de pièces par modèle, et chargement par distance (`StreamingEnabled`) ; à vérifier dès la construction de la zone 1 (T-202).

## Règles

- Chaque sous-zone est une Part marquée par un tag et des attributs ([[Contrats]]) : on ajoute une zone sans toucher au code.
- Le décor du couloir est riche mais économe (voir plus haut) : le joueur le traverse très vite et le jeu doit tourner sur téléphone.
- Style de tous les sols : **damier à deux tons avec texture de studs**, comme dans les captures de `inspiration/`. Murs en damier aussi, avec un sommet en gradins de la couleur du biome.
