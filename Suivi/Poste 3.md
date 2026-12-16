# Poste 3

Journal du Poste 3. Seul ce poste modifie ce fichier. Les tâches se choisissent et se cochent dans [[Tâches]], après réservation ([[Travailler à plusieurs]]).

Titulaire : Mathieu

Envies : tout (code, monde et 3D, interface, son, image) — Claude s'en sert pour proposer des tâches, sans limiter le choix

## Journal

Une ligne par session : date, tâche, ce qui a été fait, ce qui reste.
- 2026-11-23 — Poste configuré (`CLAUDE.local.md`, réglages git, dépôt à jour). Présents : git, Obsidian, Roblox Studio, Blender, MCP Roblox Studio et Blender branchés. Reste pour T-003 : installer Rokit puis `rokit install`, `wally install` et `rojo plugin install` ; MCP Blender avec son serveur démarré (unité 1 = 1 stud) ; vérifier l'envoi (`git push`) depuis un terminal Windows.
- 2026-11-23 — Place partagée du groupe OGC Studio ouverte dans Studio (n° 72697603408670) ; MCP Roblox Studio essayé (Workspace listé).
- 2026-12-15 — Fin de l'installation (T-003) : Rokit 1.2.0 (`%USERPROFILE%\.rokit\bin` dans le PATH), `rokit install` (Rojo 7.7.1, Selene 0.32.0, StyLua 2.6.0, Wally 0.3.2), `wally install` (aucune dépendance déclarée, rien téléchargé), `rojo plugin install` (plugin dans Studio), envoi git vérifié (`git push --dry-run` accepté). Note : `rokit trust` veut la forme `auteur/outil` ; `rokit install --no-trust-check` suffit. Reste : MCP Blender avec son serveur démarré.
- 2026-12-15 — T-501 terminée : style des écrans refait, piste « Jackpot » (tycoon brillant, boutons à studs, Gotham Black, icônes 3D du jeu, animations) choisie parmi cinq pistes et validée par l'équipe (D-57). Planche Claude Design https://claude.ai/artifact/Ex1QPvZ2AVYcapkvszxvfc : 13 écrans en téléphone, HUD, Vente et Chaussures en tablette, PC et console, fonds des vingt mondes. Style écrit dans [[HUD]]. Reste : refaire les écrans dans Studio (T-502), dont les Chaussures avec onglets de zones et flèches (défilement vers la droite).
- 2026-12-16 — T-502 (en cours) : place partagée synchronisée (Style et Chaussures copiés par le MCP, tailles identiques au dépôt ; le bouton Connect de Rojo ne répond pas aux clics) et plan `hud_principal.luau` lancé : HUD principal et barre du sac en style Jackpot. Partie de test sans erreur nouvelle.
- 2026-12-16 — T-502 (en cours) : animations du HUD (icônes qui flottent, balayage de la Boutique, « +$ » qui s'envolent, pastille rouge qui bat sur Animaux) essayées dans la copie, envoyées et posées dans la place partagée (contrôleur `HudPrincipal` copié par le MCP) ; partie de test sans erreur.
- 2026-12-16 — T-502 (en cours) : HUD, barre du sac et Chaussures refaits à l'identique des maquettes 1 et 8 de la planche (mesures du CSS, dégradés à trois teintes, animations aux mêmes rythmes) ; essayés dans la copie, sans erreur nouvelle.
- 2026-12-16 — T-502 (en cours) : HUD, sac et Chaussures « à l'identique de la planche » posés dans la place partagée (scripts copiés par le MCP, tailles identiques au dépôt ; plan `hud_principal.luau` lancé) ; partie de test sans erreur nouvelle.
- 2026-12-16 — T-502 (en cours) : écrans Animaux et Index refaits à l'identique des maquettes 6 et 9 de la planche (plans et contrôleurs ; `Style.balayer` ajouté) ; essayés dans la copie avec des animaux et un index factices, sans erreur nouvelle.
- 2026-12-16 — T-502 : écrans Animaux et Index posés dans la place partagée (scripts identiques au dépôt, plans relancés) ; essayés avec une vraie sauvegarde, sans erreur nouvelle.
- 2026-12-16 — T-502 (en cours) : écran Vente refait à l'identique de la maquette 7 (plan, contrôleur ; teinte des cartes partagée avec Animaux, « SÛR ? » en orange) ; essayé dans la copie avec des animaux factices.
- 2026-12-16 — T-502 (en cours) : écran Hors ligne refait à l'identique de la maquette 11 (pluie de pièces, rayons, battement du montant) ; essayé dans la copie avec un retour factice.
- 2026-12-16 — T-502 (en cours) : panneau Puissance refait à l'identique de la maquette 5 ; essayé dans la copie (ouverture par Regler, valeur, pastille de zone).
- 2026-12-16 — T-502 (en cours) : écran Révélation habillé comme la maquette 12 (police Jackpot, « 1 sur N », carte et « PASSER ») ; essayé dans la copie par un vrai saut, sans erreur.
- 2026-12-16 — T-502 (en cours) : jauge du saut, HUD du squat (barre, ARRÊTER, badge de série) et HUD du vol (distance, bannière de zone) habillés comme les maquettes 2, 4 et 3 ; essayés dans la copie (squat réel, vrai saut, bannière affichée), sans erreur.
- 2026-12-16 — T-502 (en cours) : annonce au serveur habillée comme la maquette 13 ; essayée dans la copie (annonce envoyée du serveur), sans erreur.
- 2026-12-16 — T-502 (en cours) : Vente, Hors ligne, Puissance, Révélation, Jauge, Squat, Vol et Annonce posés dans la place partagée (11 scripts corrigés aux tailles exactes du dépôt, 5 plans relancés), partie de test sans erreur nouvelle, place enregistrée (version 440).
- 2026-12-16 — T-502 : retours corrigés : Index réduit (0,85), crampons des Chaussures fluides (caméra qui tourne), saut sans à-coups (couloir préchargé par le serveur, `StreamOutBehavior = LowMemory`, 10 000 → 1 100 pièces reçues en vol). Essayé dans la copie. Posé dans la place partagée (scripts corrigés aux tailles exactes, `StreamOutBehavior = LowMemory`, partie sans erreur nouvelle, version 441).
- 2026-12-16 — T-502 : illustrations des 20 mondes dans l'Index (découpées des planches de Mathieu, publiées, liste `VIGNETTES` d'`EcranIndex`, plan `ecran_index.luau` : `Biome.Image` et `Ombre`). Essayé dans la copie. Posé dans la place partagée (version 442).
- 2026-12-16 — T-502 : tuiles du HUD (Index, Boutique, Animaux) et icônes Force et Argent remplacées par celles de Mathieu ; bouton de test « FORCE +1000 » retiré (contrôleur `Triche` plus lancé). Essayé dans la copie. Posé dans la place partagée (version 443).
- 2026-12-16 — T-502 : « BOOST ! » du vol à droite et plus petit (il cachait le milieu de l'écran), traits noirs de la jauge du saut remis. Essayé dans la copie. Posé dans la place partagée (version 444).
