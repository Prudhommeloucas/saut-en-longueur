---
name: sync-place
description: Synchronise le code de master dans la place Roblox partagée par Rojo, sans risque d'écraser le travail des autres. À utiliser juste après avoir envoyé du code sur GitHub, ou quand l'équipier demande de « synchroniser la place ».
---

# Synchroniser la place partagée

Applique « Synchroniser la place partagée » de `Équipe/Travailler à plusieurs.md`. Rojo remplace les scripts de la place par ceux du dossier `src/` : on ne synchronise donc que depuis un dépôt identique à `origin/master`. Réponds en français.

1. **Vérifier le dépôt.**

   ```bash
   git pull --rebase --autostash
   git status -sb
   ```

   Il faut `## master...origin/master` sans `[behind …]` ni `[ahead …]`, et **aucun fichier modifié ou non suivi dans `src/`**. Sinon, s'arrêter : envoyer d'abord le code (skill `fin-tache`) ou mettre de côté ce qui n'est pas prêt. Ne jamais synchroniser du code non envoyé.
2. **Vérifier Studio.** C'est la place partagée qui est ouverte (pas la copie personnelle ni la place `Test`), et Rojo n'est connecté nulle part ailleurs. Avec le MCP Roblox Studio : `list_roblox_studios`, puis `get_studio_state`.
3. **Lancer Rojo** en arrière-plan : `rojo serve` (Rokit : `~/.rokit/bin/rojo.exe serve`).
4. **Connecter** l'extension Rojo dans la place partagée. C'est un geste de l'équipier dans Studio, ou par le contrôle de l'ordinateur s'il l'a autorisé. Attendre la fin de la synchronisation.
5. **Déconnecter aussitôt** Rojo dans Studio, puis arrêter `rojo serve`.
6. **Vérifier** : lancer une partie de test et lire la sortie (`start_stop_play`, `get_console_output`). Une erreur nouvelle se corrige dans `src/`, jamais dans Studio.
7. Noter la synchronisation dans le journal du poste si elle n'y est pas déjà (« place partagée synchronisée par Rojo »).
