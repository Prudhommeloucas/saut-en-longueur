# Poste 1

Journal du Poste 1. Seul ce poste modifie ce fichier. Les tâches se choisissent et se cochent dans [[Tâches]], après réservation ([[Travailler à plusieurs]]).

Titulaire : KHALDI (chef de projet)

Envies : à compléter (ce que j'aime faire en priorité ; Claude s'en sert pour proposer des tâches, sans limiter le choix)

## Journal

Une ligne par session : date, tâche, ce qui a été fait, ce qui reste.

- 2026-11-11 — Conception approfondie, documentation et plan écrits. Rokit, Blender et l'extension Rojo sont présents ; Rojo, Selene, StyLua et Wally restent à installer, les MCP à brancher sur le terminal (T-001).
- 2026-11-11 — Fin des domaines réservés : tout le monde peut coder et construire ; les tâches se réservent dans `Suivi/En cours/` et se cochent dans [[Tâches]].
- 2026-12-01 — T-001 : nouveau jeu conçu à part (sauter pour attraper des animaux, d'après deux jeux de référence) : notes de conception et de réalisation réécrites, mécaniques des références étudiées, 14 captures dans `inspiration/`. Corrections : 8 animaux par zone (3, 2, 3), 5 enclos, serveurs de 5 joueurs.
- 2026-12-01 — T-006 : fusion du nouveau jeu dans ce dépôt. Étiquette `ancien-jeu` sur le dernier état de l'ancien jeu ; conception remplacée ; repris : code, 5 animations, effets, 3 sons, icônes et cadres, 11 passes et 15 produits (à renommer), groupe et place, organisation d'équipe, outils ; systèmes de l'ancien jeu passés en 7 idées `plus tard` ; modèles Blender archivés (jeu en cubes). Détail dans [[Ancien jeu]]. Demande à P2 pour le prévenir et récupérer son code non envoyé. Reste : T-003 (Poste 1), T-007 (ranger l'ancien jeu dans la place), puis T-101.
- 2026-12-01 — T-003 : installation du PC fixe vérifiée (Rokit, Rojo, Selene, StyLua, Wally, MCP Studio et Blender), extension MCP Blender mise à jour, déclencheur `git pull` en début de session ajouté. Attention : Studio ouvre facilement l'ancienne place (n° 81561208601889) ; la bonne s'ouvre par l'accueil de Studio → OGC Studio → Expériences. Reste : copie personnelle de la place du groupe dans `copies/`.
- 2026-12-01 — T-101 : 10 biomes fixés (plaine, désert, banquise, volcan, nuages, bonbons, orage, cristaux, lune, galaxie), chacun avec sa colorimétrie et ses modèles de détail, sols en damier à studs (D-21). Phase 6 étendue aux zones 2 à 10. Suite : T-201, plan de la map.
- 2026-12-01 — T-201 : plan de la map validé (planche Claude Design ; spawn de KHALDI, un stand de chaussures par enclos, sous-zones de 60, D-22), relevé dans `assets/plans/Plan de la map.md`. T-202 réservée : script `assets/plans/map.luau`.
- 2026-12-01 — T-202 : map en blocs construite dans la place partagée (`Workspace.Map`, décalée de Z + 1000), puis refaite selon KHALDI : damier de 4 studs par texture (sols et murs), biomes naturels (D-23), spawn surélevé de 22, murs en deux étages, couloir en escalier de −3 par sous-zone, bandes blanc sablé, herbe en relief. Reste : promenade en jeu, puis T-007.
- 2026-12-02 — T-202 : palette du spawn relevée sur les captures de `inspiration/` et appliquée à la map (plaine, enclos, stands, portiques, aire de saut), map reconstruite dans la place partagée (2074 Parts). Palette écrite dans [[Direction artistique]].
- 2026-12-02 — T-202 (version 3, demandes de KHALDI) : spawn en pastel, studs en texture sur les deux tons du damier (`studs`, publiée), murs en deux étages de 45, herbe qui déborde d'un demi-stud, une marche de 9 par zone, murs du spawn baissés à la hauteur de la zone 1 et raccordés au couloir. Map reconstruite (1962 Parts).
- 2026-12-02 — T-202 (version 4, demandes de KHALDI) : aire de saut raccourcie à 10 par KHALDI, couloir décalé en X 190 ; couleurs revives, puis plus claquantes (proches du relevé), herbe du spawn et des murs plus vive, damier plus contrasté ; studs en texture sur l'herbe en relief des murs ; marches de 2 par zone. Map reconstruite (1954 Parts).
- 2026-12-02 — T-202 (version 5, d'après les retouches de KHALDI dans Studio) : étage du haut des murs reculé de 24 sur toute la map (corniche d'herbe large), point d'apparition centré en Z 200 et posé sur `RetourSpawn`. Map reconstruite (1988 Parts). À voir : `Workspace.PointApparition` (SpawnLocation de l'ancien jeu, `Monde` = 1) est posé sur le spawn de la nouvelle map, à ranger avec T-007.
- 2026-12-02 — T-202 (version 6, demande de KHALDI) : spawn réduit de 180 × 400 à 150 × 300 (largeur réduite plus que la longueur) ; enclos de 60 × 52 resserrés, postes, stands, point d'apparition et stand de vente replacés, couloir recentré (Z 110 → 190, début en X 160). Taille du spawn et des enclos réglables en tête de `map.luau`. Map reconstruite (1898 Parts).
