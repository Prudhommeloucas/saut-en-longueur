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

-- Prix (T-106, Conception/Progression.md) : paire n (n ≥ 2) = 160 × 2,92 ^ (n − 2), arrondi à deux chiffres ;
-- les paires 16 à 30 la suivent aussi (zones 6 à 10), les suivantes de même. Raretés provisoires, pour l'affichage de la carte seulement.
Chaussures.PAIRES = {
	{ id = "Chaussons", nom = "Chaussons", rarete = "Commun", prix = 0 },
	{ id = "Baskets", nom = "Baskets", rarete = "Commun", prix = 160 },
	{ id = "Crampons", nom = "Crampons", rarete = "Peu commun", prix = 470 },
	{ id = "Sandales", nom = "Sandales", rarete = "Peu commun", prix = 1400 },
	{ id = "BottesCowboy", nom = "Bottes de cowboy", rarete = "Rare", prix = 4000 },
	{ id = "Babouches", nom = "Babouches dorées", rarete = "Rare", prix = 12000 },
	{ id = "ApresSki", nom = "Après-ski", rarete = "Rare", prix = 34000 },
	{ id = "Raquettes", nom = "Raquettes", rarete = "Épique", prix = 99000 },
	{ id = "Patins", nom = "Patins à glace", rarete = "Épique", prix = 290000 },
	{ id = "SemellesBasalte", nom = "Semelles de basalte", rarete = "Épique", prix = 850000 },
	{ id = "BottesPompier", nom = "Bottes de pompier", rarete = "Épique", prix = 2500000 },
	{ id = "BottesMagma", nom = "Bottes magma", rarete = "Légendaire", prix = 7200000 },
	{ id = "SabotsNuage", nom = "Sabots nuage", rarete = "Légendaire", prix = 21000000 },
	{ id = "ChaussonsPlume", nom = "Chaussons plume", rarete = "Légendaire", prix = 61000000 },
	{ id = "SandalesAilees", nom = "Sandales ailées", rarete = "Légendaire", prix = 180000000 },
	-- Zone 6, savane
	{ id = "ChaussuresSafari", nom = "Chaussures de safari", rarete = "Légendaire", prix = 520000000 },
	{ id = "SandalesTressees", nom = "Sandales tressées", rarete = "Légendaire", prix = 1.5e9 },
	{ id = "BottesZebre", nom = "Bottes zèbre", rarete = "Légendaire", prix = 4.5e9 },
	-- Zone 7, jungle
	{ id = "BottesExplorateur", nom = "Bottes d'explorateur", rarete = "Légendaire", prix = 13e9 },
	{ id = "SandalesFeuille", nom = "Sandales feuille", rarete = "Légendaire", prix = 38e9 },
	{ id = "BasketsToucan", nom = "Baskets toucan", rarete = "Légendaire", prix = 110e9 },
	-- Zone 8, marais
	{ id = "CuissardesPecheur", nom = "Cuissardes de pêcheur", rarete = "Légendaire", prix = 320e9 },
	{ id = "SabotsNenuphar", nom = "Sabots nénuphar", rarete = "Mythique", prix = 950e9 },
	{ id = "BottesCrocodile", nom = "Bottes crocodile", rarete = "Mythique", prix = 2.8e12 },
	-- Zone 9, canyon
	{ id = "ChaussuresRando", nom = "Chaussures de randonnée", rarete = "Mythique", prix = 8.1e12 },
	{ id = "Mocassins", nom = "Mocassins à franges", rarete = "Mythique", prix = 24e12 },
	{ id = "BottesCactus", nom = "Bottes cactus", rarete = "Mythique", prix = 69e12 },
	-- Zone 10, montagne
	{ id = "ChaussonsEscalade", nom = "Chaussons d'escalade", rarete = "Mythique", prix = 200e12 },
	{ id = "BottesAlpinisme", nom = "Bottes d'alpinisme", rarete = "Mythique", prix = 590e12 },
	{ id = "BottesGlacier", nom = "Bottes de glacier", rarete = "Mythique", prix = 1.7e15 },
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
