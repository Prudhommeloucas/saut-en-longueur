# Animations

Liste des animations et façon de les produire. Voir [[Saut]], [[Entraînement]] et [[Registre des animations]].

## Point important

Une animation ne se joue dans un jeu que si elle appartient au propriétaire du jeu. Toutes les animations sont publiées par le propriétaire de l'expérience ([[Installation]]).

## Joueur (avatar R15 standard)

| Identifiant | Description | Boucle |
| --- | --- | --- |
| `jauge` | Flexion pour canaliser sa force. Générée puis **écartée** (jambes dans le buste) : la charge et la réception du saut sont posées par le code (`PoseCharge`, [[Saut]]) | Oui |
| `elan` | Quelques foulées rapides | Oui |
| `appel` | Dernière foulée, genou levé, bras lancés vers le haut | Non |
| `vol` | Corps tendu vers l'avant, jambes qui pédalent | Oui |
| `atterrissage` | Réception accroupie, poing levé (retirée du saut : elle faisait un petit saut) | Non |
| `squat` | Flexion complète avec la barre sur les épaules, une répétition par 0,5 s. **Posée par le code** (`PoseSquat`), pas d'animation | Oui |

`elan`, `appel`, `vol` et `atterrissage` existent déjà, publiées sous le groupe pour l'ancien jeu, ainsi que `celebration` pour la révélation ([[Registre des animations]]). `squat` est posé par le code (2026-12-04) ; la charge du saut n'a plus besoin de `jauge`.

## Poses par le code

Les avatars de la place ont des articulations **`AnimationConstraint`**, pas des `Motor6D` : changer un `C0` n'a aucun effet (l'ancienne flexion du saut ne s'est jamais vue). Pour poser un membre par le code, régler le `Transform` de l'`AnimationConstraint` **à chaque `RunService.PreSimulation`** : l'`Animator` le réécrit juste avant, à chaque image. Un réglage fait au `RenderStepped` est effacé. Le moteur commun est `src/client/Posture.luau` (poses clés en degrés, passage en douceur, bassin descendu d'après la longueur des jambes, pieds à plat ; traite aussi les `Motor6D`), utilisé par `PoseCharge` (charge et réception du saut) et `PoseSquat` (squats). Pour des bras qui tiennent une barre sur les épaules, `PoseSquat` calcule les angles pour chaque avatar (les longueurs de bras varient) : il cherche ceux qui posent le point de prise de la main (`RightGripAttachment`) sur l'axe de la barre, en refaisant le calcul des articulations d'après les attaches du rig. Résultat type : coude vers le bas le long du corps, avant-bras replié vers le haut (coude **négatif** ; un coude positif ramène les mains devant le ventre), prise large. Un objet qui suit le corps (la barre) se place après la physique (`PostSimulation`) : placé avant, il flotte d'une image en retard. Le `Transform` de `Root` bascule tout le corps autour du bassin : X négatif le penche en avant. Attention en test par `execute_luau` : `require` garde la première version d'un module jusqu'à la fin du Play ; cloner le `ModuleScript` avant de le requérir pour tester la version à jour. Ce qui est posé ainsi n'est vu que du client qui le fait : pour que tous le voient, chaque client le pose chez lui.

Création : éditeur d'animation de Studio, ou outil de génération d'animation du MCP Roblox Studio à partir de ces descriptions, puis retouche à la main. L'outil du MCP doit être lancé **dans la place partagée** pour publier sous le groupe. Un objet `Animation` portant l'identifiant est rangé dans `ReplicatedStorage.Assets.Animations` ([[Contrats]]).

## Animaux

Les animaux en cubes n'ont pas de squelette. Leurs mouvements sont faits par le code à partir du modèle : petits bonds en se promenant dans l'enclos, rotation sur place, saut de joie à la capture, chute du ciel à l'arrivée dans l'enclos ([[Effets visuels]]). L'ancien contrôleur `DecorAnime` (rotation, flottement, balancement, pulsation par un tag) peut servir de base ([[Architecture du code]]).
