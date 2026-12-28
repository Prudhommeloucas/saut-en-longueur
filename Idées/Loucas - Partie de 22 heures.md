---
auteur: Loucas
etat: proposee
date: 2026-12-28
---

# Partie de 22 heures

Demandée par Loucas (P2), à la place du rebirth ([[Loucas - Rebirth et talents]]). Voir [[Progression]].

## L'idée

Le couloir se finit en 22 h de jeu pour un joueur appliqué, au lieu de 5 h 40. Le début ne ralentit pas : il est même un peu plus rapide. Tout l'allongement est placé après la zone 7.

## Ce que ça apporte au joueur

Une progression longue sans remise à zéro : personne ne perd ses animaux ni son niveau, et les vingt zones restent un but pendant des semaines.

## Les chiffres

Mesurés avec le modèle `outils/equilibrage/progression.luau` (6 parties simulées par type de joueur), pas en vrai jeu. Quêtes, cadeau du jour et bonus entre amis sont comptés comme + 25 % de revenus.

| Arrivée | Aujourd'hui, appliqué | Proposé, appliqué | Proposé, occasionnel | Proposé, AFK |
| --- | --- | --- | --- | --- |
| Zone 2 | 4 min 27 | 4 min 05 | 4 min 40 | 5 min 02 |
| Zone 4 | 12 min 17 | 10 min 10 | 11 min 57 | 16 min 12 |
| Zone 7 | 25 min 27 | 21 min 30 | 26 min 37 | 36 min 05 |
| Zone 9 | 40 min 30 | 40 min 12 | 50 min 32 | 1 h 11 |
| Zone 10 | 51 min 22 | 58 min 42 | 1 h 16 | 1 h 44 |
| Zone 11 | 1 h 04 | 1 h 33 | 2 h 02 | 3 h 01 |
| Zone 14 | 2 h 01 | 5 h 41 | 7 h 53 | 12 h 28 |
| Zone 18 | 3 h 57 | 14 h 31 | 20 h 36 | 32 h 38 |
| Fin (20-3) | 5 h 46 | **22 h 05** | 31 h 59 | 53 h 22 |

Sans aucun bonus : 23 h 42. Avec + 45 % de revenus : 21 h 10.

**Attente la plus longue entre deux achats** (appliqué) :

| Moment | Aujourd'hui | Proposé |
| --- | --- | --- |
| 25 premières minutes | 1 min 15 | 1 min 20 |
| Première heure | 2 min 30 | 3 min 50 |
| 2e heure | 5 min | 8 min |
| 5e heure | 7 min | 16 min |
| Fin | 9 min | 30 à 40 min |

**Point faible** : après 5 h, il se passe 20 à 40 min entre deux achats. Le joueur gagne toujours des niveaux et bat son record, mais il lui faut d'autres buts. C'est le rôle des quêtes ([[Loucas - Quêtes et récompenses]]) : ne pas allonger la partie sans elles.

## Réglage proposé

- Prix des cages et des chaussures : × 2,85 par niveau au lieu de × 2,95 (début plus rapide).
- Sueur demandée par niveau de squat : inchangée jusqu'au niveau 2 001 (zone 6), puis multipliée peu à peu, jusqu'à × 90 au niveau 4 161 (zone 12) et au-delà : `sueur × 90 ^ clamp((n − 2001) / 2160, 0, 1)`.
- Augmenter seulement les prix ne suffit pas : à × 16 en fin de partie, le modèle donne 10 h 24.

## Ce que ça demande

- Code : `Config/Squat` (sueur, prix des cages), `Config/Chaussures` (60 prix), modèle et tests de progression. Les profils existants gardent leur niveau.
- Map et animaux : rien.
- À essayer ensuite avec le joueur automatique : le vrai jeu allait 40 % moins vite que le modèle avant D-58.

## Décision de l'équipe

À décider (change l'économie).
