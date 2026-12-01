---
name: debut-session
description: Ouvre une session de travail sur le projet : dépôt à jour, poste, réservations, journal, demandes, puis propose des tâches. À utiliser au début de chaque session, ou quand l'équipier demande « on fait quoi ? », « qu'est-ce qui reste ? ».
---

# Début de session

Applique la section « Début de session » de `CLAUDE.md`, dans l'ordre. Réponds en français et lis le moins de notes possible (quota de Claude).

1. **Dépôt.** `git pull --rebase --autostash`, puis `git status -sb`. Conflit ou rebase en cours : le régler ou l'expliquer avant tout le reste.
2. **Poste.** Lire `CLAUDE.local.md`. Absent : dérouler `Équipe/Première session.md`, puis revenir ici.
3. **En cours.** Lister `Suivi/En cours/` : chaque fichier est une tâche réservée (`qui`, ce qu'elle touche). Ne rien modifier de ce qu'elles annoncent.
4. **Tâche.** Lire `Projet.md` et la fin du journal `Suivi/Poste N.md`.
   - Le poste a une réservation : la reprendre (lire sa section « Notes » ou « Avancement »).
   - Sinon : dans `Suivi/Tâches.md`, retenir quelques tâches non cochées, sans réservation, dont les dépendances (colonne « Dépend de » de `Déroulé du développement.md`) sont cochées. Tenir compte des envies notées dans le journal, et dire lesquelles se font sans Studio. L'équipier choisit librement.
5. **Demandes.** Dans `Suivi/Demandes/`, les fichiers avec `pour: P<poste>` ou `pour: tous` et `etat: ouverte`, sauf celles écrites par le poste lui-même. Les signaler avant de commencer.
6. Résumer en quelques lignes : état du dépôt, réservations en cours, demandes, tâches proposées. Une fois la tâche choisie, utiliser le skill `prendre-tache`.
