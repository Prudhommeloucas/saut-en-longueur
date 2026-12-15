---
qui: P2
prenom: Loucas
etat: en cours
debut: 2026-12-15
tache: hors plan
---

# Grands nombres

## Tâche

Hors plan, suite de T-308 : vérifier que la sauvegarde et l'affichage tiennent les très grands nombres (jusqu'à 10³⁶), corriger ce qui casse.

## Ce que la tâche touche

- Dépôt : `src/shared/Util/Nombres.luau` ; notes `Conception/Économie.md`, `Conception/Progression.md`, `Réalisation/Sauvegarde.md`.
- Studio : rien (essais dans une partie de test, magasin de test à part).

## Notes

Sauvegarde vérifiée sans perte ; `Nombres.abreger(math.huge)` plante : à corriger.
