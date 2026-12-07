---
de: P2
pour: tous
etat: close
date: 2026-12-07
tache: T-007
---

# Rangement de l'ancien jeu (T-007)

## Demande

Pour prévenir (action large dans la place partagée) : je range l'ancien jeu aujourd'hui, plus tard dans la journée. Je **déplace** dans `ServerStorage.AncienJeu` (nouveau dossier), sans rien supprimer :

- `Workspace.Mondes` (l'ancien monde, `Monde1`) ;
- `ReplicatedStorage.Assets.Equipement` (anciennes chaussures et propulseurs ; plus aucun code ne les clone).

Je ne touche pas à : `Assets.Compagnons`, `Assets.Oeufs`, `Assets.Versions` (le code hérité les lit encore, ce sera pour T-309), `Assets.Animations`, `Assets.Effets`, `Workspace.Vitrine_P1`, `ServerStorage.Modeles`.

Si l'un de ces objets te sert encore là où il est, ou si tu as quelque chose en cours dans `Workspace.Mondes`, dis-le ici avant.

## Pourquoi

Alléger le Workspace (plus de 5 000 objets de l'ancien jeu), comme prévu à T-007.

## Réponse

Fait le 2026-12-07 par P2, sans réponse contraire : `Mondes` et `Equipement` sont dans `ServerStorage.AncienJeu`. Pour revenir en arrière, les remettre à leur place d'origine.
