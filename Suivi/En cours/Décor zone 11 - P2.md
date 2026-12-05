---
qui: P2
prenom: Loucas
etat: en cours
debut: 2026-12-05
tache: T-611 (partie décor)
---

# Décor de la zone 11 (Nuages)

## Tâche

Partie « décor du biome » de T-611 : 3 arbres et 5 éléments de décor pour les Nuages (îles flottantes, arcs-en-ciel, montgolfières, plumes, D-39), posés dans `Zone11.Decor`.

## Ce que la tâche touche

- Dépôt : `assets/plans/decor/11_nuages.luau` (nouveau), `assets/plans/decor/99_placement.luau` (ne remplace plus que les biomes chargés dans `ServerStorage.Decor`) ; notes `Réalisation/Direction artistique.md`, `Suivi/Registre/Registre des modèles.md`.
- Studio : `Workspace.Map.Couloir.Zone11.Decor`, `ServerStorage.Decor.Nuages`. Le décor des zones 1 à 10 n'est pas touché.

## Notes

On lance `00_outils`, puis le seul `11_nuages`, puis `99_placement` : seules les zones dont le biome est chargé sont redécorées.
