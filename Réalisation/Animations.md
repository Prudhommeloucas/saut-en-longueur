# Animations

Liste des animations et façon de les produire. Voir [[Saut]], [[Entraînement]] et [[Registre des animations]].

## Point important

Une animation ne se joue dans un jeu que si elle appartient au propriétaire du jeu. Toutes les animations sont publiées par le propriétaire de l'expérience ([[Installation]]).

## Joueur (avatar R15 standard)

| Identifiant | Description | Boucle |
| --- | --- | --- |
| `jauge` | Flexion pour canaliser sa force. Générée puis **écartée** (jambes dans le buste) : la charge et la réception du saut sont posées par le code (`PoseCharge`, [[Saut]]) | Oui |
| `elan` | Quelques foulées rapides. **Pas utilisée** : le saut part sans course, la charge se fait debout (`PoseCharge`) | Oui |
| `appel` | Dernière foulée, genou levé, bras lancés vers le haut. Jouée au décollage | Non |
| `vol` | Corps tendu vers l'avant, jambes qui pédalent. Jouée en boucle pendant le vol, 0,35 s après l'appel | Oui |
| `atterrissage` | Réception accroupie, poing levé (retirée du saut : elle faisait un petit saut) | Non |
| `squat` | Flexion complète avec la barre sur les épaules, une répétition par 0,5 s. **Posée par le code** (`PoseSquat`), pas d'animation | Oui |

`elan`, `appel`, `vol` et `atterrissage` existent, publiées sous le groupe pour l'ancien jeu, ainsi que `celebration` ([[Registre des animations]]). **Bilan de T-407 (2026-12-10, P2)** : seules `appel` et `vol` jouent (`Config/Saut`, contrôleur `Saut`) ; la charge, la réception et le squat sont posés par le code ; `elan` (pas de course) et `celebration` (joueur caché pendant la révélation) restent publiées pour plus tard. Les objets `Animation` de `Assets.Animations` portent ces noms ; ceux de l'ancien jeu sont dans `ServerStorage.AncienJeu.Animations`.

## Poses par le code

Les avatars de la place ont des articulations **`AnimationConstraint`**, pas des `Motor6D` : changer un `C0` n'a aucun effet (l'ancienne flexion du saut ne s'est jamais vue). Pour poser un membre par le code, régler le `Transform` de l'`AnimationConstraint` **à chaque `RunService.PreSimulation`** : l'`Animator` le réécrit juste avant, à chaque image. Un réglage fait au `RenderStepped` est effacé. Le moteur commun est `src/client/Posture.luau` (poses clés en degrés, passage en douceur, bassin descendu d'après la longueur des jambes, pieds à plat ; traite aussi les `Motor6D`), utilisé par `PoseCharge` (charge et réception du saut) et `PoseSquat` (squats). Pour des bras qui tiennent une barre sur les épaules, `PoseSquat` calcule les angles pour chaque avatar (les longueurs de bras varient) : il cherche ceux qui posent le point de prise de la main (`RightGripAttachment`) sur l'axe de la barre, en refaisant le calcul des articulations d'après les attaches du rig. Résultat type : coude vers le bas le long du corps, avant-bras replié vers le haut (coude **négatif** ; un coude positif ramène les mains devant le ventre), prise large. Un objet qui suit le corps (la barre) se place après la physique (`PostSimulation`) : placé avant, il flotte d'une image en retard. Le `Transform` de `Root` bascule tout le corps autour du bassin : X négatif le penche en avant. Attention en test par `execute_luau` : `require` garde la première version d'un module jusqu'à la fin du Play ; cloner le `ModuleScript` avant de le requérir pour tester la version à jour. Ce qui est posé ainsi n'est vu que du client qui le fait : pour que tous le voient, chaque client le pose chez lui.

Création : éditeur d'animation de Studio, ou outil de génération d'animation du MCP Roblox Studio à partir de ces descriptions, puis retouche à la main. L'outil du MCP doit être lancé **dans la place partagée** pour publier sous le groupe. Un objet `Animation` portant l'identifiant est rangé dans `ReplicatedStorage.Assets.Animations` ([[Contrats]]).

## Animaux

Les animaux en cubes n'ont pas de squelette. Leurs mouvements sont faits par le code à partir du modèle : petits bonds en se promenant dans l'enclos, rotation sur place, saut de joie à la capture, chute du ciel à l'arrivée dans l'enclos ([[Effets visuels]]). L'ancien contrôleur `DecorAnime` (rotation, flottement, balancement, pulsation par un tag) peut servir de base ([[Architecture du code]]).

**Promenade dans l'enclos : faite** (T-408, 2026-12-09, P1, contrôleur client `PromenadeAnimaux`, réglages dans `Config/Promenade`). Chaque animal enchaîne : pause (1,5 à 5 s, respiration, parfois un coup d'œil de côté et un cri), trajet de 4 à 14 studs en petits bonds vers un point libre du sol (penché en avant, dandinement à chaque bond, il se tourne d'abord vers sa cible), et parfois (8 %) deux bonds de joie sur place avec un tour complet. Un gros animal marche plus lentement, à bonds plus lourds (racine de l'échelle). Les animaux ne se marchent pas dessus et restent à leur rayon + 2 studs du bord du `Sol`. Tailles Géant et plus : poussière et onde à chaque retombée. Côté client seulement : le serveur garde la place sauvegardée, chaque joueur voit sa propre promenade. Rien ne bouge au-delà de 160 studs de la caméra, une image sur deux au-delà de 70. Quand le serveur refait la liste de l'enclos (pose, retrait, vente), un animal reposé à la même place reprend où il se promenait (15 s de mémoire). **Arrivée dans l'enclos : faite** (T-408, 2026-12-10, P2) : l'animal qu'on vient de poser (attribut `Arrivee` posé par le serveur `Enclos`) tombe du ciel chez chaque joueur qui le voit (état `chute` de `PromenadeAnimaux`, réglages `CHUTE_*`) : il accélère, tourne d'un demi-tour, son ombre au sol grandit, il s'écrase dans la poussière en criant, puis fait son **saut de joie** (deux bonds, un tour). Ce saut de joie à l'arrivée tient lieu de « joie à la capture » ; la révélation de la capture (T-404, KHALDI) a déjà son bond.
