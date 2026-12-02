# Saut

Le cœur du jeu : la même jauge que le lancer des références, mais c'est le joueur qui part. Voir [[Map]], [[Entraînement]], [[Animaux]] et [[HUD]].

## Déroulé

1. **Aire de saut** : le joueur entre sur l'aire, à l'entrée du couloir. La jauge apparaît au centre de l'écran, avec « Toucher pour sauter ! » en dessous.
2. **Jauge** : un curseur monte et descend en continu le long d'une jauge verticale (rouge en bas, vert en haut). Le joueur touche l'écran quand le curseur est le plus haut possible. Le bonus obtenu s'affiche à côté (« +14 »).
3. **Élan** : quelques foulées automatiques, puis l'appel.
4. **Vol** : le personnage part en arc au-dessus du couloir, la caméra le suit et un compteur de distance défile.
5. **Atterrissage** dans une sous-zone : un animal tiré au sort apparaît et est attrapé (révélation, effets, son). Il va dans le sac à dos ([[Enclos]]).
6. **Retour** : fondu au noir, et le joueur est ramené au spawn.

## Distance

`distance = puissance choisie + bonus de jauge`

- La **puissance maximale** vient du niveau de squat ([[Entraînement]]). 1 point de puissance = 1 stud de distance (T-104) : 20 au départ, + 1 par niveau. Une sous-zone fait 60 studs, donc 60 niveaux ([[Progression]]).
- La **puissance choisie** se règle dans un petit panneau, ouvert par un bouton à côté de la puissance dans le [[HUD]] : un curseur de MIN à MAXIMUM, la sous-zone d'atterrissage affichée en direct (« Atterrissage dans : Forêt 2 »), et un bouton « Maximum ». On peut ainsi viser une sous-zone précise, par exemple celle de ses meilleures [[Chaussures]]. Par défaut : le maximum.
- Le **bonus de jauge** va de 0 à + 20 selon la hauteur du curseur au moment du toucher (en ligne droite). Il compte surtout au début, quand 20 studs font un tiers de sous-zone.
- **« Parfait ! »** : dans les 8 % du haut de la jauge, bonus maximal, petit effet, et **chances de mutation × 1,5** pour ce saut ([[Animaux]]). La jauge garde ainsi de l'intérêt jusqu'à la fin du jeu. Valeurs dans `Config/Saut` (`JAUGE_BONUS_MAX`, `JAUGE_PARFAIT`) et `Config/Mutations`.
- Bonus fixe plutôt qu'en pourcentage : la sous-zone visée avec le panneau reste précise même à 1 700 de puissance.

## Règles techniques

- **Le serveur décide.** Au toucher, le client envoie seulement la hauteur du curseur ; le serveur vérifie qu'elle est plausible, calcule le point d'atterrissage, la sous-zone et l'animal. Le client joue ensuite le vol.
- Le vol est une **trajectoire calculée**, pas une simulation physique : il arrive toujours au point choisi par le serveur, à grande vitesse comme à petite.
- La durée du vol reste courte même pour un très long saut (quelques secondes) : la vitesse augmente avec la distance.
- Le retour au spawn est automatique, après la révélation de l'animal : fondu au noir d'environ 0,5 s, téléportation à l'aire de saut, sans bouton ([[Décisions]], D-17).

## Saut automatique et saut chanceux

- **Saut automatique** (passe) : enchaîne les sauts avec un bonus de jauge moyen, jamais le maximum ([[Monétisation]]).
- **Saut chanceux** : en haut à droite de l'écran pendant la jauge, une offre « × 100 chance » pour quelques Robux, avec un bouton « Détails » qui montre les chances. Le prochain saut a alors de bien meilleures chances de mutation et de taille ([[Animaux]]). Des lots de sauts chanceux s'achètent aussi dans la boutique ([[Monétisation]]).
