# Direction artistique

Le style commun à la map, aux animaux et aux objets. Le style des écrans sera défini plus tard ([[HUD]]). Voir [[Effets visuels]] et [[Sons et musique]].

## Style

- **Des cubes très simples** pour la map, les animaux, les chaussures et les charges. Pas de mesh complexe : des Parts de Studio, assemblées et regroupées en modèles.
- **Texture de studs** sur les surfaces, à la manière des briques Roblox classiques.
- Couleurs unies et franches. Un biome se reconnaît à ses couleurs dominantes.
- Lisible de loin et sur petit écran : chaque animal se reconnaît à sa silhouette et à ses couleurs.
- Joyeux et sans violence : on attrape les animaux, on ne les chasse pas.

## Ce qui fait la qualité du jeu

La simplicité des formes laisse toute la place à deux choses, qui reçoivent l'essentiel du temps de finition :

1. **Les effets visuels des animaux** : rareté, mutation, taille, capture ([[Effets visuels]]).
2. **Les sons**, surtout ceux de la capture et de la révélation ([[Sons et musique]]).

## Fabrication

- Map et animaux construits dans Studio par le MCP Roblox Studio, d'après un plan ou une planche [[Claude Design]].
- Un animal = un Model de quelques Parts, avec une `PrimaryPart` au centre du corps, rangé dans `ReplicatedStorage.Assets.Animaux` ([[Contrats]]).
- Les versions mutées et les tailles ne sont pas des modèles à part : le code applique la matière, les effets et l'échelle sur le modèle de base.
- Blender n'est pas nécessaire pour ce style. Il reste disponible pour les rendus d'icônes si besoin ([[Images]]).

## À définir

- Palette par biome, une fois les biomes choisis ([[Map]]).
- Couleurs des raretés : proposition Commun gris, Peu commun vert, Rare bleu, Épique violet, Légendaire or, Mythique rose, Secret noir et blanc animé.
- Style des écrans, plus tard.

## Limites techniques à tenir

- Peu de Parts par animal (une vingtaine au plus) : il peut y en avoir une quarantaine par enclos, et cinq enclos.
- Pas plus de quelques sources de lumière dynamiques visibles à la fois.
