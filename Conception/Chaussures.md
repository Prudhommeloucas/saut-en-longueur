# Chaussures

Les chaussures remplacent la nourriture et les arcs des références : elles décident des animaux qu'on peut attraper, pas de la distance. Voir [[Animaux]] et [[Économie]].

## Principe

- Achetées en pièces au **stand de chaussures de son enclos**, visible de lui seul ([[Map]]). Le joueur en porte une paire ; une paire achetée est portée tout de suite, et on peut remettre une autre paire possédée.
- Fenêtre du stand : une rangée de cartes qui défile, une par paire, avec son nom, sa rareté, son modèle, la sous-zone visée et un gros bouton « Acheter » (avec le prix) ou « Porter » ([[HUD]]).
- **Une paire par sous-zone** : trois paires par zone, trente pour dix zones (D-21). La paire n° 4 est « faite pour » la sous-zone 1 de la zone 2, et ainsi de suite.
- La première paire est gratuite.

## Effet sur le tirage

Dans une sous-zone, le tirage se fait entre ses animaux (trois, deux ou trois, [[Animaux]]) :

| Chaussures portées | Animaux possibles dans la sous-zone |
| --- | --- |
| Moins bonnes que la paire de la sous-zone | Seulement le plus commun |
| La paire de la sous-zone | Tous, chances de base |
| Une paire plus loin | Tous, chances des plus rares augmentées (bonus de chance par paire au-delà, à régler) |

Atterrir loin ne suffit donc pas : il faut aussi les bonnes chaussures. C'est le moteur d'achat principal. Le sélecteur de puissance permet de viser la sous-zone de ses meilleures chaussures ([[Saut]]).

## Apparence

Chaque paire a sa couleur et sa forme en cubes, et un petit effet à la course (poussière, étincelles, traînée) qui grandit avec le rang ([[Effets visuels]]).

## Les trente paires

Fixées à T-103 (2026-12-01, P2, validées par Loucas). Numérotées de 1 à 30 dans l'ordre du tableau : la paire 3 × (zone − 1) + n est faite pour la sous-zone n de la zone.

| Zone | Sous-zone 1 | Sous-zone 2 | Sous-zone 3 |
| --- | --- | --- | --- |
| 1 Plaine | Chaussons (gratuits) | Baskets | Crampons |
| 2 Désert | Sandales | Bottes de cowboy | Babouches dorées |
| 3 Banquise | Après-ski | Raquettes | Patins à glace |
| 4 Volcan | Semelles de basalte | Bottes de pompier | Bottes magma |
| 5 Nuages | Sabots nuage | Chaussons plume | Sandales ailées |
| 6 Bonbons | Tennis guimauve | Bottes réglisse | Baskets arc-en-ciel |
| 7 Orage | Bottes de pluie | Baskets éclair | Bottes tonnerre |
| 8 Cristaux | Sabots quartz | Baskets prisme | Bottes diamant |
| 9 Lune | Bottes lunaires | Bottes antigravité | Bottes-fusées |
| 10 Galaxie | Baskets comète | Bottes nébuleuse | Chaussures supernova |

## À fixer

Prix et bonus de chance au-delà de la sous-zone (T-104). Tout va dans `Config`.
