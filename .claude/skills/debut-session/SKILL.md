---
name: debut-session
description: Ouvre une session de travail sur le projet : dépôt à jour, poste, réservations, journal, demandes, puis propose des tâches. À utiliser au début de chaque session, ou quand l'équipier demande « on fait quoi ? », « qu'est-ce qui reste ? ».
---

# Début de session

Applique la section « Début de session » de `CLAUDE.md`, dans l'ordre. Réponds en français et lis le moins de notes possible (quota de Claude).

1. **Dépôt et tableau.** Le hook de démarrage a déjà fait `git pull` et affiché « Suivi de l'équipe ». S'il manque : `git pull --rebase --autostash`, puis `powershell -NoProfile -ExecutionPolicy Bypass -File outils/equipe/equipe.ps1 etat`. « git pull a échoué » : le régler ou l'expliquer avant tout le reste.
2. **Poste.** Lire `CLAUDE.local.md`. Absent : dérouler `Équipe/Première session.md`, puis revenir ici.
3. **Tâche.** Lire `Projet.md` et la fin du journal `Suivi/Poste N.md`, puis proposer dans cet ordre :
   - sa réservation en cours : la reprendre (lire ses « Notes ») ; marquée « SANS NOUVELLE » : demander si elle est finie ou en pause ;
   - ce qui lui est **assigné** et pas commencé ;
   - sinon deux ou trois tâches « À faire » non assignées, dont les dépendances (`Déroulé du développement.md`) sont faites, selon les envies du journal. Dire lesquelles se font sans Studio. L'équipier choisit librement.
4. **Demandes.** Signaler celles du tableau avant de commencer.
5. Résumer en quelques lignes : ce que font les autres, ce qui est assigné, demandes, tâches proposées. Une fois la tâche choisie, utiliser le skill `prendre-tache`.
