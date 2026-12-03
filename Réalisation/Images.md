# Images

Icônes, textures et images de la page du jeu. Le style des écrans est à définir ([[HUD]]). Voir [[Direction artistique]] et [[Registre des images]].

## Comment on les fabrique

Claude ne dessine pas d'image directement. Par ordre de préférence :

1. **Capture dans Studio** des modèles en cubes, angle et lumière fixes, fond uni : icônes des animaux, des chaussures et des charges. Cohérent avec le jeu, et à refaire facilement quand un modèle change.
2. **Dessin vectoriel écrit par Claude** (SVG converti en PNG) : icônes d'interface, cadres de rareté, logo.
3. **Capture mise en scène dans Studio** : miniatures et icône du jeu, avec le titre ajouté par-dessus.
4. **Générateurs** : textures de Studio ; Higgsfield (GPT Image 2.6, fond transparent) pour les icônes du HUD en style emoji (2026-12-03, choix de KHALDI). Toute image importée passe par la modération de Roblox.

Les sources vont dans `assets/images/`.

## Icônes d'interface

256 × 256, fond transparent, même trait pour toutes.

| Groupe | Icônes |
| --- | --- |
| Valeurs | Pièce, niveau de squat, portée |
| Menus | Animaux, index, boutique, Robux, réglages |
| Actions | Fermer, valider, verrou, vendre |
| Boosts | Pièces × 2, squats × 2, chance, chance du serveur |
| Raretés | Un cadre de couleur par rareté pour les cases d'animaux |
| Passes | Une icône par passe ([[Monétisation]]), 512 × 512 |

Déjà dessinées pour l'ancien jeu, en SVG : 26 icônes (`assets/images/icones/`, dont pièce, puissance, boutique, réglages, fermer, valider, verrou, cadeau), 5 cadres de rareté (`assets/images/interface/cadres_rarete/`) et les 26 icônes des passes et produits (`assets/images/vitrine/`). Elles se reprennent et s'adaptent au style des écrans (T-501) ; liste dans [[Registre des images]].

## Vitrine du jeu

| Élément | Format | Contenu |
| --- | --- | --- |
| Icône du jeu | 512 × 512 | Le personnage en plein saut au-dessus d'un animal rare plein d'effets. Lisible en très petit |
| Miniatures (3 à 5) | 1920 × 1080 | Le saut au-dessus du couloir ; une révélation rare ; un enclos plein |
| Logo | Vectoriel | Nom du jeu : Go For It! (en français Lance-toi !) |

## Règles

- Aucune image tirée d'un autre jeu, en particulier des deux [[Référence]]s.
- Peu de texte dans les images : il ne sera pas traduit.
- Chaque image importée est inscrite au registre avec son identifiant et son fichier source.
