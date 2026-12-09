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

-- Prix (2026-12-09, Conception/Progression.md) : paire n (n ≥ 2) = 120 × 3,95 ^ (n − 2), arrondi à deux chiffres ;
-- les paires 16 à 60 la suivent aussi (zones 6 à 20). Raretés provisoires, pour l'affichage de la carte seulement.
Chaussures.PAIRES = {
	{ id = "Chaussons", nom = "Chaussons", rarete = "Commun", prix = 0 },
	{ id = "Baskets", nom = "Baskets", rarete = "Commun", prix = 120 },
	{ id = "Crampons", nom = "Crampons", rarete = "Peu commun", prix = 470 },
	{ id = "Sandales", nom = "Sandales", rarete = "Peu commun", prix = 1900 },
	{ id = "BottesCowboy", nom = "Bottes de cowboy", rarete = "Rare", prix = 7400 },
	{ id = "Babouches", nom = "Babouches dorées", rarete = "Rare", prix = 29000 },
	{ id = "ApresSki", nom = "Après-ski", rarete = "Rare", prix = 120000 },
	{ id = "Raquettes", nom = "Raquettes", rarete = "Épique", prix = 460000 },
	{ id = "Patins", nom = "Patins à glace", rarete = "Épique", prix = 1800000 },
	{ id = "SemellesBasalte", nom = "Semelles de basalte", rarete = "Épique", prix = 7100000 },
	{ id = "BottesPompier", nom = "Bottes de pompier", rarete = "Épique", prix = 2.8e7 },
	{ id = "BottesMagma", nom = "Bottes magma", rarete = "Légendaire", prix = 1.1e8 },
	{ id = "SabotsNuage", nom = "Sabots nuage", rarete = "Légendaire", prix = 4.4e8 },
	{ id = "ChaussonsPlume", nom = "Chaussons plume", rarete = "Légendaire", prix = 1.7e9 },
	{ id = "SandalesAilees", nom = "Sandales ailées", rarete = "Légendaire", prix = 6.8e9 },
	-- Zone 6, savane
	{ id = "ChaussuresSafari", nom = "Chaussures de safari", rarete = "Légendaire", prix = 2.7e10 },
	{ id = "SandalesTressees", nom = "Sandales tressées", rarete = "Légendaire", prix = 1.1e11 },
	{ id = "BottesZebre", nom = "Bottes zèbre", rarete = "Légendaire", prix = 4.2e11 },
	-- Zone 7, jungle
	{ id = "BottesExplorateur", nom = "Bottes d'explorateur", rarete = "Légendaire", prix = 1.7e12 },
	{ id = "SandalesFeuille", nom = "Sandales feuille", rarete = "Légendaire", prix = 6.6e12 },
	{ id = "BasketsToucan", nom = "Baskets toucan", rarete = "Légendaire", prix = 2.6e13 },
	-- Zone 8, marais
	{ id = "CuissardesPecheur", nom = "Cuissardes de pêcheur", rarete = "Légendaire", prix = 1e14 },
	{ id = "SabotsNenuphar", nom = "Sabots nénuphar", rarete = "Mythique", prix = 4.1e14 },
	{ id = "BottesCrocodile", nom = "Bottes crocodile", rarete = "Mythique", prix = 1.6e15 },
	-- Zone 9, canyon
	{ id = "ChaussuresRando", nom = "Chaussures de randonnée", rarete = "Mythique", prix = 6.3e15 },
	{ id = "Mocassins", nom = "Mocassins à franges", rarete = "Mythique", prix = 2.5e16 },
	{ id = "BottesCactus", nom = "Bottes cactus", rarete = "Mythique", prix = 9.9e16 },
	-- Zone 10, montagne
	{ id = "ChaussonsEscalade", nom = "Chaussons d'escalade", rarete = "Mythique", prix = 3.9e17 },
	{ id = "BottesAlpinisme", nom = "Bottes d'alpinisme", rarete = "Mythique", prix = 1.5e18 },
	{ id = "BottesGlacier", nom = "Bottes de glacier", rarete = "Mythique", prix = 6.1e18 },
	-- Zone 11, nuages
	{ id = "ChaussonsCumulus", nom = "Chaussons cumulus", rarete = "Mythique", prix = 2.4e19 },
	{ id = "BottesArcEnCiel", nom = "Bottes arc-en-ciel", rarete = "Mythique", prix = 9.5e19 },
	{ id = "BottesMontgolfiere", nom = "Bottes montgolfière", rarete = "Mythique", prix = 3.7e20 },
	-- Zone 12, bonbons
	{ id = "TennisGuimauve", nom = "Tennis guimauve", rarete = "Mythique", prix = 1.5e21 },
	{ id = "BottesReglisse", nom = "Bottes réglisse", rarete = "Mythique", prix = 5.8e21 },
	{ id = "BasketsSucreDOrge", nom = "Baskets sucre d'orge", rarete = "Mythique", prix = 2.3e22 },
	-- Zone 13, cristaux
	{ id = "SabotsQuartz", nom = "Sabots quartz", rarete = "Mythique", prix = 9.1e22 },
	{ id = "BasketsPrisme", nom = "Baskets prisme", rarete = "Mythique", prix = 3.6e23 },
	{ id = "BottesDiamant", nom = "Bottes diamant", rarete = "Mythique", prix = 1.4e24 },
	-- Zone 14, orage
	{ id = "BottesDePluie", nom = "Bottes de pluie", rarete = "Mythique", prix = 5.6e24 },
	{ id = "BasketsEclair", nom = "Baskets éclair", rarete = "Mythique", prix = 2.2e25 },
	{ id = "BottesTonnerre", nom = "Bottes tonnerre", rarete = "Mythique", prix = 8.8e25 },
	-- Zone 15, forêt enchantée
	{ id = "SabotsChampignon", nom = "Sabots champignon", rarete = "Mythique", prix = 3.5e26 },
	{ id = "ChaussonsMousse", nom = "Chaussons mousse", rarete = "Mythique", prix = 1.4e27 },
	{ id = "BottesLucioles", nom = "Bottes lucioles", rarete = "Mythique", prix = 5.4e27 },
	-- Zone 16, royaume des géants
	{ id = "PantouflesRoyales", nom = "Pantoufles royales", rarete = "Mythique", prix = 2.1e28 },
	{ id = "SoleretsChevalier", nom = "Solerets de chevalier", rarete = "Mythique", prix = 8.4e28 },
	{ id = "BottesSeptLieues", nom = "Bottes de sept lieues", rarete = "Mythique", prix = 3.3e29 },
	-- Zone 17, enfers de lave
	{ id = "SabotsObsidienne", nom = "Sabots d'obsidienne", rarete = "Mythique", prix = 1.3e30 },
	{ id = "BasketsBraise", nom = "Baskets de braise", rarete = "Mythique", prix = 5.2e30 },
	{ id = "BottesCornues", nom = "Bottes cornues", rarete = "Mythique", prix = 2.1e31 },
	-- Zone 18, lune
	{ id = "BottesLunaires", nom = "Bottes lunaires", rarete = "Mythique", prix = 8.1e31 },
	{ id = "BottesAntigravite", nom = "Bottes antigravité", rarete = "Mythique", prix = 3.2e32 },
	{ id = "BottesFusees", nom = "Bottes-fusées", rarete = "Mythique", prix = 1.3e33 },
	-- Zone 19, planètes
	{ id = "BottesMartiennes", nom = "Bottes martiennes", rarete = "Mythique", prix = 5e33 },
	{ id = "BasketsAAnneaux", nom = "Baskets à anneaux", rarete = "Mythique", prix = 2e34 },
	{ id = "BottesAsteroide", nom = "Bottes astéroïde", rarete = "Mythique", prix = 7.8e34 },
	-- Zone 20, galaxie
	{ id = "BasketsComete", nom = "Baskets comète", rarete = "Mythique", prix = 3.1e35 },
	{ id = "BottesNebuleuse", nom = "Bottes nébuleuse", rarete = "Mythique", prix = 1.2e36 },
	{ id = "ChaussuresSupernova", nom = "Chaussures supernova", rarete = "Mythique", prix = 4.8e36 },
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
-- attraper (partout, ceux de la sous-zone d'atterrissage, chances de base). Chaque paire augmente les chances de
-- mutation et de taille : × (1 + BONUS_PAIRE × ln n) pour la paire n, fort au début et plus doux ensuite (équilibrage
-- du 2026-12-09, D-43) : × 1,52 pour la 2e, × 1,82 pour la 3e, × 2,7 pour la 10e, × 4,07 pour la 60e (les chances
-- totales restent sous 100 %).
Chaussures.BONUS_PAIRE = 0.75

-- Multiplicateur des chances de mutation et de taille avec la paire n° numero
function Chaussures.bonus(numero: number): number
	return 1 + Chaussures.BONUS_PAIRE * math.log(math.max(numero, 1))
end

return Chaussures
