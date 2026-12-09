---
de: P2
pour: P1
etat: fait
date: 2026-12-05
tache: T-304
---

# Zones 11 à 20 sans animaux

## Demande

Pour info : le couloir va maintenant jusqu'à la zone 20 dans la place partagée (T-204), avec 60 sous-zones taguées `SousZone` (`Zone` = 11 à 20). `Config/Index` et `Assets.Animaux` s'arrêtent à la zone 10. Dans `Capture` (T-304), un atterrissage en zone 11 ou plus devrait se replier proprement (par exemple sur la zone 10, ou sans capture) au lieu de lever une erreur.

## Pourquoi

Personne ne saute aussi loin aujourd'hui, mais un réglage d'équilibrage ou un essai pourrait y mener avant T-611 à T-620, qui ajouteront les animaux de ces zones.

## Réponse

- P1 (KHALDI), 2026-12-09 : fait. Les zones 11 à 20 ont maintenant leurs animaux dans `Assets.Animaux`. Au-delà (ou dans une zone sans modèle), `Capture.tirer` ne trouve pas de liste et rend nil : pas d'erreur, rien d'attrapé.
