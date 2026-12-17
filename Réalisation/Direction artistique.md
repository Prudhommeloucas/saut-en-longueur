# Direction artistique

Le style commun à la map, aux animaux et aux objets. Le style des écrans sera défini plus tard ([[HUD]]). Voir [[Effets visuels]] et [[Sons et musique]].

## Style

- **Des cubes très simples** pour la map, les animaux, les chaussures et les charges. Pas de mesh complexe : des Parts de Studio, assemblées et regroupées en modèles.
- **Texture de studs** sur les surfaces, à la manière des briques Roblox classiques.
- Couleurs unies et franches. Un biome se reconnaît à ses couleurs dominantes.
- Lisible de loin et sur petit écran : chaque animal se reconnaît à sa silhouette et à ses couleurs.
- Joyeux et sans violence : on attrape les animaux, on ne les chasse pas.

## Ce qui fait la qualité du jeu

La simplicité des formes laisse toute la place à deux choses, qui reçoivent l'essentiel du temps de finition :

1. **Les effets visuels des animaux** : rareté, mutation, taille, capture ([[Effets visuels]]).
2. **Les sons**, surtout ceux de la capture et de la révélation ([[Sons et musique]]).

## Fabrication

- Map et animaux construits dans Studio par le MCP Roblox Studio, d'après un plan ou une planche [[Claude Design]].
- Un animal = un Model de quelques Parts, avec une `PrimaryPart` au centre du corps, rangé dans `ReplicatedStorage.Assets.Animaux` ([[Contrats]]).
- **Arêtes arrondies en escalier** (D-44, demande de KHALDI, 2026-12-09) : dans les plans `assets/plans/animaux_zN.luau`, tout bloc d'au moins 6 px de planche d'épaisseur devient trois blocs croisés (arêtes coupées de r = 22 % de sa plus petite dimension) et un quatrième en retrait de r / 2. Le bloc d'origine garde son nom (`Corps` reste la `PrimaryPart`), les autres prennent `_X`, `_Z`, `_R`. Le Neon et les détails fins restent des cubes. But : une grande taille (Colossal, Titan) ne montre plus un gros pavé plat.
- **Studs sur toutes les faces des animaux** (demande de KHALDI, 2026-12-11, T-410, plans `assets/plans/animaux/`) : surfaces `Studs` en haut et sur les côtés, `Inlet` en dessous. Avec des studs, la moindre face superposée clignote ; `A.construire` (`00_outils.luau`) les sépare donc tout seul :
  - les blocs d'arrondi `_X` et `_Z` sont plus courts de 2 écarts (écart = 0,006 × hauteur de l'animal, 0,025 au moins : un écart fixe de 0,06 gonflait les yeux et les pieds d'un lapin de 2,5 studs) ;
  - puis, pour chaque paire de blocs dont les faces se superposent, le plus petit bloc (avec ses blocs d'arrondi) essaie de grandir, se décaler ou rétrécir par petits pas, et garde l'essai qui ne crée de conflit avec aucun autre bloc. Dix essais par bloc au plus, pour que rien ne gonfle à vue ;
  - le bilan `(faces N)` compte seulement les faces superposées **visibles** (un point juste devant la face qui n'est dans aucun autre bloc). Celles enfouies dans le corps ne clignotent pas : on les laisse. Les rares cas que la séparation ne règle pas se corrigent dans le plan de l'animal (zone 1 : cuisse du Cochon 1,35, touffe du Mouton remontée). Le bilan a un seuil de 0,02 stud : une paire posée pile dessus peut basculer d'un côté ou de l'autre selon l'orientation du modèle (Âne, `Ventre_X` aminci de 0,02 à la main dans `Assets.Animaux`).
  - Zone 1 posée dans `Assets.Animaux` le 2026-12-12, validée par KHALDI (Cheval en version « badass », les 8 autres d'après l'essai). Anciens modèles gardés dans `ServerStorage.AnimauxAvantT410`.
- **Cous penchés** (D-44) : les animaux à long cou (chevaux, cerfs, girafe, zèbre, lama, échassiers, cygne…) ont un cou en pente fait de blocs inclinés (`incline` dans les plans), de l'épaule au dessous de la tête, plus épais à la base ; crinière, taches et rayures sont couchées sur le cou. Plus de colonne ni d'escalier de cubes.
- **Taille et matière des animaux** (D-60, 2026-12-17 ; sans Neon : D-49) : hauteur de base par rang 3 · 4 · 5,5 · 7,5 · 10 · 13 · 17 · 22 studs, 30 pour le secret ; zones reprises 6, 7, 11, 12, 14, 17, 18 et 20 (D-62) : 2 · 3 · 4,5 · 6,5 · 9,5 · 13,5 · 19 · 26 studs, 36 pour le secret (`A.hauteur` dans `assets/plans/animaux/00_outils.luau`) ; aucune pièce en Neon (les anciennes pièces « Neon » restent des cubes, en Plastic).
- **Détails lisses** (D-51, demande de KHALDI, 2026-12-12) : les détails des animaux n'ont pas de studs, pour rester lisibles (rayures du tigre, yeux, taches, griffes, dents…). Le corps, même fin (pattes, oreilles, cornes, queue, bec), et les objets gardent leurs studs. Décidé animal par animal : mots communs `A.DETAILS` (Oeil, Raie, Tache, Griffe…) et exceptions `A.DETAILS_CAS` dans `00_outils.luau`, appliqués par `A.lisser` (appelée par `A.construire`). Une pièce et ses blocs d'arrondi (`_X`, `_Z`, `_R`) changent ensemble. Pour une nouvelle zone, ajouter ses exceptions à `A.DETAILS_CAS`.
- **Rien autour des animaux** (D-52, 2026-12-12) : aucun objet posé au sol à côté d'un animal (il est animé dans l'enclos) ; seul ce qu'il porte ou tient contre lui reste.
- **Plumes aux ailes** (D-53, 2026-12-12) : une aile d'oiseau porte des rangées de plumes qui se chevauchent, sans studs. Aide `plumesAile` dans `assets/plans/animaux/zone_11.luau`.
- Les versions mutées et les tailles ne sont pas des modèles à part : le code applique la matière, les effets et l'échelle sur le modèle de base.
- Blender n'est pas nécessaire pour ce style. Il reste disponible pour les rendus d'icônes si besoin ([[Images]]).

## Palette du spawn et de la plaine

**Vive et claquante** (choix de KHALDI, 2026-12-02) : proche du relevé des captures du spawn de `inspiration/`, à peine adoucie (un quart vers un essai pastel jugé trop terne). Appliquée à la map (`assets/plans/map.luau`, `BIOMES[1]` et `PAL`). Les studs sont visibles sur les deux tons du damier et sur l'herbe en relief (texture `studs`).

| Élément | Ton A | Ton B (damier) | Relevé sur les captures |
| --- | --- | --- | --- |
| Sol en herbe (damier accentué) | `#1FD40C` | `#86FF3C` | `#2EF109` / `#5FFE0B` |
| Sol des enclos (plus affiché depuis le 2026-12-02 : on voit le sol du spawn) | `#74DC12` | `#C6FF3E` | `#7EEF0A` / `#ADFF0B` |
| Murs en terre | `#A16848` | `#7E5543` | `#865439` / `#644234` |
| Herbe des sommets (comme le sol) | `#1FD40C` | `#86FF3C` | `#7CFA17` / `#A1FF18` |
| Clôtures en bois | `#C59C59` | — | `#BE9249` |
| Comptoirs (planches / dessus) et poteaux des stands | `#E3BD64` et `#D2A75E` / `#B5804A` ; `#A27543` | — | `#CD9D4C` / `#956A3A` |
| Store bleu (chaussures) | `#3AA9EE` | blanc `#FAFCFD` | `#56CDF3` |
| Store rouge (vente) | `#F0233A` | blanc `#FAFCFD` | `#F8425C` |
| Portique de squat / socle | `#DA3FE5` / `#E79AE4` | — | `#D620E3` / `#E38BDF` |
| Pastille jaune (agrandir) | `#FBE627` | — | `#FBE306` |
| Aire de saut | `#F59F36` | `#FECF39` | `#F49420` / `#FEC91E` |

Les murs sont un peu plus chauds que le calcul : Studio rend les bruns plus sombres et plus rouges.

Damier et studs en texture : la texture `Damier` (second ton) garde une transparence de 0,02, invisible, et les `Studs` sont au `ZIndex` 2. Une texture tout à fait opaque est dessinée à part, par-dessus les studs quel que soit leur `ZIndex` : les cases claires perdaient leurs plots (constaté et corrigé le 2026-12-02).

Ciel (H-011 à H-015, 2026-12-17, P3) : **notre style de ciel est l'image de coucher de soleil faite par Mathieu** (`assets/images/ciel/fond_mathieu.webp`) : gros soleil blanc et doré, grand éventail de rayons, bleu en haut avec quelques nuages, mer de nuages orangée en bas. `projeter_fond.py` la pose face au couloir (soleil à 10° de haut, 15° à gauche vu du spawn) et prolonge ses couleurs floues tout autour. Réglages de `Lighting` dans `assets/plans/ciel.luau` ; la lumière vient du soleil de l'image (matin, ClockTime 6,68). Le premier ciel dessiné par script (`generer_ciel.py`, H-011 à H-014) ne sert plus.

Relevés non appliqués : clôture bleue d'un enclos `#10C2FB` / `#A4EFFE`, sable du couloir `#D5AE61` (la bande reste blanc sablé, D-23).

## Décor des biomes

- Chaque biome a 3 arbres et 5 éléments de décor, construits par `assets/plans/decor/` (outils communs dans `00_outils.luau`, un fichier par biome). Chaque modèle se tire au sort à partir d'une graine : tailles, couleurs, nombre de branches, fleurs ou fruits changent d'un exemplaire à l'autre.
- **Studs sur toutes les faces** : surfaces `Studs` en haut et sur les côtés, `Inlet` en dessous, comme les briques classiques. C'est la surface de la Part, pas une texture : rien de plus à charger, et le rendu est le même que la texture `studs` des sols.
- Détails en cubes : bosses et dessus plus clair sur les feuillages, racines et marques d'écorce sur les troncs, touffes d'herbe et cailloux au pied, neige qui coule, fissures de lave en Neon (qui brille sans lumière dynamique), un peu de fumée sur le volcan.
- Zone 11, Nuages (T-611, P2, 2026-12-05) : `11_nuages.luau`, arbres `ArbreCotonneux`, `Montgolfiere`, `IleFlottante` ; décors `ArcEnCiel`, `NuagePouf` et `Plume` (petits), `ColonneCeleste`, `CascadeNuage` (mur). Paillettes dorées en Neon.
- Zone 12, Bonbons (T-612, P2, 2026-12-05) : `12_bonbons.luau`, arbres `SucetteGeante`, `ArbreBarbeAPapa`, `CornetGlace` ; décors `Beignet`, `SucreDOrge`, `BonbonEmballe` et `Guimauves` (petits), `CascadeChocolat` (mur).
- Zone 13, Cristaux (T-613, P2, 2026-12-05) : `13_cristaux.luau`, arbres `GrandCristal`, `ArbreCristal`, `Obelisque` ; décors `Geode`, `GrappeAmethyste` et `PrismeLumineux` (petits), `StalagmitesQuartz`, `CristauxMur` (mur). Cristaux en Glass un peu transparent, cœur en Neon.
- Zone 14, Orage (T-614, P2, 2026-12-05) : `14_orage.luau`, arbres `ArbreFoudroye`, `NuageOrage`, `Paratonnerre` ; décors `Eclair`, `Flaque` et `RocherMouille` (petits), `Girouette`, `RuissellementMur` (mur). Éclairs en Neon jaune à cœur blanc.
- Zone 15, Forêt enchantée (T-615, P2, 2026-12-05) : `15_foret_enchantee.luau`, arbres `ArbreMonde`, `ChampignonGeant`, `SauleLumineux` ; décors `CercleChampignons`, `Lucioles` et `FleursLumineuses` (petits), `RacineGeante`, `LianesLumineuses` (mur). Lumières en Neon rose, cyan, violet et vert luciole.
- Zone 16, Royaume des géants (T-616, P2, 2026-12-05) : `16_royaume_geants.luau`, arbres `TourChateau`, `CheneRoyal`, `EpeeGeante` ; décors `BotteGeante`, `Tonneau` et `BouclierBlason` (petits), `CasqueGeant`, `BanniereMur` (mur).
- Zone 17, Enfers de lave (T-617, P2, 2026-12-05) : `17_enfers_lave.luau`, arbres `ColonneLave`, `ArbreDeFeu`, `CraneDragon` ; décors `CotesDragon`, `CristauxFeu` et `BassinLave` (petits), `Brasero`, `CascadeLave` (mur). Lave et flammes en Neon ; plus sombre et plus fantastique que le volcan de la zone 4.
- Zone 18, Lune (T-618, P2, 2026-12-05) : `18_lune.luau`, arbres `Fusee`, `Antenne`, `DomeLunaire` ; décors `Cratere`, `Drapeau` et `RocherLunaire` (petits), `Rover`, `PanneauxMur` (mur). Drapeaux aux couleurs du jeu, pas d un pays.
- Zone 19, Planètes (T-619, P2, 2026-12-05) : `19_planetes.luau`, arbres `PlaneteAnneaux`, `SystemeOrbital`, `ArbreAlien` ; décors `Asteroide`, `Comete`, `PetitePlanete` et `GaletsMars` (petits), `PlanetesMur` (mur). Boules en tranches carrées tournées, en bandes de couleurs.
- Zone 20, Galaxie (T-620, P2, 2026-12-05) : `20_galaxie.luau`, arbres `ArbreEtoiles`, `Nebuleuse`, `GalaxieSpirale` ; décors `TrouNoir`, `EtoileFilante`, `AmasEtoiles` et `CristalCosmique` (petits), `ConstellationMur` (mur).
- `99_placement.luau` ne refait que les zones et les dossiers de `ServerStorage.Decor` des biomes chargés : pour une seule zone, lancer `00_outils`, son fichier de biome, puis `99_placement`.
- Pour les revoir tous côte à côte : `98_vitrine.luau` construit `Workspace.VitrineDecor` loin de la map ; la supprimer après usage.

## Cabanes des stands

- D'après les captures `inspiration/Capture d'écran 2026-12-02 182037.png` (chaussures) et `182107.png` (vente). Construites par `assets/plans/cabanes.luau` dans l'`Emprise` que `map.luau` pose pour chaque stand ; relancer le script remplace les cabanes sans toucher au reste de la map.
- Même charpente : quatre poteaux carrés, un comptoir bas sur chacun des quatre côtés (quatre rangs de planches claires, montants et dessus bruns qui débordent), toit en appentis (plus haut au fond) fait de 5 rayures qui vont de l'avant au fond, studs sur toutes les faces. Devant le comptoir, un anneau de 14 tirets en Neon de couleur pure, autour d'un disque de la même couleur en Neon peu opaque (opacité 0,22, `ZoneInteraction`).
- Version 2 (demande de KHALDI) : traits affinés et cabanes réduites d'un quart (`ECHELLE` = 0,75 sur toutes les cotes). Mesures réelles : poteaux de 1,1 (chaussures) et 1,35 (vente), toit de 1,05 d'épaisseur, comptoirs de 2,7 de haut et 0,6 d'épaisseur.
- Version 3 (demande de KHALDI) : largeur réduite d'un tiers, comptoirs bas sur les quatre côtés au lieu des murs pleins, « VENDRE » flottant au-dessus du stand de vente.
- **Chaussures** (9 de large × 9,75 de profondeur, dessous du toit de 7,5 à 9) : store bleu ; le comptoir du fond sert d'étagère, avec trois paires de chaussures en cubes (rouge, verte, jaune) ; anneau cyan fluo `#00F0FF`, agrandi (échelle 1,1388, 7,7 de diamètre) et collé à la cabane (centre à 1 stud devant, il passe sous le comptoir), d'après la retouche de KHALDI sur l'enclos 3.
- **Vente** (11 × 11,25, dessous du toit de 8,25 à 10,1) : store rouge, vendeur sur une estrade au milieu : un vrai personnage Roblox R6 en skin de noob classique (tête et bras `Bright yellow`, torse `Bright blue`, jambes `Br. yellowish green`, visage souriant par défaut), à la taille d'un joueur, figé, sans nom ni barre de vie ; anneau rouge fluo `#FF1030`. Au-dessus du toit, « VENDRE » en FredokaOne blanc cerné de rouge foncé `#7A0A14` : BillboardGui de 9 × 2,25 studs sur une Part invisible `Enseigne`, visible jusqu'à 250 studs.
- Dimensions (avant échelle), couleurs et options (étagère, vendeur, enseigne) en tête du script. 70 Parts par stand de chaussures, 61 pour la vente.

## Chaussures

- Paires 1 à 5 (2026-12-02, P1) : `assets/plans/chaussures.luau`, studs sur toutes les faces. Couleurs et cotes en tête de chaque paire dans le script.
- Version 2 (même jour, demande de KHALDI : plus représentatives et détaillées), 24 à 36 Parts par chaussure. Bouts arrondis ou pointus par paliers de blocs, semelles en couches, coutures en fines lamelles de couleur claire. **Chaussons** lapin (yeux, nez, joues, oreilles dressées, col de fourrure, queue pompon) ; **Baskets** montantes blanches (dessous gris, liseré rouge, œillets et lacets, languette et col rouges, tirant, éclair sur chaque flanc) ; **Crampons** vert fluo (sept crampons sous la semelle, col chaussette noir à liseré orange, flash noir, ballon) ; **Sandales** (liège, brides cousues, bride de cheville à boucles dorées, fleur jaune) ; **Bottes de cowboy** (bout pointu à pointe d'argent, talon, tige festonnée à revers, tirants, étoile, éperon à molette). Rien ne dépasse 1,24 au-dessus du dessous du pied.
- Paires 6 à 15 (même jour, `assets/plans/chaussures_6_15.luau`), même style, 22 à 44 Parts. **Lave et flammes en Neon** (Semelles de basalte, Bottes magma) : elles brillent, sans studs. Ce qui dépasse sous le pied (lame des patins, crampons, cadre des raquettes) s'enfonce dans le sol quand le joueur est debout : seul le reste se voit en jeu. Les paires 13 à 15 ont été refaites pour la forêt le 2026-12-10 (`chaussures_zone5.luau`, 28 à 50 Parts).
- Paires 16 à 30 (2026-12-07, P2, `assets/plans/chaussures_16_30.luau`), même style, 25 à 51 Parts, thèmes des biomes réalistes des zones 6 à 10 (savane, jungle, marais, canyon, montagne). Les tiges hautes ont une **ouverture** sombre (`#2a2420`, fine plaque au ras du bord) : sans elle, vu d'en haut, le bord se lit comme un couvercle fermé. Cristaux des Bottes de glacier en Neon cyan. Pour une planche sans Studio : exporter les pièces (`chaussures_16_30.pieces.txt`) puis `planche_chaussures.ps1`, qui dessine chaque paire en vue isométrique.
- Paires 31 à 60 (2026-12-07, P2, `assets/plans/chaussures_31_60.luau`), même style, 17 à 35 Parts, thèmes des biomes féeriques des zones 11 à 20 (nuages, bonbons, cristaux, orage, forêt enchantée, royaume des géants, enfers de lave, lune, planètes, galaxie). Plus de Neon qu'avant (éclairs, lave, lucioles, rayons, étoiles) : la lueur suit la montée en gamme. Deux exceptions à l'emprise du pied, voulues : l'anneau des Baskets à anneaux (2 studs de large) et l'anneau flottant des Bottes antigravité, sous la semelle. `planche_chaussures.ps1` prend maintenant `-Titre` et `-SousTitre` et couvre les zones 6 à 20.
- **Portées par le personnage** : un modèle = une chaussure, clonée sur chaque pied (`LeftFoot` et `RightFoot` en R15, `Left Leg` et `Right Leg` en R6). PrimaryPart `Poignee` (invisible) au centre du dessous du pied, pointe vers −Z : le code fait `PivotTo(pied.CFrame * CFrame.new(0, -pied.Size.Y / 2, 0))` et soude, comme le code hérité (`Personnage.luau`).
- Le pied (1 × 1 au sol en R6, plus petit en R15 : 0,6 × 0,86 sur l'avatar testé) est enfermé dans des blocs pleins de 1,3 de large, de la pointe (z = −1) au talon (z = 0,62) : un peu grosses pour se lire de loin. Les semelles descendent de 0,05 à 0,2 sous le pied (dans le sol à l'arrêt, visibles en saut).
- Décorations symétriques (les deux pieds portent le même modèle). Sandales : semelle à la longueur du pied, pied visible. Bottes de cowboy : tige jusqu'à 1,2 au-dessus du dessous du pied, pas plus : sur un R15, le genou est vers 1 et la chaussure, soudée au pied, ne plie pas avec la jambe (essai en jeu du 2026-12-02 : une tige à 1,8 montait à la taille et la cuisse l'aurait traversée).
- Pour les revoir : le script construit `Workspace.VitrineChaussures` (chaque paire × 4 de trois quarts sur un socle, portée par un mannequin R15 et un R6) ; la supprimer après usage.

## Clôtures des enclos

- Un seul modèle, simple comme la clôture de bois des captures : poteaux carrés de 1 × 4,4 tous les 8 studs au plus, deux lisses de 0,8 × 0,4, sans barreaux. Construit par `assets/plans/clotures.luau`.
- Cinq styles, de plus en plus rares : **Bois** (rien de plus), **Fer** (gris, chapeau sombre), **Or** (doré, chapeau clair, paillettes), **Diamant** (poteaux blanc nacré, lisses en cristal bleu, diamant lumineux sur chaque poteau), **Rubis** (poteaux grenat, lisses en cristal rouge, chapeau d'or et rubis lumineux). Couleurs en tête du script.
- Dix-neuf styles de plus (T-409, P2, 2026-12-15), un par niveau d'enclos de 8 à 26, sur le même modèle : **Émeraude**, **Saphir**, **Améthyste** (cristal vert, bleu, violet, chapeau d'or ou d'argent, gemme), **Obsidienne** (noir, filet violet lumineux), **Platine** (blanc argent, gemme en étoile), **Lave** (basalte, lisses orange et filet jaune, paillettes), **Arc-en-ciel** (lisses en six bandes de couleurs), **Cosmique** (violet, filet rose), **Galaxie** (bandes violet et bleu, filet blanc, étoile), **Glace**, **Corail** (rose corail, perle), **Ambre**, **Topaze**, **Perle** (nacre, perle), **Onyx** (noir et or), **Néon** (sombre, filets turquoise et rose), **Aurore** (bandes vert, bleu, violet, rose), **Stellaire** (bleu nuit, filet et étoile dorés, beaucoup de paillettes), **Infini** (bandes pastel en cristal, filet blanc, étoile blanche). Les plus riches ont des paillettes le long des lisses. Une clôture Infini autour d'un enclos de 60 × 52 fait environ 600 Parts.
- Le cristal (lisses et gemmes) est en Plastic un peu transparent, pas en Glass : le Glass n'affiche pas les studs. Les gemmes brillent par un cœur en Neon, sans PointLight. Un enclos de 60 × 52 fait environ 100 Parts en bois, 200 en diamant ou rubis.
- Pour les revoir côte à côte : le script construit `Workspace.VitrineClotures` loin de la map ; la supprimer après usage.
- En jeu, le style suit le niveau de l'enclos (Bois I à III, puis Fer, Or, Diamant, Rubis, puis Émeraude à Infini, [[Enclos]]).
- **Panneau d'amélioration** : petit panneau en bois aux couleurs de la clôture Bois (poteaux `#B88A4A`, planche `#C59C59`), studs sur toutes les faces, deux poteaux, une planche de 6,4 × 3,4 et un rebord. Dessus : « animaux > places » en FredokaOne blanc cerné de brun ; dessous : bouton vert `#3DD63D` à coins ronds, bord vert foncé `#17721A`, prix en blanc (gris `#9AA0A6` « MAX » au niveau maximal). La police n'a pas les flèches comme « ▸ » : écrire « > ».
- **Panneau au-dessus de l'enclos** : haut dans le ciel (18 studs au-dessus du repère `Panneau`), 12 studs de large. Avatar dans un rond jaune pâle cerné de noir, pseudo en blanc cerné de noir, revenu en jaune `#FFE14D`.

## Machines à squat

- Échantillon de cinq cages (2026-12-04, demande de KHALDI), construit par `assets/plans/machines_squat.luau` dans `ServerStorage.MachinesSquat` ([[Contrats]]). Pour les revoir côte à côte : `Workspace.VitrineSquat` (un mannequin R15 sous chaque barre), loin de la map ; la supprimer après usage.
- Même charpente : deux montants (quatre pour les cages complètes), crochets en J à 4,4 au-dessus du socle, barre à 4,7 (hauteur des épaules d'un R15), traverse en haut. Blocs à studs sur toutes les faces ; barre, disques et planètes en cylindres et boules lisses.
- **Simple** (17 Parts) : cage de bois `#B88A4A` à deux montants sur un tapis gris, barre d'acier, un disque noir de chaque côté. Aucune fantaisie.
- **Diamant** (48 Parts) : cage complète blanc nacré `#E8F3F8`, sécurités, liseré et plaque en cristal bleu `#7DE6FF` (Plastic à 0,25 de transparence, comme les clôtures), diamant à cœur de Neon sur chaque montant, disques bleu `#2F8BFF`, blanc et cristal, disques de rechange au dos, paillettes.
- **Galaxie** (55 Parts) : socle à trois marches violet nuit bordé de Neon magenta `#FF3DF2`, montants à bandes de Neon cyan `#33E6FF` et magenta, étoiles d'or `#FFD84A` au sommet, planète à anneau et sa lune au-dessus de la cage, disques en planètes à anneau, cristaux qui flottent, cercle de lumière sous le joueur, poussière d'étoiles.
- **Forêt** (100 Parts, organique) : deux troncs noueux (blocs empilés un peu décalés et tournés, de plus en plus fins) à racines qui plongent dans la terre, arche de branches en courbe, feuillage en touffes de cubes au dessus plus clair et fleuri, lianes au-dessus de la tête du joueur, champignons rouges à points blancs, lucioles. Barre de bois clair, disques en rondins (cernes concentriques).
- **Récif** (118 Parts, organique) : sable, rochers bleu-gris, deux troncs de corail rose à branches en bois de cerf et pointes claires, arche de corail orange, coraux en tubes jaunes, gorgone violette en éventail, algues qui ondulent, étoiles de mer, coquillages, bulles immobiles et bulles qui montent. Barre en os, disques en coquillages roses à bord et perle.
- Les cinq ont été contrôlées avec `verif_faces.luau` : aucune face visible superposée (il reste des dessous posés sur le socle, invisibles).
- Pour l'aspect organique, le script a trois outils : `tronc` (montant noueux), `courbe` + `ligne` (arche en segments le long d'une courbe de Bézier) et `segment` (bloc tendu entre deux points : racines, branches). Tirages au sort à graine fixe : le modèle est le même à chaque lancement.
- **Série 2** (2026-12-09, demande de KHALDI) : dix cages de plus, construites par `assets/plans/machines_squat_2.luau` (mêmes outils, plus `rack` pour une cage à deux ou quatre montants, `hexa` pour un prisme hexagonal, `gemme`, `eclat`, `arc`). On les voit dans `Workspace.VitrineSquat2`, à supprimer après usage. Neuf couvrent les matières de cage qui n'avaient pas encore de modèle, la dixième est hors tableau :
  - **Fer** (64 Parts) : cage industrielle acier `#5B6470`, rivets, croix de renfort, bande de danger jaune et noire, gyrophare orange.
  - **Or** (65) : deux colonnes dorées `#FFC93C` (base, bagues, chapiteau, rubis au sommet), tapis de velours `#B3123A` bordé d'or, couronne, piles de pièces et lingots.
  - **Rubis** (54) : cage d'argent `#D9DDE3`, rubis taillés `#D41A3C` à cœur de Neon au sommet, rainures rouges, grappes de rubis aux quatre coins.
  - **Émeraude** (54) : piliers de temple en pierre `#5F6B64`, chapiteaux d'or, émeraudes `#16B86A` qui sortent des piliers et du sol, arche de pierre, grand joyau, mousse.
  - **Saphir** (58) : cage d'argent à flèches gothiques bleues `#1E4FD8`, arc brisé, estrade ronde sous le joueur, saphirs qui flottent.
  - **Obsidienne** (55) : blocs de verre noir `#1B1622`, éclats tranchants, couronne de pics, fissures et braises violettes `#9B4DFF`.
  - **Lave** (65) : colonnes de basalte hexagonales `#3B3330` à veines de lave, rivières de lave `#FF6A00` le long du socle, gouttes sous la dalle, braises.
  - **Arc-en-ciel** (109) : montants à sept bandes de couleur, arc-en-ciel de sept arcs posé sur des nuages, nuages au sol.
  - **Cosmique** (69) : plateau rond bordé de turquoise `#3EF2D0`, montants en cubes qui flottent (joints de lumière), comètes, constellation en arche, soleil.
  - **Bonbon** (93) : sucres d'orge à crosse, tablette de chocolat, sucettes, bonbons gélifiés, disques en beignets.
- **Série 3** (2026-12-11, demande de KHALDI, D-48 : une machine tous les trois niveaux, vingt en tout ; Forêt, Récif et Bonbon entrent dans le tableau) : cinq cages de plus, construites par `assets/plans/machines_squat_3.luau` (mêmes outils, plus `engrenage`, `zigzag` pour un éclair, `anneau` pour un cercle de segments), (vitrine `Workspace.VitrineSquat3`, supprimée comme les autres à la fin de la tâche ; relancer un script la reconstruit) :
  - **Glace** (65 Parts) : montants de glace `#9ED8F5` translucides, neige sur les traverses, stalactites, cristaux aux coins, patinoire sous le joueur, bonhomme de neige, flocons.
  - **Mécanique** (102) : cuivre `#B8733A` et laiton `#D4A94A`, bagues et rivets, deux engrenages de chaque côté, manomètre sur la traverse, cheminée qui fume.
  - **Sakura** (61) : torii à piliers ronds rouges `#D3382C` et linteau noir aux bouts relevés, plancher de bois, lanternes de pierre allumées, cerisier en fleurs `#FFB7D0`, pétales qui tombent.
  - **Foudre** (63) : cage ardoise `#3B3F5C`, nuage d'orage au-dessus, éclairs en Neon jaune `#FFE14A` sur les montants et jusqu'au sol, orbes électriques cyan, pluie.
  - **Néon** (91) : cage noire à tubes de Neon rose `#FF3DCB` et cyan `#2EF2FF`, grille lumineuse au sol, anneaux holographiques et cube violet au-dessus, cubes qui flottent.
- **Charges** (2026-12-11, `assets/plans/charges_squat.luau`, `ReplicatedStorage.Assets.Charges`) : disques gris foncé `#3A3D42` tous pareils (3 studs, bord plus foncé, moyeu d'acier), 2, 4 puis 6 de chaque côté selon le niveau dans la machine, sur une rallonge de barre avec un collier jaune ; la barre plie un peu à partir de 4 disques. Après les piles colorées démesurées, KHALDI a voulu moins de disques, tous pareils.
- **Pivot et socle** (correctif du 2026-12-11) : la PrimaryPart `Socle` doit être un bloc droit, avec `PivotOffset` réglé pour un pivot au sol (`WorldPivot` est ignoré quand il y a une PrimaryPart). Le plateau rond de Cosmique, un cylindre couché, la faisait poser couchée en jeu et empêchait d'y monter : il s'appelle maintenant `Plateau`, et un bloc invisible `Socle` de même empreinte sert de repère.
- Les vingt ont été contrôlées avec `verif_faces.luau` : aucune face visible superposée. Des blocs en alternance (zigzag, anneau) doivent différer d'au moins 0,03 en épaisseur : à 0,86 × 0,14 ils restaient dans le même plan. Dans une crosse ou une ligne courbe, deux segments qui ne se suivent pas peuvent se recouvrir dans un coude : leur donner des épaisseurs qui diffèrent d'au moins 0,1.
- **Contour noir** : un Highlight `Contour` par machine, sans remplissage (`FillTransparency` 1), noir opaque, `DepthMode` Occluded (caché derrière les murs). Son trait fait 1 à 2 pixels quelle que soit la distance : à 0,35 de transparence il ne se voyait presque plus, il reste discret à 0. Le même procédé peut servir pour d'autres modèles, dans la limite de 31 Highlight affichés à la fois.

## À définir

- Palette des biomes 2 à 10 ([[Map]]) : les couleurs du décor en donnent une première version, dans les fichiers de `assets/plans/decor/`.
- Couleurs des raretés : proposition Commun gris, Peu commun vert, Rare bleu, Épique violet, Légendaire or, Mythique rose, Secret noir et blanc animé.
- Style des écrans, plus tard.

## Limites techniques à tenir

- **Pas de faces superposées** : deux faces tournées du même côté, dans le même plan, qui se recouvrent, clignotent en jeu (bug de texture, *z-fighting*), surtout avec les studs. Quand deux pièces se touchent ou s'emboîtent, leur donner des largeurs ou des hauteurs qui diffèrent d'au moins 0,05 stud (traverse plus courte et plus fine que les montants, plaques de sable d'épaisseurs différentes, cylindres concentriques d'épaisseurs différentes). Le script `assets/plans/verif_faces.luau` les cherche dans un dossier de modèles (signalé par KHALDI le 2026-12-04 sur les machines à squat).

- Parts par animal : 40 à 110 depuis l'arrondi (D-44, 11 649 Parts pour les 180 animaux, contre 5 667 avant). Il peut y avoir une quarantaine d'animaux par enclos et cinq enclos : à surveiller en partie de test (images par seconde sur mobile).
- Pas plus de quelques sources de lumière dynamiques visibles à la fois.
