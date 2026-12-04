-- Boutique en Robux (écran EcranBoutique) : lots et passes, dans l'ordre de l'écran. Voir Conception/Monétisation.md.
-- Prix de départ de la note ; à la mise en vente (T-701, T-702), le prix affiché devra venir de Roblox
-- (MarketplaceService), et chaque offre recevra le numéro de son produit ou de son passe ([[Registre des produits]]).
-- Les œufs payants et la chance du serveur ne sont pas encore là (pas conçus).
local Boutique = {}

-- Images (Registre des images)
Boutique.ICONES = {
	Argent = "rbxassetid://136840655316678",
	Puissance = "rbxassetid://126766074706453",
	Chance = "rbxassetid://83981667286785",
	SautAuto = "rbxassetid://101150828758335",
	Enclos = "rbxassetid://89087075470633",
	Repos = "rbxassetid://80481641163005",
}

-- Une section par famille de lots : titre, deux couleurs du dégradé des cartes, icône, nature de la valeur, puis les
-- lots (prix en Robux, étiquette facultative). La carte affiche la valeur du lot pour ce joueur, pas une durée :
--   Argent : revenus de l'enclos pendant `secondes`, au moins le prix de la prochaine paire de chaussures par quart
--   d'heure ; Puissance : niveaux de squat gagnés en `secondes` avec la cage du joueur, au rythme d'un joueur qui
--   touche les pastilles ; Sauts : `sauts` sauts chanceux (Conception/Monétisation.md).
Boutique.LOTS = {
	{
		titre = "Lots d'argent",
		valeur = "Argent",
		couleurs = { "00E339", "00A52E" },
		icone = "Argent",
		lots = {
			{ secondes = 15 * 60, prix = 24 },
			{ secondes = 45 * 60, prix = 59, etiquette = "Populaire" },
			{ secondes = 90 * 60, prix = 79 },
			{ secondes = 5 * 3600, prix = 199, etiquette = "Meilleur prix" },
		},
	},
	{
		titre = "Lots de puissance",
		valeur = "Puissance",
		couleurs = { "FFB700", "FF7D00" },
		icone = "Puissance",
		lots = {
			{ secondes = 30 * 60, prix = 39 },
			{ secondes = 90 * 60, prix = 99, etiquette = "Populaire" },
			{ secondes = 4 * 3600, prix = 179, etiquette = "Meilleur prix" },
		},
	},
	{
		titre = "Sauts chanceux",
		valeur = "Sauts",
		couleurs = { "944FFF", "4C00D6" },
		icone = "Chance",
		lots = {
			{ sauts = 3, prix = 27 },
			{ sauts = 10, prix = 69, etiquette = "Populaire" },
			{ sauts = 35, prix = 299 },
			{ sauts = 60, prix = 499, etiquette = "Meilleur prix" },
		},
	},
}

-- Lots d'argent : durée qui vaut au moins le prix de la prochaine paire de chaussures
Boutique.SECONDES_MINIMUM_CHAUSSURES = 15 * 60

-- Passes : nom, description, icône, deux couleurs du dégradé, prix en Robux
Boutique.PASSES = {
	{
		nom = "Argent × 2",
		description = "Double les revenus de ton enclos",
		icone = "Argent",
		couleurs = { "00A8FF", "005EE0" },
		prix = 99,
	},
	{
		nom = "Squats × 2",
		description = "Double la sueur de chaque squat",
		icone = "Puissance",
		couleurs = { "944FFF", "4C00D6" },
		prix = 149,
	},
	{
		nom = "Saut automatique",
		description = "Enchaîne les sauts, jauge à 90 %",
		icone = "SautAuto",
		couleurs = { "FF4D4D", "E50007" },
		prix = 199,
	},
	{
		nom = "Chance × 2",
		description = "Double les chances de mutation et de taille",
		icone = "Chance",
		couleurs = { "00E339", "00A52E" },
		prix = 299,
	},
	{
		nom = "Grand enclos",
		description = "10 places de plus dans ton enclos",
		icone = "Enclos",
		couleurs = { "FFB700", "FF7D00" },
		prix = 149,
	},
	{
		nom = "Repos prolongé",
		description = "Revenus hors ligne jusqu'à 12 h",
		icone = "Repos",
		couleurs = { "3752FF", "030AB0" },
		prix = 99,
	},
}

return Boutique
