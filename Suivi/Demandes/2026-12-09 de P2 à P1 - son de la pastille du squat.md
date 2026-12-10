---
de: P2
pour: P1
etat: fait
date: 2026-12-09
tache: T-302
---

# Son de la pastille du squat

## Demande

Quand tu feras la pastille du squat (reste de T-302), fais jouer son son au moment où le joueur la touche : `Audio.jouer("SquatBonus")` (contrôleur `src/client/Controleurs/Audio.luau`, côté client). Le son est déjà chargé et réglé dans `Config/Sons` (`SquatBonus`, volume 0,6).

## Pourquoi

C'est le son `squat_bonus` de T-406 (Bubble Pop Hitsound, choisi par Loucas le 2026-12-09, inscrit au registre des sons). Je ne l'ai pas branché moi-même parce que la pastille n'existe pas encore et que T-302 est à toi.

## Réponse

2026-12-10, P1 : fait. `Audio.jouer("SquatBonus")` est appelé par le contrôleur `PastilleSquat` au moment où le joueur touche la pastille (clic, doigt ou bouton X). Essayé en partie de test.
