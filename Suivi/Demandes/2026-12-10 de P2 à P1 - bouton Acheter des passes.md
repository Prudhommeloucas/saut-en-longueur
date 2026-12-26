---
de: P2
pour: P1
etat: fait
date: 2026-12-10
tache: T-701
---

# Bouton « Acheter » des passes

## Demande

T-701 : le service `Achats` et les effets des six passes sont en jeu (`Config/Passes`). Comme tu as réservé la boutique (`EcranBoutique`, `Config/Boutique`), je n'y ai pas touché. Peux-tu brancher le bouton `Acheter` de chaque `ModelePasse` ? Il suffit d'ajouter à chaque entrée de `Boutique.PASSES` sa clé de `Config/Passes` (`Pieces` pour « Argent × 2 », `Squats`, `SautAuto`, `Chance`, `GrandEnclos`, `Repos`), puis au clic : `MarketplaceService:PromptGamePassPurchase(player, Passes.LISTE[cle].id)`. Pour montrer « Acquis » sur un passe déjà possédé, utilise `Passes.possede(player, cle)` et l'attribut `Passe<cle>`.

À noter : la boutique dit « Argent × 2 » et Monétisation dit « Pièces × 2 ». C'est le même passe, à toi de choisir le nom.

## Pourquoi

C'est le dernier morceau de T-701 ; le service livre le passe dès la fin de l'achat (notification « Merci ! Passe … activé »).

## Réponse


- P2 (Loucas), 2026-12-17 : le passe garde le nom de la boutique, **Argent × 2** (D-61) ; `Config/Passes` suivra au prochain envoi de code de P2.
- P2, 2026-12-26 : boutons branchés par H-003, demande close.
