---
qui: P1
prenom: KHALDI
etat: en cours
debut: 2026-12-05
tache: T-302 (achat de la cage) et T-305 (sac à dos, pose, retrait)
---

# Sac à dos, pose des animaux et amélioration de la cage

## Tâche

Demande de KHALDI : améliorer sa machine à squat (achat du niveau de cage, la machine change parmi les modèles déjà faits) ; revenu par seconde au-dessus de chaque animal de l'enclos ; l'animal attrapé va dans la barre du sac à dos (bas de l'écran), d'où on le pose dans l'enclos ; l'écran Animaux montre tout ce qu'on possède et pose ou retire un animal.

## Ce que la tâche touche

- Dépôt : `src/server/Services/Enclos.luau`, `src/server/Services/Squats.luau`, `src/server/Services/PostesSquat.luau`, `src/shared/Remotes.luau`, `src/shared/Config/Squat.luau`, `src/shared/Config/Textes.luau`, `src/client/Controleurs/SacADos.luau` (nouveau), `src/client/Controleurs/CageSquat.luau` (nouveau), `src/client/Controleurs/EcranAnimaux.luau`, `src/client/init.client.luau` ; notes `Conception/Enclos.md`, `Conception/Entraînement.md`, `Réalisation/HUD.md`, `Réalisation/Contrats.md`, `Réalisation/Sauvegarde.md`.
- Studio : rien de construit (cases de `BarreSacADos` remplies par le code).

## Notes

Une autre session de P1 travaille en même temps : ne pas toucher à `Revelation`, `Saut`, `Capture`.
