---
qui: P2
prenom: Loucas
etat: en cours
debut: 2026-12-10
tache: hors plan (correctif)
---

# Chute dans le couloir

## Tâche

Hors plan (correctif signalé par Loucas) : de part et d'autre de l'aire de saut, le sol du spawn s'arrête au-dessus du couloir (z 1066 à 1110 et 1190 à 1234). Le joueur y tombe à pied et reste coincé dans la zone 1. Ajouter deux barrières invisibles, et un filet du serveur qui ramène au spawn tout joueur dans le couloir hors d'un saut.

## Ce que la tâche touche

- Dépôt : `src/server/Services/Saut.luau` (filet), `src/shared/Config/Saut.luau`, notes Contrats et Saut
- Studio : deux Parts `BarriereCouloir` dans `Workspace.Map.Spawn.Murs`

## Notes

