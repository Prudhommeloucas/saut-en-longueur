# Registre des animations

Une animation par ligne, dès qu'elle est publiée sous le groupe OGC Studio, propriétaire de l'expérience. Voir [[Animations]].

| Identifiant | Asset | Boucle | Origine | État |
| --- | --- | --- | --- | --- |
| `elan` | 117642128973469 | Oui | Ancienne `course_elan` (0,97 s) | publiée |
| `appel` | 119848317194561 | Non | Ancienne `appel` (0,97 s) | publiée |
| `vol` | 88329723889520 | Oui | Ancienne `vol` (0,97 s) | publiée |
| `atterrissage` | 109700021669266 | Non | Ancienne `reception_reussie` (1,97 s) | publiée, retirée du saut le 2026-12-04 (elle faisait un petit saut) |
| `celebration` | 76391129202083 | Non | Ancienne `celebration_record` (1,97 s) | publiée, pour la révélation |
| `jauge` | 130972536325693 | Oui | Générée par le MCP dans la place partagée (« le joueur fait une flexion de jambe pour canaliser sa force », 6 s, flexion tenue), 2026-12-04, P1 | écartée (jambes dans le buste), remplacée par la pose `PoseCharge` ; objet `Assets.Animations.jauge` resté dans la place |
| `squat` | pas d'asset : posé par le code (`PoseSquat`, moteur `Posture`), 2026-12-04, P1 | Oui | | en jeu |

États : `à faire`, `en cours`, `publiée`, `validée`.

- Les cinq animations publiées viennent de l'ancien jeu ([[Ancien jeu]]). Les objets `Animation` de `ReplicatedStorage.Assets.Animations` portent encore les anciens noms : à renommer à T-407 avec [[Contrats]].
- `appel`, `atterrissage` et `celebration` ont été publiées en boucle : régler `Looped = false` au chargement.
- Elles ont été générées par l'outil `generate_animation` du MCP Roblox Studio **lancé dans la place partagée** : il publie alors sous le groupe. Lancé dans une copie personnelle, il publie sous le compte de l'équipier, et l'animation ne se joue pas dans le jeu.
- Restent dans l'étiquette `ancien-jeu` : `vol_propulseur` (85973977561160), `reception_ratee` (81028353359857) et les quatre animations de la mascotte.
