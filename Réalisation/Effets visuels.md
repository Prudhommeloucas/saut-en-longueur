# Effets visuels

La priorité de finition du jeu, avec les sons ([[Sons et musique]]). Les formes sont simples ([[Direction artistique]]) : ce sont les effets qui rendent un animal désirable. Voir [[Animaux]].

## Rareté (sur l'animal, en permanence)

Construits à T-402 (2026-12-01, P2) dans `ReplicatedStorage.Assets.Effets.Raretes`, par `assets/plans/effets_raretes.luau`. Chaque rareté ajoute quelque chose à la précédente, pour qu'on la reconnaisse sans lire :

| Rareté | Effet |
| --- | --- |
| Commun | Aucun |
| Peu commun | Anneau clair au sol, quelques cubes menthe |
| Rare | Anneau et cubes bleus qui montent, lumière bleue |
| Épique | Cubes et étoiles violets, halo violet |
| Légendaire | Rayons dorés qui tournent, halo doré, cubes et étoiles d'or |
| Mythique | Aura rose qui pulse, cubes roses, traînée quand il bouge |
| Secret | Couleurs qui changent (cyan, violet, rose), rayons qui tournent à l'envers, étoiles blanches. Un effet propre à chaque secret reste possible plus tard |

Les paillettes sont des carrés (`SquareParticle`), dans l'esprit cubes du jeu. Réglées en plein jour sur l'herbe : un effet trop additif devient blanc et disparaît. Comment les poser sur un animal : [[Contrats]]. À faire par le code (T-404, T-408) : les poser sur les animaux de l'enclos et de la révélation, les réduire au loin et avec « effets réduits ».

Piège de vérification : Studio n'anime les particules que dans le champ de sa **vraie** caméra, fenêtre au premier plan ; `screen_capture` du MCP déplace la caméra un instant et montre souvent des effets vides.

## Mutations (sur l'animal, en permanence)

Refaits à H-043 (2026-12-26, P1) dans `ReplicatedStorage.Assets.Effets.Mutations`, par `assets/plans/vfx_mutations.luau`. Chaque mutation repeint l'animal (corps en dégradé, crinière, rayures et sabots en couleurs franches, studs gardés) et ajoute des effets 2D animés : des planches de 16 images (`assets/images/mutations/vfx/`). Elle se cumule avec la rareté.

| Mutation | Couleurs | Effet |
| --- | --- | --- |
| Doré | or, détails bruns | pièces qui tournent, scintillements, ruban d'or |
| Cristal | turquoise, détails bleu glace | aiguilles de glace qui tournent, brume froide, scintillements |
| Émeraude | vert, détails vert foncé | émeraudes taillées qui tournent, éclats verts |
| Flamme | rouge et jaune | flammes sur le dos, braises |
| Foudre | bleu et jaune | éclairs brefs sur le corps, étincelles jaunes |
| Diamant | bleu clair, détails bleu vif | diamants taillés qui tournent, éclats blancs |
| Galaxie | violet, rose et cyan | volutes de nébuleuse, étoiles, anneau de lumière |

Écartés par KHALDI : textures à motif (découpées par bloc, elles deviennent du bruit), particules plates immobiles, objets 3D (peur du lag). Pas de blanc pur sur l'animal : le Bloom du jeu le fait baver. Émetteurs sur la seule Part `Corps`, deux ou trois par animal (avant H-043 : jusqu'à huit pièces, `MUTATION_PIECES_MAX`, retiré). Les animaux habillés n'ont ni requête ni contact (`CanQuery`, `CanTouch`, H-023).

## Tailles

L'échelle du modèle grandit avec la taille ([[Animaux]]), par `Model:ScaleTo`. À partir de Géant (`Assets.Effets.Tailles`, T-403) : une ombre ronde au sol, de plus en plus marquée jusqu'au Titan, et une poussière avec une onde que le code émet quand l'animal retombe d'un bond (T-408 : fait le 2026-12-09 par `PromenadeAnimaux`, moitié de `Nombre` pour un pas, tout pour un bond de joie). La poussière n'a pas pu être vue dans Studio en mode édition : à vérifier en jeu.

## Chaussures (à la course)

Fait le 2026-12-07 (P2, hors plan) : contrôleur client `EffetsChaussures`, réglages `Chaussures.EFFET_COURSE` par rareté dans `Config/Chaussures` ([[Chaussures]]). Sous chaque chaussure, joué chez chaque client pour tous les joueurs qui courent au sol (vitesse au-dessus de `EFFET_VITESSE`), éteint à l'arrêt et en l'air. Couleurs prises sur la paire : les deux couleurs les plus présentes, les couleurs vives comptant plus que les blancs et les gris des semelles.

| Rareté | Effet |
| --- | --- |
| Commun | Petite poussière, teintée par la paire |
| Peu commun, Rare | Poussière et carrés aux couleurs de la paire qui retombent (plus en Rare) |
| Épique | En plus, étoiles qui brillent |
| Légendaire | En plus, courte traînée au ras du sol |
| Mythique | Le tout plus dense, traînée plus longue |
| Divin, Céleste, Cosmique, Éternel | Ajoutées le 2026-12-09 (P1) : chacune encore plus dense, traînée de 0,55 s à 0,9 s |

Sans `LightEmission` fort : au soleil sur l'herbe, l'effet devient blanc.


## Moments clés

| Moment | Effet proposé |
| --- | --- |
| Charge et décollage | **Refait** (H-044, 2026-12-26, `EffetsSaut` et `PoseCharge`) : le sol de l'aire se brise à la flexion (dalles, terre, fissures, roches, couronne de poussière, chute de la falaise), se creuse, puis catapulte le joueur (vague de dalles, roches, filets d'air) ; caméra d'un seul plan, ralenti vu du dessus. L'ancienne aura dorée, ses anneaux, ses éclairs et ses cubes sont retirés : trop brouillon ([[Saut]]) |
| Anneaux du vol | **Fait** (D-40, 2026-12-06, module client `AnneauxSaut`) : **tourbillons de vent**, sans Neon : quatre filets d'air en spirale tournent autour du cercle et l'enroulent, faits de traits d'air pâles couchés dans le sens du vent, de feuilles (Grass) et de grains de poussière (Sand) qui culbutent, chaque filet laissant une traînée d'air ; le prochain tourne plus vite et plus dense. Traversé : tout est soufflé vers l'extérieur et retombe (physique locale), onde d'air dans le plan de l'anneau (plus forts en série), rien au centre pour voir le joueur, petite bouffée derrière lui, figure du joueur avec deux filets blancs aux mains (H-045, [[Saut]]), « BOOST ! » (« BOOST x3 ! », « SANS FAUTE ! »), léger flash, flou, secousse, petit coup de champ, lignes de vitesse. Raté : le vent tombe, l'anneau se défait |
| Atterrissage du joueur | **Fait** (même tâche) : image figée, cubes du sol projetés, deux ondes, plus grands avec la distance ; poussière derrière et sur les côtés seulement (H-045), pour voir la réception |
| Révélation de l'animal | **Fait** (T-404, contrôleur `Revelation`, réglages dans `Config/Revelation` ; version courte « 1 in N » le 2026-12-06) : silhouette noire (Highlight) au contour de la couleur de la rareté, qui grandit avec le compteur « 1 in N » ; plus N est grand, plus l'animal grossit et plus les effets sont forts (pouls à chaque puissance de 10, caméra en contre-plongée qui tourne puis pousse, rayons, sol qui tremble, image assombrie) ; puis l'animal prend ses couleurs et bondit, son nom sous le compteur. À la fin, son revenu au-dessus de la tête, jusqu'au clic ou 4 s |
| Mutation ou taille rare | **Fait** (T-404) : petite = éclat et cubes de la couleur de la mutation ; moyenne = caméra rapprochée, tour sur lui-même, nom en gros ; grande = bords assombris, rayons qui tournent derrière l'animal, l'animal grandit jusqu'à sa taille, fanfare provisoire (son `Record`), musique baissée, bannière (locale en attendant T-304) |
| Arrivée dans l'enclos | **Fait** (T-408, 2026-12-10, P2) : l'animal qu'on vient de poser tombe du ciel (35 studs × racine de l'échelle, un demi-tour, nez baissé) avec son ombre au sol qui grandit, s'écrase dans la gerbe `Sable` en criant, puis fait son saut de joie (deux bonds, un tour). Vu de tous les joueurs proches ; réglages `CHUTE_*` dans `Config/Promenade` |
| Vente d'un animal | **Fait** (T-305, 2026-12-09, P1, choix de KHALDI parmi quatre idées ; contrôleur `EffetsVente`, réglages `VENTE_*` dans `Config/Effets`) : tampon rouge « VENDU » de travers qui se pose sur la carte (0,12 s), puis la carte glisse vers la droite hors de la liste ; en cascade sur les cartes visibles pour « Vendre tout ». Vendu depuis l'enclos : chez tous les joueurs, l'animal se défait bloc par bloc, là où il se promenait (`PromenadeAnimaux.position`), du haut vers le bas (chaque bloc tombe en tournant, rétrécit et s'efface, 1,4 s en tout) et cinq pièces dorées montent en tournant |
| Jauge parfaite | Éclat au lâcher, traînée derrière le joueur pendant le vol |
| Montée de niveau au squat | Anneau lumineux qui monte le long du joueur |
| Chance du serveur active | Lueur colorée sur l'aire de saut, visible par tous |
| Animal secret ou Titan | Annonce à tout le serveur : bandeau en haut de l'écran et fanfare chez tous les joueurs (en place le 2026-12-10, `Config/Annonce`, [[HUD]]) |

Déjà dans la place, faits pour l'ancien jeu : sable soulevé, confettis, éclat d'appel parfait, aura et traînée du corps (cette traînée ne sert plus depuis H-045 : elle cachait le joueur en vol) (`ReplicatedStorage.Assets.Effets`, joués par le contrôleur `Effets` ; script de construction `outils/studio/effets_t111.luau`). Ils servent de point de départ pour l'atterrissage, la jauge parfaite et la révélation ([[Ancien jeu]]).

## Atterrissage selon le biome

**Fait** (H-057, 2026-12-28, P2, réglages dans `Config/Atterrissage`). La gerbe de l'atterrissage prend la matière du biome : cubes aux couleurs du sol, particules carrées et son d'impact ([[Sons et musique]]). Neige qui retombe à la Banquise, lave lumineuse au Volcan et aux Enfers, boue au Marais, guimauve et bonbons, cristaux en verre, poussière lente sur la Lune, étoiles qui montent dans la Galaxie. Cubes et particules vus du seul joueur qui saute (`Saut`, `CinemaSaut.gerbe`) ; la gerbe du serveur, jaune sable partout jusque-là, prend la couleur du biome pour tous. Sans effet sur la distance ni les animaux.

## Météo des biomes

**Fait** (H-052, 2026-12-28, P3, contrôleur client `Meteo`, réglages dans `Config/Meteo`). Au-dessus d'une zone du couloir (biome lu par `Ambiance`), des particules tombent ou flottent autour de la caméra, à pied comme en vol ; rien au spawn. Particules carrées, comme les cubes de la map : neige (Banquise, Montagne), sable soufflé (Désert, Canyon), braises qui montent et cendres (Volcan), étincelles de lave qui jaillissent et retombent en arc (Enfers de lave), feuilles qui culbutent (Forêt, Jungle, Royaume des géants), pluie (Orage, Jungle), lucioles (Marais, Forêt enchantée), pollen (Plaine, Savane), plumes (Nuages), confettis (Bonbons), étincelles (Cristaux, Planètes, Galaxie), poussière (Lune, Planètes) et étoiles filantes (Galaxie). Débit × 0,6 sur téléphone. Un biome se règle dans `Config/Meteo.BIOMES` (genre, couleur, débit) ; ajouter un genre dans `GENRES`. Idée liée : [[Mathieu - Événements météo]].

## Règles

- Un effet ne cache jamais le joueur ni l'animal.
- Les effets permanents des animaux de l'enclos sont réduits au loin et sur téléphone (moins de particules).
- Un réglage « effets réduits » divise le nombre de particules.
- Les effets prêts à cloner vont dans `ReplicatedStorage.Assets.Effets` ([[Contrats]]). L'ancien code `Util/Effets.luau` et le contrôleur `Effets` peuvent servir de base ([[Architecture du code]]).
