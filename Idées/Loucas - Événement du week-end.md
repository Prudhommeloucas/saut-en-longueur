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

## À décider en équipe

1. **× 2, ou moins ?** Proposition : × 2. À calculer avant de coder : un saut chanceux passerait de × 10 à × 20, et les plus rares deviendraient fréquents pour ceux qui cumulent tout.
2. **Les horaires.** Vendredi 18 h à Paris, c'est midi à New York : bon pour les deux.
3. **Le premier week-end** : juste après l'ouverture, ou attendre le suivant pour mesurer d'abord la rétention normale ? Proposition : attendre le suivant.

## Décision de l'équipe

En attente.
