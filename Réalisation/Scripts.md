# Scripts

> **Code hérité de l'ancien jeu (saut en longueur avec stade et compagnons).** Cette note décrit ce que fait le code resté dans `src/`. Trié à T-300 (2026-12-01) : `Anneaux`, `Paliers`, `Recompenses`, `Cadeau`, `TableauQuetes`, `BoutiqueProvisoire` et l'événement `AnneauTraverse` ont été retirés ; ce qui en est dit plus bas ne vaut plus. Le sort proposé pour chaque module est dans [[Architecture du code]]. Les liens vers les notes de l'ancien jeu ne mènent plus nulle part : ces notes sont gardées sous l'étiquette git `ancien-jeu` ([[Ancien jeu]]).

Où se trouve le code aujourd'hui, et ce qu'il fait. Voir [[Projet]] et, pour les règles, [[Architecture du code]].

Tout le code vit dans `src/` et Rojo l'envoie dans Studio (`default.project.json`, projet partiel : la map, `Assets` et `Remotes` ne sont jamais touchés). Ne jamais modifier un script dans Studio. Migration dans le dépôt : T-004 ; découpage en modules : T-005 (2026-11-15), sans changement de comportement.

## Organisation

| Dépôt | Dans Studio | Contenu |
| --- | --- | --- |
| `src/shared/Config/` | `ReplicatedStorage.Shared.Config` | Une table par sujet : `Saut` (jauge, élan, vol, T-303), `Stats` (entraînement, formules de l'ancienne piste), `Equipement` (objets de la boutique), `Sons`, `Camera`, `Textes` (tous les textes affichés) |
| `src/shared/Remotes.luau` | `ReplicatedStorage.Shared.Remotes` | Liste unique des événements réseau ; le serveur les crée dans `ReplicatedStorage.Remotes`, le client les attend |
| `src/server/init.server.luau` | `ServerScriptService.Server` | Démarre les services dans l'ordre |
| `src/shared/Util/Apparence.luau` | `Shared.Util.Apparence` | `appliquerVersion(modele, version)` : couleurs, matière et médaille des versions Argent et Or |
| `src/server/Services/` | `Server.Services` | `Donnees` (chargement, leaderstats, attributs, sauvegarde), `Personnage` (réglage à l'apparition, chaussures portées, traînées), `Index` (album, pages, gemmes et chance), `Compagnons` (inventaire, équipe, bonus, expérience, fusion), `Oeufs` (achat, tirage, éclosion, prompt « Ouvrir » sur chaque `Incubateur` tagué du Workspace, `PolicyService`), `Entrainement` (zones, × Coachs), `Saut` (T-303 : distance et point d'atterrissage, traînées, gerbe, retour au spawn, voir [[Saut]]), `Boutique` (stands) |
| `src/client/init.client.luau` | `StarterPlayerScripts.Client` | Démarre les contrôleurs |
| `src/client/Controleurs/` | `Client.Controleurs` | `Audio` (son des pièces), `Hud` (messages `Notif` et « +1 » d'entraînement, écran provisoire `HudMessages`), `JaugeSaut`, `PanneauPuissance` et `Saut` (mode saut, T-303, voir [[Saut]]), `Compagnons` (affiche les compagnons équipés de chaque joueur, qui suivent en bondissant et sautent avec lui ; dossier local `Workspace.CompagnonsVisibles`) |

Chaque module expose `demarrer()` ; les autres fonctions publiques : `Donnees.estCharge(player)`, `Donnees.donnees(player)` (profil à modifier directement), `Donnees.auChargement(fn)`, `Compagnons.ajouter(player, espece, version?)`, `.retirer`, `.equiper(player, uid, oui)`, `.equiperMeilleurs`, `.multiplicateur(player, role)`, `.gagnerExperience`, `.inventairePlein`, côté joueur `Compagnons.etat()`, `Personnage.equiperVisuels(player)`, `Personnage.majTrainees(player, char, actives)`, `Saut.distanceDe(player)`, `Map.atterrissage(distance)`, `Map.pointRetour()`, `Audio.pieces()`.

Les valeurs de rebirth et de pets (cubes de couleur) de l'ancien `Config` n'étaient branchées nulle part : supprimées à T-005 (historique git). Les vraies viendront avec [[Compagnons]] et [[Rebirth et talents]].

## Événements réseau (`Remotes.luau`)

- Saut (T-303) : `LancerSaut`, `SautDepart`, `ChoisirPuissance`, voir [[Contrats]]. L'ancien saut (appel, réception, jetpack, sauts rares, `SautResultat`) a été retiré le 2026-12-03.
- `Notif`, serveur vers joueur : message de la boutique.
- `CompagnonsEtat`, serveur vers joueur : inventaire complet (`liste`, `equipes`, `emplacements`, `inventaireMax`), à chaque changement.
- `EquiperCompagnon` (uid, oui/non) et `EquiperMeilleurs`, joueur vers serveur : vérifiés et limités à une demande toutes les 0,2 s.
- `OuvrirOeuf` (oeufId), joueur vers serveur, une demande toutes les 0,5 s ; `ResultatOeuf` ({oeuf, espece, version, uid, nouveau}), serveur vers joueur, pour l'animation d'éclosion (T-305).
- `Fusionner` (espece, version), joueur vers serveur ; `IndexEtat` ({trouves, pages, chance}), serveur vers joueur.

Attributs du Player ajoutés : `Gemmes` (recopié dans la sauvegarde), `TiragesPayantsInterdits`. Sauvegarde : `gemmes`, `index`, `oeufsOuverts`, `compagnons`.

Attribut `Equipe` sur chaque Player (« espece:version,… ») : les compagnons équipés, lus par tous les clients pour les afficher.

- `Effet`, serveur vers tous les joueurs (T-111) : nom d'un effet d'`Assets.Effets`, position, échelle ; le contrôleur `Effets` le joue chez chacun (`ParticleEmitter:Emit` appelé sur le serveur ne se voit pas chez les joueurs).

Les effets visuels et les sons sont décrits dans [[Décor et effets]].

## Données d'un joueur

- `leaderstats` : `Argent` (dollars, D-34) et `Record (m)`.
- Attributs sur le Player : `Puissance`, `Vitesse`, `Record` ; depuis T-203 (2026-11-22), `Chaussures`, `Propulseur`, `Tenue` (identifiant de l'objet porté) et `<Famille>Niveau` remplacent les anciens booléens `Chaussures` et `Jetpack` ([[Équipement]]).
- **Sauvegarde** : service `Donnees`, repris du jeu terminé à T-301 (2026-12-02), voir [[Sauvegarde]]. Les autres services ne touchent pas au profil pour les pièces, le record et les stats : ils changent les leaderstats et les attributs, et `Donnees` les recopie dans le profil à chaque changement. ProfileStore (T-006) n'est plus utilisé.
- Testé le 2026-11-15 sur la place du groupe (Studio, accès API activé) : pièces, record, Puissance et chaussures retrouvés après avoir quitté puis relancé. Le profil de Loucas2103 garde ces valeurs de test.

## Points à connaître

- La map est encore lue par ses noms (`Map.Sable`, `Map.Entrainement.ZoneSquat`, `Map.Boutique.Stand<objet>`) : T-008 passera aux tags.
- La distance du saut est décidée par le serveur (puissance choisie) ; le client ne fait que jouer le vol jusqu'au point donné.
- La sauvegarde utilise le DataStore `SautEnLongueur_v1`. Si le chargement échoue, le joueur n'est pas sauvegardé, pour ne pas écraser ses données.
