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
| D-16 | 2026-12-01 | Nom public du jeu : **Go For It!** en anglais, **Lance-toi !** en français (choix de Loucas, P2). « Saut en longueur » reste le nom de travail et celui du dépôt. |
| D-17 | 2026-12-01 | Retour au spawn : **fondu automatique** après la révélation de l'animal (fondu au noir d'environ 0,5 s, téléportation à l'aire de saut, sans bouton) ([[Saut]]). Durée du fondu dans `Config`. |
| D-18 | 2026-12-01 | Les noms des raretés, mutations et tailles de [[Animaux]] sont fixés tels quels. Leurs chances et valeurs restent à régler (T-104, T-308). |
| D-19 | 2026-12-01 | Enclos : **10 places au départ, + 2 par agrandissement** ([[Enclos]]). Le prix des agrandissements se fixe à T-104. |
| D-20 | 2026-12-01 | Joueurs par serveur : 5, déjà fixé par D-09 (un enclos par joueur). |
| D-21 | 2026-12-01 | **10 zones au lancement** : plaine, désert, banquise, volcan, nuages, bonbons, orage, cristaux, lune, galaxie. Chacune a sa colorimétrie et beaucoup de modèles de détail ; sols et murs en damier à texture de studs ([[Map]]). Conséquences : 80 animaux et 10 secrets (T-102), 30 paires de chaussures (T-103), rythme à prévoir jusqu'à la zone 10 (T-104), zones 2 à 10 en phase 6. Choix de KHALDI (P1). |
| D-22 | 2026-12-01 | **Un stand de chaussures par enclos**, visible et utilisable par le seul propriétaire de l'enclos ; le stand de vente reste commun. **Sous-zones de même taille** : 60 studs chacune, 180 par zone ([[Map]]). Choix de KHALDI (P1). |
| D-23 | 2026-12-01 | **Biomes naturels, sans fantaisie** : plaine, désert, banquise, volcan, forêt, savane, jungle, marais, canyon, montagne (remplace la liste de D-21 à partir de la zone 5). Map : damier de 4 studs sur sols et murs, spawn surélevé de 22, murs en deux étages, couloir en escalier (−3 studs par sous-zone), bande blanc sablé au début de chaque sous-zone, herbe des sommets en relief ([[Map]]). Choix de KHALDI (P1). |
| D-24 | 2026-12-02 | **Sept niveaux d'enclos** : Bois I, II et III (10, 12, 14 places, enclos plus court qui s'allonge peu à peu), Fer (16, un peu plus grand), Or (18, taille maximale), Diamant (20), Rubis (22). + 2 places par amélioration, achetée au panneau en bois devant l'enclos ([[Enclos]]). Prix de départ dans `Config/Enclos`. Choix de KHALDI (P1). |
| D-25 | 2026-12-02 | **Sauvegarde du jeu terminé** (tranche D-06) : le service `Donnees` reprend le `DataService` du jeu terminé de KHALDI (verrou de session dans la valeur, `UpdateAsync`, file par joueur, autosauvegarde de 3 min, arrêt du serveur), à la place de ProfileStore. Nouveau magasin `SautEnLongueur_Joueurs` : les profils de test repartent de zéro ([[Sauvegarde]]). Choix de KHALDI (P1). |
| D-26 | 2026-12-02 | **Équilibrage et progression** (T-104, [[Progression]]) : une seule monnaie (pièces). La barre de squat se remplit de **sueur** ; chaque niveau donne **+ 1 de puissance** (1 stud), fixe, et demande 1,5 % de sueur de plus que le précédent. La **cage à squat** a 30 niveaux (un par sous-zone, × 2 de sueur chacun, les 16 charges de T-103 gardées et 14 ajoutées, matière de la cage changée tous les 5 niveaux). La **pastille** double la vitesse des répétitions pendant 2,5 s. Chaussures : 3 paires de retard ou plus, aucune capture. **Seize niveaux d'enclos** (10 à 40 places ; D-24 étendue). Prix × 3,3 par sous-zone (paires, cages), × 10 par niveau d'enclos ; revenus × 2,45 par sous-zone. Rythme : zone 2 en 9 min, zone 5 en 1 h 36, zone 10 en 27 h, fin en 40 à 60 h de jeu. Demandé par KHALDI (P1). |
| D-28 | 2026-12-03 | **20 zones au lancement** (remplace les 10 zones de D-21) : 60 sous-zones, 160 animaux et 20 secrets, **60 paires de chaussures et 60 niveaux de cage** (toujours un achat de chaque par sous-zone), plus de 5 000 niveaux de squat. Les tables et le rythme de D-26 sont à refaire (T-106) ; les pièces passent en NumberValue (au-delà de 10¹⁸, limite de l'IntValue). Couloir à allonger (T-204), zones 11 à 20 en phase 6 (T-611 à T-620). Choix de KHALDI (P1). |
| D-29 | 2026-12-03 | **Biomes** : naturels pour les zones 1 à 10 (D-23), **fantaisie permise pour les zones 11 à 20**. Liste à choisir à T-107 ([[Map]]). Choix de KHALDI (P1). |
| D-30 | 2026-12-03 | **Abréviations anglaises dans toutes les langues** : K, M, B, T, Qa, Qi… (remplace K, M, Md de [[Économie]] ; `Util/Nombres` adapté à T-309). Choix de KHALDI (P1). |
| D-31 | 2026-12-03 | **Code hérité retiré d'un coup** (T-309) : tout ce qui reste de l'ancien jeu (`Compagnons`, `Oeufs`, `Index`, `Stats`, `Boutique` propulseur et tenue, `Equipement`, `Mondes`, contrôleurs et événements réseau liés) ; sauvegarde en version 2, avec une migration qui retire `compagnons`, `equipement`, `gemmes`, `oeufsOuverts`. Index et HUD réécrits à neuf ([[Architecture du code]]). Choix de KHALDI (P1). |
| D-32 | 2026-12-03 | **Achats en Robux** : T-701 et T-702 partent du service `Achats` de Loucas (reçus notés, confirmés après sauvegarde), à envoyer sur le dépôt (demande du 2026-12-03 à P2). Choix de KHALDI (P1). |
| D-33 | 2026-12-03 | **Idées de Loucas** : seuls les **classements** sont retenus pour le lancement (T-504, record et revenu, stockés en logarithme) ; le reste de « Classements et concours » et les sept autres idées restent `plus tard`. Choix de KHALDI (P1). |

## Questions ouvertes

| Question | Proposition |
| --- | --- |
| Biomes des zones 11 à 20 (D-29, T-107) | Candidats de T-101 : nuages, bonbons, orage, cristaux, lune, galaxie ; à compléter jusqu'à dix |
| Niveaux d'enclos et clôtures pour 20 zones | À fixer par T-106 (aujourd'hui 16 niveaux prévus, 7 en jeu) |
| Effet du « Parfait ! » depuis D-27 (jauge fictive) | [[Animaux]], [[Économie]] et [[Progression]] donnent encore × 1,5 aux mutations et un bonus de distance : à corriger avec T-106 |
