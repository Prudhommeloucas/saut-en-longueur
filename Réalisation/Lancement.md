# Lancement

Publication, mesures et vie du jeu après la sortie. Voir [[Déroulé du développement]].

## Mise en place sur Roblox

Le jeu vit dans l'expérience de l'ancien jeu, mise en place le 2026-11-15 par Loucas (P2) ([[Décisions]] D-12). Groupe **OGC Studio** (n° 763605593, propriétaire Is_back02, Loucas2103 admin). Expérience « saut en longueur » (nom provisoire), privée, accès de Studio aux services d'API activé, n° d'univers **10776959601** :

| Lieu | N° de place | Rôle |
| --- | --- | --- |
| `saut en longueur` | 72697603408670 | **Place partagée** (Team Create) |
| `Test` | 132609339302090 | Place vide pour essayer les changements risqués |

- Pour l'ouvrir dans Studio : page d'accueil → sélecteur de compte en haut à gauche → OGC Studio → Expériences → saut en longueur. Il faut un rôle du groupe qui a le droit de modifier les expériences.
- Tous les assets (sons, images, animations) sont publiés avec « OGC Studio » comme créateur, sinon ils ne se jouent pas.
- La place contient encore la map de l'ancien jeu : elle sera rangée dans `ServerStorage.AncienJeu` (T-007, [[Ancien jeu]]).
- Serveurs de 5 joueurs (un par enclos) : régler le nombre maximal de joueurs dans les réglages de l'expérience.
- L'ancienne place sur le compte de Loucas2103 (n° 81561208601889) et l'expérience créée seule le 2026-12-01 ne servent plus.

## Avant d'ouvrir au public

Le résumé ci-dessous ; la liste détaillée, avec la manière de vérifier chaque point, est dans [[Liste de contrôle]] (T-804).

- [ ] Sauvegarde testée : jouer, quitter, revenir, retrouver ses animaux. Tester aussi une coupure pendant un achat.
- [ ] Revenus hors ligne vérifiés après une vraie absence.
- [ ] Partie complète avec un compte neuf, sur téléphone, jusqu'à la zone 2.
- [ ] Performance : plus de 30 images par seconde sur un téléphone moyen, enclos pleins, cinq joueurs.
- [ ] Tous les achats testés en mode test de Roblox.
- [ ] Chances des tirages payants affichées, restrictions par pays en place ([[Monétisation]]).
- [x] Questionnaire de maturité rempli, description et genre renseignés (2026-12-21, P2 : classement Roblox Minimum, genre Simulation ; sous-genre « Simulateur incrémental » à mettre après le 2027-01-20, D-65).
- [x] Icône, miniatures, description en français et en anglais ([[Images]]). Mis sur le Creator Hub le 2026-12-21 (T-803) : nom « Lance-toi ! 🦘 Attrape-les tous », anglais « Go For It! 🦘 Jump & Catch » écrit à la main en localisation, genre Simulation ; langue source du jeu : français.
- [x] Traduction : anglais relu et branché le 2026-12-21 (table de localisation `LocalizationService.Textes`, [[Traduction]]). Traduction automatique déjà active sur le Creator Hub pour 18 langues (vérifié le 2026-12-21).

## Ouverture en deux temps

1. **Bêta fermée** (une à deux semaines) : amis et connaissances. On corrige les blocages et l'équilibrage de la première heure.
2. **Ouverture publique** : avec une mise à jour déjà prête pour la semaine suivante.

## Mesures à suivre

| Mesure | Ce qu'elle dit | Repère |
| --- | --- | --- |
| Rétention à 1 jour | La première session donne-t-elle envie de revenir | 25 % et plus |
| Rétention à 7 jours | La boucle longue tient-elle | 8 % et plus |
| Durée moyenne de session | La boucle de session fonctionne-t-elle | 12 minutes et plus |
| Entonnoir des premières minutes | À quelle étape on perd les joueurs | Moins de 15 % de perte par étape |
| Part de joueurs qui achètent | L'offre est-elle visible et utile | 1 à 3 % |

Ordres de grandeur pour ce genre de jeu, à ajuster avec les premières données. Une seule modification à la fois.

## Rythme après la sortie

- **Chaque semaine** : une mise à jour, même petite (un animal, un œuf d'événement, une mutation). Les jeux mis à jour chaque semaine sont mieux mis en avant.
- **Toutes les 2 à 4 semaines** : une nouvelle zone.
- **Événements du calendrier** : Halloween, hiver, été, avec leurs animaux.

## Faire connaître le jeu

- Le titre, l'icône et la première miniature font l'essentiel : en tester deux versions.
- Vidéos courtes des révélations les plus rares.
- Publicité payante seulement une fois la rétention à 1 jour au-dessus du repère.
