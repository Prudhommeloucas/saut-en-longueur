---
auteur: Mathieu
etat: proposee
date: 2026-12-28
---

# Ciel et lumière par biome

Proposée par Mathieu (P3) avec Claude, après le décor des murs du couloir (H-050). Voir [[Liberté de création]].

## L'idée

Le ciel, la lumière et le brouillard changent doucement avec le biome survolé : nuit étoilée sur la Lune, les Planètes et la Galaxie, ciel gris et sombre à l'Orage, lumière bleue et froide à la Banquise et en Montagne, ciel rouge au Volcan et aux Enfers de lave, dorée au Désert. Au retour au spawn, on retrouve le coucher de soleil de la plaine.

## Ce que ça apporte au joueur

Chaque zone se reconnaît au premier coup d'œil, même en plein vol, et le passage dans l'espace devient un vrai moment. Aujourd'hui, les zones 18 à 20 gardent le coucher de soleil de la plaine.

## Ce que ça demande

- Code : le contrôleur `Ambiance` connaît déjà le biome sous le joueur : ajouter un fondu de `Lighting` (couleurs, luminosité) et d'`Atmosphere` par biome, réglages dans `Config/`.
- Map et animaux : aucun.
- Interface, effets, sons : choisir une couleur de ciel, de lumière et de brume par biome ; un ciel étoilé pour l'espace (`Sky`).

## Décision de l'équipe

À décider.
