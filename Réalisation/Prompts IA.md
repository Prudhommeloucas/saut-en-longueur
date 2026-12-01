# Prompts IA

Les prompts réutilisables du projet, rangés par usage, avec l'IA à laquelle chacun est destiné. On copie le bloc, on remplace les `[CROCHETS]`, on envoie. Voir [[Outils]], [[Claude Design]], [[Modèles 3D]] et [[Direction artistique]].

## Lequel prendre

| # | Prompt | Sert à | IA | À joindre |
| --- | --- | --- | --- | --- |
| 1 | [[Prompt 1 - Planche de concept d'un monde]] | Image de référence d'un monde : vue 3/4, plan, vue au sol | Gemini (image) | Captures des mondes déjà construits |
| 2 | [[Prompt 2 - Construction d'un monde]] | Construire le décor du monde en 3D d'après la planche | Claude + Blender (MCP), ou Claude Design pour le plan | La planche du prompt 1 |
| 3 | [[Prompt 3 - Planche d'un personnage]] | Image de référence d'un compagnon ou d'une mascotte, 6 vues | Gemini (image) | Rien, ou un compagnon déjà fait |
| 4 | [[Prompt 4 - Construction et animations d'un personnage]] | Modèle 3D découpé en parties, animations de déplacement | Claude + Blender (MCP), ou Claude Design pour la planche | La planche du prompt 3 |
| 5 | [[Prompt 5 - Actions et effets d'un personnage]] | Suite du prompt 4 : animations d'action et effets visuels | Même conversation que le prompt 4 | Rien de plus |
| 6 | [[Prompt 6 - Planche d'un objet d'équipement]] | Image de référence d'un objet porté (propulseur, chaussures, ailes), 6 vues. Contient les trois propulseurs du monde 1 déjà remplis | Gemini (image) | Rien, ou un objet de la même famille |

## Les deux chaînes

- **Monde** : prompt 1 (Gemini) → on choisit la planche → prompt 2 (Claude) avec la planche jointe.
- **Personnage** : prompt 3 (Gemini) → on choisit la planche → prompt 4 (Claude) avec la planche jointe → prompt 5 dans la même conversation, une fois le modèle validé.

## Quelle forme de Claude

- **Claude Code avec le MCP Blender** (chaîne du projet, [[Modèles 3D]]) : Claude modélise dans Blender, compare aux captures, exporte en `.fbx`. C'est la voie qui donne un vrai fichier 3D.
- **Claude Design** : ne produit pas de 3D ([[Claude Design]]). Il sert à redessiner la planche à l'échelle, avec les dimensions en studs, avant Blender.
- **Claude (claude.ai)** : peut écrire un aperçu animé et un tableau d'images clés, utile pour régler les animations avant de les refaire dans Studio ([[Animations]]).

## Conseils

- Les prompts sont en anglais : Gemini suit mieux les consignes de style dans cette langue. Les noms de meshes restent ceux de [[Contrats]].
- Toujours remplir les couleurs avec la palette de la [[Direction artistique]] et l'ambiance du monde concerné ([[Mondes]]).
- Ne rien demander de violent ou d'inquiétant : le jeu est joyeux et sportif.
- Une image de Gemini est une intention, pas un plan coté. Les tailles viennent du prompt 2 ou 4, pas de l'image.
- Un prompt amélioré se corrige ici, pour que les trois postes en profitent. Un nouveau prompt s'ajoute dans `Réalisation/Prompts/` et dans le tableau.

## Origine

Ces prompts viennent d'un autre jeu (arènes et monstres à combattre) et ont été adaptés au saut en longueur le 2026-11-13. Les textes de départ, mot pour mot, sont dans [[Prompts d'origine (arènes et monstres)]].

## Stade du monde 1 (T-105)

Prompts remplis le 2026-11-18, d'après la toile « Plan du stade » ([[Construction du monde 1]]). Ils remplacent les blocs posés par `assets/plans/construction_t105.luau`. Joindre la planche du module de tribune (`assets/modeles/planches/`) aide à garder le style. Les chiffres et les inscriptions sont ajoutés dans Studio (texte), jamais dessinés : les plaques restent vides.

### Arche d'entrée (`stade_arche`)

Au début de la piste (X = 0), on passe dessous en courant. Le haut garde un cadre vide pour l'écran géant (T-106).

```text
Create a prop turnaround sheet of an original stadium entrance arch for a Roblox long jump game: "Runway Gate", the big arch players run through at the start of the run-up track of world 1 ("Beginner Stadium"). It is the main landmark seen from the spawn plaza.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sporty. No text, no letters, no numbers, no logos, no brand, no olympic rings, no people, no ground, no shadow, no lights, no flags.

Design: a wide rectangular gate: about 28 units wide, 30 high and 8 deep, with a clear opening 22 wide and 24 high for the track to pass under.
Main body: two thick square pillars with rounded edges, bright blue (#1E90FF), each with a wide white band near the bottom (#FFFFFF) and three short horizontal orange speed stripes near the top (#FF7A1A).
Top beam: one thick golden beam (#FFC83D) across the top, slightly wider than the pillars, with a thick white edge (#FFFFFF).
Screen frame: on top of the beam, centered, an empty dark blue rectangular frame (#16213E) about 16 wide and 8 high, flat and clearly separate, where a giant screen will be added later. Leave the frame empty.
Special feature: a big blank golden plaque in the middle of the beam's front face, slightly raised, left blank.
Small details: a chunky rounded cap on top of each pillar, golden; a thin orange stripe along the bottom of the beam.
Colors: at most five colors: #1E90FF, #FFC83D, #FFFFFF, #FF7A1A, #16213E.

Sheet layout: 6 views of the SAME object, same size, evenly spaced on one image in 2 rows: front, back, left side, right side, 3/4 front, top. Keep every part clearly separated and readable (left pillar, right pillar, white bands, speed stripes, pillar caps, top beam, beam edge, blank plaque, screen frame) so it can be rebuilt in 3D with few polygons.
```

### Panneaux de distance (`stade_panneau_petit`, `stade_panneau_grand`)

Une seule planche pour les deux panneaux, à la même échelle. Le petit est posé tous les 10 m, le grand à 50 m, côté nord du bac ; la face est tournée vers le joueur qui arrive. Le chiffre est ajouté dans Studio.

```text
Create a prop sheet of two original distance signs for a Roblox long jump game, placed along the sand pit of world 1 ("Beginner Stadium"), at the same scale, side by side. Same cartoon style as the attached grandstand module.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple rounded shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sporty. No text, no letters, no numbers, no logos, no brand, no ground, no shadow.

1. "Small Distance Sign": a single round grey pole (#5B6577) about 3 units tall holding a flat rounded rectangular sign about 4 wide and 3 high, golden yellow (#FFC83D) with a thick white rim (#FFFFFF). The sign face is blank. A small rounded cap on top of the pole.
2. "Big Distance Sign": a thicker grey pole (#5B6577) about 4 units tall holding a big flat rounded sign about 5 wide and 8 high, bright orange (#FF7A1A) with a thick white rim (#FFFFFF) and a small golden star (#FFC83D) at the top of the sign. The sign face is blank.
Both signs have a small flat round foot at the bottom of the pole.

Sheet layout: the two signs side by side, each shown three times: front, side and 3/4 view (6 images in total, 2 rows: row 1 = small sign, row 2 = big sign). Keep every part clearly separated and readable (pole, cap, foot, sign board, rim, star) so they can be rebuilt in 3D with few polygons.
```

### Tunnel de sortie à 100 m (`stade_tunnel`)

Il ferme le stade et sert d'arche au premier palier ([[Construction du monde 1]], « Le voyage par paliers »). Le bac passe dessous ; le haut est traversé en vol (sans collision), il doit donc rester une simple masse. Le « 100 m » est ajouté dans Studio sur la plaque vide.

```text
Create a prop turnaround sheet of an original monumental stadium exit for a Roblox long jump game: "Stadium Exit Gate", a huge gate at the far end of the sand pit of world 1 ("Beginner Stadium"), at 100 meters. Jumpers fly through it and leave the stadium toward a park. It must look grand and celebratory, like the end of a stadium.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sporty. No text, no letters, no numbers, no logos, no brand, no olympic rings, no people, no ground, no shadow, no lights, no flags.

Design: a massive rectangular gate: about 120 units wide, 72 high and 40 deep, with a tall opening 44 wide and 60 high in the middle where the sand pit passes through.
Main body: two huge pale stone towers on each side of the opening (#E9E4D8) with rounded corners, each decorated with three tall vertical blue stripes (#1E90FF), joined at the top by a thick stone beam.
Top: along the top of the beam, a wide band of alternating orange and white blocks (#FF7A1A, #FFFFFF), like a stadium crown.
Plaque: a very big blank golden plaque (#FFC83D) in the middle of the beam's front face, above the opening, left blank.
Special feature: inside the opening, the edges are lined with a thick orange frame (#FF7A1A) so the opening reads clearly from far away.
Small details: two round golden medallions, one on each tower, left blank; chunky rounded caps on top of each tower.
Colors: at most four colors: #E9E4D8, #1E90FF, #FF7A1A, #FFC83D.

Sheet layout: 6 views of the SAME object, same size, evenly spaced on one image in 2 rows: front, back, left side, right side, 3/4 front, top. Keep every part clearly separated and readable (left tower, right tower, blue stripes, top beam, crown blocks, plaque, opening frame, medallions, tower caps) so it can be rebuilt in 3D with few polygons.
```

## Stade du monde 1 (T-106)

Prompts remplis le 2026-11-22. Ils remplacent les blocs posés par `assets/plans/construction_t106_anneaux.luau` et `construction_t106_stade.luau` ([[Construction du monde 1]], [[Contrats]]). Joindre la planche de l'arche (`stade_arche`) aide à garder le style. Comme pour T-105, aucun texte dessiné : l'écran reste vide, Studio y met le texte.

### Anneau (`stade_anneau`)

Un seul modèle, recoloré dans Studio par série (or, bleu, orange). Il reste décoratif : la `Zone` invisible taguée `Anneau` garde le contact. Le trou doit être grand (diamètre intérieur ≈ 10 studs), le cercle épais et lisible de loin.

```text
Create a prop turnaround sheet of an original floating bonus ring for a Roblox long jump game: "Boost Ring", a big ring floating above the sand pit of world 1 ("Beginner Stadium"). Jumpers fly through its hole to get a boost and coins. Same cartoon style as the attached stadium arch.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sporty. No text, no letters, no numbers, no logos, no brand, no olympic rings, no people, no ground, no shadow, no sparkles, no glow effects.

Design: one thick round ring, standing vertically, about 12 units in outer diameter with a big empty hole about 10 units wide in the middle, and about 1.5 units thick.
Main body: a smooth rounded tube, golden yellow (#FFC83D).
Special feature: four short white arrow-shaped fins (#FFFFFF) on the outer edge, at top, bottom, left and right, all pointing forward in the same direction (the flight direction), like speed fins.
Small details: a thin white stripe running all around the front face of the ring.
Colors: at most two colors: #FFC83D, #FFFFFF.

Sheet layout: 6 views of the SAME object, same size, evenly spaced on one image in 2 rows: front, back, left side, right side, 3/4 front, top. Keep every part clearly separated and readable (ring tube, front stripe, four fins) so it can be rebuilt in 3D with few polygons.
```

### Écran géant (`stade_ecran`)

Posé sur l'arche (X = 0), visible des deux côtés : de la place et de la piste. L'écran lui-même reste une plaque plate et sombre, séparée du cadre, pour y poser les SurfaceGui (`Surface`, tag `EcranGeant`). Taille visée : 28 × 14 studs d'écran, pieds de 3 studs.

```text
Create a prop turnaround sheet of an original giant stadium screen for a Roblox long jump game: "Big Screen", a giant double-sided scoreboard screen standing on top of the stadium entrance arch of world 1 ("Beginner Stadium"). Same cartoon style as the attached stadium arch.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sporty. No text, no letters, no numbers, no logos, no brand, no images on the screen, no people, no ground, no shadow, no lights.

Design: a wide flat screen, about 30 units wide, 16 high and 2 deep, the same on both sides.
Main body: a thick rounded bright blue frame (#1E90FF) all around.
Screen: on both sides, a flat dark navy panel (#16213E) about 28 wide and 14 high, clearly inset in the frame and completely empty.
Special feature: a golden crest on top of the frame (#FFC83D): a simple rounded star in the middle, with two short golden wings.
Small details: a thin golden stripe (#FFC83D) under the frame; two short chunky grey legs (#5B6577) under the frame, with flat round feet, to stand on the arch.
Colors: at most four colors: #1E90FF, #16213E, #FFC83D, #5B6577.

Sheet layout: 6 views of the SAME object, same size, evenly spaced on one image in 2 rows: front, back, left side, right side, 3/4 front, top. Keep every part clearly separated and readable (frame, front screen panel, back screen panel, crest, stripe, legs, feet) so it can be rebuilt in 3D with few polygons.
```

### Projecteur (`stade_projecteur`)

Six exemplaires derrière les tribunes. La tête doit être une pièce séparée du mât (`Tete`, orientée par le code), la face des lampes une troisième pièce (`Lampe`, en Neon dans Studio). Mât d'environ 45 studs, tête de 12 × 7.

```text
Create a prop turnaround sheet of an original stadium floodlight tower for a Roblox long jump game: "Stadium Floodlight", a tall light tower standing behind the grandstands of world 1 ("Beginner Stadium"). Same cartoon style as the attached stadium arch.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sporty. No text, no letters, no numbers, no logos, no brand, no people, no ground, no shadow, no light beams, no glow.

Design: a tall thin tower about 45 units high with a big light head on top.
Mast: a round grey pole (#5B6577), slightly thicker at the bottom, with a wide flat round foot and two blue rings (#1E90FF) along its height.
Head: a wide rounded rectangular box about 12 wide, 7 high and 2.5 deep, dark navy (#16213E), mounted on a short golden hinge (#FFC83D) on top of the pole so it can tilt; the head is clearly a separate piece from the pole.
Lamp face: on the front of the head, a separate flat panel with a grid of 2 rows of 4 big round lamps, pale cream (#FFF8E7), each with a thin golden rim (#FFC83D).
Small details: a small golden cap on top of the head.
Colors: at most five colors: #5B6577, #1E90FF, #16213E, #FFC83D, #FFF8E7.

Sheet layout: 6 views of the SAME object, same size, evenly spaced on one image in 2 rows: front, back, left side, right side, 3/4 front, top. Keep every part clearly separated and readable (foot, pole, blue rings, hinge, head box, lamp panel, lamps, cap) so it can be rebuilt in 3D with few polygons.
```

### Spectateur (`stade_spectateur`)

929 exemplaires assis sur les gradins : il faut un modèle minuscule (viser moins de 60 triangles), recoloré dans Studio (tee-shirt et peau). Un seul morceau, sans bras séparés : la ola soulève le bloc `Public` entier. Hauteur assise ≈ 3,5 studs.

```text
Create a prop turnaround sheet of an original, extremely simple cartoon stadium spectator for a Roblox long jump game: "Crowd Fan", a tiny sitting fan used hundreds of times in the grandstands of world 1 ("Beginner Stadium"). Same cartoon style as the attached stadium arch.

Style: cartoon 3D game asset, very chunky and toy-like, made of very few simple rounded shapes, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Extremely low detail, readable from far away. Joyful. No face details except two dot eyes, no text, no letters, no numbers, no logos, no brand, no clothes details, no seat, no ground, no shadow. Not a real person, not a known character.

Design: a small sitting figure about 3.5 units tall: a rounded box body and a big round head on top, both arms raised up in a happy cheer, all as one simple solid piece with no gaps.
Body: a plain bright blue rounded torso (#1E90FF) (it will be recolored), with short stubby arms of the same color raised above the head.
Head: a big smooth round head, light skin tone (#F2C9A0) (it will be recolored), with two small black dot eyes and no other details.
Colors: at most three colors: #1E90FF, #F2C9A0, black for the eyes.

Sheet layout: 6 views of the SAME object, same size, evenly spaced on one image in 2 rows: front, back, left side, right side, 3/4 front, top. Keep the body, arms and head clearly readable so it can be rebuilt in 3D with very few polygons.
```

## Magasin de la place centrale (T-217)

Prompt rempli le 2026-11-23. Le magasin remplace le bouton Boutique du HUD ([[HUD]], [[Décisions]]) : il se pose au nord-ouest de la place, derrière les quatre stands, ouvert vers le centre. Joindre la planche de l'arche (`stade_arche`) aide à garder le style. Aucun texte dessiné : l'enseigne reste vide, Studio y met le nom.

### Magasin (`place_magasin`)

```text
Create a prop turnaround sheet of an original small sports shop building for a Roblox long jump game: "Jumper Shop", the shop on the round spawn plaza of world 1 where players buy jump shoes, jetpacks, training gear and outfits. Players walk up to its open front counter.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sporty. No text, no letters, no numbers, no logos, no brand, no people, no ground, no shadow, no lights.

Design: a compact one-storey shop, about 32 units wide, 22 high and 18 deep. The whole front is open, like a market stall, with a wide counter.
Main body: three walls (back, left, right) in white (#FFFFFF) with a thick bright blue base band (#1E90FF), and a flat roof with a rounded edge.
Awning: above the open front, a big striped awning sloping forward, alternating orange (#FF7A1A) and white (#FFFFFF) stripes, with a scalloped bottom edge.
Sign: on top of the roof, centered, a big blank golden sign board (#FFC83D) with a thick dark blue frame (#16213E), slightly tilted forward, left blank.
Counter: a long low counter across the front, blue (#1E90FF) with a golden top (#FFC83D).
Shelves: on the back wall, four separate display niches side by side, each with one simple oversized item: a pair of chunky sneakers, a small backpack jetpack with two nozzles, a dumbbell, a sports jersey on a hanger. Items are simple shapes in the same palette.
Small details: two short rounded pillars at the front corners holding the awning, golden caps on top; a simple step in front of the counter.
Colors: at most five colors: #FFFFFF, #1E90FF, #FF7A1A, #FFC83D, #16213E.

Sheet layout: 6 views of the SAME object, same size, evenly spaced on one image in 2 rows: front, back, left side, right side, 3/4 front, top. Keep every part clearly separated and readable (walls, base band, roof, awning, sign, counter, four shelf niches and their items, front pillars, step) so it can be rebuilt in 3D with few polygons.
```

## Tableau des quêtes et cadeau de la place centrale (T-218, T-219)

Prompts remplis le 2026-11-23. Ils remplacent le bouton Quêtes et le bouton Cadeau du HUD ([[HUD]], [[Décisions]]). Joindre la planche du magasin (`place_magasin`) aide à garder le style. Aucun texte dessiné : le tableau reste vide, Studio y affiche les quêtes.

### Tableau des quêtes (`place_tableau`)

```text
Create a prop turnaround sheet of an original quest board for a Roblox long jump game: "Challenge Board", a big notice board on the round spawn plaza of world 1 where players read their daily and weekly challenges and claim rewards. The quests are shown later on the empty board surface by the game.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sporty. No text, no letters, no numbers, no logos, no brand, no people, no ground, no shadow, no lights, no paper notes, no pictures on the board.

Design: a large freestanding board, about 22 units wide, 16 high and 3 deep, facing forward.
Main body: two thick square posts in bright blue (#1E90FF) with rounded edges and golden caps (#FFC83D), planted on two small blue feet.
Board: between the posts, a big flat rectangular board, dark blue (#16213E), perfectly flat and empty on the front, about 18 wide and 10 high, framed by a thick white rounded frame (#FFFFFF).
Header: above the board, a wide golden arched plaque (#FFC83D) with a white edge, left blank.
Special feature: on top of the header, centered, a chunky orange star (#FF7A1A) with a white outline.
Small details: a short orange roof edge above the header; two small round golden bolts on each post.
Colors: at most five colors: #1E90FF, #16213E, #FFFFFF, #FFC83D, #FF7A1A.

Sheet layout: 6 views of the SAME object, same size, evenly spaced on one image in 2 rows: front, back, left side, right side, 3/4 front, top. Keep every part clearly separated and readable (posts, feet, post caps, board, board frame, header plaque, star, roof edge, bolts) so it can be rebuilt in 3D with few polygons.
```

### Cadeau (`place_cadeau`)

```text
Create a prop turnaround sheet of an original giant gift box for a Roblox long jump game: "Play Gift", a big present on the round spawn plaza of world 1 that players open every few minutes to get a reward. The lid flies off when it opens, so the lid must be a clearly separate part.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and festive. No text, no letters, no numbers, no logos, no brand, no people, no ground, no shadow, no lights.

Design: a cube-shaped gift about 7 units wide, 7 deep and 6 high, plus a bow on top, sitting on a low round pedestal.
Box: bright purple (#9B5CFF) with rounded edges, crossed by a wide golden ribbon (#FFC83D) on all four sides.
Lid: a separate slightly wider lid in purple (#9B5CFF), with the golden ribbon continuing on it.
Bow: a big chunky golden bow (#FFC83D) on top of the lid, two loops and two short tails.
Pedestal: a low round platform, white (#FFFFFF) with a bright blue edge (#1E90FF), slightly wider than the box.
Small details: a thin white line along the bottom edge of the lid.
Colors: at most four colors: #9B5CFF, #FFC83D, #FFFFFF, #1E90FF.

Sheet layout: 6 views of the SAME object, same size, evenly spaced on one image in 2 rows: front, back, left side, right side, 3/4 front, top. Keep every part clearly separated and readable (box, lid, ribbons, bow loops, bow tails, pedestal, pedestal edge) so it can be rebuilt in 3D with few polygons.
```

## Machines d'entraînement (T-206)

Prompts remplis le 2026-11-24, d'après la toile « Plan de la salle d'entraînement » (https://claude.ai/artifact/M7u49Lk7QE5FZzxFdgSVi6), validée par Loucas. Trois modèles seulement : la finition (peint, chromé, doré) et la taille (× 1,25 à 1,3 pour l'Élite et le VIP) se règlent dans Studio. Le cadre doit donc rester une pièce séparée d'une seule couleur, facile à recolorer. Les pièces qui bougent (barre, plateau, bande) sont séparées et nommées pour `DecorAnime`. Joindre la planche du magasin (`place_magasin`) aide à garder le style.

### Cage à squat (`salle_cage`)

Zones Puissance. Emprise 7 × 5 studs, hauteur 9. Le joueur s'entraîne debout devant : la cage est un décor animé.

```text
Create a prop turnaround sheet of an original squat rack for a Roblox long jump game: "Power Rack", a training machine on the spawn plaza of world 1 ("Beginner Stadium"), where players train their jump power. Same cartoon style as the attached shop.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sporty. No text, no letters, no numbers, no logos, no brand, no people, no ground, no shadow.

Design: an open squat rack about 7 units wide, 5 deep and 9 high, seen as a frame with nothing inside, so a player can stand under the bar.
Main body: two thick square uprights with rounded edges joined at the top by a crossbar and at the bottom by two floor rails, all one single color, bright red (#E5484D).
Barbell: a long dark grey bar (#2B2F38) resting across the uprights at chest height, wider than the rack, with two big round black weight plates (#1F2229) on each end and a thin white rim on each plate (#FFFFFF).
Base: a flat rounded rubber floor mat, dark grey (#3A3F48), slightly larger than the rack.
Small details: two chunky golden J-hooks (#FFC83D) holding the bar; two short safety arms sticking out at knee height, same red as the frame; a rounded cap on top of each upright.
Colors: at most five colors: #E5484D, #2B2F38, #1F2229, #FFFFFF, #FFC83D.

Sheet layout: 6 views of the SAME object, same size, evenly spaced on one image in 2 rows: front, back, left side, right side, 3/4 front, top. Keep every part clearly separated and readable (frame, crossbar, floor rails, safety arms, J-hooks, barbell, weight plates, floor mat) so it can be rebuilt in 3D with few polygons. The barbell with its plates must be one separate part that can move up and down.
```

### Presse à mollets (`salle_presse`)

Zone Vitesse Débutant. Emprise 5 × 7 studs, hauteur 6. Le plateau incliné bascule.

```text
Create a prop turnaround sheet of an original standing calf raise machine for a Roblox long jump game: "Calf Press", a training machine on the spawn plaza of world 1 ("Beginner Stadium"), where players train their running speed. Same cartoon style as the attached shop.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sporty. No text, no letters, no numbers, no logos, no brand, no people, no ground, no shadow.

Design: a compact gym machine about 5 units wide, 7 deep and 6 high.
Main body: a chunky L-shaped frame with rounded edges: a flat base on the floor and a thick vertical column at the back, all one single color, bright blue (#1E90FF).
Foot platform: a wide flat platform near the floor, tilted upward toward the front like a ramp, dark grey (#2B2F38) with a white edge (#FFFFFF). It is a separate part that tilts.
Shoulder pads: two big round padded cushions at shoulder height, attached to a horizontal arm coming from the column, golden yellow (#FFC83D).
Weight stack: a short stack of black rectangular weight plates (#1F2229) inside the column, visible from the side.
Small details: two short handles on the sides, dark grey; a rounded cap on top of the column.
Colors: at most five colors: #1E90FF, #2B2F38, #FFFFFF, #FFC83D, #1F2229.

Sheet layout: 6 views of the SAME object, same size, evenly spaced on one image in 2 rows: front, back, left side, right side, 3/4 front, top. Keep every part clearly separated and readable (frame, foot platform, shoulder arm, shoulder pads, weight stack, handles) so it can be rebuilt in 3D with few polygons.
```

### Tapis de course (`salle_tapis`)

Zones Vitesse Confirmé et Élite, VIP Vitesse. Emprise 5 × 10 studs, hauteur 6. La bande défile, la console clignote.

```text
Create a prop turnaround sheet of an original treadmill for a Roblox long jump game: "Sprint Treadmill", a training machine on the spawn plaza of world 1 ("Beginner Stadium"), where advanced players train their running speed. Same cartoon style as the attached shop.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sporty. No text, no letters, no numbers, no logos, no brand, no people, no ground, no shadow.

Design: a wide, low treadmill about 5 units wide, 10 long and 6 high.
Main body: a long rounded deck close to the floor with thick side rails, and two upright posts at the front holding the console, frame in one single color, light grey (#C7CFD8).
Running belt: a wide flat black belt (#1F2229) on top of the deck, with a few thin white cross lines (#FFFFFF) so its movement can be seen. It is a separate part.
Console: a chunky rounded console box at the top of the posts, dark navy (#16213E), with a big blank glowing cyan screen (#3BE0FF), left blank. Two handlebars come back from the console on each side, dark grey (#2B2F38).
Small details: two orange speed stripes on each side rail (#FF7A1A); small rounded feet under the deck.
Colors: at most six colors: #C7CFD8, #1F2229, #FFFFFF, #16213E, #3BE0FF, #FF7A1A.

Sheet layout: 6 views of the SAME object, same size, evenly spaced on one image in 2 rows: front, back, left side, right side, 3/4 front, top. Keep every part clearly separated and readable (deck, side rails, running belt, posts, console, screen, handlebars, feet) so it can be rebuilt in 3D with few polygons.
```

## Décor animé du stade (T-116)

Prompts remplis le 2026-11-24. Joindre la planche de l'arche (`stade_arche`) pour garder le style. Aucun texte dessiné : la banderole du dirigeable reste vide, Studio y met le nom du jeu. Les pièces qui bougent (hélices, drapeau) doivent être séparées.

### Dirigeable (`stade_dirigeable`)

Il tourne lentement au-dessus du stade, à environ 120 studs de haut ; il doit se lire de loin.

```text
Create a prop turnaround sheet of an original cartoon blimp for a Roblox long jump game: "Stadium Blimp", a friendly airship that slowly circles above the stadium of world 1 ("Beginner Stadium"). Same cartoon style as the attached stadium arch.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple rounded shapes, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from very far away. Joyful and sporty. No text, no letters, no numbers, no logos, no brand, no people, no ground, no shadow, no clouds.

Design: a plump blimp about 60 units long and 20 units in diameter, slightly fatter at the front.
Main body: a smooth balloon in bright orange (#FF7A1A) with three wide white stripes (#FFFFFF) wrapping around it.
Banner: a long flat blank rectangular banner along each side of the balloon, white with a thin blue border (#1E90FF), left blank.
Gondola: a small rounded cabin under the middle, blue (#1E90FF) with a row of round light-blue windows (#BEE6FF).
Propellers: two propellers at the back of the gondola, each with three chunky golden blades (#FFC83D) on a small grey hub (#5B6577), clearly separate so they can spin.
Tail: four rounded tail fins in a cross shape, blue (#1E90FF) with white tips.
Small details: a small golden cone on the nose; a thin golden line along the bottom of the balloon.
Colors: at most six colors: #FF7A1A, #FFFFFF, #1E90FF, #BEE6FF, #FFC83D, #5B6577.

Sheet layout: 6 views of the SAME object, same size, evenly spaced on one image in 2 rows: front, back, left side, right side, 3/4 front, top. Keep every part clearly separated and readable (balloon, stripes, banners, gondola, windows, two propellers, four fins, nose cone) so it can be rebuilt in 3D with few polygons.
```

### Canon à confettis, lanceur de feux d'artifice, drapeau du vent (`stade_canon`, `stade_lanceur`, `stade_drapeau_vent`)

Une seule planche pour les trois, à la même échelle. Le canon est posé par paires le long de la piste (2 à 3 studs de haut), le lanceur derrière les tribunes (discret), le drapeau sur un mât de 12 studs le long du bac (il se tend pendant le vent favorable).

```text
Create a prop sheet of three original stadium props for a Roblox long jump game, placed around the run-up track of world 1 ("Beginner Stadium"), at the same scale, side by side. Same cartoon style as the attached stadium arch.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple rounded shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sporty. No text, no letters, no numbers, no logos, no brand, no people, no ground, no shadow, no confetti, no fire, no smoke.

1. "Confetti Cannon": a small party cannon about 3 units long on a round squat base. The barrel is a short wide tube pointing up at 45 degrees, bright blue (#1E90FF) with two golden rings (#FFC83D) and a wide flared white mouth (#FFFFFF). The base is a chunky orange cylinder (#FF7A1A) with a golden rim. The barrel is a separate part on a small pivot.
2. "Firework Launcher": a discreet launcher about 3 units tall: a cluster of three short dark grey tubes (#5B6577) on a square dark navy base (#16213E), each tube with a thin orange ring (#FF7A1A) at the top. Simple and low.
3. "Wind Flag": a tall thin grey pole (#5B6577) about 12 units tall with a golden ball on top (#FFC83D), holding a rectangular flag about 5 wide and 3 high, half orange (#FF7A1A) and half white (#FFFFFF) split diagonally, shown flying straight out as if in strong wind. The flag is a separate part attached along the pole.

Sheet layout: the three props side by side, each shown three times: front, side and 3/4 view (9 images in total, 3 rows: row 1 = cannon, row 2 = launcher, row 3 = flag). Keep every part clearly separated and readable (cannon base, barrel, rings, mouth; launcher base, three tubes, rings; pole, top ball, flag) so they can be rebuilt in 3D with few polygons.
```

## Mascotte géante (T-115)

Prompt rempli le 2026-11-24 (proposition de Claude, à changer librement : espèce, couleurs, tenue). Environ 60 studs de haut, à côté de l'arche ; elle aura un squelette, donc pose neutre en A, membres bien séparés. Elle doit rester différente du compagnon kangourou (adulte, en tenue de club, plus de détails).

```text
Create a character turnaround sheet of an original giant mascot for a Roblox long jump game: "Bondo", the official mascot of world 1 ("Beginner Stadium"), a huge friendly kangaroo athlete standing next to the stadium entrance arch. It cheers, claps and jumps for joy when players beat records. Same cartoon style as the attached stadium arch.

Style: cartoon 3D game asset, chunky stylized proportions, simple rounded shapes, big head, big expressive eyes, flat cartoon colors, soft studio lighting, pure white background. Like a cheerful stadium mascot costume, joyful, sporty and friendly, nothing scary. No text, no letters, no numbers, no logos, no brand, no ground, no base, no shadow.

Design: an adult kangaroo standing upright on its big back legs, big round head, long ears, strong legs made for jumping, short arms, a thick tail touching the ground for balance.
Body: warm orange-brown fur (#E08A3C), cream belly and muzzle (#FFE7C2), inside of the ears pink (#FFB3A7).
Head: big round friendly eyes, dark brown (#3A2A22) with a white highlight, small black nose, a very wide happy smile, a blue sport headband (#1E90FF) across the forehead.
Special feature: a sleeveless club jersey in bright blue (#1E90FF) with a wide orange diagonal stripe (#FF7A1A) and a blank white circle on the chest (no number, no text).
Arms / legs: short arms with white wristbands (#FFFFFF), big round hands with four fingers; long back legs with big white running shoes with orange soles (#FF7A1A).
Back / tail: the jersey covers the back; long thick tail, same fur color, lighter tip.
Small details: a golden medal on a blue ribbon around the neck (#FFC83D); a small tuft of fur on top of the head.

Sheet layout: 6 views of the SAME model, same size, evenly spaced on one image in 2 rows: front, back, left side, right side, 3/4 front, top. Neutral A-pose for rigging: arms down at about 45 degrees away from the body, legs straight and slightly apart, head straight. Keep every part clearly separated and readable (head, ears, eyes, muzzle, headband, torso, jersey, medal, upper arms, forearms, hands, wristbands, thighs, shins, feet, shoes, tail) so it can be rebuilt in 3D with few polygons.
```

## Parc et lac (T-215)

Prompts remplis le 2026-11-24, d'après la toile « Plan du parc et du lac » (https://claude.ai/artifact/UCm6JugdAtRVrCMso3wYqU), validée par Loucas. Les blocs sont posés (`assets/plans/construction_t215.luau`). Joindre la planche du tunnel (`stade_tunnel`) ou de l'arche pour garder le style. Aucun texte dessiné : la distance des arches et le panneau du monde 2 sont écrits dans Studio.

### Arche de palier (`palier_arche`)

Un seul modèle pour 200 m et 300 m (puis 400 et 500 m), 72 de large et 42 de haut ; le haut est traversé en vol, sans collision.

```text
Create a prop turnaround sheet of an original milestone arch for a Roblox long jump game: "Milestone Gate", a tall arch standing over the long sand landing strip of world 1 ("Beginner Stadium") every 100 meters. Jumpers fly through it; the distance is shown in big on a plaque. Same cartoon style as the attached stadium arch.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from very far away and on a phone. Joyful and sporty. No text, no letters, no numbers, no logos, no brand, no people, no ground, no shadow, no flags.

Design: a wide gate about 72 units wide, 42 high and 9 deep, with a big opening 56 wide and 32 high.
Main body: two thick square pillars with rounded edges, bright blue (#1E90FF), each topped with a chunky golden cap (#FFC83D) and decorated with three short white horizontal stripes (#FFFFFF) near the bottom.
Top beam: a thick orange beam (#FF7A1A) joining the pillars, slightly arched upward in the middle, with a white edge.
Plaque: a very big blank golden plaque (#FFC83D) in the middle of the beam, on both faces, left blank.
Small details: two small golden stars on the beam, one on each side of the plaque; a rounded white base at the foot of each pillar.
Colors: at most four colors: #1E90FF, #FF7A1A, #FFC83D, #FFFFFF.

Sheet layout: 6 views of the SAME object, same size, evenly spaced on one image in 2 rows: front, back, left side, right side, 3/4 front, top. Keep every part clearly separated and readable (two pillars, caps, stripes, bases, beam, plaque, stars) so it can be rebuilt in 3D with few polygons.
```

### Parc (`parc_arbre`, `parc_kiosque`, `parc_montgolfiere`, `parc_cerf_volant`)

Une planche pour les quatre objets, à la même échelle : arbre rond (12 à 20 de haut), kiosque à musique (24 de large, 15 de haut, toit séparé qui tourne), montgolfière (ballon de 20, nacelle séparée), cerf-volant (6 de large).

```text
Create a prop sheet of four original park props for a Roblox long jump game, placed in a sunny park along the sand landing strip of world 1, between 100 and 200 meters, at the same scale, side by side. Same cartoon style as the attached stadium arch.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple rounded shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sunny. No text, no letters, no numbers, no logos, no brand, no people, no ground, no shadow.

1. "Round Tree": a cartoon tree about 16 units tall: a short thick brown trunk (#7A4E26) and one big round puffy crown made of three overlapping balls, bright green (#2F8A45) with lighter green highlights (#4CC96B).
2. "Bandstand": a round open music kiosk about 24 units wide and 15 high: a white round base with two steps (#FFFFFF), eight thin white columns, and a cone-shaped roof in orange and white segments (#FF7A1A, #FFFFFF) with a small golden ball on top (#FFC83D). The roof is a separate part.
3. "Hot Air Balloon": a round balloon about 20 units wide with vertical orange and golden stripes (#FF7A1A, #FFC83D) and a white band around the middle, four thin ropes, and a small brown wicker basket (#8B5A2B) underneath. The basket is a separate part.
4. "Kite": a diamond-shaped kite about 6 units wide, purple and white in four triangles (#9B5CFF, #FFFFFF), with a short tail of three small bows.

Sheet layout: the four props side by side, each shown three times: front, side and 3/4 view (12 images in total, 4 rows). Keep every part clearly separated and readable (trunk, crown; base, steps, columns, roof, top ball; balloon, band, ropes, basket; kite panels, tail) so they can be rebuilt in 3D with few polygons.
```

### Lac (`lac_voilier`, `lac_canard`, `lac_bouee`, `lac_roseaux`)

Une planche pour les quatre objets, à la même échelle : voilier (16 de long, voile séparée), canard (2 de long), bouée (3 de haut), touffe de roseaux (5 de haut).

```text
Create a prop sheet of four original lake props for a Roblox long jump game, placed on a sunny lake on both sides of a sand pier, between 200 and 300 meters, at the same scale, side by side. Same cartoon style as the attached stadium arch.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple rounded shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sunny. No text, no letters, no numbers, no logos, no brand, no people, no water, no ground, no shadow.

1. "Sailboat": a small cartoon sailboat about 16 units long: a rounded white hull (#FFFFFF) with a blue stripe (#1E90FF) along the waterline, a brown wooden mast (#7A4E26) and one big triangular cream sail (#FFF3D6) with an orange stripe (#FF7A1A). The sail is a separate part.
2. "Duck": a cute rubber-duck-like duck about 2 units long, bright yellow (#FFD84A) with an orange beak (#FF7A1A) and two black dot eyes.
3. "Buoy": a round floating buoy about 3 units tall, red and white bands (#E5484D, #FFFFFF) with a small golden light on top (#FFC83D).
4. "Reeds": a clump of tall green reeds about 5 units tall (#5E9E3A) with three brown cattail tips (#7A4E26).

Sheet layout: the four props side by side, each shown three times: front, side and 3/4 view (12 images in total, 4 rows). Keep every part clearly separated and readable (hull, stripe, mast, sail; duck body, head, beak; buoy body, bands, light; reed leaves, cattails) so they can be rebuilt in 3D with few polygons.
```

## Ville et collines (T-216)

Prompts remplis le 2026-11-28, d'après la toile « Plan de la ville et des collines » (https://claude.ai/artifact/9ywHewZEuAuHioeqBMQZTB), validée par Loucas. Les blocs sont posés (`assets/plans/construction_t216.luau`). Joindre la planche de l'arche de palier (`palier_arche`) pour garder le style. Aucun texte dessiné : « 500 m » est écrit dans Studio. Les couleurs des façades se changent dans Studio : un seul jeu d'immeubles sert aux deux rangs et aux deux côtés. L'arche des 400 m reprend `palier_arche`, sans planche.

### Immeubles (`ville_immeuble_etroit`, `ville_immeuble_moyen`, `ville_immeuble_large`)

Trois immeubles de 40, 50 et 62 de large, 50 de profondeur, 45 à 60 de haut ; la façade côté bac porte un balcon où se pose le public (`stade_spectateur`).

```text
Create a prop sheet of three original cartoon city buildings for a Roblox long jump game, lining both sides of the sand landing strip of world 1 between 300 and 400 meters, in a sunny cheerful town. Same cartoon style as the attached milestone arch. Jumpers fly past the front facade.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sunny. No text, no letters, no numbers, no logos, no brand, no people, no ground, no shadow.

All three share the same design language, at the same scale:
- Body: a simple box with softly rounded vertical edges, painted in ONE flat pastel color so it can be recolored (show them in #F4A259, #5DA9E9 and #F28482).
- Roof: a thick rounded cornice in a darker shade of the body color, with a small white rooftop water tank or chimney.
- Windows: rows of big rounded windows in dark blue (#2E4A7A) with white frames, three to five floors.
- Front balcony: one long white balcony with a white railing across the front facade at the second floor, empty (spectators are added later).
- Ground floor: a striped shop awning (white and the body color) over a big shop window and a door.
1. "Narrow Building": about 40 units wide and 48 high, four floors.
2. "Medium Building": about 50 units wide and 55 high, five floors.
3. "Wide Building": about 62 units wide and 45 high, four floors, with a rounded corner tower.

Sheet layout: the three buildings side by side, each shown three times: front, side and 3/4 view (9 images in total, 3 rows). Keep every part clearly separated and readable (body, cornice, rooftop tank, windows, frames, balcony, railing, awning, shop window, door) so they can be rebuilt in 3D with few polygons.
```

### Rue (`ville_voiture`, `ville_enseigne`, `ville_linge`, `ville_tunnel`)

Une planche pour les quatre objets, à la même échelle : voiture (10 de long, 5 de large), enseigne suspendue (5 de large), corde à linge (6 de long), entrée de tunnel routier (56 de large, 30 de haut, ouverture de 32 × 11).

```text
Create a prop sheet of four original street props for a Roblox long jump game, placed in a sunny cartoon town around the sand landing strip of world 1, at the same scale, side by side. Same cartoon style as the attached milestone arch.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple rounded shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sunny. No text, no letters, no numbers, no logos, no brand, no people, no ground, no shadow.

1. "Toy Car": a small rounded cartoon car about 10 units long and 5 wide, like a bubbly toy: a bright red body (#E63946), a light blue glass cabin (#CDEBFF), four chunky black wheels (#16213E) with white hubcaps, round headlights. Not a real car model or brand.
2. "Hanging Shop Sign": a round-cornered sign board about 5 units wide hanging from a short black metal bracket (#16213E) by two small chains, the board painted turquoise (#4ECDC4) with a white border and a simple golden star icon (#F2C230). The board is a separate part.
3. "Clothesline": a thin white rope about 6 units long between two small hooks, with three cartoon clothes pegged on it: a red T-shirt (#E63946), blue shorts (#1E90FF) and a yellow sock (#FFD93D).
4. "Road Tunnel Entrance": a chunky tunnel mouth about 56 units wide and 30 high, light blue-grey stone (#9AA3C2) with big rounded blocks around a dark arched opening (#16213E) about 32 wide and 11 high, a white edge on top and two small round lamps beside the opening.

Sheet layout: the four props side by side, each shown three times: front, side and 3/4 view (12 images in total, 4 rows). Keep every part clearly separated and readable (car body, cabin, wheels, lights; bracket, chains, board, star; rope, hooks, clothes; tunnel blocks, opening, edge, lamps) so they can be rebuilt in 3D with few polygons.
```

### Éolienne et bannière (`collines_eolienne`, `collines_banniere`)

Une planche, à la même échelle : éolienne (mât de 60, pales de 18, rotor séparé qui tourne), bannière sur mât (18 de haut, toile séparée qui se balance).

```text
Create a prop sheet of two original props for a Roblox long jump game, placed on the green "Champions Hills" along the sand landing strip of world 1, between 400 and 500 meters, at the same scale, side by side. Same cartoon style as the attached milestone arch.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple rounded shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from very far away and on a phone. Joyful and sunny. No text, no letters, no numbers, no logos, no brand, no people, no ground, no shadow.

1. "Cartoon Wind Turbine": a friendly wind turbine about 80 units tall: a tapered round white tower (#FFFFFF) with a soft golden band near the top (#F2C230), a rounded white nacelle, and a rotor with three wide rounded white blades with golden tips (#F2C230) around a golden hub. The rotor (hub and blades) is a separate part.
2. "Champion Banner": a white pole about 18 units tall with a golden ball on top (#F2C230), carrying a tall vertical pennant banner about 8 high and 3.5 wide with a swallow-tail bottom and a simple white star in the middle. Show it twice: once red (#E63946), once blue (#1E90FF). The banner cloth is a separate part.

Sheet layout: the two props side by side, each shown three times: front, side and 3/4 view (6 images in total, 2 rows). Keep every part clearly separated and readable (tower, band, nacelle, hub, blades, tips; pole, top ball, banner, star) so they can be rebuilt in 3D with few polygons.
```

### Statues des champions (`collines_statue`)

Un athlète doré original sur son socle, six poses (appel, vol, réception, sprint, victoire, salut) ; socle 12 × 6 × 12, statue de 14 de haut.

```text
Create a character pose sheet of an original golden champion statue for a Roblox long jump game: six statues stand along the sand landing strip on the "Champions Hills", between 400 and 500 meters, celebrating the sport. Same cartoon style as the attached milestone arch.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple rounded shapes, smooth shiny gold (#F2C230 with lighter highlights #FFE58A), soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and heroic, not realistic. No text, no letters, no numbers, no logos, no brand, no medal rings, no flags, no ground, no shadow.

The statue: a stylized sporty athlete with a big round head, a headband and sneakers, about 14 units tall, all in gold, standing on a white rounded square pedestal (#FFFFFF) about 12 wide and 6 high with a golden band at the top edge.
Show the SAME statue in six poses, each on its own pedestal:
1. "Take-off": one foot pushing on the pedestal, the other knee up, arms swinging up.
2. "Flight": body stretched in the air, held above the pedestal by a short golden swoosh.
3. "Landing": both legs forward, arms reaching forward, crouched.
4. "Sprint": running pose, one arm forward, one back.
5. "Victory": both arms raised in a V, chest out.
6. "Salute": one hand waving high, the other on the hip.

Sheet layout: the six poses side by side in 2 rows, each in 3/4 view, plus one front and one side view of pose 5 (8 images in total). Keep every part clearly separated and readable (head, headband, body, arms, legs, sneakers, pedestal, band) so it can be rebuilt in 3D with few polygons.
```

### Monument des 500 m (`collines_monument`)

Il enjambe la fin du bac : 94 de large, 96 de haut avec l'étoile, piliers de 14, ouverture de 66 × 73 ; étoile séparée qui tourne, plaque vierge.

```text
Create a prop turnaround sheet of an original finish monument for a Roblox long jump game: "500 m Monument", a huge golden gate standing over the end of the long sand landing strip of world 1, at 500 meters. Reaching it is the greatest achievement of the world; the distance is written on a plaque. Same cartoon style as the attached milestone arch, but grander and more precious.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple shapes with bevelled edges, flat cartoon colors, smooth shiny look, soft studio lighting, pure white background. Low detail, readable from very far away and on a phone. Joyful, triumphant and sporty. No text, no letters, no numbers, no logos, no brand, no people, no ground, no shadow, no flags, no medal rings.

Design: a monumental gate about 94 units wide, 85 high and 14 deep, with an opening about 66 wide and 73 high.
Pillars: two tall square golden pillars (#F2C230) with rounded edges and vertical grooves, white capitals on top (#FFFFFF), and a laurel leaf garland in lighter gold (#FFE58A) climbing each pillar.
Top beam: a thick golden beam with a white edge, slightly arched, with a big blank white plaque in the middle on both faces, left blank.
Star: a big chunky five-pointed glowing star (#FFE58A) on top of the beam, facing the jumper, on a short golden stem. The star is a separate part.
Base: a wide white stepped platform under the gate, with two small golden trophy cups at the front corners.
Colors: at most four colors: #F2C230, #FFE58A, #FFFFFF, and a touch of #1E90FF on the plaque border.

Sheet layout: 6 views of the SAME object, same size, evenly spaced on one image in 2 rows: front, back, left side, right side, 3/4 front, top. Keep every part clearly separated and readable (pillars, grooves, capitals, garlands, beam, plaque, star, stem, platform, cups) so it can be rebuilt in 3D with few polygons.
```

## Podium, classements et drapeau du record (T-503)

Prompts remplis le 2026-11-29, d'après la toile « Plan du podium et des classements » (https://claude.ai/artifact/8yLMx4hee5iqwJSTWzCESr), validée par Loucas. Les blocs sont posés (`assets/plans/construction_t503.luau`). Joindre la planche de l'arche de palier (`palier_arche`) pour garder le style. Aucun texte ni chiffre dessiné : les numéros des marches, les noms et les classements sont écrits dans Studio.

### Podium (`podium_marches`)

Trois marches (20 de large, 7 de profondeur, 4,5 / 3 / 2 de haut) devant une arche à médailles (26 de large, 16 de haut).

~~~text
Create a prop turnaround sheet of an original winners' podium for a Roblox long jump game, standing at the edge of the central plaza next to the stadium of world 1. After each server contest, the three best jumpers are teleported onto it. Same cartoon style as the attached milestone arch.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful, festive and sporty. No text, no letters, no numbers, no logos, no brand, no people, no ground, no shadow, no flags, no medal rings.

Design: three chunky rounded blocks side by side, about 20 units wide and 7 deep in total: the middle one the tallest (4.5 high) in gold (#F2C230), the left one medium (3 high) in silver (#C9CFD8), the right one the lowest (2 high) in bronze (#D99058). Each block has a white rim on top and a big blank round badge on its front face (numbers are added later).
Behind the blocks: a festive arch about 26 wide and 16 high, two rounded blue pillars (#1E90FF) with golden caps and a thick golden beam on top, a small golden star in the middle of the beam. Hanging under the beam, three big round medals on short ribbons: gold in the middle (bigger and higher), silver on the left, bronze on the right, each with a simple star in relief. Two small confetti cannons on the ground at the foot of the pillars.
Colors: at most five colors: #F2C230, #C9CFD8, #D99058, #1E90FF, #FFFFFF.

Sheet layout: 6 views of the SAME object, same size, evenly spaced on one image in 2 rows: front, back, left side, right side, 3/4 front, top. Keep every part clearly separated and readable (three blocks, rims, badges, pillars, caps, beam, star, ribbons, medals, cannons) so it can be rebuilt in 3D with few polygons.
~~~

### Panneau de classement (`classement_panneau`)

Un tableau sur deux pieds, 7 de large et 13 de haut, écran 7 × 8 ; trois côte à côte dans le jeu.

~~~text
Create a prop turnaround sheet of an original leaderboard board for a Roblox long jump game, standing on the central plaza of world 1 (three of them side by side show the top ten players). Same cartoon style as the attached milestone arch.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sporty. No text, no letters, no numbers, no logos, no brand, no people, no ground, no shadow.

Design: a tall board about 7 units wide and 13 high, on two short chunky golden legs (#F2C230) with round feet. The main part is a big flat dark navy screen (#16213E), about 7 wide and 8 high, left completely blank (the list is added later), inside a rounded golden frame. On top, a rounded golden header strip with a blank white round badge in the middle (an icon is added later), and two small light bulbs (#FFE58A) at its corners. A thin blue stripe (#1E90FF) along the bottom of the frame.
Colors: at most four colors: #F2C230, #16213E, #1E90FF, #FFFFFF.

Sheet layout: 6 views of the SAME object, same size, evenly spaced on one image in 2 rows: front, back, left side, right side, 3/4 front, top. Keep every part clearly separated and readable (legs, feet, screen, frame, header, badge, bulbs, stripe) so it can be rebuilt in 3D with few polygons.
~~~

### Drapeau du record (`drapeau_record`)

Mât de 12, drapeau doré 4,5 × 3, planté dans le sable à la distance du record du serveur ; plaque du nom écrite dans Studio.

~~~text
Create a prop turnaround sheet of an original record flag for a Roblox long jump game: a flag planted in the sand landing strip at the distance of the server's best jump, so everyone can see how far the record is. Same cartoon style as the attached milestone arch.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from very far away and on a phone. Joyful and proud. No text, no letters, no numbers, no logos, no brand, no people, no ground, no shadow.

Design: a white pole about 12 units tall (#FFFFFF) with a golden ball on top (#F2C230), stuck in a small round sand mound (#EED48A). A waving golden flag about 4.5 wide and 3 high with a big white star and a thin blue border (#1E90FF). Halfway up the pole, a small blank navy plaque (#16213E) with a golden rim (the player's name is added later). A ring of small golden sparkles around the base.
Colors: at most five colors: #FFFFFF, #F2C230, #1E90FF, #16213E, #EED48A.

Sheet layout: 6 views of the SAME object, same size, evenly spaced on one image in 2 rows: front, back, left side, right side, 3/4 front, top. Keep every part clearly separated and readable (pole, top ball, flag, star, border, plaque, mound, sparkles) so it can be rebuilt in 3D with few polygons.
~~~

## Équipement du monde 1, suite (T-207)

Prompts remplis le 2026-12-01, d'après [[Équipement]] et le [[Registre des modèles]] (identifiants attendus). Six planches : trois tenues, deux pour le matériel (quatre objets par planche) et une pour les stands. Joindre la planche d'un propulseur (`assets/modeles/planches/`) aide à garder le style. La progression doit se lire : simple, puis sérieux, puis doré.

Choix pour les tenues : un objet 3D porté sur le torse (`Attache` = `Torse`), assez ample pour aller sur tous les avatars, plutôt qu'un vêtement Roblox en 2D. Un maillot sans manches et un accessoire qui se voit de loin.

### Maillot du club (`tenue_club`)

~~~text
Create a prop turnaround sheet of an original piece of equipment for a Roblox long jump game: "Club Jersey", a sports outfit worn by the player. It is the cheap starter outfit of world 1 ("Beginner Stadium"), a simple local club kit.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple rounded shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sporty. No text, no letters, no numbers, no logos, no brand, no character, no mannequin, no ground, no shadow.

Design: a loose sleeveless athletics jersey shown as a stiff hollow shell, as if worn by an invisible blocky character, with a matching sweatband.
Main body: a wide boxy tank top, bright blue (#1E90FF), with a broad white diagonal stripe across the chest (#FFFFFF) and white trims around the neck and arm holes.
How it is worn: the jersey shell fits over a blocky square torso about 2 units wide, 2 high and 1 deep; open at the neck, arms and bottom; slightly loose so it never touches the body.
Special feature: a blank white race bib pinned on the front with four small grey safety pins (#9AA4B2), nothing written on it.
Small details: a separate blue terry headband (#1E90FF) with a white stripe, shown floating above the jersey where the head would be.
Colors: at most four colors: #1E90FF, #FFFFFF, #9AA4B2, #16213E.

Sheet layout: 6 views of the SAME object, same size, evenly spaced on one image in 2 rows: front, back, left side, right side, 3/4 front, top. Object upright, exactly as worn. Keep every part clearly separated and readable (jersey shell, chest stripe, trims, race bib, safety pins, headband) so it can be rebuilt in 3D with few polygons.
~~~

### Tenue régionale (`tenue_regionale`)

~~~text
Create a prop turnaround sheet of an original piece of equipment for a Roblox long jump game: "Regional Team Kit", a sports outfit worn by the player. It is the mid-range outfit of world 1 ("Beginner Stadium"), the kit of a regional team, more serious than a club jersey.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple rounded shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sporty. No text, no letters, no numbers, no logos, no brand, no character, no mannequin, no ground, no shadow.

Design: a fitted sleeveless athletics top shown as a stiff hollow shell, as if worn by an invisible blocky character, with a short scarf and two wristbands.
Main body: a tank top, bright orange (#FF7A1A), with a navy blue chevron across the chest (#16213E) and navy side panels.
How it is worn: the top fits over a blocky square torso about 2 units wide, 2 high and 1 deep; open at the neck, arms and bottom; slightly loose so it never touches the body.
Special feature: a big round white star badge on the chest (#FFFFFF) with a thin golden rim (#FFC83D).
Small details: a short orange scarf tied at the neck with two small tails flying back; two chunky navy wristbands shown floating at hand height on each side.
Colors: at most four colors: #FF7A1A, #16213E, #FFFFFF, #FFC83D.

Sheet layout: 6 views of the SAME object, same size, evenly spaced on one image in 2 rows: front, back, left side, right side, 3/4 front, top. Object upright, exactly as worn. Keep every part clearly separated and readable (top shell, chevron, side panels, star badge, scarf, scarf tails, wristbands) so it can be rebuilt in 3D with few polygons.
~~~

### Tenue de champion (`tenue_champion`)

~~~text
Create a prop turnaround sheet of an original piece of equipment for a Roblox long jump game: "Champion Outfit", a sports outfit worn by the player. It is the best outfit of world 1 ("Beginner Stadium"), shiny and golden, the kit of a champion.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple rounded shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sporty. No text, no letters, no numbers, no logos, no brand, no character, no mannequin, no ground, no shadow.

Design: a shiny golden sleeveless athletics top shown as a stiff hollow shell, as if worn by an invisible blocky character, with a short champion cape and a laurel crown.
Main body: a tank top in glossy gold (#FFC83D) with white shoulder trims (#FFFFFF) and a deep red belt line at the bottom (#E5484D).
How it is worn: the top fits over a blocky square torso about 2 units wide, 2 high and 1 deep; open at the neck, arms and bottom; slightly loose so it never touches the body.
Special feature: a short red cape (#E5484D) attached at both shoulders by two round golden clasps, falling straight down the back to waist height.
Small details: a golden laurel crown (#F2B227) shown floating above the top where the head would be; a big white star on the chest (#FFFFFF).
Colors: at most four colors: #FFC83D, #F2B227, #E5484D, #FFFFFF.

Sheet layout: 6 views of the SAME object, same size, evenly spaced on one image in 2 rows: front, back, left side, right side, 3/4 front, top. Object upright, exactly as worn. Keep every part clearly separated and readable (top shell, shoulder trims, belt line, chest star, cape, clasps, laurel crown) so it can be rebuilt in 3D with few polygons.
~~~

### Matériel d'entraînement, paliers 1 à 4 (`Halteres`, `Elastiques`, `Kettlebell`, `GiletLeste`)

Le matériel est un objet de décor : il se pose sur le stand de matériel et à côté du joueur pendant l'entraînement. Quatre objets par planche, chacun montré sous trois angles.

~~~text
Create a prop collection sheet of four original training items for a Roblox long jump game, sold at the training gear stand of world 1 ("Beginner Stadium"). They go from cheap to better, top to bottom.

Style: cartoon 3D game assets, chunky exaggerated proportions, simple rounded shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sporty. No text, no letters, no numbers, no logos, no brand, no character, no ground, no shadow.

Items, each about 1 to 2 units big next to a blocky character 5 units tall:
1. "Dumbbells": a pair of small round dumbbells crossed in an X, red heads (#E5484D) and grey handles (#9AA4B2).
2. "Resistance Bands": three thick looped rubber bands stacked loosely, one green (#3DCB6C), one blue (#1E90FF), one orange (#FF7A1A), with chunky grey handles (#9AA4B2) on the blue one.
3. "Kettlebell": one fat black kettlebell (#2B2F38) with a thick round handle and a broad orange band around its belly (#FF7A1A).
4. "Weighted Vest": a puffy sleeveless vest with four bulging pockets on the front, navy (#16213E) with orange zips and straps (#FF7A1A), shown standing as a hollow shell.
Colors for the whole sheet: #E5484D, #9AA4B2, #3DCB6C, #1E90FF, #FF7A1A, #2B2F38, #16213E.

Sheet layout: one row per item (4 rows), each row showing the SAME item 3 times: front, side, 3/4 front, same size, evenly spaced. Keep every part clearly separated and readable so each item can be rebuilt in 3D with few polygons.
~~~

### Matériel d'entraînement, paliers 5 à 8 (`ChevillesLestees`, `MedecineBall`, `Traineau`, `BarreOr`)

~~~text
Create a prop collection sheet of four original training items for a Roblox long jump game, sold at the training gear stand of world 1 ("Beginner Stadium"). They are the best items, from very good to legendary, top to bottom; the last one is golden.

Style: cartoon 3D game assets, chunky exaggerated proportions, simple rounded shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sporty. No text, no letters, no numbers, no logos, no brand, no character, no ground, no shadow.

Items, each about 1 to 3 units big next to a blocky character 5 units tall:
1. "Ankle Weights": a pair of thick padded ankle cuffs, purple (#9B5CFF) with wide orange velcro straps (#FF7A1A), lying side by side.
2. "Medicine Ball": one big round heavy ball, red (#E5484D) with two thick black grip bands crossing on top (#2B2F38).
3. "Push Sled": a low sled with two long parallel runners and two tall upright push handles, blue frame (#1E90FF), stacked with two black weight plates (#2B2F38).
4. "Golden Bar": a short shiny barbell entirely in gold (#FFC83D) with two big golden plates on each end and small white sparkles around it (#FFFFFF).
Colors for the whole sheet: #9B5CFF, #FF7A1A, #E5484D, #2B2F38, #1E90FF, #FFC83D, #FFFFFF.

Sheet layout: one row per item (4 rows), each row showing the SAME item 3 times: front, side, 3/4 front, same size, evenly spaced. Keep every part clearly separated and readable so each item can be rebuilt in 3D with few polygons.
~~~

### Stands de boutique (`stand_chaussures`, `stand_propulseur`, `stand_tenue`, `stand_materiel`)

Un seul kiosque, quatre enseignes : le kiosque garde la même forme, l'auvent et l'enseigne changent selon la famille. Joindre la planche du magasin (`place_magasin`) pour le style.

~~~text
Create a prop turnaround sheet of an original shop kiosk for a Roblox long jump game: "Gear Stand", a small market stall on the spawn plaza of world 1 ("Beginner Stadium"), where players buy one family of equipment. Same cartoon style as the attached shop.

Style: cartoon 3D game asset, chunky exaggerated proportions, simple shapes with bevelled edges, flat cartoon colors, smooth plastic look, soft studio lighting, pure white background. Low detail, readable from far away and on a phone. Joyful and sporty. No text, no letters, no numbers, no logos, no brand, no people, no ground, no shadow.

Design: a small open kiosk about 10 units wide, 6 deep and 11 high: a wooden counter at the front, four thin posts, and a striped awning on top.
Main body: a chunky counter in warm light wood (#C98B4E) with a white top board (#FFFFFF); four round white posts; a small back wall with three empty display shelves.
Awning: a curved fabric awning with broad vertical stripes, alternating white (#FFFFFF) and one family color, ending in a scalloped edge at the front.
Sign: a big flat cut-out sign standing on the awning, shaped like the item sold, with a thick dark outline (#1B1B2F).
Show FOUR versions in the bottom row, same kiosk, only the stripe color and the sign change:
1. Shoes: blue stripes (#1E90FF), sign shaped like a sneaker.
2. Thrusters: orange stripes (#FF7A1A), sign shaped like a small jetpack.
3. Outfits: red stripes (#E5484D), sign shaped like a sleeveless jersey.
4. Training gear: green stripes (#3DCB6C), sign shaped like a dumbbell.
Colors: #C98B4E, #FFFFFF, #1B1B2F, plus the four family colors.

Sheet layout: top row: the blue version seen from front, left side, back and 3/4 front, same size. Bottom row: the four versions seen 3/4 front, same size, evenly spaced. Keep every part clearly separated and readable (counter, top board, posts, back wall, shelves, awning, scalloped edge, sign) so it can be rebuilt in 3D with few polygons.
~~~
