# Saut

Le cœur du jeu : la même jauge que le lancer des références, mais c'est le joueur qui part. Voir [[Map]], [[Entraînement]], [[Animaux]] et [[HUD]].

## Déroulé

1. **Aire de saut** : le joueur passe la limite du spawn (l'aire, à l'entrée du couloir) et entre en mode saut : il est placé au milieu de l'aire, ne bouge plus, et la caméra se fige derrière lui. La jauge apparaît au centre de l'écran, avec « Clique pour sauter ! » (« Touche l'écran pour sauter ! » sur téléphone) en dessous.
2. **Jauge** : un curseur monte et descend en continu le long d'une jauge verticale (rouge en bas, vert en haut), avec le bonus à côté (« +14 »). Au clic, il s'arrête et le résultat grossit (« Parfait ! » tout en haut). **Effet fictif** (D-27) : la jauge ne change rien au saut.
3. **Élan** (2,2 s) : le joueur plie les jambes pour prendre son impulsion, avec un léger tremblement, pendant que la caméra tourne lentement autour de lui, de la vue arrière à une vue avant basse, levée vers sa tête.
4. **Vol** : décollage avec un souffle d'air (deux ondes blanches au sol, une bouffée de poussière, champ de vision élargi), animation `appel` puis `vol`, traînées allumées. Le personnage part en arc au-dessus du couloir, la caméra repasse derrière lui et le suit jusqu'à l'atterrissage.
5. **Atterrissage** dans une sous-zone : gerbe et son, animation `atterrissage`, 1,5 s au sol. Ensuite (T-304) : un animal tiré au sort apparaît et est attrapé (révélation, effets, son). Il va dans le sac à dos ([[Enclos]]).
6. **Retour** : fondu au noir, et le joueur réapparaît sur `RetourSpawn`, au centre du spawn juste devant la ligne de départ, tourné vers le couloir.

## Distance

`distance = puissance choisie × 0,5` studs (D-27 : la jauge n'y ajoute rien ; T-106 : 0,5 stud par point)

- La **puissance maximale** vient du niveau de squat ([[Entraînement]]). 1 point de puissance = 0,5 stud de distance (T-106, `Squat.distance`) : 40 au départ, + 1 par niveau. Une sous-zone fait 60 studs, donc 120 niveaux ([[Progression]]).
- La **puissance choisie** se règle dans un petit panneau (provisoire en place : `PanneauPuissance`, sous les stats à gauche, caché pendant le saut), ouvert par un bouton à côté de la puissance dans le [[HUD]] : un curseur de MIN à MAXIMUM, la sous-zone d'atterrissage affichée en direct (« Atterrissage dans : Forêt 2 »), et un bouton « Maximum ». On peut ainsi viser une sous-zone précise, par exemple celle de ses meilleures [[Chaussures]]. Par défaut : le maximum.
- La distance se mesure depuis la **ligne de départ** (bord avant de l'aire de saut) ; le point d'atterrissage est dans l'axe de l'aire, sur la sous-zone touchée (au bout de la dernière si le saut va plus loin).
- Le **bonus de jauge** affiché va de + 0 à + 20 selon la hauteur du curseur, **« Parfait ! »** dans les 8 % du haut (`JAUGE_BONUS_MAX`, `JAUGE_PARFAIT`). Purement visuel depuis D-27 : plus de bonus de distance ni de chances de mutation × 1,5 (`Config/Mutations.BONUS_PARFAIT` n'est plus lu par le saut).
- En attendant le squat (T-302), la puissance maximale est celle du niveau 1 (40, soit 20 studs) ; le serveur la recalcule dès que l'attribut `NiveauSquat` change.

## Règles techniques

- **Le serveur décide.** Au clic, le client envoie seulement `LancerSaut` ; le serveur vérifie que le joueur est sur l'aire (à 6 studs près) et qu'il n'est pas déjà en saut, puis calcule la distance, le point d'atterrissage et la sous-zone (et, à T-304, l'animal). Le client joue ensuite l'élan et le vol.
- Le vol est une **trajectoire calculée**, pas une simulation physique : le personnage est placé à chaque image sur un arc qui arrive au point du serveur. Durée : 1,2 s + distance / 300, au plus 4 s ; hauteur de l'arc : 30 % de la distance, entre 12 et 120 studs (`Config/Saut`). Caméra : `Config/Camera` (`SAUT_*`).
- Le retour au spawn est automatique : fondu au noir de 0,4 s, téléportation sur `RetourSpawn`, sans bouton ([[Décisions]], D-17). Si le joueur est encore dans le couloir 3 s après la fin prévue, le serveur l'y ramène.
- Provisoire : la flexion de l'élan est faite par le code (articulations R15), visible du seul joueur, en attendant l'animation `jauge` (T-407) ; le souffle d'air n'est vu que par le joueur qui saute.

## Saut automatique et saut chanceux

- **Saut automatique** (passe) : enchaîne les sauts avec un bonus de jauge moyen, jamais le maximum ([[Monétisation]]).
- **Saut chanceux** : en haut à droite de l'écran pendant la jauge, une offre « × 100 chance » pour quelques Robux, avec un bouton « Détails » qui montre les chances. Le prochain saut a alors de bien meilleures chances de mutation et de taille ([[Animaux]]). Des lots de sauts chanceux s'achètent aussi dans la boutique ([[Monétisation]]).
