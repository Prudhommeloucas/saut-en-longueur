# Ancien jeu

Le 2026-12-01, le jeu du stade (saut d'adresse, compagnons, mondes) a été remplacé par le jeu actuel (squats, saut, capture d'animaux, enclos : [[Projet]]). Le travail fait pour l'ancien jeu, en grande partie par Loucas (P2), **n'a pas été jeté** : ce qui sert le nouveau jeu est repris, le reste est gardé intact dans git. Voir [[Décisions]] (D-13).

## Rien n'est perdu

Le dernier état complet de l'ancien jeu porte l'étiquette git **`ancien-jeu`** : notes, code, modèles Blender, planches, rendus, plans de construction, captures, tableur.

```
git show "ancien-jeu:Conception/Compagnons.md"             # lire une ancienne note
git checkout ancien-jeu -- assets/modeles/source/salle_cage.blend   # récupérer un fichier
git ls-tree -r --name-only ancien-jeu                         # tout lister
```

Dans Studio, l'ancien jeu est rangé dans `ServerStorage.AncienJeu` (T-007, 2026-12-07, P2), rien n'est supprimé : `Mondes` (l'ancien monde, venu du Workspace) et `Equipement` (anciennes chaussures et propulseurs, venus de `ReplicatedStorage.Assets`). Le code hérité retiré (T-309), `Assets.Compagnons`, `Assets.Oeufs` et `Assets.Versions` ont rejoint `ServerStorage.AncienJeu.Assets`, et l'ancien point d'apparition `PointApparition` (qui faisait apparaître le joueur sur le mur près de l'aire de saut) est dans `ServerStorage.AncienJeu` (2026-12-10, P2) : le seul `SpawnLocation` du Workspace est `Map.Spawn.Spawn`. Restent aussi, repris : `Assets.Animations`, `Assets.Effets`. Les animations de l'ancien jeu non reprises (`vol_propulseur`, `reception_ratee`, mascotte) sont dans `ServerStorage.AncienJeu.Animations` (T-407, 2026-12-10). `ServerStorage.Modeles` (anciens blocs de construction) n'a pas été déplacé.

## Repris dans le nouveau jeu

| Quoi | Où maintenant | Pour quoi |
| --- | --- | --- |
| Tout le code (`src/`) : sauvegarde ProfileStore testée, compagnons, œufs, index, entraînement, saut, effets, décor animé | `src/`, inchangé | Tri à T-300 : squats, capture, index, révélation ([[Architecture du code]]) |
| 5 animations publiées sous le groupe | [[Registre des animations]] | Élan, appel, vol, atterrissage, révélation |
| Effets du saut : sable, confettis, appel parfait, aura, traînée | `ReplicatedStorage.Assets.Effets` dans la place ; script `outils/studio/effets_t111.luau` | Vol, capture, révélation ([[Effets visuels]]) |
| 3 sons : pièces, fanfare, impact | [[Registre des sons]] | Revenus, révélation, atterrissage |
| 26 icônes d'interface (SVG et PNG) | `assets/images/icones/` | HUD, boutique, sac à dos ([[Images]]) |
| 5 cadres de rareté et leur script | `assets/images/interface/cadres_rarete/` | Cases de l'index et du sac à dos (2 raretés à ajouter) |
| 11 passes et 15 produits créés sur le Creator Hub, avec leurs icônes | [[Registre des produits]], `assets/images/vitrine/` | Renommés pour le nouveau jeu au lieu d'être recréés (T-703) |
| Groupe OGC Studio, expérience, place partagée en Team Create, place Test | [[Lancement]] | Le nouveau jeu vit dans la même expérience |
| Organisation à plusieurs : postes, réservations, demandes, 5 skills, installation | `Équipe/`, `Suivi/`, `.claude/skills/` | Inchangée |
| Simulation, tableur, lanceur Blender | `outils/` | Équilibrage (T-104, T-308) |

## Gardé pour plus tard

Les systèmes de l'ancien jeu qui ne font pas partie du nouveau sont devenus des idées pour après la sortie, une par fichier dans `Idées/` (auteur Loucas, état `plus tard`) :

- [[Loucas - Quêtes et récompenses]] : quêtes, défis, connexion, cadeaux, roue, codes, boosts (code existant)
- [[Loucas - Rebirth et talents]] : monter de catégorie, médailles, arbre de talents
- [[Loucas - Classements et concours]] : classements, concours de serveur, vent favorable, amis
- [[Loucas - Zones à physique propre]] : vent, courants d'air, glace, faible gravité
- [[Loucas - Compagnon qui suit]] : le meilleur animal suit le joueur et saute avec lui (code existant)
- [[Loucas - Saut d'adresse]] : appel, réception et série de sauts parfaits (code existant)
- [[Loucas - Mascotte et décor animé]] : mascotte géante et décor qui fête les captures

## Archivé seulement

Avec le choix des cubes à studs pour tout le jeu ([[Direction artistique]], D-05), les modèles Blender ne sont pas repris : stade, ville, parc, lac, collines, podium, panthéon, mascotte Bondo, dirigeable, machines de la salle d'entraînement, stands, chaussures, propulseurs, tenues, 10 compagnons et 3 œufs, avec leurs planches Gemini et leurs 30 rendus d'icônes. Ils restent dans l'étiquette `ancien-jeu` et dans la place. Leurs formes peuvent servir de modèle pour les versions en cubes (la cage de squat pour le poste de squat, les stands pour le stand de chaussures et le stand de vente).

## Travail en cours au moment de la fusion

Les réservations de Loucas portaient sur des tâches de l'ancien plan. Elles ont été retirées de `Suivi/En cours/` et leur suite est reprise ainsi :

| Ancienne tâche | Ce qui était fait | Suite dans le nouveau plan |
| --- | --- | --- |
| T-012 Skills du projet | 5 skills écrits | Gardés ; à essayer sur chaque poste |
| T-211 Icônes | 26 icônes dessinées | Gardées ; import avec T-503 |
| T-306 Rendus des compagnons, cadres | 30 rendus, 5 cadres | Cadres gardés, rendus archivés |
| T-207 Tenues et stands | Modèles faits ; code du port des tenues **sur le poste de Loucas, pas envoyé** | Archivé (pas de tenues dans le nouveau jeu) |
| T-602 Passes, produits, reçus | Service `Achats` (reçus notés, confirmés après sauvegarde) **sur le poste de Loucas, pas envoyé** | Base de T-701 et T-702 : à envoyer sur une branche pour ne pas le perdre |
