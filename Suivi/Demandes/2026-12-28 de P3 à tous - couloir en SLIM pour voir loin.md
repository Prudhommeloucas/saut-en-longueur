---
de: P3
pour: tous
etat: ouverte
date: 2026-12-28
tache: H-059
---

# Les dossiers Sol, Murs et Decor des zones deviennent des Models (SLIM)

## Demande

Pour information, rien à faire : dans la place partagée, les dossiers `Sol`, `Murs` et `Decor` de chaque `Map.Couloir.ZoneN` deviennent des **Models** du même nom, avec les mêmes enfants, réglés en `LevelOfDetail = SLIM`. Ne pas modifier ces dossiers pendant le changement (quelques minutes).

Le code et les plans qui les lisent par leur nom (`zone.Sol`, `zone.Murs`, `zone.Decor`, `FindFirstChild`, `GetChildren`) continuent de marcher. Un plan qui recrée l'un d'eux en Folder (relancer `99_placement.luau`, par exemple) perd le réglage : relancer ensuite `assets/plans/decor/95_lointain.luau`.

## Pourquoi

Demande de Mathieu : au loin, le couloir ne se charge pas (le streaming s'arrête à 1 024 studs). Avec SLIM, Roblox affiche une version légère des zones lointaines au lieu du vide, avec moins d'appels de dessin. Voir [[Map]] et [[Contrats]].

## Réponse

2026-12-29 : fait dans la place partagée (60 Models SLIM, 24 ponts et arcs-en-ciel en SLIM, 9 planètes et anneaux toujours chargés). Essayé en Play : couloir visible jusqu'à la zone 20, aucune erreur.
