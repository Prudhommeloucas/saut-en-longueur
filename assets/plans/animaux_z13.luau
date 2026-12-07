--!nocheck
-- T-613 (partie animaux) : construit les 9 animaux de la zone 13 (Cristaux).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 13 seulement.
-- AJOUTER = false : aperçu dans ServerStorage.AnimauxApercu, hors du jeu. AJOUTER = true : ReplicatedStorage.Assets.Animaux
-- (à faire en accord avec P1, qui refait le format des plans d'animaux : taille selon le rang, articulations).
--
-- Style « réaliste féerique » (choix de Loucas, 2026-12-07, comme les zones 11 et 12) : vraies proportions et vrais pelages,
-- faits de cristal (améthyste, quartz, géode, éclats cyan lumineux). Yeux lisibles (reflet blanc), pas de joues roses.
-- Ils sont posés sur un socle de roche bordé de cristaux, qui fait partie du modèle.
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

-- 1. Taupe de quartz (Commun) : elle creuse avec des griffes de quartz, des éclats sur le dos
do
	local C = { pelage = "#5A4A6A", pelageC = "#7A6A8A", rose = "#F4A8C8", quartz = "#F0E8FF" }
	C.roche, C.lilas, C.amethyste = "#4A4458", "#C8A8F0", "#9A5AD8"
	local l = {
		{ "Socle", 54, 52, 36, 66, 120, 8, C.roche },
		{ "SocleCristal", 56, 48, 38, 62, 118, 3, C.lilas },
		{ "Corps", 68, 24, 50, 40, 98, 20, C.pelage },
		{ "Tete", 70, 20, 88, 12, 100, 16, C.pelage },
		{ "Museau", 74, 12, 98, 8, 106, 8, C.pelageC },
		{ "Nez", 77, 6, 106, 2, 107, 4, C.rose },
		{ "PatteG", 62, 8, 92, 8, 110, 8, C.rose },
		{ "PatteD", 90, 8, 92, 8, 110, 8, C.rose },
		{ "GriffeG", 61, 10, 100, 3, 114, 4, C.quartz },
		{ "GriffeD", 89, 10, 100, 3, 114, 4, C.quartz },
		{ "PatteArG", 66, 6, 52, 8, 112, 6, C.rose },
		{ "PatteArD", 88, 6, 52, 8, 112, 6, C.rose },
		{ "Queue", 78, 4, 44, 6, 108, 3, C.rose },
		{ "Cristal1", 74, 6, 62, 6, 90, 9, C.quartz },
		{ "Cristal2", 82, 4, 72, 4, 92, 7, C.lilas },
		{ "Cristal3", 70, 4, 56, 4, 93, 6, C.amethyste },
	}
	yeux(l, 71, 85, 100, 102, 3)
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
		{ "Socle", 54, 52, 36, 66, 120, 8, C.roche },
		{ "SocleCristal", 56, 48, 38, 62, 118, 3, C.lilas },
		{ "Corps", 66, 28, 52, 34, 94, 22, C.beige },
		{ "Dos", 64, 32, 50, 32, 90, 20, C.dos },
		{ "Tete", 70, 20, 82, 12, 100, 14, C.beige },
		{ "Museau", 75, 10, 94, 6, 106, 6, C.beigeC },
		{ "Nez", 77, 6, 100, 2, 106, 3, C.nez },
		{ "Pique1", 66, 6, 54, 6, 84, 7, C.lilas },
		{ "Pique2", 76, 8, 62, 8, 82, 9, C.amethyste },
		{ "Pique3", 88, 6, 70, 6, 85, 6, C.lilas },
		{ "Pique4", 70, 4, 74, 4, 86, 5, C.cyan, NEON },
		{ "Pique5", 82, 4, 56, 4, 86, 5, C.quartz },
		{ "PiqueG", 62, 3, 60, 10, 96, 8, C.amethyste },
		{ "PiqueD", 95, 3, 60, 10, 96, 8, C.amethyste },
		{ "PatteAvG", 70, 6, 78, 6, 114, 4, C.beige },
		{ "PatteAvD", 84, 6, 78, 6, 114, 4, C.beige },
		{ "PatteArG", 68, 6, 56, 6, 114, 4, C.beige },
		{ "PatteArD", 86, 6, 56, 6, 114, 4, C.beige },
	}
	yeux(l, 72, 84, 94, 102, 4)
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
		{ "Socle", 54, 52, 30, 80, 120, 8, C.roche },
		{ "SocleCristal", 56, 48, 32, 76, 118, 3, C.lilas },
		{ "Corps", 70, 20, 48, 44, 104, 12, C.ecaille },
		{ "Ventre", 71, 18, 50, 40, 115, 2, C.ventre },
		{ "Tete", 72, 16, 92, 14, 104, 10, C.ecaille },
		{ "Museau", 74, 12, 104, 8, 107, 6, C.ecailleF },
		{ "PatteAvG", 64, 8, 84, 6, 110, 8, C.ecailleF },
		{ "PatteAvD", 88, 8, 84, 6, 110, 8, C.ecailleF },
		{ "PatteArG", 64, 8, 52, 6, 110, 8, C.ecailleF },
		{ "PatteArD", 88, 8, 52, 6, 110, 8, C.ecailleF },
		{ "Queue1", 76, 8, 30, 18, 108, 7, C.ecaille },
		{ "Queue2", 78, 4, 22, 10, 113, 4, C.ecailleF },
		{ "Crete1", 78, 4, 56, 6, 97, 8, C.quartz },
		{ "Crete2", 77, 6, 68, 8, 94, 11, C.lilas },
		{ "Crete3", 78, 4, 80, 6, 97, 8, C.cyan, NEON },
		{ "Crete4", 78, 4, 94, 4, 100, 5, C.lilas },
	}
	yeux(l, 72, 84, 104, 103, 4)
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
		{ "Socle", 54, 52, 34, 70, 120, 8, C.roche },
		{ "SocleCristal", 56, 48, 36, 66, 118, 3, C.lilas },
		{ "Corps", 62, 36, 46, 46, 86, 26, C.carapace },
		{ "CarapaceBord", 60, 40, 44, 50, 106, 6, C.bord },
		{ "GeodeBord", 68, 24, 56, 26, 84, 3, C.quartz },
		{ "Cristal1", 72, 6, 62, 6, 74, 12, C.amethyste },
		{ "Cristal2", 80, 6, 68, 6, 70, 15, C.lilas },
		{ "Cristal3", 86, 4, 60, 4, 77, 8, C.cyan, NEON },
		{ "Cristal4", 76, 4, 74, 4, 78, 7, C.amethysteF },
		{ "Tete", 72, 16, 90, 14, 96, 14, C.peau },
		{ "Bec", 74, 12, 102, 4, 104, 5, C.bec },
		{ "PatteAvG", 62, 10, 84, 8, 110, 8, C.peau },
		{ "PatteAvD", 88, 10, 84, 8, 110, 8, C.peau },
		{ "PatteArG", 62, 10, 48, 8, 110, 8, C.peau },
		{ "PatteArD", 88, 10, 48, 8, 110, 8, C.peau },
		{ "Queue", 78, 4, 40, 6, 108, 4, C.peau },
	}
	yeux(l, 73, 83, 104, 99, 4)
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
		{ "Socle", 54, 52, 36, 66, 120, 8, C.roche },
		{ "SocleCristal", 56, 48, 38, 62, 118, 3, C.lilas },
		{ "Pilier", 74, 12, 58, 12, 96, 22, C.amethyste },
		{ "CristalBase1", 60, 8, 46, 8, 106, 12, C.lilas },
		{ "CristalBase2", 92, 6, 76, 6, 110, 8, C.cyan, NEON },
		{ "Corps", 72, 16, 58, 12, 76, 20, C.pelage },
		{ "Ventre", 75, 10, 70, 1, 80, 14, C.lilas },
		{ "Tete", 71, 18, 58, 14, 62, 16, C.pelage },
		{ "Museau", 76, 8, 72, 3, 70, 6, C.museau },
		{ "Nez", 77, 6, 75, 1, 70, 3, C.rose },
		{ "OreilleG", 70, 6, 62, 4, 50, 13, C.pelage },
		{ "OreilleGInt", 71, 4, 66, 1, 52, 9, C.rose },
		{ "OreilleD", 84, 6, 62, 4, 50, 13, C.pelage },
		{ "OreilleDInt", 85, 4, 66, 1, 52, 9, C.rose },
		{ "AileG1", 52, 20, 60, 6, 71, 19, C.aile },
		{ "AileG2", 36, 16, 61, 4, 66, 22, C.aile },
		{ "AileGOs1", 51, 21, 60, 6, 69, 3, C.os },
		{ "AileGCoude", 50, 4, 60, 6, 63, 9, C.os },
		{ "AileGOs2", 34, 18, 60, 6, 63, 3, C.os },
		{ "AileGVeine", 46, 2, 59, 8, 67, 18, C.cyan, NEON },
		{ "AileGPointe", 32, 6, 60, 6, 62, 8, C.os },
		{ "AileD1", 88, 20, 60, 6, 71, 19, C.aile },
		{ "AileD2", 108, 16, 61, 4, 66, 22, C.aile },
		{ "AileDOs1", 88, 21, 60, 6, 69, 3, C.os },
		{ "AileDCoude", 106, 4, 60, 6, 63, 9, C.os },
		{ "AileDOs2", 108, 18, 60, 6, 63, 3, C.os },
		{ "AileDVeine", 112, 2, 59, 8, 67, 18, C.cyan, NEON },
		{ "AileDPointe", 122, 6, 60, 6, 62, 8, C.os },
		{ "PiedG", 73, 5, 60, 6, 94, 4, C.os },
		{ "PiedD", 82, 5, 60, 6, 94, 4, C.os },
	}
	yeux(l, 73, 83, 72, 65, 4)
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
		{ "Socle", 46, 68, 22, 104, 120, 8, C.roche },
		{ "SocleCristal", 48, 64, 24, 100, 118, 3, C.lilas },
		{ "Corps", 64, 32, 44, 50, 74, 28, C.laine },
		{ "Laine1", 63, 34, 50, 14, 72, 10, C.laineC },
		{ "Laine2", 63, 34, 72, 14, 72, 10, C.laineC },
		{ "Cou", 70, 20, 86, 12, 66, 20, C.laine },
		{ "Tete", 71, 18, 94, 14, 56, 18, C.face },
		{ "Museau", 73, 14, 108, 8, 64, 10, C.face },
		{ "Naseaux", 75, 10, 116, 1, 66, 3, C.naseau },
		{ "CorneG1", 63, 8, 96, 10, 52, 10, C.amethyste },
		{ "CorneG2", 59, 6, 100, 10, 60, 12, C.amethyste },
		{ "CorneG3", 61, 6, 106, 6, 70, 6, C.lilas },
		{ "CorneGLigne", 62, 10, 95, 12, 56, 2, C.amethysteF },
		{ "CorneD1", 89, 8, 96, 10, 52, 10, C.amethyste },
		{ "CorneD2", 95, 6, 100, 10, 60, 12, C.amethyste },
		{ "CorneD3", 93, 6, 106, 6, 70, 6, C.lilas },
		{ "CorneDLigne", 88, 10, 95, 12, 56, 2, C.amethysteF },
		{ "PatteAvG", 68, 7, 84, 7, 100, 14, C.face },
		{ "SabotAvG", 68, 7, 84, 8, 114, 4, C.amethysteF },
		{ "PatteAvD", 85, 7, 84, 7, 100, 14, C.face },
		{ "SabotAvD", 85, 7, 84, 8, 114, 4, C.amethysteF },
		{ "PatteArG", 68, 7, 48, 7, 100, 14, C.face },
		{ "SabotArG", 68, 7, 48, 8, 114, 4, C.amethysteF },
		{ "PatteArD", 85, 7, 48, 7, 100, 14, C.face },
		{ "SabotArD", 85, 7, 48, 8, 114, 4, C.amethysteF },
		{ "Queue", 76, 8, 38, 8, 78, 10, C.laine },
		{ "Paillette1", 62, 2, 60, 2, 82, 2, C.cyan, NEON },
		{ "Paillette2", 96, 2, 76, 2, 88, 2, C.cyan, NEON },
		{ "Paillette3", 78, 2, 66, 2, 73, 2, C.cyan, NEON },
	}
	yeux(l, 71, 85, 108, 61, 4)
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
		{ "Socle", 46, 68, 20, 110, 120, 8, C.roche },
		{ "SocleBord", 45, 70, 19, 112, 125, 3, C.lilas },
		{ "Corps", 66, 28, 40, 54, 68, 26, C.pelage },
		{ "Ventre", 65, 30, 46, 42, 92, 4, C.quartz },
		{ "Poitrail", 72, 16, 94, 1, 70, 14, C.quartz },
		{ "Cou", 70, 20, 88, 14, 50, 26, C.pelage },
		{ "Tete", 71, 18, 98, 16, 36, 16, C.pelage },
		{ "Museau", 73, 14, 112, 10, 42, 10, C.pelage },
		{ "Nez", 75, 10, 122, 1, 43, 4, C.nez },
		{ "OreilleG", 63, 8, 102, 4, 36, 6, C.pelage },
		{ "OreilleD", 89, 8, 102, 4, 36, 6, C.pelage },
		{ "BoisG1", 72, 4, 104, 4, 22, 15, C.cyan },
		{ "BoisG2", 64, 10, 104, 4, 20, 4, C.cyan },
		{ "BoisG3", 62, 4, 102, 4, 8, 13, C.lilas },
		{ "BoisG4", 70, 4, 106, 4, 10, 11, C.cyan, NEON },
		{ "BoisD1", 84, 4, 104, 4, 22, 15, C.cyan },
		{ "BoisD2", 86, 10, 104, 4, 20, 4, C.cyan },
		{ "BoisD3", 94, 4, 102, 4, 8, 13, C.lilas },
		{ "BoisD4", 86, 4, 106, 4, 10, 11, C.cyan, NEON },
		{ "Tache1", 72, 4, 60, 6, 67, 2, C.quartz },
		{ "Tache2", 84, 4, 74, 6, 67, 2, C.quartz },
		{ "Tache3", 65, 1, 64, 6, 74, 4, C.quartz },
		{ "Tache4", 94, 1, 56, 6, 78, 4, C.quartz },
		{ "PatteAvG", 68, 6, 86, 6, 92, 24, C.pelage },
		{ "SabotAvG", 68, 6, 86, 7, 116, 4, C.sabot },
		{ "PatteAvD", 86, 6, 86, 6, 92, 24, C.pelage },
		{ "SabotAvD", 86, 6, 86, 7, 116, 4, C.sabot },
		{ "CuisseArG", 65, 9, 42, 16, 76, 22, C.pelage },
		{ "PatteArG", 68, 6, 44, 6, 92, 24, C.pelage },
		{ "SabotArG", 68, 6, 44, 7, 116, 4, C.sabot },
		{ "CuisseArD", 86, 9, 42, 16, 76, 22, C.pelage },
		{ "PatteArD", 86, 6, 44, 6, 92, 24, C.pelage },
		{ "SabotArD", 86, 6, 44, 7, 116, 4, C.sabot },
		{ "Queue", 76, 8, 36, 6, 70, 8, C.quartz },
	}
	yeux(l, 71, 85, 114, 38, 4)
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
		{ "Socle", 40, 80, 14, 122, 120, 8, C.roche },
		{ "SocleBord", 39, 82, 13, 124, 125, 3, C.rocheF },
		{ "Amas1", 42, 8, 20, 8, 104, 16, C.amethyste },
		{ "Amas2", 110, 8, 116, 8, 106, 14, C.lilas },
		{ "Amas3", 50, 4, 22, 4, 110, 10, C.cyan, NEON },
		{ "Corps", 64, 32, 40, 58, 70, 24, C.pelage },
		{ "Ventre", 66, 28, 48, 44, 92, 4, C.ventre },
		{ "Epaules", 63, 34, 82, 16, 68, 20, C.pelage },
		{ "Tete", 66, 28, 96, 18, 54, 22, C.pelage },
		{ "Museau", 72, 16, 114, 8, 64, 10, C.ventre },
		{ "Nez", 76, 8, 122, 1, 64, 4, C.nez },
		{ "Gemme", 77, 6, 114, 1, 56, 5, C.cyan, NEON },
		{ "OreilleG", 66, 6, 102, 4, 48, 7, C.pelage },
		{ "OreilleD", 88, 6, 102, 4, 48, 7, C.pelage },
		{ "Cristal1", 70, 6, 50, 6, 58, 13, C.cyan, NEON },
		{ "Cristal2", 78, 6, 62, 6, 54, 17, C.lilas },
		{ "Cristal3", 86, 6, 74, 6, 58, 13, C.cyan, NEON },
		{ "Cristal4", 76, 8, 86, 6, 60, 9, C.amethyste },
		{ "PatteAvG", 66, 9, 92, 9, 88, 28, C.pelage },
		{ "PiedAvG", 65, 11, 94, 10, 116, 4, C.pelage },
		{ "PatteAvD", 85, 9, 92, 9, 88, 28, C.pelage },
		{ "PiedAvD", 84, 11, 94, 10, 116, 4, C.pelage },
		{ "CuisseArG", 63, 10, 40, 20, 72, 26, C.pelage },
		{ "PatteArG", 66, 9, 42, 9, 88, 28, C.pelage },
		{ "PiedArG", 65, 11, 42, 10, 116, 4, C.pelage },
		{ "CuisseArD", 87, 10, 40, 20, 72, 26, C.pelage },
		{ "PatteArD", 85, 9, 42, 9, 88, 28, C.pelage },
		{ "PiedArD", 84, 11, 42, 10, 116, 4, C.pelage },
		{ "Queue1", 76, 8, 24, 18, 72, 7, C.pelage },
		{ "Queue2", 77, 6, 16, 10, 62, 16, C.pelage },
		{ "Queue3", 77, 6, 18, 8, 54, 9, C.pelage },
		{ "QueueBout", 76, 8, 20, 6, 50, 6, C.cyan, NEON },
	}
	yeux(l, 69, 85, 114, 58, 6, C.dore)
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
		{ "Socle", 36, 88, 16, 118, 120, 8, C.roche },
		{ "SocleBord", 35, 90, 15, 120, 125, 3, C.amethyste },
		{ "Corps", 54, 52, 36, 70, 56, 46, C.quartz },
		{ "Bosse", 58, 44, 70, 28, 50, 10, C.quartz },
		{ "Frange", 53, 54, 38, 66, 96, 7, C.frange },
		{ "Tete", 58, 44, 96, 22, 48, 38, C.quartzF },
		{ "OreilleG", 50, 10, 98, 8, 56, 22, C.quartzF },
		{ "OreilleD", 100, 10, 98, 8, 56, 22, C.quartzF },
		{ "Trompe1", 74, 12, 118, 8, 72, 22, C.quartzF },
		{ "Trompe2", 75, 10, 120, 8, 94, 14, C.quartzF },
		{ "Trompe3", 76, 8, 124, 6, 106, 6, C.quartzF },
		{ "DefenseG1", 62, 6, 116, 10, 82, 6, C.blanc },
		{ "DefenseG2", 60, 6, 124, 10, 76, 8, C.cyan, NEON },
		{ "DefenseD1", 92, 6, 116, 10, 82, 6, C.blanc },
		{ "DefenseD2", 94, 6, 124, 10, 76, 8, C.cyan, NEON },
		{ "PatteAvG", 58, 14, 94, 14, 100, 20, C.quartz },
		{ "PatteAvD", 88, 14, 94, 14, 100, 20, C.quartz },
		{ "PatteArG", 58, 14, 40, 14, 100, 20, C.quartz },
		{ "PatteArD", 88, 14, 40, 14, 100, 20, C.quartz },
		{ "Cristal1", 64, 8, 46, 8, 42, 15, C.amethyste },
		{ "Cristal2", 74, 10, 56, 8, 36, 21, C.lilas },
		{ "Cristal3", 86, 8, 48, 8, 44, 13, C.cyan, NEON },
		{ "Cristal4", 70, 6, 78, 6, 40, 11, C.cyan, NEON },
		{ "Cristal5", 82, 6, 84, 6, 43, 8, C.amethyste },
		{ "Queue", 78, 4, 30, 6, 62, 16, C.quartz },
		{ "QueueBout", 77, 6, 29, 6, 76, 6, C.amethysteF },
	}
	yeux(l, 64, 90, 118, 62, 5)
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
