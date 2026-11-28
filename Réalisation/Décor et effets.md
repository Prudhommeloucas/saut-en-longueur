# Décor et effets

Ajoutés le 2026-11-11. Voir [[Projet]], [[Map]] et [[Scripts]].

## Décor

Tout est dans `Workspace.Map.Decor`, purement visuel (aucun script n'en dépend).

| Dossier | Contenu |
| --- | --- |
| `Sol` | Herbe sous toute la longueur du sable, bordures blanches du bac à sable |
| `Tribunes` | Gradins avec sièges colorés et toit, des deux côtés de la piste d'élan |
| `Drapeaux` | Un mât tous les 20 m le long du sable, côté opposé aux panneaux de distance |
| `Lampadaires` | Quatre lampadaires aux coins du spawn |
| `Gym` | Haltères, banc et plots dans les zones d'entraînement |
| `Arbres`, `ArbresPiste` | 26 arbres autour du spawn, 70 le long du sable |

Ambiance (service `Lighting`) : fin d'après-midi (16 h 12), brume légère, bloom, couleurs un peu plus saturées, rayons de soleil.

## Effets

| Effet | Déclencheur | Où c'est codé |
| --- | --- | --- |
| Étincelles sur les zones | Permanent | ParticleEmitter `Etincelles` dans chaque zone |
| « +1 » au-dessus de la tête | Gain de Puissance ou de Vitesse | `ClientSaut`, fonction `popup` |
| Traînée orange aux pieds | Chaussures possédées, joueur sur la piste | `JeuSaut`, `ajouterTrainee` et `activerTrainees` |
| Flammes, lueur et son du jetpack | Pendant la poussée | `JeuSaut`, `ajouterFlamme` et `activerJetpack` |
| Gerbe de sable et bruit d'impact | Atterrissage | effet `Sable` (T-111, voir plus bas) |
| Confettis et fanfare | Nouveau record | effet `Confettis` (T-111) |
| Son de pièces | Saut qui rapporte des pièces | `ClientSaut` |
| Champ de vision élargi | Vitesse élevée (de 70 à 100 maximum) | `ClientSaut`, valeurs `FOV_BASE` et `FOV_MAX` dans `Config` |

## Sons

Les identifiants sont dans `Config.SONS`. Trois viennent du Creator Store (gratuits), le quatrième est un son intégré à Roblox.

- Atterrissage : `9118767941` (Sand Impacts 3, ProSoundEffects)
- Pièces : `135483737426662` (Coin Collect)
- Record : `9067124098` (victory fanfare sfx+)
- Jetpack : `rbxasset://sounds/action_falling.ogg`, joué en boucle et accéléré. C'est un bruit de vent faute d'avoir trouvé un bon son de réacteur gratuit.

Les quatre se chargent bien en test dans Studio. À revérifier une fois le jeu publié : un son du Creator Store peut être retiré ou restreint.

## À faire

Le décor ci-dessus est provisoire : il sera remplacé par la place ronde et le voyage par paliers de [[Construction du monde 1]] (décidé le 2026-11-12).

Les listes complètes sont maintenant dans [[Modèles 3D]], [[Animations]] et [[Sons et musique]] ; les quatre sons ci-dessus sont repris dans [[Registre des sons]]. Rappel de ce qui manquait à l'origine :

- Animations de squat et de mollets (il faut créer ou trouver des animations).
- Un vrai son de réacteur pour le jetpack.
- Musique d'ambiance.
- Vrais modèles 3D à la place des formes simples (stands, machines de sport).

## Décor animé (2026-11-17)

Animé par le tag `DecorAnime` (T-117, voir [[Animations]] et [[Contrats]]), sans code propre à chaque objet :

| Objet | Type | Réglages |
| --- | --- | --- |
| Spirale du portail | Rotation | 20° par seconde, autour de son centre |
| Flamme de la vasque du panthéon | Pulsation | 1,5 fois par seconde, ± 8 %, depuis sa base |
| Anneau lumineux sous la statue du panthéon | Pulsation | 0,7 fois par seconde, ± 6 % |
| Roue des œufs | Rotation | 25° par seconde, autour de l'axe du cylindre |
| 25 drapeaux le long du bac | Balancement | 0,6 fois par seconde, ± 14°, autour du bord collé au mât (pivot réglé) |

## Effets du saut (T-111, 2026-11-24)

Ils remplacent la gerbe et les confettis que le service `Saut` fabriquait lui-même, qui ne se voyaient pas : `ParticleEmitter:Emit` appelé sur le serveur n'est pas transmis aux joueurs. Les effets sont construits dans Studio (`ReplicatedStorage.Assets.Effets`, script `assets/plans/effets_t111.luau`, textures intégrées à Roblox) et joués par `Shared/Util/Effets` ; le serveur envoie l'événement `Effet` et le contrôleur `Effets` les joue chez chaque joueur. Réglages dans `Config/Effets`.

| Effet | Déclencheur | Contenu |
| --- | --- | --- |
| `Sable` | Atterrissage (service `Saut`) | Grains, nuage de poussière, onde au sol ; échelle = vitesse d'arrivée / 60, entre 0,6 et 2,5 |
| `Confettis` | Nouveau record | Confettis carrés aux cinq couleurs du jeu qui tournoient, étoiles dorées ; avec la fanfare |
| `AppelParfait` | Appel jugé Parfait (échelle 1) ou Bon (0,4) | Anneau doré au sol, éclat d'étoiles, étincelles |
| `AuraDoree` | Saut rare en cours (attribut `SautRare`) | Paillettes dorées autour du joueur et lueur ; la traînée du corps passe à l'or (doré) ou au violet (légendaire) |
| `Trainee` | Sur la piste et en vol (avec les traînées des chaussures) | Traînée blanche à orange, de la tête aux hanches, pour tous les joueurs |

Testé dans la copie : saut réel (sable et confettis reçus), appel Parfait (éclat reçu), aura et traînée vues en course. Restent pour T-118 : piste dorée et ovation au saut rare, canons à confettis au saut parfait.

## Ville et collines (T-216, 2026-11-29)

Décor animé posé par `assets/plans/modeles_t216.luau` (tag `DecorAnime`) :

| Objet | Type | Réglages |
| --- | --- | --- |
| 4 voitures dans la tranchée de la route (X 1510 et 1530) | Navette (nouveau type) | 195 studs de part et d'autre du pont, 0,07 à 0,08 trajet par seconde (environ 30 studs/s) ; elles sortent d'un tunnel et entrent dans l'autre |
| 6 enseignes des immeubles du rang 1 | Balancement | 0,4 fois par seconde, ± 6°, autour de la potence |
| 4 cordes à linge (blocs) | Balancement | 0,35 fois par seconde, ± 10° |
| Rotors des 5 éoliennes | Rotation | 25° par seconde, autour du moyeu |
| 20 bannières (rouges au nord, bleues au sud) | Balancement | 0,3 fois par seconde, ± 10°, autour du mât |
| Lueur au pied des 6 statues | Pulsation | 0,5 fois par seconde, ± 6 % |
| Étoile du monument des 500 m | Rotation | 20° par seconde, face au joueur |

Points d'accroche pour T-118 : public des balcons (`Public`, `Rang` 67 à 83), lanceurs de l'arche des 400 m et du monument, statues (`StatueChampion`).
