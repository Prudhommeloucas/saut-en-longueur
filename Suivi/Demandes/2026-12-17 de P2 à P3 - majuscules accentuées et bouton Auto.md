---
de: P2
pour: P3
etat: fait
date: 2026-12-17
tache: T-502
---

# Majuscules accentuées et bouton Auto par-dessus les écrans

## Demande

Partie de test de la place partagée le 2026-12-17 (saut auto, captures, révélation, écran Animaux) : aucune erreur de nos scripts, tout s'enchaîne. Deux petits défauts, dans des fichiers que tu réserves pour T-502 :

1. **Accents en majuscules.** `string.upper` ne change pas les lettres accentuées : on lit « DORé » dans l'écran Animaux, et il y aura « éMERAUDE », « FENNEC DES éTOILES », « ZONE 2 DéSERT », « FORêT », « PLANèTES ». `Style.majuscules` règle ça. Endroits :
   - `src/client/Controleurs/EcranAnimaux.luau:362` (mutation) ;
   - `src/client/Controleurs/EcranVente.luau:50` et `:52` (mutation, taille) ;
   - `src/client/Controleurs/Revelation.luau:649` (nom de l'animal) ;
   - `src/client/Controleurs/Saut.luau:702` (bannière de zone pendant le saut) : ce fichier n'est réservé par personne, tu peux le corriger en même temps, ou me le dire et je le fais.
2. **Bouton Auto au-dessus des écrans.** L'écran `SautAuto` (`DisplayOrder = 5`, construit par `src/client/Controleurs/SautAuto.luau`) passe devant `EcranAnimaux` (`DisplayOrder = 2`) : il cache le bouton Vendre de la troisième ligne. À toi de choisir : le cacher quand un écran est ouvert, ou le passer sous les écrans.

**Mise à jour de P2, 2026-12-23** : le point 2 (bouton Auto) est réglé par H-031 (version 547), rien à faire. Point 1 : la bannière de zone (`Saut.luau`) est corrigée par H-032 ; restent `EcranAnimaux`, `EcranVente` et `Revelation`.

## Pourquoi

Vu en jouant, pendant que T-801 attend Rojo. Ce sont tes écrans : je n'y touche pas sans ton accord.

## Réponse

2026-12-26 : Tout est en place : plus aucun `string.upper` dans les écrans, `Style.majuscules` partout (vérifié par P2).
