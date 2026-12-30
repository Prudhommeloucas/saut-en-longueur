# Tâches

La liste commune : ce qui est fait (coché), ce qui reste, et à qui c'est assigné. N'importe qui prend n'importe quelle tâche, après l'avoir réservée dans `Suivi/En cours/` ([[Travailler à plusieurs]]). Le détail (dépendances, condition de fin) est dans [[Déroulé du développement]].

Claude coche, assigne et ajoute (`outils/equipe/equipe.ps1`) : `- [x] T-101 Biomes (2026-12-03, P1)`, `- [ ] T-802 Traduction (assignée : P3 par P1, 2026-12-16)`. À la main : garder ce format, ne modifier que la ligne de sa tâche, et laisser « Hors plan » à la fin.

## Phase 0 — Réorganisation

- [x] T-001 Réorganisation du projet (2026-12-01, P1)
- [x] T-002 Dépôt git partagé (2026-12-01, P1 ; dépôt de l'équipe `Prudhommeloucas/saut-en-longueur`)
- [x] T-003 Installation du Poste 1 (2026-12-01, P1 ; PC fixe : outils, MCP Studio et Blender, place du groupe ouverte)
- [x] T-003 Installation du Poste 2 (2026-11-17, P2 ; Rojo, Selene, StyLua, Wally, MCP Roblox Studio et Blender)
- [x] T-004 Expérience Roblox — Humain (2026-11-15, P2 ; groupe OGC Studio, numéros dans [[Lancement]])
- [x] T-005 Captures des références — Humain (2026-12-01, P1, dossier `inspiration/`)
- [x] T-006 Fusion avec l'ancien jeu (2026-12-01, P1 ; [[Ancien jeu]])
- [x] T-007 Ranger l'ancien jeu dans la place partagée — Monde (P2, 2026-12-07)

## Phase 1 — Conception chiffrée

- [x] T-101 Biomes et ordre des zones (2026-12-01, P1 ; 10 zones, D-21)
- [x] T-102 Liste des animaux (2026-12-01, P2)
- [x] T-103 Noms des chaussures et des charges (2026-12-01, P2)
- [x] T-104 Valeurs de départ (2026-12-02, P1 ; [[Progression]], D-26)
- [x] T-105 Questions ouvertes (2026-12-01, P2)
- [x] T-106 Équilibrage à 20 zones (2026-12-03, P1 ; [[Progression]], D-35)
- [x] T-107 Biomes des zones 11 à 20 (2026-12-05, P2 ; [[Map]], D-39)

## Phase 2 — Map en blocs

- [x] T-201 Plan de la map (2026-12-01, P1 ; planche Claude Design, relevé `assets/plans/Plan de la map.md`)
- [x] T-202 Map en blocs (2026-12-03, P1 ; dans la place partagée, cabanes des stands comprises ; couloir à allonger pour 20 zones)
- [x] T-203 Planche des animaux de la zone 1 (2026-12-01, P2)
- [x] T-204 Couloir allongé à 20 zones (2026-12-05, P2)

## Phase 3 — Cœur du jeu

- [x] T-300 Tri du code hérité (2026-12-01, P2)
- [x] T-301 Sauvegarde reprise du jeu terminé (2026-12-02, P1 ; [[Sauvegarde]])
- [x] T-302 Squats (répétitions, sueur, niveaux et sauvegarde, machine de son seul enclos, caméra fixe, barre de niveau et bouton Arrêter faits, P1, 2026-12-04 ; achat de la cage fait, P1, 2026-12-05 ; pastille et `VitesseSquat` faites, 2026-12-10, P1 ; charges laissées à T-409)
- [x] T-303 Saut (2026-12-03, P1 ; jauge à effet fictif D-27, ancien saut retiré ; animation « jauge » laissée à T-407)
- [x] T-304 Capture (2026-12-09, P1 ; tirage par le serveur fait le 2026-12-05 avec les chaussures, vérifié sur 100 000 tirages par cas)
- [x] T-305 Enclos (2026-12-09, P1 ; niveaux, clôtures, panneau d'amélioration et attribution le 2026-12-02 ; sac à dos, pose et retrait le 2026-12-05 ; vente, cadenas, revenus versés et hors ligne le 2026-12-09 ; « Poser les meilleurs » pas fait)
- [x] T-306 Boutique (partie chaussures faite, P1, 2026-12-02 : achat et port au stand ; charges = niveaux de cage, achat fait dans T-302, P1, 2026-12-05 ; places d'enclos par l'amélioration de l'enclos, T-305 ; vérifiée et close, P2, 2026-12-14)
- [x] T-307 Écrans provisoires (2026-12-14, P2 ; boucle complète jouée dans la copie par l’interface seule : squat, saut automatique, capture et révélation, pose, revenus, vente, index, boutique ; « Poser les meilleurs » branché)
- [x] T-308 Simulation et réglage (2026-12-15, P2 : joueur automatique, modèle recalé, sueur 4,5 et prix × 2,95, D-58 ; trou d'atterrissage avant 3-3 corrigé)
- [x] T-309 Retrait du code hérité et sauvegarde version 2 (2026-12-10, P2 ; ancien monde et assets encore dans la place, sans code)

## Phase 4 — Animaux, effets, sons

- [x] T-401 Modèles des animaux de la zone 1 (2026-12-01, P2)
- [x] T-402 Effets des raretés (2026-12-01, P2)
- [x] T-403 Effets des mutations et des tailles (2026-12-02, P2 ; + Émeraude et Diamant proposées)
- [x] T-404 Révélation (2026-12-09, P1 ; version courte « 1 in N », dernière retouche le 2026-12-07 ; l'annonce d'un secret ou d'un Titan à tout le serveur n'est pas faite, voir [[Effets visuels]])
- [x] T-405 Sons de capture et de révélation (2026-12-10, P2 ; cris des 180 espèces, sons de la révélation et des mutations ; l’annonce d’un secret à tout le serveur attend son effet)
- [x] T-406 Sons du saut, du squat, de l'interface, musique (sons de la jauge et du squat faits, P2, 2026-12-07 ; ambiance de la plaine et musique du spawn faites, P2, 2026-12-07 ; rafale des anneaux et retour au spawn faits, son de la pastille choisi, P2, 2026-12-09 ; appel de `SquatBonus` par la pastille fait, P1, 2026-12-10 ; interface et messages du serveur faits, P2, 2026-12-14)
- [x] T-407 Animations du joueur (2026-12-10, P2 ; jauge, réception et squat posés par le code par P1, appel et vol en jeu, objets rangés)
- [x] T-408 Mouvements des animaux (promenade dans l'enclos, P1, 2026-12-09 ; chute du ciel et saut de joie à l'arrivée, P2, 2026-12-10)
- [x] T-409 Charges et cages à squat (60 niveaux), clôtures des niveaux d'enclos manquants (charges et cages faites : vingt machines, trois charges, D-48, essayées en jeu et inscrites au registre, P1, 2026-12-11 ; clôtures Émeraude à Infini et niveaux d'enclos 8 à 26 en jeu, P2, 2026-12-15)
- [ ] T-410 Finir les animaux : anatomie naturelle et cohérente des 180 animaux (commencée, P1, 2026-12-10 : constructeur commun `assets/plans/animaux/00_outils.luau` et zone 1 refaite dans `zone_01.luau`, essais dans `Workspace.VitrineAnatomie`, studs sur toutes les faces sans face superposée visible ; zone 1 validée par KHALDI et posée dans `Assets.Animaux` le 2026-12-12, anciens modèles dans `ServerStorage.AnimauxAvantT410` ; zones 1 à 11 posées dans `Assets.Animaux` au 2026-12-12 (zone 11 : Dragon cerf-volant et Colosse de nuage à la place du Griffon et de la Baleine des nuages) ; reste : zones 12 à 20)

## Phase 5 — Interface

- [x] T-501 Style et maquettes (2026-12-15, P3 ; style Jackpot, D-57 : 13 écrans en téléphone, HUD, Vente et Chaussures en tablette, PC et console, planche Claude Design ; écrans à refaire à T-502)
- [x] T-502 Écrans dans Studio (HUD principal, barre du sac à dos, réglage de la puissance, écran des animaux, index, boutique et vente faits, P1, 2026-12-03) (2026-12-26, P2 ; bandeau de la révélation sur téléphone, onglet Limités, nom d'animal traduit ; place partagée à jour)
- [x] T-503 Icônes (six icônes du HUD principal faites, P1, 2026-12-03) (2026-12-25, P2 ; hud_fermer et hud_verrou en réserve : les écrans dessinent leur croix et leur cadenas)
- [x] T-504 Classements (2026-12-10, P2)

## Phase 6 — Contenu

- [x] T-601 Zone 2 (2026-12-10, P2, vérifiée : décor du biome fait, P1, 2026-12-02 ; animaux faits, P2, 2026-12-03 ; chaussures faites, P1, 2026-12-02 ; sons d'ambiance faits, P2, 2026-12-05)
- [x] T-602 Zone 3 (2026-12-10, P2, vérifiée : décor du biome fait, P1, 2026-12-02 ; animaux faits, P2, 2026-12-03 ; chaussures faites, P1, 2026-12-02 ; sons d'ambiance faits, P2, 2026-12-05)
- [x] T-603 Zone 4 (2026-12-10, P2, vérifiée : décor du biome fait, P1, 2026-12-02 ; animaux faits, P2, 2026-12-03 ; chaussures faites, P1, 2026-12-02 ; sons d'ambiance faits, P2, 2026-12-05)
- [x] T-604 Zone 5 (2026-12-10, P2, vérifiée : décor du biome fait, P1, 2026-12-02 ; animaux faits, P2, 2026-12-04 ; chaussures faites, P1, 2026-12-02, refaites pour la forêt, P2, 2026-12-10 ; sons d'ambiance faits, P2, 2026-12-05)
- [x] T-605 Zone 6 (2026-12-10, P2, vérifiée : décor du biome fait, P1, 2026-12-02 ; animaux faits, P2, 2026-12-04 ; sons d'ambiance faits, P2, 2026-12-05 ; chaussures faites, P2, 2026-12-07)
- [x] T-606 Zone 7 (2026-12-10, P2, vérifiée : décor du biome fait, P1, 2026-12-02 ; animaux faits, P2, 2026-12-04 ; sons d'ambiance faits, P2, 2026-12-05 ; chaussures faites, P2, 2026-12-07)
- [x] T-607 Zone 8 (2026-12-10, P2, vérifiée : décor du biome fait, P1, 2026-12-02 ; animaux faits, P2, 2026-12-04 ; sons d'ambiance faits, P2, 2026-12-05 ; chaussures faites, P2, 2026-12-07)
- [x] T-608 Zone 9 (2026-12-10, P2, vérifiée : décor du biome fait, P1, 2026-12-02 ; animaux faits, P2, 2026-12-04 ; sons d'ambiance faits, P2, 2026-12-05 ; chaussures faites, P2, 2026-12-07)
- [x] T-609 Zone 10 (2026-12-10, P2, vérifiée : décor du biome fait, P1, 2026-12-02 ; animaux faits, P2, 2026-12-04 ; sons d'ambiance faits, P2, 2026-12-05 ; chaussures faites, P2, 2026-12-07)
- [x] T-611 Zone 11 (2026-12-10, P2, vérifiée : décor du biome fait, P2, 2026-12-05 ; sons d'ambiance faits, P2, 2026-12-05 ; animaux modélisés, P2, 2026-12-07, ajoutés au jeu, P1, 2026-12-09 ; chaussures faites, P2, 2026-12-07)
- [x] T-612 Zone 12 (2026-12-10, P2, vérifiée : décor du biome fait, P2, 2026-12-05 ; sons d'ambiance faits, P2, 2026-12-05 ; animaux modélisés, P2, 2026-12-07, ajoutés au jeu, P1, 2026-12-09 ; chaussures faites, P2, 2026-12-07)
- [x] T-613 Zone 13 (2026-12-10, P2, vérifiée : décor du biome fait, P2, 2026-12-05 ; sons d'ambiance faits, P2, 2026-12-05 ; animaux modélisés, P2, 2026-12-07, ajoutés au jeu, P1, 2026-12-09 ; chaussures faites, P2, 2026-12-07)
- [x] T-614 Zone 14 (2026-12-10, P2, vérifiée : décor du biome fait, P2, 2026-12-05 ; sons d'ambiance faits, P2, 2026-12-05 ; animaux modélisés, P2, 2026-12-07, ajoutés au jeu, P1, 2026-12-09 ; chaussures faites, P2, 2026-12-07)
- [x] T-615 Zone 15 (2026-12-10, P2, vérifiée : décor du biome fait, P2, 2026-12-05 ; sons d'ambiance faits, P2, 2026-12-05 ; animaux modélisés, P2, 2026-12-07, ajoutés au jeu, P1, 2026-12-09 ; chaussures faites, P2, 2026-12-07)
- [x] T-616 Zone 16 (2026-12-10, P2, vérifiée : décor du biome fait, P2, 2026-12-05 ; sons d'ambiance faits, P2, 2026-12-05 ; animaux modélisés, P2, 2026-12-07, ajoutés au jeu, P1, 2026-12-09 ; chaussures faites, P2, 2026-12-07)
- [x] T-617 Zone 17 (2026-12-10, P2, vérifiée : décor du biome fait, P2, 2026-12-05 ; sons d'ambiance faits, P2, 2026-12-05 ; animaux modélisés, P2, 2026-12-07, ajoutés au jeu, P1, 2026-12-09 ; chaussures faites, P2, 2026-12-07)
- [x] T-618 Zone 18 (2026-12-10, P2, vérifiée : décor du biome fait, P2, 2026-12-05 ; sons d'ambiance faits, P2, 2026-12-05 ; animaux modélisés, P2, 2026-12-07, ajoutés au jeu, P1, 2026-12-09 ; chaussures faites, P2, 2026-12-07)
- [x] T-619 Zone 19 (2026-12-10, P2, vérifiée : décor du biome fait, P2, 2026-12-05 ; sons d'ambiance faits, P2, 2026-12-05 ; animaux modélisés, P2, 2026-12-07, ajoutés au jeu, P1, 2026-12-09 ; chaussures faites, P2, 2026-12-07)
- [x] T-620 Zone 20 (2026-12-10, P2, vérifiée : décor du biome fait, P2, 2026-12-05 ; sons d'ambiance faits, P2, 2026-12-05 ; animaux modélisés, P2, 2026-12-07, ajoutés au jeu, P1, 2026-12-09 ; chaussures faites, P2, 2026-12-07)
- [x] T-610 Rééquilibrage (sur les vingt zones) (2026-12-10, P2 ; D-45 : 25 premières minutes sans blocage, fin en 5 h 30, marche à 45)

## Phase 7 — Monétisation

- [x] T-701 Passes (service `Achats` et effets des six passes faits, bouton Auto du saut automatique, P2, 2026-12-10 ; reste : bouton « Acheter » de la boutique (P1), passes à renommer et mettre en vente à T-703) (2026-12-21, P2 ; achat par la fenêtre de Roblox non refait (boutons de la Boutique : H-003, P3) ; mise en vente : T-703)
- [x] T-702 Produits (avec le bouton « CADEAU ! » de la boutique : offrir un produit à un joueur du serveur, Monétisation) (2026-12-15, P2 ; serveur, offre « × 10 CHANCE », chances affichées et badge de la chance du serveur faits ; reste : boutons de la boutique et « CADEAU ! » (P1, demande du 2026-12-14), Monétisation et Contrats après la réservation de P1, vrai achat et cadeau de bout en bout à T-703)
- [x] T-703 Creator Hub — Humain (une fois les produits en vente : essayer un vrai achat de test et un cadeau à deux joueurs, reprise de T-702) (2026-12-21, P2 ; noms anglais laissés à la traduction automatique ; achat réel par la fenêtre de Roblox à essayer quand les boutons de la Boutique seront branchés (H-003))

## Phase 8 — Lancement

- [x] T-801 Premières minutes (plan et code en jeu, P2, 2026-12-15 : neuf étapes, flèches, entonnoir, voir [[Premières minutes]] ; reste : partie à la main avec un compte neuf, bulle habillée après T-502, les trois rappels) (2026-12-21, P2 ; partie à la main avec un compte neuf sur téléphone : à faire avec la liste de contrôle (T-804))
- [x] T-802 Traduction (2026-12-21, P2 ; traduction automatique des autres langues à activer sur le Creator Hub ; nom complet des animaux demandé à P3)
- [x] T-803 Vitrine (2026-12-21, P2 ; icône, miniatures et description FR/EN sur le Creator Hub ; miniature de révélation rare possible plus tard)
- [ ] T-804 Liste de contrôle et bêta
- [ ] T-805 Ouverture — Humain

## Hors plan

- [x] H-001 Suivi d'équipe (2026-12-16, P1 ; outils/equipe, D-59)
- [x] H-002 Boutique graduée 3 (2026-12-16, P1 ; reste : boutons d'achat et « CADEAU ! », demandes de P2 du 2026-12-10 et du 2026-12-14)
- [ ] H-003 Brancher les boutons d'achat et CADEAU ! de la Boutique (mode d'emploi : demandes de P2 à P1 du 2026-12-10 et du 2026-12-14) (assignée : P2 par P2, 2026-12-23)
- [x] H-004 Lueur rose sur la ligne de départ (2026-12-17, P3 ; posée dans la place partagée, version 448)
- [x] H-005 Lueur de départ blanche et droite, devant l'aire de saut (2026-12-17, P3 ; posée dans la place partagée, version 449)
- [x] H-006 Lueur de départ limitée à l'aire de saut (2026-12-17, P3 ; posée dans la place partagée, version 450)
- [x] H-007 Lueur de départ encore plus basse (2026-12-17, P3 ; posée dans la place partagée, version 451)
- [x] H-008 Lueur de départ à 3 studs (2026-12-17, P3 ; posée dans la place partagée, version 452)
- [x] H-009 Lueur de départ un peu plus haute, moins dense, sur la ligne (2026-12-17, P3 ; posée dans la place partagée, version 453)
- [x] H-010 Lueur de départ collée au sol, un peu plus grande (2026-12-17, P3 ; posée dans la place partagée, version 454)
- [x] H-011 Ciel de coucher de soleil (2026-12-17, P3 ; posé dans la place partagée, version 458)
- [x] H-012 Soleil plus doux, rayons apaisés, ciel plus visible (2026-12-17, P3 ; posé dans la place partagée, version 459)
- [x] H-013 Ciel bleu jusqu'à l'horizon, rayons visibles, moins d'orange (2026-12-17, P3 ; posé dans la place partagée, version 460)
- [x] H-014 Ciel au plus près de la capture : soleil sur l'horizon, grands rayons (2026-12-17, P3 ; posé dans la place partagée, version 461)
- [x] H-015 Fond du ciel : image de Mathieu (2026-12-17, P3 ; posé dans la place partagée, version 463)
- [x] H-016 Icônes et textes des passes et produits pour le Creator Hub (préparation de T-703) (2026-12-17, P2 ; 22 icônes et textes FR/EN dans assets/images/vitrine/creator_hub/ ; rien mis en ligne)
- [x] H-017 Animaux des enclos plus vivants : queue souple, ailes, oreilles et autres mouvements (2026-12-17, P1 ; reste : essai sur telephone)
- [x] H-018 Zones du couloir de plus en plus grandes (largeur et hauteur, × 4 en zone 20) (2026-12-17, P1)
- [x] H-019 Trajectoire du saut plus basse (2026-12-17, P1)
- [x] H-020 Zones du couloir plus longues et moins larges (suite de H-018) (2026-12-17, P1)
- [x] H-021 Passe Pièces × 2 renommé Argent × 2 en jeu, comme sur le Creator Hub (2026-12-21, P2)
- [x] H-022 Déco du spawn : arbres, buissons, fleurs et rochers sur les corniches, le haut des murs et le sol libre (2026-12-22, P3)
- [x] H-023 Optimisation du jeu hors animaux : textures des faces cachées, ombres des pièces fines, effets de mutation regroupés (2026-12-22, P3 ; animaux et vitrines de P1 laissés)
- [x] H-024 Creuser l'intérieur des animaux sans que ça se voie, moitié P3 moitié P1 (KHALDI) (2026-12-22, P3 ; abandonné : 1 % de pièces cachées, rien retiré, outil `assets/plans/creuser_animaux.luau` gardé)
- [x] H-025 Animaux de l'enclos figés hors de l'écran de chaque joueur (promenade) (2026-12-22, P3)
- [x] H-026 Deux panneaux de classement au spawn : temps de jeu et Robux dépensés (2026-12-22, P3 ; testé dans la place partagée (scripts posés à la main, somme de contrôle vérifiée) ; achats Robux non testés par un vrai achat)
- [x] H-027 Panneaux de classement du mur est recentrés vers l'ouverture et plus espacés (2026-12-22, P3)
- [x] H-028 Retours du premier essai sur téléphone : vente de l'enclos, cage pendant les squats, bandes noires, HUD sous les pouces (2026-12-22, P2 ; Essayé en émulation iPhone 17 Pro ; reste à essayer sur un vrai téléphone après publication)
- [x] H-029 Écran des chaussures : une seule rangée continue de 60 paires, fond du monde derrière chaque image, sans onglets ni flèches (2026-12-23, P2 ; Place partagée synchronisée ; pas encore publié ; reste à essayer à la manette et sur un vrai téléphone ; HUD.md (à P3) à mettre à jour)
- [x] H-030 Enclos pleins plus légers : images par seconde au spawn avec cinq enclos remplis (2026-12-23, P2 ; Mesuré dans Studio sur PC ; place partagée pas encore synchronisée ; reste à mesurer sur un vrai téléphone)
- [x] H-031 Bouton Auto caché quand une fenêtre est ouverte (il couvrait les croix de fermeture) (2026-12-23, P2 ; publiée en version 547)
- [x] H-032 Accents en majuscules dans la bannière de zone pendant le saut (2026-12-23, P2 ; publiée en version 548)
- [x] H-033 Défauts d'écran : gain à la vente, accents en majuscules, Galaxie lisible, petits boutons au doigt (2026-12-23, P2 ; publiée en version 551 ; reste à essayer sur un vrai téléphone)
- [x] H-034 Annonce de capture visible après le saut et la révélation, places du passe Grand enclos dans le message (2026-12-23, P2 ; publiée en version 552)
- [x] H-035 Manette : B ferme chaque écran, un bouton sélectionné à l'ouverture (2026-12-23, P2 ; publiée en version 554)
- [x] H-036 Flèches du guide des débutants : les chevrons au sol pointent vers la cible (2026-12-23, P2 ; publiée en version 554)
- [x] H-037 Tests automatiques du serveur : sauvegarde, mémoire, achats, enclos, et correction des défauts trouvés (2026-12-26, P1 ; pas essayés dans Studio : cadeau, départ en plein saut)
- [x] H-038 Robux dépensés : ignorer les achats de test des passes (2026-12-26, P1 ; vrai achat de test à faire par H-003)
- [x] H-039 Son de lave du Volcan et des Enfers de lave remplacé, refusé par Roblox (2026-12-26, P2 ; publiée en version 561)
- [x] H-040 Volume des huit ambiances de zone trop faibles (2026-12-26, P2 ; Version 563 publiée, écoutée et validée par Loucas.)
- [x] H-041 Chute du joueur à l'atterrissage (2026-12-26, P2 ; confirmé par Loucas sur téléphone, version 564)
- [x] H-042 Guide des débutants refait pour le téléphone : bulle, textes, anneaux (2026-12-26, P2 ; confirmé par Loucas sur téléphone, version 564)
- [x] H-043 Textures travaillées pour les sept mutations des animaux (2026-12-26, P1 ; Reste : essai sur un vrai telephone avec un enclos plein d'animaux a mutation (reduire les debits dans assets/plans/vfx_mutations.luau si ca saccade). Pas encore publie.)
- [x] H-044 Flexion et décollage du saut refaits : nouvelle animation et effets plus travaillés (2026-12-26, P1 ; Pas essayé : vrai téléphone, vue d'un second joueur.)
- [x] H-045 Animation du personnage en vol, au passage des anneaux et à l'atterrissage (2026-12-26, P1 ; Pas essayé : vrai téléphone, vue d'un second joueur)
- [x] H-046 Manette : barre de puissance et panneau des chances du saut chanceux (2026-12-26, P2 ; touches simulees seulement, place partagee a synchroniser apres H-045)
- [x] H-047 Cinq libellés identiques à la référence reformulés (2026-12-26, P2 ; place partagée à synchroniser par Rojo avant la publication, en attente de KHALDI)
- [ ] H-048 Cabanes de vente et de chaussures refaites à notre façon (assignée : P2 par P2, 2026-12-27)
- [x] H-049 Manette : poser un animal, ouvrir les menus, consignes adaptées (2026-12-28, P2 ; touches simulées seulement, vraie manette à essayer ; place partagée pas synchronisée, console toujours désactivée)
- [x] H-050 Décor des murs du couloir : cascades, lianes, grottes, incrustations et oiseaux (2026-12-28, P3 ; pas d'arche entre les zones (choix de Mathieu) ; allègement H-023 non relancé : rien à retirer sur ces pièces)
- [x] H-051 Navigation à la manette par le pavé tactile, un seul raccourci (triangle) (2026-12-28, P2 ; vraie manette à essayer (flèches et croix pas simulables) ; place partagée pas synchronisée, console désactivée)
- [x] H-052 Météo par biome : flocons, braises, feuilles, sable, pluie, étoiles filantes autour du joueur (2026-12-28, P3 ; Contrôleur client Meteo et Config/Meteo ; 20 biomes réglés ; essayé dans une partie de test (neige, braises, pluie, galaxie))
- [x] H-053 Spawn plus vivant : fontaine, papillons, lanternes, herbe et nuages (2026-12-28, P2 ; posé dans la place partagée ; sons et vrai téléphone à faire, pas publié)
- [x] H-054 Surprises à repérer en vol dans le couloir (2026-12-28, P2 ; posé dans la place partagée ; sons et vrai téléphone à faire, pas publié)
- [x] H-055 Lueur de la Boutique restée seule à l'écran quand un menu s'ouvre (2026-12-28, P3 ; Rayons et étincelle suivent la Boutique (HudPrincipal) ; essayé : Index ouvert puis fermé)
- [x] H-056 Console activée dans les appareils du jeu (essai de Mathieu) (2026-12-28, P3 ; Console activée (consoleEnabled vrai) ; jeu toujours privé ; code manette H-049/H-051 pas encore publié)
- [x] H-057 Atterrissage selon le biome et sons du décor (2026-12-28, P2)
- [ ] H-058 Trois monstres légendaires en vol (1 chance sur 100 000 000) : ver des sables, titan de lave, serpent céleste (mise de côté par P3, 2026-12-30 : code commencé, pas dans la place ni dans master ; travail sur la branche `p3-h058-h059`)
- [ ] H-059 Décor du ciel et des bords du couloir : nuages de zone, arcs-en-ciel, montgolfières, rayons, cascades du ciel, ponts, bannières, moulins, planètes géantes, aurores boréales (mise de côté par P3, 2026-12-30 : décor et SLIM déjà dans la place publiée, plans et notes pas dans master ; travail sur la branche `p3-h058-h059`)
