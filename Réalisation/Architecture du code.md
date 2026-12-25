# Architecture du code

Organisation du code. **Aucun code n'est écrit pour l'instant** : cette note prépare la phase de code. Voir [[Scripts]] pour ce que fait le code hérité de l'ancien jeu.

## Principe : le code vit dans le dépôt

- Les scripts sont des fichiers `.luau` dans `src/`. **Rojo** les envoie dans Studio (`default.project.json`, projet partiel : la map, les écrans et les sons construits dans Studio ne sont jamais écrasés).
- On code et on teste dans une copie de la place enregistrée dans `copies/` (exclu de git), branchée sur Rojo.
- Outils : **Selene** (erreurs), **StyLua** (mise en forme), **Wally** (bibliothèques), versions fixées par **Rokit** dans `rokit.toml` ([[Outils]]).

## Arborescence

```
src/
  shared/            -> ReplicatedStorage.Shared
    Config/          une table par sujet : Zones, Animaux, Mutations, Tailles,
                     Chaussures, Squat, Enclos, Boutique, Sons, Textes
    Util/            Map (objets de la map par leurs tags), Nombres (grands nombres), Effets,
                     HabillageAnimal (clone une espèce avec ses effets de rareté, mutation, taille)
    Remotes.luau     liste unique des événements réseau
  server/            -> ServerScriptService.Server
    Services/        un module par système
  client/            -> StarterPlayer.StarterPlayerScripts.Client
    Controleurs/     un module par système côté joueur
    GestesAnimaux    articulations et gestes des animaux, utilisé par PromenadeAnimaux
```

Chaque service ou contrôleur expose `demarrer()`, appelé par `init` dans l'ordre de sa liste.

## Services visés

| Service | Rôle |
| --- | --- |
| Donnees | Chargement, sauvegarde, migrations : **fait** (T-301, 2026-12-02), repris du jeu terminé de KHALDI ([[Sauvegarde]]). Pour les autres services : `donnees`, `estCharge`, `auChargement`, `sauvegarderAsync` |
| Squat | Postes, répétitions, bonus, niveaux, charges ([[Entraînement]]) |
| Saut | Puissance choisie, bonus de jauge, distance, sous-zone d'atterrissage, retour au spawn ([[Saut]]) |
| Capture | Tirage de l'espèce, de la mutation et de la taille ([[Animaux]]) : **fait** (T-304, 2026-12-05), appelé par `Saut` à l'atterrissage (D-40). `Capture.tirer(zone, sous, paire, rnd)` (pur, testable), `Capture.revenu(animal)`, `Capture.attraper(player, sousZone, paire)` |
| Enclos | Attribution des cinq enclos, niveaux et améliorations, clôture (module serveur `Clotures`) : **fait** (T-305, 2026-12-02). Pose de l'animal attrapé : **faite** (2026-12-05, `Enclos.ajouter`). Sac à dos, pose, vente : faits (2026-12-05 et 2026-12-09). Revenus versés chaque seconde et hors ligne : service `Revenus` (2026-12-09, `Revenus.parSeconde`, `plafondHorsLigne`) ([[Enclos]]). Pour les autres services : `Enclos.numero`, `niveau`, `places`, `sol`, `ajouter` |
| Chaussures | Achat et port des paires au stand de son enclos : **fait** (T-306, partie chaussures, 2026-12-02). Contrôleur client `Chaussures` : stands des autres enclos masqués, écran `EcranChaussures` ouvert sur l'anneau. Pour les autres services : `Chaussures.portee`, `numero` (pour le tirage, T-304) |
| Boutique | Charges (les chaussures ont leur service, les améliorations d'enclos se font au panneau, service Enclos). Le service hérité `Boutique` ne gère plus que propulseur, tenue et matériel |
| Index | Pages et bonus |
| Monetisation | Passes, produits, reçus, chance du serveur, règles par pays. Base : le service `Achats` écrit par Loucas pour l'ancien jeu (reçus notés, confirmés après sauvegarde), pas encore envoyé ([[Ancien jeu]]) |

Côté client : Hud, Saut (jauge, vol, caméra), Squat, Revelation, Enclos, Boutique, Index, Audio, Ambiance (boucle du biome sous le joueur, réglée dans `Config/Ambiance`), Effets.

## Code hérité de l'ancien jeu

Trié à T-300 (2026-12-01, P2). Les modules retirés sont partis du dépôt (on les retrouve dans l'historique git et sous l'étiquette `ancien-jeu`). Les autres restent en place pour être adaptés ou réécrits par les tâches de la phase 3. Le jeu se lance sans erreur de script dans la copie.

| Module | Sort |
| --- | --- |
| `Util/Map`, `Util/Nombres`, `Util/Effets`, `Remotes` | Garder (`Util/Apparence`, des compagnons, retiré à T-309) |
| Contrôleurs `Audio`, `Effets`, `DecorAnime` | Garder, adapter |
| Service `Donnees` | Remplacé à T-301 par le code du jeu terminé ([[Sauvegarde]]) ; ProfileStore et Wally ne servent plus |
| Service `Boutique` (ancien catalogue d'équipement) | **Retiré à T-309** ; chaussures (service `Chaussures`), cage (`Squats`) et enclos (`Enclos`) ont leurs propres services |
| Services `Compagnons`, `Oeufs` ; contrôleur `Compagnons` ; `Config/Compagnons`, `Config/Oeufs` | **Retirés à T-309** (le service `Index` est gardé pour le nouvel index, sans ses pages d'œufs) |
| Service `Entrainement`, contrôleur `Rythme`, `Config/Equipement`, `Config/Mondes`, `Config/Stats` | **Retirés à T-309** (squats : service `Squats`) ; service `Personnage` gardé. Service `Stats` retiré à T-303 |
| Service et contrôleur `Saut` | Réécrire : jauge et vol calculé |
| Services `Anneaux`, `Paliers`, `Recompenses` ; contrôleurs `Paliers`, `Recompenses`, `Cadeau`, `TableauQuetes`, `BoutiqueProvisoire` ; `Config/Paliers`, `Config/Recompenses` | **Retirés à T-300**, avec leurs appels (garde de la boutique et des œufs, boosts, quêtes comptées), l'invite du magasin, 9 événements réseau et leurs textes |
| Contrôleur `Hud` | Réduit à T-303 aux messages `Notif` et aux « +1 » d'entraînement (écran `HudMessages`) ; à refaire avec le HUD (T-307) |
| `Config/*` | Réécrire avec les valeurs du nouveau jeu |

Profil repris à zéro à T-301 (nouveau magasin, version 1) ; **version 2 à T-309** (2026-12-10) : la migration retire `stats`, `equipement`, `compagnons`, `gemmes`, `oeufsOuverts` et les pages d'œufs de l'index. Il ne reste plus de code de l'ancien jeu dans `src/` ; l'ancien monde (`Workspace.Mondes`) et ses assets sont encore dans la place, sans code. Chaque tâche ajoute ses clés au modèle ([[Sauvegarde]]).

## Règles

1. **Le serveur décide.** Distance, sous-zone, tirage, achats, revenus : tout est calculé côté serveur. Le client envoie des intentions et affiche des résultats.
2. **Tout nombre d'équilibrage est dans `Config/`.**
3. **La map se décrit par des tags et des attributs** ([[Contrats]]) : on ajoute une zone sans toucher au code.
4. **L'interface est construite dans Studio**, le code s'y branche par les noms fixés dans [[Contrats]].
5. **Un seul point d'entrée réseau** : `Remotes.luau`. Chaque événement venant du client est vérifié (types, bornes) et limité en fréquence.
6. **Identifiants stables.** Espèces, chaussures, charges : un identifiant texte qui ne change jamais. Les sauvegardes ne stockent que ces identifiants.
7. **Textes centralisés** dans `Config/Textes`, pour la traduction ([[Lancement]]).

## Données d'un joueur (forme visée)

```
version, pieces, squat {niveau, sueur, cage}, puissanceChoisie, chaussures {possede, porte},
animaux = [{id, espece, mutation, taille, verrou, dansEnclos}], placesEnclos, traineesIndex,
index {zone = {espece = true}}, passes, recusTraites, reglages,
statistiques, derniereConnexion
```

`captures` (2026-12-09) : nombre de captures du joueur depuis toujours, pour les captures garanties du début (`Config/Animaux.DEBUT`) ; absent = 0, écrit par le service `Capture`. `animaux` est en place (T-304, T-305) : liste de `{ espece, mutation, taille, dansEnclos, x, z, garde }` (`garde` : cadenas, l'animal ne se vend pas) ; le revenu se recalcule (`Capture.revenu`). `chaussures` est en place (T-306) : `possede[id] = true`, `porte = id`, paire de départ offerte par le modèle de profil.

Les achats en Robux ne sont confirmés qu'après une sauvegarde réussie (`Donnees.sauvegarderAsync`, [[Monétisation]]).

## Tests

- Selene et StyLua à chaque tâche de code.
- **Tests du serveur** (H-037, 2026-12-26) : `lune run outils/tests/lancer`, depuis la racine, après tout changement dans `src/server` ou `src/shared` (1 min 20 ; un mot en plus filtre : `lune run outils/tests/lancer achats`). Le vrai code tourne dans un faux Roblox (`outils/tests/monde.luau`) : temps simulé, plusieurs serveurs, pannes du DataStore, suivi de la mémoire. Rien ne touche aux vraies sauvegardes. Un test par comportement dans `outils/tests/cas/` : sauvegarde, achats, enclos, progression, mémoire, parties au hasard. Pas couverts : écrans, animations, vraie map, réseau réel.
- Dans la place, les signaux sont **différés** et la dernière connexion est appelée d'abord (mesuré le 2026-12-25). Un service qui lit le profil au départ d'un joueur passe par `Donnees.auDepart(fn)`, pas par `PlayerRemoving`.
- Test en jeu par le MCP Roblox Studio : lancer une partie, lire la sortie.
- Simulation d'équilibrage ([[Économie]]).
- Avant publication : une partie complète avec un compte neuf, sur téléphone ([[Lancement]]).
