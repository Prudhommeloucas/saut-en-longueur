---
qui: P2
prenom: Loucas
etat: en cours
debut: 2026-12-10
tache: hors plan (reste de T-405)
---

# Annonce au serveur

## Tâche

Hors plan (reste de T-405, `annonce_serveur`) : quand un joueur attrape un secret ou un Titan, tout le serveur voit un bandeau (« X a attrapé … ! ») et entend une fanfare courte.

## Ce que la tâche touche

- Dépôt : `src/server/Services/Capture.luau` (envoi de l'annonce), nouveau `src/client/Controleurs/AnnonceCapture.luau`, nouveau `src/shared/Config/Annonce.luau`, `src/shared/Config/Sons.luau` (son `Annonce`), fichiers communs (`Remotes`, `init.client`, `Config/Textes`) ; notes Contrats, HUD, Effets visuels, Sons et musique, Registre des sons
- Studio : rien (le bandeau est construit par le code)

## Notes

Le joueur qui attrape voit l'annonce après sa révélation (quand `EnSaut` retombe).
