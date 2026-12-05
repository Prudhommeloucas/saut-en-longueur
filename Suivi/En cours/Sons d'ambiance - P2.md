---
qui: P2
prenom: Loucas
etat: en cours
debut: 2026-12-05
tache: T-601 à T-609 et T-611 à T-620 (partie sons d'ambiance)
---

# Sons d'ambiance des zones 2 à 20

## Tâche

Partie « sons d'ambiance » de T-601 à T-609 : une ambiance en boucle par biome (`ambiance_<biome>`), entendue quand le joueur est dans la zone, pendant le vol et à l'atterrissage, avec un fondu d'une zone à l'autre.

## Ce que la tâche touche

- Dépôt : `src/client/Controleurs/Ambiance.luau` (nouveau), `src/shared/Config/Ambiance.luau` (nouveau), `src/client/init.client.luau` (une ligne) ; notes `Réalisation/Sons et musique.md`, `Suivi/Registre/Registre des sons.md`, `Réalisation/Contrats.md`, `Réalisation/Architecture du code.md`.
- Studio : rien de construit (les sons sont créés par le code dans `SoundService`, groupe `Ambiance`).

## Notes

L'ambiance de la plaine (zone 1 et spawn) reste à T-406 ; le contrôleur la prendra si elle est renseignée dans `Config/Ambiance`.

## Avancement (2026-12-05)

Contrôleur `Ambiance` et `Config/Ambiance` écrits (Selene et StyLua sans erreur). Une ou deux couches de sons gratuits du Creator Store par biome, inscrites au registre comme candidats. Essayé en partie de test (contrôleur injecté, joueur posé au-dessus de chaque zone) : chaque zone de 2 à 10 joue la bonne ambiance, silence au spawn et en zone 1, aucune erreur de chargement. Reste : l'écoute et l'avis de Loucas, puis le réglage des volumes.
- 2026-12-05 : étendue aux zones 11 à 20 (biomes de fantaisie de D-39), mêmes fichiers.
- 2026-12-05 : zones 11 à 20 ajoutées dans `Config/Ambiance` (deux couches par biome sauf la Lune), essayées en partie de test (contrôleur injecté) : chaque zone joue la sienne, sans erreur de chargement.
- 2026-12-05 : place partagée synchronisée par Rojo (contrôleur `Ambiance` et `Config/Ambiance` en place, 19 biomes). Partie de test : zones 2, 7, 11, 17 et 20 jouent leur ambiance par le vrai contrôleur, sans erreur de script (seuls les assets 203785492 et 81504106 déjà connus). Reste : l'écoute de Loucas.
