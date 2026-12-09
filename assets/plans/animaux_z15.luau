--!nocheck
-- T-615 (partie animaux) : construit les 9 animaux de la zone 15 (Forêt enchantée).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 15 seulement.
-- AJOUTER = false : aperçu dans ServerStorage.AnimauxApercu, hors du jeu. AJOUTER = true : ReplicatedStorage.Assets.Animaux
-- (à faire en accord avec P1, qui refait le format des plans d'animaux : taille selon le rang, articulations).
--
-- Style « réaliste féerique » (choix de Loucas, 2026-12-07, comme les zones 11 à 14) : vraies proportions et vrais pelages,
-- de la forêt enchantée (mousse, racines, champignons roses et lucioles en Neon). Yeux lisibles (reflet blanc), pas de joues roses.
-- Ils sont posés directement au sol, sans socle (choix de Loucas, 2026-12-09).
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
-- Arêtes arrondies en escalier (demande de KHALDI, 2026-12-09, comme la zone 1) : un bloc d'au moins 6 px
-- d'épaisseur devient trois blocs croisés (arêtes coupées de r) et un quatrième en retrait de r / 2, pour qu'une grande
-- taille (Colossal, Titan) ne montre pas un gros pavé. Le cœur garde le nom et toute la hauteur ; le Neon reste un cube.
-- inclinaison (p[10], radians, facultative) penche le haut du bloc vers l'avant (cous penchés, voir incline).
local function partie(modele: Model, pc: number, p)
	local w, h, d = p[3], p[7], p[5]
	local cf = CFrame.new((p[2] + w / 2 - 80) * S, (128 - (p[6] + h / 2)) * S, -((p[4] + d / 2) - pc) * S)
		* CFrame.Angles(-(p[10] or 0), 0, 0)
	local function bloc(nom, x, y, z)
		local part = Instance.new("Part")
		part.Name = nom
		part.Size = Vector3.new(x, y, z) * S
		part.CFrame = cf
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
	local m = math.min(w, h, d)
	local r = math.floor(m * 0.22 + 0.5)
	if p[9] == Enum.Material.Neon or m < 6 or r < 1 then
		return bloc(p[1], w, h, d)
	end
	local coeur = bloc(p[1], w - 2 * r, h, d - 2 * r)
	bloc(p[1] .. "_X", w, h - 2 * r, d - 2 * r)
	bloc(p[1] .. "_Z", w - 2 * r, h - 2 * r, d)
	if r >= 2 then
		bloc(p[1] .. "_R", w - r, h - r, d - r)
	end
	return coeur
end

-- Bloc penché le long d'un axe de profil A -> B ({ pz, hauteur au-dessus du sol }, en px de planche) : un cou en pente
-- au lieu d'une colonne ou d'un escalier de cubes. ep = épaisseur perpendiculaire à l'axe ; decal = décalage
-- perpendiculaire (+ vers la gorge, - vers la nuque) ; s0..s1 = portion de l'axe couverte (tout l'axe par défaut).
local function incline(liste, nom, fx, fw, A, B, ep, decal, s0, s1, couleur, matiere)
	local df, du = B[1] - A[1], B[2] - A[2]
	local long = math.sqrt(df * df + du * du)
	df, du = df / long, du / long
	s0, s1 = s0 or 0, s1 or long
	local s = (s0 + s1) / 2
	local f, u = A[1] + df * s + du * decal, A[2] + du * s - df * decal
	local L = s1 - s0
	table.insert(liste, { nom, fx, fw, f - ep / 2, ep, 128 - u - L / 2, L, couleur, matiere, math.atan2(df, du) })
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
		{ "Corps", 68, 24, 52, 30, 108, 20, C.pelage },
		{ "MousseDos", 67, 26, 56, 22, 106, 6, C.mousse },
		{ "Tete", 70, 20, 80, 14, 106, 16, C.pelage },
		{ "Museau", 74, 12, 94, 6, 112, 8, C.clair },
		{ "Nez", 77, 6, 100, 2, 113, 3, C.rose },
		{ "OreilleG", 64, 10, 84, 4, 96, 12, C.pelage },
		{ "OreilleGInt", 66, 6, 88, 1, 98, 8, C.rose },
		{ "OreilleD", 86, 10, 84, 4, 96, 12, C.pelage },
		{ "OreilleDInt", 88, 6, 88, 1, 98, 8, C.rose },
		{ "PatteAvG", 71, 5, 88, 5, 122, 6, C.rose },
		{ "PatteAvD", 84, 5, 88, 5, 122, 6, C.rose },
		{ "PatteArG", 69, 6, 54, 8, 122, 6, C.rose },
		{ "PatteArD", 85, 6, 54, 8, 122, 6, C.rose },
		{ "Queue", 78, 4, 36, 16, 122, 3, C.rose },
		{ "ChampiPied", 98, 3, 70, 3, 114, 14, C.pied },
		{ "ChampiChapeau", 94, 11, 66, 11, 108, 6, C.champi, NEON },
	}
	yeux(l, 71, 85, 94, 109, 4)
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
		{ "Corps", 72, 16, 66, 16, 102, 12, C.noir },
		{ "Abdomen", 70, 20, 44, 24, 104, 14, C.luciole, NEON },
		{ "Bande", 69, 22, 60, 3, 103, 16, C.noir },
		{ "Collerette", 71, 18, 78, 6, 100, 12, C.col },
		{ "Tete", 74, 12, 82, 8, 102, 10, C.noir },
		{ "AntenneG", 74, 2, 88, 2, 90, 12, C.noir },
		{ "AntenneGBout", 72, 2, 90, 4, 88, 3, C.noir },
		{ "AntenneD", 84, 2, 88, 2, 90, 12, C.noir },
		{ "AntenneDBout", 86, 2, 90, 4, 88, 3, C.noir },
		{ "ElytreG", 62, 10, 50, 26, 96, 3, C.elytre },
		{ "ElytreD", 88, 10, 50, 26, 96, 3, C.elytre },
		{ "AileG", 56, 8, 54, 22, 94, 2, C.aile },
		{ "AileD", 96, 8, 54, 22, 94, 2, C.aile },
		{ "PatteG1", 68, 4, 80, 2, 114, 14, C.noir },
		{ "PatteG2", 66, 6, 70, 2, 114, 14, C.noir },
		{ "PatteG3", 66, 6, 58, 2, 114, 14, C.noir },
		{ "PatteD1", 88, 4, 80, 2, 114, 14, C.noir },
		{ "PatteD2", 88, 6, 70, 2, 114, 14, C.noir },
		{ "PatteD3", 88, 6, 58, 2, 114, 14, C.noir },
	}
	yeux(l, 73, 82, 90, 104, 5)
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
		{ "Corps", 64, 32, 52, 34, 102, 24, C.peau },
		{ "Ventre", 68, 24, 85, 2, 110, 14, C.ventre },
		{ "Tete", 62, 36, 74, 20, 92, 18, C.peau },
		{ "Bouche", 64, 32, 94, 1, 104, 2, C.bouche },
		{ "BosseG", 62, 12, 80, 10, 84, 10, C.peau },
		{ "BosseD", 86, 12, 80, 10, 84, 10, C.peau },
		{ "IrisG", 63, 10, 89, 1, 85, 10, C.dore },
		{ "IrisD", 87, 10, 89, 1, 85, 10, C.dore },
		{ "MainG", 66, 8, 86, 8, 124, 4, C.peauF },
		{ "MainD", 86, 8, 86, 8, 124, 4, C.peauF },
		{ "CuisseG", 58, 10, 54, 20, 110, 16, C.peauF },
		{ "PiedG", 56, 12, 60, 18, 126, 2, C.peauF },
		{ "CuisseD", 92, 10, 54, 20, 110, 16, C.peauF },
		{ "PiedD", 92, 12, 60, 18, 126, 2, C.peauF },
		{ "Verrue1", 70, 4, 60, 4, 100, 3, C.peauF },
		{ "Verrue2", 86, 4, 68, 4, 100, 3, C.peauF },
		{ "ChampiPied", 77, 6, 80, 6, 80, 13, C.blanc },
		{ "ChampiChapeau", 70, 20, 76, 14, 72, 8, C.champi, NEON },
		{ "Point1", 74, 3, 80, 3, 71, 2, C.blanc },
		{ "Point2", 83, 3, 84, 3, 71, 2, C.blanc },
	}
	yeux(l, 64, 88, 91, 86, 8)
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
		{ "Corps", 68, 24, 56, 26, 96, 32, C.gris },
		{ "Poitrail", 72, 16, 81, 2, 100, 22, C.clair },
		{ "Tete", 66, 28, 66, 22, 72, 24, C.gris },
		{ "Masque", 67, 26, 88, 1, 80, 7, C.noir },
		{ "Museau", 74, 12, 88, 4, 87, 8, C.clair },
		{ "Nez", 78, 4, 92, 1, 87, 3, C.noir },
		{ "OreilleG", 67, 8, 72, 6, 64, 9, C.gris },
		{ "OreilleGInt", 68, 6, 78, 1, 66, 6, C.clair },
		{ "OreilleD", 85, 8, 72, 6, 64, 9, C.gris },
		{ "OreilleDInt", 86, 6, 78, 1, 66, 6, C.clair },
		{ "PatteG", 71, 6, 76, 6, 114, 14, C.noir },
		{ "PatteD", 83, 6, 76, 6, 114, 14, C.noir },
		{ "CuisseG", 66, 6, 58, 16, 114, 14, C.gris },
		{ "CuisseD", 88, 6, 58, 16, 114, 14, C.gris },
		{ "Queue", 77, 6, 40, 16, 118, 8, C.gris },
		{ "Anneau1", 76, 8, 46, 3, 117, 10, C.noir },
		{ "Anneau2", 76, 8, 52, 3, 117, 10, C.noir },
		{ "QueueBout", 76, 8, 36, 5, 117, 10, C.noir },
		{ "BrasD", 86, 10, 82, 6, 100, 5, C.gris },
		{ "Anse", 96, 2, 84, 2, 102, 6, C.bois },
		{ "LanterneToit", 91, 12, 79, 12, 108, 3, C.bois },
		{ "LanterneCage", 92, 10, 80, 10, 110, 14, C.bois },
		{ "LanterneLumiere", 91, 12, 82, 6, 112, 10, C.luciole, NEON },
	}
	yeux(l, 69, 85, 89, 81, 5)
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
		{ "Corps", 66, 28, 40, 54, 76, 26, C.fauve },
		{ "Ventre", 65, 30, 46, 42, 100, 4, C.creme },
		{ "Poitrail", 72, 16, 94, 1, 78, 14, C.creme },
		{ "Tete", 71, 18, 98, 16, 44, 16, C.fauve },
		{ "Museau", 73, 14, 112, 10, 50, 10, C.fauve },
		{ "Nez", 75, 10, 122, 1, 51, 4, C.nez },
		{ "OreilleG", 62, 9, 102, 4, 40, 8, C.fauve },
		{ "OreilleD", 89, 9, 102, 4, 40, 8, C.fauve },
		{ "MousseDos1", 65, 30, 50, 18, 74, 6, C.mousse },
		{ "MousseDos2", 65, 30, 74, 12, 74, 5, C.mousseF },
		{ "Champi1", 70, 6, 56, 6, 68, 6, C.champi, NEON },
		{ "Champi2", 82, 6, 78, 6, 69, 5, C.champi, NEON },
		{ "Fleur1", 72, 4, 104, 4, 41, 4, C.turquoise, NEON },
		{ "Fleur2", 84, 4, 104, 4, 41, 4, C.champi, NEON },
		{ "Tache1", 65, 1, 60, 4, 84, 3, C.blanc },
		{ "Tache2", 94, 1, 66, 4, 86, 3, C.blanc },
		{ "PatteAvG", 68, 6, 86, 6, 100, 24, C.fauve },
		{ "SabotAvG", 68, 6, 86, 7, 124, 4, C.sabot },
		{ "PatteAvD", 86, 6, 86, 6, 100, 24, C.fauve },
		{ "SabotAvD", 86, 6, 86, 7, 124, 4, C.sabot },
		{ "CuisseArG", 65, 9, 42, 16, 84, 22, C.fauve },
		{ "PatteArG", 68, 6, 44, 6, 100, 24, C.fauve },
		{ "SabotArG", 68, 6, 44, 7, 124, 4, C.sabot },
		{ "CuisseArD", 86, 9, 42, 16, 84, 22, C.fauve },
		{ "PatteArD", 86, 6, 44, 6, 100, 24, C.fauve },
		{ "SabotArD", 86, 6, 44, 7, 124, 4, C.sabot },
		{ "Queue", 76, 8, 36, 6, 78, 8, C.blanc },
	}
	yeux(l, 71, 85, 114, 46, 4)
	-- Cou penché (demande de KHALDI, 2026-12-09) : de l'épaule au dessous de la tête au lieu d'une colonne de cubes
	local A, B = { 88, 46 }, { 104, 74 }
	incline(l, "Cou", 71, 18, A, B, 12, 0, nil, nil, C.fauve)
	incline(l, "CouBase", 70, 20, A, B, 16, 0, 0, 10, C.fauve)
	incline(l, "Gorge", 74, 12, A, B, 2, 6.5, 12, 26, C.creme)
	ANIMAUX.BicheDeMousse =
		{ rang = 5, rarete = "Rare", nom = "Biche de mousse", phrase = "La mousse pousse sur son dos", parties = l }
end

-- 6. Paon turquoise (Rare) : sa roue verte est semée d'ocelles roses qui brillent
do
	local C = { turquoise = "#2A9A9A", bleu = "#2A6AC8", bec = "#C8B898", roue = "#2A7A5A", aile = "#8A6A4A" }
	C.bord, C.ocelle, C.patte, C.bois, C.mousse = "#40C8B8", "#FF70C0", "#8A8A90", "#6A4A30", "#5AA878"
	local l = {
		{ "Corps", 72, 16, 58, 22, 90, 22, C.turquoise },
		{ "Poitrail", 73, 14, 80, 2, 92, 18, C.bleu },
		{ "Cou", 74, 12, 72, 10, 70, 24, C.bleu },
		{ "Tete", 74, 12, 74, 12, 62, 12, C.bleu },
		{ "Bec", 78, 4, 86, 5, 68, 3, C.bec },
		{ "Aigrette1", 76, 2, 78, 2, 54, 8, C.turquoise },
		{ "Aigrette1Bout", 75, 4, 77, 4, 52, 3, C.bord, NEON },
		{ "Aigrette2", 82, 2, 78, 2, 54, 8, C.turquoise },
		{ "Aigrette2Bout", 81, 4, 77, 4, 52, 3, C.bord, NEON },
		{ "RoueHaut", 56, 48, 40, 4, 38, 10, C.roue },
		{ "RoueMilieu", 46, 68, 40, 4, 48, 12, C.roue },
		{ "RoueBas", 40, 80, 40, 4, 60, 30, C.roue },
		{ "RoueBas2", 48, 64, 40, 4, 90, 14, C.roue },
		{ "RoueBord", 58, 44, 39, 6, 36, 3, C.bord },
		{ "Ocelle1", 46, 8, 44, 1, 66, 8, C.ocelle, NEON },
		{ "Ocelle2", 58, 8, 44, 1, 50, 8, C.ocelle, NEON },
		{ "Ocelle3", 76, 8, 44, 1, 40, 7, C.ocelle, NEON },
		{ "Ocelle4", 94, 8, 44, 1, 50, 8, C.ocelle, NEON },
		{ "Ocelle5", 106, 8, 44, 1, 66, 8, C.ocelle, NEON },
		{ "Ocelle6", 50, 8, 44, 1, 84, 8, C.ocelle, NEON },
		{ "Ocelle7", 102, 8, 44, 1, 84, 8, C.ocelle, NEON },
		{ "AileG", 70, 3, 60, 18, 92, 14, C.aile },
		{ "AileD", 87, 3, 60, 18, 92, 14, C.aile },
		{ "PatteG", 74, 3, 68, 3, 112, 16, C.patte },
		{ "PatteD", 83, 3, 68, 3, 112, 16, C.patte },
	}
	yeux(l, 74, 83, 86, 65, 3)
	ANIMAUX.PaonTurquoise =
		{ rang = 6, rarete = "Rare", nom = "Paon turquoise", phrase = "Sa roue brille dans le noir", parties = l }
end

-- 7. Élan des racines (Épique) : ses bois sont des racines couvertes de mousse et de champignons
do
	local C = { brun = "#5A3A28", brunF = "#3A2618", museau = "#6A4A34", racine = "#8A6A48", sabot = "#2A1C12" }
	C.mousse, C.champi, C.bois = "#5AA878", "#FF70C0", "#6A4A30"
	local l = {
		{ "Corps", 64, 32, 38, 58, 72, 30, C.brun },
		{ "Ventre", 65, 30, 44, 46, 101, 4, C.brunF },
		{ "Garrot", 65, 30, 76, 18, 68, 10, C.brun },
		{ "MousseDos", 63, 34, 46, 24, 70, 4, C.mousse },
		{ "Tete", 71, 18, 96, 16, 50, 16, C.brun },
		{ "Museau", 72, 16, 112, 12, 56, 12, C.museau },
		{ "Naseaux", 74, 12, 124, 1, 60, 4, C.sabot },
		{ "Fanon", 76, 8, 100, 6, 66, 10, C.brunF },
		{ "OreilleG", 62, 9, 100, 4, 48, 6, C.brun },
		{ "OreilleD", 89, 9, 100, 4, 48, 6, C.brun },
		{ "BoisG1", 66, 6, 102, 6, 38, 13, C.racine },
		{ "BoisG2", 50, 16, 101, 8, 34, 6, C.racine },
		{ "BoisG3", 48, 4, 101, 6, 24, 10, C.racine },
		{ "BoisG4", 56, 4, 102, 4, 26, 8, C.racine },
		{ "BoisD1", 88, 6, 102, 6, 38, 13, C.racine },
		{ "BoisD2", 94, 16, 101, 8, 34, 6, C.racine },
		{ "BoisD3", 108, 4, 101, 6, 24, 10, C.racine },
		{ "BoisD4", 100, 4, 102, 4, 26, 8, C.racine },
		{ "MousseG", 51, 10, 100, 10, 33, 2, C.mousse },
		{ "MousseD", 99, 10, 100, 10, 33, 2, C.mousse },
		{ "ChampiG", 53, 4, 103, 3, 28, 6, C.champi, NEON },
		{ "ChampiD", 103, 4, 103, 3, 28, 6, C.champi, NEON },
		{ "PatteAvG", 67, 7, 86, 7, 100, 24, C.brun },
		{ "SabotAvG", 67, 7, 86, 8, 124, 4, C.sabot },
		{ "PatteAvD", 86, 7, 86, 7, 100, 24, C.brun },
		{ "SabotAvD", 86, 7, 86, 8, 124, 4, C.sabot },
		{ "CuisseArG", 64, 10, 40, 18, 78, 26, C.brun },
		{ "PatteArG", 67, 7, 42, 7, 100, 24, C.brun },
		{ "SabotArG", 67, 7, 42, 8, 124, 4, C.sabot },
		{ "CuisseArD", 86, 10, 40, 18, 78, 26, C.brun },
		{ "PatteArD", 86, 7, 42, 7, 100, 24, C.brun },
		{ "SabotArD", 86, 7, 42, 8, 124, 4, C.sabot },
		{ "Queue", 76, 8, 34, 5, 74, 6, C.brunF },
	}
	yeux(l, 71, 85, 112, 51, 4)
	-- Cou penché (demande de KHALDI, 2026-12-09) : de l'épaule au dessous de la tête au lieu d'une colonne de cubes
	local A, B = { 88, 50 }, { 102, 70 }
	incline(l, "Cou", 70, 20, A, B, 14, 0, nil, nil, C.brun)
	incline(l, "CouBase", 69, 22, A, B, 18, 0, 0, 8, C.brun)
	ANIMAUX.ElanDesRacines =
		{ rang = 7, rarete = "Epique", nom = "Élan des racines", phrase = "Ses bois sont des racines", parties = l }
end

-- 8. Renard à trois queues (Mythique) : pelage crème, marques turquoise, trois queues au bout rose lumineux
do
	local C = { creme = "#F4ECE0", blanc = "#FFFFFF", nez = "#2A2A30", turquoise = "#40C8B8", rose = "#FF70C0" }
	C.pied, C.bois, C.mousse = "#F0E8D8", "#6A4A30", "#5AA878"
	local l = {
		{ "ChampiPied1", 46, 3, 110, 3, 120, 8, C.pied },
		{ "ChampiChapeau1", 43, 9, 107, 9, 116, 5, C.rose, NEON },
		{ "ChampiPied2", 112, 3, 20, 3, 122, 6, C.pied },
		{ "ChampiChapeau2", 109, 9, 17, 9, 118, 4, C.turquoise, NEON },
		{ "Corps", 66, 28, 46, 46, 90, 22, C.creme },
		{ "Poitrail", 70, 20, 90, 4, 92, 20, C.blanc },
		{ "Tete", 67, 26, 88, 20, 70, 22, C.creme },
		{ "Museau", 73, 14, 108, 10, 82, 8, C.blanc },
		{ "Nez", 77, 6, 118, 1, 82, 3, C.nez },
		{ "Marque", 78, 4, 108, 1, 72, 6, C.rose, NEON },
		{ "OreilleG", 67, 9, 94, 5, 56, 15, C.creme },
		{ "OreilleGInt", 68, 7, 99, 1, 59, 10, C.turquoise },
		{ "OreilleD", 84, 9, 94, 5, 56, 15, C.creme },
		{ "OreilleDInt", 85, 7, 99, 1, 59, 10, C.turquoise },
		{ "PatteAvG", 70, 6, 88, 6, 110, 18, C.creme },
		{ "ChaussetteAvG", 69, 8, 87, 8, 122, 6, C.turquoise },
		{ "PatteAvD", 84, 6, 88, 6, 110, 18, C.creme },
		{ "ChaussetteAvD", 83, 8, 87, 8, 122, 6, C.turquoise },
		{ "CuisseArG", 67, 8, 46, 16, 94, 20, C.creme },
		{ "PatteArG", 70, 6, 48, 6, 110, 18, C.creme },
		{ "ChaussetteArG", 69, 8, 47, 8, 122, 6, C.turquoise },
		{ "CuisseArD", 85, 8, 46, 16, 94, 20, C.creme },
		{ "PatteArD", 84, 6, 48, 6, 110, 18, C.creme },
		{ "ChaussetteArD", 83, 8, 47, 8, 122, 6, C.turquoise },
		{ "QueueM1", 74, 12, 28, 20, 86, 12, C.creme },
		{ "QueueM2", 75, 10, 22, 10, 66, 22, C.creme },
		{ "QueueMBout", 74, 12, 21, 10, 58, 10, C.rose, NEON },
		{ "QueueG1", 64, 10, 30, 18, 84, 10, C.creme },
		{ "QueueG2", 56, 10, 26, 10, 70, 16, C.creme },
		{ "QueueGBout", 54, 10, 25, 10, 62, 10, C.rose, NEON },
		{ "QueueD1", 86, 10, 30, 18, 84, 10, C.creme },
		{ "QueueD2", 94, 10, 26, 10, 70, 16, C.creme },
		{ "QueueDBout", 96, 10, 25, 10, 62, 10, C.rose, NEON },
	}
	yeux(l, 70, 85, 108, 74, 5, C.turquoise)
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
		{ "Corps", 52, 56, 36, 68, 86, 34, C.carapace },
		{ "CarapaceBord", 50, 60, 34, 72, 114, 6, C.bord },
		{ "MousseCarapace", 54, 52, 40, 60, 83, 5, C.mousse },
		{ "Tete", 66, 28, 104, 22, 94, 22, C.peau },
		{ "Bec", 68, 24, 126, 3, 106, 8, C.carapace },
		{ "PatteAvG", 52, 16, 96, 14, 114, 14, C.peau },
		{ "PatteAvD", 92, 16, 96, 14, 114, 14, C.peau },
		{ "PatteArG", 52, 16, 40, 14, 114, 14, C.peau },
		{ "PatteArD", 92, 16, 40, 14, 114, 14, C.peau },
		{ "Queue", 76, 8, 28, 8, 108, 6, C.peau },
		{ "Tronc", 74, 12, 62, 12, 40, 44, C.bois },
		{ "Racine1", 64, 10, 60, 16, 78, 6, C.bois },
		{ "Racine2", 86, 10, 60, 16, 78, 6, C.bois },
		{ "Feuillage1", 56, 48, 50, 36, 20, 22, C.mousse },
		{ "Feuillage2", 62, 36, 56, 24, 12, 10, C.mousseC },
		{ "Feuillage3", 52, 56, 54, 28, 34, 8, C.mousseF },
		{ "Lumiere1", 51, 2, 62, 4, 36, 4, C.rose, NEON },
		{ "Lumiere2", 107, 2, 62, 4, 36, 4, C.rose, NEON },
		{ "Lumiere3", 70, 4, 86, 1, 28, 4, C.rose, NEON },
		{ "Lumiere4", 86, 4, 86, 1, 22, 4, C.turquoise, NEON },
		{ "Champi", 60, 6, 90, 6, 78, 6, C.rose, NEON },
	}
	yeux(l, 68, 88, 126, 98, 6)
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
