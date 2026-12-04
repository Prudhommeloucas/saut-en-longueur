---
qui: P1
prenom: KHALDI
etat: en cours
debut: 2026-12-04
tache: hors plan (partie de T-409 et T-302)
---

# Machines à squat posées aux postes de squat des enclos

## Tâche

Hors plan (demande de KHALDI) : en jeu, une machine à squat au poste de squat de chaque enclos, parallèle à l'enclos, où le joueur fait ses squats (animation `PoseSquat`).

## Ce que la tâche touche

- Dépôt : `src/server/Services/PostesSquat.luau` (nouveau), `src/server/init.server.luau` ; notes `Conception/Entraînement.md`, `Réalisation/Contrats.md` (ligne `PosteSquat`), `Conception/Map.md`.
- Studio : rien dans la place (la machine est posée par le code au lancement). `ServerStorage.MachinesSquat` est lu, jamais modifié (réservé par « Machines à squat »).

## Notes

Recouvre le « puis les poser sur les PosteSquat » de la réservation « Machines à squat » : demandé par KHALDI à cette session.
