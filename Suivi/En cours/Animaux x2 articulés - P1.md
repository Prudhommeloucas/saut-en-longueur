---
qui: P1
prenom: KHALDI
etat: en cours
debut: 2026-12-04
tache: hors plan (prépare T-408)
---

# Animaux ×2, détaillés et articulés

## Tâche

Hors plan, demande de KHALDI : les 90 modèles d'animaux passent à 2 fois leur taille, avec des détails ajoutés pour garder leur caractère, et reçoivent des articulations (Motor6D) pour bouger dans l'enclos (T-408). Échelle par zone (+ 10 % par zone) dans `Config/Animaux`. Mutations Émeraude et Diamant adoptées.

## Ce que la tâche touche

- Dépôt : `assets/plans/animaux_z*.luau`, `src/shared/Config/Animaux.luau`, `src/shared/Config/Index.luau`, `src/shared/Config/Mutations.luau`, `Idées/Loucas - Mutations Émeraude et Diamant.md`, notes `Conception/Animaux.md`, `Réalisation/Contrats.md`, `Réalisation/Animations.md`, `Suivi/Décisions.md`, `Suivi/Registre/Registre des modèles.md`
- Studio : `ReplicatedStorage.Assets.Animaux`, `ServerStorage.AnimauxApercu` (modèles des zones 11 à 20 de P2, déplacés dans le jeu), `Workspace.Vitrine_P1` (vitrine d'essai, retirée à la fin)

## Notes

Essai d'abord sur un animal, validé par KHALDI, puis les 90.

- 2026-12-04 : Émeraude et Diamant ajoutées (`Config/Mutations`, notes). `Config/Animaux.echelle(zone)` ajouté (+ 10 % par zone). Script `assets/plans/animaux_articuler.luau` écrit. Plan de la zone 1 passé à 10 px par stud avec des détails (45 à 61 pièces) ; ours noir détaillé dans le plan de la zone 10 (S encore à 1/20 là). Échantillon de la zone 1 construit et articulé dans `Workspace.Vitrine_P1.EchantillonZ1` (pas dans `Assets.Animaux`), en attente de l'avis de KHALDI.
- 2026-12-05 : demande de KHALDI sur la zone 1 : hauteur selon le rang (`HAUTEUR_RANG` dans le plan : 2,5 / 5 / 7,5 / 10 studs par paire de rangs, 12 pour le secret ; remplace le ×2 uniforme), pattes allongées (corps remonté de 6 à 12 px de planche, pieds au sol inchangés ; jambes ajoutées au poussin et aux lapins), cous en 3 ou 4 blocs (âne, cheval, cerf). Articulation : membre `Cou` (la tête lui est reliée), règle « prolonge » (Cou2 oui, Coussinet non). Échantillon refait dans `EchantillonZ1` (+ dossier `Profil` : vues de côté). Reste : zones 2 à 10, puis reconstruire `Assets.Animaux`, articuler, mettre à jour Contrats, Animaux, Animations, Registre, Décisions (D-37 mutations, D-38 taille).
- 2026-12-09 : **décision de KHALDI : on garde les modèles de P2** (zones 1 à 20), aucune remodélisation. L'échantillon « ×2 » de la zone 1 est abandonné. Ce qui reste de la tâche : ajouter au jeu les animaux des zones 11 à 20 (modèles de P2, sans les modifier : `Assets.Animaux`, `Config/Index`), puis plus tard les articulations pour T-408 sur les modèles de P2.
