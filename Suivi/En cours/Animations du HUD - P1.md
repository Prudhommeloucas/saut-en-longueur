---
qui: P1
prenom: KHALDI
etat: en cours
debut: 2026-12-03
tache: hors plan
---

# Animations du HUD

## Tâche

Hors plan (demande de KHALDI) : donner du peps au HUD. Survol des boutons (le bouton grossit, l'icône grossit et bouge), appui et relâché qui rebondissent, fenêtre qui s'ouvre en pop ; à l'ouverture d'un menu, les autres éléments du HUD glissent vers leur bord le plus proche et reviennent à la fermeture.

## Ce que la tâche touche

- Dépôt : `src/client/Interface.luau`, `src/client/Controleurs/HudPrincipal.luau`, les contrôleurs qui ouvrent un écran depuis le HUD (`EcranIndex`, `EcranBoutique`, `EcranAnimaux`, `PanneauPuissance`), `src/shared/Config/Sons.luau` ; notes `Réalisation/HUD.md`, `Registre des sons`.
- Studio : rien (tout est posé par le code).

## Notes
