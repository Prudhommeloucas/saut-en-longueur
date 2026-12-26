---
auteur: Loucas
etat: proposee
date: 2026-12-26
---

# Événement du week-end

Proposée pour la mise à jour de la semaine qui suit l'ouverture ([[Lancement]], [[Liste de contrôle]]). Rien n'est codé.

## L'idée

**Chaque week-end, la chance est doublée pour tout le monde, gratuitement.** Les mutations et les grandes tailles sortent deux fois plus souvent.

- **Quand** : du vendredi 18 h au dimanche minuit, heure de Paris. L'événement démarre et s'arrête tout seul, sur tous les serveurs en même temps, sans publier de version chaque semaine.
- **À l'écran** : un badge « WEEK-END CHANCE × 2 » avec le temps restant, comme celui de la chance du serveur, et une annonce à l'arrivée dans le jeu. Les autres jours, rien.
- **Avec les achats** : le bonus se multiplie avec le passe Chance × 2, la chance du serveur et le saut chanceux ([[Monétisation]]). Un achat garde donc toute son utilité pendant l'événement.

Pourquoi la chance plutôt que l'argent × 2 : elle passe déjà par un seul multiplicateur, alors que l'argent touche aussi les gains hors ligne (une absence à cheval sur l'événement serait à découper). L'argent × 2 ferait aussi doublon avec le passe du même nom. Il peut venir plus tard, en alternance.

## Ce que ça apporte au joueur

Une raison de revenir chaque semaine, à heure fixe, et plus de belles captures à montrer. Les nouveaux du week-end voient aussi plus vite une mutation.

## Ce que ça demande

- Code :
  - un réglage `Config/Evenement` (jour et heure de début et de fin en UTC, multiplicateur, interrupteur pour tout couper) ;
  - une fonction qui donne le bonus du moment d'après l'heure du serveur, lue par `Capture.attraper` (le tirage) **et** `Produits.bonus` (les chances affichées). Les deux font le calcul chacun de leur côté aujourd'hui : en oublier un afficherait de fausses chances avant un achat ;
  - des tests du serveur : avant, pendant et après l'événement, et avec chaque achat.
- Map et animaux : rien pour la première version. Plus tard, une décoration au spawn.
- Interface, effets, sons : le badge (à placer à côté de celui de la chance du serveur, sans recouvrir la Boutique sur téléphone), l'annonce, les textes en français et en anglais ([[Traduction]]). Sons déjà présents.

## Les chiffres (calculés le 2026-12-26)

Chances par saut, avec les règles du tirage et les valeurs de `Config/Mutations`, `Tailles` et `Chaussures` :

| Joueur | Avoir une mutation | Galaxie | Titan |
| --- | --- | --- | --- |
| Débutant (1re paire) | 16 % → 33 % | 1 sur 2 000 → 1 sur 1 000 | 1 sur 5 000 → 1 sur 2 500 |
| Fin de jeu (60e paire) | 27 % → 53 % | 1 sur 1 240 → 1 sur 620 | 1 sur 3 100 → 1 sur 1 550 |
| Fin de jeu, passe Chance × 2 | 53 % → 100 % | 1 sur 620 → 1 sur 310 | 1 sur 1 550 → 1 sur 770 |
| Fin de jeu, saut chanceux | 100 % → 100 % | 1 sur 124 → 1 sur 62 | 1 sur 310 → 1 sur 155 |
| Tout cumulé (passe, serveur × 16, saut chanceux) | 100 % → 100 % | 26 % → 52 % | 10 % → 21 % |

- **Valeur moyenne d'un animal** en fin de jeu : + 56 % sans achat. Un saut chanceux vaut 6,5 fois un saut normal pendant l'événement, contre 6,1 d'habitude : l'acheter reste aussi utile.
- **Vitesse du jeu** (modèle de [[Progression]], 8 parties par profil), si l'événement durait **toute** la partie : couloir fini en 5 h 10 au lieu de 5 h 48 pour un joueur appliqué, 7 h 17 au lieu de 8 h 08 pour un occasionnel, soit environ 11 % de moins. Avec × 1,5 : environ 6 %. Un vrai week-end pèse moins, puisqu'il ne couvre qu'une partie du temps de jeu.
- **Limite** : avec le passe et la 60e paire, chaque animal est muté et plus grand pendant l'événement. Les mutations communes perdent alors leur surprise, pas les rares.

Le modèle ne compte pas les achats, et la fréquence des secrets ne change pas (elle ne dépend pas de la chance).

## À décider en équipe

1. **× 2, ou moins ?** Proposition : × 2, confirmée par les chiffres ci-dessus : bien visible pour le joueur, sans casser la progression.
2. **Les horaires.** Vendredi 18 h à Paris, c'est midi à New York : bon pour les deux.
3. **Le premier week-end** : juste après l'ouverture, ou attendre le suivant pour mesurer d'abord la rétention normale ? Proposition : attendre le suivant.

## Décision de l'équipe

En attente.
