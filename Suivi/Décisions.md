# Décisions

Décisions prises, et questions encore ouvertes. N'importe quel poste peut écrire une décision prise par l'équipe. Voir [[Projet]].

## Prises

| N° | Date | Décision |
| --- | --- | --- |
| D-01 | 2026-12-01 | ~~Le projet est mené seul.~~ Remplacée le jour même par D-13 : le projet se fait en équipe ([[Équipe]]), avec réservation des tâches ([[Travailler à plusieurs]]). |
| D-02 | 2026-12-01 | Le jeu reprend les mécaniques de *Throw Food For Animals* et *Shoot Arrows For Animals*, et la structure de leur map : couloir en ligne droite, enclos côte à côte perpendiculaires au couloir, grands murs autour du spawn, biome plaine pour le spawn et la zone 1. On ne copie ni leurs visuels, ni leur HUD, ni leurs noms, animaux ou textes ([[Référence]]). |
| D-03 | 2026-12-01 | On ne lance pas un objet : c'est le joueur qui saute, avec la même jauge. Les chaussures remplacent la nourriture et les arcs ; les squats près de l'enclos remplacent la barre de traction. |
| D-04 | 2026-12-01 | Chaque zone est découpée en trois sous-zones ; chaque sous-zone donne des animaux plus rares que la précédente ([[Map]], [[Animaux]]). |
| D-05 | 2026-12-01 | Style : cubes très simples et texture de studs pour la map, les animaux et les objets. Priorité de finition : les effets visuels des animaux, et surtout les sons ([[Direction artistique]]). Le style du HUD sera défini plus tard. Confirmé à la fusion (D-13) : les modèles Blender de l'ancien jeu ne sont pas repris. |
| D-06 | 2026-12-01 | La sauvegarde et ce qui ne touche pas directement au gameplay pourront être repris du jeu déjà terminé de l'utilisateur (accès à donner au début de la phase de code). La sauvegarde ProfileStore de l'ancien jeu, déjà testée, est l'autre option : choix à T-301. |
| D-07 | 2026-12-01 | Pas de code tant que la conception n'est pas fixée. Aucune installation ni configuration sur le portable du Poste 1. |
| D-08 | 2026-12-01 | Huit animaux par zone : 3 dans la sous-zone 1, 2 dans la sous-zone 2, 3 dans la sous-zone 3 ([[Animaux]]). |
| D-09 | 2026-12-01 | Cinq enclos au spawn, un par joueur : serveurs de 5 joueurs ([[Enclos]]). |
| D-10 | 2026-12-01 | Le HUD reprend la position et la forme des éléments des captures de `inspiration/`. Toutes les illustrations (icônes, images d'œufs, rendus) sont faites par nous ([[HUD]]). |
| D-11 | 2026-12-01 | ~~Pas de dépôt git pour l'instant.~~ Remplacée par D-13 : le projet vit dans le dépôt git partagé `Prudhommeloucas/saut-en-longueur`. La copie locale `saut_base_origine_2026-12-01` et le dossier de travail `saut` du Poste 1 ne servent plus. |
| D-12 | 2026-12-01 | Le jeu vit dans l'expérience du groupe **OGC Studio** (univers 10776959601), celle de l'ancien jeu, avec sa place partagée en Team Create ([[Lancement]]). L'expérience créée seule dans Studio le 2026-12-01 n'est pas utilisée. |
| D-13 | 2026-12-01 | **Fusion avec l'ancien jeu.** La conception du nouveau jeu (squats, saut, capture d'animaux, enclos) remplace celle du jeu du stade. On garde de l'ancien tout ce qui sert : code, animations, effets, sons, icônes, passes et produits, groupe et place, organisation de l'équipe. Ses systèmes hors du nouveau jeu deviennent des idées pour après la sortie. Tout le reste est conservé sous l'étiquette git `ancien-jeu` ([[Ancien jeu]]). Décision du Poste 1, chef de projet. |
| D-14 | 2026-12-01 | Les passes et produits déjà créés sur le Creator Hub sont renommés pour le nouveau jeu plutôt que recréés ([[Registre des produits]]). |
| D-15 | 2026-11-15 | Revenus du groupe répartis en parts égales entre les trois (décision de l'ancien projet, reprise telle quelle). |

## Questions ouvertes

| Question | Proposition |
| --- | --- |
| Nom public du jeu | À choisir |
| Retour au spawn après un saut : téléportation automatique, fondu, bouton ? | Téléportation automatique après la révélation |
| Biomes et ordre des zones | Plaine, forêt, désert, banquise, volcan ([[Map]]) |
| Noms des raretés, mutations et tailles | Ceux proposés dans [[Animaux]] |
| Places de l'enclos au départ | 10, puis + 2 par agrandissement ([[Enclos]]) |
| Sauvegarde : celle du jeu terminé de l'utilisateur, ou ProfileStore déjà en place ? | À trancher à T-301 ([[Architecture du code]]) |
