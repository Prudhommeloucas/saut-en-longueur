# Essais des achats

Liste à dérouler dans Studio pour finir H-003 et la partie 3 de la [[Liste de contrôle]]. Contenus et prix : [[Monétisation]], [[Registre des produits]]. Cocher au fur et à mesure ; un raté se note avec ce qui s'est affiché.

## Avant de commencer

- **Dans la place partagée**, code à jour : la fenêtre d'achat de Roblox n'apparaît pas dans une copie personnelle. Prévenir l'équipe, ne rien modifier.
- **La fenêtre doit dire que c'est un achat de test.** Elle l'a dit le 2026-12-23. Si elle ne le dit pas : fermer, ne pas acheter.
- **La partie de test écrit dans la vraie sauvegarde** de celui qui joue (`MODE_STUDIO = "reel"`) : argent, puissance et sauts chanceux gagnés restent, et les « Robux dépensés » n'ont pas bougé après un achat de test (2026-12-25). Avant : ne pas être en jeu ailleurs, et demander à Claude une copie de la sauvegarde, à remettre après les essais.
- Avoir quelques animaux dans l'enclos, pour que les lots d'argent aient une vraie valeur.
- **Sauvegarde de Loucas copiée le 2026-12-23** (lecture seule, contrôlée) : fichier dans `copies/sauvegardes/` sur le poste 2, hors du dépôt. Seul ce fichier compte : Roblox ne garde pas chaque version (celle-ci avait disparu une demi-heure après). Une partie jouée avant les essais le rend périmé : refaire la copie. **La remettre par le MCP est refusé** (essayé le 2026-12-23, « Access forbidden ») : l’outil peut lire les sauvegardes, pas les modifier.
- Garder la fenêtre Sortie ouverte : aucune ligne rouge `[Achats]`.

## 1. Fenêtres (sans acheter)

Appuyer sur chaque carte de la Boutique, comparer nom et prix, fermer. Une erreur de numéro se voit ici.

| Carte | Nom et prix attendus |
| --- | --- |
| Lots d'argent | Petit lot d'argent 24, Lot d'argent 59, Gros lot d'argent 79, Coffre d'argent 199 |
| Lots de puissance | Petit lot de puissance 39, Lot de puissance 99, Gros lot de puissance 179 |
| Sauts chanceux | 3 sauts 27, 10 sauts 69, 35 sauts 299, 60 sauts 499 |
| Chance du serveur | × 2 19, × 4 39, × 8 79, × 16 159 |
| Hors Boutique, pendant la jauge du saut (réserve vide) | Saut chanceux 9 |

- [ ] Les 16 fenêtres montrent le bon nom et le bon prix.
- [ ] Sauts chanceux et chance du serveur : le tableau des chances s'affiche **avant** la fenêtre de Roblox.
- [ ] Après une fenêtre fermée sans acheter : aucun message, rien de gagné, la Boutique répond encore.

## 2. Produits (acheter)

Un achat par famille suffit pour la livraison, la chance du serveur demande la suite complète.

- [ ] **Petit lot d'argent** : message « Merci ! +$… », même montant que sur la carte, argent en haut augmenté d'autant. (2026-12-25, P2 : livré, argent + 2,1e29, reçu sauvegardé ; reste à confirmer le message et le montant de la carte à l’écran.)
- [ ] **Petit lot de puissance** : message « Merci ! +… Puissance », proche de la valeur de la carte, puissance augmentée d'autant. **Pas avec le profil de Loucas** (niveau 10 005, cage 60) : les trois lots y donnent moins d’un niveau, donc « +0 Puissance ». Prendre un profil peu avancé.
- [x] **3 sauts chanceux** : message « Merci ! +3 sauts chanceux ». Pendant la jauge, l'offre « × 10 CHANCE » montre « 3 en réserve ». (2026-12-25, P2 : livré, message envoyé, 3 sauts et reçu sauvegardés ; offre invisible pendant la jauge, corrigé le même jour, vue avec « 3 en réserve » dans une copie.)
- [ ] Activer l'offre, sauter une fois : 2 en réserve. La couper, sauter : toujours 2. Finir la réserve. (2026-12-25, P2 : bon dans une copie, 3 → 2 activée, 2 gardés coupée ; place partagée : 111 → 110 activée, sauvegardé ; jeu publié (558) : 110 → 109. Reste : finir une réserve, sur un profil qui en a peu.)
- [ ] **Saut chanceux à l'unité** (réserve vide, pendant la jauge) : le saut acheté s'active tout seul (« ACTIVÉ »).
- [x] **Chance du serveur**, à la suite et sans attendre. À chaque achat : annonce « … offre la chance × … à tout le serveur ! » et badge en haut. (2026-12-25, P2 : faite dans l’ordre × 2, × 4, × 8, × 16, × 2 : 15, 28,2, 43,0, 57,9 puis 60,0 min, × 16 gardé après le dernier × 2 ; badge vu à l’écran pour × 2.)

| Achat | Badge attendu | Temps restant attendu |
| --- | --- | --- |
| × 2 | × 2 | 15 min |
| × 4 | × 4 | environ 30 min |
| × 2 encore | reste × 4 | environ 45 min |
| × 8 | × 8 | environ 60 min |
| × 16 | × 16 | 60 min, jamais plus |

- [ ] Arrêter la partie, relancer : argent, puissance et sauts en réserve sont toujours là, une seule fois. La chance du serveur a disparu (normal). (2026-12-25, P2 : bon pour l’argent et les sauts (108 gardés), chance du serveur disparue ; reste la puissance.)

## 3. Passes

Les effets ont été vérifiés le 2026-12-21 (T-701) sans passer par la fenêtre. Ici on vérifie l'achat.

**Pas avec le compte de Loucas** : il possède les six passes pour Roblox, la fenêtre répond « Vous possédez déjà cet objet » (essayé le 2026-12-26 sur Argent × 2). Il faut un équipier dont les cartes montrent un prix. Is_back02 n’en possède aucun d’après Roblox (lu le 2026-12-26), à confirmer dans son Studio.

**Attention aux Robux dépensés** : `surPasseAchete` ajoute le vrai prix du passe au profil, même pour un achat de test (994 pour les six), et le classement « Robux » le reprend. À régler avant cet essai.

Pour revoir les prix sur des cartes « Acquis » sans toucher au serveur ni au compteur, passer en vue **Client** et coller dans la barre de commandes (affichage seulement) :

```lua
for _, c in { "Pieces", "Squats", "SautAuto", "Chance", "GrandEnclos", "Repos" } do game.Players.LocalPlayer:SetAttribute("Passe" .. c, false) end
```

Si Roblox répond « déjà possédé », l'essai ne vaut rien : le faire faire par un équipier qui ne possède pas le passe.

Pour chaque passe : message « Merci ! Passe « … » activé », carte « Acquis », puis l'effet.

- [ ] **Argent × 2** (99) : le « +$…/s » double.
- [ ] **Squats × 2** (149) : deux fois plus de sueur par répétition.
- [ ] **Saut automatique** (199) : sans le passe, le bouton Auto ouvre la même fenêtre ; après l’achat, appuyer dessus enchaîne les sauts.
- [ ] **Chance × 2** (299) : tableau des chances avant la fenêtre ; après l'achat, les chances « sans » d'un saut chanceux ont doublé (sauf celles déjà plafonnées).
- [ ] **Grand enclos** (149) : 10 places de plus.
- [ ] **Repos prolongé** (99) : seulement le message et « Acquis » ; l'effet (12 h) demande une vraie absence.

## 4. Cadeau (deux joueurs)

Dans Studio, onglet Test : serveur local avec **2 joueurs**. Pas encore essayé avec la fenêtre d'achat : si elle ne s'ouvre pas pour ces joueurs fictifs, faire ce bloc avec un équipier dans le jeu publié (« Petit lot d'argent », 24 vrais Robux).

- [ ] CADEAU !, choisir Player2 : le titre devient « Pour Player2 », ni passe ni chance du serveur.
- [ ] **Cadeau abandonné, puis achat pour soi** : ouvrir le Petit lot d'argent et fermer. Appuyer sur ANNULER, puis acheter le même lot tout de suite : c'est **Player1** qui reçoit l'argent. C'est l'essai le plus important.
- [ ] **Cadeau envoyé** : Player2 reçoit l'argent et « … t'offre un cadeau : +$… », Player1 voit « Cadeau envoyé à … », et son argent ne bouge pas.
- [ ] Seul sur le serveur, CADEAU ! dit d'inviter un ami.

## 5. Impossible à prouver dans Studio

À faire une fois dans le jeu publié, avec un vrai achat (le Saut chanceux, 9 Robux, suffit pour le produit) :

- [ ] Quitter juste après avoir payé, revenir : produit livré, une seule fois.
- [ ] Un passe acheté reste actif après avoir quitté (un achat de test ne dure que la partie).

## À la fin

Remettre la sauvegarde d'avant les essais, cocher la partie 3 de la [[Liste de contrôle]], terminer H-003, puis revoir l'avertissement sur les achats de [[Bêta fermée]].
