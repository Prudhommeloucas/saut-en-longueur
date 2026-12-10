--!nocheck
-- ATTENTION (D-47, 2026-12-10) : les supports au sol (rocher, bûche, feuille, branche, eau, neige…) ont été retirés à la main
-- dans Assets.Animaux. Relancer ce plan les remettrait : les enlever d'abord ici (voir Registre des modèles).
-- T-607 (partie animaux) : construit les 9 animaux de la zone 8 (Marais) dans ReplicatedStorage.Assets.Animaux.
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 8 seulement.
--
-- Style réaliste (D-36, demande de Loucas, 2026-12-04) : vraies proportions et vraies couleurs, en cubes à studs,
-- avec des yeux lisibles (reflet blanc) et un petit accessoire discret. Pas de joues roses.
--
-- Même repère que animaux_z1 à z4 : chaque Part est décrite vue de face (fx, fw), vue de profil (pz, pw),
-- hauteur (haut, h), en pixels de planche (sol à y = 128). 20 px = 1 stud. L'animal regarde vers -Z (pz grand = devant).
-- Ce fichier est aussi la source de la planche : assets/plans/planche_animaux.ps1 le relit. Garder le format des lignes :
--   { "Nom", fx, fw, pz, pw, haut, h, C.couleur[, NEON] }   et   yeux(l, fxG, fxD, zAvant, haut, taille[, C.couleur])
-- Les détails dépassent d'au moins 1 px de la pièce qu'ils couvrent : jamais deux faces dans le même plan.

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
-- devant l'œil, en haut vers l'extérieur (un reflet qui dépassait sur le côté faisait un trait blanc, air plissé)
local function yeux(l, fxG, fxD, zAvant, haut, t, couleur)
	local c = couleur or OEIL
	table.insert(l, { "OeilG", fxG, t, zAvant - t, t, haut, t, c })
	table.insert(l, { "OeilD", fxD, t, zAvant - t, t, haut, t, c })
	table.insert(l, { "RefletG", fxG + 1, 2, zAvant, 1, haut + 1, 2, REFLET, NEON })
	table.insert(l, { "RefletD", fxD + t - 3, 2, zAvant, 1, haut + 1, 2, REFLET, NEON })
end

local ANIMAUX = {}

-- 1. Libellule (Commun) : posée au sommet d'un roseau
do
	local C = { bleu = "#2A8AC8", fonce = "#1A5A8A", aile = "#CDEBF5", nervure = "#8ABCD0", oeil = "#1E4A6A" }
	C.roseau, C.massette, C.eau = "#7A9A3A", "#6A4428", "#5A9AA0"
	local l = {
		{ "Eau", 52, 56, 44, 56, 126, 2, C.eau },
		{ "Roseau", 78, 4, 80, 4, 66, 60, C.roseau },
		{ "Roseau2", 96, 3, 60, 3, 40, 86, C.roseau },
		{ "Massette", 95, 5, 59, 5, 30, 14, C.massette },
		{ "Roseau3", 60, 3, 70, 3, 70, 56, C.roseau },
		{ "Corps", 78, 4, 40, 40, 60, 4, C.bleu },
		{ "Anneau1", 77, 6, 50, 2, 59, 6, C.fonce },
		{ "Anneau2", 77, 6, 62, 2, 59, 6, C.fonce },
		{ "Thorax", 76, 8, 78, 10, 58, 8, C.fonce },
		{ "Tete", 76, 8, 88, 7, 58, 7, C.bleu },
		{ "OeilG", 74, 4, 90, 6, 56, 6, C.oeil },
		{ "OeilD", 82, 4, 90, 6, 56, 6, C.oeil },
		{ "RefletG", 75, 2, 96, 1, 57, 2, "#FFFFFF", NEON },
		{ "RefletD", 83, 2, 96, 1, 57, 2, "#FFFFFF", NEON },
		{ "AileHG", 50, 26, 82, 6, 59, 2, C.aile },
		{ "AileBG", 52, 24, 74, 6, 60, 2, C.aile },
		{ "AileHD", 84, 26, 82, 6, 59, 2, C.aile },
		{ "AileBD", 84, 24, 74, 6, 60, 2, C.aile },
		{ "NervureG", 54, 20, 84, 2, 58, 1, C.nervure },
		{ "NervureD", 86, 20, 84, 2, 58, 1, C.nervure },
	}
	ANIMAUX.Libellule =
		{ rang = 1, rarete = "Commun", nom = "Libellule", phrase = "Posée au sommet d'un roseau", parties = l }
end

-- 2. Crapaud (Commun) : assis près de son champignon
do
	local C = { brun = "#8A6A42", fonce = "#6A4E30", ventre = "#D8C8A0", verrue = "#A0804E", oeil = "#3A2A10" }
	C.pied, C.chapeau = "#F2EAD8", "#A0623A"
	local l = {
		{ "Corps", 60, 40, 56, 40, 98, 22, C.brun },
		{ "Dos", 64, 32, 60, 30, 94, 4, C.brun },
		{ "Ventre", 66, 28, 95, 2, 106, 14, C.ventre },
		{ "Tete", 62, 36, 84, 18, 92, 18, C.brun },
		{ "Bouche", 64, 32, 101, 2, 106, 2, C.fonce },
		{ "BosseG", 62, 10, 88, 10, 86, 8, C.brun },
		{ "BosseD", 88, 10, 88, 10, 86, 8, C.brun },
		{ "GlandeG", 61, 8, 80, 8, 90, 6, C.verrue },
		{ "GlandeD", 91, 8, 80, 8, 90, 6, C.verrue },
		{ "Verrue1", 68, 4, 66, 4, 93, 1, C.verrue },
		{ "Verrue2", 84, 4, 74, 4, 93, 1, C.verrue },
		{ "Verrue3", 59, 1, 70, 4, 104, 4, C.verrue },
		{ "Verrue4", 100, 1, 64, 4, 108, 4, C.verrue },
		{ "Verrue5", 76, 4, 90, 4, 91, 1, C.verrue },
		{ "PatteAvG", 58, 8, 92, 8, 118, 10, C.fonce },
		{ "PatteAvD", 94, 8, 92, 8, 118, 10, C.fonce },
		{ "CuisseG", 54, 10, 58, 22, 106, 14, C.brun },
		{ "PiedArG", 52, 12, 66, 22, 120, 8, C.fonce },
		{ "CuisseD", 96, 10, 58, 22, 106, 14, C.brun },
		{ "PiedArD", 96, 12, 66, 22, 120, 8, C.fonce },
		{ "ChampignonPied", 112, 6, 84, 6, 108, 20, C.pied },
		{ "ChampignonChapeau", 106, 18, 78, 18, 100, 8, C.chapeau },
	}
	yeux(l, 63, 90, 99, 86, 7, C.oeil)
	ANIMAUX.Crapaud =
		{ rang = 2, rarete = "Commun", nom = "Crapaud", phrase = "Assis près de son champignon", parties = l }
end

-- 3. Tortue des marais (Peu commun) : un nénuphar en fleur sur la carapace
do
	local C = { carapace = "#3A3A2A", clair = "#4A4A36", point = "#E8C840", peau = "#3A3A30", tache = "#C8B040" }
	C.plastron, C.nenuphar, C.fleur, C.coeur, C.bouche = "#C8A848", "#4E9A3A", "#F8C8D8", "#F2D040", "#1E1E18"
	local l = {
		{ "Corps", 60, 40, 50, 52, 108, 10, C.plastron },
		{ "Carapace", 58, 44, 48, 56, 92, 18, C.carapace },
		{ "CarapaceHaut", 64, 32, 54, 44, 86, 6, C.carapace },
		{ "Ecaille1", 68, 24, 60, 12, 85, 1, C.clair },
		{ "Ecaille2", 68, 24, 84, 12, 85, 1, C.clair },
		{ "Point1", 57, 1, 60, 3, 98, 3, C.point },
		{ "Point2", 57, 1, 80, 3, 100, 3, C.point },
		{ "Point3", 102, 1, 66, 3, 98, 3, C.point },
		{ "Point4", 102, 1, 88, 3, 100, 3, C.point },
		{ "Point5", 70, 3, 76, 3, 85, 1, C.point },
		{ "Cou", 74, 12, 98, 8, 102, 12, C.peau },
		{ "Tete", 72, 16, 104, 16, 98, 14, C.peau },
		{ "TacheG", 71, 1, 108, 6, 102, 3, C.tache },
		{ "TacheD", 88, 1, 108, 6, 102, 3, C.tache },
		{ "Bouche", 74, 12, 119, 2, 108, 1, C.bouche },
		{ "PatteAvG", 56, 10, 92, 10, 112, 12, C.peau },
		{ "PatteAvD", 94, 10, 92, 10, 112, 12, C.peau },
		{ "PatteArG", 56, 10, 54, 10, 112, 12, C.peau },
		{ "PatteArD", 94, 10, 54, 10, 112, 12, C.peau },
		{ "Queue", 78, 4, 42, 8, 110, 4, C.peau },
		{ "Nenuphar", 70, 20, 64, 20, 84, 2, C.nenuphar },
		{ "Fleur", 76, 8, 70, 8, 78, 6, C.fleur },
		{ "FleurCoeur", 78, 4, 72, 4, 76, 2, C.coeur },
	}
	yeux(l, 71, 84, 121, 101, 5)
	ANIMAUX.TortueDesMarais = {
		rang = 3,
		rarete = "PeuCommun",
		nom = "Tortue des marais",
		phrase = "Un nénuphar en fleur sur la carapace",
		parties = l,
	}
end

-- 4. Canard colvert (Peu commun) : une lentille d'eau collée au bec
do
	local C = {
		vert = "#1E6A3A",
		blanc = "#F4F0E4",
		poitrine = "#7A4A2A",
		gris = "#B8B4AA",
		dos = "#6A6050",
		bec = "#E8C83A",
	}
	C.patte, C.noir, C.miroir, C.lentille = "#F08A2A", "#2A2A2A", "#3A5AD0", "#8AC040"
	local l = {
		{ "Corps", 66, 28, 44, 48, 82, 30, C.gris },
		{ "Dos", 68, 24, 46, 40, 79, 4, C.dos },
		{ "Poitrine", 67, 26, 84, 10, 84, 24, C.poitrine },
		{ "Cou", 72, 16, 86, 12, 62, 22, C.vert },
		{ "Collier", 71, 18, 85, 14, 80, 3, C.blanc },
		{ "Tete", 70, 20, 88, 18, 46, 20, C.vert },
		{ "Bec", 74, 12, 106, 14, 56, 6, C.bec },
		{ "BecBout", 75, 10, 118, 2, 56, 4, C.noir },
		{ "Lentille", 79, 4, 112, 4, 55, 1, C.lentille },
		{ "AileG", 65, 2, 50, 36, 84, 20, C.dos },
		{ "MiroirG", 64, 1, 58, 10, 92, 4, C.miroir },
		{ "AileD", 93, 2, 50, 36, 84, 20, C.dos },
		{ "MiroirD", 95, 1, 58, 10, 92, 4, C.miroir },
		{ "Queue", 72, 16, 36, 10, 84, 10, C.blanc },
		{ "Boucle", 76, 8, 38, 4, 78, 6, C.noir },
		{ "PatteG", 72, 4, 66, 4, 112, 12, C.patte },
		{ "PiedG", 70, 8, 66, 10, 124, 4, C.patte },
		{ "PatteD", 84, 4, 66, 4, 112, 12, C.patte },
		{ "PiedD", 82, 8, 66, 10, 124, 4, C.patte },
	}
	yeux(l, 69, 86, 103, 51, 5)
	ANIMAUX.CanardColvert = {
		rang = 4,
		rarete = "PeuCommun",
		nom = "Canard colvert",
		phrase = "Une lentille d'eau collée au bec",
		parties = l,
	}
end

-- 5. Castor (Rare) : une branche de saule pour son barrage
do
	local C = { brun = "#7A4A2A", fonce = "#5A3420", clair = "#9A6A44", queue = "#3A2E28", queueC = "#4E4036" }
	C.dent, C.nez, C.branche, C.ecorce, C.feuille = "#F0A030", "#1E1612", "#8A6A40", "#6A4E30", "#5E9A3A"
	local l = {
		{ "Corps", 62, 36, 44, 52, 84, 36, C.brun },
		{ "Dos", 66, 28, 50, 40, 80, 4, C.brun },
		{ "Tete", 66, 28, 92, 24, 78, 26, C.brun },
		{ "Museau", 70, 20, 116, 8, 88, 14, C.clair },
		{ "Nez", 75, 10, 124, 2, 88, 5, C.nez },
		{ "Dents", 76, 8, 123, 2, 102, 6, C.dent },
		{ "OreilleG", 64, 5, 98, 5, 76, 5, C.fonce },
		{ "OreilleD", 91, 5, 98, 5, 76, 5, C.fonce },
		{ "Branche", 54, 52, 118, 4, 99, 3, C.branche },
		{ "BrancheBout", 52, 4, 118, 4, 98, 4, C.ecorce },
		{ "BrancheFeuille", 100, 6, 117, 6, 96, 4, C.feuille },
		{ "PatteAvG", 64, 8, 92, 8, 118, 10, C.fonce },
		{ "PatteAvD", 88, 8, 92, 8, 118, 10, C.fonce },
		{ "PatteArG", 60, 10, 48, 14, 114, 14, C.fonce },
		{ "PatteArD", 90, 10, 48, 14, 114, 14, C.fonce },
		{ "Queue", 68, 24, 10, 34, 120, 6, C.queue },
		{ "QueueRaie1", 70, 20, 16, 2, 119, 1, C.queueC },
		{ "QueueRaie2", 70, 20, 26, 2, 119, 1, C.queueC },
		{ "QueueRaie3", 70, 20, 36, 2, 119, 1, C.queueC },
	}
	yeux(l, 65, 90, 117, 84, 5)
	ANIMAUX.Castor =
		{ rang = 5, rarete = "Rare", nom = "Castor", phrase = "Une branche de saule pour son barrage", parties = l }
end

-- 6. Héron (Rare) : un petit poisson au bout du bec
do
	local C = { gris = "#A8ACB0", fonce = "#6A6E74", blanc = "#F2F2EE", noir = "#1E1E22", bec = "#E8B030" }
	C.patte, C.poisson, C.eau = "#C8A060", "#C0C8D0", "#5A9AA0"
	local l = {
		{ "Eau", 50, 60, 50, 56, 126, 2, C.eau },
		{ "PatteG", 74, 3, 66, 3, 88, 38, C.patte },
		{ "PatteD", 83, 3, 66, 3, 88, 38, C.patte },
		{ "Corps", 70, 20, 52, 32, 62, 26, C.gris },
		{ "AileG", 69, 2, 50, 32, 64, 22, C.fonce },
		{ "AileD", 89, 2, 50, 32, 64, 22, C.fonce },
		{ "Queue", 74, 12, 44, 10, 70, 10, C.fonce },
		{ "Poitrine", 72, 16, 83, 3, 66, 20, C.blanc },
		{ "Tete", 74, 12, 86, 14, 18, 12, C.blanc },
		{ "CreteG", 73, 1, 86, 12, 18, 2, C.noir },
		{ "CreteD", 86, 1, 86, 12, 18, 2, C.noir },
		{ "Aigrette", 77, 6, 74, 12, 20, 2, C.noir },
		{ "Bec", 77, 6, 100, 20, 22, 5, C.bec },
		{ "BecPointe", 78, 4, 120, 4, 23, 3, C.bec },
		{ "Poisson", 76, 8, 108, 8, 27, 4, C.poisson },
		{ "PoissonQueue", 77, 6, 105, 3, 25, 8, C.poisson },
	}
	yeux(l, 73, 82, 97, 21, 4)
	-- Cou penché (demande de KHALDI, 2026-12-09) : de l'épaule au dessous de la tête au lieu d'une colonne de cubes
	local A, B = { 80, 62 }, { 91, 102 }
	incline(l, "Cou", 75, 10, A, B, 8, 0, nil, nil, C.blanc)
	incline(l, "CouBase", 74, 12, A, B, 11, 0, 0, 8, C.blanc)
	ANIMAUX.Heron =
		{ rang = 6, rarete = "Rare", nom = "Héron", phrase = "Un petit poisson au bout du bec", parties = l }
end

-- 7. Loutre (Épique) : toujours un galet pour jouer
do
	local C = {
		brun = "#6A4A30",
		clair = "#C8A880",
		fonce = "#4A3220",
		nez = "#1E1612",
		galet = "#9AA0A8",
		galetC = "#C8CCD0",
	}
	C.moustache = "#E8E0D0"
	local l = {
		{ "Corps", 66, 28, 60, 22, 72, 46, C.brun },
		{ "Gorge", 70, 20, 81, 3, 74, 20, C.clair },
		{ "Tete", 67, 26, 62, 24, 50, 24, C.brun },
		{ "Museau", 72, 16, 86, 6, 60, 12, C.clair },
		{ "Nez", 76, 8, 92, 2, 60, 4, C.nez },
		{ "MoustacheG", 66, 6, 90, 1, 66, 1, C.moustache },
		{ "MoustacheD", 88, 6, 90, 1, 66, 1, C.moustache },
		{ "OreilleG", 66, 4, 70, 4, 50, 5, C.fonce },
		{ "OreilleD", 90, 4, 70, 4, 50, 5, C.fonce },
		{ "BrasG", 66, 6, 80, 8, 86, 12, C.brun },
		{ "BrasD", 88, 6, 80, 8, 86, 12, C.brun },
		{ "Galet", 72, 16, 84, 8, 88, 10, C.galet },
		{ "GaletReflet", 75, 4, 92, 1, 89, 2, C.galetC },
		{ "CuisseG", 64, 8, 62, 16, 104, 14, C.brun },
		{ "PiedG", 64, 8, 70, 18, 118, 10, C.fonce },
		{ "CuisseD", 88, 8, 62, 16, 104, 14, C.brun },
		{ "PiedD", 88, 8, 70, 18, 118, 10, C.fonce },
		{ "Queue1", 74, 12, 46, 14, 112, 10, C.brun },
		{ "Queue2", 76, 8, 34, 12, 118, 8, C.brun },
		{ "QueueBout", 77, 6, 28, 6, 120, 6, C.fonce },
	}
	yeux(l, 69, 84, 87, 56, 5)
	ANIMAUX.Loutre =
		{ rang = 7, rarete = "Epique", nom = "Loutre", phrase = "Toujours un galet pour jouer", parties = l }
end

-- 8. Crocodile (Mythique) : un pluvier perché sur le museau
do
	local C = {
		vert = "#4A6A3A",
		fonce = "#3A5230",
		clair = "#C8C08A",
		ecaille = "#2E4226",
		dent = "#F2EEE0",
		oeil = "#D8C040",
	}
	C.oiseau, C.oiseauF = "#C8B89A", "#3A3A3A"
	local l = {
		{ "Corps", 58, 44, 40, 64, 98, 24, C.vert },
		{ "Ventre", 57, 46, 46, 52, 116, 6, C.clair },
		{ "Queue1", 66, 28, 14, 28, 104, 16, C.vert },
		{ "Queue2", 72, 16, 0, 16, 110, 10, C.vert },
		{ "Crete1", 68, 6, 50, 6, 95, 3, C.ecaille },
		{ "Crete2", 86, 6, 50, 6, 95, 3, C.ecaille },
		{ "Crete3", 68, 6, 70, 6, 95, 3, C.ecaille },
		{ "Crete4", 86, 6, 70, 6, 95, 3, C.ecaille },
		{ "Crete5", 68, 6, 88, 6, 95, 3, C.ecaille },
		{ "Crete6", 86, 6, 88, 6, 95, 3, C.ecaille },
		{ "QueueCrete1", 77, 6, 30, 6, 101, 3, C.ecaille },
		{ "QueueCrete2", 77, 6, 18, 6, 101, 3, C.ecaille },
		{ "QueueCrete3", 77, 6, 6, 6, 107, 3, C.ecaille },
		{ "Tete", 62, 36, 102, 18, 98, 20, C.vert },
		{ "Museau", 66, 28, 120, 30, 104, 12, C.vert },
		{ "Narines", 72, 16, 144, 6, 101, 3, C.fonce },
		{ "Machoire", 66, 28, 120, 29, 116, 4, C.clair },
		{ "DentsG", 65, 1, 124, 22, 114, 2, C.dent },
		{ "DentsD", 94, 1, 124, 22, 114, 2, C.dent },
		{ "BosseG", 64, 10, 108, 10, 92, 8, C.vert },
		{ "BosseD", 86, 10, 108, 10, 92, 8, C.vert },
		{ "PatteAvG", 52, 10, 92, 12, 112, 14, C.fonce },
		{ "PatteAvD", 98, 10, 92, 12, 112, 14, C.fonce },
		{ "PatteArG", 52, 10, 46, 14, 112, 14, C.fonce },
		{ "PatteArD", 98, 10, 46, 14, 112, 14, C.fonce },
		{ "OiseauCorps", 77, 6, 134, 8, 94, 7, C.oiseau },
		{ "OiseauPattes", 79, 2, 137, 2, 101, 3, C.oiseauF },
		{ "OiseauTete", 78, 4, 141, 4, 92, 5, C.oiseauF },
		{ "OiseauBec", 79, 2, 145, 3, 94, 1, C.oiseauF },
		{ "OiseauQueue", 78, 4, 130, 4, 95, 3, C.oiseau },
	}
	yeux(l, 63, 91, 119, 93, 6, C.oeil)
	ANIMAUX.Crocodile =
		{ rang = 8, rarete = "Mythique", nom = "Crocodile", phrase = "Un pluvier perché sur le museau", parties = l }
end

-- 9. Alligator albinos (Secret) : la légende blanche du marais, entouré de lucioles
do
	local C = {
		blanc = "#F2EEE6",
		ombre = "#DCD4C8",
		clair = "#FFF8F0",
		ecaille = "#E0D6C8",
		dent = "#FFFFFF",
		oeil = "#E07A9A",
	}
	C.luciole, C.etoile = "#D8FF7A", "#BFF6FF"
	local l = {
		{ "Corps", 58, 44, 40, 64, 98, 24, C.blanc },
		{ "Ventre", 57, 46, 46, 52, 116, 6, C.clair },
		{ "Queue1", 66, 28, 14, 28, 104, 16, C.blanc },
		{ "Queue2", 72, 16, 0, 16, 110, 10, C.blanc },
		{ "Crete1", 68, 6, 50, 6, 95, 3, C.ecaille },
		{ "Crete2", 86, 6, 50, 6, 95, 3, C.ecaille },
		{ "Crete3", 68, 6, 70, 6, 95, 3, C.ecaille },
		{ "Crete4", 86, 6, 70, 6, 95, 3, C.ecaille },
		{ "Crete5", 68, 6, 88, 6, 95, 3, C.ecaille },
		{ "Crete6", 86, 6, 88, 6, 95, 3, C.ecaille },
		{ "QueueCrete1", 77, 6, 30, 6, 101, 3, C.ecaille },
		{ "QueueCrete2", 77, 6, 18, 6, 101, 3, C.ecaille },
		{ "QueueCrete3", 77, 6, 6, 6, 107, 3, C.ecaille },
		{ "Tete", 62, 36, 102, 18, 98, 20, C.blanc },
		{ "Museau", 66, 28, 120, 30, 104, 12, C.blanc },
		{ "Narines", 72, 16, 144, 6, 101, 3, C.ombre },
		{ "Machoire", 66, 28, 120, 29, 116, 4, C.clair },
		{ "DentsG", 65, 1, 124, 22, 114, 2, C.dent },
		{ "DentsD", 94, 1, 124, 22, 114, 2, C.dent },
		{ "BosseG", 64, 10, 108, 10, 92, 8, C.blanc },
		{ "BosseD", 86, 10, 108, 10, 92, 8, C.blanc },
		{ "PatteAvG", 52, 10, 92, 12, 112, 14, C.ombre },
		{ "PatteAvD", 98, 10, 92, 12, 112, 14, C.ombre },
		{ "PatteArG", 52, 10, 46, 14, 112, 14, C.ombre },
		{ "PatteArD", 98, 10, 46, 14, 112, 14, C.ombre },
		{ "Luciole1", 56, 3, 120, 3, 80, 3, C.luciole, NEON },
		{ "Luciole2", 104, 3, 96, 3, 74, 3, C.luciole, NEON },
		{ "Luciole3", 80, 3, 60, 3, 70, 3, C.luciole, NEON },
		{ "Etoile1", 57, 1, 60, 2, 104, 2, C.etoile, NEON },
		{ "Etoile2", 102, 1, 76, 2, 102, 2, C.etoile, NEON },
		{ "Etoile3", 77, 2, 126, 2, 103, 1, C.etoile, NEON },
	}
	yeux(l, 63, 91, 119, 93, 6, C.oeil)
	ANIMAUX.AlligatorAlbinos = {
		rang = 0,
		rarete = "Secret",
		nom = "Alligator albinos",
		phrase = "La légende blanche du marais, entourée de lucioles",
		parties = l,
	}
end

-- Construction
local RS = game:GetService("ReplicatedStorage")
local assets = RS:FindFirstChild("Assets") or Instance.new("Folder")
assets.Name = "Assets"
assets.Parent = RS
local dossier = assets:FindFirstChild("Animaux")
if not dossier then
	dossier = Instance.new("Folder")
	dossier.Name = "Animaux"
	dossier.Parent = assets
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
	m:SetAttribute("Zone", 8)
	m:SetAttribute("Rang", a.rang)
	m:SetAttribute("Rarete", a.rarete)
	m.Parent = dossier
	table.insert(bilan, id .. "=" .. #a.parties)
end
table.sort(bilan)
return table.concat(bilan, ", ")
