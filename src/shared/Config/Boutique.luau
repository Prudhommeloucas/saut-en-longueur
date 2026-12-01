-- Passes et produits vendus en Robux (T-602). Identifiants : Suivi/Registre/Registre des produits.md.
-- Les passes possédés sont posés en attribut sur le joueur (clé de PASSES = nom de l'attribut, vrai s'il le possède).
-- Les produits sont livrés par le service Achats, une seule fois par reçu.
local Workspace = game:GetService("Workspace")

local Boutique = {}

-- Passes (achat unique). code = false : l'effet n'est pas encore codé, ne pas mettre en vente.
Boutique.PASSES = {
	PasseVIP = { id = 2104156556, nom = "VIP", code = true },
	PassePiecesX2 = { id = 2105614556, nom = "Pièces × 2", code = true },
	PasseEntrainementX2 = { id = 2107150527, nom = "Entraînement × 2", code = true },
	PasseEntrainementAuto = { id = 2104306558, nom = "Entraînement automatique", code = true },
	PasseSautAuto = { id = 2105722542, nom = "Saut automatique", code = false },
	PasseEmplacements = { id = 2105710555, nom = "Deux places de compagnons", code = false },
	PasseEclosionTriple = { id = 2104798556, nom = "Éclosion triple", code = false },
	PasseEclosionAuto = { id = 2104162568, nom = "Éclosion automatique", code = false },
	PasseChance = { id = 2105794579, nom = "Chance aux œufs × 2", code = true },
	PasseInventaire = { id = 2104948567, nom = "Grand inventaire", code = false },
	PasseRepos = { id = 2104414545, nom = "Repos prolongé", code = false },
}

-- Produits (achat répétable) : ce que livre chacun. pasEncore = vrai : livraison impossible pour l'instant
-- (le reçu reste en attente chez Roblox), ne pas mettre en vente.
Boutique.PRODUITS = {
	Gemmes100 = { id = 3738084186, gemmes = 100 },
	Gemmes550 = { id = 3738084341, gemmes = 550 },
	Gemmes1500 = { id = 3738084556, gemmes = 1500 },
	Gemmes5000 = { id = 3738084623, gemmes = 5000 },
	Gemmes15000 = { id = 3738084743, gemmes = 15000 },
	BoostPieces15 = { id = 3738084811, boost = { type = "Pieces", minutes = 15 } },
	BoostEntrainement15 = { id = 3738084931, boost = { type = "Entrainement", minutes = 15 } },
	BoostChance15 = { id = 3738085005, boost = { type = "Chance", minutes = 15 } },
	BoostPieces60 = { id = 3738085116, boost = { type = "Pieces", minutes = 60 } },
	BoostEntrainement60 = { id = 3738085156, boost = { type = "Entrainement", minutes = 60 } },
	BoostChance60 = { id = 3738105075, boost = { type = "Chance", minutes = 60 } },
	VentFavorable = { id = 3738104929, vent = true },
	ToursRoue3 = { id = 3738105184, toursRoue = 3 },
	CategorieImmediate = { id = 3738105245, pasEncore = true }, -- attend les catégories (T-401)
	PackDepart = { id = 3738105363, pasEncore = true }, -- attend le compagnon épique exclusif (T-603)
}

-- Effets des passes et du vent favorable sur les gains
Boutique.VIP_PIECES = 1.2
Boutique.PIECES_X2 = 2
Boutique.ENTRAINEMENT_X2 = 2
Boutique.CHANCE_X2 = 2 -- double le poids des raretés chanceuses, comme le boost de chance
Boutique.VENT_DUREE = 300 -- secondes ; un second achat prolonge
Boutique.VENT_PIECES = 2

-- Reçus gardés dans le profil pour ne jamais livrer deux fois (les plus anciens sont oubliés au-delà)
Boutique.RECUS_GARDES = 100

-- Vent favorable du serveur : attributs de Workspace posés par le service Achats
function Boutique.ventActif(): boolean
	return (Workspace:GetAttribute("VentFavorableFin") or 0) > Workspace:GetServerTimeNow()
end

-- Multiplicateur des passes (et du vent favorable) sur un gain : « Pieces », « Entrainement » ou « Chance ».
-- S'ajoute aux boosts de Config/Recompenses.boost.
function Boutique.bonus(player: Player, type: string): number
	local m = 1
	if type == "Pieces" then
		if player:GetAttribute("PasseVIP") == true then
			m *= Boutique.VIP_PIECES
		end
		if player:GetAttribute("PassePiecesX2") == true then
			m *= Boutique.PIECES_X2
		end
		if Boutique.ventActif() then
			m *= Boutique.VENT_PIECES
		end
	elseif type == "Entrainement" then
		if player:GetAttribute("PasseEntrainementX2") == true then
			m *= Boutique.ENTRAINEMENT_X2
		end
	elseif type == "Chance" then
		if player:GetAttribute("PasseChance") == true then
			m *= Boutique.CHANCE_X2
		end
	end
	return m
end

-- Clé et fiche d'un produit d'après son identifiant Roblox
function Boutique.produitDe(id: number): (string?, any)
	for cle, p in Boutique.PRODUITS do
		if p.id == id then
			return cle, p
		end
	end
	return nil, nil
end

-- Clé et fiche d'un passe d'après son identifiant Roblox
function Boutique.passeDe(id: number): (string?, any)
	for cle, p in Boutique.PASSES do
		if p.id == id then
			return cle, p
		end
	end
	return nil, nil
end

return Boutique
