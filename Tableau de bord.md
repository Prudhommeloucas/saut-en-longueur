# Tableau de bord

Vue d'ensemble de l'avancement : tâches réservées, demandes ouvertes, idées, liste des tâches. Le plan est dans [[Déroulé du développement]], les choix dans [[Décisions]].

## En un coup d'œil

Dans Claude : « qui fait quoi ? ». Les listes ci-dessous sont celles du coffre, à jour du dernier `git pull`.

## En cours (réservées, en pause comprises)

```query
path:"Suivi/En cours" "etat:"
```

## Assignées

```query
path:"Suivi/Tâches" "assignée : P"
```

## Demandes ouvertes

```query
path:"Suivi/Demandes" "etat: ouverte"
```

## Idées à discuter

```query
path:"Idées" "etat: proposee"
```

## Idées pour plus tard

```query
path:"Idées" "etat: plus tard"
```

## Toutes les tâches

![[Tâches]]

## Journaux

[[Poste 1]] · [[Poste 2]] · [[Poste 3]]
