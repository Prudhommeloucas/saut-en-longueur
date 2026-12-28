---
auteur: Loucas
etat: proposee
date: 2026-12-01
---

# Saut d'adresse

Idée venue de l'ancien jeu, conçue par l'équipe et en partie réalisée par Loucas (P2). Voir [[Ancien jeu]].

## L'idée

En plus de la jauge, un petit geste d'adresse : appuyer au bon moment juste avant de toucher le sol donne une réception réussie (bonus de chance de mutation), et les réceptions réussies d'affilée forment une série.

## Ce que ça apporte au joueur

Le joueur présent fait un peu mieux que le joueur qui laisse le saut automatique, sans punir personne.

## Ce que ça demande

- Code : réception, série et bonus déjà écrits (service et contrôleur `Saut`, T-103 de l'ancien plan).
- Map et animaux : aucun.
- Interface, effets, sons : indice de réception, effet et son de réception parfaite ; animation `reception_ratee` déjà publiée.

Détail complet de l'ancienne conception : `git show "ancien-jeu:Conception/Saut.md"`.

## Proposition du 2026-12-28 (à décider)

- Un cercle se resserre sur le joueur juste avant le sol. Appuyer dans les 0,25 s autour du contact : « Réception parfaite ! ».
- Bonus : chances de mutation et de taille × 1,1 sur cet animal, + 0,05 par réception réussie d'affilée, au plus × 1,3 à la cinquième. Raté ou pas essayé : × 1, jamais de perte.
- Pas de bonus sur un Saut chanceux : les chances affichées avant l'achat restent exactes.
- Le serveur vérifie le moment de l'appui. Marge un peu plus large au tactile et à la manette.

## Décision de l'équipe

À décider (change les chances). Avant :

`plus tard`, 2026-12-01 : gardée à la fusion avec le nouveau jeu, à reprendre après la sortie (phase 9) sans changer le cœur du jeu.
