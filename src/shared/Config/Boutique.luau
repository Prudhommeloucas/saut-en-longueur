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

-- Une section par famille de lots : titre, deux couleurs du dégradé des cartes, icône, puis les lots
-- (texte sous l'icône, prix en Robux, étiquette facultative)
Boutique.LOTS = {
	{
		titre = "Lots d'argent",
		couleurs = { "5BE37D", "1E9E4A" },
		icone = "Argent",
		lots = {
			{ texte = "15 min de revenus", prix = 24 },
			{ texte = "45 min de revenus", prix = 59, etiquette = "Populaire" },
			{ texte = "1 h 30 de revenus", prix = 79 },
			{ texte = "5 h de revenus", prix = 199, etiquette = "Meilleur prix" },
		},
	},
	{
		titre = "Lots de puissance",
		couleurs = { "FFC83D", "FF8A1A" },
		icone = "Puissance",
		lots = {
			{ texte = "30 min de squat", prix = 39 },
			{ texte = "1 h 30 de squat", prix = 99, etiquette = "Populaire" },
			{ texte = "4 h de squat", prix = 179, etiquette = "Meilleur prix" },
		},
	},
	{
		titre = "Sauts chanceux",
		couleurs = { "B98CFF", "6A2FD6" },
		icone = "Chance",
		lots = {
			{ texte = "+3 sauts", prix = 27 },
			{ texte = "+10 sauts", prix = 69, etiquette = "Populaire" },
			{ texte = "+35 sauts", prix = 299 },
			{ texte = "+60 sauts", prix = 499, etiquette = "Meilleur prix" },
		},
	},
}

-- Passes : nom, description, icône, deux couleurs du dégradé, prix en Robux
Boutique.PASSES = {
	{
		nom = "Argent × 2",
		description = "Double les revenus de ton enclos",
		icone = "Argent",
		couleurs = { "4FC3FF", "1E6FE0" },
		prix = 99,
	},
	{
		nom = "Squats × 2",
		description = "Double la sueur de chaque squat",
		icone = "Puissance",
		couleurs = { "B98CFF", "6A2FD6" },
		prix = 149,
	},
	{
		nom = "Saut automatique",
		description = "Enchaîne les sauts, jauge à 90 %",
		icone = "SautAuto",
		couleurs = { "FF8A8A", "E5484D" },
		prix = 199,
	},
	{
		nom = "Chance × 2",
		description = "Double les chances de mutation et de taille",
		icone = "Chance",
		couleurs = { "5BE37D", "1E9E4A" },
		prix = 299,
	},
	{
		nom = "Grand enclos",
		description = "10 places de plus dans ton enclos",
		icone = "Enclos",
		couleurs = { "FFC83D", "FF8A1A" },
		prix = 149,
	},
	{
		nom = "Repos prolongé",
		description = "Revenus hors ligne jusqu'à 12 h",
		icone = "Repos",
		couleurs = { "7A8CFF", "3A3FB0" },
		prix = 99,
	},
}

return Boutique
