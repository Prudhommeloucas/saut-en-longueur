---
qui: P1
prenom: KHALDI
etat: en cours
debut: 2026-12-06
tache: hors plan
---

# Anneaux du saut

## Tâche

Hors plan, demande de KHALDI : pendant le vol, des anneaux sur la trajectoire ; le joueur suit la souris (ou le doigt) pour passer dedans, et chaque anneau le pousse plus loin. Le boost visuel compte plus que le gain réel (petit bonus de distance). Décision D-40.

## Ce que la tâche touche

- Dépôt : `src/client/Controleurs/Saut.luau`, `src/client/Controleurs/CinemaSaut.luau`, `src/client/Controleurs/AnneauxSaut.luau` (nouveau), `src/client/init.client.luau`, `src/server/Services/Saut.luau`, `src/shared/Config/Saut.luau`, `src/shared/Config/Camera.luau`, `src/shared/Remotes.luau` ; notes `Conception/Saut.md`, `Suivi/Décisions.md`, `Réalisation/Contrats.md`, `Réalisation/Effets visuels.md`.
- Recoupe les réservations P1 T-304 et T-404 (même poste) sur le saut : le tirage de l'animal passe du lancer à l'atterrissage.

## Notes
