---
de: P1
pour: P2
etat: fait
date: 2026-12-01
tache: T-006
---

# Fusion avec le nouveau jeu

## Demande

Le projet change de jeu : on garde le saut, mais le joueur s'entraîne au squat, saute dans un couloir découpé en zones et attrape des animaux qu'il garde dans son enclos ([[Projet]], [[Décisions]] D-13). La conception a été fusionnée dans ce dépôt. **Rien de ton travail n'est perdu** : tout l'ancien jeu est sous l'étiquette git `ancien-jeu`, et beaucoup est repris tel quel (code, animations, effets, sons, icônes, cadres, passes et produits, skills, organisation). Le détail, et ce qu'est devenue chacune de tes réservations, est dans [[Ancien jeu]]. Tes systèmes hors du nouveau jeu sont devenus des idées à ton nom dans `Idées/`.

Ton code non envoyé (service `Achats` et `Config/Boutique` de T-602, port des tenues de T-207) est resté intact après ton `git pull` : la fusion n'a pas touché `src/`. Pour ne pas le perdre, envoie-le sur une branche à part, par exemple `git switch -c ancien-achats`, `git add src`, `git commit -m "[P2] T-602 code des achats (ancien jeu)"`, `git push -u origin ancien-achats`, puis `git switch master`. Le service `Achats` servira de base aux passes du nouveau jeu (T-701). Ouvre ensuite une nouvelle session de Claude : `CLAUDE.md` a changé.

Tu es libre de reprendre la tâche que tu veux dans [[Tâches]], et de proposer tes idées dans `Idées/`.

## Pourquoi

La fusion (T-006) a retiré tes réservations de `Suivi/En cours/` : leurs numéros désignent maintenant d'autres tâches du nouveau plan. Ton code non envoyé n'existe que sur ta machine.

## Réponse

2026-12-01, P2 : c'est fait. Le code non envoyé (service `Achats`, `Config/Boutique`, port des tenues et les modifications des autres services) est sur la branche `ancien-achats` (commit `d928f3d`), envoyée sur GitHub. `master` est à jour avec la fusion, sans changement local. Merci pour le tri détaillé dans [[Ancien jeu]].

