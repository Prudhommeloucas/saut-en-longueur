--!nocheck
-- T-613 (partie animaux) : construit les 9 animaux de la zone 13 (Cristaux).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 13 seulement.
-- AJOUTER = false : aperçu dans ServerStorage.AnimauxApercu, hors du jeu. AJOUTER = true : ReplicatedStorage.Assets.Animaux
-- (à faire en accord avec P1, qui refait le format des plans d'animaux : taille selon le rang, articulations).
--
-- Style « réaliste féerique » (choix de Loucas, 2026-12-07, comme les zones 11 et 12) : vraies proportions et vrais pelages,
-- faits de cristal (améthyste, quartz, géode, éclats cyan lumineux). Yeux lisibles (reflet blanc), pas de joues roses.
-- Ils sont posés directement au sol, sans socle (choix de Loucas, 2026-12-09).
--
-- Même repère que animaux_z10 et z11 : chaque Part est décrite vue de face (fx, fw), vue de profil (pz, pw),
-- hauteur (haut, h), en pixels de planche (sol à y = 128). 20 px = 1 stud. L'animal regarde vers -Z (pz grand = devant).
-- Ce fichier est aussi la source de la planche : assets/plans/planche_animaux.ps1 le relit. Garder le format des lignes :
--   { "Nom", fx, fw, pz, pw, haut, h, C.couleur[, NEON] }   et   yeux(l, fxG, fxD, zAvant, haut, taille[, C.couleur])
-- Les détails dépassent d'au moins 1 px de la pièce qu'ils couvrent : jamais deux faces dans le même plan.

local AJOUTER = false
local ZONE = 13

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

-- 1. Taupe de quartz (Commun) : elle creuse avec des griffes de quartz, des éclats sur le dos
do
	local C = { pelage = "#5A4A6A", pelageC = "#7A6A8A", rose = "#F4A8C8", quartz = "#F0E8FF" }
	C.roche, C.lilas, C.amethyste = "#4A4458", "#C8A8F0", "#9A5AD8"
	local l = {
		{ "Corps", 68, 24, 50, 40, 108, 20, C.pelage },
		{ "Tete", 70, 20, 88, 12, 110, 16, C.pelage },
		{ "Museau", 74, 12, 98, 8, 116, 8, C.pelageC },
		{ "Nez", 77, 6, 106, 2, 117, 4, C.rose },
		{ "PatteG", 62, 8, 92, 8, 120, 8, C.rose },
		{ "PatteD", 90, 8, 92, 8, 120, 8, C.rose },
		{ "GriffeG", 61, 10, 100, 3, 124, 4, C.quartz },
		{ "GriffeD", 89, 10, 100, 3, 124, 4, C.quartz },
		{ "PatteArG", 66, 6, 52, 8, 122, 6, C.rose },
		{ "PatteArD", 88, 6, 52, 8, 122, 6, C.rose },
		{ "Queue", 78, 4, 44, 6, 118, 3, C.rose },
		{ "Cristal1", 74, 6, 62, 6, 100, 9, C.quartz },
		{ "Cristal2", 82, 4, 72, 4, 102, 7, C.lilas },
		{ "Cristal3", 70, 4, 56, 4, 103, 6, C.amethyste },
	}
	yeux(l, 71, 85, 100, 112, 3)
	ANIMAUX.TaupeDeQuartz = {
		rang = 1,
		rarete = "Commun",
		nom = "Taupe de quartz",
		phrase = "Elle creuse des galeries de quartz",
		parties = l,
	}
end

-- 2. Hérisson cristal (Commun) : ses piquants sont des cristaux d'améthyste et de quartz
do
	local C = { beige = "#C8A888", beigeC = "#E8D0B4", nez = "#2A2030", dos = "#6A38A8" }
	C.roche, C.lilas, C.amethyste, C.quartz, C.cyan = "#4A4458", "#C8A8F0", "#9A5AD8", "#F0E8FF", "#6AE8F0"
	local l = {
		{ "Corps", 66, 28, 52, 34, 104, 22, C.beige },
		{ "Dos", 64, 32, 50, 32, 100, 20, C.dos },
		{ "Tete", 70, 20, 82, 12, 110, 14, C.beige },
		{ "Museau", 75, 10, 94, 6, 116, 6, C.beigeC },
		{ "Nez", 77, 6, 100, 2, 116, 3, C.nez },
		{ "Pique1", 66, 6, 54, 6, 94, 7, C.lilas },
		{ "Pique2", 76, 8, 62, 8, 92, 9, C.amethyste },
		{ "Pique3", 88, 6, 70, 6, 95, 6, C.lilas },
		{ "Pique4", 70, 4, 74, 4, 96, 5, C.cyan, NEON },
		{ "Pique5", 82, 4, 56, 4, 96, 5, C.quartz },
		{ "PiqueG", 62, 3, 60, 10, 106, 8, C.amethyste },
		{ "PiqueD", 95, 3, 60, 10, 106, 8, C.amethyste },
		{ "PatteAvG", 70, 6, 78, 6, 124, 4, C.beige },
		{ "PatteAvD", 84, 6, 78, 6, 124, 4, C.beige },
		{ "PatteArG", 68, 6, 56, 6, 124, 4, C.beige },
		{ "PatteArD", 86, 6, 56, 6, 124, 4, C.beige },
	}
	yeux(l, 72, 84, 94, 112, 4)
	ANIMAUX.HerissonCristal = {
		rang = 2,
		rarete = "Commun",
		nom = "Hérisson cristal",
		phrase = "Ses piquants sont des cristaux",
		parties = l,
	}
end

-- 3. Lézard améthyste (Peu commun) : écailles violettes et crête de cristaux le long du dos
do
	local C = { ecaille = "#8A4AC8", ecailleF = "#6A38A8", ventre = "#C8A8F0", quartz = "#F0E8FF", cyan = "#6AE8F0" }
	C.roche, C.lilas = "#4A4458", "#C8A8F0"
	local l = {
		{ "Corps", 70, 20, 48, 44, 114, 12, C.ecaille },
		{ "Ventre", 71, 18, 50, 40, 125, 2, C.ventre },
		{ "Tete", 72, 16, 92, 14, 114, 10, C.ecaille },
		{ "Museau", 74, 12, 104, 8, 117, 6, C.ecailleF },
		{ "PatteAvG", 64, 8, 84, 6, 120, 8, C.ecailleF },
		{ "PatteAvD", 88, 8, 84, 6, 120, 8, C.ecailleF },
		{ "PatteArG", 64, 8, 52, 6, 120, 8, C.ecailleF },
		{ "PatteArD", 88, 8, 52, 6, 120, 8, C.ecailleF },
		{ "Queue1", 76, 8, 30, 18, 118, 7, C.ecaille },
		{ "Queue2", 78, 4, 22, 10, 123, 4, C.ecailleF },
		{ "Crete1", 78, 4, 56, 6, 107, 8, C.quartz },
		{ "Crete2", 77, 6, 68, 8, 104, 11, C.lilas },
		{ "Crete3", 78, 4, 80, 6, 107, 8, C.cyan, NEON },
		{ "Crete4", 78, 4, 94, 4, 110, 5, C.lilas },
	}
	yeux(l, 72, 84, 104, 113, 4)
	ANIMAUX.LezardAmethyste = {
		rang = 3,
		rarete = "PeuCommun",
		nom = "Lézard améthyste",
		phrase = "Une crête d'améthyste sur le dos",
		parties = l,
	}
end

-- 4. Tortue géode (Peu commun) : sa carapace de roche est ouverte sur des cristaux
do
	local C = { carapace = "#5A5468", bord = "#36323F", peau = "#8A9A88", bec = "#5A6A58" }
	C.roche, C.lilas, C.amethyste, C.amethysteF = "#4A4458", "#C8A8F0", "#9A5AD8", "#6A38A8"
	C.quartz, C.cyan = "#F0E8FF", "#6AE8F0"
	local l = {
		{ "Corps", 62, 36, 46, 46, 96, 26, C.carapace },
		{ "CarapaceBord", 60, 40, 44, 50, 116, 6, C.bord },
		{ "GeodeBord", 68, 24, 56, 26, 94, 3, C.quartz },
		{ "Cristal1", 72, 6, 62, 6, 84, 12, C.amethyste },
		{ "Cristal2", 80, 6, 68, 6, 80, 15, C.lilas },
		{ "Cristal3", 86, 4, 60, 4, 87, 8, C.cyan, NEON },
		{ "Cristal4", 76, 4, 74, 4, 88, 7, C.amethysteF },
		{ "Tete", 72, 16, 90, 14, 106, 14, C.peau },
		{ "Bec", 74, 12, 102, 4, 114, 5, C.bec },
		{ "PatteAvG", 62, 10, 84, 8, 120, 8, C.peau },
		{ "PatteAvD", 88, 10, 84, 8, 120, 8, C.peau },
		{ "PatteArG", 62, 10, 48, 8, 120, 8, C.peau },
		{ "PatteArD", 88, 10, 48, 8, 120, 8, C.peau },
		{ "Queue", 78, 4, 40, 6, 118, 4, C.peau },
	}
	yeux(l, 73, 83, 104, 109, 4)
	ANIMAUX.TortueGeode = {
		rang = 4,
		rarete = "PeuCommun",
		nom = "Tortue géode",
		phrase = "Sa carapace est une géode",
		parties = l,
	}
end

-- 5. Chauve-souris prisme (Rare) : perchée sur un pilier d'améthyste, ailes lilas veinées de cyan
do
	local C = { pelage = "#4A3A5A", museau = "#6A5A7A", rose = "#F4A8C8", aile = "#B890E0", os = "#36283F" }
	C.roche, C.lilas, C.amethyste, C.cyan = "#4A4458", "#C8A8F0", "#9A5AD8", "#6AE8F0"
	local l = {
		{ "Pilier", 74, 12, 58, 12, 106, 22, C.amethyste },
		{ "CristalBase1", 60, 8, 46, 8, 116, 12, C.lilas },
		{ "CristalBase2", 92, 6, 76, 6, 120, 8, C.cyan, NEON },
		{ "Corps", 72, 16, 58, 12, 86, 20, C.pelage },
		{ "Ventre", 75, 10, 70, 1, 90, 14, C.lilas },
		{ "Tete", 71, 18, 58, 14, 72, 16, C.pelage },
		{ "Museau", 76, 8, 72, 3, 80, 6, C.museau },
		{ "Nez", 77, 6, 75, 1, 80, 3, C.rose },
		{ "OreilleG", 70, 6, 62, 4, 60, 13, C.pelage },
		{ "OreilleGInt", 71, 4, 66, 1, 62, 9, C.rose },
		{ "OreilleD", 84, 6, 62, 4, 60, 13, C.pelage },
		{ "OreilleDInt", 85, 4, 66, 1, 62, 9, C.rose },
		{ "AileG1", 52, 20, 60, 6, 81, 19, C.aile },
		{ "AileG2", 36, 16, 61, 4, 76, 22, C.aile },
		{ "AileGOs1", 51, 21, 60, 6, 79, 3, C.os },
		{ "AileGCoude", 50, 4, 60, 6, 73, 9, C.os },
		{ "AileGOs2", 34, 18, 60, 6, 73, 3, C.os },
		{ "AileGVeine", 46, 2, 59, 8, 77, 18, C.cyan, NEON },
		{ "AileGPointe", 32, 6, 60, 6, 72, 8, C.os },
		{ "AileD1", 88, 20, 60, 6, 81, 19, C.aile },
		{ "AileD2", 108, 16, 61, 4, 76, 22, C.aile },
		{ "AileDOs1", 88, 21, 60, 6, 79, 3, C.os },
		{ "AileDCoude", 106, 4, 60, 6, 73, 9, C.os },
		{ "AileDOs2", 108, 18, 60, 6, 73, 3, C.os },
		{ "AileDVeine", 112, 2, 59, 8, 77, 18, C.cyan, NEON },
		{ "AileDPointe", 122, 6, 60, 6, 72, 8, C.os },
		{ "PiedG", 73, 5, 60, 6, 104, 4, C.os },
		{ "PiedD", 82, 5, 60, 6, 104, 4, C.os },
	}
	yeux(l, 73, 83, 72, 75, 4)
	ANIMAUX.ChauveSourisPrisme = {
		rang = 5,
		rarete = "Rare",
		nom = "Chauve-souris prisme",
		phrase = "Ses ailes brillent comme un prisme",
		parties = l,
	}
end

-- 6. Bélier améthyste (Rare) : toison lilas pailletée, cornes enroulées en améthyste
do
	local C = { laine = "#E8E0F4", laineC = "#F6F2FC", face = "#5A4A62", naseau = "#2A2030" }
	C.roche, C.lilas, C.amethyste, C.amethysteF, C.cyan = "#4A4458", "#C8A8F0", "#9A5AD8", "#6A38A8", "#6AE8F0"
	local l = {
		{ "Corps", 64, 32, 44, 50, 84, 28, C.laine },
		{ "Laine1", 63, 34, 50, 14, 82, 10, C.laineC },
		{ "Laine2", 63, 34, 72, 14, 82, 10, C.laineC },
		{ "Cou", 70, 20, 86, 12, 76, 20, C.laine },
		{ "Tete", 71, 18, 94, 14, 66, 18, C.face },
		{ "Museau", 73, 14, 108, 8, 74, 10, C.face },
		{ "Naseaux", 75, 10, 116, 1, 76, 3, C.naseau },
		{ "CorneG1", 63, 8, 96, 10, 62, 10, C.amethyste },
		{ "CorneG2", 59, 6, 100, 10, 70, 12, C.amethyste },
		{ "CorneG3", 61, 6, 106, 6, 80, 6, C.lilas },
		{ "CorneGLigne", 62, 10, 95, 12, 66, 2, C.amethysteF },
		{ "CorneD1", 89, 8, 96, 10, 62, 10, C.amethyste },
		{ "CorneD2", 95, 6, 100, 10, 70, 12, C.amethyste },
		{ "CorneD3", 93, 6, 106, 6, 80, 6, C.lilas },
		{ "CorneDLigne", 88, 10, 95, 12, 66, 2, C.amethysteF },
		{ "PatteAvG", 68, 7, 84, 7, 110, 14, C.face },
		{ "SabotAvG", 68, 7, 84, 8, 124, 4, C.amethysteF },
		{ "PatteAvD", 85, 7, 84, 7, 110, 14, C.face },
		{ "SabotAvD", 85, 7, 84, 8, 124, 4, C.amethysteF },
		{ "PatteArG", 68, 7, 48, 7, 110, 14, C.face },
		{ "SabotArG", 68, 7, 48, 8, 124, 4, C.amethysteF },
		{ "PatteArD", 85, 7, 48, 7, 110, 14, C.face },
		{ "SabotArD", 85, 7, 48, 8, 124, 4, C.amethysteF },
		{ "Queue", 76, 8, 38, 8, 88, 10, C.laine },
		{ "Paillette1", 62, 2, 60, 2, 92, 2, C.cyan, NEON },
		{ "Paillette2", 96, 2, 76, 2, 98, 2, C.cyan, NEON },
		{ "Paillette3", 78, 2, 66, 2, 83, 2, C.cyan, NEON },
	}
	yeux(l, 71, 85, 108, 71, 4)
	ANIMAUX.BelierAmethyste = {
		rang = 6,
		rarete = "Rare",
		nom = "Bélier améthyste",
		phrase = "Des cornes d'améthyste",
		parties = l,
	}
end

-- 7. Cerf de cristal (Épique) : pelage lilas tacheté de quartz, bois de cristal qui brillent
do
	local C = { pelage = "#C8B0E8", quartz = "#F0E8FF", nez = "#3A2A4A", sabot = "#6A38A8" }
	C.roche, C.lilas, C.cyan = "#4A4458", "#C8A8F0", "#6AE8F0"
	local l = {
		{ "Corps", 66, 28, 40, 54, 76, 26, C.pelage },
		{ "Ventre", 65, 30, 46, 42, 100, 4, C.quartz },
		{ "Poitrail", 72, 16, 94, 1, 78, 14, C.quartz },
		{ "Tete", 71, 18, 98, 16, 44, 16, C.pelage },
		{ "Museau", 73, 14, 112, 10, 50, 10, C.pelage },
		{ "Nez", 75, 10, 122, 1, 51, 4, C.nez },
		{ "OreilleG", 63, 8, 102, 4, 44, 6, C.pelage },
		{ "OreilleD", 89, 8, 102, 4, 44, 6, C.pelage },
		{ "BoisG1", 72, 4, 104, 4, 30, 15, C.cyan },
		{ "BoisG2", 64, 10, 104, 4, 28, 4, C.cyan },
		{ "BoisG3", 62, 4, 102, 4, 16, 13, C.lilas },
		{ "BoisG4", 70, 4, 106, 4, 18, 11, C.cyan, NEON },
		{ "BoisD1", 84, 4, 104, 4, 30, 15, C.cyan },
		{ "BoisD2", 86, 10, 104, 4, 28, 4, C.cyan },
		{ "BoisD3", 94, 4, 102, 4, 16, 13, C.lilas },
		{ "BoisD4", 86, 4, 106, 4, 18, 11, C.cyan, NEON },
		{ "Tache1", 72, 4, 60, 6, 75, 2, C.quartz },
		{ "Tache2", 84, 4, 74, 6, 75, 2, C.quartz },
		{ "Tache3", 65, 1, 64, 6, 82, 4, C.quartz },
		{ "Tache4", 94, 1, 56, 6, 86, 4, C.quartz },
		{ "PatteAvG", 68, 6, 86, 6, 100, 24, C.pelage },
		{ "SabotAvG", 68, 6, 86, 7, 124, 4, C.sabot },
		{ "PatteAvD", 86, 6, 86, 6, 100, 24, C.pelage },
		{ "SabotAvD", 86, 6, 86, 7, 124, 4, C.sabot },
		{ "CuisseArG", 65, 9, 42, 16, 84, 22, C.pelage },
		{ "PatteArG", 68, 6, 44, 6, 100, 24, C.pelage },
		{ "SabotArG", 68, 6, 44, 7, 124, 4, C.sabot },
		{ "CuisseArD", 86, 9, 42, 16, 84, 22, C.pelage },
		{ "PatteArD", 86, 6, 44, 6, 100, 24, C.pelage },
		{ "SabotArD", 86, 6, 44, 7, 124, 4, C.sabot },
		{ "Queue", 76, 8, 36, 6, 78, 8, C.quartz },
	}
	yeux(l, 71, 85, 114, 46, 4)
	-- Cou penché (demande de KHALDI, 2026-12-09) : de l'épaule au dessous de la tête au lieu d'une colonne de cubes
	local A, B = { 88, 46 }, { 104, 74 }
	incline(l, "Cou", 71, 18, A, B, 12, 0, nil, nil, C.pelage)
	incline(l, "CouBase", 70, 20, A, B, 16, 0, 0, 10, C.pelage)
	incline(l, "Gorge", 74, 12, A, B, 2, 6.5, 12, 26, C.quartz)
	ANIMAUX.CerfDeCristal = {
		rang = 7,
		rarete = "Epique",
		nom = "Cerf de cristal",
		phrase = "Des bois de cristal lumineux",
		parties = l,
	}
end

-- 8. Panthère améthyste (Mythique) : violet profond, éclats lumineux sur le dos, gemme au front
do
	local C = { pelage = "#5A2A8A", ventre = "#8A5AB8", nez = "#2A1A3A", dore = "#F2C84A" }
	C.roche, C.rocheF, C.lilas, C.amethyste, C.cyan = "#4A4458", "#36323F", "#C8A8F0", "#9A5AD8", "#6AE8F0"
	local l = {
		{ "Amas1", 42, 8, 20, 8, 112, 16, C.amethyste },
		{ "Amas2", 110, 8, 116, 8, 114, 14, C.lilas },
		{ "Amas3", 50, 4, 22, 4, 118, 10, C.cyan, NEON },
		{ "Corps", 64, 32, 40, 58, 78, 24, C.pelage },
		{ "Ventre", 66, 28, 48, 44, 100, 4, C.ventre },
		{ "Epaules", 63, 34, 82, 16, 76, 20, C.pelage },
		{ "Tete", 66, 28, 96, 18, 62, 22, C.pelage },
		{ "Museau", 72, 16, 114, 8, 72, 10, C.ventre },
		{ "Nez", 76, 8, 122, 1, 72, 4, C.nez },
		{ "Gemme", 77, 6, 114, 1, 64, 5, C.cyan, NEON },
		{ "OreilleG", 66, 6, 102, 4, 56, 7, C.pelage },
		{ "OreilleD", 88, 6, 102, 4, 56, 7, C.pelage },
		{ "Cristal1", 70, 6, 50, 6, 66, 13, C.cyan, NEON },
		{ "Cristal2", 78, 6, 62, 6, 62, 17, C.lilas },
		{ "Cristal3", 86, 6, 74, 6, 66, 13, C.cyan, NEON },
		{ "Cristal4", 76, 8, 86, 6, 68, 9, C.amethyste },
		{ "PatteAvG", 66, 9, 92, 9, 96, 28, C.pelage },
		{ "PiedAvG", 65, 11, 94, 10, 124, 4, C.pelage },
		{ "PatteAvD", 85, 9, 92, 9, 96, 28, C.pelage },
		{ "PiedAvD", 84, 11, 94, 10, 124, 4, C.pelage },
		{ "CuisseArG", 63, 10, 40, 20, 80, 26, C.pelage },
		{ "PatteArG", 66, 9, 42, 9, 96, 28, C.pelage },
		{ "PiedArG", 65, 11, 42, 10, 124, 4, C.pelage },
		{ "CuisseArD", 87, 10, 40, 20, 80, 26, C.pelage },
		{ "PatteArD", 85, 9, 42, 9, 96, 28, C.pelage },
		{ "PiedArD", 84, 11, 42, 10, 124, 4, C.pelage },
		{ "Queue1", 76, 8, 24, 18, 80, 7, C.pelage },
		{ "Queue2", 77, 6, 16, 10, 70, 16, C.pelage },
		{ "Queue3", 77, 6, 18, 8, 62, 9, C.pelage },
		{ "QueueBout", 76, 8, 20, 6, 58, 6, C.cyan, NEON },
	}
	yeux(l, 69, 85, 114, 66, 6, C.dore)
	ANIMAUX.PanthereAmethyste = {
		rang = 8,
		rarete = "Mythique",
		nom = "Panthère améthyste",
		phrase = "Elle chasse dans les géodes",
		parties = l,
	}
end

-- 9. Mammouth de cristal (Secret) : un géant de quartz lilas, défenses lumineuses et cristaux sur le dos
do
	local C = { quartz = "#D8C8F4", quartzF = "#C8B4EC", frange = "#B8A0E0", blanc = "#F0E8FF" }
	C.roche, C.lilas, C.amethyste, C.amethysteF, C.cyan = "#4A4458", "#C8A8F0", "#9A5AD8", "#6A38A8", "#6AE8F0"
	local l = {
		{ "Corps", 54, 52, 36, 70, 64, 46, C.quartz },
		{ "Bosse", 58, 44, 70, 28, 58, 10, C.quartz },
		{ "Frange", 53, 54, 38, 66, 104, 7, C.frange },
		{ "Tete", 58, 44, 96, 22, 56, 38, C.quartzF },
		{ "OreilleG", 50, 10, 98, 8, 64, 22, C.quartzF },
		{ "OreilleD", 100, 10, 98, 8, 64, 22, C.quartzF },
		{ "Trompe1", 74, 12, 118, 8, 80, 22, C.quartzF },
		{ "Trompe2", 75, 10, 120, 8, 102, 14, C.quartzF },
		{ "Trompe3", 76, 8, 124, 6, 114, 6, C.quartzF },
		{ "DefenseG1", 62, 6, 116, 10, 90, 6, C.blanc },
		{ "DefenseG2", 60, 6, 124, 10, 84, 8, C.cyan, NEON },
		{ "DefenseD1", 92, 6, 116, 10, 90, 6, C.blanc },
		{ "DefenseD2", 94, 6, 124, 10, 84, 8, C.cyan, NEON },
		{ "PatteAvG", 58, 14, 94, 14, 108, 20, C.quartz },
		{ "PatteAvD", 88, 14, 94, 14, 108, 20, C.quartz },
		{ "PatteArG", 58, 14, 40, 14, 108, 20, C.quartz },
		{ "PatteArD", 88, 14, 40, 14, 108, 20, C.quartz },
		{ "Cristal1", 64, 8, 46, 8, 50, 15, C.amethyste },
		{ "Cristal2", 74, 10, 56, 8, 44, 21, C.lilas },
		{ "Cristal3", 86, 8, 48, 8, 52, 13, C.cyan, NEON },
		{ "Cristal4", 70, 6, 78, 6, 48, 11, C.cyan, NEON },
		{ "Cristal5", 82, 6, 84, 6, 51, 8, C.amethyste },
		{ "Queue", 78, 4, 30, 6, 70, 16, C.quartz },
		{ "QueueBout", 77, 6, 29, 6, 84, 6, C.amethysteF },
	}
	yeux(l, 64, 90, 118, 70, 5)
	ANIMAUX.MammouthDeCristal = {
		rang = 0,
		rarete = "Secret",
		nom = "Mammouth de cristal",
		phrase = "Un géant de quartz venu des profondeurs",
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
