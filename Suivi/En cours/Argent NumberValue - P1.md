---
qui: P1
prenom: KHALDI
etat: en cours
debut: 2026-12-09
tache: hors plan (correctif)
---

# Argent en NumberValue

## Tâche

Correctif (trouvé en essayant T-305) : `leaderstats.Argent` est un IntValue, qui repasse à 0 au-delà de 9,2 × 10¹⁸ ; les animaux des dernières zones rapportent jusqu'à 10²² $/s. L'argent devient un NumberValue, comme le prévoit [[Économie]] (D-28).

## Ce que la tâche touche

- Dépôt : `src/server/Services/Donnees.luau` (création de `Argent`), `src/server/Services/Revenus.luau`, annotations `:: IntValue` des lectures de `Argent` ; notes `Réalisation/Sauvegarde.md`, `Réalisation/Contrats.md`.
- Studio : rien.

## Notes
