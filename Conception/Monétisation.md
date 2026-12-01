# Monétisation

Comment le jeu gagne des Robux, et les règles à respecter. Même structure que les [[Référence]]s, avec nos propres offres. Voir [[Économie]] et [[Vision]]. Les identifiants des passes et produits sont dans [[Registre des produits]].

## Principes

- Tout le contenu de jeu s'obtient sans payer. Payer fait gagner du temps, de la chance ou du confort.
- Les achats répétables (produits) rapportent plus que les achats uniques (passes) sur la durée.
- Le public est jeune : pas de faux compte à rebours, pas plus d'une proposition d'offre par session, prix toujours affiché avant l'achat.

## Passes (achat unique)

Prix de départ, à ajuster après le lancement.

| Passe | Effet | Robux |
| --- | --- | --- |
| Pièces × 2 | Double les revenus de l'enclos | 99 |
| Squats × 2 | Double l'expérience des squats | 149 |
| Saut automatique | Enchaîne les sauts, jauge à 90 % | 199 |
| Chance × 2 | Double les chances de mutation et de taille | 299 |
| Grand enclos | 10 places en plus | 149 |
| Repos prolongé | Revenus hors ligne jusqu'à 12 h | 99 |

## Produits (achat répétable)

Prix relevés dans les captures des références (`inspiration/`), comme points de départ.

| Produit | Contenu | Robux |
| --- | --- | --- |
| Saut chanceux à l'unité | Offre en haut à droite pendant la jauge : « × 100 chance » pour le prochain saut ([[Saut]]) | 9 |
| Lots de sauts chanceux | 3, 10, 35 ou 60 sauts chanceux | 27, 69, 299, 499 |
| Lots de pièces | Quatre lots, montants calculés selon la progression du joueur | 24, 59, 79, 199 |
| Lots de puissance | Trois lots de niveaux de squat | 39, 99, 179 |
| Œuf en vedette | Animaux exclusifs, chances affichées sur la carte, achat × 1, × 3 ou × 10 | 99, 249, 799 |
| Œuf limité | Un animal géant à mutation garantie, pour une durée limitée | 99, 249 |
| Chance du serveur | × 2, × 4, × 8 ou × 16 pendant 15 min pour tout le serveur, nom de l'acheteur annoncé | 19 à 159 |

Le bouton « Cadeau » de la boutique permet d'offrir un achat à un autre joueur du serveur.

## Règles Roblox à respecter

- **Tirages payants** (saut chanceux, œufs) : les chances sont affichées avant l'achat. Là où `PolicyService` interdit les tirages payants, le jeu ne les propose pas.
- **Livraison des achats** : uniquement par le serveur, dans le traitement officiel des reçus. Chaque reçu traité est enregistré pour ne jamais livrer deux fois, et n'est confirmé qu'après une sauvegarde réussie.
- **Aucun paiement hors de Roblox**, aucun lien vers un site de vente.
- Le questionnaire de maturité de l'expérience est rempli avant publication ([[Lancement]]).
- Les règles changent : les relire sur le Creator Hub avant le lancement.

## Suivi

Dès la publication, suivre chaque semaine : part de joueurs qui achètent, revenu moyen par joueur actif, produits les plus vendus. Changer un seul prix à la fois, pendant une semaine, pour pouvoir comparer.
