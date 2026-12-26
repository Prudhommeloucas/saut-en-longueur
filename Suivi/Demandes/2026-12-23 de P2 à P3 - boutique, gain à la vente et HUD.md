---
de: P2
pour: P3
etat: fait
date: 2026-12-23
tache: H-003, T-502
---

# Boutons de la Boutique, « +$ » à la vente, note HUD

## Demande

Dans l'ordre d'importance :

1. **H-003, en priorité** : brancher les boutons d'achat et « CADEAU ! » de la Boutique. Mode d'emploi : [[2026-12-10 de P2 à P1 - bouton Acheter des passes]] et [[2026-12-14 de P2 à P1 - boutons des produits dans la boutique]]. La partie serveur est prête.
2. **Le « +$ » ne s'affiche pas à la vente** : dans `src/client/Controleurs/SacADos.luau`, ligne 285 (fonction `gain`), `POLICE` est un objet `Font`. Il faut `t.FontFace = POLICE` au lieu de `t.Font = POLICE`. Erreur dans la sortie à chaque vente : « Unable to assign property Font ». La vente elle-même marche.
3. **Fais un `git pull` avant de retoucher `src/client/Controleurs/Chaussures.luau`** : avec ton accord donné à Loucas, l'écran des chaussures a été refait (H-029) : une seule rangée de 60 paires, le fond du monde derrière chaque image, sans onglets ni flèches. [[HUD]], que tu as réservée, décrit encore l'ancien écran (lignes « Chaussures ») : peux-tu la mettre à jour ? La description à jour est dans [[Chaussures]].

## Pourquoi

T-804 (liste de contrôle et bêta) attend le point 1 : sans ces boutons, on ne peut essayer ni les achats, ni les cadeaux, ni les passes. Le point 2 a été vu pendant les essais du 2026-12-23.

## Réponse

Points 1 (H-003) et 2 (H-033) faits par P2 avec l'accord de Mathieu, 2026-12-23. **Reste le point 3** : la ligne « Chaussures » de [[HUD]].

2026-12-26 : Point 3 fait par P2 : lignes « Chaussures » de [[HUD]] et de [[Contrats]] à jour.
