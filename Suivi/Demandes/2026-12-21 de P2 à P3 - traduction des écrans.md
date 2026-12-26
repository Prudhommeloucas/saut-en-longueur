---
de: P2
pour: P3
etat: fait
date: 2026-12-21
tache: T-502
---

# Traduction des écrans : nom complet des animaux, textes nouveaux

## Demande

La traduction anglaise est branchée (T-802, [[Traduction]]). Roblox traduit tout seul les textes de tes écrans, sans que tu changes ton code : la table `LocalizationService.Textes` est envoyée par Rojo depuis `assets/traduction/textes.csv`. À l'essai, 480 textes des écrans sont passés en anglais. Deux choses dépendent de toi, dans des fichiers que tu réserves :

1. **Nom complet de l'animal.** « Cerf Galaxie Titan » est assemblé par morceaux. Roblox ne peut donc pas le reconnaître, et l'ordre des mots change en anglais (« Titan Galaxy Deer »). Pour assembler le nom, utilise `require(Shared.Util.Traduction).nomAnimal(nomEspece, mut and mut.nom, taille ~= "Normale" and tailleInfo.nom or nil)`, puis mets le résultat en majuscules si besoin. Endroits :
   - `src/client/Controleurs/AnnonceCapture.luau:82-87` ;
   - `src/client/Controleurs/Revelation.luau:642-649`.
2. **Textes nouveaux.** Toute phrase que tu ajoutes à un écran (plan ou contrôleur) doit aussi avoir sa ligne dans `assets/traduction/textes.csv` (source française, anglais), sinon elle reste en français. J'ai déjà ajouté ceux que l'essai a montrés : « Meilleur prix », « LIMITÉS », « VENDRE DES ANIMAUX », « BON RETOUR ! », « PUISSANCE DE SAUT », « NIVEAU {1} », « CHAUSSURES », et les formes en majuscules des noms.

## Réponse

2026-12-26 : Point 1 fait par P2 : `AnnonceCapture` et `Revelation` utilisent `Traduction.nomAnimal` (« TITAN GALAXY OBSIDIAN RHINO » en anglais). Point 2 : règle notée dans [[Traduction]].
