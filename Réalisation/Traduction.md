# Traduction

Jeu en français et en anglais dès la sortie ([[Vision]]), traduction automatique de Roblox pour les autres langues ([[Lancement]]). Tâche T-802 (P2).

## Le tableau

`assets/traduction/textes.csv`, au format d'import d'une table de localisation de Roblox (`Key, Source, Context, Example, en`), langue source : **français**. 526 lignes (relevé du 2026-12-17) :

- **Textes de `Config/Textes`** (avec une clé, la même que dans le code). Les `%s` et `%d` y deviennent `{1}`, `{2}`… (format de `Translator:FormatByKey`). Les textes faits seulement de chiffres et de signes (`%d / %d`, `$%s`, `MAX`, `???`, `x%s`, `%d min`…) n'y sont pas : ils restent tels quels dans toutes les langues.
- **Noms** (sans clé, reconnus par leur texte) : 180 animaux et secrets, 20 zones, 60 chaussures, 60 cages, 26 enclos, 7 mutations, 6 tailles, 7 raretés, passes et leurs descriptions, produits, sections de la boutique, nom du jeu (D-16).
- **Textes écrits en dur** dans les plans d'écrans et les contrôleurs (« ANNONCE DU SERVEUR », « PASSER », « SUPER ! »…), colonne Context « écrit en dur ». Les textes d'exemple des plans, remplacés par le code (« DÉSERT 2 », « Loucas a attrapé… »), n'y sont pas.
- **Noms à venir de T-410** (P1) : les douze animaux des zones 12 à 20 qui seront renommés à leur pose ont leurs deux noms, l'actuel et le futur (Context « devient… » et « nom à venir »). Retirer les anciens une fois la migration v4 faite.

## Vocabulaire choisi

Enclos *plot*, places *slots*, sac à dos *backpack*, aire de saut *runway*, puissance *Power*, sueur *sweat* ([[Entraînement]]), cage *rack*, disques *plates*, saut chanceux *Lucky Jump*, chance du serveur *Server Luck*, marchand *merchant*, porter / portée *EQUIP* / *EQUIPPED*, récupérer *CLAIM*, gardé (sous cadenas) *LOCKED*. Choix de Loucas à la relecture du 2026-12-17 : *plot* (plutôt que *pen*), *runway*, *Power*, *rack*, *Wedding Cake Golem*, *Candyland*, *Royal Golden Eagle*. Raretés : Common, Uncommon, Rare, Epic, Legendary, Mythic, Secret. Mutations : Golden, Crystal, Emerald, Flame, Lightning, Diamond, Galaxy. Tailles : Big, Huge, Giant, Colossal, Titan. Abréviations des nombres inchangées (D-30).

## À faire au branchement (après T-801)

- Dans Studio : langue source du jeu en français, import du CSV dans la table de localisation du jeu (Creator Hub), traduction automatique activée pour les autres langues.
- Code : `Config/Textes` lu par un traducteur (`LocalizationService:GetTranslatorForPlayerAsync`, `FormatByKey`) plutôt que `string.format` ; le serveur envoie des clés et des valeurs, pas des phrases (messages `Notif`, annonces). Les noms passent par le même traducteur.
- **Ordre des mots** : « Cerf Galaxie Titan » (annonce, révélation, cartes) se dit « Titan Galaxy Deer » en anglais ; l'assemblage du nom de l'animal doit suivre la langue.
- Les écrans de P3 : vérifier que les textes écrits en dur sont bien remplacés (traduction automatique des `TextLabel` ou clé dans le plan).
- Incohérence à trancher : le même passe s'appelle « Pièces × 2 » dans `Config/Passes` et « Argent × 2 » dans `Config/Boutique` (les deux sont dans le tableau).
- Relecture : vocabulaire et noms douteux validés par Loucas (2026-12-17) ; les traductions directes (animaux courants, chaussures, cages) n'ont pas été relues ligne à ligne. T-802 close après le branchement.
