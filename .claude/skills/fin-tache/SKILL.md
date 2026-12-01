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

## Clore

1. **Cocher** la tâche dans `Suivi/Tâches.md` : `- [x] T-105 <intitulé> (AAAA-MM-JJ, P2)`. Une partie faite et une partie laissée : ajouter une parenthèse courte, comme les lignes déjà cochées.
2. **Journal du poste** : une ligne à la fin de `Suivi/Poste N.md` : `- AAAA-MM-JJ — T-105 terminée : <ce qui a été fait, chiffres utiles, ce qui reste ou a été laissé>`.
3. **Notes et registres** : mettre à jour en quelques lignes les notes touchées (valeur d'équilibrage, système, décision ; liens `[[…]]`). Tout identifiant d'asset publié va dans le registre de `Suivi/Registre/`. Une décision d'équipe va dans `Décisions.md`. Un nom, tag ou attribut nouveau va dans `Réalisation/Contrats.md`.
4. **Supprimer la réservation** : `git rm "Suivi/En cours/T-105.md"`.
5. **Partager** :

   ```bash
   git add -A
   git status -s          # relire : rien d'étranger à la tâche, aucun secret
   git commit -m "[P2] T-105 <résumé court>"
   git pull --rebase --autostash
   git push
   ```

   Ajouter les lignes d'attribution demandées par la session. Si du code non testé doit rester en local, ne pas faire `git add -A` : ajouter les fichiers un par un.
6. **Si du code a été envoyé** : synchroniser la place partagée avec le skill `sync-place`.
7. Résumer à l'équipier ce qui est fait, ce qui est envoyé et ce qui reste.
