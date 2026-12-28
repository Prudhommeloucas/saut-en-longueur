# Sons et musique

**Priorité du jeu**, avec les [[Effets visuels]]. Liste des sons à trouver ou créer, et la façon de les choisir. Voir [[Registre des sons]] et [[Contrats]].

## Où trouver les sons

1. **Creator Store de Roblox** (onglet Audio de la boîte à outils de Studio) : gratuit, utilisable tout de suite, avec une bibliothèque de musiques sous licence. Premier choix.
2. **Création** quand on ne trouve pas : générateurs d'effets rétro en ligne (famille sfxr) pour l'interface et les pièces, Audacity pour couper, assembler et régler le volume.
3. **Banques libres** (licence CC0) pour les bruits réels : animaux, vent, foule.
4. **Génération par IA** (par exemple ElevenLabs) pour des effets précis, si un compte est disponible.

Trois sons du Creator Store déjà choisis pour l'ancien jeu sont candidats : pièces, fanfare, impact ([[Registre des sons]]).

Tout son importé doit appartenir au propriétaire du jeu ou lui être autorisé, sinon il reste muet en jeu. Les imports sont limités chaque mois : importer seulement ce qui est validé. Noter la source et la licence dans le registre.

## Méthode

1. Trois candidats par son, écoutés dans Studio.
2. Test en jeu, dans la situation réelle, avec la musique.
3. Volume et hauteur réglés, son inscrit au registre.

## Organisation dans Studio

Quatre groupes dans `SoundService` : `Musique`, `Ambiance`, `Effets`, `Interface`. Les réglages du joueur agissent sur les groupes. La musique baisse pendant une révélation rare.

## Capture et révélation (le plus important)

| Identifiant | Description |
| --- | --- |
| `revelation_attente` | Roulement qui monte, plus long pour les raretés hautes. En jeu (T-405, 2026-12-10) : roulement de tambour pendant le compteur « 1 in N », de plus en plus aigu, éteint en fondu à la fin du compteur ; scintillement de plus en plus aigu à chaque puissance de 10 ; battement de cœur pendant le suspense |
| `revelation_commun` à `revelation_secret` | Une signature par rareté, de plus en plus spectaculaire. En jeu (T-405) : jouée à l'apparition avec l'impact, puis le cri de l'animal 0,25 s après (`Cri.jouer`) ; du scintillement (Commun) aux fanfares APM (Épique à Mythique), le Secret avec un boum grave dessous. Réglages : `Config/Sons.REVELATION`, joués par `Revelation` |
| `mutation_dore` à `mutation_galaxie` (sept mutations) | Une signature par mutation. En jeu (T-405) : 0,6 s après la signature de rareté (pièces, cloche de cristal, cloche plus grave pour l'Émeraude, souffle de feu, tonnerre, tintement, souffle cosmique) |
| `taille_rare` | Grondement grave pour Géant et plus. En jeu (T-405) : avalanche à l'apparition, plus forte et plus grave pour Colossal et Titan |
| `annonce_serveur` | Fanfare courte quand un joueur attrape un secret ou un Titan. En jeu (2026-12-10, P2) : Fanfare Announcement (APM), choisie par Loucas à l'écoute parmi quatre, jouée avec le bandeau de l'annonce chez tous les joueurs (`Config/Sons.Annonce`, contrôleur `AnnonceCapture`) |
| `cri_<espece>` | Un cri court par espèce, joué à la capture et de temps en temps dans l'enclos. T-405 : zones 1 à 10 choisies à l'écoute par Loucas (2026-12-09) dans `Config/Cris` (son, volume, hauteur, couche éventuelle : le Lapin cornu a le cri du lapin plus grave et un tintement). Se joue par `Util/Cri` : `Cri.jouer(espece)` à l'oreille, `Cri.jouer(espece, modele)` depuis l'animal, éteint au-delà de 80 studs, hauteur variée de ± 6 % ; `Cri.aPrecharger()` pour le préchargement. Zones 2 à 10 choisies le même jour (cris trop longs coupés par `duree`). Joué dans l’enclos par la promenade (T-408, P1) et à la révélation (T-405, 2026-12-10). Zones 11 à 20 choisies le même jour : vrai cri d’animal (souvent repris des zones 1 à 10, plus aigu ou plus grave) avec une couche propre à la zone, jouée 0,15 s après et coupée à 1,5 s (vent, boing, cristal, arc électrique, étincelles, rien pour le Royaume, bulles de lave, souffle cosmique de plus en plus aigu de la Lune à la Galaxie) ; les secrets gardent le tintement, quelques espèces ont leur couche (ailes, tonnerre, rugissement). `couche.duree` ajouté à `Util/Cri`. |

## Saut

| Identifiant | Description |
| --- | --- |
| `jauge_charge` | Son qui monte et descend avec la jauge. En jeu (T-406) : `Sons.JaugeCharge` en boucle, hauteur 0,7 en bas à 1,5 en haut (`JaugeSaut`) |
| `jauge_parfait` | Tintement brillant. En jeu (T-406) : `Sons.JaugeParfait` |
| `saut_elan` | Charge qui monte pendant l'élan (candidat en jeu : `Sons.SautCharge`) |
| `saut_appel` | Impulsion sèche (candidats en jeu : `Sons.SautImpulsion` et `Sons.SautSouffle`) |
| `vol_vent` | Vent en boucle, plus fort avec la vitesse (candidat en jeu : `Sons.VolVent`) ; `vol_passage`, souffle à la descente (`Sons.VolPassage`) |
| `anneau_passe` | Anneau de vent traversé (D-40) : rafale, de plus en plus aiguë dans une série. En jeu (T-406) : `Sons.AnneauRafale` (wind_gust), jouée par `AnneauxSaut.traverser`, hauteur 1 puis +0,08 par anneau de la série, au plus 1,4 (`RAFALE_VITESSE*` de `Config/Sons`). `Saut` joue encore par-dessus les anciennes couches provisoires (`SautSouffle`, `VolPassage`, `SautImpulsion`) ; anneau raté : `Sons.VolPassage` grave |
| `atterrissage` | Impact, plus lourd avec la distance (en jeu : `Sons.SautImpulsion` grave chez le joueur, et depuis H-057 un impact par biome joué par le serveur à la place du sable : `Sons.IMPACTS`, choisi par `Config/Atterrissage`) |
| `retour_spawn` | Petit souffle de téléportation. En jeu (T-406) : `Sons.RetourSpawn`, joué par `Audio` quand le personnage saute de plus de `RETOUR_SEUIL` studs d'une image à l'autre et arrive à moins de `RETOUR_RAYON` du point `RetourSpawn` (sans toucher au code du saut) |

## Progression

| Identifiant | Description |
| --- | --- |
| `squat_rep` | Effort court à chaque répétition, discret. En jeu (T-406) : `Sons.SquatRep`, petit pop à hauteur un peu variée, joué par `Audio` quand l'attribut `Sueur` monte sans changement de niveau |
| `squat_bonus` | Pop quand on touche la pastille. Choisi (T-406) : `Sons.SquatBonus` ; la pastille (T-302) le jouera par `Audio.jouer("SquatBonus")` |
| `niveau` | Montée de trois notes. En jeu (T-406) : `Sons.Niveau` quand `NiveauSquat` monte |
| `pieces` | Pièces qui tombent (revenus, vente). En jeu (2026-12-14, P2) : Coin Collect, gardé par Loucas, quand on récupère les revenus hors ligne (« Bon retour ! ») ; il ne jouait rien jusque-là, `Audio` ne le chargeait pas |
| `achat` | Caisse enregistreuse. En jeu pour la cage (T-406) : `Sons.AchatCage` quand `NiveauCage` monte |
| `vente` | Pièces versées. En jeu (2026-12-14, P2) : RBLX UI Purchase, choisi par Loucas parmi quatre, à `VenteFaite` (`SacADos`), à la place de la caisse de la cage |
| `enclos_arrivee` | Petit impact et cri de l'animal. En jeu (2026-12-14, P2) : cartoon plop, choisi par Loucas parmi quatre, puis le cri de l'espèce 0,15 s après (`Cri.jouer`), quand le serveur confirme une pose demandée par le joueur (`SacADos.ranger`, un animal de plus dans l'enclos) ; pas à la capture. Pas encore entendu en partie avec un vrai animal |
| `enclos_amelioration` | Coups de marteau puis petite fanfare, quand l'enclos monte de niveau. En jeu (2026-12-14, P2) : UpgradeBought, choisi par Loucas parmi cinq (le son du record était provisoire), `Audio.jouer("Amelioration")` depuis `Enclos` |
| `chance_serveur` | Carillon, au début et à la fin. En jeu (2026-12-14, P2) : Magic Glows 1 (ProSoundEffects), choisi par Loucas parmi quatre, joué par `SautChanceux` quand la chance commence ou monte, plus grave à la fin ; rien pour une chance déjà en cours à l'arrivée |

## Interface

`ui_clic`, `ui_survol`, `ui_ouvrir`, `ui_fermer`, `ui_erreur`, `ui_notification`. Très courts, discrets, de la même famille sonore.

En jeu (T-406, 2026-12-14) : survol, clic, ouverture et fermeture sont les sons d'interface de Roblox, joués par `Interface` (boutons animés, `Interface.ouvrir`, `Interface.fermer`) et gardés par Loucas. `ui_erreur` (buzzer doux) et `ui_notification` (ding court), choisis à l'écoute parmi quatre, accompagnent les messages du serveur : `Remotes.Notif(message, genre)`, genre `"erreur"` pour un refus (argent manquant, enclos plein, paire précédente à acheter, rien à attraper). Le contrôleur `Notifications` les affiche en bandeaux en haut de l'écran (rouge pour un refus), trois au plus, 3,5 s, visibles aussi pendant le saut ; un même message répété relance son bandeau. Volumes et réglages : `Config/Sons` (`VOLUMES_UI`, `NOTIF_*`).

## Musique et ambiances

| Identifiant | Usage |
| --- | --- |
| `musique_spawn` | Boucle joyeuse de 1 à 2 minutes. En jeu (T-406) : Little Toys, contrôleur `Musique`, jouée hors du couloir (spawn, enclos, stands) et mise en pause en fondu de 2 s au-dessus du couloir, où l'ambiance prend le relais ; reprend où elle s'était arrêtée. Groupe `Musique`, réglages dans `Config/Musique` |
| `ambiance_<biome>` | Une ambiance par biome, entendue pendant le vol et à l'atterrissage (plaine : oiseaux, vent léger). Zones 2 à 20 en jeu, validées par Loucas le 2026-12-05 (11 à 20 en fantaisie, D-39) : contrôleur `Ambiance`, une ou deux couches par biome dans `Config/Ambiance`, fondu de 2,5 s d'une zone à l'autre, silence hors du couloir. Plaine en jeu depuis T-406 (2026-12-07) : oiseaux légers et lointains, avec une couche d'air léger. Volumes de Plaine, Forêt, Savane, Jungle, Marais, Montagne, Nuages et Forêt enchantée montés au niveau mesuré de la Banquise (environ 6 : `PlaybackLoudness` moyen × volume, H-040, 2026-12-26) : ces sons sont enregistrés très bas, un volume au-dessus de 1 y est normal ; validés par Loucas |

## Sons du décor

**Fait** (H-057, 2026-12-28, P2, contrôleur client `SonsDecor`, réglages dans `Config/SonsDecor`) : à valider à l'écoute. Le contrôleur reconnaît les modèles de la map à leur nom, sans rien poser dans Studio. Boucles entendues de près, les cinq plus proches seulement : eau (fontaine, cascades), lave, feu (braseros, arbres de feu), vent (cairns, montgolfières). Sons de départ : fusée au décollage, baleine, poissons. Donner un son à un nouveau décor : ajouter son nom dans `BOUCLES` ou `DEPARTS`.

## Règles

- Aucun son répété souvent ne dépasse une demi-seconde.
- Les sons des autres joueurs sont plus faibles que les siens et limités en distance.
- Les sons sont préchargés à l'arrivée du joueur.
