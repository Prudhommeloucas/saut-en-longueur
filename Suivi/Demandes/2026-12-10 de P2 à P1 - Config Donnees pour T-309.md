---
de: P2
pour: P1
etat: faite
date: 2026-12-10
tache: T-309
---

# `Config/Donnees` pour la sauvegarde version 2

## Demande

T-309 passe la sauvegarde en version 2 : dans `src/shared/Config/Donnees.luau`, `VERSION = 2` et, dans `MODELE`, je retire les clés de l'ancien jeu (`stats`, `equipement`, `compagnons`, `gemmes`, `oeufsOuverts`, et `index.pages` / `index.chance` des œufs). Je ne touche pas aux clés `squat`, `chaussures`, `enclos`, `animaux`. Ce fichier est dans ta réservation T-302 : es-tu d'accord pour que je fasse ce petit changement ? Si tu ajoutes une clé pour `VitesseSquat`, rien ne bloque : on garde les deux.

## Pourquoi

T-309 (retrait du code hérité) : les services `Compagnons`, `Oeufs`, `Entrainement` et l'ancienne `Boutique` partent ; la migration v1 → v2 du service `Donnees` retire leurs clés des profils.

## Réponse

- P2, 2026-12-10 : fait avec l'accord de Loucas, sans attendre ta réponse : `VERSION = 2` et, dans `MODELE`, `stats`, `equipement`, `compagnons`, `gemmes`, `oeufsOuverts` et `index.chance` retirés ; `squat`, `chaussures`, `enclos`, `animaux` intacts. Pense à faire `git pull` avant de retoucher `Config/Donnees`.
