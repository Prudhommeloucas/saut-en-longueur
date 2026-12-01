# Référence

Les deux jeux Roblox qui servent de modèle : *Throw Food For Animals* et *Shoot Arrows For Animals* (même genre : on lance quelque chose le long d'un couloir pour attirer des animaux, qu'on garde dans sa base). Voir [[Projet]] et [[Vision]].

**On reprend** les mécaniques, l'ordre de progression, la structure de la map, ainsi que la position et la forme des éléments du HUD. **On ne reprend pas** leurs illustrations (icônes, images d'œufs, rendus), leurs couleurs, leurs noms de zones ou d'animaux ni leurs textes ([[Décisions]]).

## Comment fonctionne *Throw Food For Animals*

Informations tirées de guides en ligne de novembre 2026, pas du jeu lui-même. Les guides se contredisent parfois ; le jeu évolue à chaque mise à jour.

- **Lancer** : on maintient pour charger une jauge, on relâche. Une jauge bien arrêtée en haut donne toute la puissance ; un lâcher raté tombe court.
- **Puissance** : s'entraîne à une barre de traction dans sa base. Chaque répétition (toutes les 0,5 s, même sans rien faire) donne de l'expérience ; chaque niveau ajoute 5 studs de portée. Un bonus apparaît toutes les 4 à 6 s : le toucher ajoute une répétition. Les barres s'achètent et chacune double l'expérience par répétition de la précédente (46 barres).
- **Nourriture** : achetée en argent, elle décide quels animaux peuvent venir. Trois nourritures par zone : la première vise les animaux du début de la zone, la deuxième ceux du milieu, la troisième les plus rares, au fond. Les prix montent très vite (de gratuit à des milliards).
- **Zones** : une quinzaine de biomes le long du couloir, chacun environ 170 studs plus loin que le précédent. Les animaux les plus rares d'une zone sont au fond de celle-ci.
- **Raretés** : de Commun à Mythique au début, jusqu'à une douzaine de niveaux en fin de jeu.
- **Mutations** (une au plus par animal) : cinq, de × 1,5 à × 20 sur la valeur, de 13 % à 0,5 % de chance.
- **Tailles** : neuf, de × 1,5 à × 38, de 15 % à 0,005 % de chance. Mutation et taille sont tirées séparément.
- **Lancer chanceux** : payé en Robux, il améliore beaucoup les chances de mutation et de taille.
- **Base** : les animaux y rapportent de l'argent chaque seconde, même hors ligne. Un animal se vend environ 20 fois son revenu par seconde. Chaque agrandissement ajoute deux places.
- **Index** : compléter les animaux d'un biome rapporte un bonus d'argent.
- **Monétisation** : argent × 2 (99 Robux), entraînement × 2 (149), chance du serveur × 2 à × 16 (19 à 159), œufs d'événement payants (80 à 249), lancer chanceux.
- Pas de codes, pas de renaissance (rebirth) mentionnés dans les guides.

*Shoot Arrows For Animals* : aucun guide trouvé ; on suppose la même structure.

## Ce que montrent les captures (`inspiration/`, 2026-12-01)

Quatorze captures de *Throw Food For Animals*, à consulter pour la map et le HUD. **Elles ne sont jamais importées dans le jeu**, et aucune de leurs illustrations n'est reprise ([[Décisions]]).

- **Map** : spawn fermé par de hauts murs, enclos clôturés côte à côte, une barre d'entraînement à l'avant de chaque enclos, panneau flottant avatar + nom + revenu par seconde au-dessus de chaque enclos, stand de nourriture, stand de vente (grand mot « VENDRE »), stand d'événement, aire de lancer de couleur différente à l'entrée d'un long couloir bordé de murs ([[Map]]).
- **Sac à dos** : les animaux attrapés vont dans un sac à dos (barre de dix cases en bas de l'écran, avec revenu par seconde et mutation) ; on les pose dans l'enclos ou on les vend. Le HUD affiche les places de l'enclos (« 0 / 16 ») ([[Enclos]]).
- **Puissance choisie** : un panneau règle la puissance de lancer entre un minimum et le maximum (« 854 / 1 173 »), affiche la zone d'atterrissage et propose un bouton « Maximum ». La jauge ajoute un bonus (« +14 ») ([[Saut]]).
- **Entraînement** : niveau affiché en barre (« Niveau 229 »), bouton « Arrêter », « +16 384 d'EXP » qui flotte. Le panneau au-dessus de la barre montre le prix de la suivante et l'expérience par répétition ; un panneau sur la clôture agrandit l'enclos (« 12 > 14 ») ([[Entraînement]]).
- **Index** : onglets Monde et Limité, huit animaux par zone, récompense de zone complète = une traînée avec + 0,5 % d'expérience, 176 animaux au total ([[Animaux]]).
- **Boutique Robux** : bouton Cadeau ; œuf en vedette avec chances et revenus en pourcentage (99 / 249 / 799 pour × 1 / × 3 / × 10), œuf arc-en-ciel limité, lots d'argent, de puissance et de lancers chanceux, passes × 2 argent (99) et × 2 entraînement (149). Lancer chanceux « × 100 chance » à 9 Robux pendant la jauge ([[Monétisation]]).
- Mutations vues : Émeraude, Diamant, Rubis ; taille vue : Grand. Nous gardons nos propres noms ([[Animaux]]).

Sources : [AxeeTech](https://axeetech.com/?p=120541), [Beat Cop Game](https://beatcopgame.com/throw-food-for-animals-mutations-and-sizes/), [Of Zen And Computing](https://www.ofzenandcomputing.com/throw-food-for-animals-beginner-guide/).

## Ce qu'on en retient

| Dans la référence | Chez nous |
| --- | --- |
| Objet lancé (nourriture, flèche) | Le joueur saute ([[Saut]]) |
| Jauge chargée puis relâchée | La même jauge, pour l'élan du saut |
| Barre de traction, barres de plus en plus chères | Squats près de l'enclos, charges de plus en plus lourdes ([[Entraînement]]) |
| Nourriture, trois par zone | Chaussures, une par sous-zone ([[Chaussures]]) |
| Zones de huit animaux, dont le fond est plus rare | Zones de huit animaux découpées en trois sous-zones (3, 2, 3), de la moins rare à la plus rare ([[Map]]) |
| Sac à dos, puis enclos | Pareil ([[Enclos]]) |
| Puissance choisie entre minimum et maximum | Pareil, pour viser une sous-zone ([[Saut]]) |
| Mutations et tailles | Nos propres mutations et tailles, chacune avec son effet visuel ([[Animaux]], [[Effets visuels]]) |
| Base qui rapporte à la seconde | [[Enclos]] |
| Lancer chanceux, chance du serveur | Saut chanceux, chance du serveur ([[Monétisation]]) |
| Chances jamais publiées | Nos propres chances, réglées par simulation ([[Économie]]) |
