# Sauvegarde

Chargement et sauvegarde de la progression des joueurs, sans perte ni double. Service `Donnees` (`src/server/Services/Donnees.luau`), réglages et forme des données dans `src/shared/Config/Donnees.luau`. Repris à T-301 (2026-12-02) du `DataService` du jeu terminé de KHALDI, testé en ligne le 2026-10-13 (rejoindre, quitter, quitter vite, autosauvegarde, changement de serveur, arrêt du serveur). Remplace ProfileStore ([[Décisions]], D-25). Voir [[Architecture du code]].

## Fonctionnement

- L'argent est affiché dans `leaderstats.Argent`, un **NumberValue** (2026-12-09) : un IntValue repassait à 0 au-delà de 9,2 × 10¹⁸, ce qu'un enclos de fin de jeu (jusqu'à 10²² $/s) atteint en quelques secondes ; un profil l'a perdu ainsi le 2026-12-09.
- Magasin `SautEnLongueur_Joueurs`, clé `joueur_<UserId>`. **Ne jamais renommer le magasin** : tous les joueurs repartiraient de zéro.
- Toute écriture passe par `UpdateAsync`, jamais `SetAsync`. Le UserId est associé à la clé (effacement RGPD).
- **Verrou de session** dans la valeur : `_verrou = { serveur = JobId, session, heure }`, posé au chargement dans la même transformation que la lecture. Un serveur qui trouve le verrou récent d'un autre serveur réessaie (5 fois, attente 1, 2, 4, 8 s + aléa), puis renvoie le joueur. Un verrou de plus de 10 min (serveur planté) est repris.
- **Autosauvegarde** toutes les 3 min (premier délai au hasard), qui rafraîchit le verrou. **Sauvegarde finale** au départ du joueur, qui retire le verrou. **Arrêt du serveur** : sauvegardes finales en parallèle, puis attente de toutes les opérations en cours.
- Une sauvegarde n'écrit que si le verrou est encore celui de la session. Sinon (partie reprise sur un autre serveur) : rien n'est écrit et le joueur est renvoyé.
- **File par joueur** : sur un serveur, chargement, sauvegardes et libération d'un même joueur passent une à une (un retour rapide sur le même serveur attend la sauvegarde finale).
- On ne joue jamais sans ses données : profil illisible ou Roblox injoignable, le joueur est renvoyé avec `Textes.DONNEES_INDISPONIBLES`.
- Profil abîmé (une clé du `MODELE` n'a pas le bon type) : joueur renvoyé, valeur laissée telle quelle, verrou rendu (H-037 ; avant, le chargement restait bloqué et l'arrêt du serveur aussi).
- `absentDepuis` : début d'une absence pas encore payée, gardé si le joueur repart ou si le serveur plante avant le versement hors ligne (H-037).
- Profil plus récent que le code (après un retour en arrière d'une mise à jour) : chargé en lecture seule, jamais réécrit.
- `derniereSauvegarde` (os.time de la dernière sauvegarde réussie) sert aux revenus hors ligne de l'enclos (service `Revenus`, 2026-12-09) : absence = maintenant − cette valeur au chargement.

## Pour les autres services

- `Donnees.donnees(player)` : la table du profil, à modifier directement ; `nil` tant que le joueur n'est pas chargé.
- `Donnees.estCharge(player)`, `Donnees.auChargement(fn)`, `Donnees.auDepart(fn)` (fin de session, profil encore lisible jusqu'à la première attente ; H-037).
- `Donnees.sauvegarderAsync(player)` : sauvegarde tout de suite et renvoie vrai si c'est écrit. À appeler après un achat en Robux, avant de le confirmer ([[Monétisation]]).
- Pièces, record : passer par la leaderstat ou l'attribut, le service les recopie dans le profil.
- Temps de jeu et Robux (H-026, 2026-12-22) : `tempsDeJeu` (secondes, toutes sessions) est compté par le service `Donnees` (depuis le chargement, à chaque recopie du profil) et lu par `Donnees.tempsDeJeu(player)` ; `robuxDepenses` est augmenté par `Achats` : `CurrencySpent` de chaque reçu livré (une seule fois, avec `recus`), prix Roblox d'un passe acheté en jeu (pas dans Studio, où l'achat est un test ; H-038), ou à l'arrivée pour un passe possédé que la copie `passes` du profil ne connaissait pas (acheté sur la page du jeu). Deux clés ajoutées au `MODELE` : pas de nouvelle version. Vérifié en partie de test : 232 s gardées d'une session à l'autre.
- Produits (T-702) : `recus[PurchaseId] = os.time()` garde les reçus déjà livrés (`Produits.RECUS_GARDES` plus récents), pour ne jamais livrer deux fois ; `sautsChanceux` compte les sauts chanceux en réserve (publié dans l'attribut `SautsChanceux`). Le reçu n'est confirmé à Roblox qu'après une sauvegarde réussie (service `Achats`, [[Monétisation]]).

## Changer la forme des données

- Ajouter une clé à `Config/Donnees.MODELE` suffit : elle est remplie toute seule chez les anciens joueurs.
- Renommer, déplacer ou convertir une donnée : monter `VERSION` et écrire la migration `MIGRATIONS[ancienne version]` dans le service.
- Version 2 (T-309, 2026-12-10) : `MIGRATIONS[1]` retire les clés de l'ancien jeu (`stats`, `equipement`, `compagnons`, `gemmes`, `oeufsOuverts`, `index.chance`, pages d'index autres que « zone:N »). Essayée sur un vrai profil v1 : chargé, réécrit en v2, record, pièces et chaussures gardés.
- Version 3 (T-410, 2026-12-12) : `MIGRATIONS[2]` renomme les espèces remplacées de la zone 11 (`Griffon` → `DragonCerfVolant`, `BaleineDesNuages` → `ColosseDeNuage`) dans `animaux` et `index.trouves`. Vérifiée sur des données fabriquées, pas sur un vrai profil.
- Version 4 (T-410, 2026-12-17) : `MIGRATIONS[3]` renomme les onze espèces remplacées des zones 12 à 20 (liste dans le service `Donnees`) ; si les deux noms étaient déjà trouvés, l'index garde toutes les variantes. Vérifiée sur des données fabriquées (v1 à v4), puis sur le profil de KHALDI : réécrit en v4, Guépard supernova devenu Capricorne stellaire dans l'index avec ses trois variantes, record et animaux gardés (aucun animal de son enclos n'était à renommer). Une copie personnelle de la place à l'ancien code charge un profil v4 en lecture seule : la remettre à jour.
- Ne stocker que des nombres (finis), textes, booléens et tables à clés texte ou listes sans trous. Vérifié le 2026-12-15 : les très grands nombres (10²⁹ à 10³⁰⁰) reviennent identiques ; l'infini et NaN, eux, sont écrits comme des objets, pas comme des nombres ([[Économie]]).

## Studio

- `MODE_STUDIO = "reel"` (par défaut) : Studio lit et écrit le vrai magasin, avec le profil de son compte. `"fictif"` : profil neuf à chaque Play, rien n'est écrit.
- Lire une sauvegarde marche aussi en mode Édition, par `execute_luau` (vérifié le 2026-12-26). Open Cloud refuse le jeton du MCP. Écrire demande en plus l'autorisation MCP `universe-datastores.objects:update` (Studio, Paramètres de l'assistant, Autorisations MCP), à couper après usage (2026-12-26).
- Repartir de zéro à T-301 : les profils de test de l'ancien magasin ProfileStore (`SautEnLongueur_Profils`) ne sont pas repris.

## Classements (T-504, H-026)

- Quatre `OrderedDataStore`, clé `<UserId>` : `SautEnLongueur_ClassementRecord` (record, `Nombres.cleDistance` : centimètres puis logarithme), `SautEnLongueur_ClassementRevenu` (revenu par seconde, `Nombres.cleGrand` : log10(1 + revenu) × 10⁹), `SautEnLongueur_ClassementTemps` (secondes entières de jeu) et `SautEnLongueur_ClassementRobux` (Robux dépensés), ces deux-là depuis H-026. Un score n'y descend jamais (UpdateAsync). **Ne pas renommer ces magasins.**
- En Studio, les noms prennent le suffixe `_Studio` : les parties de test ont leurs propres classements.
- Écriture toutes les 2 min et au départ, lecture des dix premiers chaque minute (`Config/Classements`, service `Classements`).

## Tests (2026-12-02, T-301)

En Play dans la place partagée, sur une clé de test (`joueur_-9001`, supprimée ensuite) : nouveau profil, sauvegarde immédiate, sauvegarde finale (verrou retiré), retour (1500 pièces, Baskets et enclos niveau 3 retrouvés), verrou volé en cours de partie (rien d'écrit, joueur renvoyé), verrou récent d'un autre serveur au chargement (5 tentatives puis renvoi), verrou expiré repris, profil v99 en lecture seule (rien d'écrit, verrou rendu). Le changement de serveur et l'arrêt du serveur ont été testés en ligne dans le jeu terminé, avec le même code.

Puis dans la place partagée synchronisée, avec le vrai profil de KHALDI : pièces, record et puissance posés, Stop, Play : tout retrouvé (« quitter puis revenir conserve tout »).
