# Premières minutes

Ce que voit un joueur neuf, du spawn au troisième achat, et comment on le guide. Plan et code de T-801 (P2, 2026-12-15), voir « En jeu ». Voir [[Boucles de gameplay]], [[Progression]] (rythme des 25 premières minutes), [[Saut]], [[Entraînement]], [[Enclos]] et [[HUD]].

## Principes

- **Le plaisir d'abord** : le premier geste est un saut, pas un menu. Aucun écran d'explication, aucune lecture obligatoire.
- **Une seule consigne à la fois**, en une ligne, avec une **flèche** vers le bon endroit. On ne bloque jamais le joueur : s'il fait autre chose, la consigne attend, et s'il fait l'étape avant qu'on la lui montre, on la saute.
- **Chaque étape se termine par une récompense visible** : un animal, des pièces qui tombent, un niveau, une paire.
- Tout est **local au joueur** (les autres ne voient ni flèche ni bulle) et **s'arrête pour de bon** à la fin, ou pour un joueur qui a déjà un profil avancé.

## Les étapes

| # | Quand elle s'ouvre | Consigne (bulle en haut au centre) | La flèche montre | Finie quand | Récompense |
| --- | --- | --- | --- | --- | --- |
| 1 | Arrivée au spawn, profil neuf | « Cours vers l'aire de saut ! » | l'aire de saut (`AireSaut`) | le joueur entre sur l'aire | — |
| 2 | Mode saut | (jauge déjà expliquée par « Clique pour sauter ! ») ; au décollage, « Vise les anneaux ! » existe déjà | — | atterrissage | premier animal : un commun de la sous-zone 1 (`Animaux.DEBUT[1]`) |
| 3 | Retour au spawn, un animal dans le sac à dos | « Pose ton animal dans ton enclos ! » | la case 1 de la barre du sac à dos, puis le bouton « POSER » de l'écran Animaux | un animal est dans l'enclos | il rapporte tout de suite : « +1 $/s » vert au-dessus de lui, pièces qui montent vers l'argent du HUD |
| 4 | Juste après | « Ressaute pour attraper d'autres animaux ! » | l'aire de saut | deuxième saut fini | deuxième animal (`DEBUT[2]`, un peu plus rare) ; le joueur le pose lui-même, sans flèche cette fois |
| 5 | Le joueur a de quoi acheter la cage 5 kg (6 $) | « Entraîne-toi pour sauter plus loin ! » | sa machine de squat (`PosteSquat` de son enclos) | il monte sur la machine | niveau 2 au bout de quelques secondes : « +1 puissance » doré |
| 6 | Sur la machine, première pastille | « Touche le cercle : squats ×2 ! » (une fois) | — (la pastille se voit) | une pastille touchée, ou ratée | « VITESSE x2 ! » (existe déjà) |
| 7 | Toujours sur la machine, 6 $ en poche | « Améliore ta cage : 2× plus de sueur ! » | le panneau au-dessus de la cage | cage 5 kg achetée | effet d'achat de la cage |
| 8 | 14 $ en poche (après la cage) | « De meilleures chaussures = des animaux plus rares ! » | le stand de chaussures de son enclos (`StandChaussures`) | Baskets achetées | effet d'achat, la paire apparaît aux pieds |
| 9 | Enclos plein, ou 10 $ et l'enclos niveau 1 | « Agrandis ton enclos pour garder plus d'animaux ! » | le panneau de l'enclos | enclos Bois II acheté | fin du guide : « Bravo ! Saute toujours plus loin ! » et confettis |

Ensuite, plus de flèche : la boucle est comprise. Le rythme de [[Progression]] (un achat au moins toutes les 1 min 15 pendant 25 minutes) prend le relais.

Après le guide, trois **rappels** d'une ligne seulement, une fois chacun, sans flèche :

- premier animal muté (`DEBUT[3]`, doré) : « Un animal DORÉ ! Il rapporte bien plus. » ;
- sac à dos plein pour la première fois : « Sac plein : vends les animaux faibles au marchand ! », avec la flèche vers `StandVente` (seule exception) ;
- première nouvelle zone : rien de plus que la bannière du vol, l'index s'en charge ([[Animaux]]).

## Forme

- **Flèche** : un `Beam` à chevrons animés qui part des pieds du joueur vers la cible quand elle est loin, et une grosse flèche 3D qui flotte et rebondit au-dessus de la cible (couleur jaune vif, bord noir, comme les panneaux). Vers un bouton d'écran : une main qui tapote le bouton, posée par-dessus l'écran, jamais dans l'écran de P3.
- **Bulle** : bandeau arrondi en haut au centre, sous les boutons du haut, texte blanc gras à contour noir, petite icône de l'étape (icônes du [[HUD]]), apparition en rebond avec un petit son ([[Sons et musique]]) ; un « ✓ » vert et un son de réussite quand l'étape est finie.
- **Téléphone** : mêmes consignes, « Touche » au lieu de « Clique » ; la bulle ne cache ni la jauge ni le joystick.
- Pas de bouton « Passer » : le guide ne bloque rien, il suffit de jouer.

## En jeu (T-801, P2, 2026-12-15)

- **Profil** : `guide` (0 pas commencé, 1 à 9 étape en cours, 10 fini). Au chargement, un profil à 0 qui a déjà joué (captures, animaux, squats, cage ou paire) passe à 10 : les anciens joueurs ne voient rien. Pas de migration (une clé ajoutée suffit).
- **Service `Guide`** (serveur) : toutes les 0,5 s, il passe les étapes faites (plusieurs d'un coup si le joueur a pris de l'avance) d'après le profil et les attributs (`EnSaut`, `AnimauxEnclos`, `SurMachine` posé par `Squats`, `SeriePastille`, `NiveauEnclos`) ; il pose `EtapeGuide` et `GuidePret` (étapes 7 à 9 : vrai seulement quand le joueur a de quoi payer). L'étape 6 (pastille) passe aussi si le joueur descend de la machine ou y reste 15 s. Chaque étape franchie part à l'entonnoir d'AnalyticsService (`LogOnboardingFunnelStepEvent`, nom = clé de l'étape).
- **Contrôleur `Guide`** (client, écran « Guide » construit par code, pas dans les écrans de P3) : bulle en haut au centre, « ✓ » vert et son `JaugeParfait` à chaque étape, « Bravo » et son `Niveau` à la fin ; chevrons jaunes animés (Beam, texture `guide_chevron`) des pieds du joueur à la cible, effacés à moins de 10 studs ; grosse flèche « ▼ » qui rebondit au-dessus de la cible (BillboardGui). Rien pendant un saut (le jeu cache alors tous les écrans) ni quand un menu est ouvert (`Interface.menuOuvert`).
- Réglages dans `Config/Guide`, textes `GUIDE_*` dans `Config/Textes`.
- **Essai** (copie de P2, mode fictif) : étapes 1 à 5 en jouant, 5 à 10 avec un profil commencé à l'étape 5 et de l'argent donné ; entonnoir reçu, aucune erreur. **Reste** : une partie jouée à la main avec un compte neuf pour le ressenti ; habiller la bulle avec les icônes quand les écrans de P3 seront finis ; les trois rappels (animal doré, sac plein, nouvelle zone) ne sont pas faits ; pendant le squat, la bulle chevauche un peu le panneau de la cage (caméra fixe).

## À décider en équipe

- L'étape 4 : poser le deuxième animal à la main, ou automatiquement tant que l'enclos a de la place ?
- Faut-il garder la remise du début (`Squat.remise`) visible (« -88 % ») sur les panneaux pendant le guide, pour pousser les premiers achats ?
