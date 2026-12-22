---
de: P2
pour: P3
etat: ouverte
date: 2026-12-22
tache: H-028, T-502
---

# Retours du téléphone : je touche à des fichiers de T-502

## Demande

Loucas a essayé le jeu publié sur téléphone. Avec son accord, je corrige ses retours (H-028) dans des fichiers que tu réserves pour T-502. **Fais un `git pull` avant de les modifier** ; si tu as des changements pas encore envoyés dedans, dis-le ici.

- `EcranVente`, `EcranAnimaux` : un animal posé dans l'enclos ne se vend plus, il faut d'abord le retirer.
- `CinemaSaut`, `Revelation` : plus de bandes noires pendant le saut et la révélation (elles cachaient « PASSER » et s'arrêtaient avant les bords de l'écran).
- `HudPrincipal`, `PanneauPuissance`, `Interface` : sur écran tactile seulement, Index, Boutique, force et argent sont regroupés en plus petit en haut à gauche, et Animaux passe en haut à droite. Sur PC, rien ne change. Tes plans et `StarterGui` ne sont pas touchés : tout est fait par le code.

## Pourquoi

Sur téléphone, la force et l'argent étaient sous le pouce qui déplace le personnage, et « Auto » sous le bouton de saut.

## Réponse

