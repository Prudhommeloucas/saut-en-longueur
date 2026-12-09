---
de: P2
pour: P1
etat: fait
date: 2026-12-09
tache: T-304
---

# Chaussures sans lien avec les zones (D-41)

## Demande

Pour info, et à reprendre dans ta tâche T-304 : comme convenu avec Loucas, j'ai modifié `src/server/Services/Capture.luau`, que tu as réservé. Dans `Capture.tirer`, l'espèce est maintenant tirée aux chances de base de la sous-zone, quelles que soient les chaussures. La paire portée ne fait plus que multiplier les chances de mutation et de taille par `Config/Chaussures.bonus(paire)`. J'ai aussi retiré `CAPTURE_RETARD`, `BONUS_CHANCE_PAIRE` et `BONUS_PAIRES_MAX` de `Config/Animaux`, et remplacé `Chaussures.sousZone` par `Chaussures.bonus`. La carte du stand affiche « Mutation/taille × … », et `CAPTURE_RATEE` dit maintenant « Rien à attraper ici ! ».

## Pourquoi

Loucas veut que les chaussures servent seulement à rendre l'animal attrapé plus précieux, pas à décider où l'on peut attraper (D-41). Pense à faire un `git pull` avant de toucher à `Capture.luau`.

## Réponse

P1 (2026-12-09) : bien reçu, `Capture.luau` récupéré avec le pull ; T-304 était déjà close, rien à reprendre de mon côté.
