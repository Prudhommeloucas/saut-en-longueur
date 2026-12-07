---
qui: P2
prenom: Loucas
etat: en cours
debut: 2026-12-07
tache: hors plan (effet des chaussures à la course)
---

# Effet des chaussures à la course

## Tâche

Hors plan : l'effet à la course des 60 paires (Conception/Chaussures.md, « Reste à faire »).

## Ce que la tâche touche

- Dépôt : `src/server/Services/Personnage.luau` (émetteurs posés sur les chaussures), `src/client/Controleurs/EffetsChaussures.luau` (nouveau, allume l'effet quand un joueur court), `src/shared/Config/Chaussures.luau` (réglages par rareté), `src/client/init.client.luau` (une ligne) ; notes `Conception/Chaussures.md`, `Réalisation/Effets visuels.md`.
- Studio : rien.

## Notes

Poussière, étincelles puis traînée selon la rareté de la paire, aux couleurs de la paire. Joué chez chaque client pour tous les joueurs qui courent au sol.
