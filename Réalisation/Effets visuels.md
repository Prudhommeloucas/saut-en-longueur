# Effets visuels

La priorité de finition du jeu, avec les sons ([[Sons et musique]]). Les formes sont simples ([[Direction artistique]]) : ce sont les effets qui rendent un animal désirable. Voir [[Animaux]].

## Rareté (sur l'animal, en permanence)

| Rareté | Effet proposé |
| --- | --- |
| Commun | Aucun |
| Peu commun | Légère lueur verte au sol |
| Rare | Particules bleues qui montent lentement |
| Épique | Étincelles violettes et halo |
| Légendaire | Rayons dorés qui tournent, petites étoiles |
| Mythique | Aura rose qui pulse, traînée quand il bouge |
| Secret | Effet unique par animal, couleurs qui changent |

## Mutations (sur l'animal, en permanence)

| Mutation | Effet proposé |
| --- | --- |
| Doré | Matière or brillante, reflets qui passent |
| Cristal | Matière verre ou glace, éclats lumineux |
| Flamme | Feu sur le dos, braises qui tombent |
| Foudre | Arcs électriques entre les cubes, clignotement bleu |
| Galaxie | Texture étoilée qui défile, nébuleuse autour |

## Tailles

L'échelle du modèle grandit avec la taille ([[Animaux]]). Au-delà de Géant : ombre plus marquée, sol qui tremble légèrement quand l'animal bondit.

## Moments clés

| Moment | Effet proposé |
| --- | --- |
| Atterrissage du joueur | Nuage de poussière et onde au sol, plus grands avec la distance |
| Révélation de l'animal | Faisceau de la couleur de la rareté, puis l'animal apparaît en rebondissant. Plus la rareté est haute, plus l'attente et l'effet durent |
| Mutation ou taille rare | Deuxième temps de révélation : éclat, nom de la mutation à l'écran |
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
