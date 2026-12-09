---
qui: P1
prenom: KHALDI
etat: en cours
debut: 2026-12-09
tache: hors plan
---

# Index branché, « Vendre tout », menu des chaussures, HUD coupé

## Tâche

Hors plan (demande de KHALDI) : index effectif (animaux attrapés, vues, récompense de zone), « Vendre tout » du marchand qui vend aussi les animaux de l'enclos (sauf gardés), menu des chaussures dans la DA des autres menus (paires par groupes de 3 sur un fond de la même couleur), et correction des boutons Index et Boutique qui restent coupés à gauche de l'écran.

## Ce que la tâche touche

- Dépôt : `src/client/Interface.luau`, `src/client/Controleurs/EcranIndex.luau`, `EcranVente.luau`, `Chaussures.luau` ; `src/server/Services/Index.luau`, `Enclos.luau` (vendre tout), `Revenus.luau`, `Squats.luau` (bonus d'index) ; `src/shared/Remotes.luau` ; `src/shared/Config/Textes.luau` (quelques clés ajoutées seulement).
- Notes : `Réalisation/HUD.md`, `Réalisation/Contrats.md` (les notes de Conception sont dans la réservation « Équilibrage 15 min »).
- Studio : rien (écran des chaussures construit par le code).

## Notes
