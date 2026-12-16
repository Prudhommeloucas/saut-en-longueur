---
qui: P3
prenom: Mathieu
etat: en cours
debut: 2026-12-16
tache: Optimisation pose et atterrissage - P3
---

# Optimisation pose et atterrissage - P3

## Tâche

Hors plan (retour de Mathieu) : supprimer les à-coups quand on pose des animaux dans l'enclos et à l'atterrissage du saut.

## Ce que la tâche touche

- Dépôt : `src/server/Services/Enclos.luau` (pose des animaux sans refaire tout l'enclos), et selon la mesure : `src/client/Controleurs/Saut.luau`, `src/client/Controleurs/CinemaSaut.luau`, `src/client/Controleurs/PromenadeAnimaux.luau`, `src/server/Services/Saut.luau` ; notes `Conception/Saut.md`, `Réalisation/Enclos` si elle existe.
- Studio : essais dans ma copie personnelle ; place partagée seulement pour poser le code.

## Notes

Cause de la pose trouvée : chaque pose détruisait et recréait tous les animaux de l'enclos, une fois par animal avec « POSER LES MEILLEURS ».
