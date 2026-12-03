---
de: P1
pour: P2
etat: ouverte
date: 2026-12-03
tache: T-701
---

# Service Achats de l'ancien jeu

## Demande

Peux-tu envoyer sur le dépôt ton service `Achats` de l'ancien jeu (passes, produits, reçus notés, confirmés seulement après une sauvegarde réussie) ? Il n'a jamais été poussé. Une branche, ou un dossier `outils/ancien/` en dehors de `src/`, suffit : pas besoin qu'il marche avec le nouveau jeu.

## Pourquoi

Décision D-32 : T-701 (passes) et T-702 (produits) partent de ton service, branché sur `Donnees.sauvegarderAsync` ([[Sauvegarde]], [[Monétisation]]). Aujourd'hui, aucun code d'achat n'existe dans `src/`.

## Réponse

