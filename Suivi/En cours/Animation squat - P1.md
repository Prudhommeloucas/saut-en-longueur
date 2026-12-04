---
qui: P1
prenom: KHALDI
etat: en cours
debut: 2026-12-04
tache: hors plan (partie squat de T-407)
---

# Animation du joueur à la machine à squat

## Tâche

Hors plan (demande de KHALDI), partie `squat` de T-407 : le mouvement du joueur sur une machine à squat, posé par le code comme la charge du saut, avec la barre de la machine sur les épaules.

## Ce que la tâche touche

- Dépôt : `src/client/Posture.luau` (nouveau, moteur de poses commun), `src/client/Controleurs/PoseSquat.luau` (nouveau), `src/client/Controleurs/PoseCharge.luau`, `src/client/init.client.luau`, `src/shared/Config/Squat.luau` ; notes `Réalisation/Animations.md`, `Conception/Entraînement.md`, `Réalisation/Contrats.md` (ajout aux machines, sans changer leurs noms), registre des animations.
- Studio : **rien**. Les machines (`Workspace.VitrineSquat`, `ServerStorage.MachinesSquat`) sont réservées par « Machines à squat - P1 » : lues seulement, essais en Play sur des copies locales.

## Notes
