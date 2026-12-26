# Liste de contrôle

À cocher avant la bêta fermée, puis avant l'ouverture publique (T-804, T-805). Chaque ligne dit **comment** vérifier. On coche avec la date et le poste : `- [x] … (2026-12-20, P2)`. Un point raté devient une tâche `H-…` et se recoche après correction. Voir [[Lancement]] pour l'ouverture en deux temps et les mesures.

Les points qui demandent plusieurs personnes ont leur déroulé : [[Séance d'essais à cinq]].

Écrite le 2026-12-17 (P2), avant la fin de T-410, T-502, T-701 et T-801 à T-803 : à relire quand elles seront finies.

## 0. Avant de commencer

- [ ] Toutes les tâches des phases 3 à 8 cochées sauf T-804 et T-805 ([[Tâches]]), aucune réservation ouverte.
- [x] La place partagée est synchronisée avec `master` (skill `sync-place`), et le jeu est **publié** (Fichier → Publier sur Roblox). (2026-12-21, P2) : synchronisée, puis publiée (version 529 ; la version en ligne datait du 2026-11-15, c'était encore l'ancien jeu). (2026-12-22, P2) : version 543 en ligne, avec H-022 à H-027 (P3) et H-028 (P2). (2026-12-23, P2) : version 545 en ligne, avec H-029. (2026-12-23, P2) : version 546 en ligne, avec H-030. À republier après chaque `sync-place` pendant la bêta.
- [x] Sortie de Studio sans erreur rouge pendant une partie de 10 minutes (serveur et client). (2026-12-21, P2) : 10 min en partie de test (sauts auto, sauvegardes auto), aucune erreur rouge serveur ni client. Restent des avertissements hors de nos scripts : un ContentId 203785492 et la limite d'envoi des textures PBR.
- [x] Selene et StyLua sans erreur sur `src/`. (2026-12-21, P2)

## 1. Sauvegarde ([[Sauvegarde]])

Dans le **jeu publié**, pas dans Studio.

- [x] Compte neuf : jouer 5 minutes, quitter, revenir : sueur, niveau, chaussures, animaux et enclos retrouvés. (2026-12-23, P2) : essai de Loucas sur téléphone, version 543, rien à signaler ; fait avec son compte habituel, à refaire avec un compte neuf. (2026-12-23, P2) : refait par Loucas avec un compte neuf, version 546, rien à signaler.
- [x] Quitter pendant un saut et pendant la révélation : rien de perdu, pas d'animal en double. (2026-12-26, P2, jeu publié, version 558, Loucas) : quitté en vol puis pendant la révélation, sauvegarde comparée : 67 → 68 captures, 13 → 14 animaux, le nouvel animal une seule fois, sauts chanceux inchangés (109). (2026-12-26, P2, code de la 561, essai fait par Claude dans Studio, joueur expulsé 2 s après le décollage) : 17 animaux, 72 captures, 108 sauts chanceux et enclos identiques avant, après et au retour, verrou rendu ; le saut interrompu ne donne pas d’animal.
- [ ] Changer de serveur tout de suite après avoir quitté : le verrou de session laisse entrer après l'attente, rien n'est écrasé. (2026-12-26, P2) : prouvé par les tests du serveur sur un magasin simulé (changement de serveur aussitôt, deux serveurs à la fois, serveur planté, verrou volé) ; reste à le voir une fois dans le jeu publié.
- [ ] Revenus hors ligne : partir 10 minutes, revenir, la somme correspond à 10 minutes de revenus. Avec Repos prolongé, le plafond passe de 2 h à 12 h. (2026-12-23, P2) : essai de Loucas sur téléphone, version 543, rien à signaler ; reste le plafond avec Repos prolongé. (2026-12-26, P2, Studio) : 38 958 s d’absence (10 h 49) payées en entier, plafond annoncé 43 200 s (12 h) ; pas revu dans le jeu publié.
- [ ] `Donnees.MODE_STUDIO` : décider si Studio écrit encore dans le vrai magasin pendant la bêta. Les profils de test de l'équipe peuvent rester, rien d'autre ne les distingue. (2026-12-26, P2) : toujours « reel ». Proposition, à décider en équipe : le garder jusqu’à la fin des essais d’achat, qui relisent la vraie sauvegarde ([[Essais des achats]]), puis passer à « fictif » avant l’ouverture (T-805), pour qu’un essai dans Studio n’abîme pas un vrai profil.
- [x] Classements : le magasin de Studio porte bien son suffixe et ne se mélange pas avec celui du jeu. (2026-12-23, P2, magasins lus) : séparés ; Studio contient trois joueurs, le jeu publié un seul, avec un temps de jeu différent. Robux dépensés : vide des deux côtés, aucun achat livré à ce jour.

## 2. Boucle de jeu

- [x] Compte neuf, **sur téléphone** : les neuf étapes des [[Premières minutes]] s'enchaînent sans aide, jusqu'à la zone 2. (2026-12-23, P2) : essai de Loucas sur téléphone, version 543, rien à signaler ; fait avec son compte habituel, à refaire avec un compte neuf. (2026-12-23, P2) : refait par Loucas avec un compte neuf, version 546, rien à signaler.
- [x] Le squat, la jauge, le saut, l'atterrissage, la capture, la révélation et la pose dans l'enclos marchent dans les 20 zones. Avec le bouton de triche de Studio pour monter vite, puis une capture par zone. (2026-12-23, P2, copie de la place du 21 décembre avec le code du dépôt : 20 sauts automatiques, 20 captures de la bonne zone, révélées et posées, aucune erreur de script. Squat et jauge à la main : vus dans les essais sur téléphone, pas dans chaque zone.)
- [x] Le bouton de triche « Force » n'apparaît pas dans le jeu publié, et le serveur refuse `TricheForce` hors de Studio. (2026-12-21, P2) : lu dans le code (contrôleur Triche sans bouton hors de Studio, Squats.tricheForce refuse hors de Studio) ; à revoir dans le jeu publié.
- [ ] Cinq joueurs en même temps : chacun reçoit son enclos, rien ne se croise. Un sixième joueur ne peut pas entrer : le nombre maximal de joueurs est réglé à 5. Raté puis corrigé (2026-12-21, P2) : le lieu était réglé à 50 joueurs, passé à 5 sur le Creator Hub (Lieux → Accès, vérifié par l'API : serverSize 5). Reste l'essai à cinq dans le jeu publié.
- [ ] Vente d'un animal, achat de chaussures, montée de niveau d'enclos et de cage : prix déduit, effet visible, sauvegardé. (2026-12-23, P2, copie en sauvegarde fictive, demandes envoyées directement au serveur) : prix exacts, effets et refus sans argent corrects, cadenas respecté ; restent la sauvegarde et les boutons à la main. Petit défaut : le message d’amélioration de l’enclos ne compte pas les 10 places du passe Grand enclos (« 12 places » pour 22). **Corrigé (H-034)**, message et panneau en bois. (2026-12-26, P2, jeu publié, version 560, Loucas) : enclos amélioré du niveau 1 au niveau 6 par le bouton, sauvegardé ; un animal attrapé puis vendu (70 captures, toujours 15 animaux), sauvegardé. Restent les chaussures et la cage, avec un profil moins avancé : Loucas a déjà la cage 60 et une soixantaine de paires.
- [ ] Une annonce de secret ou de Titan à tout le serveur s'affiche chez les autres joueurs. (2026-12-23, P2, copie à un joueur, autre joueur simulé) : **raté**. Le bandeau s’affiche au spawn, mais il est perdu devant la jauge, et celui de sa propre capture passe entièrement pendant la révélation : `Saut` cache alors `AnnonceCapture`. **Corrigé (H-034, même jour)** : l’annonce attend la fin du saut et de la révélation, essayé en copie ; reste à voir à plusieurs, dans le jeu publié.

## 3. Achats ([[Monétisation]], [[Registre des produits]])

Avec le mode test des achats de Roblox, sans dépenser de vrais Robux. Déroulé pas à pas : [[Essais des achats]].

- [x] Les six passes sont renommés, avec leur icône et leur prix, et sont en vente ; la tarification gérée est coupée. Les textes et les icônes sont dans `assets/images/vitrine/creator_hub/` (H-016). (2026-12-21, P2), T-703.
- [x] Les 16 produits sont en vente. Chance du serveur × 16 est créé et son numéro est reporté dans `Config/Produits` et dans le registre. (2026-12-21, P2), T-703 : n° 3749649032.
- [ ] Chaque passe : acheter, puis vérifier l'effet (argent × 2, sueur × 2, bouton Auto, chance × 2, +10 places, plafond hors ligne 12 h). Quitter et revenir : le passe est toujours actif.
- [ ] Chaque famille de produits : acheter une fois, vérifier la livraison et le message. Saut chanceux : la réserve baisse d'un saut à chaque saut. (2026-12-26, P2) : nom, prix et mise en vente des 16 produits et des 6 passes lus chez Roblox, identiques au code ; restent les achats eux-mêmes ([[Essais des achats]]).
- [ ] Cadeau à un autre joueur du serveur : il reçoit le produit et le message. (2026-12-26, P2) : livraison, refus et cadeau abandonné prouvés par les tests du serveur ; reste un vrai cadeau à deux.
- [ ] Coupure pendant un achat (quitter juste après avoir payé) : le produit est livré au retour, une seule fois. (2026-12-26, P2) : prouvé par les tests du serveur (panne de sauvegarde, serveur planté, reçu présenté deux fois : livré une seule fois) ; reste une vraie coupure, en achat de test.
- [ ] Les boutons « Acheter » et « CADEAU ! » de la boutique ouvrent la bonne fenêtre d'achat (H-003). (2026-12-23, P2) : branchés, essayés dans une copie à un et deux joueurs (chances, choix du destinataire, accord du serveur, départ du destinataire) ; reste à voir la fenêtre de Roblox elle-même (invisible dans une copie non publiée), un achat abandonné puis un vrai cadeau.

## 4. Règles de Roblox

- [ ] Tirages payants (saut chanceux, chance du serveur) : les chances sont affichées avant l'achat. (2026-12-21, P2) : fait pour le saut chanceux (le panneau des chances porte le bouton d'achat) ; reste la chance du serveur dans la Boutique (H-003). (2026-12-23, P2) : fait dans la Boutique aussi, avec le passe Chance × 2 (H-003) ; à revoir dans le jeu publié. Code relu le 2026-12-23 : saut chanceux, chance du serveur, passe Chance × 2 et cadeaux passent tous par le panneau des chances.
- [x] Un compte d'un pays qui interdit les tirages payants ne les voit pas (attribut `TiragesPayantsInterdits` posé par `PolicyService`). On le vérifie en forçant l'attribut à vrai en Studio. (2026-12-21, P2) : attribut forcé à vrai en partie de test, l'offre du saut chanceux disparaît ; le serveur refuse aussi achat et cadeau (Achats.vendable), et interdit si Roblox ne répond pas.
- [x] Questionnaire de maturité rempli (Creator Hub → Questionnaire), genre et sous-genre choisis. (2026-12-21, P2) : le 13+ venait d'un questionnaire jamais rempli. Envoyé (Classification du contenu) : Roblox « Minimum », achats avec hasard déclarés (PolicyService suivi), aperçu IARC PEGI 3 / ESRB Tous publics, IARC en attente. Genre Simulation ; sous-genre bloqué par Roblox jusqu'au 2027-01-20, prévu « Simulateur incrémental » (D-65).
- [ ] Aucun texte, nom ni image repris des jeux de [[Référence]] ([[Décisions]]). (2026-12-26, P2) : les 17 captures comparées à nos textes (table de traduction, 385 textes de la place) : aucun nom du jeu, d’animal précis ou de zone repris, aucun fichier image identique aux captures. Cinq libellés courts sont les mêmes que dans la version française de la référence : « Vendre des animaux », « Valeur du sac à dos », « Vendre tout (n) », « Atterrissage dans : », « Débloqué : ». À décider : les garder (mots courants) ou les changer (D-02). Images comparées par fichier seulement, pas à l’œil une par une. (2026-12-26, P2) : images comparées à l’œil sur planches (17 captures, 58 icônes, 20 fonds de zone) : aucune image reprise ; seuls des sujets courants sont communs (patte, trèfle, bras, cadeau). Pas comparés : modèles 3D et décor. Restent les cinq libellés à décider.
- [x] Les filtres de texte s'appliquent partout où un joueur peut écrire : pour l'instant nulle part, à revérifier si un champ de texte est ajouté. (2026-12-23, P2) : revérifié, aucun champ de texte, ni dans la place ni dans le code.

## 5. Vitrine ([[Images]])

- [x] Icône, trois miniatures, titre et description en français et en anglais mis en ligne (`assets/images/vitrine/jeu/`, T-803). (2026-12-21, P2), T-803.
- [x] Nom public de l'expérience, à la place de « saut en longueur ». (2026-12-21, P2) : « Lance-toi ! 🦘 Attrape-les tous ».
- [ ] Accès public prévu, mais encore privé pendant la bêta ; la bêta passe par un rôle du groupe ou des amis invités. (2026-12-21, P2) : expérience privée ; testeurs choisis (D-65) ; le rôle « Testeurs » du groupe existe déjà (n° 931048096, un membre : Paupaulette2007) et n'a que « Tester l'expérience » sur le jeu (vérifié le 2026-12-21). Pour inviter un testeur : l'ajouter au groupe, puis lui donner ce rôle.

## 6. Traduction ([[Traduction]])

- [x] La table `assets/traduction/textes.csv` est importée dans le Creator Hub, l'anglais relu. (2026-12-21, P2), T-802 : envoyée par Rojo (LocalizationService.Textes), pas importée à la main ; traduction automatique active pour 18 langues.
- [x] Partie complète avec Studio réglé en anglais : aucun texte français qui dépasse, pas de bouton coupé. (2026-12-21, P2), T-802 : 480 textes des écrans traduits en échangeant la table ; à refaire après T-502.
- [x] Les majuscules accentuées s'affichent bien (`Style.majuscules`, demande à P3 du 2026-12-17). Vu le 2026-12-23 : « DORé » dans Animaux et Vendre des animaux ; `string.upper` au lieu de `Style.majuscules` (`EcranAnimaux` 362, `EcranVente` 49 et 51, `Revelation` 648). Bannière du saut corrigée (H-032). (2026-12-23, P2) : Animaux, Vente et révélation corrigés (H-033) ; « DORÉ » et « ÉMERAUDE » vus dans une copie, la révélation seulement dans le code.

## 7. Appareils et performance

- [ ] Téléphone moyen : plus de 30 images par seconde avec cinq enclos pleins, pendant un saut de la zone 20 (Microprofiler ou compteur de Studio en émulation, puis un vrai téléphone). (2026-12-23, P2, mesuré dans Studio sur PC, même copie : au spawn face aux enclos, 60 i/s avec 20 animaux, 44 avec 5 × 20, 25 avec 260 animaux (quatre enclos à 60) ; saut en zone 20 avec 260 animaux : 55 i/s. Allégé par H-030 : 60 i/s avec 100 et 300 animaux, même méthode. Reste à mesurer sur un vrai téléphone.)
- [x] Les écrans sur trois tailles (téléphone, tablette, PC) : rien ne sort de l'écran, rien de caché sous les boutons de Roblox. Contrôlé le 2026-12-23 (émulé : iPhone 7, iPhone 17 Pro, iPad 10, PC 1080p) : rien ne sort de l'écran, mais le bouton Auto passe par-dessus les fenêtres. Sur tablette il cache la croix de l'Index (86 %) et une bonne partie de celle d'Animaux ; sur téléphone, un bouton Retirer. Corrigé le même jour (H-031 : Auto glisse hors de l'écran quand une fenêtre est ouverte, version 547). Reste à contrôler : révélation, onglet Limités, bas des listes. (2026-12-26, P2) : bas des listes d’Index, Boutique, Animaux et Vente atteint aux échelles 1, 0,75 et 0,5 (copies des écrans avec 20 lignes d’essai, hors partie). (2026-12-26, P2, copie, sauvegarde fictive, émulé : iPhone 17 Pro, iPad 10, PC 1080p) : onglet Limités bon ; révélation du pire cas (Rhinocéros d’obsidienne Galaxie Titan) : rien ne sort de l’écran. Le bandeau d'annonce recouvrait le compteur sur téléphone : corrigé et revu sur les trois tailles (T-502).
- [ ] Manette (console) : on peut squatter, sauter, ouvrir et fermer chaque écran. (2026-12-21, P2) : la console est désactivée dans l'expérience ; la manette sur PC reste à essayer. (2026-12-23, P2, code relu, pas essayé) : B ne ferme aucun écran, et Index, Boutique, Animaux, Vente et Puissance s’ouvrent sans bouton sélectionné ; à essayer avec une vraie manette. **Corrigé (H-035, 2026-12-23)** : B ferme les sept écrans, un bouton est sélectionné à l’ouverture ; essayé en copie avec des touches simulées. Restent une vraie manette, la barre de puissance (seul « Max » marche à la manette) et le panneau des chances du saut chanceux.
- [ ] Mémoire du client sous 1,5 Go sur téléphone après 30 minutes (Console du développeur → Mémoire).

## 8. Sons

- [ ] Musique, ambiance de chaque zone, sons du saut, de la capture et de la révélation audibles dans le jeu publié : tous les sons appartiennent au groupe OGC Studio ([[Sons et musique]], [[Registre des sons]]). (2026-12-26, P2, jeu publié, version 560) : Loucas entend tous les sons ; derniers sauts gardés tous en zone 20. Lave du Volcan et des Enfers de lave muette (`318794788` supprimé par Roblox), remplacée par `9125410138` (H-039), publiée en version 561. Dans Studio, les 158 sons du jeu se chargent. Lave écoutée et confirmée par Loucas (2026-12-26, P2). (2026-12-26, P2, mesuré par Claude dans Studio) : les 20 ambiances se chargent et jouent, chacune dans sa zone, au volume réglé ; mais Forêt, Savane, Jungle et Forêt enchantée sont presque muettes, Plaine, Marais, Nuages et Montagne très faibles (détail dans T-804). À décider : monter leur volume. (2026-12-26, P2) : les huit ambiances trop faibles montées et validées à l’écoute par Loucas dans Studio (H-040), version 563 en ligne.
- [x] Réglages : couper la musique et les sons marche, et le choix est gardé. (2026-12-23, P2) : essai de Loucas sur téléphone, version 543, rien à signaler.

## 9. Mesures ([[Lancement]])

- [x] L'entonnoir des premières minutes apparaît dans Creator Hub → Analytique après une partie de test (`LogOnboardingFunnelStepEvent`). (2026-12-21, P2) : l'événement part en partie de test ; l'analytique ne compte que le jeu publié. (2026-12-26, P2, Creator Hub) : les neuf étapes apparaissent, d’AIRE à ENCLOS, données du jeu publié à 19 h, un seul joueur compté.
- [ ] Les achats apparaissent dans l'analytique des revenus. (2026-12-26, P2) : page Monétisation vide sur 28 jours, normal, aucun vrai achat ; à revoir après le premier.

## 10. Bêta fermée

- [ ] Liste des testeurs (amis, groupe) et canal pour leurs retours. (2026-12-21, P2) : décidé (D-65) : amis de l'équipe et membres du groupe OGC Studio, rôle « Testeurs » (déjà prêt), retours sur un salon Discord ; salon et noms restent à faire. (2026-12-23, P2) : textes dans [[Bêta fermée]], publiés le même jour sur Discord (`#bêta-infos`, `#bêta-retours`) ; restent les noms des testeurs.
- [ ] Une à deux semaines ; à la fin : blocages corrigés, équilibrage de la première heure revu, rétention à 1 jour notée.
- [ ] Une mise à jour prête pour la semaine qui suit l'ouverture publique (T-805).
