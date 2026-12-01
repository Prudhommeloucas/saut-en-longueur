# Saut en longueur (jeu Roblox, projet d'équipe)

Ce dossier est à la fois le dépôt git partagé par l'équipe et un coffre Obsidian. Les notes `.md` sont la mémoire du projet : on les lit avant d'agir et on les tient à jour après. Plusieurs personnes y travaillent en même temps, chacune avec Claude ([[Équipe]]).

Le jeu : le joueur s'entraîne au squat, saute le plus loin possible dans un long couloir découpé en zones, et attrape à l'atterrissage un animal tiré au sort, qu'il garde dans son enclos ([[Projet]]). Ce jeu a remplacé l'ancien (stade et compagnons) le 2026-12-01 ; ce qui a été repris de l'ancien, et où retrouver le reste, est dans [[Ancien jeu]].

**Personne n'a de domaine réservé.** Tout le monde peut écrire du code, construire la map, les écrans, les animaux, les sons. Ce qui évite les conflits, c'est la **réservation des tâches** ([[Travailler à plusieurs]]).

## Début de session (dans cet ordre)

1. **Mettre le dépôt à jour.** `git pull --rebase --autostash`, puis `git status -sb` : `master` ne doit pas être en retard sur `origin/master`. Conflit ou rebase en cours : le régler ou le signaler avant toute autre action.
2. **Identifier le poste.** Lire `CLAUDE.local.md` (non partagé) : numéro du poste et prénom. **S'il n'existe pas, dérouler `Équipe/Première session.md`**, puis reprendre ici.
3. **Voir ce qui est en cours.** Lister `Suivi/En cours/` : chaque fichier est une tâche réservée, avec ce qu'elle touche. Ne pas modifier ces fichiers ni ces objets de Studio.
4. **Trouver la tâche.** Lire [[Projet]], puis la fin du journal du poste (`Suivi/Poste N.md`). Si le poste a une réservation, la reprendre. Sinon, proposer deux ou trois tâches de [[Tâches]] non cochées, non réservées et dont les dépendances sont faites ([[Déroulé du développement]]). L'utilisateur choisit. Ne lire ensuite que les notes liées à la tâche.
5. **Regarder les demandes.** Dans `Suivi/Demandes/`, les notes avec `pour: P<poste>` ou `pour: tous` et `etat: ouverte` : les signaler avant de commencer.

Les skills `debut-session`, `prendre-tache`, `fin-tache`, `demande` et `sync-place` font ces gestes ([[Outils]]).

## Réserver avant de commencer

Avant la première modification d'une tâche : copier [[Modèle de réservation]] dans `Suivi/En cours/T-105.md` (qui, depuis quand, ce que la tâche touche), puis l'envoyer aussitôt (`git commit -m "[P1] T-105 réservée"`, `git pull --rebase --autostash`, `git push`). Si le pull montre que le fichier existe déjà, la tâche vient d'être prise : en choisir une autre.

## Règles du jeu et de la fabrication

- **Références** : on reprend les mécaniques des deux jeux de [[Référence]], la structure de leur map (couloir, cinq enclos côte à côte, murs, zones) et la position et la forme des éléments de leur HUD. Leurs captures sont dans `inspiration/` : on les consulte pour la disposition, on ne les importe jamais dans le jeu. Toutes les illustrations (icônes, images, rendus) sont faites par nous, et on ne reprend ni leurs noms, ni leurs animaux, ni leurs textes ([[Décisions]]).
- **Pas de code tant que la conception n'est pas fixée** (fin de la phase 1), sauf demande de l'utilisateur ([[Décisions]]).
- **Le code Luau vit dans `src/`** et Rojo l'envoie dans Studio. Aucun script n'est créé ou modifié directement dans Studio : Rojo l'écraserait ([[Architecture du code]]). On code et on teste dans sa **copie personnelle** de la place ; on ne synchronise la place partagée que depuis un dépôt à jour et propre (skill `sync-place`).
- Avant d'envoyer du code : Selene et StyLua sans erreur, et le jeu se lance sans erreur dans la sortie.
- La place partagée est en Team Create : une commande du MCP Roblox Studio est visible tout de suite par toute l'équipe. Aucune commande large (vider un service, renommer ou déplacer en masse) sans prévenir les autres.
- Les noms d'objets, les tags et les attributs suivent [[Contrats]]. En ajouter est libre, à condition de les écrire dans la note pendant la même tâche. Renommer ou supprimer un nom déjà utilisé oblige à tout mettre à jour dans la même tâche.
- Tout nombre d'équilibrage vit dans `src/shared/Config/`, jamais dans le code d'un système.
- La map et les animaux sont faits de cubes simples à texture de studs, construits dans Studio par le MCP Roblox Studio ([[Direction artistique]]). Le plan de la map et les maquettes d'écrans se dessinent d'abord avec Claude Design ([[Claude Design]]).
- La priorité de finition va aux **effets visuels des animaux** ([[Effets visuels]]) et surtout aux **sons** ([[Sons et musique]]).
- Ne pas explorer Roblox Studio pour retrouver une information déjà écrite dans une note.

## Liberté de création

Les notes sont un cadre de départ, pas un cahier des charges ([[Liberté de création]]). L'utilisateur veut faire autrement dans sa tâche : le faire, puis mettre la note à jour. Une idée qui change les règles du jeu, l'économie ou la monétisation s'écrit dans `Idées/` (un fichier par idée, [[Modèle d'idée]]) et se décide en équipe.

## Règles des notes

- Répondre en français.
- Une note par sujet, courte, avec des liens `[[...]]` vers les notes voisines.
- Après un changement dans le jeu (système, valeur d'équilibrage, décision), mettre à jour la note concernée en quelques lignes. Toutes les notes sont modifiables par tous, sauf le journal d'un autre poste.
- Un identifiant d'asset (son, image, modèle, animation, produit) s'écrit dans le registre correspondant de `Suivi/Registre/` dès qu'il existe, par celui qui l'a publié.
- Une décision d'équipe s'écrit dans [[Décisions]].
- Besoin de quelqu'un (avis, aide, objet réservé par un autre) : une note dans `Suivi/Demandes/` (skill `demande`).

## Fin de tâche

1. Cocher la tâche dans [[Tâches]] avec la date et le poste, et ajouter une ligne au journal du poste.
2. Mettre à jour les notes et les registres concernés.
3. Supprimer sa réservation dans `Suivi/En cours/`.
4. Partager : `git add -A`, `git commit -m "[P1] T-105 résumé court"`, `git pull --rebase --autostash`, `git push`. Ces commits et ces envois de fin de tâche sont autorisés d'avance par l'équipe.
5. Si du code a changé : synchroniser la place partagée (skill `sync-place`).
