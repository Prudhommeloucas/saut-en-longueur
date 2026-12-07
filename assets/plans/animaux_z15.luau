--!nocheck
-- T-615 (partie animaux) : construit les 9 animaux de la zone 15 (Forêt enchantée).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 15 seulement.
-- AJOUTER = false : aperçu dans ServerStorage.AnimauxApercu, hors du jeu. AJOUTER = true : ReplicatedStorage.Assets.Animaux
-- (à faire en accord avec P1, qui refait le format des plans d'animaux : taille selon le rang, articulations).
--
-- Style « réaliste féerique » (choix de Loucas, 2026-12-07, comme les zones 11 à 14) : vraies proportions et vrais pelages,
-- de la forêt enchantée (mousse, racines, champignons roses et lucioles en Neon). Yeux lisibles (reflet blanc), pas de joues roses.
-- Ils sont posés sur un socle de bois couvert de mousse, qui fait partie du modèle.
--
-- Même repère que animaux_z10 et z11 : chaque Part est décrite vue de face (fx, fw), vue de profil (pz, pw),
-- hauteur (haut, h), en pixels de planche (sol à y = 128). 20 px = 1 stud. L'animal regarde vers -Z (pz grand = devant).
-- Ce fichier est aussi la source de la planche : assets/plans/planche_animaux.ps1 le relit. Garder le format des lignes :
--   { "Nom", fx, fw, pz, pw, haut, h, C.couleur[, NEON] }   et   yeux(l, fxG, fxD, zAvant, haut, taille[, C.couleur])
-- Les détails dépassent d'au moins 1 px de la pièce qu'ils couvrent : jamais deux faces dans le même plan.

local AJOUTER = false
local ZONE = 15

local S = 1 / 20
local NEON = Enum.Material.Neon
local OEIL, REFLET = "#1B1B22", "#FFFFFF"

-- p = { nom, fx, fw, pz, pw, haut, h, couleur (hex), matiere? } ; pc = centre du corps en profil
local function partie(modele: Model, pc: number, p)
	local part = Instance.new("Part")
	part.Name = p[1]
	part.Size = Vector3.new(p[3] * S, p[7] * S, p[5] * S)
	part.CFrame = CFrame.new((p[2] + p[3] / 2 - 80) * S, (128 - (p[6] + p[7] / 2)) * S, -((p[4] + p[5] / 2) - pc) * S)
	part.Color = Color3.fromHex(p[8])
	part.Material = p[9] or Enum.Material.Plastic
	part.TopSurface = Enum.SurfaceType.Studs
	part.BottomSurface = Enum.SurfaceType.Inlet
	part.Anchored = true
	part.CanCollide = false
	part.CastShadow = p[3] * S > 0.3
	part.Parent = modele
	return part
end

-- Deux yeux carrés de « taille » px, posés au ras de l'avant de la tête (zAvant), et un petit reflet blanc
-- devant l'œil, en haut vers l'extérieur
local function yeux(l, fxG, fxD, zAvant, haut, t, couleur)
	local c = couleur or OEIL
	table.insert(l, { "OeilG", fxG, t, zAvant - t, t, haut, t, c })
	table.insert(l, { "OeilD", fxD, t, zAvant - t, t, haut, t, c })
	table.insert(l, { "RefletG", fxG + 1, 2, zAvant, 1, haut + 1, 2, REFLET, NEON })
	table.insert(l, { "RefletD", fxD + t - 3, 2, zAvant, 1, haut + 1, 2, REFLET, NEON })
end

local ANIMAUX = {}

-- 1. Souris des mousses (Commun) : une souris au dos couvert de mousse, à côté d'un champignon lumineux
do
	local C = { pelage = "#8A7A6A", clair = "#B8A898", rose = "#F0A0B0", champi = "#FF70C0", pied = "#F0E8D8" }
	C.bois, C.mousse = "#6A4A30", "#5AA878"
	local l = {
		{ "Socle", 54, 52, 36, 66, 120, 8, C.bois },
		{ "Mousse", 56, 48, 38, 62, 118, 3, C.mousse },
		{ "Corps", 68, 24, 52, 30, 98, 20, C.pelage },
		{ "MousseDos", 67, 26, 56, 22, 96, 6, C.mousse },
		{ "Tete", 70, 20, 80, 14, 96, 16, C.pelage },
		{ "Museau", 74, 12, 94, 6, 102, 8, C.clair },
		{ "Nez", 77, 6, 100, 2, 103, 3, C.rose },
		{ "OreilleG", 64, 10, 84, 4, 86, 12, C.pelage },
		{ "OreilleGInt", 66, 6, 88, 1, 88, 8, C.rose },
		{ "OreilleD", 86, 10, 84, 4, 86, 12, C.pelage },
		{ "OreilleDInt", 88, 6, 88, 1, 88, 8, C.rose },
		{ "PatteAvG", 71, 5, 88, 5, 112, 6, C.rose },
		{ "PatteAvD", 84, 5, 88, 5, 112, 6, C.rose },
		{ "PatteArG", 69, 6, 54, 8, 112, 6, C.rose },
		{ "PatteArD", 85, 6, 54, 8, 112, 6, C.rose },
		{ "Queue", 78, 4, 36, 16, 112, 3, C.rose },
		{ "ChampiPied", 98, 3, 70, 3, 104, 14, C.pied },
		{ "ChampiChapeau", 94, 11, 66, 11, 98, 6, C.champi, NEON },
	}
	yeux(l, 71, 85, 94, 99, 4)
	ANIMAUX.SourisDesMousses = {
		rang = 1,
		rarete = "Commun",
		nom = "Souris des mousses",
		phrase = "Elle dort sous les champignons",
		parties = l,
	}
end

-- 2. Luciole géante (Commun) : un gros insecte dont le ventre s'allume
do
	local C = { noir = "#3A3448", luciole = "#E8FF80", col = "#E8704A", elytre = "#2A6A58", aile = "#40C8B8" }
	C.bois, C.mousse = "#6A4A30", "#5AA878"
	local l = {
		{ "Socle", 54, 52, 36, 66, 120, 8, C.bois },
		{ "Mousse", 56, 48, 38, 62, 118, 3, C.mousse },
		{ "Corps", 72, 16, 66, 16, 92, 12, C.noir },
		{ "Abdomen", 70, 20, 44, 24, 94, 14, C.luciole, NEON },
		{ "Bande", 69, 22, 60, 3, 93, 16, C.noir },
		{ "Collerette", 71, 18, 78, 6, 90, 12, C.col },
		{ "Tete", 74, 12, 82, 8, 92, 10, C.noir },
		{ "AntenneG", 74, 2, 88, 2, 80, 12, C.noir },
		{ "AntenneGBout", 72, 2, 90, 4, 78, 3, C.noir },
		{ "AntenneD", 84, 2, 88, 2, 80, 12, C.noir },
		{ "AntenneDBout", 86, 2, 90, 4, 78, 3, C.noir },
		{ "ElytreG", 62, 10, 50, 26, 86, 3, C.elytre },
		{ "ElytreD", 88, 10, 50, 26, 86, 3, C.elytre },
		{ "AileG", 56, 8, 54, 22, 84, 2, C.aile },
		{ "AileD", 96, 8, 54, 22, 84, 2, C.aile },
		{ "PatteG1", 68, 4, 80, 2, 104, 14, C.noir },
		{ "PatteG2", 66, 6, 70, 2, 104, 14, C.noir },
		{ "PatteG3", 66, 6, 58, 2, 104, 14, C.noir },
		{ "PatteD1", 88, 4, 80, 2, 104, 14, C.noir },
		{ "PatteD2", 88, 6, 70, 2, 104, 14, C.noir },
		{ "PatteD3", 88, 6, 58, 2, 104, 14, C.noir },
	}
	yeux(l, 73, 82, 90, 94, 5)
	ANIMAUX.LucioleGeante = {
		rang = 2,
		rarete = "Commun",
		nom = "Luciole géante",
		phrase = "Elle éclaire la forêt la nuit",
		parties = l,
	}
end

-- 3. Crapaud champignon (Peu commun) : un champignon rose lumineux lui a poussé sur la tête
do
	local C = { peau = "#7A8A4A", peauF = "#5A6A32", ventre = "#D8D0A0", bouche = "#3A3A22", dore = "#E8B040" }
	C.champi, C.blanc, C.bois, C.mousse = "#FF70C0", "#F0E8D8", "#6A4A30", "#5AA878"
	local l = {
		{ "Socle", 54, 52, 38, 64, 122, 6, C.bois },
		{ "Mousse", 56, 48, 40, 60, 121, 2, C.mousse },
		{ "Corps", 64, 32, 52, 34, 96, 24, C.peau },
		{ "Ventre", 68, 24, 85, 2, 104, 14, C.ventre },
		{ "Tete", 62, 36, 74, 20, 86, 18, C.peau },
		{ "Bouche", 64, 32, 94, 1, 98, 2, C.bouche },
		{ "BosseG", 62, 12, 80, 10, 78, 10, C.peau },
		{ "BosseD", 86, 12, 80, 10, 78, 10, C.peau },
		{ "IrisG", 63, 10, 89, 1, 79, 10, C.dore },
		{ "IrisD", 87, 10, 89, 1, 79, 10, C.dore },
		{ "MainG", 66, 8, 86, 8, 118, 4, C.peauF },
		{ "MainD", 86, 8, 86, 8, 118, 4, C.peauF },
		{ "CuisseG", 58, 10, 54, 20, 104, 16, C.peauF },
		{ "PiedG", 56, 12, 60, 18, 120, 2, C.peauF },
		{ "CuisseD", 92, 10, 54, 20, 104, 16, C.peauF },
		{ "PiedD", 92, 12, 60, 18, 120, 2, C.peauF },
		{ "Verrue1", 70, 4, 60, 4, 94, 3, C.peauF },
		{ "Verrue2", 86, 4, 68, 4, 94, 3, C.peauF },
		{ "ChampiPied", 77, 6, 80, 6, 74, 13, C.blanc },
		{ "ChampiChapeau", 70, 20, 76, 14, 66, 8, C.champi, NEON },
		{ "Point1", 74, 3, 80, 3, 65, 2, C.blanc },
		{ "Point2", 83, 3, 84, 3, 65, 2, C.blanc },
	}
	yeux(l, 64, 88, 91, 80, 8)
	ANIMAUX.CrapaudChampignon = {
		rang = 3,
		rarete = "PeuCommun",
		nom = "Crapaud champignon",
		phrase = "Un champignon lui a poussé sur la tête",
		parties = l,
	}
end

-- 4. Raton lanterne (Peu commun) : un raton laveur assis qui tient une lanterne pleine de lucioles
do
	local C = { gris = "#8A8A90", clair = "#D0D0D4", noir = "#2A2A30", bois = "#6A4A30", luciole = "#E8FF80" }
	C.mousse = "#5AA878"
	local l = {
		{ "Socle", 54, 52, 36, 66, 120, 8, C.bois },
		{ "Mousse", 56, 48, 38, 62, 118, 3, C.mousse },
		{ "Corps", 68, 24, 56, 26, 86, 32, C.gris },
		{ "Poitrail", 72, 16, 81, 2, 90, 22, C.clair },
		{ "Tete", 66, 28, 66, 22, 62, 24, C.gris },
		{ "Masque", 67, 26, 88, 1, 70, 7, C.noir },
		{ "Museau", 74, 12, 88, 4, 77, 8, C.clair },
		{ "Nez", 78, 4, 92, 1, 77, 3, C.noir },
		{ "OreilleG", 67, 8, 72, 6, 54, 9, C.gris },
		{ "OreilleGInt", 68, 6, 78, 1, 56, 6, C.clair },
		{ "OreilleD", 85, 8, 72, 6, 54, 9, C.gris },
		{ "OreilleDInt", 86, 6, 78, 1, 56, 6, C.clair },
		{ "PatteG", 71, 6, 76, 6, 104, 14, C.noir },
		{ "PatteD", 83, 6, 76, 6, 104, 14, C.noir },
		{ "CuisseG", 66, 6, 58, 16, 104, 14, C.gris },
		{ "CuisseD", 88, 6, 58, 16, 104, 14, C.gris },
		{ "Queue", 77, 6, 40, 16, 108, 8, C.gris },
		{ "Anneau1", 76, 8, 46, 3, 107, 10, C.noir },
		{ "Anneau2", 76, 8, 52, 3, 107, 10, C.noir },
		{ "QueueBout", 76, 8, 36, 5, 107, 10, C.noir },
		{ "BrasD", 86, 10, 82, 6, 90, 5, C.gris },
		{ "Anse", 96, 2, 84, 2, 92, 6, C.bois },
		{ "LanterneToit", 91, 12, 79, 12, 98, 3, C.bois },
		{ "LanterneCage", 92, 10, 80, 10, 100, 14, C.bois },
		{ "LanterneLumiere", 91, 12, 82, 6, 102, 10, C.luciole, NEON },
	}
	yeux(l, 69, 85, 89, 71, 5)
	ANIMAUX.RatonLanterne = {
		rang = 4,
		rarete = "PeuCommun",
		nom = "Raton lanterne",
		phrase = "Il garde des lucioles dans sa lanterne",
		parties = l,
	}
end

-- 5. Biche de mousse (Rare) : mousse et champignons lumineux sur le dos, une couronne de fleurs
do
	local C = { fauve = "#B88A5A", creme = "#F0E0C8", nez = "#3A2A20", sabot = "#4A3424", blanc = "#FFFFFF" }
	C.mousse, C.mousseF, C.champi, C.turquoise, C.bois = "#5AA878", "#3A7A58", "#FF70C0", "#40C8B8", "#6A4A30"
	local l = {
		{ "Socle", 46, 68, 20, 110, 120, 8, C.bois },
		{ "Mousse", 48, 64, 22, 106, 118, 3, C.mousse },
		{ "Corps", 66, 28, 40, 54, 68, 26, C.fauve },
		{ "Ventre", 65, 30, 46, 42, 92, 4, C.creme },
		{ "Poitrail", 72, 16, 94, 1, 70, 14, C.creme },
		{ "Cou", 70, 20, 88, 14, 50, 26, C.fauve },
		{ "Tete", 71, 18, 98, 16, 36, 16, C.fauve },
		{ "Museau", 73, 14, 112, 10, 42, 10, C.fauve },
		{ "Nez", 75, 10, 122, 1, 43, 4, C.nez },
		{ "OreilleG", 62, 9, 102, 4, 32, 8, C.fauve },
		{ "OreilleD", 89, 9, 102, 4, 32, 8, C.fauve },
		{ "MousseDos1", 65, 30, 50, 18, 66, 6, C.mousse },
		{ "MousseDos2", 65, 30, 74, 12, 66, 5, C.mousseF },
		{ "Champi1", 70, 6, 56, 6, 60, 6, C.champi, NEON },
		{ "Champi2", 82, 6, 78, 6, 61, 5, C.champi, NEON },
		{ "Fleur1", 72, 4, 104, 4, 33, 4, C.turquoise, NEON },
		{ "Fleur2", 84, 4, 104, 4, 33, 4, C.champi, NEON },
		{ "Tache1", 65, 1, 60, 4, 76, 3, C.blanc },
		{ "Tache2", 94, 1, 66, 4, 78, 3, C.blanc },
		{ "PatteAvG", 68, 6, 86, 6, 92, 24, C.fauve },
		{ "SabotAvG", 68, 6, 86, 7, 116, 4, C.sabot },
		{ "PatteAvD", 86, 6, 86, 6, 92, 24, C.fauve },
		{ "SabotAvD", 86, 6, 86, 7, 116, 4, C.sabot },
		{ "CuisseArG", 65, 9, 42, 16, 76, 22, C.fauve },
		{ "PatteArG", 68, 6, 44, 6, 92, 24, C.fauve },
		{ "SabotArG", 68, 6, 44, 7, 116, 4, C.sabot },
		{ "CuisseArD", 86, 9, 42, 16, 76, 22, C.fauve },
		{ "PatteArD", 86, 6, 44, 6, 92, 24, C.fauve },
		{ "SabotArD", 86, 6, 44, 7, 116, 4, C.sabot },
		{ "Queue", 76, 8, 36, 6, 70, 8, C.blanc },
	}
	yeux(l, 71, 85, 114, 38, 4)
	ANIMAUX.BicheDeMousse =
		{ rang = 5, rarete = "Rare", nom = "Biche de mousse", phrase = "La mousse pousse sur son dos", parties = l }
end

-- 6. Paon turquoise (Rare) : sa roue verte est semée d'ocelles roses qui brillent
do
	local C = { turquoise = "#2A9A9A", bleu = "#2A6AC8", bec = "#C8B898", roue = "#2A7A5A", aile = "#8A6A4A" }
	C.bord, C.ocelle, C.patte, C.bois, C.mousse = "#40C8B8", "#FF70C0", "#8A8A90", "#6A4A30", "#5AA878"
	local l = {
		{ "Socle", 46, 68, 22, 104, 120, 8, C.bois },
		{ "Mousse", 48, 64, 24, 100, 118, 3, C.mousse },
		{ "Corps", 72, 16, 58, 22, 80, 22, C.turquoise },
		{ "Poitrail", 73, 14, 80, 2, 82, 18, C.bleu },
		{ "Cou", 74, 12, 72, 10, 60, 24, C.bleu },
		{ "Tete", 74, 12, 74, 12, 52, 12, C.bleu },
		{ "Bec", 78, 4, 86, 5, 58, 3, C.bec },
		{ "Aigrette1", 76, 2, 78, 2, 44, 8, C.turquoise },
		{ "Aigrette1Bout", 75, 4, 77, 4, 42, 3, C.bord, NEON },
		{ "Aigrette2", 82, 2, 78, 2, 44, 8, C.turquoise },
		{ "Aigrette2Bout", 81, 4, 77, 4, 42, 3, C.bord, NEON },
		{ "RoueHaut", 56, 48, 40, 4, 28, 10, C.roue },
		{ "RoueMilieu", 46, 68, 40, 4, 38, 12, C.roue },
		{ "RoueBas", 40, 80, 40, 4, 50, 30, C.roue },
		{ "RoueBas2", 48, 64, 40, 4, 80, 14, C.roue },
		{ "RoueBord", 58, 44, 39, 6, 26, 3, C.bord },
		{ "Ocelle1", 46, 8, 44, 1, 56, 8, C.ocelle, NEON },
		{ "Ocelle2", 58, 8, 44, 1, 40, 8, C.ocelle, NEON },
		{ "Ocelle3", 76, 8, 44, 1, 30, 7, C.ocelle, NEON },
		{ "Ocelle4", 94, 8, 44, 1, 40, 8, C.ocelle, NEON },
		{ "Ocelle5", 106, 8, 44, 1, 56, 8, C.ocelle, NEON },
		{ "Ocelle6", 50, 8, 44, 1, 74, 8, C.ocelle, NEON },
		{ "Ocelle7", 102, 8, 44, 1, 74, 8, C.ocelle, NEON },
		{ "AileG", 70, 3, 60, 18, 82, 14, C.aile },
		{ "AileD", 87, 3, 60, 18, 82, 14, C.aile },
		{ "PatteG", 74, 3, 68, 3, 102, 16, C.patte },
		{ "PatteD", 83, 3, 68, 3, 102, 16, C.patte },
	}
	yeux(l, 74, 83, 86, 55, 3)
	ANIMAUX.PaonTurquoise =
		{ rang = 6, rarete = "Rare", nom = "Paon turquoise", phrase = "Sa roue brille dans le noir", parties = l }
end

-- 7. Élan des racines (Épique) : ses bois sont des racines couvertes de mousse et de champignons
do
	local C = { brun = "#5A3A28", brunF = "#3A2618", museau = "#6A4A34", racine = "#8A6A48", sabot = "#2A1C12" }
	C.mousse, C.champi, C.bois = "#5AA878", "#FF70C0", "#6A4A30"
	local l = {
		{ "Socle", 42, 76, 16, 118, 120, 8, C.bois },
		{ "Mousse", 44, 72, 18, 114, 118, 3, C.mousse },
		{ "Corps", 64, 32, 38, 58, 64, 30, C.brun },
		{ "Ventre", 65, 30, 44, 46, 93, 4, C.brunF },
		{ "Garrot", 65, 30, 76, 18, 60, 10, C.brun },
		{ "MousseDos", 63, 34, 46, 24, 62, 4, C.mousse },
		{ "Cou", 70, 20, 88, 14, 50, 24, C.brun },
		{ "Tete", 71, 18, 96, 16, 42, 16, C.brun },
		{ "Museau", 72, 16, 112, 12, 48, 12, C.museau },
		{ "Naseaux", 74, 12, 124, 1, 52, 4, C.sabot },
		{ "Fanon", 76, 8, 100, 6, 58, 10, C.brunF },
		{ "OreilleG", 62, 9, 100, 4, 40, 6, C.brun },
		{ "OreilleD", 89, 9, 100, 4, 40, 6, C.brun },
		{ "BoisG1", 66, 6, 102, 6, 30, 13, C.racine },
		{ "BoisG2", 50, 16, 101, 8, 26, 6, C.racine },
		{ "BoisG3", 48, 4, 101, 6, 16, 10, C.racine },
		{ "BoisG4", 56, 4, 102, 4, 18, 8, C.racine },
		{ "BoisD1", 88, 6, 102, 6, 30, 13, C.racine },
		{ "BoisD2", 94, 16, 101, 8, 26, 6, C.racine },
		{ "BoisD3", 108, 4, 101, 6, 16, 10, C.racine },
		{ "BoisD4", 100, 4, 102, 4, 18, 8, C.racine },
		{ "MousseG", 51, 10, 100, 10, 25, 2, C.mousse },
		{ "MousseD", 99, 10, 100, 10, 25, 2, C.mousse },
		{ "ChampiG", 53, 4, 103, 3, 20, 6, C.champi, NEON },
		{ "ChampiD", 103, 4, 103, 3, 20, 6, C.champi, NEON },
		{ "PatteAvG", 67, 7, 86, 7, 92, 24, C.brun },
		{ "SabotAvG", 67, 7, 86, 8, 116, 4, C.sabot },
		{ "PatteAvD", 86, 7, 86, 7, 92, 24, C.brun },
		{ "SabotAvD", 86, 7, 86, 8, 116, 4, C.sabot },
		{ "CuisseArG", 64, 10, 40, 18, 70, 26, C.brun },
		{ "PatteArG", 67, 7, 42, 7, 92, 24, C.brun },
		{ "SabotArG", 67, 7, 42, 8, 116, 4, C.sabot },
		{ "CuisseArD", 86, 10, 40, 18, 70, 26, C.brun },
		{ "PatteArD", 86, 7, 42, 7, 92, 24, C.brun },
		{ "SabotArD", 86, 7, 42, 8, 116, 4, C.sabot },
		{ "Queue", 76, 8, 34, 5, 66, 6, C.brunF },
	}
	yeux(l, 71, 85, 112, 43, 4)
	ANIMAUX.ElanDesRacines =
		{ rang = 7, rarete = "Epique", nom = "Élan des racines", phrase = "Ses bois sont des racines", parties = l }
end

-- 8. Renard à trois queues (Mythique) : pelage crème, marques turquoise, trois queues au bout rose lumineux
do
	local C = { creme = "#F4ECE0", blanc = "#FFFFFF", nez = "#2A2A30", turquoise = "#40C8B8", rose = "#FF70C0" }
	C.pied, C.bois, C.mousse = "#F0E8D8", "#6A4A30", "#5AA878"
	local l = {
		{ "Socle", 40, 80, 10, 126, 120, 8, C.bois },
		{ "Mousse", 42, 76, 12, 122, 118, 3, C.mousse },
		{ "ChampiPied1", 46, 3, 110, 3, 110, 8, C.pied },
		{ "ChampiChapeau1", 43, 9, 107, 9, 106, 5, C.rose, NEON },
		{ "ChampiPied2", 112, 3, 20, 3, 112, 6, C.pied },
		{ "ChampiChapeau2", 109, 9, 17, 9, 108, 4, C.turquoise, NEON },
		{ "Corps", 66, 28, 46, 46, 80, 22, C.creme },
		{ "Poitrail", 70, 20, 90, 4, 82, 20, C.blanc },
		{ "Tete", 67, 26, 88, 20, 60, 22, C.creme },
		{ "Museau", 73, 14, 108, 10, 72, 8, C.blanc },
		{ "Nez", 77, 6, 118, 1, 72, 3, C.nez },
		{ "Marque", 78, 4, 108, 1, 62, 6, C.rose, NEON },
		{ "OreilleG", 67, 9, 94, 5, 46, 15, C.creme },
		{ "OreilleGInt", 68, 7, 99, 1, 49, 10, C.turquoise },
		{ "OreilleD", 84, 9, 94, 5, 46, 15, C.creme },
		{ "OreilleDInt", 85, 7, 99, 1, 49, 10, C.turquoise },
		{ "PatteAvG", 70, 6, 88, 6, 100, 18, C.creme },
		{ "ChaussetteAvG", 69, 8, 87, 8, 112, 6, C.turquoise },
		{ "PatteAvD", 84, 6, 88, 6, 100, 18, C.creme },
		{ "ChaussetteAvD", 83, 8, 87, 8, 112, 6, C.turquoise },
		{ "CuisseArG", 67, 8, 46, 16, 84, 20, C.creme },
		{ "PatteArG", 70, 6, 48, 6, 100, 18, C.creme },
		{ "ChaussetteArG", 69, 8, 47, 8, 112, 6, C.turquoise },
		{ "CuisseArD", 85, 8, 46, 16, 84, 20, C.creme },
		{ "PatteArD", 84, 6, 48, 6, 100, 18, C.creme },
		{ "ChaussetteArD", 83, 8, 47, 8, 112, 6, C.turquoise },
		{ "QueueM1", 74, 12, 28, 20, 76, 12, C.creme },
		{ "QueueM2", 75, 10, 22, 10, 56, 22, C.creme },
		{ "QueueMBout", 74, 12, 21, 10, 48, 10, C.rose, NEON },
		{ "QueueG1", 64, 10, 30, 18, 74, 10, C.creme },
		{ "QueueG2", 56, 10, 26, 10, 60, 16, C.creme },
		{ "QueueGBout", 54, 10, 25, 10, 52, 10, C.rose, NEON },
		{ "QueueD1", 86, 10, 30, 18, 74, 10, C.creme },
		{ "QueueD2", 94, 10, 26, 10, 60, 16, C.creme },
		{ "QueueDBout", 96, 10, 25, 10, 52, 10, C.rose, NEON },
	}
	yeux(l, 70, 85, 108, 64, 5, C.turquoise)
	ANIMAUX.RenardTroisQueues = {
		rang = 8,
		rarete = "Mythique",
		nom = "Renard à trois queues",
		phrase = "Trois queues qui brillent",
		parties = l,
	}
end

-- 9. Tortue arbre-monde (Secret) : une tortue géante qui porte un arbre sur sa carapace moussue
do
	local C = { carapace = "#5A6A3A", bord = "#3A4A28", peau = "#7A8A5A", mousseC = "#6AC898" }
	C.mousse, C.mousseF, C.rose, C.turquoise, C.bois = "#5AA878", "#3A7A58", "#FF70C0", "#40C8B8", "#6A4A30"
	local l = {
		{ "Socle", 36, 88, 16, 118, 120, 8, C.bois },
		{ "Mousse", 38, 84, 18, 114, 118, 3, C.mousse },
		{ "Corps", 52, 56, 36, 68, 76, 34, C.carapace },
		{ "CarapaceBord", 50, 60, 34, 72, 104, 6, C.bord },
		{ "MousseCarapace", 54, 52, 40, 60, 73, 5, C.mousse },
		{ "Tete", 66, 28, 104, 22, 84, 22, C.peau },
		{ "Bec", 68, 24, 126, 3, 96, 8, C.carapace },
		{ "PatteAvG", 52, 16, 96, 14, 104, 14, C.peau },
		{ "PatteAvD", 92, 16, 96, 14, 104, 14, C.peau },
		{ "PatteArG", 52, 16, 40, 14, 104, 14, C.peau },
		{ "PatteArD", 92, 16, 40, 14, 104, 14, C.peau },
		{ "Queue", 76, 8, 28, 8, 98, 6, C.peau },
		{ "Tronc", 74, 12, 62, 12, 30, 44, C.bois },
		{ "Racine1", 64, 10, 60, 16, 68, 6, C.bois },
		{ "Racine2", 86, 10, 60, 16, 68, 6, C.bois },
		{ "Feuillage1", 56, 48, 50, 36, 10, 22, C.mousse },
		{ "Feuillage2", 62, 36, 56, 24, 2, 10, C.mousseC },
		{ "Feuillage3", 52, 56, 54, 28, 24, 8, C.mousseF },
		{ "Lumiere1", 51, 2, 62, 4, 26, 4, C.rose, NEON },
		{ "Lumiere2", 107, 2, 62, 4, 26, 4, C.rose, NEON },
		{ "Lumiere3", 70, 4, 86, 1, 18, 4, C.rose, NEON },
		{ "Lumiere4", 86, 4, 86, 1, 12, 4, C.turquoise, NEON },
		{ "Champi", 60, 6, 90, 6, 68, 6, C.rose, NEON },
	}
	yeux(l, 68, 88, 126, 88, 6)
	ANIMAUX.TortueArbreMonde = {
		rang = 0,
		rarete = "Secret",
		nom = "Tortue arbre-monde",
		phrase = "Elle porte un arbre sur son dos",
		parties = l,
	}
end

-- Construction
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local dossier
if AJOUTER then
	local assets = RS:FindFirstChild("Assets") or Instance.new("Folder")
	assets.Name = "Assets"
	assets.Parent = RS
	dossier = assets:FindFirstChild("Animaux")
	if not dossier then
		dossier = Instance.new("Folder")
		dossier.Name = "Animaux"
		dossier.Parent = assets
	end
else
	dossier = SS:FindFirstChild("AnimauxApercu")
	if not dossier then
		dossier = Instance.new("Folder")
		dossier.Name = "AnimauxApercu"
		dossier.Parent = SS
	end
end

local bilan = {}
for id, a in ANIMAUX do
	local ancien = dossier:FindFirstChild(id)
	if ancien then
		ancien:Destroy()
	end
	-- Centre du corps en profil : l'origine du modèle en Z
	local pc
	for _, p in a.parties do
		if p[1] == "Corps" then
			pc = p[4] + p[5] / 2
		end
	end
	local m = Instance.new("Model")
	m.Name = id
	local corps
	for _, p in a.parties do
		local part = partie(m, pc, p)
		if p[1] == "Corps" then
			corps = part
		end
	end
	m.PrimaryPart = corps
	-- Pivot du modèle au sol, sous le centre du corps : PivotTo pose l'animal sur ses pattes
	corps.PivotOffset = corps.CFrame:Inverse() * CFrame.new(corps.Position.X, 0, corps.Position.Z)
	m:SetAttribute("Espece", id)
	m:SetAttribute("Zone", ZONE)
	m:SetAttribute("Rang", a.rang)
	m:SetAttribute("Rarete", a.rarete)
	m.Parent = dossier
	table.insert(bilan, id .. "=" .. #a.parties)
end
table.sort(bilan)
return table.concat(bilan, ", ")
