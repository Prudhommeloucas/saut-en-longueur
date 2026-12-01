# Contrats

Les noms, tags et attributs sur lesquels toute l'équipe s'accorde. C'est ce qui permet de travailler en même temps : l'un construit la map, un autre les écrans, un troisième code, et tout se branche sans retouche. Voir [[Travailler à plusieurs]].

**Tout le monde peut modifier cette note.** Ajouter un tag, un attribut ou un nom d'écran est libre : l'écrire ici pendant la tâche qui en a besoin. Renommer ou supprimer un nom déjà utilisé oblige à mettre à jour, dans la même tâche, le code, les objets de Studio et cette note. Les lignes marquées « prévu » ne sont pas encore lues par le code.

## Organisation de la place

```
Workspace
  Mondes
    Monde1            (un dossier par monde, tout ce qui est visible et solide)
      Spawn, Entrainement, Boutique, Oeufs, Piste, Bac, Decor, Anneaux, Portails
ReplicatedStorage
  Shared              (code, envoyé par Rojo)
  Assets
    Equipement        un Model par objet, nommé par son identifiant
    Compagnons        un Model par espèce
    Decor             modèles de décor prêts à cloner dans un monde (tribune_module)
    Oeufs             un Model par œuf, coquille et décors en `Bas` et `Haut`
    Versions          médailles et recettes des versions Argent et Or des compagnons
    Effets            particules et effets prêts à cloner
    Animations        objets Animation avec leur identifiant
ServerStorage
  Modeles             modèles en cours ou non utilisés (AncienSpawn : l'ancien spawn carré, rangé par T-114)
StarterGui            un ScreenGui par écran
SoundService
  Musique, Ambiance, Effets, Interface   (SoundGroup)
```

La map est rangée dans `Workspace.Mondes.Monde1` depuis T-007 (2026-11-17), voir [[Map]].

## Tags de la map (posés dans Studio, lus par le code)

| Tag | Sur quoi | Attributs | État |
| --- | --- | --- | --- |
| `ZoneEntrainement` | Part au sol | `Stat` (Puissance, Vitesse, Aero), `Palier` (1, 2, 3, 4 : rang dans `Config/Mondes.zones` du monde) ; en secours, sans `Palier` : `Multiplicateur` (nombre), `RecordRequis` (m), `PasseRequis` (texte, facultatif) | posé (T-007), lu (T-008) : une Part par zone, la stat doit exister sur le joueur (Aero pas encore). Depuis T-202 (2026-11-22), le `Palier` donne multiplicateur, record requis et passe depuis la configuration (monde 1 : 1 Débutant × 1, 2 Confirmé × 2 dès 25 m, 3 Élite × 12 dès 80 m, 4 VIP × 20 avec l'attribut `PasseVIP`) ; les zones de la place l'ont. Les anciens attributs restent posés mais ne servent plus. Depuis T-206 (2026-11-24) : l'estrade VIP n'est plus une zone mais un décor portant deux zones, `VIPPuissance` et `VIPVitesse` (`Palier` = 4) ; le palier ne dépend pas de la stat, donc toute stat peut avoir sa zone VIP. Huit zones en tout. Machines posées dessus en décor (`Entrainement.Machines`, voir [[Map]]) |
| `Piste` | Part de la piste d'élan | `Monde` (nombre) | posé (T-007), lu (T-008) : son début (bord -X) déclenche les bonus et fixe le point de retour après un saut (sur la place, 18 studs avant son début, 5 studs côté +Z) |
| `PlancheAppel` | Part de la planche | `Monde` | posé (T-007), lu (T-008) : la distance se mesure depuis son bord +X |
| `Bac` | Parts de la zone d'atterrissage | `Monde` | posé (T-007), lu (T-008) : le premier contact avec une de ces Parts compte comme atterrissage |
| `Anneau` | Part de contact sans collision. Monde 1 : disque invisible `Zone` (cylindre, axe X, PrimaryPart) d'un Model `AnneauN` ; le modèle `stade_anneau` autour (`Or` à la couleur de la série, `Blanc`) est décoratif, sans contact | `Pieces` (nombre), `Poussee` (nombre) | posé (T-106, 2026-11-22) : 9 anneaux en blocs dans `Monde1.Anneaux.Serie1` à `Serie3` ; pièces une fois par anneau et par saut, en vol seulement ; défauts 5 pièces et poussée 20 (`Config/Saut`, 30 jusqu'au 2026-11-22) |
| `Stand` | Model d'un stand de boutique | `Famille` (Chaussures, Propulseur, Materiel, Ailes, Tenue) ; `Objet` = « Materiel » pour le stand de matériel (sinon ignoré depuis T-203) ; une invite `Prompt` (Acheter, E) et, créée par le code si absente, `PromptAmeliorer` (Améliorer, R) | posé (T-007), lu (T-008) ; depuis T-203 (2026-11-22), un stand de famille vend l'objet suivant de sa famille et améliore l'objet porté ; les stands Chaussures, Propulseur, Tenue et Materiel sont des Parts, un Model quand les vrais stands seront construits (T-207) |
| `Magasin` | Model du magasin de la place centrale (T-217) | une Part invisible `Comptoir` qui porte l'invite `PromptBoutique` (Ouvrir, E), créée par le code ; elle ouvre la boutique du joueur (événement `OuvrirBoutique`), fermée avant le premier saut comme les stands | posé et lu le 2026-11-23 (`Workspace.Mondes.Monde1.Boutique.Magasin`, modèle `Assets.Decor.place_magasin`) |
| `TableauQuetes` | Model du tableau des quêtes de la place centrale (T-218) | une Part invisible `Ecran` (face avant -Z) : le contrôleur `TableauQuetes` y pose une SurfaceGui du joueur (quêtes du jour et coffre, semaine, défis ; boutons → `ActionRecompense`) et une pastille rouge `PastilleQuetes` au-dessus | posé et lu le 2026-11-23 (`Workspace.Mondes.Monde1.Decor.TableauQuetes`, modèle `Assets.Decor.place_tableau`) |
| `Cadeau` | Model du cadeau de temps de jeu de la place centrale (T-219) | une Part `Socle` (cylindre, collision) qui porte l'invite `PromptCadeau` (Ouvrir, E), créée par le serveur : elle ouvre le premier cadeau de la session prêt et pas encore pris (événement `CadeauOuvert`) ; les meshes `Couvercle_*` sautent à l'ouverture ; compte à rebours `CompteCadeau` au-dessus | posé et lu le 2026-11-23 (`Workspace.Mondes.Monde1.Decor.Cadeau`, modèle `Assets.Decor.place_cadeau`) |
| `Incubateur` | Model | `Oeuf` (identifiant) | modèle prêt (`Assets.Decor.incubateur`, tag et `Oeuf` = `oeuf_stade` déjà posés ; changer l'attribut pour chaque copie). Attachment `PoseOeuf` dans `Blanc` : là où poser l'œuf |
| `Portail` | Model | `VersMonde` (nombre) | modèle posé (T-405, `Assets.Decor.portail_monde2`) ; pièces `Tourbillon` (PrimaryPart), `Spirale` (DecorAnime, Rotation), `Cadenas` (à retirer quand le monde est ouvert) ; pas encore lu par le code (T-403) |
| `Pantheon` | Model du lieu de changement de catégorie | aucun | modèle posé (T-405, `Assets.Decor.pantheon`), entrée face au centre de la place ; pas encore lu (T-401) |
| `Podium` | Model avec trois Parts `Place1`, `Place2`, `Place3` (invisibles, avec collision, dessus des marches à 4,5 / 3,5 / 2,8) | aucun | posé (T-503, 2026-11-29) : `Monde1.Decor.Podium` (modèle `podium_marches`), centre (-9,5, 42), tourné de 27° vers la place ; numéros écrits sur la face avant des Parts ; deux `Bouche` taguées `CanonConfettis` ; pas encore lu (T-502) |
| `PanneauClassement` | Part invisible `Ecran` devant l'écran d'un panneau (modèle `classement_panneau`), à garnir d'un SurfaceGui (face Left) ; une Part `Titre` au-dessus porte le titre | `Classement` (`RecordMonde`, `DistanceSemaine`, `ConcoursSemaine`), `Monde` | posé (T-503, 2026-11-29) : trois dans `Monde1.Decor.PanneauxClassement` (`P1` à `P3`), centre (-8, -36), tournés de 24° vers la place ; pas encore lu (T-501) |
| `DrapeauRecord` | Model du drapeau du record du serveur (modèle `drapeau_record`), pivot au pied du mât ; Part `Nom` avec un BillboardGui `Etiquette` (TextLabels `Joueur` et `Distance`) ; Model `Drapeau` qui se balance (DecorAnime) | aucun | rangé (T-503, 2026-11-29) dans `ReplicatedStorage.Assets.Decor.drapeau_record` ; le code de T-502 le clone et le plante dans le bac à la distance du record |
| `Courant` | Part sans collision (colonne d'air, monde 3) | `Force` | prévu |
| `Rebond` | Part (toit, monde 5) | `Force` | prévu |
| `PointApparition` | Part où réapparaît le joueur | `Monde` | six `SpawnLocation` en cercle sur la place (T-114) ; pas lu par le code tant qu'il n'y a qu'un monde |
| `DecorAnime` | Part ou Model de décor animé par le client | `Type` (Rotation, Flottement, Balancement, Pulsation, Navette), `Vitesse` (degrés par seconde pour Rotation), `Amplitude`, `AxeRotation` (Vector3, axe local, pour Rotation) | lu par le contrôleur client `DecorAnime` (T-117) : l'objet bouge autour de son pivot, côté joueur seulement, à moins de 300 studs de la caméra (`Config/Decor`) ; Vitesse = allers-retours par seconde hors Rotation ; Amplitude en studs (Flottement, Navette), degrés (Balancement) ou part de la taille (Pulsation). Navette (T-216) : aller simple à vitesse constante de -Amplitude à +Amplitude le long de `AxeRotation`, puis retour instantané au départ (bouts du trajet cachés). Posé sur la spirale du portail et la vasque, et depuis T-206 sur les machines d'entraînement : `Barre` des cages (Flottement), `Plateau` des presses (Balancement, axe X), `Ecran_Cyan` des tapis (Pulsation) |
| `CanonConfettis` | Part invisible `Bouche` d'où partent les confettis, orientée vers le haut et la piste (LookVector) | aucun | posé (T-116, 2026-11-24) : 12 canons dans `Monde1.Decor.CanonsConfettis` ; T-503 : 2 sur le podium ; pas encore lu (T-118) |
| `LanceurFeuArtifice` | Part ou Model d'où part une fusée | `Palier` (0 à 5) | posé : 8 derrière les tribunes (`Decor.LanceursFeux`, `Palier` = 0, T-116), 4 aux arches de 200 et 300 m (T-215) ; pas encore lu (T-118) |
| `Projecteur` | Model d'un projecteur de stade orientable (modèle `stade_projecteur`) : fixes `Mat` (seule pièce avec collision), `Bagues`, `Charniere` ; tête `Tete` (PrimaryPart), `Lampe` (Neon + SpotLight), `Cerclages`, `Chapeau`, à tourner ensemble autour de l'axe de la charnière, 48 studs au-dessus du pied | aucun | posé (T-106, 2026-11-22) : 6 dans `Monde1.Decor.Projecteurs`, X 30 / 250 / 490, Z ±50 (les deux de l'entrée décalés de X 10 à 30 le 2026-11-29 : vus de la place, leurs mâts passaient derrière le podium et les panneaux), têtes inclinées vers l'axe du bac |
| `EcranGeant` | Part avec une surface d'affichage : `Surface` du Model `Piste.EcranGeant`, SurfaceGui `AffichageLeft` (vers la place) et `AffichageRight` (vers la piste), chacun avec `Fond.Titre` et `Fond.Info` | aucun | posé (T-106, 2026-11-22) au-dessus de l'arche, dans le modèle `stade_ecran` (`Bleu`, `Nuit`, `Or`, `Gris`) ; contenu provisoire |
| `Mascotte` | Model de la mascotte géante Bondo : rig R15 (os invisibles Head, UpperTorso…, Motor6D, Humanoid + Animator), animations `mascotte_*` dans `Assets.Animations` | aucun | posé (T-115, 2026-11-24) à `Monde1.Decor.Mascotte` ; pas encore animé par le code (T-118) |
| `Vasque` | Model de la vasque, avec une Part `Flamme` | aucun | dans le panthéon (T-405) : Model `Vasque` avec `Flamme` (PrimaryPart) et `FlammeCoeur`, en Neon ; tagué aussi `DecorAnime` (Pulsation) |
| `DrapeauVent` | Model d'un drapeau du bac (modèle `stade_drapeau_vent`), Model `Drapeau` qui se balance (DecorAnime) et pourra se tendre pendant le vent favorable | aucun | posé (T-116, 2026-11-24) : 25 dans `Monde1.Decor.DrapeauxVent` ; pas encore lu (T-502) |
| `ArchePalier` | Model d'une arche de palier du voyage (modèle `palier_arche`), plaque `Plaque` invisible avec la distance en SurfaceGui sur ses deux faces | `Distance` (m), `Monde` | posé (T-215, 2026-11-24) à 200 et 300 m dans `Monde1.Paliers.Arches`, chacune avec deux `LanceurFeuArtifice` (`Palier` = 1 et 2) ; T-216 (2026-11-29) : `Arche400` (`Palier` 3) et `Monument500` (modèle `collines_monument`, quatre lanceurs `Palier` 4, étoile `Etoile` en Rotation) ; pas encore lu par le code (T-118) |
| `StatueChampion` | Model d'une statue dorée des collines (modèles `collines_statue_*`) | `Pose` (Appel, Vol, Reception, Sprint, Victoire, Salut) | posé (T-216, 2026-11-29) : six dans `Monde1.Paliers.Collines.Statues`, lueur `Lueur` en Pulsation au pied ; pas encore lu (idée : briller au record) |
| `BandePiste` | Parts lumineuses de la piste (saut doré) | aucun | prévu |
| `Public` | Model d'un bloc de spectateurs, pour la ola | `Rang` (ordre dans la vague) | posé (T-106, 2026-11-22) : un Model `Public` dans chacun des 48 modules de `Decor.Tribunes`, `Rang` 1 à 24 d'ouest en est (même rang des deux côtés), 929 spectateurs `stade_spectateur` (MeshParts `Corps` et `Tete`, couleurs variées) sans collision ; T-216 : un Model `Public` (spectateurs en blocs) sur le balcon de chacun des 12 immeubles du rang 1 de la ville, `Rang` = suite des tribunes (20 studs par rang, 67 à 83) |

Les dix derniers tags viennent de [[Construction du monde 1]] : ce sont les points d'accroche du décor, que le code déclenchera sur les événements du jeu (record, saut parfait, vent favorable, saut doré, concours).

Règles : l'axe de la piste est X, le dessus des sols est à Y = 0, la planche d'appel du monde 1 reste à X = 120. Une Part interactive porte son tag sur elle-même, pas sur son dossier.

## Modèles (rangés dans Studio, utilisés par le code)

- **Équipement** : un Model nommé par l'identifiant de l'objet, avec une Part `Poignee` qui indique où l'attacher et un attribut `Attache` (PiedGauche, PiedDroit, Pieds, Dos, Torse). `Pieds` : le même modèle est cloné sur chaque pied, `Poignee` sous le pied, au centre du dessus de la semelle (`chaussures_ressorts`). `Poignee` est la `PrimaryPart` ; les meshes y sont soudés (`WeldConstraint`), sans collision. `Torse` (tenues, T-207) : `Poignee` au centre de l'UpperTorso ; un mesh nommé `*_PoignetG` ou `*_PoignetD` se soude à `LeftLowerArm` ou `RightLowerArm` au lieu de la `Poignee`. Une pièce mobile (`Helice`, `Aiguille`) porte l'attribut `AxeRotation` (Vector3, axe dans le repère du modèle) : le code la fait tourner autour de son pivot pendant la poussée.
- **Compagnon** : un Model nommé par l'identifiant de l'espèce, `PrimaryPart` défini, moins de 3 studs de haut, face vers -Z. Le pivot du modèle est au sol, entre les pattes ; les meshes sont soudés à la `PrimaryPart`, sans collision ni ancrage. Un attachment `Cou` dans la `PrimaryPart`, sur le poitrail, face vers -Z : point d'accroche de la médaille des versions Argent et Or (à poser sur chaque nouveau compagnon). Un nouveau compagnon doit aussi être déclaré dans `Config/Compagnons.ESPECES` (même identifiant), avec sa rareté et son rôle.
- **Effets** (`Assets.Effets`, T-111, construits par `assets/plans/effets_t111.luau`) : une Attachment par effet ponctuel (`Sable`, `Confettis`, `AppelParfait`), chaque ParticleEmitter portant un attribut `Emission` (particules émises d'un coup, multipliées par l'échelle) ; une Attachment par effet continu (`AuraDoree`, émetteurs allumés + `PointLight`) ; un Trail `Trainee` (traînée du corps). Lus par `Shared/Util/Effets` : un nouvel effet s'ajoute dans Studio sans toucher au code, il suffit de l'appeler par son nom.
- **Décor** (`Assets.Decor`) : un Model nommé par son identifiant, ancré, pivot au sol. Les meshes n'ont pas de collision ; des Parts invisibles nommées `Collision` la portent.
- **Œuf** (`Assets.Oeufs`) : un Model nommé par l'identifiant de l'œuf (`oeuf_stade`, `oeuf_champion`, `oeuf_or`), pivot au sol, 2,5 studs de haut. Coquille en deux MeshParts : `Bas` (`PrimaryPart`) et `Haut`, séparées par une fêlure en zigzag à 1,2 stud : l'éclosion soulève `Haut`. Chaque décor est coupé le long de la fêlure en deux meshes nommés `<Décor>_Bas` et `<Décor>_Haut` (`Orange_Haut`, `Lauriers_Bas`…), soudés chacun à sa moitié de coquille (`WeldConstraint`, `Part0` = `Bas` ou `Haut`). `Haut` est soudé à `Bas` : pour l'éclosion, le code détruit cette soudure puis déplace `Haut`, qui emporte ses décors (et l'`Etoile` de l'œuf du champion). T-304, 2026-11-15.
- **Versions Argent et Or** (`Assets.Versions`) : aucun modèle en plus, le code transforme le compagnon cloné. Deux `Configuration` `Argent` et `Or` portent la recette : `Couleur` (Color3), `Melange` (0,6 : part de la couleur mêlée à celle de chaque mesh), `Matiere` (`Metal`), `Medaille` (nom du modèle de médaille), `Garder` (noms des meshes à laisser tels quels : yeux, pupilles, iris, verres, étoiles, bouche ; les meshes en `Neon` ou `Glass` sont aussi gardés). Médailles `medaille_argent` (ruban bleu) et `medaille_or` (ruban rouge, particules `Eclat`) : `PrimaryPart` = `Ruban`, attachment `Accroche` en haut du ruban, à poser sur l'attachment `Cou` du compagnon puis souder à sa `PrimaryPart`.
- Les identifiants sont ceux des modules de configuration. La tâche de contrats de la phase en publie la liste dans [[Registre des modèles]] avant les tâches de modélisation.

## Monnaies et attributs du joueur liés au saut (posés par le code, phase 1)

Relevé dans le code le 2026-12-01 (T-100). Les écrans lisent ces valeurs, ils ne les écrivent jamais.

| Nom | Type | Posé par | Sens |
| --- | --- | --- | --- |
| `leaderstats.Pièces` | IntValue | service `Donnees` | pièces du joueur, modifiées par les services (saut, anneaux, boutique, récompenses) |
| `Record` | nombre | `Donnees` au chargement, `Saut` à chaque record | meilleure distance en mètres du monde en cours |
| `Puissance`, `Vitesse` | nombre | `Donnees`, `Entrainement` | stats du joueur ; `Aero` s'y ajoutera au monde 2 (T-404) |
| `Appel` | texte | service `Saut` | qualité du dernier appel (`Parfait`, `Bon`, `Correct`, `Mordu`), vide hors saut |
| `SautRare` | texte | `Saut` | `Dore`, `Legendaire` ou vide pendant le saut en cours |
| `Serie` | nombre | `Saut` | série de réceptions parfaites |
| `BonusZoneParfait` | nombre | prévu (talents, T-402) | mètres ajoutés à la zone Parfait de la jauge d'appel ; lu par `Saut` et `Hud` |
| `Monde` | nombre | prévu (T-403) | monde où se trouve le joueur ; absent = monde 1 (`Shared/Util/Map`) |

## Attributs du joueur liés à la progression (posés par le code, phase 2)

| Nom | Type | Posé par | Sens |
| --- | --- | --- | --- |
| `Gemmes` | nombre | `Donnees`, `Paliers`, `Recompenses`, `Oeufs`, `Index` | gemmes du joueur |
| `BoostPieces`, `BoostEntrainement`, `BoostChance` | nombre | `Recompenses` | secondes de boost restantes (0 ou absent : inactif) ; effet dans `Config/Recompenses.BOOSTS` |
| `Equipe` | texte | `Compagnons` | identifiants des compagnons équipés, séparés par des virgules (phase 3) |
| `TiragesPayantsInterdits` | booléen | `Oeufs` | les œufs payants sont masqués (règles par pays, phase 3) |

## Attributs du joueur liés à l'entraînement et à l'équipement (posés par le code, T-202, T-203)

| Attribut | Type | Posé par | Sens |
| --- | --- | --- | --- |
| `Entraine` | texte ou rien | service `Entrainement` | stat que le joueur entraîne en ce moment (absent hors zone) ; le contrôleur `Rythme` affiche le cercle quand il est posé |
| `Materiel` | nombre | profil (`equipement.materiel`), boutique | palier de matériel d'entraînement atteint (0 à 8, `Config/Equipement.MATERIEL`) |
| `PasseEntrainementAuto` | booléen | futur service des passes (T-602) | joue le rythme à la qualité Bon à la place du joueur |
| `Chaussures`, `Propulseur`, `Tenue` | texte ou rien | boutique, d'après le profil (T-203) | identifiant de l'objet porté dans la famille (`Config/Equipement.CATALOGUE`) |
| `ChaussuresNiveau`, `PropulseurNiveau`, `TenueNiveau` | nombre | boutique (T-203) | niveau de l'objet porté, de 1 à 5 |

Un stand `Stand` avec `Objet` = « Materiel » vend le palier de matériel suivant (`StandMateriel`, invite ajoutée le 2026-11-22).

## Interface (construite dans Studio, branchée par le code)

- Un `ScreenGui` par écran, nommé comme dans [[HUD]] (par exemple `HudPrincipal`, `EcranBoutique`).
- Dans chaque écran, les éléments que le code doit lire ou modifier portent un nom fixé par la note [[HUD]] : `TextePieces`, `BoutonFermer`, `ListeObjets`, `ModeleLigne`.
- Les éléments purement décoratifs sont nommés librement.
- Une ligne de liste (un objet de boutique, un compagnon) est construite une fois, nommée `ModeleLigne`, et laissée invisible : le code la clone.
- Aucun `LocalScript` dans `StarterGui`.

Écrans des phases 1 et 2 (noms des éléments dans [[HUD]]) :

| Écran | Phase | Tâche | État au 2026-12-01 |
| --- | --- | --- | --- |
| `HudPrincipal` | 1 | T-109 | à construire ; monnaies et stats affichées par le panneau provisoire de `Hud.luau` |
| `HudSaut` | 1 | T-108 | à construire ; `JaugeAppel`, `TexteQualite`, `IndiceReception`, `TexteSerie` créés provisoirement par `Hud.luau` (dans `HUDSaut`) |
| `PanneauResultat` | 1 | T-108 | à construire |
| `HudEntrainement` | 2 | T-209 | à construire ; cercle du rythme provisoire du contrôleur `Rythme` |
| `EcranBoutique` | 2 | T-209 | à construire ; remplace `BoutiqueProvisoire` sur l'événement `OuvrirBoutique` |
| `EcranPaliers` | 2 | T-209 | à construire |
| `EcranJour`, `EcranRoue`, `EcranReglages`, `Notifications` | 2 | T-210 | à construire ; les quêtes sont sur le `TableauQuetes` de la place (`EcranQuetes` abandonné) |

## Événements réseau (créés par le code)

La liste unique est `src/shared/Remotes.luau` : chaque événement y est écrit avec son sens (serveur → joueur ou joueur → serveur) et ses arguments. Le serveur les crée dans `ReplicatedStorage.Remotes`. Un nouvel événement s'ajoute là, pas dans Studio. Au 2026-12-01 :

- Phase 1, le saut : `Appel`, `Reception`, `SautResultat`, `AnneauTraverse`, `JetpackEtat`, `Effet`, `Notif`.
- Phase 2, la progression : `Rythme`, `RythmeResultat`, `AcheterObjet`, `AmeliorerObjet`, `PorterObjet`, `EquipementEtat`, `OuvrirBoutique`, `Deblocage`, `PalierFranchi`, `ReclamerPalier`, `RecompensesEtat`, `ActionRecompense`, `ResultatRoue`, `CadeauOuvert`.
- Phase 3, les compagnons : `CompagnonsEtat`, `EquiperCompagnon`, `EquiperMeilleurs`, `OuvrirOeuf`, `ResultatOeuf`, `Fusionner`, `IndexEtat`.

## Sons (choisis et publiés, lus par le code)

Chaque son a un identifiant texte (`saut_appel_parfait`) listé dans [[Sons et musique]]. Celui qui publie le son inscrit l'identifiant d'asset dans [[Registre des sons]] et le reporte dans `Config/Sons` (ou laisse le report à la tâche de branchement). Les identifiants des phases 1 et 2 sont préremplis dans le registre (T-100, T-200), à l'état `à trouver`. Attention : les quatre sons déjà en place ont dans `Config/Sons` une clé différente de leur identifiant (`reception_sable` → `Atterrissage`, `propulseur_soda` → `Jetpack`, `pieces` → `Pieces`, `record` → `Record`).

## Comment avancer sans s'attendre

1. Au début de chaque phase, la tâche de contrats (T-100, T-200…) complète cette note et les listes d'identifiants.
2. Les tâches de construction suivent la note. Les tâches de code utilisent des objets provisoires portant les mêmes noms.
3. Quand un élément est livré, il remplace le provisoire sans changement de code.
