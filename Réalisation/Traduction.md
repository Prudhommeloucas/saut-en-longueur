# Traduction

Jeu en français et en anglais dès la sortie ([[Vision]]), traduction automatique de Roblox pour les autres langues ([[Lancement]]). Tâche T-802 (P2).

## Le tableau

`assets/traduction/textes.csv`, au format d'une table de localisation de Roblox (`Key, Source, Context, Example, en`), langue source : **français**. 892 lignes au 2026-12-22 (titres et textes vides des panneaux de classement ajoutés à H-026. Pas de retour à la ligne dans un texte du tableau : git l'écrirait en CRLF sous Windows et le texte ne serait plus reconnu). Rojo l'envoie dans la place comme `LocalizationService.Textes` (`default.project.json`) : le modifier, c'est modifier la traduction du jeu.

- **Textes de `Config/Textes`** (avec une clé, la même que dans le code). Les `%s` et `%d` y deviennent `{1}`, `{2}`… (format de `Translator:FormatByKey`). Les textes faits seulement de chiffres et de signes (`%d / %d`, `$%s`, `MAX`, `???`, `x%s`, `%d min`…) n'y sont pas : ils restent tels quels dans toutes les langues.
- **Noms** (sans clé, reconnus par leur texte) : 180 animaux et secrets, 20 zones, 60 chaussures, 60 cages, 26 enclos, 7 mutations, 6 tailles, 7 raretés, passes et leurs descriptions, produits, sections de la boutique, nom du jeu (D-16).
- **Textes écrits en dur** dans les plans d'écrans et les contrôleurs (« ANNONCE DU SERVEUR », « PASSER », « SUPER ! »…), colonne Context « écrit en dur ». Les textes d'exemple des plans, remplacés par le code (« DÉSERT 2 », « Loucas a attrapé… »), n'y sont pas.
- **Formes en majuscules** (2026-12-21) : les écrans écrivent beaucoup de noms en capitales (« BASKETS », « PHÉNIX », « DÉSERT », « FLAMME × 5 », « PLAINE 1 »). Chaque nom a sa ligne en majuscules accentuées (`Style.majuscules`), et aussi avec les accents laissés en minuscules quand le code utilise `string.upper` (« DéSERT ») ou un identifiant (« DORE »).
- Les anciens noms des animaux renommés par T-410 (migration v4) ont été retirés le 2026-12-21.

## Vocabulaire choisi

Enclos *plot*, places *slots*, sac à dos *backpack*, aire de saut *runway*, puissance *Power*, sueur *sweat* ([[Entraînement]]), cage *rack*, disques *plates*, saut chanceux *Lucky Jump*, chance du serveur *Server Luck*, marchand *merchant*, porter / portée *EQUIP* / *EQUIPPED*, récupérer *CLAIM*, gardé (sous cadenas) *LOCKED*. Choix de Loucas à la relecture du 2026-12-17 : *plot* (plutôt que *pen*), *runway*, *Power*, *rack*, *Wedding Cake Golem*, *Candyland*, *Royal Golden Eagle*. Raretés : Common, Uncommon, Rare, Epic, Legendary, Mythic, Secret. Mutations : Golden, Crystal, Emerald, Flame, Lightning, Diamond, Galaxy. Tailles : Big, Huge, Giant, Colossal, Titan. Abréviations des nombres inchangées (D-30).

## Comment le jeu traduit (branché le 2026-12-21)

- **Sans code** : Roblox traduit tout `TextLabel` ou `TextButton` (AutoLocalize, actif par défaut) dont le texte correspond à une ligne. Une ligne à paramètres reconnaît aussi les textes formés par `string.format` : « Il te manque $1,2K pour Baskets » devient « You need $1,2K more for Sneakers ». Le code n'a donc pas changé : `Config/Textes` et les messages du serveur restent en français, et la traduction se fait à l'affichage, chez le joueur.
- **`{n:translate}`** : un paramètre qui est un nom (chaussure, cage, enclos, zone, animal, passe) est traduit lui aussi s'il a sa ligne dans le tableau. Un nom en plusieurs morceaux (« Cerf Galaxie Titan ») ne l'est pas. Un paramètre qui est lui-même une phrase à paramètres ne l'est pas non plus : « Merci ! +3 sauts chanceux » donne « Thanks! +3 sauts chanceux ».
- **Nom complet d'un animal** : `Util/Traduction.nomAnimal(espece, mutation, taille)` traduit chaque mot et le place dans l'ordre de la langue (« Titan Galaxy Deer »). Branché dans l'annonce de capture et la révélation (T-502, 2026-12-26), essayé en anglais dans une copie.
- **Ajouter un texte** : toute phrase nouvelle d'un écran ou de `Config/Textes` s'ajoute au tableau (source française et anglais), sinon elle reste en français. Les textes identiques dans les deux langues (MAX, INDEX, JUNGLE) n'ont pas besoin de ligne.
- **Essayer** : dans sa copie, mettre les valeurs `en` dans la colonne `fr` d'une table de test, cloner les écrans, puis lire `LocalizedText`. La langue forcée de Studio (`ForcePlayModeRobloxLocaleId`) n'a pas marché. Essai du 2026-12-21 : 480 textes des écrans traduits ; il ne reste que ceux qui s'écrivent pareil dans les deux langues.

## Reste

- **Creator Hub** (vérifié le 2026-12-21) : langue source français, 18 langues ouvertes, traduction automatique active pour chacune (textes et produits, informations de l'expérience) ; capture automatique des textes et affichage des traductions actifs. Rien à faire ; quota mensuel de traduction automatique : 45 k / 550 k utilisés.
- Messages d'expulsion (`player:Kick`) : affichés par Roblox, probablement pas traduits.
- Relecture : le vocabulaire et les noms douteux ont été validés par Loucas (2026-12-17). Les traductions directes (animaux courants, chaussures, cages) n'ont pas été relues ligne à ligne.
