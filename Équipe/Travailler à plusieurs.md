# Travailler à plusieurs

Comment trois personnes travaillent en même temps sans se marcher dessus, alors que chacun peut toucher à tout : code, map, écrans, modèles, sons, images. Voir [[Équipe]] et [[Contrats]].

## Deux espaces partagés

| Espace | Ce qu'il contient | Comment il se partage |
| --- | --- | --- |
| Le dépôt git (ce dossier) | Notes, code, sources des modèles, des sons et des images | GitHub : on récupère au début, on envoie à la fin de chaque tâche |
| La place Roblox | Map, interfaces, sons posés, scripts envoyés par Rojo | Team Create : tout changement est visible par les trois en direct |

La place n'est pas dans git : elle vit chez Roblox, qui garde l'historique de ses versions.

## La règle qui évite presque tous les problèmes

**On réserve une tâche avant de la commencer, et on ne touche pas à ce qu'un autre a réservé.**

Il n'y a pas de domaine par personne : la réservation remplace le partage par métier. Elle dit qui fait quoi en ce moment et sur quels fichiers et objets.

### Où voir quoi

| Question | Où |
| --- | --- |
| Qui fait quoi, là, maintenant ? | `Suivi/En cours/` : un fichier par tâche réservée |
| Que reste-t-il, et à qui est-ce assigné ? | [[Tâches]], lignes non cochées |
| Qu'est-ce qui a été fait, quand, par qui ? | [[Tâches]], lignes cochées ; le détail dans les journaux |
| Tout d'un coup | « qui fait quoi ? » à Claude (skill `suivi-equipe`), ou [[Tableau de bord]] dans Obsidian |

### Le parcours d'une tâche

1. **À faire** : une ligne non cochée de [[Tâches]]. `T-…` vient du [[Déroulé du développement]] ; `H-…` est un travail hors plan (correctif, retouche, demande), créé par « ajoute une tâche pour… ».
2. **Assignée** (facultatif) : « donne T-802 à Mathieu ». La ligne porte `(assignée : P3 par P1, date)`, et Mathieu le voit au début de sa prochaine session. N'importe qui assigne à n'importe qui ; une assignation se refuse.
3. **En cours** : « je prends T-802 ». Claude vérifie que personne ne la fait, écrit `Suivi/En cours/T-802.md` ([[Modèle de réservation]]) avec les fichiers et objets touchés, et l'envoie. Si deux personnes prennent la même tâche au même instant, la seconde est prévenue et rien n'est réservé pour elle.
4. **En pause** : changer `etat` dans la réservation (`en pause`, `en attente`) et dire pourquoi. Elle reste protégée.
5. **Terminée** : « on clôt T-802 ». Ligne cochée avec date et poste, réservation supprimée.

Une réservation `en cours` par personne, sauf petite tâche liée. Si la liste de ce qu'on touche change, mettre le fichier à jour et l'envoyer.

### Les avertissements

Ils viennent de `outils/equipe/` (script et hooks de Claude Code, branchés dans `.claude/settings.json`) et se fondent sur la dernière version de GitHub, vérifiée au plus toutes les cinq minutes.

| Quand | Ce qui se passe |
| --- | --- |
| On cite le numéro d'une tâche prise, assignée à un autre ou déjà faite | Un message s'affiche : qui, dans quel état, dernière activité |
| On demande, avec d'autres mots, un travail qui ressemble à celui d'un autre | Claude compare avec le tableau et prévient |
| On prend une tâche prise ou assignée, ou qui touche les mêmes fichiers | Refus ; `-Force` seulement après s'être mis d'accord |
| Claude va modifier un fichier réservé par un autre | Claude Code demande confirmation |
| Claude va lancer du code Studio qui cite un objet réservé par un autre | Claude est prévenu, et demande avant de modifier |
| Un autre prend ou libère une tâche pendant la session | Annoncé au message suivant |

On s'est mis d'accord pour toucher au même fichier : l'ajouter aussi à sa propre réservation, la question ne revient plus.

Ce qui n'est pas couvert : les modifications faites à la main dans Studio ou dans un éditeur, et un travail réservé mais jamais envoyé. `equipe.ps1 verifier`, lancé à la fin de chaque tâche, rattrape les fichiers.

### Pour que les avertissements soient justes

Dans « Ce que la tâche touche », chaque fichier ou objet est entre accents graves : c'est ce que lisent les hooks. `src/client/Controleurs/` réserve tout le dossier ; `src/client/Controleurs/` (`Vente`, `Index`) n'en réserve que deux fichiers.

### Besoin de ce qu'un autre a réservé

- S'entendre avec son auteur (demande, message), ou attendre la fin de sa tâche.
- « SANS NOUVELLE » dans le tableau : rien d'envoyé depuis une semaine. La tâche peut être reprise après avoir prévenu son auteur (`prendre … -Force` : ses notes sont gardées).

## Git, en pratique

- Une seule branche, `master`. Les tâches réservées découpent assez le travail, et c'est plus simple pour tout le monde.
- **Début de session** : `git pull --rebase --autostash` (un hook le fait).
- **Fin de chaque tâche** : valider et envoyer tout de suite. Des envois petits et fréquents rendent les conflits rares.
- Messages de commit : `[P2] T-105 tribunes modulaires`, `[P2] T-105 réservée`.
- Si un conflit apparaît malgré tout, Claude l'explique et le règle, avec l'équipier concerné s'il touche à son travail ; on ne force jamais un envoi.
- Les fichiers binaires (`.blend`, `.fbx`, images, sons) ne se fusionnent pas : un fichier par modèle, et on ne modifie pas celui d'un autre sans le prévenir. Rester sous 20 Mo par fichier ; au-delà, Google Drive.
- Les réglages personnels d'Obsidian, `CLAUDE.local.md` et les copies personnelles de la place sont exclus de git.

## Le code à trois

Tout le monde code. Les règles techniques sont dans [[Architecture du code]] ; voici celles qui évitent les accidents.

### Copie personnelle pour coder et tester

Rojo remplace les scripts de la place par ceux du dossier `src/` de la machine. Si deux personnes branchaient Rojo en même temps sur la place partagée, chacune effacerait le code non envoyé de l'autre. Donc :

1. Dans Studio, ouvrir la place partagée, puis **Fichier > Télécharger une copie** : `copies/copie-pN.rbxl` dans le dossier du projet (exclu de git), et l'ouvrir par **Fichier > Ouvrir depuis un fichier**. Refaire la copie quand la map ou les écrans ont beaucoup changé.
2. Coder dans `src/`, lancer `rojo serve`, connecter Rojo **dans la copie**, tester par le MCP Roblox Studio.
3. Selene et StyLua sans erreur, le jeu se lance sans erreur : envoyer sur GitHub.

### Synchroniser la place partagée

Juste après avoir envoyé du code :

1. `git pull --rebase --autostash`, puis `git status -sb` : aucun changement local, pas de retard sur `origin/master`.
2. `rojo serve`, connecter Rojo dans la place partagée, attendre la fin de la synchronisation, déconnecter aussitôt.

Comme on ne synchronise que depuis la dernière version de GitHub, la place partagée contient toujours exactement le code de `master`. Personne ne modifie un script dans Studio : la synchronisation suivante l'écraserait.

### Fichiers communs à tous les systèmes

`Remotes.luau`, `init.server.luau`, `init.client.luau`, `Config/Textes`, [[Contrats]] et les notes de `Suivi/` sont touchés par presque toutes les tâches. Ils ne se réservent pas, même cités dans une réservation (liste `$Communs` de `outils/equipe/equipe.ps1`) : on y fait des ajouts courts, sur des lignes à soi, et on les envoie vite. Git fusionne seul des ajouts sur des lignes différentes.

## Team Create, en pratique

- Les trois ouvrent la même place et peuvent toucher à tout l'explorateur, sauf ce qu'une réservation en cours a annoncé.
- Les actions de Claude par le MCP sont immédiates et visibles par tous. Avant une action large (déplacer un dossier, renommer en série, vider un service), prévenir les autres.
- Chacun peut lancer un test de jeu de son côté sans gêner les autres.
- Avant un changement risqué (réorganisation de la map, gros import), l'essayer d'abord dans la place « Test » ([[Lancement]]) ou dans sa copie personnelle.
- En cas d'erreur, l'historique des versions de la place permet de revenir en arrière. Prévenir l'équipe avant de le faire : le retour annule aussi le travail des autres depuis cette version.

## Demandes

Quand on a besoin de quelqu'un (un avis, de l'aide, un objet qu'il a réservé, un bug repéré dans son travail) :

1. Créer une note dans `Suivi/Demandes/`, nommée `AAAA-MM-JJ de P2 à P1 - sujet.md` (ou `à tous`), sur le [[Modèle de demande]].
2. Envoyer sur GitHub.
3. Le destinataire la voit à sa prochaine session (Claude lit les demandes ouvertes qui le concernent), la traite, écrit la réponse dans la note et passe son état à `fait`.

Un fichier par demande : deux personnes n'écrivent donc jamais dans le même fichier. Pour un manque qu'on peut combler soi-même (un tag, un nom d'écran, un son), pas besoin de demande : on le fait, dans sa tâche.

## Avancer sans s'attendre

- Une tâche qui crée un nom, un tag ou un identifiant l'écrit dans [[Contrats]] tout de suite, pour que les autres puissent s'en servir.
- Les tâches de construction (map, écrans, modèles) suivent ces noms ; les tâches de code utilisent des objets provisoires de même nom, puis une tâche de branchement réunit le tout.
- L'ordre des tâches et leurs dépendances sont dans [[Déroulé du développement]]. Une tâche bloquée se signale dans sa réservation (`bloquée par T-…`) et on passe à une autre.

## Économiser le quota de Claude

- Une session, une tâche. Fermer la session une fois la tâche envoyée.
- Laisser Claude lire [[Projet]], son journal, les réservations et les notes de la tâche, pas tout le coffre.
- Écrire dans les notes ce qui a été appris : la session suivante n'aura pas à le redécouvrir.
