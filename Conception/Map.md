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
- **Deux stands** entre les enclos et l'aire de saut : le **stand de chaussures** ([[Chaussures]]) et le **stand de vente**, signalé par un grand mot « VENDRE » ([[Enclos]]).
- Plus tard : stand d'événement, calendrier de cadeaux.

## L'aire de saut

Un sol d'une autre couleur à l'entrée du couloir. Le joueur qui y entre voit apparaître la jauge ([[Saut]]).

## Le couloir

- Une longue ligne droite entre deux grands murs, qui part de l'aire de saut. On le voit depuis le spawn, de plus en plus loin. Le joueur ne le parcourt jamais à pied : il y vole puis revient au spawn.
- Il est découpé en **zones**, une par biome, de même longueur, à fixer avec le plan (de l'ordre de 150 à 200 studs).
- Chaque zone est découpée en **trois sous-zones** : 3, 2 et 3 animaux. La sous-zone 1 donne les animaux les moins rares de la zone, la sous-zone 3 les plus rares ([[Animaux]]).
- Le sol change de teinte d'une sous-zone à l'autre, et un panneau au début de chacune indique son numéro.
- Les animaux de chaque sous-zone se promènent sur place, en décor, pour donner envie d'y aller.

## Zones

Biomes proposés, à choisir et à ordonner librement. Le lancement vise 5 zones, soit 15 sous-zones et 40 animaux, plus 5 secrets.

| Zone | Biome |
| --- | --- |
| 1 | Plaine (comme le spawn) |
| 2 | Forêt |
| 3 | Désert |
| 4 | Banquise |
| 5 | Volcan |
| Plus tard | Marais, canyon, jungle, nuages, espace… |

## Règles

- Chaque sous-zone est une Part marquée par un tag et des attributs ([[Contrats]]) : on ajoute une zone sans toucher au code.
- Le décor du couloir reste léger : le joueur le traverse très vite et le jeu doit tourner sur téléphone.
