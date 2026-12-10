# Déroulé du développement

Le plan du projet, tâche par tâche. L'avancement se coche dans [[Tâches]], pas ici. Voir [[Tableau de bord]].

## Comment lire ce document

- Chaque tâche a un numéro (`T-201`), une taille et une condition de fin.
- **Taille** : P = une session, M = deux ou trois sessions, G = davantage (à découper en cours de route).
- **Dépend de** : la tâche ne peut pas commencer avant. Le reste peut se faire dans n'importe quel ordre.
- **Humain** : un geste que Claude ne peut pas faire seul (compte Roblox, validation, import, choix).
- Ce plan se modifie librement : ajouter, découper, déplacer une tâche, en reportant le changement dans [[Tâches]].

## Vue d'ensemble

| Phase | But | Fin de phase quand |
| --- | --- | --- |
| 0. Réorganisation | Le projet est prêt pour le nouveau jeu | Notes réécrites, outils vérifiés, expérience Roblox créée |
| 1. Conception chiffrée | Tout ce qu'il faut pour construire et coder est décidé | Biomes, animaux, chaussures et valeurs de départ écrits |
| 2. Map en blocs | La map existe dans Studio, en Parts simples | On peut s'y promener ; distances validées |
| 3. Cœur du jeu | La boucle se joue de bout en bout dans la zone 1 | Squat, saut, capture, enclos et boutique marchent avec une sauvegarde |
| 4. Animaux, effets, sons | Chaque capture est une fête | On a envie de refaire « encore un saut » pour voir ce qui sort |
| 5. Interface | Les écrans ont leur style | Écrans validés sur trois tailles |
| 6. Contenu | Vingt zones (D-28) | Un compte neuf joue jusqu'à la zone 20 sans blocage |
| 7. Monétisation | Passes et produits | Tous les achats marchent en mode test |
| 8. Lancement | Finition, bêta, ouverture | Le jeu est public |
| 9. Après la sortie | Mises à jour régulières | Sans fin |

## Phase 0 — Réorganisation

| N° | Tâche | Taille | Dépend de | Terminé quand |
| --- | --- | --- | --- | --- |
| T-001 | Réorganiser le projet pour le nouveau jeu : tri des fichiers, notes réécrites | M | — | Fait le 2026-12-01 |
| T-002 | Dépôt git partagé par l'équipe ([[Travailler à plusieurs]]) | P | T-001 | Fait le 2026-12-01 : dépôt `Prudhommeloucas/saut-en-longueur` |
| T-003 | Installation d'un poste, une ligne par poste dans [[Tâches]] : `rokit install`, `wally install`, extension Rojo, MCP Roblox Studio branché, place partagée ouverte ([[Installation]], [[Première session]]). Poste 1 : sur l'ordinateur principal, pas sur le portable | P | — | `rojo --version` répond ; le MCP liste `Workspace` |
| T-004 | **Humain** : expérience Roblox privée, accès aux API, place Test ([[Lancement]]) | P | — | Fait le 2026-11-15 sous le groupe OGC Studio |
| T-005 | **Humain**, facultatif : captures des écrans de systèmes des deux références (boutique, raretés, passes, index) pour confirmer les mécaniques ([[Référence]]) | P | — | Mécaniques confirmées ou corrigées dans [[Référence]] |
| T-006 | Fusion avec le dépôt de l'ancien jeu : tri, reprise, archive sous l'étiquette `ancien-jeu` ([[Ancien jeu]]) | M | T-001 | Fait le 2026-12-01 |
| T-007 | Ranger l'ancien jeu dans la place partagée : `Workspace.Mondes` et les modèles de l'ancien jeu dans `ServerStorage.AncienJeu`, sans rien supprimer ; garder `Assets.Animations` et `Assets.Effets`. **Action large : prévenir l'équipe avant** | P | T-003 | Le Workspace ne contient plus l'ancien jeu ; rien n'est supprimé |

## Phase 1 — Conception chiffrée

Aucun code dans cette phase.

| N° | Tâche | Taille | Dépend de | Terminé quand |
| --- | --- | --- | --- | --- |
| T-101 | Choisir les dix biomes et leur ordre ([[Map]]) | P | — | Tableau des zones rempli |
| T-102 | Liste des animaux : huit par zone (3, 2, 3) et un secret par zone, avec rang et rareté ([[Animaux]]) | G | T-101 | 90 animaux listés (10 zones) |
| T-103 | Noms des quinze paires de chaussures et des charges de squat ([[Chaussures]], [[Entraînement]]) | P | T-101 | Listes écrites |
| T-104 | Valeurs de départ dans un tableur : revenus des espèces, prix, expérience par niveau, longueur des zones ([[Économie]]) | M | T-102, T-103 | Le tableur donne le rythme visé de la première heure |
| T-105 | Trancher les questions ouvertes de [[Décisions]] (nom du jeu, joueurs par serveur, retour au spawn) | P | — | Décisions écrites |
| T-106 | Équilibrage à 20 zones (D-28) : 60 sous-zones, 60 paires, 60 niveaux de cage, plus de 5 000 niveaux de squat, niveaux d'enclos ; `progression.py`, `Config/`, [[Progression]] | M | T-104 | Tables et rythme écrits pour 20 zones |
| T-107 | Choisir les biomes des zones 11 à 20 et leur ordre, fantaisie permise (D-29) | P | — | Tableau des zones rempli dans [[Map]] |

## Phase 2 — Map en blocs

| N° | Tâche | Taille | Dépend de | Terminé quand |
| --- | --- | --- | --- | --- |
| T-201 | Plan de la map avec [[Claude Design]] : spawn, murs, cinq enclos, postes de squat, stands de chaussures et de vente, aire de saut, couloir, zone 1 et ses sous-zones (captures de `inspiration/` pour la disposition) | M | T-101 | Plan validé |
| T-202 | Relevé dans `assets/plans/` et construction en blocs dans la place Test, tags et attributs de [[Contrats]] compris | M | T-201, T-004 | On se promène dans la map ; chaque sous-zone porte son tag |
| T-203 | Planche [[Claude Design]] des animaux de la zone 1 | P | T-102 | Planche validée |
| T-204 | Allonger le couloir à 20 zones (`assets/plans/map.luau` et place partagée), tags des 60 sous-zones | M | T-106, T-107 | On se promène jusqu'à la zone 20 ; chaque sous-zone porte son tag |

## Phase 3 — Cœur du jeu

| N° | Tâche | Taille | Dépend de | Terminé quand |
| --- | --- | --- | --- | --- |
| T-300 | Trier le code hérité ([[Architecture du code]]), compléter [[Contrats]] | M | T-003 | Modules à retirer retirés ; le jeu se lance sans erreur |
| T-301 | **Humain + code** : sauvegarde du nouveau jeu, en reprenant celle du jeu déjà terminé de l'utilisateur ou ProfileStore déjà en place (testé dans l'ancien jeu) : choisir d'abord ([[Décisions]]) | M | T-300 | Quitter puis revenir conserve tout |
| T-302 | Squats : poste, répétitions, pastille de bonus, niveaux, charges ([[Entraînement]]) | M | T-301 | Le niveau monte et la portée suit |
| T-303 | Saut : jauge, distance calculée par le serveur, vol, sous-zone d'atterrissage, retour au spawn ([[Saut]]) | G | T-202, T-300 | Un saut atterrit dans la bonne sous-zone ; une jauge truquée est refusée |
| T-304 | Capture : tirage de l'espèce, de la mutation et de la taille, avec les chaussures ([[Animaux]]) | M | T-303 | 100 000 tirages simulés respectent les chances |
| T-305 | Enclos : attribution, places, revenus, hors ligne, vente ([[Enclos]]) | M | T-304 | Les pièces montent seules ; revenus hors ligne reçus au retour |
| T-306 | Boutique : chaussures, charges, places d'enclos | M | T-305 | Chaque achat marche et se sauvegarde |
| T-307 | Écrans provisoires, sans style, pour jouer la boucle | M | T-302 à T-306 | La boucle se joue sans la barre de commande |
| T-308 | Adapter la simulation et le tableur, régler les valeurs ([[Économie]]) | M | T-307 | Rythme visé tenu à 20 % près |
| T-309 | Retirer ce qui reste de l'ancien jeu (D-31) : services `Compagnons`, `Oeufs`, `Index`, `Boutique` (propulseur, tenue), `Equipement`, `Mondes`, contrôleurs et événements réseau liés ; sauvegarde en version 2 (migration qui retire `compagnons`, `equipement`, `gemmes`, `oeufsOuverts`) ; pièces en NumberValue (D-28) ; `Util/Nombres` en K, M, B, T, Qa, Qi (D-30) | M | T-303 | Le jeu se lance sans erreur, sans aucun module hérité ; un ancien profil se charge |

## Phase 4 — Animaux, effets, sons

La priorité de finition du jeu ([[Effets visuels]], [[Sons et musique]]).

| N° | Tâche | Taille | Dépend de | Terminé quand |
| --- | --- | --- | --- | --- |
| T-401 | Modèles en cubes des animaux de la zone 1 | M | T-203 | Dans `Assets.Animaux`, inscrits au [[Registre des modèles]] |
| T-402 | Effets des raretés | M | T-401 | Chaque rareté se reconnaît sans lire |
| T-403 | Effets des mutations et des tailles | M | T-401 | Les cinq mutations et les tailles visibles sur n'importe quel animal |
| T-404 | Révélation : mise en scène de la capture | M | T-402, T-403 | Une capture rare donne envie de la montrer |
| T-405 | Sons de capture, de révélation et cris des animaux | M | T-404 | Registre rempli ; sons en jeu |
| T-406 | Sons du saut, du squat, de l'interface, musique et ambiance de la plaine | M | T-307 | Registre rempli ; sons en jeu |
| T-407 | Animations du joueur ([[Animations]]) : cinq déjà publiées ([[Registre des animations]]), restent `jauge` et `squat` | M | T-303 | Chaque moment du saut et du squat a son animation ou sa pose (bilan dans [[Animations]]) |
| T-408 | Mouvements des animaux par le code (enclos, capture, arrivée) | M | T-401 | Les animaux vivent dans l'enclos |
| T-409 | Modèles des charges et des cages à squat (60 niveaux) et clôtures des niveaux d'enclos encore sans modèle | M | T-106 | Dans `Assets`, inscrits au [[Registre des modèles]] |
| T-410 | Finir les animaux : anatomie naturelle et cohérente des 180 animaux (proportions réelles partout, zones 1 à 4 comprises), avec le constructeur commun `assets/plans/animaux/` | L | T-401 | Les 180 modèles refaits dans `Assets.Animaux`, validés par KHALDI zone par zone, [[Registre des modèles]] à jour |

## Phase 5 — Interface

| N° | Tâche | Taille | Dépend de | Terminé quand |
| --- | --- | --- | --- | --- |
| T-501 | Définir le style des écrans et faire les maquettes avec [[Claude Design]] ([[HUD]]) | M | T-307 | Maquettes validées |
| T-502 | Construire les écrans dans Studio et brancher le code | G | T-501 | Tous les écrans du [[HUD]] marchent sur trois tailles |
| T-503 | Icônes ([[Images]]) | M | T-501 | Icônes en jeu, inscrites au registre |
| T-504 | Classements (D-33) : record et revenu, panneaux au spawn, `OrderedDataStore` en logarithme pour les grands nombres | M | T-305 | Les panneaux se remplissent en jeu |

## Phase 6 — Contenu

| N° | Tâche | Taille | Dépend de | Terminé quand |
| --- | --- | --- | --- | --- |
| T-601 à T-609 | Une tâche par zone (2 à 10) : décor du biome, animaux, chaussures, sons d'ambiance | M chacune | Phase 4 | La zone se joue, ses animaux ont leurs effets et leurs sons |
| T-611 à T-620 | Une tâche par zone (11 à 20), même contenu | M chacune | Phase 4, T-107, T-204 | Idem |
| T-610 | Rééquilibrage sur les vingt zones | M | T-601 à T-620 | Rythme visé tenu jusqu'à la zone 20 |

## Phase 7 — Monétisation

| N° | Tâche | Taille | Dépend de | Terminé quand |
| --- | --- | --- | --- | --- |
| T-701 | Passes ([[Monétisation]]), en partant du service `Achats` de Loucas (reçus notés, confirmés après sauvegarde, [[Ancien jeu]]) | M | T-306 | Chaque passe marche en mode test |
| T-702 | Produits : chance du serveur, saut chanceux, règles par pays | M | T-701 | Achats livrés une seule fois, chances affichées |
| T-703 | **Humain** : sur le Creator Hub, renommer les 11 passes et 15 produits déjà créés (nom, description, icône) et créer ceux qui manquent ; identifiants au [[Registre des produits]] | P | T-701 | Registre rempli |

## Phase 8 — Lancement

| N° | Tâche | Taille | Dépend de | Terminé quand |
| --- | --- | --- | --- | --- |
| T-801 | Premières minutes guidées ([[Boucles de gameplay]]) | M | Phase 5 | Un compte neuf comprend seul |
| T-802 | Traduction anglaise | P | T-801 | Textes extraits et relus |
| T-803 | Vitrine : icône, miniatures, description ([[Images]]) | M | Phase 6 | Page du jeu prête |
| T-804 | Liste de contrôle de [[Lancement]], bêta fermée | M | Tout ce qui précède | Liste cochée |
| T-805 | **Humain** : ouverture publique | P | T-804 | Le jeu est public |
