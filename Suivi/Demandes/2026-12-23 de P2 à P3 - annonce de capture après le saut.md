---
de: P2
pour: P3
etat: fait
date: 2026-12-23
tache: H-034, T-502
---

# Annonce de capture : ton fichier a changé, une ligne à ajouter dans HUD

## Demande

1. **Fais un `git pull` avant de retoucher `src/client/Controleurs/AnnonceCapture.luau`** : je l'ai modifié avec ton accord, donné à Loucas (H-034). Le style n'a pas changé.
2. Dans [[HUD]], que tu as réservée, ajouter à la ligne « Annonce au serveur » : « Pendant un saut et sa révélation, l'annonce attend puis passe au retour ; coupée avant 3 s par un saut, elle repasse (H-034 ; `Annonce.APRES_SAUT`, `Annonce.DUREE_LUE`). »

## Pourquoi

Le contrôleur `Saut` masque cet écran pendant le saut : l'annonce passait alors sans être vue, et le joueur ne voyait jamais celle de son propre Titan.

## Réponse

2026-12-26 : Ligne ajoutée dans [[HUD]] par P2.
