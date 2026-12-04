# Saut

Le cœur du jeu : la même jauge que le lancer des références, mais c'est le joueur qui part. Voir [[Map]], [[Entraînement]], [[Animaux]] et [[HUD]].

## Déroulé

1. **Aire de saut** : le joueur passe la limite du spawn (l'aire, à l'entrée du couloir) et entre en mode saut : il est placé au milieu de l'aire, ne bouge plus, et la caméra glisse derrière lui, puis respire doucement. La jauge apparaît au centre de l'écran, avec « Clique pour sauter ! » (« Touche l'écran pour sauter ! » sur téléphone) en dessous.
2. **Jauge** : un curseur monte et descend en continu le long d'une jauge verticale (rouge en bas, vert en haut), avec le bonus à côté (« +14 »). Au clic, il s'arrête et le résultat grossit (« Parfait ! » tout en haut). **Effet fictif** (D-27) : la jauge ne change rien au saut.
3. **Charge** (2,2 s) : bandes de cinéma, le joueur prend une **pose de puissance** (vue de tous) : d'abord la posture, jambes écartées, genoux pliés, buste penché, poings serrés aux hanches ; puis le cri, buste redressé, tête levée, bras écartés, plus bas encore ; tremblement qui grandit et aura dorée qui pulse autour de lui ; à ses pieds un anneau d'or qui pulse, des étincelles qui montent, des anneaux d'énergie qui s'élèvent en tourbillon, de petits éclairs autour du corps, des cubes du sol qui lévitent autour de lui (pas devant), et le sol qui se fissure au moment du cri. La caméra se pose d'abord sur le joueur, puis tourne de la vue arrière à une contre-plongée devant lui en gardant son torse au centre et en serrant le champ (les cubes qui passeraient devant lui s'effacent), l'image tremble de plus en plus et se fige un instant juste avant le départ. Son de charge qui monte.
4. **Décollage** : flash, coup de flou et de champ (105°), onde de choc blanche puis dorée, colonne d'air, poussière, cubes projetés, secousse, impact sourd et souffle. Animation `appel` puis `vol`, traînées allumées.
5. **Vol**, en trois plans mêlés : la caméra reste au sol et regarde le joueur jaillir, puis le poursuit et passe **de profil au sommet**, où le vol ralentit et le joueur fait un **salto avant** ; enfin elle file devant lui, en bas, et l'attend au point d'arrivée. Lignes de vitesse à l'écran et courants d'air autour de la caméra, vent qui suit la vitesse, couleurs plus vives (plus dures au ralenti), petit souffle à la descente. En haut, un **compteur de distance** qui bat à chaque sous-zone, et une **bannière « ZONE 2 · DÉSERT »** à la couleur de la zone quand le vol en atteint une nouvelle.
6. **Atterrissage** dans une sous-zone : image figée un instant, flash, secousse, cubes du sol (à sa couleur) projetés, deux ondes, poussière, impact sourd (plus le son de sable du serveur) ; pas d'animation de réception (l'ancienne faisait un petit saut) : le joueur se pose et reprend sa pose de repos ; la distance finale grossit en or avec la sous-zone dessous (« Désert 1 »), et la caméra tourne lentement autour du joueur pendant 2 s. Ensuite (T-304) : un animal tiré au sort apparaît et est attrapé (révélation, effets, son). Il va dans le sac à dos ([[Enclos]]).
7. **Retour** : fondu au noir, et le joueur réapparaît sur `RetourSpawn`, au centre du spawn juste devant la ligne de départ, tourné vers le couloir.

## Distance

`distance = puissance choisie × 0,5` studs (D-27 : la jauge n'y ajoute rien ; T-106 : 0,5 stud par point)

- La **puissance maximale** vient du niveau de squat ([[Entraînement]]). 1 point de puissance = 0,5 stud de distance (T-106, `Squat.distance`) : 40 au départ, + 1 par niveau. Une sous-zone fait 60 studs, donc 120 niveaux ([[Progression]]).
- La **puissance choisie** se règle dans un petit panneau (provisoire en place : `PanneauPuissance`, sous les stats à gauche, caché pendant le saut), ouvert par un bouton à côté de la puissance dans le [[HUD]] : un curseur de MIN à MAXIMUM, la sous-zone d'atterrissage affichée en direct (« Atterrissage dans : Forêt 2 »), et un bouton « Maximum ». On peut ainsi viser une sous-zone précise, par exemple celle de ses meilleures [[Chaussures]]. Par défaut : le maximum.
- La distance se mesure depuis la **ligne de départ** (bord avant de l'aire de saut) ; le point d'atterrissage est dans l'axe de l'aire, sur la sous-zone touchée (au bout de la dernière si le saut va plus loin).
- Le **bonus de jauge** affiché va de + 0 à + 20 selon la hauteur du curseur, **« Parfait ! »** dans les 8 % du haut (`JAUGE_BONUS_MAX`, `JAUGE_PARFAIT`). Purement visuel depuis D-27 : plus de bonus de distance ni de chances de mutation × 1,5 (`Config/Mutations.BONUS_PARFAIT` n'est plus lu par le saut).
- En attendant le squat (T-302), la puissance maximale est celle du niveau 1 (40, soit 20 studs) ; le serveur la recalcule dès que l'attribut `NiveauSquat` change.

## Règles techniques

- **Le serveur décide.** Au clic, le client envoie seulement `LancerSaut` ; le serveur vérifie que le joueur est sur l'aire (à 6 studs près) et qu'il n'est pas déjà en saut, puis calcule la distance, le point d'atterrissage et la sous-zone (et, à T-304, l'animal). Le client joue ensuite l'élan et le vol.
- Le vol est une **trajectoire calculée**, pas une simulation physique : le personnage est placé à chaque image sur un arc qui arrive au point du serveur. Durée : 2 s + distance / 300, au plus 5,5 s ; hauteur de l'arc : 30 % de la distance, entre 12 et 120 studs (`Config/Saut`). Le temps du vol est déformé (`Saut.trajetVol`, `VOL_RALENTI`) : même durée totale que celle du serveur, mais rapide au départ et à l'arrivée, ralenti au sommet. Caméra : `Config/Camera` (`SAUT_*`).
- Cinématique : contrôleur `Saut` (plans, corps, caméra) et module `CinemaSaut` (écran `CinemaSaut` : bandes, flash, lignes, compteur, bannière ; effets et sons locaux, retirés au retour). Tout n'est vu que par le joueur qui saute, sauf le mouvement du personnage (salto compris) et les traînées.
- Un saut complet dure environ 8 s pour un petit saut et 11,5 s au plus long (jauge comprise) : le modèle d'équilibrage compte 9 s (`DUREE_SAUT` de `progression.py`), à revoir à T-308.
- Le retour au spawn est automatique : fondu au noir de 0,4 s, téléportation sur `RetourSpawn`, sans bouton ([[Décisions]], D-17). Si le joueur est encore dans le couloir 3 s après la fin prévue, le serveur l'y ramène.
- La pose de la charge n'est pas une animation : le contrôleur `PoseCharge` la pose par le code sur les articulations (angles dans le module), chez le joueur qui saute dès le clic, et chez chaque autre joueur pendant la charge des autres (attribut `EnSaut`), donc vue de tous ; aura par un `Highlight`. L'animation `jauge` générée a été écartée : ses jambes rentraient dans le buste. Les animations `appel` et `vol` sont préchargées au démarrage et chargées dès l'entrée sur l'aire.

## Saut automatique et saut chanceux

- **Saut automatique** (passe) : enchaîne les sauts avec un bonus de jauge moyen, jamais le maximum ([[Monétisation]]).
- **Saut chanceux** : en haut à droite de l'écran pendant la jauge, une offre « × 100 chance » pour quelques Robux, avec un bouton « Détails » qui montre les chances. Le prochain saut a alors de bien meilleures chances de mutation et de taille ([[Animaux]]). Des lots de sauts chanceux s'achètent aussi dans la boutique ([[Monétisation]]).
