---
name: suivi-equipe
description: Montre qui fait quoi dans l'équipe : tâches en cours, assignées, à faire, terminées récemment, demandes ouvertes. À utiliser quand l'équipier demande « qui fait quoi ? », « où en est l'équipe ? », « qu'est-ce qui a été fait ? », « est-ce que quelqu'un travaille sur… ? ».
---

# Suivi de l'équipe

Réponds en français, en résumant : la réponse à la question d'abord, pas tout le tableau.

```bash
powershell -NoProfile -ExecutionPolicy Bypass -File outils/equipe/equipe.ps1 etat
powershell -NoProfile -ExecutionPolicy Bypass -File outils/equipe/equipe.ps1 chercher "mots du sujet"
```

- `etat` lit la dernière version de GitHub, sans toucher aux fichiers locaux.
- `chercher` compare des mots. Comparer aussi le sens soi-même : deux titres différents peuvent désigner le même travail.
- « SANS NOUVELLE » : rien envoyé sur cette tâche depuis une semaine. Si elle est à l'équipier, lui demander si elle est finie (skill `fin-tache`) ou en pause (`etat: en pause` dans sa réservation). Sinon, proposer une demande à son auteur.
- Pour le détail d'une tâche finie : journal `Suivi/Poste N.md` et `git log --grep T-502`.
