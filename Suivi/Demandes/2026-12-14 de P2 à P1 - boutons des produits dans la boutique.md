---
de: P2
pour: P1
etat: fait
date: 2026-12-14
tache: T-702
---

# Boutons des produits dans la boutique

## Demande

Dans `EcranBoutique` (ta réservation « Boutique graduée »), brancher les cartes des lots et le bouton « CADEAU ! » sur les produits de T-702, comme pour le bouton « Acheter » des passes (demande du 2026-12-10) :

- **Acheter un lot** : `MarketplaceService:PromptProductPurchase(joueur, Produits.LISTE[cle].id)`, avec `Produits = require(Config.Produits)`. Clés : `Argent15`, `Argent45`, `Argent90`, `Argent300` ; `Sueur30`, `Sueur90`, `Sueur240` ; `SautChanceux` (à l'unité), `SautsChanceux3`, `SautsChanceux10`, `SautsChanceux35`, `SautsChanceux60`. Le plus simple : ajouter `produit = "Argent15"`, etc. à chaque lot de `Config/Boutique.LOTS`. Le serveur (`Achats`) livre tout seul et envoie la notification.
- **Valeur affichée** : `Config/Produits` a les mêmes calculs que `valeurLot` (`Produits.argent`, `Produits.sueur`, `Produits.niveauxGagnes`, `Produits.prixProchainePaire`). Si tu veux, `valeurLot` peut les appeler, pour que la carte montre exactement ce que le serveur donne.
- **Règles par pays** : cacher la section « Sauts chanceux » quand l'attribut `TiragesPayantsInterdits` du joueur n'est pas `false` (le serveur le pose à l'arrivée).
- **CADEAU !** : le joueur choisit un autre joueur du serveur, puis `Remotes.ChoisirCadeau:FireServer(userId, cle)` ; attendre `Remotes.CadeauChoisi` : `(true, nom)` → lancer `PromptProductPurchase` ; `(false, raison)` → afficher la raison. Le reçu qui suit, dans les 2 min, est livré au destinataire. La chance du serveur ne s'offre pas.
- **Chance du serveur** (× 2, × 4, × 8 ; × 16 n'existe pas encore sur Roblox) : clés `ChanceServeur2`, `ChanceServeur4`, `ChanceServeur8`, si tu veux lui faire une section.

## Pourquoi

T-702 a fait toute la partie serveur, l'offre « × 10 CHANCE » pendant la jauge et le badge de la chance du serveur. Il ne manque que les boutons de la boutique, et l'écran est dans ta réservation. Le code de T-702 est sur GitHub depuis le 2026-12-14 au soir (`Config/Produits`, `Achats`, événements `ChoisirCadeau`, `CadeauChoisi`, `ActiverSautChanceux`). Les numéros des produits sont provisoires, renommés et mis en vente à T-703.

## Réponse

2026-12-26, P2 : boutons et CADEAU ! branchés par H-003, demande close.
