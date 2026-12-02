-- Chaussures (T-306, partie chaussures) : les paires vendues au stand de chaussures de son enclos.
-- Voir Conception/Chaussures.md. Une paire par sous-zone, dans l'ordre : la paire n est « faite pour » la
-- sous-zone ((n − 1) mod 3) + 1 de la zone ⌈n / 3⌉. Le modèle porté est ReplicatedStorage.Assets.Chaussures.<id>.
-- Seules les paires qui ont un modèle sont dans la liste ; les suivantes s'ajoutent avec leur modèle.
local Chaussures = {}

export type Paire = {
	id: string, -- nom du modèle dans Assets.Chaussures, et clé dans la sauvegarde
	nom: string,
	rarete: string, -- clé de COULEURS_RARETE
	prix: number, -- en pièces ; 0 = gratuite
}

-- Prix (T-104, Conception/Progression.md) : paire n (n ≥ 2) = 150 × 3,3 ^ (n − 2), arrondi à deux chiffres ;
-- les paires 16 à 30 suivront la même formule. Raretés provisoires, pour l'affichage de la carte seulement.
Chaussures.PAIRES = {
	{ id = "Chaussons", nom = "Chaussons", rarete = "Commun", prix = 0 },
	{ id = "Baskets", nom = "Baskets", rarete = "Commun", prix = 150 },
	{ id = "Crampons", nom = "Crampons", rarete = "Peu commun", prix = 500 },
	{ id = "Sandales", nom = "Sandales", rarete = "Peu commun", prix = 1600 },
	{ id = "BottesCowboy", nom = "Bottes de cowboy", rarete = "Rare", prix = 5400 },
	{ id = "Babouches", nom = "Babouches dorées", rarete = "Rare", prix = 18000 },
	{ id = "ApresSki", nom = "Après-ski", rarete = "Rare", prix = 59000 },
	{ id = "Raquettes", nom = "Raquettes", rarete = "Épique", prix = 190000 },
	{ id = "Patins", nom = "Patins à glace", rarete = "Épique", prix = 640000 },
	{ id = "SemellesBasalte", nom = "Semelles de basalte", rarete = "Épique", prix = 2100000 },
	{ id = "BottesPompier", nom = "Bottes de pompier", rarete = "Épique", prix = 7000000 },
	{ id = "BottesMagma", nom = "Bottes magma", rarete = "Légendaire", prix = 23000000 },
	{ id = "SabotsNuage", nom = "Sabots nuage", rarete = "Légendaire", prix = 76000000 },
	{ id = "ChaussonsPlume", nom = "Chaussons plume", rarete = "Légendaire", prix = 250000000 },
	{ id = "SandalesAilees", nom = "Sandales ailées", rarete = "Légendaire", prix = 830000000 },
} :: { Paire }

-- Paire de départ, possédée et portée par tout nouveau joueur
Chaussures.DEPART = "Chaussons"

-- Vrai : une paire ne s'achète qu'une fois la précédente possédée
Chaussures.DANS_L_ORDRE = true

-- Couleurs des raretés (proposition de Direction artistique)
Chaussures.COULEURS_RARETE = {
	Commun = "#9AA4B2",
	["Peu commun"] = "#45D158",
	Rare = "#1E90FF",
	["Épique"] = "#9B5CFF",
	["Légendaire"] = "#FFC83D",
	Mythique = "#FF4F8B",
}

-- Le joueur doit être à moins de cette distance (en studs) du bord de l'anneau de son stand pour acheter
Chaussures.DISTANCE_STAND = 8

-- Secondes minimales entre deux demandes d'un même joueur (achat ou port)
Chaussures.DELAI = 0.3

-- Numéro (1, 2…) de chaque paire, et paire par identifiant
Chaussures.NUMERO = {} :: { [string]: number }
Chaussures.PARID = {} :: { [string]: Paire }
for i, p in Chaussures.PAIRES do
	Chaussures.NUMERO[p.id] = i
	Chaussures.PARID[p.id] = p
end

-- Zone et sous-zone pour lesquelles la paire n° numero est faite
function Chaussures.sousZone(numero: number): (number, number)
	return math.ceil(numero / 3), (numero - 1) % 3 + 1
end

return Chaussures
