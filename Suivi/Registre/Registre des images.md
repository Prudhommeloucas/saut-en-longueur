# Registre des images

Une image par ligne, dès qu'elle est publiée. Voir [[Images]].

| Identifiant | Asset | Fichier source | État |
| --- | --- | --- | --- |
| `piece`, `puissance` | | `assets/images/icones/` (SVG dans `source/`, PNG par `source/icones.sh`) | dessinée, à importer |
| `boutique`, `reglages`, `fermer`, `valider`, `verrou`, `cadeau`, `inviter`, `code`, `robux`, `calendrier`, `quetes`, `classements`, `roue` | | idem | dessinée, à importer |
| `boost_chance`, `boost_pieces`, `vent_favorable` | | idem | dessinée, à garder pour plus tard |
| `gemme`, `medaille`, `vitesse`, `aero`, `compagnons`, `categorie`, `mondes`, `boost_entrainement` | | idem | dessinée, propre à l'ancien jeu |
| `cadre_Commun`, `cadre_Rare`, `cadre_Epique`, `cadre_Legendaire`, `cadre_Mythique` | | `assets/images/interface/cadres_rarete/` (script `t306_cadres.py`) | fait ; manquent `Peu commun` et `Secret` |
| `damier` (64 × 64, cases blanches sur fond transparent, teinté par `Texture.Color3`) | `rbxassetid://105654849423777` (envoyé par P1 le 2026-12-01) | `assets/images/textures/damier.png` (script `damier.py`) | importée, sert à tous les sols et murs de la map (T-202) |
| `studs` (64 × 64 pour 1 stud, plot en relief en lumière et ombre semi-transparentes) | `rbxassetid://100845503400947` (envoyé par P1 le 2026-12-02) | `assets/images/textures/studs.png` (script `studs.py`) | importée, posée sur toutes les faces en damier de la map (T-202) |
| `hud_index`, `hud_boutique`, `hud_animaux`, `hud_force`, `hud_regler`, `hud_argent` (style emoji, 1024 × 1024) | `rbxassetid://91365432894043`, `108481953996603`, `74024445208670`, `126766074706453`, `127376961814172`, `136840655316678` (envoyées par P1 le 2026-12-03) | `assets/images/icones/hud/` (générées par Higgsfield, GPT Image 2.6) | importées, dans `HudPrincipal` |
| `hud_zones`, `hud_limites`, `hud_coffre` (style emoji, 1024 × 1024 : globe, étoile au sablier, coffre) | `rbxassetid://73758565785171`, `130735086234543`, `129483331568809` (envoyées par P1 le 2026-12-03) | `assets/images/icones/hud/zones.png`, `limites.png`, `coffre.png` (générées par Higgsfield, GPT Image 2.6) | importées, dans `EcranIndex` |
| `hud_chance`, `hud_cadeau`, `hud_saut_auto`, `hud_enclos`, `hud_repos` (style emoji, 1024 × 1024 : trèfle, cadeau, basket à ressort, clôture, lune) | `rbxassetid://83981667286785`, `78877944133702`, `101150828758335`, `89087075470633`, `80481641163005` (envoyées par P1 le 2026-12-03) | `assets/images/icones/hud/chance.png`, `cadeau.png`, `saut_auto.png`, `enclos.png`, `repos.png` (générées par Higgsfield, GPT Image 2.6) | importées, dans `EcranBoutique` et `Config/Boutique` |
| `projecteur` (512 × 512, dix faisceaux blancs sur fond transparent, fins au centre et plus larges en s'effaçant) | `rbxassetid://94315468047336` (envoyée par P1 le 2026-12-04 ; remplace `108532192649722`, à huit faisceaux, et `127452050820639`, trop pâle) | `assets/images/interface/projecteur/projecteur.png` (script `projecteur.py`) | importée, tourne derrière les icônes de `EcranBoutique` (`Lumiere`) |
| Icônes des passes et produits (26, 512 × 512) | sur le Creator Hub | `assets/images/vitrine/` (script `source/vitrine.sh`) | envoyées avec les anciens noms, à refaire au renommage (T-703) |

États : `dessinée`, `à importer`, `importée`, `validée`. Les icônes et les cadres viennent de l'ancien jeu (T-211 et T-306 de Loucas, [[Ancien jeu]]). Leur style suivra celui des écrans (T-501).
