# Enclos

La base du joueur : ses animaux y vivent et rapportent des pièces. Voir [[Map]], [[Animaux]] et [[Économie]].

## Principe

- Cinq enclos côte à côte au spawn, un par joueur : les serveurs sont de 5 joueurs. Chacun reçoit à son arrivée l'enclos libre de plus petit numéro, et le rend en partant.
- Haut dans le ciel au-dessus de l'enclos, un panneau flottant : l'avatar du joueur dans un rond cerné de noir, son pseudo dessous, puis le revenu par seconde des animaux de l'enclos. Rien au-dessus d'un enclos libre.

Fait (T-305, 2026-12-02) : attribution, niveaux, clôture et taille, panneaux. Fait le 2026-12-05 (P1, avec T-304) : l'animal attrapé est sauvegardé et le panneau montre le revenu par seconde de l'enclos. Fait le 2026-12-05 (P1, demande de KHALDI) : l'animal attrapé va **dans le sac à dos** (barre du bas), d'où le joueur le pose ; chaque animal de l'enclos garde sa place (sauvegardée) et porte au-dessus de lui son revenu par seconde (« $12/s », jaune, visible de tous jusqu'à 90 studs). Fait le 2026-12-09 (P1) : vente, revenus versés chaque seconde, revenus hors ligne ; les animaux se promènent dans l'enclos (petits bonds, pauses, joie, T-408, [[Animations]]). Fait le 2026-12-14 (P2, T-307) : « Poser les meilleurs ».

## Sac à dos

- Un animal attrapé ne va pas directement dans l'enclos : il va dans le **sac à dos**.
- Les dix premiers animaux du sac à dos sont dans une barre en bas de l'écran (cases 1 à 0), avec leur revenu par seconde et leur mutation ([[HUD]]).
- Le joueur **pose** un animal dans son enclos, ou le **vend**. Il choisit donc les animaux qui travaillent. En jeu (contrôleur `SacADos`) : clic sur une case (ou touche 1 à 0) : le personnage tient l'animal dans sa main droite (réduit à 3 studs, `Enclos.TENIR_TAILLE`, visible de tous) et un cercle blanc de la largeur de l'animal suit la souris sur le sol de son enclos ; un clic pose l'animal au centre du cercle. Recliquer la case, Échap ou une réapparition le relâche. Enclos plein : cercle rouge, l'aide au-dessus de la barre le dit en rouge et le clic ne pose rien (2026-12-12, P1, demande de KHALDI : remplace le fantôme de l'animal).
- L'**écran Animaux** montre tout ce que le joueur possède (enclos puis sac à dos, avec la vue du modèle) ; « POSER » met l'animal à une place au hasard dans l'enclos, « RETIRER » le remet dans le sac à dos. « VENDRE » vend un animal du sac à dos ([[#Vente]] ; un animal de l'enclos n'a que « RETIRER ») ; « POSER LES MEILLEURS » garde dans l’enclos les animaux qui rapportent le plus : il retire ceux qui n’en font pas partie et pose les meilleurs du sac à dos, une demande toutes les `Enclos.POSE_ECART` s (0,25 s, le serveur refuse deux rangements à moins de 0,2 s).
- **Fluidité** (2026-12-16, P3) : une pose ou un retrait n'ajoute ou n'enlève que l'animal concerné dans l'enclos (service `Enclos`, `poserAnimaux`) ; tout l'enclos n'est refait qu'à l'attribution et à l'amélioration. Les écrans Animaux et Vente gardent leurs cartes (et leur modèle 3D) d'une liste à l'autre (`EcranAnimaux.cartesDe`) et ne se mettent à jour que s'ils sont ouverts, sinon à leur ouverture : recréer toutes les cartes à chaque pose et à chaque capture figeait le jeu.
- Seuls les animaux posés dans l'enclos rapportent.

## Revenus

- Chaque animal de l'enclos rapporte son revenu par seconde ([[Animaux]]). Les pièces s'ajoutent automatiquement, sans bouton à toucher.
- **Hors ligne** : au retour, le joueur reçoit les revenus de son absence, dans la limite de 2 heures (12 heures avec le passe « Repos prolongé », [[Monétisation]]) ; valeurs dans `Config/Animaux`.
- En jeu depuis le 2026-12-09 (P1, service `Revenus`) : versement toutes les secondes (`Enclos.REVENUS_INTERVALLE`), les centimes gardés d'une seconde à l'autre. Hors ligne : absence = maintenant − dernière sauvegarde du profil, rien sous 60 s (`Enclos.HORS_LIGNE_MIN`) ; pièces versées par le serveur dès l'arrivée, puis écran « Bon retour ! » (durée, montant, plafond s'il a coupé, bouton « SUPER ! », [[HUD]]). Pas encore : passe « Repos prolongé » et « Argent × 2 » (T-701), bonus de pièces de l'index.

## Places et niveaux

- Un enclos a un nombre maximal d'animaux, fixé par son **niveau** ([[Décisions]], D-19 et D-24). Le HUD affiche les places occupées (« 6 / 10 »).
- Vingt-six niveaux (tous en jeu depuis T-409, 2026-12-15), + 2 places à chaque amélioration. Seul le fond de l'enclos recule : l'entrée ne bouge pas.

| Niveau | Places | Profondeur (studs) | Clôture | Prix (dollars) |
| --- | --- | --- | --- | --- |
| Bois I | 10 | 36 | Bois | départ |
| Bois II | 12 | 40 | Bois | 10 |
| Bois III | 14 | 44 | Bois | 120 |
| Fer | 16 | 50 | Fer | 1,6 K |
| Or | 18 | 60 (maximum) | Or | 20 K |
| Diamant | 20 | 60 | Diamant | 260 K |
| Rubis | 22 | 60 | Rubis | 3,3 M |
| Émeraude | 24 | 60 | Émeraude | 42 M |
| Saphir | 26 | 60 | Saphir | 780 M |
| Améthyste | 28 | 60 | Améthyste | 14 B |
| Obsidienne | 30 | 60 | Obsidienne | 260 B |
| Platine | 32 | 60 | Platine | 4,8 T |
| Lave | 34 | 60 | Lave | 88 T |
| Arc-en-ciel | 36 | 60 | Arc-en-ciel | 1,6 Qa |
| Cosmique | 38 | 60 | Cosmique | 30 Qa |
| Galaxie | 40 | 60 | Galaxie | 390 Qa |
| Glace | 42 | 60 | Glace | 5,1 Qi |
| Corail | 44 | 60 | Corail | 68 Qi |
| Ambre | 46 | 60 | Ambre | 900 Qi |
| Topaze | 48 | 60 | Topaze | 12 Sx |
| Perle | 50 | 60 | Perle | 160 Sx |
| Onyx | 52 | 60 | Onyx | 2,1 Sp |
| Néon | 54 | 60 | Néon | 27 Sp |
| Aurore | 56 | 60 | Aurore | 360 Sp |
| Stellaire | 58 | 60 | Stellaire | 4,7 Oc |
| Infini | 60 | 60 | Infini | 63 Oc |

- Largeur fixe de 52. Prix refaits le 2026-12-10 (D-45, T-610) : 80 × 13,2^(niveau − 2) × remise du début (Bois II 10, Bois III 120, Fer 1 600, Or 20 000, Diamant 260 000, Rubis 3,3 M), un niveau toutes les deux ou trois sous-zones ([[Progression]]) ; tout est dans `src/shared/Config/Enclos.luau`.
- **Vingt-six niveaux** (T-104 puis T-106, D-35) : les dix-neuf derniers, d'Émeraude à Infini, sont en jeu depuis T-409 (P2, 2026-12-15) avec leur clôture (`ServerStorage.Clotures.<style>`, [[Direction artistique]]) ; achetés un à un en partie de test jusqu'à 60 places, puis « MAX ». Une clôture Infini fait environ 600 Parts autour d'un enclos de 60 × 52.
- **Amélioration sur place** : un petit panneau en bois à studs, devant l'enclos à gauche de l'entrée, montre en blanc « animaux dans l'enclos > places après l'amélioration » (« 6 > 12 ») et un bouton vert cliquable avec le prix. Seul le propriétaire peut acheter ; l'achat donne des confettis, un son et la nouvelle clôture. Au maximum : « 6 / 22 » et un bouton gris « MAX ».
- Un enclos libre montre le niveau Bois I et un panneau en bois vide. Le niveau est sauvegardé avec le joueur et le suit quel que soit l'enclos qu'il reçoit.

## Vente

En jeu depuis le 2026-12-09 (P1, T-305, choix de KHALDI pour le cadenas et la confirmation).

- Au **stand de vente** (menu du marchand) ou depuis l'écran des animaux : on n'y vend que le **sac à dos** (D-66, H-028, 2026-12-22). Un animal posé dans l'enclos ne se vend pas : il faut d'abord le retirer. Le marchand ne liste que le sac à dos, l'écran Animaux cache « VENDRE » sur les animaux de l'enclos, et le serveur refuse la demande.
- Fenêtre de vente : valeur du sac à dos (sans les animaux gardés), bouton « Vendre tout (n) », puis une ligne par animal (vue du modèle, mutation, nom, taille, revenu par seconde, prix, bouton « Vendre »).
- Prix de vente : `Animaux.VENTE` (20) fois le revenu par seconde de l'animal, arrondi à l'unité (au moins 1 $). Calculé par le serveur.
- **Cadenas** en haut à gauche de la vignette de chaque carte : un clic le ferme (or) ou l'ouvre (gris). Un animal gardé ne se vend pas : son bouton devient « GARDÉ » (gris) et « Vendre tout » le saute. Sauvegardé avec l'animal.
- **Deuxième clic « SÛR ? »** (2,5 s pour confirmer) avant de vendre un animal rare : secret ou muté ; et toujours avant « Vendre tout ». Les autres se vendent en un clic.
- Après une vente : son de caisse (`AchatCage`) et « +$… » vert qui monte depuis l'argent du HUD. La carte reçoit un tampon « VENDU » puis sort de la liste. L'effet de l'animal qui se défait bloc par bloc dans l'enclos (`EffetsVente`, événement `AnimalVendu`) reste dans le code mais ne sert plus depuis H-028.
