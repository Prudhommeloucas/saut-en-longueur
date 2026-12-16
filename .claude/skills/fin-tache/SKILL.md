---
name: fin-tache
description: Termine une tâche réservée du projet et la partage. À utiliser quand l'équipier dit que la tâche est finie, « on clôt T-105 », « fin de tâche », ou quand tout ce que demande la colonne « Terminé quand » du Déroulé est fait.
---

# Finir une tâche

Applique la section « Fin de tâche » de `CLAUDE.md`. Les commits et envois de fin de tâche sont autorisés d'avance par l'équipe. Réponds en français.

## Avant de clore

1. Relire la ligne de la tâche dans `Déroulé du développement.md`, colonne « Terminé quand », et vérifier chaque point. S'il en manque un, ne pas clore : le dire, et noter ce qui reste dans la réservation.
2. **Si du code a changé** (`git status` montre des fichiers de `src/`) :
   - `~/.rokit/bin/selene.exe src` et `~/.rokit/bin/stylua.exe --check src` sans erreur (corriger avec `stylua.exe src`) ;
   - le jeu se lance sans erreur dans la sortie, essayé dans la **copie personnelle** de la place. Sans Studio, ne pas envoyer le code : le laisser en local et le noter dans la réservation.

3. **Rien chez les autres** : `powershell -NoProfile -ExecutionPolicy Bypass -File outils/equipe/equipe.ps1 verifier`. « ATTENTION » : un fichier modifié est réservé par un autre (modification passée par un script, par exemple). Prévenir l'équipier et attendre sa réponse avant d'envoyer.

## Clore

1. **Cocher et libérer** : `powershell -NoProfile -ExecutionPolicy Bypass -File outils/equipe/equipe.ps1 terminer T-105 -Note "ce qui reste ou a été laissé"` (`-Note` facultatif). Coche `Suivi/Tâches.md` avec la date et le poste, et retire la réservation. Ancienne réservation sans numéro : donner son nom de fichier, une ligne `H-…` est créée. La tâche n'est finie qu'en partie : ne pas la terminer, écrire l'avancement dans la réservation.
2. **Journal du poste** : une ligne à la fin de `Suivi/Poste N.md` : `- AAAA-MM-JJ — T-105 terminée : <ce qui a été fait, chiffres utiles, ce qui reste ou a été laissé>`.
3. **Notes et registres** : mettre à jour en quelques lignes les notes touchées (valeur d'équilibrage, système, décision ; liens `[[…]]`). Tout identifiant d'asset publié va dans le registre de `Suivi/Registre/`. Une décision d'équipe va dans `Décisions.md`. Un nom, tag ou attribut nouveau va dans `Réalisation/Contrats.md`.
4. **Partager** aussitôt, seulement les fichiers de la tâche (une autre session de la même machine peut avoir du travail en cours) :

   ```bash
   git add "Suivi/Tâches.md" "Suivi/En cours" "Suivi/Poste 2.md" <fichiers de la tâche>
   git status -s          # relire : rien d'étranger à la tâche, aucun secret
   git commit -m "[P2] T-105 <résumé court>"
   git pull --rebase --autostash
   git push
   ```

   Ajouter les lignes d'attribution demandées par la session. Du code non testé reste en local.
5. **Si du code a été envoyé** : synchroniser la place partagée avec le skill `sync-place`.
6. Résumer à l'équipier ce qui est fait, ce qui est envoyé et ce qui reste.
