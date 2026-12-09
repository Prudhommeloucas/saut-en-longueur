# HUD

Les écrans du jeu. **Positions et formes** : inspirées des captures de `inspiration/`. **Couleurs, icônes, polices et illustrations** : les nôtres, faites par nous, à définir avec les maquettes [[Claude Design]] (T-501). On ne reprend aucune image des références ([[Images]]). Les noms des écrans dans Studio sont dans [[Contrats]].

## Disposition de l'écran de jeu

```
┌────────────────────────────────────────────────────────────────┐
│ (boutons de Roblox)                      [offre saut chanceux]  │ ← offre seulement sur l'aire de saut
│                                                                 │
│ ┌──────┐                                               ┌──────┐ │
│ │Index │                                               │Animaux│ │
│ └──────┘                 (jauge de saut,               └──────┘ │
│ ┌──────┐                  ou fenêtre ouverte)                   │
│ │Boutiq│                                                        │
│ └──────┘                                                        │
│                                                                 │
│ ▣ 854 [⚙]         puissance + réglage de la puissance           │
│ ▣ $1,2 M          argent      [1][2][3][4][5][6][7][8][9][0]    │ ← sac à dos
└────────────────────────────────────────────────────────────────┘
```

- **À gauche, au milieu** : deux grands boutons carrés, Index et Boutique (Robux).
- **À droite, au milieu** : un grand bouton carré, Animaux.
- **En bas à gauche**, empilés : puissance (avec un petit bouton carré rouge qui ouvre le réglage de la puissance), argent en dollars (D-34). Chaque ligne : une icône puis un gros nombre coloré. Pas de ligne des places de l'enclos (choix de KHALDI).
- **En bas au centre** : la barre du sac à dos, dix petites cases ([[Enclos]]).
- **En haut à droite** : l'offre de saut chanceux, seulement sur l'aire de saut ([[Saut]]).
- Le haut à gauche est laissé libre pour les boutons de Roblox.

## En place (2026-12-03, P1)

`HudPrincipal` et `BarreSacADos` sont construits par `assets/plans/hud_principal.luau` (MCP, mode Edit) ; contrôleur `HudPrincipal` : puissance du prochain saut (`PuissanceChoisie`, sinon `PuissanceMax`), argent = leaderstat `Argent`, HUD caché pendant le mode saut (depuis le 2026-12-05 : tous les écrans du joueur sauf ceux du saut, `HudSaut`, `CinemaSaut`, `FonduSaut`, `EcranRevelation`, et l'interface de Roblox, chat et liste des joueurs, cachés par le contrôleur `Saut` puis rendus tels quels). Icônes style emoji générées avec Higgsfield (GPT Image 2.6) et validées par KHALDI : livre violet à étoile (Index), boutique à auvent (Boutique), tête de renard (Animaux), bras contracté jaune (Puissance), curseurs (réglage), liasse de dollars (argent) ; [[Registre des images]]. Le bouton rouge ouvre le réglage de la puissance ; Index, Boutique et Animaux n'ouvrent encore rien et les cases du sac à dos sont vides (T-305). Depuis le 2026-12-05 (P1) : les cases sont remplies par le contrôleur `SacADos` (animaux du sac, du plus récent au plus ancien : vue du modèle, revenu en haut, mutation en bas ; aide « Clique dans ton enclos pour poser … » au-dessus de la barre pendant qu'un animal est pris, case cerclée de jaune). Retirés le même jour : écrans hérités (`EcranCompagnons`, `EcranOeuf`, `EcranEclosion`, `BoutonsProvisoires`), panneau provisoire de puissance, ligne des messages du serveur (`HudMessages`) ; les messages `Notif` du serveur ne s'affichent plus jusqu'à un nouvel écran.

## Animations (2026-12-03, P1)

Tout passe par `Interface` (client), donc vaut pour tous les écrans, y compris ceux clonés plus tard :

- **Boutons** (tout `GuiButton` du joueur) : au survol, le bouton grossit (× 1,08) avec un petit rebond et son enfant `Icone`, s'il en a un, grossit (× 1,22) et se dandine (± 10°) tant que la souris reste dessus ; à l'appui il s'écrase (× 0,88), au relâché il rebondit. Pas de survol au doigt. Un `UIScale` « Rebond » est ajouté au bouton, et son ancre est mise au centre (même position) pour qu'il grossisse depuis son centre, sauf dans une liste ou une grille. Un bouton qui a déjà un autre `UIScale` n'est pas animé.
- **Fenêtres** : elles s'ouvrent en pop (de 60 % à 100 %, rebond) et se referment en se rétrécissant (0,15 s) ; les fenêtres sont celles ouvertes par `Interface.ouvrir`.
- **HUD qui laisse la place** : quand une fenêtre s'ouvre, les boutons Index, Boutique, Animaux, les valeurs et la barre du sac glissent vers leur bord le plus proche et sortent de l'écran ; le bouton qui a ouvert la fenêtre reste (pour le réglage de la puissance : les valeurs). Ils reviennent en rebondissant à la fermeture. Un élément s'inscrit par `Interface.auBord` ; la source se passe en troisième argument de `Interface.ouvrir`.
- **Valeurs** : la puissance et l'argent font un rebond quand ils changent ; le curseur du réglage de la puissance rebondit quand on l'attrape (`Interface.rebond`).
- **Sons** : `ui_survol`, `ui_clic`, `ui_ouvrir`, `ui_fermer` ([[Sons et musique]], [[Registre des sons]]), joués par `Audio.ui`.

## Lumière et couleurs (2026-12-03, P1)

Pour sortir du gris monochrome, `Lumiere` (client, lancé par `Interface.demarrer`) ajoute à l'exécution des effets de lumière et des fondus de couleur très légers. Rien n'est construit dans `StarterGui` : les plans des écrans ne changent pas. Écrans concernés : `HudPrincipal`, `BarreSacADos`, `PanneauPuissance`, `EcranAnimaux`, `EcranIndex`, `EcranBoutique`, `EcranVente`, `EcranChaussures` (liste `ECRANS` du module ; un nouvel écran s'y ajoute).

- **Accent** : chaque écran prend la couleur de son bandeau (rouge pour le réglage de la puissance, bleu doux pour le HUD) ; les boutons Index, Boutique et Animaux prennent celle de la fenêtre qu'ils ouvrent.
- **Fenêtre** (`Cadre` dans `Groupe`, ou `Fenetre` avec un `Bandeau`) : voile de l'accent en haut et de sa teinte voisine en bas, fond qui fraîchit vers le bas, liseré de lumière à l'intérieur du contour. Le halo coloré autour des fenêtres a été retiré le 2026-12-04 (KHALDI).
- **Rayon de lumière** (2026-12-04) : deux bandes blanches nettes, une large et une fine, inclinées de 20°, qui traversent l'objet de gauche à droite ; rognées par un `CanvasGroup` aux coins arrondis de l'objet, cachées entre deux passages.
- **Bandeau** : reflet en haut, rayon qui le traverse toutes les 4 à 5 s, titre légèrement teinté.
- **Fonds sombres** (cartes, pastilles, cases, boutons du HUD) : voile à peine teinté de l'accent, reflet discret.
- **HUD** : seul le bouton Boutique a un rayon, toutes les 5 à 6 s ; aucun rayon au survol dans le HUD (choix de KHALDI).
- **Fonds colorés** (boutons d'action, lots, étiquettes) : reflet brillant en haut, rayon au survol (hors HUD). Les fonds blancs ou crème ne changent pas.
- **Projecteur de la Boutique** (2026-12-04) : image `projecteur` (dix faisceaux fins au centre qui s'élargissent en s'effaçant, [[Registre des images]]) sur un cœur lumineux, qui tourne (un tour en 18 s), toujours blanc, derrière l'icône de chaque lot et le rond de chaque passe.
- Les calques ajoutés s'appellent `Reflet`, `Teinte`, `Balayage` (`Rayon`, `Couche`), `Bord`, `Projecteur` (`Faisceau`). Ils prennent le ZIndex de leur objet et son contenu passe au-dessus, **avec tous ses descendants** : un enfant dont le ZIndex est plus bas que celui de son parent est dessiné sous le fond du parent.
- À savoir : un `UIGradient` en bande étroite, ou sur un petit cadre, s'efface presque entièrement à l'affichage (le rayon est donc fait de bandes pleines) ; `ClipsDescendants` ne suit ni les coins arrondis ni les objets tournés (d'où le `CanvasGroup`) ; un parent tourné ne fait pas tourner ses enfants (chaque bande et chaque faisceau tourne lui-même).

## Formes

- **Grands boutons de menu** : carrés aux coins arrondis, fond sombre, contour épais, grande icône au centre, libellé en lettres épaisses à contour sombre qui déborde sur le bas du bouton.
- **Valeurs en bas à gauche** : sans cadre, icône à gauche, nombre en lettres épaisses à contour, chaque valeur dans sa couleur.
- **Cases du sac à dos** : petits carrés arrondis, revenu par seconde en haut, image de l'animal au centre, numéro de la case en bas à gauche, mutation en petit en bas.
- **Fenêtres** : panneau centré au fond sombre, coins arrondis, bandeau de titre coloré en haut avec le titre en grosses lettres blanches à gauche, et un bouton de fermeture carré rouge avec une croix à droite. La couleur du bandeau dépend de la fenêtre (vente, index, boutique…).
- **Contenu des fenêtres** : cartes aux coins arrondis ; titres de section dans une pastille au centre d'une ligne (« En vedette », « Lots », « Passes ») ; étiquettes en coin (« Nouveau ! », « Limité », « Bonne affaire »).
- **Boutons d'action** : gros, arrondis, couleur selon l'action. Vert pour acheter, porter ou tout vendre ; rouge pour vendre un animal ; une autre couleur pour les achats en Robux, avec l'icône Robux et le prix.

## Écrans

| Écran | S'ouvre par | Contenu |
| --- | --- | --- |
| Jauge de saut | L'aire de saut | Jauge verticale au centre, curseur qui monte et descend, bonus à côté (« +14 »), « Toucher pour sauter ! » en dessous ; compteur de distance pendant le vol |
| Réglage de la puissance | Bouton à côté de la puissance | **En place** (2026-12-03, P1) : panneau au-dessus des valeurs en bas à gauche, cadre du HUD ; « Puissance de saut », « 40 / 59 » en rouge, barre reprise de la jauge du saut (pilule au dégradé rouge → vert, contour et traits noirs, curseur blanc), bouton vert « MAX », croix rouge, « Atterrissage : zone 1-2 ». La valeur part au serveur au lâcher ; le HUD affiche ensuite la puissance choisie. Se ferme à la croix, au bouton rouge ou en entrant en mode saut. Il recouvre le bouton Boutique pendant qu'il est ouvert |
| Squat | Le poste de squat | En bas au centre : bouton « Arrêter », barre « Niveau 12 — 1,3 K / 2 K » (**en place**, 2026-12-04, P1, d'après la capture `172813` : `HudSquat`, construit par `assets/plans/hud_squat.luau`, pilule sombre à contour noir et liseré du HUD, remplissage bleu à reflet, « Niveau N » à gauche, sueur / sueur du niveau à droite ; elle glisse du bas à la place du sac à dos pendant les squats, bouton rose « ARRÊTER » au-dessus, qui fait descendre de la machine ; fin de niveau : la barre finit de se remplir, s'illumine et rebondit, « Niveau N ! » doré et « +1 Puissance » s'envolent au-dessus du bouton, puis le remplissage repart de zéro ; contrôleur `HudSquat`) ; « +X 💧 » (sueur) qui flotte au-dessus du joueur ; la pastille de bonus apparaît au-dessus de la barre ([[Entraînement]]) |
| Révélation | L'atterrissage | **En place** (T-404, 2026-12-05, P2 ; la carte n'est plus montrée depuis la cinématique vue par l'animal, P1), d'après la planche [Révélation de la capture](https://claude.ai/artifact/BeUC7WBCLch8YDRkmdMUiD) : `EcranRevelation`, construit par `assets/plans/ecran_revelation.luau` ; carte en bas au centre (pastille de rareté, nom, mutation et taille avec leur multiplicateur, revenu en vert, « Nouveau ! » penché), grand titre de la mutation, bannière d'annonce, bords assombris, bouton « Passer » à droite de la carte pour un animal déjà dans l'index. Contrôleur `Revelation` |
| Animaux | Bouton Animaux | **En place** (2026-12-03, P1), d'après la capture `173926` : panneau ancré à droite, bandeau magenta « Animaux » avec compteur de l'enclos (icône renard, `AnimauxEnclos`/`PlacesEnclos`) et croix ; liste à défiler « Dans ton enclos n/places » puis « Sac à dos n », cartes triées par revenu (vignette de la couleur de rareté, **vide** tant que les modèles ne sont pas finis ; mutation, nom, revenu `$…/s`, bouton bleu « RETIRER »/« POSER », rouge « VENDRE ») ; gros bouton orange « POSER LES MEILLEURS ». Se ferme à la croix, au bouton Animaux ou en mode saut. **Branché** (2026-12-05, P1) : liste du serveur (`AnimauxEtat`, via `SacADos`), vue du modèle dans la vignette, « POSER »/« RETIRER » actifs (`RangerAnimal`). **Vente** (2026-12-09, P1) : « VENDRE » actif (« SÛR ? » au premier clic si l'animal est dans l'enclos, secret ou muté), cadenas rond en haut à gauche de la vignette (or et fermé : gardé, bouton « GARDÉ » gris ; gris et ouvert sinon). Reste : poser les meilleurs |
| Vente | Stand de vente | **En place** (2026-12-03, P1), d'après la capture `172837` : s'ouvre en marchant sur l'anneau du stand de vente (`StandVente`), se ferme en le quittant, à la croix (sans se rouvrir tant qu'on reste sur l'anneau) ou en mode saut. Fenêtre centrée, bandeau rouge « Vendre des animaux » ; encadré « VALEUR DU SAC À DOS » (icône liasse, total en vert) et bouton vert « Vendre tout (n) » ; liste à défiler « Sac à dos n » : vignette à la couleur de rareté (**vide**), mutation en couleur, nom, taille, revenu `$…/s`, prix en vert (`Animaux.VENTE` × revenu) et bouton rouge « VENDRE ». **Branché** (2026-12-09, P1) : liste du sac à dos venue du serveur, vue du modèle, « VENDRE » et cadenas comme l'écran Animaux, « Vendre tout (n) » (sans les animaux gardés, toujours « SÛR ? » au premier clic) ; valeur sans les animaux gardés. Vente faite : son de caisse et « +$… » qui monte depuis l'argent ([[Enclos]]) |
| Chaussures | Stand de chaussures (marcher sur l'anneau) | Rangée de cartes qui défile : nom, rareté, modèle, sous-zone visée, bouton « Acheter » ou « Porter » ([[Chaussures]]). **Version provisoire en place** (T-306, 2026-12-02) : construite par le contrôleur `Chaussures`, bandeau bleu « CHAUSSURES » avec les pièces, croix rouge, cartes blanches cernées de la couleur de la rareté, modèle qui tourne, bouton vert (prix), bleu « PORTER », gris « PORTÉE » ou « VERROUILLÉ » (modèle en silhouette). Se ferme en quittant l'anneau |
| Index | Bouton Index | **En place** (2026-12-03, P1), d'après la capture `172935` : fenêtre centrée, bandeau violet « Index » et croix ; onglets Zones (globe) et Limités (étoile au sablier, page vide pour l'instant) ; liste à défiler d'une ligne par zone (case du biome à sa couleur avec nom et pourcentage, **image vide** ; grille des huit animaux à la couleur de leur rareté, « ??? » tant qu'ils ne sont pas trouvés, vue **vide** ; barre « 0/8 » et coffre) ; à droite, détail de la case choisie (contour blanc) et récompense de sa zone (coffre, « Traînée … », bonus) avec le bouton gris « VERROUILLÉ » (vert « RÉCUPÉRER » une fois la page complète) ; en bas « Débloqué : n/80 ». Zones, espèces et raretés dans `Config/Index` (zones 5 à 10 : noms des biomes de la map, espèces de la liste de T-102 à revoir avec D-29). Le secret n'y est pas encore. **Pas encore de données** : `EcranIndex.majTrouves` attend la capture (T-304), le bouton de récompense n'envoie rien ([[Animaux]]) |
| Boutique | Bouton Boutique | **En place** (2026-12-03, P1), d'après les captures `173010` à `173147` : fenêtre centrée, bandeau orange « Boutique », bouton bleu « CADEAU ! » (icône cadeau) et croix ; liste à défiler de sections (titre en pastille entre deux traits) : Lots d'argent (4, cartes vertes), Lots de puissance (3, oranges), Sauts chanceux (4, violettes), chacune avec une composition **graduée** selon la quantité (2026-12-04, KHALDI ; disposition de la capture `173103`, avec nos icônes : un tas de petites icônes en fond, en dôme éclairé par le haut, qui grossit de 12 à 56 icônes, et de deux à cinq grandes icônes au premier plan ; chaque composition est mise à l'échelle pour prendre la même place dans la carte (cadre de 94 × 66) ; une section de trois lots commence au deuxième niveau ; `NIVEAUX_TAS` dans le contrôleur), **valeur du lot pour ce joueur** (2026-12-04, à la place de la durée : « +$470 », « +296 Puissance », « +10 sauts », recalculée à chaque ouverture, voir `Config/Boutique`), prix vert en Robux et étiquette « Populaire » ou « Meilleur prix » ; Passes (6 cartes larges, couleur propre, icône dans un rond, description, prix). Contenu, prix et couleurs des cartes dans `Config/Boutique` (prix de [[Monétisation]] ; couleurs saturées le 2026-12-04 ; vert des cartes d'argent `00E339` → `00A52E`, boutons d'achat `35FC00` → `00B826` dans le plan ; reflet blanc réduit à 0,1 dans la boutique, `REFLETS_ECRANS` de `Lumiere`). Tant que l'enclos ne pose pas `RevenuParSeconde`, ni le squat `NiveauSquat` et `NiveauCage`, la valeur compte 0 revenu, le niveau 1 et la cage 1 : les lots d'argent valent alors le minimum (prix de la prochaine paire de chaussures par quart d'heure). **Pas encore d'achat** : les boutons et « CADEAU ! » n'envoient rien, à brancher avec T-701 et T-702 (prix lus sur Roblox). Pas encore les œufs payants (En vedette, Limité) ni la chance du serveur, pas conçus |
| Hors ligne | Le retour en jeu | Temps d'absence et pièces gagnées |

## Règles

- Tout se joue avec un pouce sur téléphone ; vérifier sur trois tailles d'écran avec l'émulateur de Studio.
- Les écrans sont construits dans Studio (`StarterGui`, un ScreenGui par écran) ; le code s'y branche par leurs noms ([[Architecture du code]]).
