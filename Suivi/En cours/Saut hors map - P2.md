---
qui: P2
prenom: Loucas
etat: en cours
debut: 2026-12-09
tache: hors plan (correctif)
---

# Saut hors de la map

## Tâche

Correctif (trouvé par Loucas) : avec une grande force et les anneaux, le joueur sort de la map. En vol, le client recalcule l'arrivée allongée par les anneaux avec la map chargée chez lui ; loin du spawn, l'aire de saut est déchargée par le streaming et l'arrivée n'est plus bornée au bout de la map. Le serveur envoie désormais les arrivées déjà bornées.

## Ce que la tâche touche

- Dépôt : `src/server/Services/Saut.luau`, `src/client/Controleurs/Saut.luau` ; notes `Réalisation/Contrats.md` (arguments de `SautDepart`), `Conception/Saut.md` si besoin.
- Studio : rien.

## Notes
