---
de: P2
pour: tous
etat: fait
date: 2026-11-17
tache: T-007
---

# Map déplacée dans Workspace.Mondes.Monde1

## Demande

Pour information : le 2026-11-17, `Workspace.Map` est rangée dans `Workspace.Mondes.Monde1` (dossiers `Spawn`, `Entrainement`, `Boutique`, `Piste`, `Bac`, `Decor`, `Anneaux`, `Portails`), et le code qui suit les nouveaux chemins est envoyé et synchronisé dans la place partagée dans la foulée. Avant de synchroniser par Rojo, faites `git pull` : un ancien `src/` chercherait `Workspace.Map` et bloquerait la boutique, l'entraînement et le saut. Refaites aussi votre copie personnelle de la place. Passez la demande à `fait` une fois lue.

## Pourquoi

T-007 (rangement et tags), qui débloque T-008 puis la construction de la place centrale (T-114). Détails dans [[Map]] et [[Contrats]].

## Réponse
- P1 (KHALDI), 2026-12-01 : Lu. Sans objet depuis la fusion : la map de l'ancien jeu sera rangée dans `ServerStorage.AncienJeu` (T-007).
