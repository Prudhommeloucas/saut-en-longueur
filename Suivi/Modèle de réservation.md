---
qui: P2
prenom: Prénom
etat: modele
debut: 2026-11-11
tache: T-000
---

# Modèle de réservation

« Je prends T-105 » suffit : Claude vérifie, écrit et envoie la réservation (skill `prendre-tache`). À la main : copier cette note dans `Suivi/En cours/`, la nommer par la tâche (`T-105.md`, `H-012.md`), passer `etat` à `en cours` (ensuite `en pause` ou `en attente` si besoin), puis l'envoyer aussitôt. La supprimer à la fin. Voir [[Travailler à plusieurs]].

## Tâche

Numéro et intitulé, tels que dans [[Tâches]].

## Ce que la tâche touche

Les autres ne modifient pas ce qui est listé ici tant que la réservation existe, et Claude les prévient s'ils essaient. Mettre chaque nom entre accents graves : c'est ce que lisent les hooks.

- Dépôt : `src/server/Services/Saut.luau`, `assets/modeles/tribune/`
- Studio : `Workspace.Mondes.Monde1.Piste`, `StarterGui.HudSaut`

## Notes

Où en est la tâche, ce qui la bloque (`bloquée par T-…`), ce qu'il reste à faire si quelqu'un doit la reprendre.
