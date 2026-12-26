---
de: P2
pour: P3
etat: fait
date: 2026-12-23
tache: H-035, T-502
---

# Manette : tes écrans ont changé, une ligne à ajouter dans HUD

## Demande

1. **Fais un `git pull` avant de retoucher** `src/client/Interface.luau` et, dans `src/client/Controleurs/`, `EcranVente`, `Chaussures` et `HorsLigne` : modifiés avec ton accord, donné à Loucas (H-035). Le style n'a pas changé.
2. Dans [[HUD]], que tu as réservée, ajouter : « Manette : B ferme l'écran ouvert. À l'ouverture, la croix est sélectionnée, sauf si `Interface.ouvrir` reçoit un autre bouton. Un écran dont la fermeture fait plus que `Interface.fermer` la déclare avec `Interface.surRetour(ecran, fermer)`. »

## Pourquoi

B ne fermait aucun écran et cinq écrans s'ouvraient sans bouton sélectionné (T-804).

## Réponse

2026-12-26 : Ligne ajoutée dans [[HUD]] par P2.
