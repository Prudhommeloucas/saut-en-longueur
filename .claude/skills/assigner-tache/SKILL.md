---
name: assigner-tache
description: Assigne une tâche à un équipier, la lui retire, ou crée une nouvelle tâche hors plan, avec ou sans destinataire. À utiliser quand l'équipier dit « donne T-802 à Mathieu », « assigne-moi T-803 », « ajoute une tâche pour corriger la caméra », « T-802 n'est plus à Loucas ».
---

# Assigner ou créer une tâche

Chacun peut assigner une tâche à chacun. L'assignation dit à qui elle revient ; elle ne vaut pas réservation : le travail commence avec le skill `prendre-tache`. Réponds en français.

Prénom → poste : ligne « Titulaire » des journaux `Suivi/Poste N.md`.

```bash
E="powershell -NoProfile -ExecutionPolicy Bypass -File outils/equipe/equipe.ps1"
$E assigner T-802 P3             # donner T-802 à P3
$E assigner T-802 personne       # la rendre libre
$E ajouter "Titre court" -Pour P2   # créer une tâche hors plan (H-0xx) ; sans -Pour, elle est libre
```

Ajouter `-Signature "<ligne d'attribution demandée par la session>"` s'il y en a une. Le script valide et envoie lui-même.

- **Code 2 et « ATTENTION »** : rien n'a été fait (tâche déjà en cours, déjà assignée à un autre, ou tâche proche déjà existante). Le dire à l'équipier et attendre sa réponse. `-Force` seulement s'il confirme.
- Avant `ajouter`, comparer soi-même le sens avec les tâches existantes (`etat`) : le script ne compare que les mots.
- La personne le voit au début de sa prochaine session. Besoin d'expliquer ce qu'on attend : ajouter une demande (skill `demande`).
- Une assignation se refuse : `assigner T-802 personne`, avec un mot à celui qui l'a donnée.
