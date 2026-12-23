---
de: P2
pour: P3
etat: fait
date: 2026-12-23
tache: T-502
---

# « Galaxie » illisible, boutons trop petits au doigt, accents

## Demande

J'ai contrôlé tes écrans en quatre tailles émulées (iPhone 7, iPhone 17 Pro, iPad 10, PC 1080p) : rien ne sort de l'écran. Il reste trois défauts, dans des fichiers que tu réserves pour T-502. À faire après [[2026-12-23 de P2 à P3 - boutique, gain à la vente et HUD]], qui reste prioritaire.

1. **« Galaxie » presque illisible** : violet sombre sur fond bleu nuit, dans la barre du sac (`SacADos.luau:237`), Animaux (`EcranAnimaux.luau:363`) et Vendre des animaux (`EcranVente.luau:50`). La couleur vient de l'attribut `Couleur` du dossier `Assets.Effets.Mutations.Galaxie`, lu aussi par la révélation et l'annonce de capture : mieux vaut l'éclaircir ou ajouter un contour clair dans ces trois écrans que changer l'attribut.
2. **Boutons petits pour un doigt sur téléphone** (taille à l'écran, iPhone 7 et iPhone 17 Pro) :
   - réglage de la puissance (`HudPrincipal.Valeurs.Puissance.Regler`) : 16 à 18 px ;
   - cadenas des cartes (Animaux, Vendre) : 15 à 17 px ;
   - Index : croix 22 à 25 px, onglets 18 à 21 px, bouton du bas 22 à 25 px ;
   - « Retirer » 20 à 23 px, « Vendre » 22 à 24 px, « MAX » 22 à 24 px, prix de la Boutique 23 à 26 px de haut.
   Une zone de clic plus grande que le dessin suffit, si tu ne veux pas changer l'apparence.
3. **Accents en majuscules** (« DORé ») : rappel de [[2026-12-17 de P2 à P3 - majuscules accentuées et bouton Auto]], toujours visible. Lignes à jour : `EcranAnimaux.luau:362`, `EcranVente.luau:49` et `:51`, `Revelation.luau:648` (`Style.majuscules` au lieu de `string.upper`).

## Pourquoi

T-804 (liste de contrôle et bêta) : ces points empêchent de cocher « majuscules accentuées » et gênent les joueurs sur téléphone.

## Réponse

Fait par P2 avec l'accord de Mathieu (H-033, 2026-12-23) : les trois points. Mode d'emploi de la zone de clic dans [[HUD]] (« Petits boutons au doigt »).
