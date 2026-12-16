---
name: prendre-tache
description: Réserve une tâche du projet (T-xxx, H-xxx ou travail hors plan) avant de commencer à la modifier, et prévient si un autre la fait déjà. À utiliser quand l'équipier choisit une tâche, dit « je prends T-105 », « on fait T-207 », ou avant la première modification d'un travail non encore réservé.
---

# Prendre une tâche

Applique « Réserver avant de commencer » de `CLAUDE.md`. Réponds en français.

1. **Numéro.** La tâche est dans `Suivi/Tâches.md` (`T-…` du plan, `H-…` hors plan). Travail qui n'y est pas, même un petit correctif : le créer d'abord (`ajouter "Titre court"`, skill `assigner-tache`).
2. **Même travail ?** Comparer le sens de la demande avec les travaux en cours et assignés (tableau du début de session, ou `etat`). Si un autre fait la même chose sous un autre nom, **prévenir l'équipier et attendre sa réponse**.
3. **Ce qu'elle touche.** Lire seulement les notes liées à la tâche, puis lister les fichiers du dépôt et les objets de Studio qu'elle va modifier. Être précis : un dossier entier (`src/client/Controleurs/`) bloque tout le monde.
4. **Réserver** :

   ```bash
   powershell -NoProfile -ExecutionPolicy Bypass -File outils/equipe/equipe.ps1 prendre T-105 \
     -Touche "src/client/Controleurs/Vente.luau; assets/plans/ecran_vente.luau" \
     -Studio "StarterGui.EcranVente" -Notes "Ce qui est prévu, ce qui est laissé de côté."
   ```

   Séparer par des `;`. Ajouter `-Signature "<ligne d'attribution demandée par la session>"` s'il y en a une. Le script se met à jour, vérifie, écrit `Suivi/En cours/T-105.md` et l'envoie.
5. **Lire la réponse.**
   - « réservée et envoyée » : l'annoncer en une phrase, avec les remarques du script (dépendances, travaux proches), puis commencer.
   - **« ATTENTION », code 2 : rien n'est réservé.** Dire à l'équipier qui fait quoi, et lui proposer : une autre tâche, une demande à la personne (skill `demande`), ou attendre. `-Force` seulement s'il répond qu'ils se sont mis d'accord.
   - Autre échec : l'expliquer, ne pas commencer.

## Pendant la tâche

- Un fichier ou un objet en plus : l'ajouter à « Ce que la tâche touche », entre accents graves, et envoyer la réservation.
- Pause : `etat: en pause` (ou `en attente`, avec la raison dans les notes), puis envoyer.
- Une seule réservation `en cours` par personne, sauf petite tâche liée.
