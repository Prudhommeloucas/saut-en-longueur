# Chaussures

Les chaussures remplacent la nourriture et les arcs des références : elles rendent plus précieux l'animal attrapé (mutation et taille), sans décider de l'espèce ni de la distance (D-41). Voir [[Animaux]] et [[Économie]].

## Principe

- Achetées en pièces au **stand de chaussures de son enclos**, visible de lui seul ([[Map]]). Le joueur en porte une paire ; une paire achetée est portée tout de suite, et on peut remettre une autre paire possédée.
- Fenêtre du stand (H-029, 2026-12-23, demande de Loucas : moins d'étapes pour acheter) : les soixante paires **à la suite dans une seule rangée** qui défile (doigt, molette, barre du bas ; LB/RB ou Q/E sautent d'un monde), sans onglets ni flèches. Derrière chaque modèle, l'illustration de son monde (`Config/Chaussures.VIGNETTES`, les mêmes que l'Index) ; le nom du monde est au-dessus de sa première paire. Elle s'ouvre sur la prochaine paire à acheter, au centre, et avance d'elle-même après un achat : on achète à la suite sans bouger le doigt. Plus de message « Achetée et portée » ni « Tu portes », qui cachaient la rangée. Remplace la version à pages de T-502 ([[HUD]]).
- **Soixante paires** (D-28), de plus en plus chères, chacune un peu plus forte que la précédente ; elles ne sont plus « faites pour » une sous-zone (D-41).
- La première paire est gratuite.

## Effet sur le tirage

Depuis D-41 (2026-12-09, Loucas), les chaussures n'ont **plus de lien avec les zones** : où qu'on atterrisse, on attrape un animal de la sous-zone, aux chances de base ([[Animaux]]). Une paire augmente seulement les **chances de mutation et de taille** de l'animal attrapé : × (1 + 0,15 × ln n) pour la paire n (`Config/Chaussures.BONUS_PAIRE`, D-43, baissé de 0,75 à 0,15 par D-46) : fort au début, plus doux ensuite, soit × 1,1 pour la deuxième, × 1,35 pour la dixième, × 1,61 pour la soixantième (mutation 16 % → 27 %, taille 19 % → 31 %) (avant le 2026-12-09 : + 5 % par paire, qu'on ne sentait pas). La carte du stand affiche ce bonus (« Mutation/taille × 1,10 ») à la place de la sous-zone visée.

Pour aller plus loin, il faut donc sauter plus loin ; les chaussures rendent les animaux attrapés plus précieux (le modèle les compte dans le rythme, [[Progression]]).

## Apparence

Chaque paire a sa couleur et sa forme en cubes, et un petit effet à la course (poussière, étincelles, traînée) qui grandit avec le rang ([[Effets visuels]]).

### Modèles

- Faits pour les paires 1 à 5 (2026-12-02, P1, version 2 détaillée) : **Chaussons** lapin roses, **Baskets** montantes blanches à éclair rouge, **Crampons** vert fluo à col chaussette, **Sandales** en cuir à boucles et fleur, **Bottes de cowboy** à bout pointu, étoile et éperon. Construits par `assets/plans/chaussures.luau`, rangés dans `ReplicatedStorage.Assets.Chaussures` ([[Contrats]], [[Registre des modèles]]).
- Une seule chaussure par modèle, symétrique, clonée sur chaque pied (R15 et R6) ; la pose est décrite dans [[Direction artistique]].
- Faits pour les paires 6 à 15 (2026-12-02, P1, même style) : **Babouches dorées** à bout relevé, **Après-ski** matelassés à col de fourrure, **Raquettes** (cadre et cordage sous une chaussure de rando), **Patins à glace** à lame, **Semelles de basalte** à lave, **Bottes de pompier** à bandes réfléchissantes, **Bottes magma** à flammes, **Sabots nuage**, **Chaussons plume**, **Sandales ailées** (ces trois-là remplacés le 2026-12-10, voir plus bas). Construits par `assets/plans/chaussures_6_15.luau`. En jeu avec des prix et des raretés provisoires dans `src/shared/Config/Chaussures.luau` ; prix de T-106 depuis.
- Zone 5 refaite pour la forêt (2026-12-10, P2, choix de KHALDI) : **Sabots gland** (sabot de bois en gland, chapeau quadrillé, feuille de chêne), **Chaussons renard** (museau, truffe, oreilles, queue touffue), **Bottes de bûcheron** (semelle crantée, lacets jaunes, revers à carreaux rouges, sapin brodé). Identifiants gardés (`SabotsNuage`, `ChaussonsPlume`, `SandalesAilees`) pour ne pas toucher aux sauvegardes. Construits par `assets/plans/chaussures_zone5.luau`.
- Faits pour les paires 16 à 30 (2026-12-07, P2, même style, planche Claude Design validée par Loucas) :
  - zone 6, savane : **Chaussures de safari** à col kaki, **Sandales tressées**, **Bottes zèbre** à crinière ;
  - zone 7, jungle : **Bottes d'explorateur** à boussole, **Sandales feuille**, **Baskets toucan** à bec orange ;
  - zone 8, marais : **Cuissardes de pêcheur** à flotteur, **Sabots nénuphar** à fleur rose, **Bottes crocodile** à museau et yeux ;
  - zone 9, canyon : **Chaussures de randonnée**, **Mocassins à franges** perlés, **Bottes cactus** à épines et fleur ;
  - zone 10, montagne : **Chaussons d'escalade** violets, **Bottes d'alpinisme** à crampons, **Bottes de glacier** à cristaux lumineux.
  Construits par `assets/plans/chaussures_16_30.luau` ; pièces exportées dans `chaussures_16_30.pieces.txt`, planche refaite par `planche_chaussures.ps1`. Raretés provisoires : Légendaire jusqu'à la paire 22, Mythique ensuite.
- Faits pour les paires 31 à 60 (2026-12-07, P2, même style, planche « Chaussures des zones 11 à 20 » validée par Loucas, https://claude.ai/artifact/PncyrAhb5ymR8XnF4ys5Di) :
  - zone 11, nuages : **Chaussons cumulus** bouffis, **Bottes arc-en-ciel**, **Bottes montgolfière** à nacelle d'osier et ballon ;
  - zone 12, bonbons : **Tennis guimauve**, **Bottes réglisse** à spirale, **Baskets sucre d'orge** à canne au talon ;
  - zone 13, cristaux : **Sabots quartz** à pointes lumineuses, **Baskets prisme** qui défont un rayon en arc-en-ciel, **Bottes diamant** ;
  - zone 14, orage : **Bottes de pluie** jaunes, **Baskets éclair**, **Bottes tonnerre** à bord en nuage et éclairs ;
  - zone 15, forêt enchantée : **Sabots champignon** à chapeau rouge, **Chaussons mousse** fleuris, **Bottes lucioles** ;
  - zone 16, royaume des géants : **Pantoufles royales** à hermine et couronne, **Solerets de chevalier**, **Bottes de sept lieues** ;
  - zone 17, enfers de lave : **Sabots d'obsidienne** fissurés de lave, **Baskets de braise**, **Bottes cornues** ;
  - zone 18, lune : **Bottes lunaires** d'astronaute, **Bottes antigravité** à anneau flottant, **Bottes-fusées** à flamme ;
  - zone 19, planètes : **Bottes martiennes** à crampons, **Baskets à anneaux**, **Bottes astéroïde** à minerais ;
  - zone 20, galaxie : **Baskets comète**, **Bottes nébuleuse**, **Chaussures supernova**.
  Construits par `assets/plans/chaussures_31_60.luau` ; pièces dans `chaussures_31_60.pieces.txt`, planche par `planche_chaussures.ps1` (`-Titre`, `-SousTitre`). Toutes Mythique (raretés provisoires). Les soixante paires ont leur modèle.
- Effet à la course : fait le 2026-12-07 (contrôleur `EffetsChaussures`, réglages `EFFET_COURSE`), voir [[Effets visuels]].

### Achat (en jeu depuis T-306, 2026-12-02)

- On marche sur l'anneau cyan de son stand : la fenêtre s'ouvre, elle se ferme en sortant. Les stands des autres enclos ne sont pas affichés.
- **Dans l'ordre** : une paire ne s'achète qu'une fois la précédente possédée (`DANS_L_ORDRE`, choix de mise en œuvre, réglable). Les suivantes s'affichent « VERROUILLÉ », en silhouette.
- Une paire achetée est portée tout de suite ; « PORTER » remet une paire possédée. Le serveur vérifie la paire, l'ordre, les pièces et que le joueur est à son stand.
- Prix refaits le 2026-12-09 (D-43) dans `src/shared/Config/Chaussures.luau` : paire p = 120 × 3,95^(p − 2) ; **refaits le 2026-12-10 (D-45, T-610)** : 120 × 3^(p − 2) × remise du début, arrondi à deux chiffres (Baskets 14, Crampons 43, Sandales 130, Bottes de cowboy 380… paire 60 5,7 × 10²⁹)  ; **refaits le 2026-12-15 (D-58, T-308)** : 120 × 2,95^(p − 2) × remise (Baskets 14, Crampons 42, Sandales 120, Bottes de cowboy 360… paire 60 2,1 × 10²⁹) ; table complète dans [[Progression]]. Raretés provisoires pour la carte : Commun, Commun, Peu commun, Peu commun, Rare.
- **Dix raretés** (2026-12-09, P1, demande de KHALDI : « plus de raretés ») : Commun, Peu commun, Rare, Épique, Légendaire, Mythique, puis **Divin** (jaune pâle), **Céleste** (cyan), **Cosmique** (bleu profond), **Éternel** (rouge). Une rareté pour six paires (deux zones) : paires 1 à 6 Commun… 55 à 60 Éternel. Elles règlent la couleur de la carte et l'effet à la course (`COULEURS_RARETE`, `EFFET_COURSE`), rien d'autre.
- Les chaussures n'agissent pas encore sur le tirage : la capture (T-304) lira `Chaussures.numero(joueur)`. Elles ne donnent plus de bonus d'appel au saut hérité.

## Les soixante paires

Les trente premières fixées à T-103 (2026-12-01, P2, validées par Loucas). Les zones 6 à 10 sont renommées le 2026-12-07 (P2) pour suivre leurs biomes. Leurs anciens noms (Tennis guimauve, Bottes de pluie, Sabots quartz, Bottes lunaires, Chaussures supernova…) peuvent servir aux zones 11 à 20 de même thème (bonbons, orage, cristaux, lune, galaxie) ; les paires 31 à 60 sont nommées le 2026-12-07 (P2, validées par Loucas) avec les biomes des zones 11 à 20 (T-107), en reprenant ces anciens noms. Numérotées de 1 à 60 dans l'ordre du tableau : la paire 3 × (zone − 1) + n est faite pour la sous-zone n de la zone.

| Zone | Sous-zone 1 | Sous-zone 2 | Sous-zone 3 |
| --- | --- | --- | --- |
| 1 Plaine | Chaussons (gratuits) | Baskets | Crampons |
| 2 Désert | Sandales | Bottes de cowboy | Babouches dorées |
| 3 Banquise | Après-ski | Raquettes | Patins à glace |
| 4 Volcan | Semelles de basalte | Bottes de pompier | Bottes magma |
| 5 Forêt | Sabots gland | Chaussons renard | Bottes de bûcheron |
| 6 Savane | Chaussures de safari | Sandales tressées | Bottes zèbre |
| 7 Jungle | Bottes d'explorateur | Sandales feuille | Baskets toucan |
| 8 Marais | Cuissardes de pêcheur | Sabots nénuphar | Bottes crocodile |
| 9 Canyon | Chaussures de randonnée | Mocassins à franges | Bottes cactus |
| 10 Montagne | Chaussons d'escalade | Bottes d'alpinisme | Bottes de glacier |
| 11 Nuages | Chaussons cumulus | Bottes arc-en-ciel | Bottes montgolfière |
| 12 Bonbons | Tennis guimauve | Bottes réglisse | Baskets sucre d'orge |
| 13 Cristaux | Sabots quartz | Baskets prisme | Bottes diamant |
| 14 Orage | Bottes de pluie | Baskets éclair | Bottes tonnerre |
| 15 Forêt enchantée | Sabots champignon | Chaussons mousse | Bottes lucioles |
| 16 Royaume des géants | Pantoufles royales | Solerets de chevalier | Bottes de sept lieues |
| 17 Enfers de lave | Sabots d'obsidienne | Baskets de braise | Bottes cornues |
| 18 Lune | Bottes lunaires | Bottes antigravité | Bottes-fusées |
| 19 Planètes | Bottes martiennes | Baskets à anneaux | Bottes astéroïde |
| 20 Galaxie | Baskets comète | Bottes nébuleuse | Chaussures supernova |

## Équilibrage

Fixé à T-104 ([[Progression]]) : prix ci-dessus, chances de capture et bonus d'avance dans `Config/Animaux` (`CAPTURE_RETARD`, `BONUS_CHANCE_PAIRE`). Atterrir plus loin que ses chaussures rapporte moins que viser sa propre sous-zone : les chaussures sont une vraie porte, au même titre que la puissance.
