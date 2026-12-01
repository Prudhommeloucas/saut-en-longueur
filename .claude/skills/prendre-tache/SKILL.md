---
name: prendre-tache
description: Réserve une tâche du projet (T-xxx ou travail hors plan) avant de commencer à la modifier. À utiliser quand l'équipier choisit une tâche, dit « je prends T-105 », « on fait T-207 », ou avant la première modification d'une tâche non encore réservée.
---

# Prendre une tâche

Applique la règle « Réserver avant de commencer » de `CLAUDE.md` et de la note `Équipe/Travailler à plusieurs.md`. Réponds en français.

## Étapes

1. **Dépôt à jour.** `git pull --rebase --autostash`, puis `git status -sb` : `master` ne doit pas être en retard. En cas d'échec, s'arrêter et l'expliquer.
2. **Poste.** Lire `CLAUDE.local.md` : numéro du poste (`P1`, `P2`, `P3`) et prénom. S'il manque, dérouler `Équipe/Première session.md` d'abord.
3. **La tâche existe et n'est pas faite.** La chercher dans `Suivi/Tâches.md` (`- [ ] T-105 …`). Cochée : le dire et proposer autre chose. Travail hors plan (correctif, prototype) : passer à l'étape 6 avec un nom court, par exemple `Correctif caméra - P2`.
4. **Elle est libre.** Aucun fichier `Suivi/En cours/T-105.md`. S'il existe, la tâche est prise : dire par qui (champ `qui`) et proposer d'autres tâches.
5. **Ses dépendances sont faites.** Lire sa ligne dans le tableau de `Déroulé du développement.md` (colonne « Dépend de ») et vérifier que chaque tâche citée est cochée dans `Suivi/Tâches.md`. Une dépendance partielle (« T-207 pour les rendus ») limite la réservation à la partie possible : l'écrire dans la réservation.
6. **Ce qu'elle touche.** Lire seulement les notes liées à la tâche (liens `[[…]]` de sa ligne), puis lister les fichiers du dépôt et les objets de Studio qu'elle va modifier. Vérifier qu'aucune autre réservation de `Suivi/En cours/` n'annonce les mêmes ; sinon proposer une demande (skill `demande`).
7. **Écrire la réservation** dans `Suivi/En cours/T-105.md`, d'après `Suivi/Modèle de réservation.md` :

   ```markdown
   ---
   qui: P2
   prenom: Loucas
   etat: en cours
   debut: AAAA-MM-JJ
   tache: T-105
   ---

   # T-105

   ## Tâche

   T-105 <intitulé exact de Tâches.md>

   ## Ce que la tâche touche

   - Dépôt : `chemins/…`
   - Studio : `Workspace.…`, `StarterGui.…` (ou « rien »)

   ## Notes

   Ce qui est prévu, ce qui est laissé de côté.
   ```

8. **Envoyer tout de suite**, seulement ce fichier :

   ```bash
   git add "Suivi/En cours/T-105.md"
   git commit -m "[P2] T-105 réservée"
   git pull --rebase --autostash
   git push
   ```

   Si le pull fait apparaître une réservation du même nom venue d'un autre poste, la tâche vient d'être prise : retirer la sienne (`git rm`, commit, push) et proposer une autre tâche.
9. Annoncer en une phrase que la tâche est réservée, puis commencer.

## Règles

- Une réservation par personne à la fois, sauf petite tâche liée.
- Si la liste de ce que touche la tâche change en route, mettre le fichier à jour et l'envoyer.
- Les fichiers communs (`Remotes.luau`, `init.server.luau`, `init.client.luau`, `Config/Textes`) ne se réservent pas.
