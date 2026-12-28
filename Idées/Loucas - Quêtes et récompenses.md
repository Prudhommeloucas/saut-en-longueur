---
auteur: Loucas
etat: proposee
date: 2026-12-01
---

# Quêtes et récompenses

Idée venue de l'ancien jeu, conçue par l'équipe et en partie réalisée par Loucas (P2). Voir [[Ancien jeu]].

## L'idée

Trois quêtes du jour et cinq de la semaine (« attrape 10 animaux », « fais 200 squats », « attrape un animal Doré »), défis de carrière à paliers, récompense de connexion quotidienne, cadeaux de temps de jeu, roue du jour, codes promotionnels, boosts temporaires.

## Ce que ça apporte au joueur

Un objectif précis à chaque session et une raison de revenir chaque jour.

## Ce que ça demande

- Code : services `Recompenses`, `TableauQuetes`, `Cadeau` déjà écrits (dans `src/`, marqués « à retirer » au tri T-300 : les garder de côté).
- Map et animaux : un tableau des quêtes et un cadeau au spawn, en cubes.
- Interface, effets, sons : écrans des quêtes, du jour et de la roue ; icônes `quetes`, `calendrier`, `roue`, `cadeau`, `code` déjà dessinées.

Détail complet de l'ancienne conception : `git show "ancien-jeu:Conception/Quêtes et récompenses.md"`.

## Proposition du 2026-12-28 (à décider)

Loucas veut avancer les quêtes et le cadeau du jour, sans la roue, les codes ni les boosts. Les récompenses se comptent en **minutes de revenus de l'enclos**, pour valoir quelque chose à tout niveau (avec un minimum en dollars au début).

**Trois quêtes par jour**, tirées parmi huit, remises à zéro à minuit UTC, ouvertes dès la zone 2 :

| Quête | Objectif |
| --- | --- |
| Sauter | 15 sauts |
| Attraper | 12 animaux |
| Attraper rare | 2 animaux Rares ou mieux |
| Attraper muté | 1 animal avec une mutation |
| S'entraîner | 200 répétitions de squat |
| Viser juste | 5 jauges « Parfait » |
| Traverser | 20 anneaux de vent |
| Avancer | battre son record |

Chaque quête donne 2 min de revenus ; les trois finies, 4 min de plus : 10 min par jour. Une quête peut être changée une fois par jour.

**Cadeau du jour** : un cadeau à ouvrir au spawn, 2, 3, 4, 5, 6, 8 puis 12 min de revenus au septième jour, et on recommence. Un jour manqué ne remet rien à zéro : on reprend où on en était.

À une heure de jeu par jour, le total fait environ + 25 % de revenus, amis compris : c'est compté dans [[Loucas - Partie de 22 heures]]. Rien n'est vendu et rien n'est tiré au hasard contre des Robux.

## Décision de l'équipe

À décider : avancer cette partie avant la sortie (2026-12-28). Avant :

`plus tard`, 2026-12-01 : gardée à la fusion avec le nouveau jeu, à reprendre après la sortie (phase 9) sans changer le cœur du jeu.
