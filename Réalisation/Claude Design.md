# Claude Design

Comment on utilise Claude Design pour dessiner la map et les écrans avant de les construire. Voir [[Map]], [[HUD]] et [[Outils]].

## Ce que c'est, et ce que ce n'est pas

Claude Design est un espace de dessin en deux dimensions : des planches sur une grande toile, que l'on fait évoluer en discutant avec Claude. Le type « Design » est disponible depuis Claude Code, qui peut créer une planche et la relire.

**Claude Design ne produit pas de 3D.** « Importer » veut dire ici : Claude relit la planche et la reconstruit dans Studio par le MCP Roblox Studio. Les planches suivent donc les règles ci-dessous pour que la relecture soit fiable.

## Usage 1 : le plan de la map

- **Vue de dessus, à l'échelle** : 1 pixel = 1 stud. Le couloir va de gauche à droite.
- **Une forme par élément**, de couleur unie, avec son nom écrit dessus : `Enclos1`, `PosteSquat`, `AireSaut`, `Zone1`, `SousZone1`… Les captures de `inspiration/` servent de repère pour la disposition.
- **Une légende** en tableau sur la même planche :

| Nom | Tag ([[Contrats]]) | Hauteur (studs) | Couleur | Attributs |
| --- | --- | --- | --- | --- |
| `SousZone1` | `SousZone` | 1 | Vert clair | `Zone` = 1, `SousZone` = 1 |

- **Une vue de côté** pour ce qui a du relief : murs, aire de saut.

Du plan à Studio :

1. On dessine et ajuste le plan avec Claude Design.
2. Claude relit la planche et écrit un relevé (position, taille, tag, attributs de chaque élément) dans `assets/plans/`. Ce relevé est la trace durable du plan.
3. Claude construit la map en Parts simples par le MCP Roblox Studio, tags et attributs compris.
4. On joue dans la map en blocs et on corrige distances et proportions, sur la planche puis dans Studio.

## Usage 2 : les animaux

Une planche par zone : les huit animaux et le secret, en cubes, vus de face et de profil, à la même échelle, avec trois ou quatre couleurs chacun. On voit tout de suite si la famille va ensemble et si la rareté se lit. Claude les construit ensuite en Parts dans Studio.

Depuis la zone 5, c'est l'inverse : on écrit d'abord le script de construction (`assets/plans/animaux_zN.luau`), et `assets/plans/planche_animaux.ps1` en tire la planche (vue de face, de profil, nombre de Parts). Une retouche se fait dans le script, puis on régénère la planche et on la republie.

## Usage 3 : écrans et vitrine

- Maquettes des écrans du [[HUD]] aux tailles réelles (téléphone, tablette, ordinateur), avant construction dans Studio.
- Icônes, logo, miniatures de la page du jeu ([[Images]]).

## Limites

- Pas de volume : une planche ne dit rien de la hauteur sans vue de côté ni légende.
- Un plan trop détaillé se relit mal : dessiner les grandes masses, le détail se fait dans Studio.
- Chaque planche consomme du quota Claude : une planche par sujet, pas une par objet.
