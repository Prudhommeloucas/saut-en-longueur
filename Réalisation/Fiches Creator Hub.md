# Fiches Creator Hub

Ce qu'il faut saisir sur le Creator Hub pour chaque passe et produit (T-601). Liste, effets et prix viennent de [[Monétisation]] ; les identifiants donnés par Roblox s'écrivent dans [[Registre des produits]], puis dans `Config/Boutique` sous la **clé** de la fiche (T-602).

## Comment créer

1. Creator Hub → Créations → le jeu (sous le groupe) → **Monétisation** → **Passes** (ou **Produits pour développeurs**) → Créer.
2. Recopier le nom, la description et l'icône de la fiche. Le prix se règle ensuite dans l'onglet **Ventes**.
3. **Ne pas mettre en vente** un passe dont la colonne « Code » dit « pas encore » : il serait acheté sans rien donner. On le met en vente quand T-602 l'a branché et testé.
4. Copier l'identifiant donné par Roblox dans [[Registre des produits]] (état `créé`).

Icônes : PNG 512 × 512 dans `assets/images/vitrine/passes/` et `assets/images/vitrine/produits/`, dessinées par `assets/images/vitrine/source/vitrine.sh`. Roblox découpe l'icône d'un passe en cercle : le dessin tient dans le disque central.

Les noms et descriptions sont en français ; la traduction anglaise passera par la table de traduction du jeu (T-702).

## Passes (achat unique)

| Clé | Nom affiché | Description | Prix | Icône | Code |
| --- | --- | --- | --- | --- | --- |
| `PasseVIP` | VIP | Accès à la zone d'entraînement VIP, pièces × 1,2, titre VIP dans le chat et un tour de roue en plus chaque jour. | 399 | `passe_vip.png` | en partie (zone VIP lue par l'attribut `PasseVIP`) |
| `PassePiecesX2` | Pièces × 2 | Double les pièces gagnées à chaque saut, pour toujours. | 299 | `passe_pieces_x2.png` | pas encore |
| `PasseEntrainementX2` | Entraînement × 2 | Double le gain de toutes les zones d'entraînement, pour toujours. | 299 | `passe_entrainement_x2.png` | pas encore |
| `PasseEntrainementAuto` | Entraînement automatique | Le rythme d'entraînement se joue tout seul, à la qualité Bon. | 149 | `passe_entrainement_auto.png` | en partie (attribut `PasseEntrainementAuto` lu par le rythme) |
| `PasseSautAuto` | Saut automatique | Enchaîne les sauts sans toucher à rien, avec un appel Bon. | 199 | `passe_saut_auto.png` | pas encore |
| `PasseEmplacements` | Deux places de compagnons | Deux compagnons équipés en plus, qui ajoutent leurs bonus. | 399 | `passe_emplacements.png` | pas encore |
| `PasseEclosionTriple` | Éclosion triple | Ouvre trois œufs d'un coup. | 249 | `passe_eclosion_triple.png` | pas encore |
| `PasseEclosionAuto` | Éclosion automatique | Ouvre des œufs en continu tant que tu as de quoi les payer. | 149 | `passe_eclosion_auto.png` | pas encore |
| `PasseChance` | Chance aux œufs × 2 | Double les chances d'obtenir un compagnon épique, légendaire ou mythique. | 499 | `passe_chance.png` | pas encore |
| `PasseInventaire` | Grand inventaire | 100 places de compagnons en plus. | 99 | `passe_inventaire.png` | pas encore |
| `PasseRepos` | Repos prolongé | Tes gains hors ligne s'accumulent jusqu'à 12 heures. | 199 | `passe_repos.png` | pas encore (gains hors ligne : T-402) |

## Produits (achat répétable)

| Clé | Nom affiché | Description | Prix | Icône |
| --- | --- | --- | --- | --- |
| `Gemmes100` | 100 gemmes | Une poignée de gemmes. | 49 | `produit_gemmes_1.png` |
| `Gemmes550` | 550 gemmes | Un sac de gemmes (35 % offerts). | 199 | `produit_gemmes_2.png` |
| `Gemmes1500` | 1 500 gemmes | Un coffret de gemmes (47 % offerts). | 499 | `produit_gemmes_3.png` |
| `Gemmes5000` | 5 000 gemmes | Un coffre de gemmes (63 % offerts). | 1 499 | `produit_gemmes_4.png` |
| `Gemmes15000` | 15 000 gemmes | Une montagne de gemmes (84 % offerts). | 3 999 | `produit_gemmes_5.png` |
| `BoostPieces15` | Boost pièces × 2 (15 min) | Double les pièces des sauts pendant 15 minutes. | 29 | `produit_boost_pieces_15.png` |
| `BoostEntrainement15` | Boost entraînement × 2 (15 min) | Double le gain des zones pendant 15 minutes. | 29 | `produit_boost_entrainement_15.png` |
| `BoostChance15` | Boost chance × 2 (15 min) | Double la chance aux œufs pendant 15 minutes. | 29 | `produit_boost_chance_15.png` |
| `BoostPieces60` | Boost pièces × 2 (1 h) | Double les pièces des sauts pendant une heure. | 79 | `produit_boost_pieces_60.png` |
| `BoostEntrainement60` | Boost entraînement × 2 (1 h) | Double le gain des zones pendant une heure. | 79 | `produit_boost_entrainement_60.png` |
| `BoostChance60` | Boost chance × 2 (1 h) | Double la chance aux œufs pendant une heure. | 79 | `produit_boost_chance_60.png` |
| `VentFavorable` | Vent favorable | Cinq minutes de pièces doublées pour tout le serveur, avec ton nom annoncé. | 99 | `produit_vent_favorable.png` |
| `ToursRoue3` | 3 tours de roue | Trois tours de la roue quotidienne. | 49 | `produit_tours_roue.png` |
| `CategorieImmediate` | Catégorie immédiate | Monte d'une catégorie sans remplir la condition de stats. | 149 | `produit_categorie.png` |
| `PackDepart` | Pack de départ | Un compagnon épique exclusif, 500 gemmes et un boost d'une heure. Une seule fois par joueur. | 99 | `produit_pack_depart.png` |

Les pourcentages « offerts » se calculent par rapport au lot de 100 gemmes pour 49 Robux.

Pas encore créés : l'œuf exclusif (pas d'œuf d'événement pour l'instant), le pass de saison et les cadeaux de passes, à faire avec leurs tâches ([[Lancement]], T-602).
