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

Construits à T-403 (2026-12-02, P2) dans `ReplicatedStorage.Assets.Effets.Mutations`, par `assets/plans/effets_mutations.luau`. Chaque mutation change la matière de tout l'animal (sauf les yeux) et ajoute ses particules. Elle se cumule avec la rareté.

| Mutation | Effet |
| --- | --- |
| Doré | Corps or (`Foil`), traits clairs qui glissent comme un reflet, étoiles dorées qui scintillent |
| Cristal | Corps de verre bleu glace un peu transparent, éclats qui scintillent, poudre de cristal qui tombe, lueur froide |
| Émeraude | Corps de pierre verte translucide, éclats verts, petits cubes d'émeraude qui montent en tournant, lueur verte |
| Flamme | Corps rouge orangé, flammes et cubes de feu qui sortent du dos, braises qui tombent, lumière orange |
| Foudre | Corps bleu électrique, éclats bleus très brefs partout sur le corps, petits carrés qui sautent, flash bleu qui fait clignoter l'animal |
| Diamant | Corps blanc brillant, reflets aux couleurs de l'arc-en-ciel, grandes étoiles d'éclat, poudre colorée dans tous les sens |
| Galaxie | Corps bleu nuit piqué de minuscules étoiles qui s'allument, poussière d'étoiles qui part dans tous les sens, nébuleuse violette et rose autour |

Émeraude et Diamant sont proposées par Loucas (`Idées/Loucas - Mutations Émeraude et Diamant.md`) : effets prêts, chances et valeurs à décider en équipe. Foudre n'a plus de traits blancs (jugés laids par Loucas).

Réglé en plein jour : la texture de feu de Roblox est pâle au soleil, d'où les cubes de feu peu lumineux qui la doublent.

## Tailles

L'échelle du modèle grandit avec la taille ([[Animaux]]), par `Model:ScaleTo`. À partir de Géant (`Assets.Effets.Tailles`, T-403) : une ombre ronde au sol, de plus en plus marquée jusqu'au Titan, et une poussière avec une onde que le code émet quand l'animal retombe d'un bond (T-408). La poussière n'a pas pu être vue dans Studio en mode édition : à vérifier en jeu.

## Moments clés

| Moment | Effet proposé |
| --- | --- |
| Charge et décollage | **Fait** (cinématique du saut, 2026-12-04, `CinemaSaut`) : pose de puissance et aura dorée (`PoseCharge`), anneau d'or, étincelles, anneaux d'énergie en tourbillon, petits éclairs, sol fissuré, cubes qui lévitent puis projetés, onde de choc, colonne d'air, flash, lignes de vitesse ([[Saut]]) |
| Anneaux du vol | **Fait** (D-40, 2026-12-06, module client `AnneauxSaut`) : anneaux de 20 blocs Neon de deux teintes (or, cyan, rose, vert, violet dans l'ordre), voile et lumière au centre, qui tournent ; le prochain brille et pulse, le viseur prend sa couleur. Traversé : blocs projetés en tournant, deux ondes dans le plan de l'anneau, gerbe d'étincelles (plus grands en série), étincelles derrière le joueur, vrille du joueur, « BOOST ! » (« BOOST x3 ! », « SANS FAUTE ! »), flash de sa couleur, flou, secousse, coup de champ, recul de la caméra, couleurs vives, lignes de vitesse. Raté : il passe au gris et s'éteint |
| Atterrissage du joueur | **Fait** (même tâche) : image figée, cubes du sol projetés, deux ondes, poussière, plus grands avec la distance |
| Révélation de l'animal | **Fait** (T-404, 2026-12-05, contrôleur `Revelation`, durées dans `Config/Revelation`) : approche vue par les yeux de l'animal vers le joueur effrayé, bords de l'écran de la couleur de la rareté (changeante pour le secret ; pour une mutation rare, vignette qui bat à chaque pas dans sa couleur et compteur « 1 in N »), plus longue pour les raretés hautes ; puis coupe sur l'animal de face, qui bondit, habillé de ses effets. À la fin, l'animal seul à l'écran, son revenu au-dessus de la tête, jusqu'au clic du joueur ou 7 s |
| Mutation ou taille rare | **Fait** (T-404) : petite = éclat et cubes de la couleur de la mutation ; moyenne = caméra rapprochée, tour sur lui-même, nom en gros ; grande = bords assombris, rayons qui tournent derrière l'animal, l'animal grandit jusqu'à sa taille, fanfare provisoire (son `Record`), musique baissée, bannière (locale en attendant T-304) |
| Arrivée dans l'enclos | L'animal tombe du ciel avec un petit impact |
| Jauge parfaite | Éclat au lâcher, traînée derrière le joueur pendant le vol |
| Montée de niveau au squat | Anneau lumineux qui monte le long du joueur |
| Chance du serveur active | Lueur colorée sur l'aire de saut, visible par tous |
| Animal secret ou Titan | Annonce à tout le serveur |

Déjà dans la place, faits pour l'ancien jeu : sable soulevé, confettis, éclat d'appel parfait, aura et traînée du corps (`ReplicatedStorage.Assets.Effets`, joués par le contrôleur `Effets` ; script de construction `outils/studio/effets_t111.luau`). Ils servent de point de départ pour l'atterrissage, la jauge parfaite et la révélation ([[Ancien jeu]]).

## Règles

- Un effet ne cache jamais le joueur ni l'animal.
- Les effets permanents des animaux de l'enclos sont réduits au loin et sur téléphone (moins de particules).
- Un réglage « effets réduits » divise le nombre de particules.
- Les effets prêts à cloner vont dans `ReplicatedStorage.Assets.Effets` ([[Contrats]]). L'ancien code `Util/Effets.luau` et le contrôleur `Effets` peuvent servir de base ([[Architecture du code]]).
