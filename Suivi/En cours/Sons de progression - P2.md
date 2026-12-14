---
qui: P2
prenom: Loucas
etat: en cours
debut: 2026-12-14
tache: Sons de progression - P2
---

# Sons de progression - P2

## Tâche

Hors plan, suite de T-406 : sons de progression encore sans son choisi ([[Sons et musique]], Progression) : `pieces`, `vente`, `enclos_arrivee`, `chance_serveur`, `enclos_amelioration` (provisoire).

## Ce que la tâche touche

- Dépôt : `src/shared/Config/Sons.luau`, `src/client/Controleurs/Audio.luau`, appels de sons dans `src/client/Controleurs/SacADos.luau`, `EffetsVente.luau`, `Enclos.luau`, `HorsLigne.luau`, `SautChanceux.luau` ; notes `Réalisation/Sons et musique.md`, `Suivi/Registre/Registre des sons.md`.
- Studio : rien.

## Notes

Choix à l'écoute par Loucas, trois ou quatre candidats par son. `Audio.jouer("Pieces")` (écran « Bon retour ! ») ne joue rien aujourd'hui : `Pieces` n'est pas chargé par `Audio`.
