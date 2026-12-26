# Images

Icônes, textures et images de la page du jeu. Le style des écrans est à définir ([[HUD]]). Voir [[Direction artistique]] et [[Registre des images]].

## Comment on les fabrique

Claude ne dessine pas d'image directement. Par ordre de préférence :

1. **Capture dans Studio** des modèles en cubes, angle et lumière fixes, fond uni : icônes des animaux, des chaussures et des charges. Cohérent avec le jeu, et à refaire facilement quand un modèle change.
2. **Dessin vectoriel écrit par Claude** (SVG converti en PNG) : icônes d'interface, cadres de rareté, logo.
3. **Capture mise en scène dans Studio** : miniatures et icône du jeu, avec le titre ajouté par-dessus.
4. **Générateurs** : textures de Studio ; Higgsfield (GPT Image 2.6, fond transparent) pour les icônes du HUD en style emoji (2026-12-03, choix de KHALDI). Toute image importée passe par la modération de Roblox.
   - **Canva** (connecteur de Claude, T-503, 2026-12-15, choix de Loucas) quand Higgsfield n'est pas là : même style en demandant « glossy 3D game icon… like a premium mobile game emoji, small golden four-pointed sparkle stars » sur un **fond magenta uni** (#FF00FF, aussi dans les trous). Le compte gratuit ne détoure pas et ne donne qu'un aperçu : on pose les images dans un design carré (une page par image) qu'on exporte en PNG 1024 × 1024 (le faire par `read-design` + `edit-design-v2` : `add_page` puis `set_background` avec l'identifiant du média, ne coûte aucun crédit, contrairement à `create-design`), puis `assets/images/icones/source/detourer.ps1 entree.png sortie.png -Cle auto` efface le magenta (trous compris) et retire le liseré. Le compte gratuit a peu de crédits : cinq images le 2026-12-15 avant le refus.
   - Envoi sur Roblox : `upload_image` du MCP Roblox Studio, qui lit une adresse web : servir le dossier en local le temps de l'envoi.

Les sources vont dans `assets/images/`.

## Icônes d'interface

256 × 256, fond transparent, même trait pour toutes.

| Groupe | Icônes |
| --- | --- |
| Valeurs | Pièce, niveau de squat, portée |
| Menus | Animaux, index, boutique, Robux, réglages |
| Actions | Fermer, valider, verrou, vendre |
| Boosts | Argent × 2, squats × 2, chance, chance du serveur |
| Raretés | Un cadre de couleur par rareté pour les cases d'animaux |
| Passes | Une icône par passe ([[Monétisation]]), 512 × 512 |

Déjà dessinées pour l'ancien jeu, en SVG : 26 icônes (`assets/images/icones/`, dont pièce, puissance, boutique, réglages, fermer, valider, verrou, cadeau), 5 cadres de rareté (`assets/images/interface/cadres_rarete/`) et les 26 icônes des passes et produits (`assets/images/vitrine/`). Elles se reprennent et s'adaptent au style des écrans (T-501) ; liste dans [[Registre des images]].

T-503 (P2, 2026-12-15) : en 3D brillante dans `assets/images/icones/hud/` et en ligne : réglages, fermer, valider, verrou, vendre, portée ; les sept cadres de rareté (Peu commun et Secret ajoutés) en ligne. Sueur, argent × 2, squats × 2 et chance du serveur faites le 2026-12-17 dans **Blender** (Canva sans crédits) : objets simples en 3D brillante, rendus en 1024 sur fond transparent, scène `assets/blender/icones_3d.blend` et script `assets/blender/icones_3d.py` qui la refait et rend les quatre icônes (outils réutilisables pour une nouvelle icône : matières brillantes, formes plates biseautées, étoiles dorées, éclair, goutte, anneaux). Envoi sans Python ni Node sur la machine : petit serveur PowerShell (`HttpListener`) le temps d'`upload_image`. Pas d'icône Robux : les boutons d'achat utilisent le glyphe officiel. Le branchement dans les écrans se fait avec T-502 (demande à P3).

## Vitrine du jeu

| Élément | Format | Contenu |
| --- | --- | --- |
| Icône du jeu | 512 × 512 | Le personnage en plein saut au-dessus d'un animal rare plein d'effets. Lisible en très petit |
| | | Faite le 2026-12-17 (T-803) : `assets/images/vitrine/jeu/icone_512.png`, rendue dans Blender (`assets/blender/vitrine.py`) avec le Phénix relevé cube pour cube dans Studio (méthode en tête du script, réutilisable pour tout animal) |
| Miniatures (3 à 5) | 1920 × 1080 | Le saut au-dessus du couloir ; une révélation rare ; un enclos plein |
| | | Trois faites le 2026-12-17 (T-803) dans `assets/images/vitrine/jeu/` : captures de parties de test, interface masquée (ScreenGui désactivés côté client), caméra posée par `BindToRenderStep`, vue de Studio agrandie (panneaux fermés, F11) |
| | | En ligne le 2026-12-21 (T-803) : icône et trois miniatures (page de détails, ordre saut, vol, enclos) sur le Creator Hub, en modération chez Roblox |
| | | **Refaites le 2026-12-26** (T-804, demande de Loucas) sur la recette des jeux du genre qui marchent : sauteur cartoon cerné de noir, traînée arc-en-ciel, animal énorme gueule ouverte, ciel bleu et damier vert à studs, un chiffre au plus. Icône et `miniature_1_couloir`, `_2_arc`, `_3_avant_apres`, `_4_mystere`. Scènes : `assets/blender/miniatures.py` (animaux relevés dans Studio, `donnees/pieces_*.txt`), textes : `miniatures_textes.ps1`. Chiffres vrais : zones de 180 m, couloir de 3 600 m, Dragon de lave Flamme à $9,5 M/s. En ligne le 2026-12-26 (page de détails, ordre couloir, arc, avant/après, mystère) ; les trois anciennes captures (`miniature_1_saut`, `_2_vol`, `_3_enclos`) sont retirées du site, leurs fichiers restent ici. Onglet « Page d’accueil » du Creator Hub : les quatre mêmes images, activées le 2026-12-26 (Roblox choisit laquelle montrer à chaque joueur) |
| Logo | Vectoriel | Nom du jeu : Go For It! (en français Lance-toi !) |

## Règles

- Aucune image tirée d'un autre jeu, en particulier des deux [[Référence]]s.
- Peu de texte dans les images : il ne sera pas traduit.
- Chaque image importée est inscrite au registre avec son identifiant et son fichier source.
