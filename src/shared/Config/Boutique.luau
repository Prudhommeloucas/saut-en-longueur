-- Boutique en Robux (écran EcranBoutique) : lots et passes, dans l'ordre de l'écran. Voir Conception/Monétisation.md.
-- Chaque lot donne la clé de son produit (Config/Produits : numéro Roblox, contenu, prix de départ), chaque passe sa
-- clé de Config/Passes. L'écran affiche le prix lu sur Roblox ; celui d'ici ou de Produits sert si Roblox ne répond pas.
local Boutique = {}

-- Images (Registre des images)
Boutique.ICONES = {
	Argent = "rbxassetid://136840655316678",
	ArgentX2 = "rbxassetid://79164232715182",
	Puissance = "rbxassetid://126766074706453",
	SquatsX2 = "rbxassetid://78004064855262",
	Chance = "rbxassetid://83981667286785",
	SautAuto = "rbxassetid://101150828758335",
	Enclos = "rbxassetid://89087075470633",
	Repos = "rbxassetid://80481641163005",
	ChanceServeur = "rbxassetid://110991122491770",
}

-- Une section par famille de lots : titre, genre (Config/Produits), deux couleurs du dégradé des cartes, icône, puis
-- les lots (clé du produit, étiquette facultative). La carte affiche la valeur du lot pour ce joueur, pas une durée
-- (Conception/Monétisation.md). Les genres de Produits.TIRAGE sont cachés là où les tirages payants sont interdits.
Boutique.LOTS = {
	{
		titre = "Lots d'argent",
		genre = "argent",
		couleurs = { "00E339", "00A52E" },
		icone = "Argent",
		lots = {
			{ produit = "Argent15" },
			{ produit = "Argent45", etiquette = "Populaire" },
			{ produit = "Argent90" },
			{ produit = "Argent300", etiquette = "Meilleur prix" },
		},
	},
	{
		titre = "Lots de puissance",
		genre = "sueur",
		couleurs = { "FFB700", "FF7D00" },
		icone = "Puissance",
		lots = {
			{ produit = "Sueur30" },
			{ produit = "Sueur90", etiquette = "Populaire" },
			{ produit = "Sueur240", etiquette = "Meilleur prix" },
		},
	},
	{
		titre = "Sauts chanceux",
		genre = "sauts",
		couleurs = { "944FFF", "4C00D6" },
		icone = "Chance",
		lots = {
			{ produit = "SautsChanceux3" },
			{ produit = "SautsChanceux10", etiquette = "Populaire" },
			{ produit = "SautsChanceux35" },
			{ produit = "SautsChanceux60", etiquette = "Meilleur prix" },
		},
	},
	{
		titre = "Chance du serveur",
		genre = "serveur",
		couleurs = { "00A8FF", "005EE0" },
		icone = "ChanceServeur",
		lots = {
			{ produit = "ChanceServeur2" },
			{ produit = "ChanceServeur4" },
			{ produit = "ChanceServeur8" },
			{ produit = "ChanceServeur16" },
		},
	},
}

-- Passes : clé de Config/Passes, nom, description, icône, deux couleurs du dégradé, prix en Robux
Boutique.PASSES = {
	{
		cle = "Pieces",
		nom = "Argent × 2",
		description = "Double les revenus de ton enclos",
		icone = "ArgentX2",
		couleurs = { "00A8FF", "005EE0" },
		prix = 99,
	},
	{
		cle = "Squats",
		nom = "Squats × 2",
		description = "Double la sueur de chaque squat",
		icone = "SquatsX2",
		couleurs = { "944FFF", "4C00D6" },
		prix = 149,
	},
	{
		cle = "SautAuto",
		nom = "Saut automatique",
		description = "Enchaîne les sauts, jauge à 90 %",
		icone = "SautAuto",
		couleurs = { "FF4D4D", "E50007" },
		prix = 199,
	},
	{
		cle = "Chance",
		nom = "Chance × 2",
		description = "Double les chances de mutation et de taille",
		icone = "Chance",
		couleurs = { "00E339", "00A52E" },
		prix = 299,
	},
	{
		cle = "GrandEnclos",
		nom = "Grand enclos",
		description = "10 places de plus dans ton enclos",
		icone = "Enclos",
		couleurs = { "FFB700", "FF7D00" },
		prix = 149,
	},
	{
		cle = "Repos",
		nom = "Repos prolongé",
		description = "Revenus hors ligne jusqu'à 12 h",
		icone = "Repos",
		couleurs = { "3752FF", "030AB0" },
		prix = 99,
	},
}

return Boutique
