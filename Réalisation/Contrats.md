# Contrats

Les noms, tags et attributs qui relient la map, les écrans et le code. Le code ne connaît ni le nom ni la position des objets de la map : il lit les objets marqués. Voir [[Architecture du code]] et [[Map]].

Ajouter un nom est libre : l'écrire ici pendant la tâche qui en a besoin. Renommer ou supprimer un nom déjà utilisé oblige à mettre à jour, dans la même tâche, le code, les objets de Studio et cette note. Tout est **prévu** pour l'instant : rien n'est encore construit ni lu par le code.

## Organisation de la place

```
Workspace
  Map
    Spawn            sol, murs, Decor (déco de la plaine, H-022), DecorVivant (fontaine, papillons…, H-053)
    Enclos           Enclos1 à Enclos5, chacun avec son PosteSquat
    Stands           StandVente (les StandChaussures sont dans chaque enclos)
    Couloir
      Zone1          SousZone1, SousZone2, SousZone3, Sol, Murs, Decor (décor du biome), DecorMurs (faces des murs, H-050),
                     Surprises (détail à repérer en vol, H-054), DecorCiel (ciel et bords du couloir, H-059)
      Zone2 …
  Classements        ClassementRecord, ClassementRevenu, ClassementTemps, ClassementRobux : panneaux des classements au
                     spawn, contre le mur est (assets/plans/classements.luau)
ReplicatedStorage
  Shared             code (Rojo)
  Assets
    Animaux          un Model par espèce, nommé par son identifiant
    Chaussures       un Model par paire, nommé par son identifiant (Chaussons, Baskets…) : UNE chaussure,
                     clonée sur chaque pied ; PrimaryPart `Poignee`, attributs `Numero` et `Nom`
    Charges          Charge1, Charge2, Charge3 : charges de la barre de squat (2, 4, 6 disques de chaque côté),
                     PrimaryPart `Centre` sur l'axe de la barre, axe le long de X (assets/plans/charges_squat.luau)
    Effets           particules et effets prêts à cloner
    Animations       objets Animation nommés comme au Registre des animations (le code charge les identifiants de Config/Saut)
ServerStorage
  Decor              modèles de référence du décor, un dossier par biome
  Clotures           styles de clôture d'enclos, un dossier par style
  MachinesSquat      cages à squat (Simple, Fer, Or, Foret, Recif, Glace, Diamant, Mecanique, Rubis, Sakura, Emeraude, Bonbon, Saphir, Obsidienne, Lave, Foudre, Neon, ArcEnCiel, Cosmique, Galaxie)
StarterGui           un ScreenGui par écran
SoundService
  Musique, Ambiance, Effets, Interface   (SoundGroup)
LocalizationService
  Textes             table de localisation (LocalizationTable), envoyée par Rojo depuis assets/traduction/textes.csv ([[Traduction]])
```

Le groupe `Ambiance` est créé chez le joueur par le contrôleur `Ambiance` s'il manque. Le groupe `Musique` est créé de même par le contrôleur `Musique`, qui y range la boucle `MusiqueSpawn` ; la révélation le baisse pour les grands animaux. Le contrôleur y range une boucle par couche de biome (`Ambiance<Biome><n>`). Le biome joué est celui de la `SousZone` sous le joueur, vue de dessus (attribut `Biome` du dossier `ZoneN`).

## Décor des biomes (`Decor`)

Construit par les scripts de `assets/plans/decor/` (2026-12-02). Purement visuel : aucun code ne le lit pour l'instant.

- Un dossier `Decor` dans chaque `Map.Couloir.ZoneN`, remplacé à chaque lancement de `99_placement.luau`. Il contient des Models nommés par leur type (`Cactus`, `Igloo`, `Cascade`…).
- Attribut `Emplacement` sur chaque Model : `Sol` (sur le sol du couloir, le long des murs), `Corniche`, `Sommet` ou `Mur` (accroché à la face côté couloir).
- Le biome d'une zone se lit sur l'attribut `Biome` du dossier `ZoneN` (`Plaine`, `Desert`, `Banquise`, `Volcan`, `Foret`, `Savane`, `Jungle`, `Marais`, `Canyon`, `Montagne` ; zones 11 à 20, D-39 : `Nuages`, `Bonbons`, `Cristaux`, `Orage`, `ForetEnchantee`, `RoyaumeGeants`, `EnfersLave`, `Lune`, `Planetes`, `Galaxie`) ; le spawn a son propre `Map.Spawn.Decor` (H-022, plan `assets/plans/deco_spawn.luau`, modèles de `ServerStorage.Decor.Plaine`, sans collision ni requête, aucun code ne le lit).
- `ServerStorage.Decor.<Biome>` : une variante de chaque modèle, avec l'attribut `Type` (`Arbre`, `Decor`, `Petit`, `Mur`).
- Toutes les Parts sont ancrées, sans collision ni requête (`CanCollide`, `CanTouch`, `CanQuery` à faux). Le pivot de chaque modèle est au sol, au centre du pied.
- Un dossier `DecorMurs` dans chaque `Map.Couloir.ZoneN` (H-050, plan `assets/plans/decor/97_murs.luau`, remplacé à chaque lancement) : décor des faces des murs, Models `Cascade`, `Liane`, `Grotte`, `Incrustation` et `Oiseaux`. Ce qui bouge porte le tag `DecorAnime` : filets d'eau (`Navette`, `AxeRotation` = (0, -1, 0)), yeux des grottes, flammes et lumières (`Pulsation`), lucioles (`Flottement`), vol d'oiseaux (`Rotation`, pivot au centre du cercle). Aucun code ne lit ce dossier.
- `Map.Spawn.DecorVivant` (H-053, plan `assets/plans/decor/98_spawn_vivant.luau`) : Models `Fontaine` (avec la Part invisible `Collision`, seule pièce solide), `Lanterne`, `Herbe`, `Papillon`, `Nuage`. `Map.Couloir.ZoneN.Surprises` (H-054, plan `99_surprises.luau`) : un Model `Surprise` par zone. Remplacés à chaque lancement de leur plan, lus par aucun code.
- Un dossier `DecorCiel` dans chaque `Map.Couloir.ZoneN` (H-059, plan `assets/plans/decor/96_ciel.luau`, remplacé à chaque lancement) : Models `Nuage` ou `Asteroide`, `ArcEnCiel`, `Montgolfiere`, `Dirigeable`, `CascadeCiel`, `Pont`, `Mat` et `Fanion`, `Moulin` ou `Eolienne` et `Pales`, `Planete` et `Anneau`. Aucun code ne lit ce dossier ; ce qui bouge porte le tag `DecorAnime`.
- Attribut `Distance` (nombre, studs, facultatif, tous les types de `DecorAnime`, H-059) : portée d'animation propre à l'objet, à la place de `Config/Decor.DISTANCE` (300). Pour le grand décor vu de loin : planètes 2 500, nuages, ballons, bannières et moulins 700.
- `Sol`, `Murs` et `Decor` de chaque `Map.Couloir.ZoneN` sont des **Models** (plus des Folders) en `LevelOfDetail = SLIM` depuis H-059 (2026-12-29, plan `assets/plans/decor/95_lointain.luau`), pour voir le couloir de loin. Les lire par leur nom, jamais par `IsA("Folder")`. Rien d'animé, de non ancré ni d'ajouté en jeu dedans. Les `Pont` et `ArcEnCiel` de `DecorCiel` sont en SLIM, les `Planete` et `Anneau` en `ModelStreamingMode = Persistent`.
- Types de `DecorAnime` ajoutés par H-053 (valeurs par défaut dans `Config/Decor`) : `Saut` (bond de `Hauteur` studs, avance de `Amplitude` vers l'avant), `Decollage` (monte de `Hauteur`, puis revient), `Clignement` (une Part s'aplatit et se rouvre), `Papillon` (Model `Corps`, `AileG`, `AileD`). `Periode` : secondes entre deux départs ; `Duree` : secondes du mouvement ; `Phase` (0 à 1, facultatif, tous les types) : même valeur pour bouger ensemble. Un Model animé est en `ModelStreamingMode` `Atomic`.
- Météo (H-052) : deux Parts locales invisibles `MeteoDessus` et `MeteoDessous` dans `Workspace`, créées par le contrôleur `Meteo` chez chaque joueur ; elles suivent la caméra et portent les ParticleEmitter du biome (nommés `<Biome><n>`). Rien côté serveur.

## Clôtures des enclos (`Clotures`)

Construites par `assets/plans/clotures.luau` (2026-12-02). Lues en jeu par le module serveur `Clotures` (T-305), qui pose la clôture de chaque enclos selon son niveau.

- `ServerStorage.Clotures.<Style>` : `Bois`, `Fer`, `Or`, `Diamant`, `Rubis`, puis (T-409, 2026-12-15) `Emeraude`, `Saphir`, `Amethyste`, `Obsidienne`, `Platine`, `Lave`, `ArcEnCiel`, `Cosmique`, `Galaxie`, `Glace`, `Corail`, `Ambre`, `Topaze`, `Perle`, `Onyx`, `Neon`, `Aurore`, `Stellaire`, `Infini`, avec l'attribut `Niveau` (1 à 24). Le nom du style est le champ `style` de `Config/Enclos.NIVEAUX`. Chaque dossier contient un Model `Poteau` (pivot au sol, au centre) et un Model `Travee` (8 studs, pivot au sol au centre du poteau de départ, le long de +X, sans poteaux).
- Une clôture posée en jeu est un Model `Cloture`, enfant du Model de l'enclos, avec les attributs `Style` et `Niveau` (niveau du style, 1 à 24). Poteaux et lisses bloquent le joueur ; chapeaux, gemmes et filets lumineux non. Une travée plus courte que 8 est resserrée : toutes ses Parts `Lisse` raccourcissent (bandes de couleurs et filets compris, d'où leur nom), les autres glissent le long de X.

## Machines à squat (`MachinesSquat`)

Construites par `assets/plans/machines_squat.luau` (2026-12-04, échantillon de cinq, début de T-409). Le contrôleur `PoseSquat` les lit (sans les modifier) : toute Model dont un enfant est un Model `Barre` avec une PrimaryPart, et dont la PrimaryPart est le socle, est une machine à squat ; garder `Barre`, sa PrimaryPart (`Axe`), la PrimaryPart du socle et le pivot tourné vers −Z.

- `ServerStorage.MachinesSquat.<Nom>` : `Simple`, `Diamant`, `Galaxie`, `Foret`, `Recif` (série 1), `Fer`, `Or`, `Rubis`, `Emeraude`, `Saphir`, `Obsidienne`, `Lave`, `ArcEnCiel`, `Cosmique`, `Bonbon` (série 2, `assets/plans/machines_squat_2.luau`), `Glace`, `Mecanique`, `Sakura`, `Foudre`, `Neon` (série 3, `assets/plans/machines_squat_3.luau`, 2026-12-11), avec l'attribut `Style` (la matière de cage de [[Entraînement]], écrite comme dans `Squat.CAGES` : `Bois`, `Fer`, `Or`, `Forêt`, `Récif`, `Glace`, `Diamant`, `Mécanique`, `Rubis`, `Sakura`, `Émeraude`, `Bonbon`, `Saphir`, `Obsidienne`, `Lave`, `Foudre`, `Néon`, `Arc-en-ciel`, `Cosmique`, `Galaxie`) et `Niveau` (premier niveau de cage de cette matière : 1, 4, 7… 58, trois niveaux par machine, D-48). `Squat.MACHINES` donne le modèle de chaque matière. PrimaryPart `Socle` ; pivot au sol, au centre, là où se tient le joueur, tourné vers −Z.
- Un Model `Barre` dans chaque machine (PrimaryPart `Axe`, axe le long de X, à 4,7 au-dessus du dessus du socle) : barre et disques, pour que le code la pose sur les épaules du joueur pendant les squats (T-302). En jeu, le service `PostesSquat` n'y garde que `Axe`, `Manchon` et `Collier` et y ajoute la charge du niveau (copie d'`Assets.Charges.<Squat.charge(NiveauCage)>`, pivot sur l'`Axe`).
- Un Highlight `Contour` dans chaque machine : le fin contour noir. Roblox n'affiche que 31 Highlight à la fois : cinq postes de squat en prennent cinq.

- `ServerStorage.AncienJeu` : l'ancien jeu rangé (T-007), à ne pas réutiliser sans le dire : `Mondes`, `Equipement` ([[Ancien jeu]]).
- Effet à la course des chaussures : posé par le client sur la PrimaryPart de chaque copie de paire d'`ObjetsSaut` (Attachments `EffetCourse`, `EffetCourseG`, `EffetCourseD`, Trail `EffetCourse`) ([[Effets visuels]]). Rien côté serveur.

## Enclos en jeu (T-305)

- Le service `Enclos` retrouve chaque enclos par le tag `Enclos`. **L'entrée est du côté +X local de la Part `Sol`**, et le `Sol` de la map donne la taille maximale (60 × 52).
- Au démarrage, il supprime les Parts `Cloture` de la map (simple repère dans Studio), raccourcit le `Sol` selon le niveau (le fond recule, l'entrée reste) et pose le Model `Cloture`. La Part `Panneau` suit le centre de l'enclos.
- `PanneauAgrandir` est un Model (poteaux, `Planche`, `Rebord`) posé par `assets/plans/map.luau`. Le contrôleur client `Enclos` construit dans le PlayerGui un SurfaceGui `PanneauEnclosN` posé sur la `Planche` (face tournée vers l'entrée), pour que son bouton se clique ; le bouton envoie l'événement `AmeliorerEnclos`.
- Le BillboardGui `Proprietaire` (avatar, pseudo, revenu) est posé par le serveur sur la Part `Panneau`, `Config.Enclos.PANNEAU_HAUTEUR` studs plus haut.
- Attributs posés par le code sur le Model de l'enclos : `Proprietaire` (UserId, absent si libre) et `Niveau` (1 à 7, [[Enclos]]).
- Dossier `Animaux` posé par le code dans le Model de l'enclos : les animaux du propriétaire qui sont dans l'enclos, habillés (`HabillageAnimal`), pivot sur le dessus du `Sol`, chacun avec un BillboardGui `Revenu` (2026-12-05) et l'attribut `Numero` (sa position dans la liste `animaux` du profil, pour retrouver un animal vendu). Événements : `AnimauxEtat` (liste au joueur), `RangerAnimal` (poser, retirer), `TenirAnimal` (animal du sac à dos tenu en main, 2026-12-12), `VendreAnimal`, `VendreTout`, `GarderAnimal`, `VenteFaite`, `AnimalVendu` (vente, 2026-12-09). `RangerAnimal`, `VendreAnimal` et `GarderAnimal` envoient la place `n` **avec** l'espèce, la mutation et la taille : si l'animal `n` n'est plus celui-là (liste du client en retard), le serveur ne fait rien et renvoie `AnimauxEtat` (2026-12-10). Le serveur ne déplace jamais un animal posé : le contrôleur `PromenadeAnimaux` le fait se promener chez chaque joueur (Parts déplacées côté client, T-408) ; le pivot vu par le serveur reste la place sauvegardée. L'animal qu'on vient de poser porte l'attribut `Arrivee` (heure du serveur, `workspace:GetServerTimeNow()`) : les joueurs qui le voient dans les 3 s le font tomber du ciel (T-408, 2026-12-10). Animal tenu : Model `AnimalEnMain` dans le personnage, posé par le serveur (`TenirAnimal`), soudé à `RightHand` ; cercle de pose : `CylinderHandleAdornment` local `CerclePose` dans `Workspace.Terrain` (contrôleur `SacADos`, 2026-12-12). Effet de vente : Model local `AnimalVendu` dans `Workspace`, créé et retiré par le contrôleur `EffetsVente` ; Frame `VenteTampon` posée un instant dans `EcranAnimaux` ou `EcranVente`.

## Modèles d'animaux (`Assets.Animaux`)

Construits à T-401 (zone 1), puis par zone ; zones 1 à 20 dans le jeu depuis le 2026-12-09 (180 modèles, 9 par zone). Un Model par espèce, nommé par son identifiant (sans accent ni espace : `Poussin`, `Ane`, `LapinCornu`…).

- `PrimaryPart` = la Part `Corps`. Le **pivot du modèle est au sol**, sous le centre du corps : `modele:PivotTo(cf)` pose l'animal sur ses pattes. L'animal **regarde vers -Z** (le `LookVector` du pivot).
- Attributs du Model : `Espece` (identifiant), `Zone` (nombre), `Rang` (1 à 8, 0 pour le secret), `Rarete` (`Commun`, `PeuCommun`, `Rare`, `Epique`, `Legendaire`, `Mythique`, `Secret`).
- Toutes les Parts sont ancrées et sans collision ; le code qui les fait bouger les désancre ou les soude ([[Animaux]], T-408).
- Blocs d'arrondi (D-44) : une Part épaisse est doublée de Parts nommées comme elle avec `_X`, `_Z` ou `_R` à la fin (même centre). Le code qui pose quelque chose sur « chaque Part » les saute (`HabillageAnimal`) ; `animaux_articuler.luau` les rattache au membre de la Part d'origine (règle du nom qui prolonge).
- Taille de base : environ 4 à 6 studs de haut. Les tailles (Grand à Titan) se font par `Model:ScaleTo`.

## Effets de rareté (`Assets.Effets.Raretes`)

Construits à T-402. Un dossier par rareté, nommé comme l'attribut `Rarete` (`PeuCommun`, `Rare`, `Epique`, `Legendaire`, `Mythique`, `Secret` ; rien pour `Commun`). Pour habiller un animal : cloner **chaque enfant** du dossier dans sa Part `Corps`, puis placer l'Attachment `SolLueur` au sol : `SolLueur.Position = corps.PivotOffset.Position`. Le reste garde sa place (`Aura` au centre du corps, `Paillettes` et `Etoiles` sur sa surface, `TraineeHaut` et `TraineeBas` pour la traînée du Mythique). `Model:ScaleTo` agrandit aussi les effets.

## Effets des mutations et des tailles (`Assets.Effets.Mutations`, `Assets.Effets.Tailles`)

Mutations : `assets/plans/vfx_mutations.luau` (H-043, 2026-12-26). Tailles : `assets/plans/effets_tailles.luau` (T-403). Les noms des effets commencent par `Mut` ou `Taille` pour ne pas se mélanger à ceux de la rareté : un animal peut porter les trois.

- **Mutation** : un dossier par mutation, nommé comme l'attribut `Mutation` (`Dore`, `Cristal`, `Emeraude`, `Flamme`, `Foudre`, `Diamant`, `Galaxie`).
  1. Couleurs, attributs `Color3` du dossier : `Bas`, `Corps`, `Haut` (dégradé du bas vers le haut, sur la couleur qui couvre le plus de surface et ses nuances), `Crin` (parties sombres : crinière, rayures, sabots), `Accent` (le reste) ; `Couleur` sert aux écrans et à la révélation. Yeux et reflets (`Oeil…`, `Reflet…`) jamais repeints ; la matière et les studs ne changent pas.
  2. Effets : les émetteurs du dossier se clonent dans `Corps`. Ils sont réglés pour un animal de `Config/Effets.MUTATION_HAUTEUR` studs de haut (14) : le modèle est mis à cette hauteur le temps de les poser, puis `ScaleTo` les agrandit avec lui.
  3. `MutRuban` (Beam, Doré et Galaxie) : modèle du ruban qui tourne autour de l'animal. Le code en fait quatre copies entre les Attachments `MutPoint1` à `MutPoint4` ; attributs `Cote`, `Longueur`, `Hauteur`, `Pente`.
- **Taille** : l'échelle suit le tableau de [[Animaux]] (`Model:ScaleTo`). Les dossiers `Geant`, `Colossal`, `Titan` (rien pour `Normale`, `Grand`, `Enorme`) : cloner chaque enfant dans `Corps`, placer `TailleSol` avant `ScaleTo` : `TailleSol.Position = corps.PivotOffset.Position + Vector3.new(0, 0.2, 0)`. `TailleSol.Ombre` tourne en permanence ; `Poussiere` et `Onde` ont `Rate = 0` et un attribut `Nombre` : le code fait `:Emit(Nombre)` quand l'animal retombe d'un bond (T-408).
- Ordre : rareté, mutation, taille, puis `ScaleTo` en dernier. Le module `Util/HabillageAnimal` (T-404) fait tout cela : `HabillageAnimal.creer(espece, mutation, taille)` rend le clone habillé, à l'échelle de sa zone × sa taille.

## Tags de la map

| Tag | Sur quoi | Attributs | État |
| --- | --- | --- | --- |
| `AireSaut` | Part au sol de l'aire de saut, à l'entrée du couloir ; y entrer lance le mode saut, son bord +X est la ligne de départ, le couloir part vers +X | — | lu par le code (T-303) |
| `SousZone` | Part au sol de la sous-zone, toute sa surface ; son dessus est le sol d'atterrissage | `Zone` (nombre), `SousZone` (1 à 3) | lu par le code (T-303) |
| `Enclos` | Model d'un enclos | `Numero` (1 à 5) ; une Part `Sol` où les animaux se promènent (invisible et sans collision : seul repère de taille et de position), une Part `Panneau` (avatar, nom, revenu), un Model `PanneauAgrandir` devant l'enclos ; posés par le code : `Proprietaire`, `Niveau` | lu par le code (T-305) |
| `PosteSquat` | Model du poste de squat d'un enclos | `Enclos` (1 à 5) ; une Part `Emprise` (PrimaryPart, carré invisible au sol, LookVector = là où regarde le joueur : vers le couloir) et une Part `PanneauCharge` au-dessus ; au lancement, le service `PostesSquat` y pose un Model `Machine` (copie d'une machine de `MachinesSquat`, attribut `Machine` = son nom), au centre de l'emprise et tournée comme elle, et un Model `Anneau` (Parts `Tiret` : cercle de tirets blancs au sol autour de la machine, rendu visible côté client pour le seul propriétaire par `PoseSquat`) ; seul le joueur dont l'attribut `Enclos` est celui du poste peut s'y entraîner | lu par le code |
| `StandChaussures` | Model du stand de chaussures d'un enclos (un par enclos, rangé dans le Model de l'enclos) ; rendu visible côté client pour le seul propriétaire (les autres sont rangés dans `ReplicatedStorage.StandsChaussuresCaches` chez chaque joueur) | `Enclos` (1 à 5) ; une Part `Emprise` (PrimaryPart, carré invisible au sol, LookVector = avant du stand) et un Model `Cabane` (dont `Comptoir`, et `Anneau.ZoneInteraction` : disque au sol devant le comptoir, là où le joueur se place ; y marcher ouvre `EcranChaussures`) | lu par le code (T-306) |
| `StandVente` | Model du stand de vente | mêmes `Emprise` et `Cabane` (avec `Anneau.ZoneInteraction`) que `StandChaussures`, plus `Cabane.Enseigne` (Part invisible portant le BillboardGui « VENDRE ») et `Cabane.Vendeur` (rig R6 ancré, avec Humanoid, sans script) | prévu |
| `RetourSpawn` | Part invisible et sans collision où le joueur réapparaît après un saut, tourné vers +X | — | lu par le code (T-303) |
| `LigneDepart` | Model dans `Map.Spawn` : bande de lumière blanche (`Voile`, SurfaceGui en dégradé, SurfaceLight vers le spawn) juste devant l'aire de saut, sur sa seule largeur (80 × 6 studs, collée au sol, pile sur son bord côté spawn) ; sans collision ni requête | — | plan `assets/plans/ligne_depart.luau` (H-004 à H-010, 2026-12-17, P3) |
| `BarriereCouloir` | Deux Parts invisibles avec collision dans `Map.Spawn.Murs`, au bord +X du sol du spawn de chaque côté de l'aire de saut (z 1066 à 1110 et 1190 à 1234) : on ne descend pas dans le couloir à pied | — | Studio (2026-12-10, P2) |
| `Classement` | Model d'un panneau de classement (`Workspace.Classements`, T-504, H-026), contre un mur est du spawn, tourné vers -X | `Type` = `Record`, `Revenu`, `Temps` (temps de jeu) ou `Robux` (Robux dépensés) ; une Part `Ecran` (PrimaryPart) dont le SurfaceGui `Tableau` a dix Frames `Ligne1` … `Ligne10` (TextLabel `Rang`, ImageLabel `Avatar`, TextLabels `Nom` et `Valeur`) et un TextLabel `Vide` ; le service `Classements` remplit les lignes | lu par le code (T-504) |

Tags encore lus par le code hérité, jusqu'à sa réécriture en phase 3 : `Stand` (stands de l'ancienne boutique), `Incubateur` (œufs), `DecorAnime` (gardé, lu par le contrôleur `DecorAnime` : décor des murs du couloir, H-050, spawn, H-053, surprises, H-054). Les tags `Anneau` et `Magasin` ne sont plus lus depuis T-300.

## Écrans

`HudPrincipal` (en place, construit par `assets/plans/hud_principal.luau` : groupes `Gauche` avec les boutons `Index` et `Boutique`, `Droite` avec `Animaux`, `Valeurs` avec les lignes `Puissance` et `Argent`, chacune une `Icone` et une `Valeur`, et le bouton `Regler` ; un UIScale `Echelle` par groupe ; contrôleur `HudPrincipal`), `BarreSacADos` (en place, cases `Case1` à `Case10` avec leur `Touche` ; le contrôleur `SacADos` y ajoute `Vue`, `Revenu`, `Mutation`, et `Aide` dans `Barre`), `HudSaut` (jauge en place, provisoire, construite par le contrôleur `JaugeSaut` ; compteur et offre de saut chanceux à venir), `PanneauPuissance` (en place, construit par `assets/plans/panneau_puissance.luau` : `Groupe` avec l'UIScale `Echelle`, `Cadre` avec `Titre`, `Valeur`, `Barre` et son `Curseur`, boutons `Max` et `Fermer`, `Arrivee` ; contrôleur du même nom, ouvert par `Regler`), `FonduSaut` (écran noir du retour, contrôleur `Saut`), `CinemaSaut` (construit par le module du même nom : `BandeHaut`, `BandeBas`, `Flash`, `Lignes`, `Textes` avec `Compteur`, `SousTitre` et `Banniere`), `PastilleSquat` (en place, construit par le contrôleur du même nom : `Pastille` (support déplacé à chaque apparition, UIScale `Echelle`, `Bouton` avec `Pop`, `Texte`, `Anneau`), `Groupe` avec `Echelle` et le badge `Boost` (`Texte`, `Serie`, `Temps.Reste`)), `HudSquat` (en place, construit par `assets/plans/hud_squat.luau` : `Groupe` avec `Echelle`, `Barre` avec `Lisere`, `Piste.Remplissage` (Size.X = part de la barre, `Brillance`), `Niveau` et `Sueur`, bouton `Arreter` (`Texte`) ; contrôleur du même nom), `EcranRevelation` (en place, construit par `assets/plans/ecran_revelation.luau` : `Assombri` (CanvasGroup, bords `Haut`, `Bas`, `Gauche`, `Droite` ; le contrôleur les reteinte de la couleur de la rareté pour la vignette de l'approche), `Titre` (avec `Trait` et l'UIScale `Echelle`), `Annonce.Texte`, `Groupe` avec `Echelle`, `Carte` (UIScale `Pop`, `Contenu` avec `Rarete.Texte`, `Nom`, `Badges` (`Mutation.Texte`, `Taille.Texte`), `Revenu` ; `Nouveau.Texte`) et bouton `Passer` ; contrôleur `Revelation`), `EcranAnimaux` (en place, construit par `assets/plans/ecran_animaux.luau` : `Groupe` avec `Echelle`, `Cadre` avec `Bandeau` (`Titre`, `Compteur.Valeur`, `Fermer`), `Liste` (ScrollingFrame : `TitreEnclos`, `TitreSac`, `Vide`, cartes clonées), `ModeleCarte` caché (`Vignette.Vue`, `Vignette.Cadenas` avec `Anse` et `Corps`, `Mutation`, `Nom`, `Revenu`, boutons `Ranger` et `Vendre`), bouton `PoserMeilleurs` ; contrôleur du même nom, ouvert par `Animaux`), `EcranVente` (en place, construit par `assets/plans/ecran_vente.luau` : `Groupe` avec `Echelle`, `Cadre` avec `Bandeau` (`Titre`, `Fermer`), `Valeur` (`Titre`, `Icone`, `Montant`, bouton `VendreTout`), `Liste` (ScrollingFrame : `TitreEnclos` (2026-12-09), `TitreSac`, `Vide`, cartes clonées), `ModeleCarte` caché (`Vignette.Vue`, `Vignette.Cadenas` avec `Anse` et `Corps` (ajouté par `assets/plans/cadenas_cartes.luau`, comme pour `EcranAnimaux`), `Mutation`, `Nom`, `Taille`, `Revenu`, `Prix`, bouton `Vendre`) ; contrôleur du même nom, ouvert sur l'anneau de `StandVente`), `EcranChaussures` (en place, construit par le contrôleur `Chaussures` avec `Style.fenetre`, H-029 : bandeau avec `Pieces` et la croix, `Liste` (ScrollingFrame horizontale : étiquettes `Monde1`… et cartes nommées par l'identifiant de la paire : `Fond`, `Modele`, `Nom`, `Rarete`, `Bonus`, `Bouton`)), `EcranIndex` (en place, construit par `assets/plans/ecran_index.luau` : `Groupe` avec `Echelle`, `Cadre` avec `Bandeau` (`Titre`, `Fermer`), onglets `OngletZones` et `OngletLimites`, `PageZones.Liste` (ScrollingFrame, lignes `Zone1`… clonées), `PageLimites`, `Debloque.Texte`, `Detail` (`Vignette.Vue`, `Nom`, `Rarete`), `Recompense` (`Icone`, `Nom`, `Bonus`), bouton `Recuperer`, `ModeleZone` caché (`Biome` avec `Nom`, `Image`, `Pourcent` ; `Grille` avec `Case1` à `Case8`, chacune `Nom`, `Vue`, `Rarete` ; `Barre` avec `Rempli` et `Texte`) ; contrôleur du même nom, ouvert par `Index`), `EcranBoutique` (en place, construit par `assets/plans/ecran_boutique.luau` : `Groupe` avec `Echelle`, `Cadre` avec `Bandeau` (`Titre`, `Cadeau`, `Fermer`), `Liste` (ScrollingFrame : `Section` et `Grille` clonées, cartes `Lot` et `Passe` dans les grilles), modèles cachés `ModeleSection` (`Pastille.Titre`), `ModeleGrille`, `ModeleLot` (`Etiquette`, `Icone`, `Quantite`, `Acheter`), `ModelePasse` (`Nom`, `Rond.Icone`, `Description`, `Acheter`) ; contrôleur du même nom, ouvert par `Boutique`), `EcranHorsLigne` (en place, construit par `assets/plans/ecran_hors_ligne.luau` : `Groupe` avec `Echelle`, `Cadre` avec `Bandeau` (`Titre`, `Fermer`), `Absence`, `Gain` (`Titre`, `Ligne` avec `Icone` et `Montant`), `Plafond`, bouton `Recuperer` ; contrôleur `HorsLigne`, ouvert par l'événement `RevenusHorsLigne` (montant, absence, plafond) du service `Revenus`). Tous prévus.

`AnnonceCapture` (en place, 2026-12-10, P2) : ScreenGui construit par le code chez chaque joueur (DisplayOrder 7, au-dessus de la révélation), un Frame `Bandeau` par annonce (vignette `Vue`, `Texte`) et le son `Annonce`. Événement `AnnonceCapture` (serveur → tous : userId, nom affiché, espèce, mutation, taille), envoyé par `Capture.attraper` quand `Capture.annoncee` dit oui ([[HUD]]).

`SautAuto` (en place, 2026-12-10, P2, T-701) : ScreenGui construit par le contrôleur `SautAuto` (DisplayOrder 5), un TextButton `Auto` à droite sous `Animaux`, avec son `UIScale` `Echelle` et un rond `Voyant` (blanc allumé). Sans le passe, il propose l'achat ; il reste visible pendant le saut (liste `ECRANS_DU_SAUT` du contrôleur `Saut`).

## Attributs du joueur (posés par le serveur, lus par les écrans)

| Attribut | Valeur | État |
| --- | --- | --- |
| `Pieces` | nombre | prévu |
| `leaderstats.Argent` | **NumberValue** (pas IntValue : un IntValue repasse à 0 au-delà de 9,2 × 10¹⁸ ; corrigé le 2026-12-09), créé par `Donnees`, recopié dans `pieces` du profil ; seul le serveur le change | en place |
| `RevenuParSeconde` | nombre, revenu réellement versé chaque seconde : revenus des animaux de l'enclos × (1 + `BonusIndex`) × 2 avec le passe Argent × 2 (depuis le 2026-12-21, T-701), posé par `Enclos` ; lu par le HUD, le panneau flottant, le classement des revenus, l'index (coffre), `EcranBoutique` (valeur des lots d'argent) et le service `Revenus` (versé chaque seconde) | en place (2026-12-05) |
| `NiveauSquat` | nombre, posé par le service `Squats` ; lu par `Saut` (puissance max) et `EcranBoutique` (valeur des lots de puissance) ; en Studio, le bouton de test « Force » (ScreenGui `Triche`, événement `TricheForce`) en ajoute `Squat.TRICHE_NIVEAUX` | en place (T-302 ; bouton de test 2026-12-07) |
| `Sueur` | nombre, sueur dans la barre du niveau en cours, posé par `Squats` | en place (T-302) |
| `NiveauCage` | nombre (niveau de la cage à squat, 1 à 60), posé par `Squats` ; lu par `PostesSquat`, `CageSquat` et `EcranBoutique` | en place (T-302 ; achat par le BillboardGui `PanneauCage` du PlayerGui, posé sur l'`Emprise` de son poste, événement `AmeliorerCage`, 2026-12-05) |
| `PuissanceMax` | nombre (studs), posé par le service Saut d'après `NiveauSquat` (niveau 1 s'il manque) | en place (T-303) |
| `PuissanceChoisie` | nombre (studs) ; absent = toujours le maximum | en place (T-303) |
| `EnSaut` | vrai du lancer à la fin prévue du saut (le service Saut allume les traînées pendant ce temps) | en place (T-303) |
| `VitesseSquat` | multiplicateur de la cadence des squats (2 pendant une pastille, 2,5 en feu), posé par `Squats` pendant le boost, retiré à la fin ; lu par `Squats`, `PoseSquat` et `PastilleSquat`, 1 s'il est absent | en place (T-302, 2026-12-10 ; événements `PastilleSquat`, `ToucherPastille`) |
| `SeriePastille` | nombre de pastilles touchées de suite (0 après une ratée, absent hors de la machine), posé par `Squats` ; lu par `PastilleSquat` (« EN FEU ! » dès `Squat.SERIE_FEU`) | en place (T-302, 2026-12-10) |
| `SurMachine` | vrai quand le joueur est sur le socle de sa machine à squat (absent sinon), posé par `Squats` ; lu par `Guide`, `CageSquat` (pas d'achat dessus) et `PoseSquat` (n'ancre le joueur qu'une fois vrai, sinon le serveur ne le voit pas sur le socle) | en place (T-801, 2026-12-15) |
| `EtapeGuide`, `GuidePret` | étape des premières minutes guidées (1 à 9, 10 juste à la fin, absent sinon) et vrai quand sa consigne est à montrer, posés par le service `Guide` ; lus par le contrôleur `Guide` | en place (T-801, 2026-12-15) |
| `RappelGuide`, `RappelDetail` | rappel des premières minutes à montrer (`MUTE` ou `PLEIN`, `Config/Guide.RAPPELS`) et son détail (nom de la mutation), posés par le service `Guide` pendant la durée du rappel ; lus par le contrôleur `Guide` | en place (T-801, 2026-12-17) |
| `Enclos` | numéro de l'enclos du joueur | en place (T-305) |
| `NiveauEnclos`, `PlacesEnclos` | nombres (niveau 1 à 7, places maximales, + 10 avec le passe « Grand enclos ») | en place (T-305, T-701) |
| `PassePieces`, `PasseSquats`, `PasseSautAuto`, `PasseChance`, `PasseGrandEnclos`, `PasseRepos` | booléens, posés par le service `Achats` d'après Roblox (`UserOwnsGamePassAsync`, puis à chaque achat), copie dans le profil (`passes`) ; lus avec `Passes.possede(player, cle)` (`Config/Passes`) | en place (T-701, 2026-12-10) |
| `AnimauxEnclos` | nombre d'animaux dans l'enclos, posé par `Enclos` | en place (2026-12-05) |
| `Chaussures` | identifiant de la paire portée (`Config/Chaussures`), posé par le service Chaussures ; lu par `Personnage` qui pose `Assets.Chaussures.<id>` aux deux pieds | en place (T-306) |
| `BonusIndex` | nombre, + `Animaux.BONUS_INDEX` (0,02) par page de zone de l'index récupérée, posé par le service `Index` (événement `RecupererIndex`, page notée `pages["zone:N"]` dans le profil) ; lu par `Revenus` (argent) et `Squats` (sueur) | en place (2026-12-09) |
| `TiragesPayantsInterdits` | booléen, d'après `PolicyService` | prévu |

Attribut gardé de l'ancien jeu : `Record` (service `Donnees`) ; `Puissance`, `Vitesse`, `Gemmes`, `Materiel`, `Entraine`, `Equipe` et les attributs de famille de l'équipement sont retirés à T-309 (2026-12-10) avec 12 événements réseau (compagnons, œufs, rythme, équipement) ; événements réseau en place : ceux de `src/shared/Remotes.luau` ([[Scripts]]).

Événements du saut (T-303) : `LancerSaut` (), `SautDepart` (arrivee: Vector3?, distance, anneaux, arrivees) — arrivee nil : refusé ; arrivée et distance sans anneau, anneaux `{ {f, cote, haut} }` du vol (D-40), arrivees `{ Vector3 }` : `[n + 1]` = arrivée après n anneaux, bornée au bout de la map par le serveur (le joueur ne la recalcule pas : le streaming lui décharge l’aire de saut, correctif du 2026-12-09) —, `AnneauSaut` (n) du joueur au serveur, anneau n traversé (une fois, dans l'ordre), `SautCapture` (capture?, distance) à l'atterrissage — capture `{espece, mutation, taille, revenu, nouveau, connu}` tirée par le serveur sur la distance finale (connu : variante déjà eue, la révélation peut être passée) (T-304), nil : rien d'attrapé —, `ChoisirPuissance` (puissance). Pièces locales du vol : dossiers `Workspace.CinemaSaut` et `Workspace.AnneauxSaut`, chez le seul joueur qui saute. Les anciens `Appel`, `Reception`, `JetpackEtat` et `SautResultat`, les attributs `Appel`, `SautRare`, `Serie` et l'écran `HUDSaut` sont retirés (2026-12-03).

Événements des chaussures (T-306) : `AcheterChaussures` (id), `PorterChaussures` (id), `DemanderChaussures` (), `ChaussuresEtat` ({possede, porte}). L'attribut `Chaussures` n'est plus une famille de l'équipement hérité (`Equipement.FAMILLES`).
