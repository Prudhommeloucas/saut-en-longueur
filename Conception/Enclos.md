# Enclos

La base du joueur : ses animaux y vivent et rapportent des pièces. Voir [[Map]], [[Animaux]] et [[Économie]].

## Principe

- Cinq enclos côte à côte au spawn, un par joueur : les serveurs sont de 5 joueurs. Chacun reçoit à son arrivée l'enclos libre de plus petit numéro, et le rend en partant.
- Haut dans le ciel au-dessus de l'enclos, un panneau flottant : l'avatar du joueur dans un rond cerné de noir, son pseudo dessous, puis le revenu par seconde des animaux de l'enclos. Rien au-dessus d'un enclos libre.

Fait (T-305, 2026-12-02) : attribution, niveaux, clôture et taille, panneaux. Reste, après la capture (T-304) : sac à dos, pose des animaux, revenus, hors ligne, vente.

## Sac à dos

- Un animal attrapé ne va pas directement dans l'enclos : il va dans le **sac à dos**.
- Les dix premiers animaux du sac à dos sont dans une barre en bas de l'écran (cases 1 à 0), avec leur revenu par seconde et leur mutation ([[HUD]]).
- Le joueur **pose** un animal dans son enclos (le prendre dans la barre, toucher l'enclos), ou le **vend**. Il choisit donc les animaux qui travaillent.
- Seuls les animaux posés dans l'enclos rapportent.

## Revenus

- Chaque animal de l'enclos rapporte son revenu par seconde ([[Animaux]]). Les pièces s'ajoutent automatiquement, sans bouton à toucher.
- **Hors ligne** : au retour, le joueur reçoit les revenus de son absence, dans la limite de 2 heures (plafond à régler ; un passe peut l'allonger, [[Monétisation]]).

## Places et niveaux

- Un enclos a un nombre maximal d'animaux, fixé par son **niveau** ([[Décisions]], D-19 et D-24). Le HUD affiche les places occupées (« 6 / 10 »).
- Sept niveaux, + 2 places à chaque amélioration. Seul le fond de l'enclos recule : l'entrée ne bouge pas.

| Niveau | Places | Profondeur (studs) | Clôture | Prix (pièces) |
| --- | --- | --- | --- | --- |
| Bois I | 10 | 36 | Bois | départ |
| Bois II | 12 | 40 | Bois | 250 |
| Bois III | 14 | 44 | Bois | 1 500 |
| Fer | 16 | 50 | Fer | 8 000 |
| Or | 18 | 60 (maximum) | Or | 40 000 |
| Diamant | 20 | 60 | Diamant | 250 000 |
| Rubis | 22 | 60 | Rubis | 1 500 000 |

- Largeur fixe de 52. Les prix sont des valeurs de départ, à régler avec T-104 et T-308 ; tout est dans `src/shared/Config/Enclos.luau`.
- **Amélioration sur place** : un petit panneau en bois à studs, devant l'enclos à gauche de l'entrée, montre en blanc « animaux dans l'enclos > places après l'amélioration » (« 6 > 12 ») et un bouton vert cliquable avec le prix. Seul le propriétaire peut acheter ; l'achat donne des confettis, un son et la nouvelle clôture. Au maximum : « 6 / 22 » et un bouton gris « MAX ».
- Un enclos libre montre le niveau Bois I et un panneau en bois vide. Le niveau est sauvegardé avec le joueur et le suit quel que soit l'enclos qu'il reçoit.

## Vente

- Au **stand de vente**, ou depuis l'écran des animaux.
- Fenêtre de vente : valeur totale du sac à dos, bouton « Vendre tout », puis une ligne par animal (image, mutation, nom, taille, revenu par seconde, prix, bouton « Vendre »).
- Prix de vente : environ 20 fois le revenu par seconde de l'animal.
- Verrou sur les animaux qu'on veut garder : « Vendre tout » ne les vend pas.
