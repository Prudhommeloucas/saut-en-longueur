-- Chaussures (T-306, partie chaussures) : les paires vendues au stand de chaussures de son enclos.
-- Voir Conception/Chaussures.md. Soixante paires, de plus en plus chères ; chacune augmente les chances de mutation et
-- de taille de l'animal attrapé (BONUS_PAIRE). Le modèle porté est ReplicatedStorage.Assets.Chaussures.<id>.
-- Seules les paires qui ont un modèle sont dans la liste ; les suivantes s'ajoutent avec leur modèle.
local Chaussures = {}

export type Paire = {
	id: string, -- nom du modèle dans Assets.Chaussures, et clé dans la sauvegarde
	nom: string,
	rarete: string, -- clé de COULEURS_RARETE
	prix: number, -- en pièces ; 0 = gratuite
}

-- Prix (T-106, Conception/Progression.md) : paire n (n ≥ 2) = 160 × 2,92 ^ (n − 2), arrondi à deux chiffres ;
-- les paires 16 à 60 la suivent aussi (zones 6 à 20). Raretés provisoires, pour l'affichage de la carte seulement.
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
	-- Zone 11, nuages
	{ id = "ChaussonsCumulus", nom = "Chaussons cumulus", rarete = "Mythique", prix = 5e15 },
	{ id = "BottesArcEnCiel", nom = "Bottes arc-en-ciel", rarete = "Mythique", prix = 15e15 },
	{ id = "BottesMontgolfiere", nom = "Bottes montgolfière", rarete = "Mythique", prix = 43e15 },
	-- Zone 12, bonbons
	{ id = "TennisGuimauve", nom = "Tennis guimauve", rarete = "Mythique", prix = 120e15 },
	{ id = "BottesReglisse", nom = "Bottes réglisse", rarete = "Mythique", prix = 360e15 },
	{ id = "BasketsSucreDOrge", nom = "Baskets sucre d'orge", rarete = "Mythique", prix = 1.1e18 },
	-- Zone 13, cristaux
	{ id = "SabotsQuartz", nom = "Sabots quartz", rarete = "Mythique", prix = 3.1e18 },
	{ id = "BasketsPrisme", nom = "Baskets prisme", rarete = "Mythique", prix = 9.1e18 },
	{ id = "BottesDiamant", nom = "Bottes diamant", rarete = "Mythique", prix = 27e18 },
	-- Zone 14, orage
	{ id = "BottesDePluie", nom = "Bottes de pluie", rarete = "Mythique", prix = 77e18 },
	{ id = "BasketsEclair", nom = "Baskets éclair", rarete = "Mythique", prix = 230e18 },
	{ id = "BottesTonnerre", nom = "Bottes tonnerre", rarete = "Mythique", prix = 660e18 },
	-- Zone 15, forêt enchantée
	{ id = "SabotsChampignon", nom = "Sabots champignon", rarete = "Mythique", prix = 1.9e21 },
	{ id = "ChaussonsMousse", nom = "Chaussons mousse", rarete = "Mythique", prix = 5.6e21 },
	{ id = "BottesLucioles", nom = "Bottes lucioles", rarete = "Mythique", prix = 16e21 },
	-- Zone 16, royaume des géants
	{ id = "PantouflesRoyales", nom = "Pantoufles royales", rarete = "Mythique", prix = 48e21 },
	{ id = "SoleretsChevalier", nom = "Solerets de chevalier", rarete = "Mythique", prix = 140e21 },
	{ id = "BottesSeptLieues", nom = "Bottes de sept lieues", rarete = "Mythique", prix = 410e21 },
	-- Zone 17, enfers de lave
	{ id = "SabotsObsidienne", nom = "Sabots d'obsidienne", rarete = "Mythique", prix = 1.2e24 },
	{ id = "BasketsBraise", nom = "Baskets de braise", rarete = "Mythique", prix = 3.5e24 },
	{ id = "BottesCornues", nom = "Bottes cornues", rarete = "Mythique", prix = 10e24 },
	-- Zone 18, lune
	{ id = "BottesLunaires", nom = "Bottes lunaires", rarete = "Mythique", prix = 30e24 },
	{ id = "BottesAntigravite", nom = "Bottes antigravité", rarete = "Mythique", prix = 87e24 },
	{ id = "BottesFusees", nom = "Bottes-fusées", rarete = "Mythique", prix = 250e24 },
	-- Zone 19, planètes
	{ id = "BottesMartiennes", nom = "Bottes martiennes", rarete = "Mythique", prix = 740e24 },
	{ id = "BasketsAAnneaux", nom = "Baskets à anneaux", rarete = "Mythique", prix = 2.2e27 },
	{ id = "BottesAsteroide", nom = "Bottes astéroïde", rarete = "Mythique", prix = 6.3e27 },
	-- Zone 20, galaxie
	{ id = "BasketsComete", nom = "Baskets comète", rarete = "Mythique", prix = 18e27 },
	{ id = "BottesNebuleuse", nom = "Bottes nébuleuse", rarete = "Mythique", prix = 54e27 },
	{ id = "ChaussuresSupernova", nom = "Chaussures supernova", rarete = "Mythique", prix = 160e27 },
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

-- Effet à la course (contrôleur EffetsChaussures, Effets visuels.md) : sous chaque chaussure, quand le joueur court
-- au sol. Il grandit avec la rareté de la paire ; ses couleurs sont celles de la paire. Chaque rareté reprend
-- l'effet de la précédente et en ajoute : poussière (taux par seconde), carrés (paillettes aux couleurs de la paire),
-- étoiles qui brillent, traînée au ras du sol (durée de vie, s).
export type EffetCourse = { poussiere: number, carres: number, etoiles: number, trainee: number }
Chaussures.EFFET_COURSE = {
	Commun = { poussiere = 6, carres = 0, etoiles = 0, trainee = 0 },
	["Peu commun"] = { poussiere = 7, carres = 4, etoiles = 0, trainee = 0 },
	Rare = { poussiere = 8, carres = 9, etoiles = 0, trainee = 0 },
	["Épique"] = { poussiere = 8, carres = 12, etoiles = 5, trainee = 0 },
	["Légendaire"] = { poussiere = 9, carres = 15, etoiles = 8, trainee = 0.25 },
	Mythique = { poussiere = 10, carres = 25, etoiles = 12, trainee = 0.45 },
} :: { [string]: EffetCourse }
-- Vitesse horizontale (studs/s) au-dessus de laquelle le joueur « court »
Chaussures.EFFET_VITESSE = 6
-- Couleur de la poussière, mêlée à la couleur principale de la paire
Chaussures.EFFET_POUSSIERE = Color3.fromRGB(225, 215, 195)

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

-- Effet sur la capture (choix de Loucas, 2026-12-09, D-41) : les chaussures ne décident plus des animaux qu'on peut
-- attraper (partout, ceux de la sous-zone d'atterrissage, chances de base). Chaque paire au-delà de la première
-- augmente de BONUS_PAIRE les chances de mutation et de taille : × (1 + BONUS_PAIRE × (n − 1)) pour la paire n
-- (× 3,95 pour la 60e, et les chances totales restent sous 100 %).
Chaussures.BONUS_PAIRE = 0.05

-- Multiplicateur des chances de mutation et de taille avec la paire n° numero
function Chaussures.bonus(numero: number): number
	return 1 + Chaussures.BONUS_PAIRE * (math.max(numero, 1) - 1)
end

return Chaussures
