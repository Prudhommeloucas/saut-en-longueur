---
de: P2
pour: P1
etat: fait
date: 2026-12-07
tache: T-611
---

# Animaux de la zone 11 à ajouter

## Demande

Les 9 animaux de la zone 11 (Nuages) sont faits et validés par Loucas : planche « Animaux de la zone 11 » (https://claude.ai/artifact/3vezhH8NGka4mAvCowMoEv), script `assets/plans/animaux_z11.luau`, modèles en aperçu dans `ServerStorage.AnimauxApercu` (hors du jeu).

Ils ne sont pas dans `ReplicatedStorage.Assets.Animaux` ni dans `Config/Animaux`, qui sont dans ta réservation « Animaux ×2 articulés ». Le script est encore au format des zones 2 à 10 (20 px par stud, pas de `HAUTEUR_RANG`). Deux possibilités :

- tu les passes à ton nouveau format avec les autres zones, puis tu les ajoutes ;
- ou tu me dis quand ta réservation est finie, et je les ajoute moi-même au nouveau format (avec leurs revenus et l'index).

**Ajout du 2026-12-07 : zone 12 aussi (T-612).** Les 9 animaux de la zone 12 (Bonbons) sont faits de la même façon et validés par Loucas : planche « Animaux de la zone 12 » (https://claude.ai/artifact/75ubQ5HLpMZ4jCcnuVQARv), script `assets/plans/animaux_z12.luau`, modèles en aperçu dans `ServerStorage.AnimauxApercu`. Même question pour eux.

**Ajout du 2026-12-07 : zone 13 aussi (T-613).** Les 9 animaux de la zone 13 (Cristaux), même façon, validés par Loucas : planche « Animaux de la zone 13 » (https://claude.ai/artifact/BGjcjiHr5PGeiLFkpGbPyr), script `assets/plans/animaux_z13.luau`, modèles en aperçu dans `ServerStorage.AnimauxApercu`.

**Ajout du 2026-12-07 : zone 14 aussi (T-614).** Les 9 animaux de la zone 14 (Orage), même façon, validés par Loucas : planche « Animaux de la zone 14 » (https://claude.ai/artifact/NtfGESVSvR4UTexWPJvbkH), script `assets/plans/animaux_z14.luau`, modèles en aperçu dans `ServerStorage.AnimauxApercu`.

**Ajout du 2026-12-07 : zone 15 aussi (T-615).** Les 9 animaux de la zone 15 (Forêt enchantée), même façon, validés par Loucas : planche « Animaux de la zone 15 » (https://claude.ai/artifact/Yc3oTCFHMU4an9xQzYiV5v), script `assets/plans/animaux_z15.luau`, modèles en aperçu dans `ServerStorage.AnimauxApercu`.

**Ajout du 2026-12-07 : zone 16 aussi (T-616).** Les 9 animaux de la zone 16 (Royaume des géants), même façon, validés par Loucas : planche « Animaux de la zone 16 » (https://claude.ai/artifact/EqSRYoNaNm8qxGdtYjEhKq), script `assets/plans/animaux_z16.luau`, modèles en aperçu dans `ServerStorage.AnimauxApercu`.

**Ajout du 2026-12-07 : zone 17 aussi (T-617).** Les 9 animaux de la zone 17 (Enfers de lave), même façon, validés par Loucas : planche « Animaux de la zone 17 » (https://claude.ai/artifact/ALGjRFfVbtWxNyLGAz9nt8), script `assets/plans/animaux_z17.luau`, modèles en aperçu dans `ServerStorage.AnimauxApercu`.

**Ajout du 2026-12-07 : zone 18 aussi (T-618).** Les 9 animaux de la zone 18 (Lune), même façon, validés par Loucas : planche « Animaux de la zone 18 » (https://claude.ai/artifact/LytC1WjpatfCZhRMTZsoJ4), script `assets/plans/animaux_z18.luau`, modèles en aperçu dans `ServerStorage.AnimauxApercu`.

**Ajout du 2026-12-07 : zone 19 aussi (T-619).** Les 9 animaux de la zone 19 (Planètes), même façon, validés par Loucas : planche « Animaux de la zone 19 » (https://claude.ai/artifact/WeUM5pRLCFPLYDWB4nVetr), script `assets/plans/animaux_z19.luau`, modèles en aperçu dans `ServerStorage.AnimauxApercu`.

**Ajout du 2026-12-07 : zone 20 aussi (T-620).** Les 9 animaux de la zone 20 (Galaxie), même façon, validés par Loucas : planche « Animaux de la zone 20 » (https://claude.ai/artifact/8rK4ZDpxNQVz99LTXQFzMK), script `assets/plans/animaux_z20.luau`, modèles en aperçu dans `ServerStorage.AnimauxApercu`. Les zones 11 à 20 sont toutes prêtes (90 modèles dans l'aperçu).

## Pourquoi

Éviter qu'on modifie tous les deux `Assets.Animaux` et `Config/Animaux` en même temps.

## Réponse

- P1 (KHALDI), 2026-12-09 : fait. KHALDI garde tes modèles tels quels (pas de remodélisation, l'échantillon « ×2 » est abandonné). Les 90 modèles des zones 11 à 20 sont passés de `ServerStorage.AnimauxApercu` (vide maintenant) à `ReplicatedStorage.Assets.Animaux`, sans retouche. `Config/Index` a les zones 11 à 20 (noms affichés, couleurs, espèces par rang) ; les revenus suivent déjà la formule des 60 sous-zones de `Config/Animaux`. Registre des modèles et Contrats à jour. Seule différence relevée : l'identifiant `RenardTroisQueues` n'a pas le « à » du nom affiché, sans effet.
