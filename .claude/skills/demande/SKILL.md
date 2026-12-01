---
name: demande
description: Crée une demande à un autre poste ou à toute l'équipe dans Suivi/Demandes/, ou répond à une demande reçue. À utiliser quand l'équipier a besoin d'un avis, d'aide, d'un objet réservé par un autre, ou veut prévenir l'équipe (« préviens P1 », « demande à tous », « réponds à la demande de P3 »).
---

# Demandes entre postes

Applique la section « Demandes » de `Équipe/Travailler à plusieurs.md`. Un fichier par demande : deux personnes n'écrivent jamais dans le même. Réponds en français.

Pour un manque que l'on peut combler soi-même (un tag, un nom d'écran, un son), pas de demande : on le fait dans sa tâche.

## Créer une demande

1. Lire `CLAUDE.local.md` pour le poste de départ (`P2`). Destinataire : `P1`, `P2`, `P3` ou `tous`.
2. Créer `Suivi/Demandes/AAAA-MM-JJ de P2 à P1 - sujet court.md` (ou `à tous`), d'après `Suivi/Demandes/Modèle de demande.md` :

   ```markdown
   ---
   de: P2
   pour: P1
   etat: ouverte
   date: AAAA-MM-JJ
   tache: T-105
   ---

   # Sujet

   ## Demande

   Ce qu'il faut, en une ou deux phrases, avec les noms exacts (fichiers, objets de Studio).

   ## Pourquoi

   À quoi cela sert, et quelle tâche attend la réponse.

   ## Réponse

   ```

   `pour: tous` pour toute l'équipe. `tache:` peut rester vide pour une information générale.
3. Faire relire le texte à l'équipier s'il vient de Claude et non de ses mots.
4. Envoyer :

   ```bash
   git add "Suivi/Demandes/<fichier>.md"
   git commit -m "[P2] demande à P1 : <sujet>"
   git pull --rebase --autostash
   git push
   ```

## Lire et répondre

1. Demandes reçues : fichiers de `Suivi/Demandes/` contenant `pour: P<poste>` ou `pour: tous` et `etat: ouverte`. Ignorer `Modèle de demande.md` et celles que le poste a lui-même écrites pour `tous`.
2. Pour répondre : écrire sous « Réponse » ce qui a été fait, où, et la date ; passer `etat` à `fait` (ou `refusee`, avec la raison).
3. Envoyer : `git commit -m "[P1] réponse à la demande de P2 : <sujet>"`, puis pull et push.
