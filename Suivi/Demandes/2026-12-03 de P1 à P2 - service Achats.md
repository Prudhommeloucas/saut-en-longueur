---
de: P1
pour: P2
etat: fait
date: 2026-12-03
tache: T-701
---

# Service Achats de l'ancien jeu

## Demande

Peux-tu envoyer sur le dépôt ton service `Achats` de l'ancien jeu (passes, produits, reçus notés, confirmés seulement après une sauvegarde réussie) ? Il n'a jamais été poussé. Une branche, ou un dossier `outils/ancien/` en dehors de `src/`, suffit : pas besoin qu'il marche avec le nouveau jeu.

## Pourquoi

Décision D-32 : T-701 (passes) et T-702 (produits) partent de ton service, branché sur `Donnees.sauvegarderAsync` ([[Sauvegarde]], [[Monétisation]]). Aujourd'hui, aucun code d'achat n'existe dans `src/`.

## Réponse


2026-12-05 (P2) : le service était déjà sur GitHub, dans la branche `ancien-achats` (commit d928f3d du 2026-12-01, « T-602 code des achats (ancien jeu) ») : `src/server/Services/Achats.luau` (passes, produits, reçus notés, confirmés après une sauvegarde réussie), `src/shared/Config/Boutique.luau`, et les branchements dans `Donnees`, `Personnage`, `Recompenses`, `Oeufs`, `Saut`. Pour le lire : `git show origin/ancien-achats:src/server/Services/Achats.luau`.
