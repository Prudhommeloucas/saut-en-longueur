---
qui: P1
prenom: KHALDI
etat: en cours
debut: 2026-12-04
tache: hors plan
---

# Saut cinématique, retouches

## Tâche

Hors plan (demande de KHALDI) : caméra qui ne perd plus le joueur pendant la charge, vraie animation de flexion pour canaliser la force (animation `jauge` de [[Animations]], part de T-407), plus de petit saut à l'atterrissage.

## Ce que la tâche touche

- Dépôt : `src/client/Controleurs/Saut.luau`, `src/client/Controleurs/CinemaSaut.luau`, `src/shared/Config/Saut.luau`, `src/shared/Config/Camera.luau` ; notes `Conception/Saut.md`, `Réalisation/Animations.md`, registre des animations.
- Studio : nouvelle animation `jauge` (générée dans la place partagée), son objet `Animation` dans `ReplicatedStorage.Assets.Animations`.

## Notes
