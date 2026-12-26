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
| 1 | Arrivée au spawn, profil neuf | « Suis les flèches et saute ! » | l'aire de saut (`AireSaut`) | le joueur entre sur l'aire | — |
| 2 | Mode saut | (jauge déjà expliquée par « Clique pour sauter ! ») ; en vol, « Vise les anneaux : chacun t'emmène plus loin ! », affiché jusqu'au premier anneau traversé (sauts des étapes 1 à 4, H-042) | — | atterrissage | premier animal : un commun de la sous-zone 1 (`Animaux.DEBUT[1]`) |
| 3 | Retour au spawn, un animal dans le sac à dos | « Clique sur ton animal en bas, puis dans ton enclos ! » | la case 1 de la barre du sac à dos, puis le bouton « POSER » de l'écran Animaux | un animal est dans l'enclos | il rapporte tout de suite : « +1 $/s » vert au-dessus de lui, pièces qui montent vers l'argent du HUD |
| 4 | Juste après | « Ressaute : attrape un autre animal ! » | l'aire de saut | deuxième saut fini | deuxième animal (`DEBUT[2]`, un peu plus rare) ; le joueur le pose lui-même, sans flèche cette fois |
| 5 | Le joueur a de quoi acheter la cage 5 kg (6 $) | « Fais des squats pour sauter plus loin ! » | sa machine de squat (`PosteSquat` de son enclos) | il monte sur la machine | niveau 2 au bout de quelques secondes : « +1 puissance » doré |
| 6 | Sur la machine, première pastille | « Touche le cercle : squats ×2 ! » (une fois) | — (la pastille se voit) | une pastille touchée, ou ratée | « VITESSE x2 ! » (existe déjà) |
| 7 | Toujours sur la machine, 6 $ en poche | « Améliore ta cage : sueur x2 ! » | le panneau au-dessus de la cage | cage 5 kg achetée | effet d'achat de la cage |
| 8 | 14 $ en poche (après la cage) | « Achète des chaussures : plus de mutations ! » | le stand de chaussures de son enclos (`StandChaussures`) | Baskets achetées | effet d'achat, la paire apparaît aux pieds |
| 9 | Enclos plein, ou 10 $ et l'enclos niveau 1 | « Agrandis ton enclos : plus d'animaux ! » | le panneau de l'enclos | enclos Bois II acheté | fin du guide : « Bravo ! Saute toujours plus loin ! » et confettis |

Ensuite, plus de flèche : la boucle est comprise. Le rythme de [[Progression]] (un achat au moins toutes les 1 min 15 pendant 25 minutes) prend le relais.

Après le guide, trois **rappels** d'une ligne seulement, une fois chacun, sans flèche :

- premier animal muté (`DEBUT[3]`, doré) : « Un animal DORÉ ! Il rapporte bien plus que les autres. » ;
- enclos plein avec un animal au moins dans le sac à dos (le sac n'a pas de limite, il n'est jamais « plein ») : « Enclos plein : vends tes animaux faibles au marchand ! », avec la flèche vers `StandVente` (seule exception) ;
- première nouvelle zone : rien de plus que la bannière du vol, l'index s'en charge ([[Animaux]]).

## Forme

- **Flèche** : une bande de chevrons animés, à plat au sol, qui part des pieds du joueur vers la cible quand elle est loin, et une grosse flèche 3D qui flotte et rebondit au-dessus de la cible (couleur jaune vif, bord noir, comme les panneaux). Vers un bouton d'écran : une main qui tapote le bouton, posée par-dessus l'écran, jamais dans l'écran de P3.
- **Bulle** : bandeau arrondi en haut au centre, sous les boutons du haut, texte blanc gras à contour noir, petite icône de l'étape (icônes du [[HUD]]), apparition en rebond avec un petit son ([[Sons et musique]]) ; un « ✓ » vert et un son de réussite quand l'étape est finie.
- **Téléphone** : mêmes consignes, « Touche » au lieu de « Clique » ; la bulle ne cache ni la jauge ni le joystick.
- Pas de bouton « Passer » : le guide ne bloque rien, il suffit de jouer.

## En jeu (T-801, P2, 2026-12-15)

- **Profil** : `guide` (0 pas commencé, 1 à 9 étape en cours, 10 fini). Au chargement, un profil à 0 qui a déjà joué (captures, animaux, squats, cage ou paire) passe à 10 : les anciens joueurs ne voient rien. Pas de migration (une clé ajoutée suffit).
- **Service `Guide`** (serveur) : toutes les 0,5 s, il passe les étapes faites (plusieurs d'un coup si le joueur a pris de l'avance) d'après le profil et les attributs (`EnSaut`, `AnimauxEnclos`, `SurMachine` posé par `Squats`, `SeriePastille`, `NiveauEnclos`) ; il pose `EtapeGuide` et `GuidePret` (étapes 7 à 9 : vrai seulement quand le joueur a de quoi payer). L'étape 6 (pastille) passe aussi si le joueur descend de la machine ou y reste 15 s. Chaque étape franchie part à l'entonnoir d'AnalyticsService (`LogOnboardingFunnelStepEvent`, nom = clé de l'étape).
- **Contrôleur `Guide`** (client, écran « Guide » construit par code, pas dans les écrans de P3) : bulle en haut au centre, « ✓ » vert et son `JaugeParfait` à chaque étape, « Bravo » et son `Niveau` à la fin ; chevrons jaunes animés (bande à plat au sol, `Texture` `guide_chevron` ; plus de `Beam`, qui les tournait sur le côté, H-036) des pieds du joueur à la cible, effacés à moins de 10 studs ; grosse flèche qui rebondit au-dessus de la cible (en cubes depuis H-042). Rien pendant un saut (le jeu cache alors tous les écrans) ni quand un menu est ouvert (`Interface.menuOuvert`).
- Réglages dans `Config/Guide`, textes `GUIDE_*` et `RAPPEL_*` dans `Config/Textes`.
- **2026-12-17** : bulle au style des écrans (module `Style`, D-57) : bleu nuit à liseré d'or pour une consigne, verte avec la coche et « Bien joué ! » pour une étape finie, dorée pour un rappel ; icône du HUD à gauche du texte (`icone` de chaque étape). Elle glisse sous le bandeau d'`AnnonceCapture` tant qu'il est affiché (`BULLE_ECART_ANNONCE`). Rappels `MUTE` et `PLEIN` codés : une fois par profil (clé `rappels`), dès l'étape 4, jamais pendant un saut, attribut `RappelGuide` posé 6 ou 12 s, son de notification ; un ancien profil les a d'office comme vus. Pas de rappel pour la nouvelle zone (choix de la conception).
- **2026-12-26 (H-042, retour de Loucas sur téléphone)** : sur téléphone, bulle plus petite (`BULLE_FACTEUR_TACTILE`) et remontée dans la bande du haut de Roblox, vide au centre (`BULLE_HAUT_TACTILE`, 8 px du vrai haut de l'écran), elle ne couvre plus le personnage ; avancement en plots ; textes raccourcis ; les chaussures annoncent des mutations et non des animaux plus rares (D-41) ; consigne des anneaux en vol (`ANNEAUX_JUSQUA`, contrôleur `Saut`). Essayé dans l'émulateur de téléphone de Studio (étapes 1 à 3), pas encore sur un vrai téléphone.
- **Style (2026-12-26, H-042, demande de Loucas)** : icône dans une case violette penchée qui déborde à gauche (verte et blanche pour « Bien joué ! »), reflet qui balaie, rangée de neuf plots sous le texte (or : étape faite, blanc : en cours, bleu : à venir ; celui qui s'allume grossit) à la place d'un numéro. La grosse flèche n'est plus un « ▼ » écrit mais un petit modèle de cubes à plots jaunes à contour sombre, qui tourne et rebondit (`FLECHE_TOUR`).
- **Essai** (copie de P2, mode fictif) : 2026-12-15, étapes 1 à 5 en jouant, 5 à 10 avec un profil commencé à l’étape 5. 2026-12-21, copie refaite en v4, partie jouée par le joueur automatique de T-308 sur un profil neuf : étapes 1 à 4 puis 5 à 9 d’un coup (il avait déjà acheté cage, paire et enclos avant son 2e saut), « Bravo » ; rappel MUTE (Flamme, 6 s), rappel PLEIN (bulle dorée, chevrons vers le marchand) ; aucune erreur de script. La bulle descend aussi sous les bandeaux de `Notifications` (elle était couverte par « Achetée et portée… »). **Reste** : une partie à la main avec un compte neuf, sur téléphone ([[Liste de contrôle]], T-804) ; pendant le squat, la bulle chevauche un peu le panneau de la cage.

## À décider en équipe

- L'étape 4 : poser le deuxième animal à la main, ou automatiquement tant que l'enclos a de la place ?
- Faut-il garder la remise du début (`Squat.remise`) visible (« -88 % ») sur les panneaux pendant le guide, pour pousser les premiers achats ?
