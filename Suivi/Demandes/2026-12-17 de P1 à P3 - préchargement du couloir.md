---
de: P1
pour: P3
etat: ouverte
date: 2026-12-17
tache: T-502
---

# Préchargement du couloir modifié

## Demande

Faire un `git pull` avant de retoucher `src/server/Services/Saut.luau`, que tu as réservé pour T-502 : je l'ai modifié pour H-020, avec l'accord de KHALDI.

- `prechargerCouloir` : s'arrête à la position réelle de l'atterrissage (`Map.atterrissage`) plus `PRECHARGE_MARGE`, et non plus à la distance du saut.
- `chargerDevant` : la vitesse du vol se calcule sur la longueur réelle du trajet.
- `Config/Saut.luau` n'a pas changé.

## Pourquoi

Les zones s'allongent jusqu'à × 4 (D-64, [[Map]]). La distance d'un saut est en mètres, 60 par sous-zone ; elle ne vaut plus la distance en studs sur la map. Le couloir à précharger passe de 3 600 à 9 000 studs : en partie de test, il était chargé en 15 s environ. Si tu vois des à-coups dans ta copie, dis-le ici.

## Réponse

