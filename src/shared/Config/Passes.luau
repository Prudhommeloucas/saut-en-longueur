-- Passes en Robux (T-701, Conception/Monétisation.md) : achat unique. Numéros Roblox : Registre des produits.
-- Le service Achats pose sur le joueur l'attribut « Passe<cle> » (vrai s'il possède le passe) ; les services lisent
-- cet attribut avec Passes.possede. Pour vendre un passe : MarketplaceService:PromptGamePassPurchase(player,
-- Passes.LISTE[cle].id).
local Passes = {}

Passes.LISTE = {
	Pieces = { id = 2105614556, nom = "Pièces × 2" }, -- revenus de l'enclos, en jeu et hors ligne
	Squats = { id = 2107150527, nom = "Squats × 2" }, -- sueur de chaque répétition
	SautAuto = { id = 2105722542, nom = "Saut automatique" }, -- bouton Auto : enchaîne les sauts, jauge à 90 %
	Chance = { id = 2105794579, nom = "Chance × 2" }, -- chances de mutation et de taille à la capture
	GrandEnclos = { id = 2105710555, nom = "Grand enclos" }, -- places en plus dans l'enclos
	Repos = { id = 2104414545, nom = "Repos prolongé" }, -- plafond des revenus hors ligne (Config/Animaux)
}

-- Effets
Passes.PIECES = 2 -- × revenus de l'enclos
Passes.SQUATS = 2 -- × sueur par répétition
Passes.CHANCE = 2 -- × chances de mutation et de taille (avec le bonus des chaussures)
Passes.PLACES_EN_PLUS = 10 -- places de l'enclos, à chaque niveau
-- Repos prolongé : Animaux.HORS_LIGNE_PASSE au lieu de Animaux.HORS_LIGNE_MAX

-- Saut automatique : la jauge s'arrête seule à AUTO_JAUGE (part de la hauteur, en montant) ; le joueur est remis sur
-- l'aire de saut AUTO_DELAI s après son retour au spawn
Passes.AUTO_JAUGE = 0.9
Passes.AUTO_DELAI = 0.6
Passes.AUTO_REPLICATION = 0.4 -- s sur l'aire avant d'entrer en mode saut, le temps que le serveur voie le joueur arriver

function Passes.attribut(cle: string): string
	return "Passe" .. cle
end

-- Vrai si le joueur possède ce passe (attribut posé par le service Achats)
function Passes.possede(player: Player, cle: string): boolean
	return player:GetAttribute(Passes.attribut(cle)) == true
end

-- Clé et fiche du passe de ce numéro Roblox, ou nil
function Passes.de(id: number): (string?, { id: number, nom: string }?)
	for cle, p in Passes.LISTE do
		if p.id == id then
			return cle, p
		end
	end
	return nil, nil
end

return Passes
