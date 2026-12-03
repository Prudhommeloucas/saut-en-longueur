# Chaussures

Les chaussures remplacent la nourriture et les arcs des références : elles décident des animaux qu'on peut attraper, pas de la distance. Voir [[Animaux]] et [[Économie]].

## Principe

- Achetées en pièces au **stand de chaussures de son enclos**, visible de lui seul ([[Map]]). Le joueur en porte une paire ; une paire achetée est portée tout de suite, et on peut remettre une autre paire possédée.
- Fenêtre du stand : une rangée de cartes qui défile, une par paire, avec son nom, sa rareté, son modèle, la sous-zone visée et un gros bouton « Acheter » (avec le prix) ou « Porter » ([[HUD]]).
- **Une paire par sous-zone** : trois paires par zone, soixante pour vingt zones (D-28). La paire n° 4 est « faite pour » la sous-zone 1 de la zone 2, et ainsi de suite.
- La première paire est gratuite.

## Effet sur le tirage

Dans une sous-zone, le tirage se fait entre ses animaux (trois, deux ou trois, [[Animaux]]) :

| Chaussures portées | Animaux possibles dans la sous-zone |
| --- | --- |
| Une paire de retard | Seulement le plus commun, une fois sur deux |
| Deux paires de retard | Seulement le plus commun, une fois sur cinq |
| Trois paires de retard ou plus | Rien : « Tes chaussures ne tiennent pas ! » |
| La paire de la sous-zone | Tous, chances de base |
| Une paire plus loin | Tous ; chances des plus rares et du secret × 1,25 par paire d'avance, trois paires au plus (× 1,95) |

Atterrir loin ne suffit donc pas : il faut aussi les bonnes chaussures. C'est le moteur d'achat principal. Le sélecteur de puissance permet de viser la sous-zone de ses meilleures chaussures ([[Saut]]).

## Apparence

Chaque paire a sa couleur et sa forme en cubes, et un petit effet à la course (poussière, étincelles, traînée) qui grandit avec le rang ([[Effets visuels]]).

### Modèles

- Faits pour les paires 1 à 5 (2026-12-02, P1, version 2 détaillée) : **Chaussons** lapin roses, **Baskets** montantes blanches à éclair rouge, **Crampons** vert fluo à col chaussette, **Sandales** en cuir à boucles et fleur, **Bottes de cowboy** à bout pointu, étoile et éperon. Construits par `assets/plans/chaussures.luau`, rangés dans `ReplicatedStorage.Assets.Chaussures` ([[Contrats]], [[Registre des modèles]]).
- Une seule chaussure par modèle, symétrique, clonée sur chaque pied (R15 et R6) ; la pose est décrite dans [[Direction artistique]].
- Faits pour les paires 6 à 15 (2026-12-02, P1, même style) : **Babouches dorées** à bout relevé, **Après-ski** matelassés à col de fourrure, **Raquettes** (cadre et cordage sous une chaussure de rando), **Patins à glace** à lame, **Semelles de basalte** à lave, **Bottes de pompier** à bandes réfléchissantes, **Bottes magma** à flammes, **Sabots nuage**, **Chaussons plume**, **Sandales ailées**. Construits par `assets/plans/chaussures_6_15.luau`. En jeu avec des prix et des raretés provisoires dans `src/shared/Config/Chaussures.luau` ; prix de T-106 depuis.
- Reste à faire : les paires 16 à 60, et l'effet à la course.

### Achat (en jeu depuis T-306, 2026-12-02)

- On marche sur l'anneau cyan de son stand : la fenêtre s'ouvre, elle se ferme en sortant. Les stands des autres enclos ne sont pas affichés.
- **Dans l'ordre** : une paire ne s'achète qu'une fois la précédente possédée (`DANS_L_ORDRE`, choix de mise en œuvre, réglable). Les suivantes s'affichent « VERROUILLÉ », en silhouette.
- Une paire achetée est portée tout de suite ; « PORTER » remet une paire possédée. Le serveur vérifie la paire, l'ordre, les pièces et que le joueur est à son stand.
- Prix fixés à T-104, refaits à T-106 dans `src/shared/Config/Chaussures.luau` : paire p = 160 × 2,92^(p − 2), arrondi à deux chiffres (Baskets 160, Crampons 470, Sandales 1 400, Bottes de cowboy 4 000… Sandales ailées 180 M, Chaussures supernova 1,7 Qa, paire 60 160 Oc) ; table complète dans [[Progression]]. Raretés provisoires pour la carte : Commun, Commun, Peu commun, Peu commun, Rare.
- Les chaussures n'agissent pas encore sur le tirage : la capture (T-304) lira `Chaussures.numero(joueur)`. Elles ne donnent plus de bonus d'appel au saut hérité.

## Les soixante paires

Les trente premières fixées à T-103 (2026-12-01, P2, validées par Loucas) ; les paires 31 à 60 se nommeront avec les biomes des zones 11 à 20 (T-107). Numérotées de 1 à 60 dans l'ordre du tableau : la paire 3 × (zone − 1) + n est faite pour la sous-zone n de la zone.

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

## Équilibrage

Fixé à T-104 ([[Progression]]) : prix ci-dessus, chances de capture et bonus d'avance dans `Config/Animaux` (`CAPTURE_RETARD`, `BONUS_CHANCE_PAIRE`). Atterrir plus loin que ses chaussures rapporte moins que viser sa propre sous-zone : les chaussures sont une vraie porte, au même titre que la puissance.
