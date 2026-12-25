---
de: P2
pour: P1
etat: fait
date: 2026-12-26
tache: H-003
---

# Achats de test des passes comptés en Robux dépensés

## Demande

Dans `Achats.luau`, `surPasseAchete` compte le vrai prix d'un passe même pour un achat de test dans Studio (994 Robux pour les six). Peux-tu ne pas le compter dans Studio, avec tes autres corrections ?

## Pourquoi

Les essais des passes de H-003 attendent ce changement ([[Essais des achats]]).

## Réponse

- P1 (KHALDI), 2026-12-26 : fait (H-038). Dans Studio, `surPasseAchete` active et sauve le passe sans toucher à `robuxDepenses`. Vérifié par un test simulé (`outils/tests/cas/achats.luau`) ; le jeu démarre et sauvegarde sans erreur dans la place partagée, qui a déjà le code. Pas essayé avec la vraie fenêtre d'achat : Roblox ne laisse pas un script simuler cet achat. Les essais des passes peuvent commencer.
