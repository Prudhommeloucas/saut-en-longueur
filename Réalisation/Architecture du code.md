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
    Util/            Map (objets de la map par leurs tags), Nombres (grands nombres), Effets
    Remotes.luau     liste unique des événements réseau
  server/            -> ServerScriptService.Server
    Services/        un module par système
  client/            -> StarterPlayer.StarterPlayerScripts.Client
    Controleurs/     un module par système côté joueur
```

Chaque service ou contrôleur expose `demarrer()`, appelé par `init` dans l'ordre de sa liste.

## Services visés

| Service | Rôle |
| --- | --- |
| Donnees | Chargement, sauvegarde, migrations. **Repris du jeu déjà terminé de l'utilisateur** |
| Squat | Postes, répétitions, bonus, niveaux, charges ([[Entraînement]]) |
| Saut | Puissance choisie, bonus de jauge, distance, sous-zone d'atterrissage, retour au spawn ([[Saut]]) |
| Capture | Tirage de l'espèce, de la mutation et de la taille ([[Animaux]]) |
| Enclos | Attribution des cinq enclos, sac à dos, pose dans l'enclos, places, revenus, hors ligne, vente ([[Enclos]]) |
| Boutique | Chaussures, charges, agrandissements |
| Index | Pages et bonus |
| Monetisation | Passes, produits, reçus, chance du serveur, règles par pays. Base : le service `Achats` écrit par Loucas pour l'ancien jeu (reçus notés, confirmés après sauvegarde), pas encore envoyé ([[Ancien jeu]]) |

Côté client : Hud, Saut (jauge, vol, caméra), Squat, Revelation, Enclos, Boutique, Index, Audio, Effets.

## Code hérité de l'ancien jeu

Gardé dans `src/` pour être trié module par module au début de la phase de code. Proposition, à vérifier en lisant chaque module :

| Module | Sort proposé |
| --- | --- |
| `Util/Map`, `Util/Nombres`, `Util/Effets`, `Util/Apparence`, `Remotes` | Garder |
| Contrôleurs `Audio`, `Effets`, `DecorAnime` | Garder, adapter |
| Service `Donnees` | Garder (ProfileStore, testé le 2026-11-15) ou remplacer par le code du jeu terminé : choix à T-301 |
| Service `Boutique` | Réécrire : chaussures, charges, agrandissements |
| Services `Compagnons`, `Oeufs`, `Index` ; contrôleurs `Compagnons`, `EcranCompagnons`, `EcranEclosion`, `EcranOeuf` | Adapter : animaux, tirage, révélation, index |
| Services `Entrainement`, `Stats`, `Personnage` ; contrôleur `Rythme` | Adapter : squats, niveaux, pastille de bonus |
| Service et contrôleur `Saut` | Réécrire : jauge et vol calculé |
| `Anneaux`, `Paliers`, `Recompenses`, `Cadeau`, `TableauQuetes`, `BoutiqueProvisoire`, `Hud` | Retirer |
| `Config/*` | Réécrire avec les valeurs du nouveau jeu |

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
version, pieces, squat {niveau, xp, charge}, puissanceChoisie, chaussures {possedees, portee},
animaux = [{id, espece, mutation, taille, verrou, dansEnclos}], placesEnclos, traineesIndex,
index {zone = {espece = true}}, passes, recusTraites, reglages,
statistiques, derniereConnexion
```

Les achats en Robux ne sont confirmés qu'après une sauvegarde réussie ([[Monétisation]]).

## Tests

- Selene et StyLua à chaque tâche de code.
- Test en jeu par le MCP Roblox Studio : lancer une partie, lire la sortie.
- Simulation d'équilibrage ([[Économie]]).
- Avant publication : une partie complète avec un compte neuf, sur téléphone ([[Lancement]]).
