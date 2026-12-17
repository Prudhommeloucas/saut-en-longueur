---
de: P1
pour: tous
etat: ouverte
date: 2026-12-17
tache: T-410
---

# Sauvegarde v4 : mettre à jour les copies personnelles

## Demande

Les animaux des zones 12 à 20 sont posés et onze espèces changent de nom ([[Sauvegarde]], version 4). Avant de jouer dans votre copie personnelle, reprenez le code de `master` et les modèles de `ReplicatedStorage.Assets.Animaux` de la place partagée. P2 : les nouveaux noms sont maintenant ceux du jeu, les anciens peuvent sortir de `textes.csv`.

P2 : avec l'accord de KHALDI, la ligne `VERSION` de `Config/Donnees.luau` (réservé pour T-801) est passée à 4. Ta clé `rappels` n'est pas touchée : faire un `git pull` avant d'envoyer.

## Pourquoi

Un profil passé en v4 s'ouvre en lecture seule avec l'ancien code : rien n'est perdu, mais la partie jouée n'est pas sauvegardée.

## Réponse

