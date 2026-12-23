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

-- Prix (T-610, 2026-12-10 ; T-308, 2026-12-15, D-58, Conception/Progression.md) : paire n (n ≥ 2) =
-- 120 × 2,95 ^ (n − 2) × Squat.remise(n),
-- arrondi à deux chiffres (remise du début : premiers achats bien moins chers, prix pleins dès la paire 34). Calculés
-- par outils/equilibrage/progression.luau. Raretés (2026-12-09, KHALDI : plus de raretés) : dix, de
-- Commun à Éternel, une par six paires (deux zones) ; elles règlent la couleur de la carte et l'effet à la course.
Chaussures.PAIRES = {
	{ id = "Chaussons", nom = "Chaussons", rarete = "Commun", prix = 0 },
	{ id = "Baskets", nom = "Baskets", rarete = "Commun", prix = 14 },
	{ id = "Crampons", nom = "Crampons", rarete = "Commun", prix = 42 },
	{ id = "Sandales", nom = "Sandales", rarete = "Commun", prix = 120 },
	{ id = "BottesCowboy", nom = "Bottes de cowboy", rarete = "Commun", prix = 360 },
	{ id = "Babouches", nom = "Babouches dorées", rarete = "Commun", prix = 1000 },
	{ id = "ApresSki", nom = "Après-ski", rarete = "Peu commun", prix = 3000 },
	{ id = "Raquettes", nom = "Raquettes", rarete = "Peu commun", prix = 8900 },
	{ id = "Patins", nom = "Patins à glace", rarete = "Peu commun", prix = 26000 },
	{ id = "SemellesBasalte", nom = "Semelles de basalte", rarete = "Peu commun", prix = 75000 },
	{ id = "BottesPompier", nom = "Bottes de pompier", rarete = "Peu commun", prix = 220000 },
	{ id = "BottesMagma", nom = "Bottes magma", rarete = "Peu commun", prix = 640000 },
	{ id = "SabotsNuage", nom = "Sabots gland", rarete = "Rare", prix = 1900000 },
	{ id = "ChaussonsPlume", nom = "Chaussons renard", rarete = "Rare", prix = 5500000 },
	{ id = "SandalesAilees", nom = "Bottes de bûcheron", rarete = "Rare", prix = 16000000 },
	-- Zone 6, savane
	{ id = "ChaussuresSafari", nom = "Chaussures de safari", rarete = "Rare", prix = 46000000 },
	{ id = "SandalesTressees", nom = "Sandales tressées", rarete = "Rare", prix = 140000000 },
	{ id = "BottesZebre", nom = "Bottes zèbre", rarete = "Rare", prix = 390000000 },
	-- Zone 7, jungle
	{ id = "BottesExplorateur", nom = "Bottes d'explorateur", rarete = "Épique", prix = 1300000000 },
	{ id = "SandalesFeuille", nom = "Sandales feuille", rarete = "Épique", prix = 4600000000 },
	{ id = "BasketsToucan", nom = "Baskets toucan", rarete = "Épique", prix = 16000000000 },
	-- Zone 8, marais
	{ id = "CuissardesPecheur", nom = "Cuissardes de pêcheur", rarete = "Épique", prix = 53000000000 },
	{ id = "SabotsNenuphar", nom = "Sabots nénuphar", rarete = "Épique", prix = 180000000000 },
	{ id = "BottesCrocodile", nom = "Bottes crocodile", rarete = "Épique", prix = 620000000000 },
	-- Zone 9, canyon
	{ id = "ChaussuresRando", nom = "Chaussures de randonnée", rarete = "Légendaire", prix = 2100000000000 },
	{ id = "Mocassins", nom = "Mocassins à franges", rarete = "Légendaire", prix = 7200000000000 },
	{ id = "BottesCactus", nom = "Bottes cactus", rarete = "Légendaire", prix = 24000000000000 },
	-- Zone 10, montagne
	{ id = "ChaussonsEscalade", nom = "Chaussons d'escalade", rarete = "Légendaire", prix = 83000000000000 },
	{ id = "BottesAlpinisme", nom = "Bottes d'alpinisme", rarete = "Légendaire", prix = 2.8e14 },
	{ id = "BottesGlacier", nom = "Bottes de glacier", rarete = "Légendaire", prix = 9.6e14 },
	-- Zone 11, nuages
	{ id = "ChaussonsCumulus", nom = "Chaussons cumulus", rarete = "Mythique", prix = 3.3e15 },
	{ id = "BottesArcEnCiel", nom = "Bottes arc-en-ciel", rarete = "Mythique", prix = 1.1e16 },
	{ id = "BottesMontgolfiere", nom = "Bottes montgolfière", rarete = "Mythique", prix = 3.8e16 },
	-- Zone 12, bonbons
	{ id = "TennisGuimauve", nom = "Tennis guimauve", rarete = "Mythique", prix = 1.3e17 },
	{ id = "BottesReglisse", nom = "Bottes réglisse", rarete = "Mythique", prix = 3.8e17 },
	{ id = "BasketsSucreDOrge", nom = "Baskets sucre d'orge", rarete = "Mythique", prix = 1.1e18 },
	-- Zone 13, cristaux
	{ id = "SabotsQuartz", nom = "Sabots quartz", rarete = "Divin", prix = 3.3e18 },
	{ id = "BasketsPrisme", nom = "Baskets prisme", rarete = "Divin", prix = 9.8e18 },
	{ id = "BottesDiamant", nom = "Bottes diamant", rarete = "Divin", prix = 2.9e19 },
	-- Zone 14, orage
	{ id = "BottesDePluie", nom = "Bottes de pluie", rarete = "Divin", prix = 8.6e19 },
	{ id = "BasketsEclair", nom = "Baskets éclair", rarete = "Divin", prix = 2.5e20 },
	{ id = "BottesTonnerre", nom = "Bottes tonnerre", rarete = "Divin", prix = 7.4e20 },
	-- Zone 15, forêt enchantée
	{ id = "SabotsChampignon", nom = "Sabots champignon", rarete = "Céleste", prix = 2.2e21 },
	{ id = "ChaussonsMousse", nom = "Chaussons mousse", rarete = "Céleste", prix = 6.5e21 },
	{ id = "BottesLucioles", nom = "Bottes lucioles", rarete = "Céleste", prix = 1.9e22 },
	-- Zone 16, royaume des géants
	{ id = "PantouflesRoyales", nom = "Pantoufles royales", rarete = "Céleste", prix = 5.6e22 },
	{ id = "SoleretsChevalier", nom = "Solerets de chevalier", rarete = "Céleste", prix = 1.7e23 },
	{ id = "BottesSeptLieues", nom = "Bottes de sept lieues", rarete = "Céleste", prix = 4.9e23 },
	-- Zone 17, enfers de lave
	{ id = "SabotsObsidienne", nom = "Sabots d'obsidienne", rarete = "Cosmique", prix = 1.4e24 },
	{ id = "BasketsBraise", nom = "Baskets de braise", rarete = "Cosmique", prix = 4.3e24 },
	{ id = "BottesCornues", nom = "Bottes cornues", rarete = "Cosmique", prix = 1.3e25 },
	-- Zone 18, lune
	{ id = "BottesLunaires", nom = "Bottes lunaires", rarete = "Cosmique", prix = 3.7e25 },
	{ id = "BottesAntigravite", nom = "Bottes antigravité", rarete = "Cosmique", prix = 1.1e26 },
	{ id = "BottesFusees", nom = "Bottes-fusées", rarete = "Cosmique", prix = 3.2e26 },
	-- Zone 19, planètes
	{ id = "BottesMartiennes", nom = "Bottes martiennes", rarete = "Éternel", prix = 9.5e26 },
	{ id = "BasketsAAnneaux", nom = "Baskets à anneaux", rarete = "Éternel", prix = 2.8e27 },
	{ id = "BottesAsteroide", nom = "Bottes astéroïde", rarete = "Éternel", prix = 8.3e27 },
	-- Zone 20, galaxie
	{ id = "BasketsComete", nom = "Baskets comète", rarete = "Éternel", prix = 2.5e28 },
	{ id = "BottesNebuleuse", nom = "Bottes nébuleuse", rarete = "Éternel", prix = 7.2e28 },
	{ id = "ChaussuresSupernova", nom = "Chaussures supernova", rarete = "Éternel", prix = 2.1e29 },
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
	Divin = "#FFF27A",
	["Céleste"] = "#4DE8FF",
	Cosmique = "#3B4BFF",
	["Éternel"] = "#FF2E2E",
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
	Divin = { poussiere = 11, carres = 30, etoiles = 15, trainee = 0.55 },
	["Céleste"] = { poussiere = 12, carres = 35, etoiles = 18, trainee = 0.65 },
	Cosmique = { poussiere = 13, carres = 40, etoiles = 22, trainee = 0.75 },
	["Éternel"] = { poussiere = 14, carres = 48, etoiles = 26, trainee = 0.9 },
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
-- mutation et de taille : × (1 + BONUS_PAIRE × ln n) pour la paire n, fort au début et plus doux ensuite (D-43).
-- Baissé de 0,75 à 0,15 le 2026-12-10 (D-46, choix de Loucas, chances trop hautes) : × 1,1 pour la 2e, × 1,35 pour la
-- 10e, × 1,61 pour la 60e (mutation 16 % → 27 %, taille 19 % → 31 % à la 60e paire).
Chaussures.BONUS_PAIRE = 0.15

-- Multiplicateur des chances de mutation et de taille avec la paire n° numero
function Chaussures.bonus(numero: number): number
	return 1 + Chaussures.BONUS_PAIRE * math.log(math.max(numero, 1))
end

-- Illustration du monde derrière chaque paire (H-029), une par zone : celles de l'Index (EcranIndex.VIGNETTES,
-- Registre des images)
Chaussures.VIGNETTES = {
	"rbxassetid://96542086527962",
	"rbxassetid://116361941008929",
	"rbxassetid://119016813311516",
	"rbxassetid://91596746028867",
	"rbxassetid://106818457892915",
	"rbxassetid://74761980678149",
	"rbxassetid://95165865187078",
	"rbxassetid://79881201392482",
	"rbxassetid://81399029160262",
	"rbxassetid://101424928875520",
	"rbxassetid://107834133934124",
	"rbxassetid://122386033600924",
	"rbxassetid://87050488300642",
	"rbxassetid://115284259228179",
	"rbxassetid://73046148045504",
	"rbxassetid://140027439351211",
	"rbxassetid://128046351587492",
	"rbxassetid://109188236310158",
	"rbxassetid://126112318453363",
	"rbxassetid://75301660512722",
}

return Chaussures
