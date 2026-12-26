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
| Argent × 2 | Double les revenus de l'enclos | 99 |
| Squats × 2 | Double la sueur des squats | 149 |
| Saut automatique | Enchaîne les sauts, jauge à 90 % | 199 |
| Chance × 2 | Double les chances de mutation et de taille | 299 |
| Grand enclos | 10 places en plus | 149 |
| Repos prolongé | Revenus hors ligne jusqu'à 12 h | 99 |

En jeu depuis le 2026-12-10 (T-701, P2) : service `Achats`, réglages et numéros dans `Config/Passes`. Chaque passe pose l'attribut `Passe<cle>` sur le joueur. Argent × 2 multiplie les revenus en jeu et hors ligne, Squats × 2 la sueur de chaque répétition, Chance × 2 le bonus de mutation et de taille (avec celui des chaussures). Grand enclos ajoute 10 places à chaque niveau, Repos prolongé porte le plafond hors ligne à 12 h. **Saut automatique** : bouton « Auto » marche/arrêt à droite de l'écran (sans le passe, il propose l'achat). Allumé, le joueur est remis sur l'aire après chaque retour, la jauge s'arrête seule à 90 % en montant, et les sauts s'enchaînent jusqu'à ce qu'on l'éteigne. Vérifié en mode test le 2026-12-21 (copie de P2) : Grand enclos 10 → 20 places, Repos prolongé 2 h → 12 h, Chance × 2 double les mutations (16 % → 33 % sur 40 000 tirages) et les tailles, Squats × 2 donne 2 sueurs par répétition au lieu de 1, Saut automatique enchaîne 4 sauts par minute sans toucher, Argent × 2 double l'argent versé. Le revenu affiché (« +$…/s », attribut `RevenuParSeconde`) compte maintenant le passe et le bonus d'index : il montrait la moitié de ce que touchait un joueur avec Argent × 2. Les lots d'argent et le coffre de l'index, calculés sur ce revenu, en profitent aussi.

## Produits (achat répétable)

Prix relevés dans les captures des références (`inspiration/`), comme points de départ.

| Produit | Contenu | Robux |
| --- | --- | --- |
| Saut chanceux à l'unité | Offre en haut à droite pendant la jauge : « × 10 CHANCE », violette (« Appuie pour activer ») ou verte (« ACTIVÉ », « Appuie pour couper ») pour le prochain saut ([[Saut]]) | 9 |
| Lots de sauts chanceux | 3, 10, 35 ou 60 sauts chanceux ; « Meilleur prix » sur le lot de 10, le moins cher au saut (6,9 Robux, 2026-12-26) | 27, 69, 299, 499 |
| Lots de pièces | Quatre lots : 15 min, 45 min, 1 h 30 et 5 h de revenus de l'enclos du joueur au moment de l'achat (au moins le prix de sa prochaine paire de chaussures pour le plus petit) | 24, 59, 79, 199 |
| Lots de puissance | Trois lots de sueur : 30 min, 1 h 30 et 4 h de squat avec la cage du joueur, au rythme d'un joueur qui touche les pastilles | 39, 99, 179 |
| Œuf en vedette | Animaux exclusifs, chances affichées sur la carte, achat × 1, × 3 ou × 10 | 99, 249, 799 |
| Œuf limité | Un animal géant à mutation garantie, pour une durée limitée | 99, 249 |
| Chance du serveur | × 2, × 4, × 8 ou × 16 pendant 15 min pour tout le serveur, nom de l'acheteur annoncé | 19 à 159 |

Le bouton « Cadeau » de la boutique permet d'offrir un achat à un autre joueur du serveur.

**Boutique branchée** (H-003, P2, 2026-12-23 ; contrôleur `EcranBoutique`, fenêtres `PanneauAchat`) :

- Chaque lot et chaque passe ouvre la fenêtre d'achat de Roblox. Prix lus sur Roblox à la première ouverture (sinon ceux de `Config/`) ; un passe possédé affiche « Acquis ».
- Section **Chance du serveur** ajoutée (× 2, × 4, × 8, × 16).
- Sauts chanceux, chance du serveur et passe Chance × 2 montrent les chances avant et après l'achat, pour ce joueur, puis le bouton d'achat. Tous trois sont cachés là où les tirages payants sont interdits (le passe aussi : Roblox traite un bonus de chance payant comme un tirage payant).
- **CADEAU !** : choisir un joueur du serveur, puis un lot. Le titre devient « Pour … » et les valeurs sont celles du destinataire. Ni passe ni chance du serveur en cadeau. Achat abandonné : le serveur oublie le destinataire (`ChoisirCadeau` sans argument).

## Poids des achats dans la progression

Mesuré avec le modèle de [[Progression]] (T-104) : **Argent × 2** fait gagner 20 à 30 % du temps de jeu, **Squats × 2** environ 30 %, les deux ensemble environ 45 %. Un joueur qui paie va nettement plus vite sans sauter de contenu : les portes (puissance et chaussures) restent les mêmes pour tous. Les lots sont calculés sur la progression du joueur, pour garder la même valeur du début à la fin. La boutique affiche cette valeur (« +$470 », « +296 Puissance ») et non la durée (2026-12-04, KHALDI).

## Règles Roblox à respecter

- **Tirages payants** (saut chanceux, œufs) : les chances sont affichées avant l'achat. Là où `PolicyService` interdit les tirages payants, le jeu ne les propose pas.
- **Livraison des achats** : uniquement par le serveur, dans le traitement officiel des reçus. Chaque reçu traité est enregistré pour ne jamais livrer deux fois, et n'est confirmé qu'après une sauvegarde réussie.
- **Aucun paiement hors de Roblox**, aucun lien vers un site de vente.
- Le questionnaire de maturité de l'expérience est rempli avant publication ([[Lancement]]).
- Les règles changent : les relire sur le Creator Hub avant le lancement.

## Suivi

Dès la publication, suivre chaque semaine : part de joueurs qui achètent, revenu moyen par joueur actif, produits les plus vendus. Changer un seul prix à la fois, pendant une semaine, pour pouvoir comparer.
