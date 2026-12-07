--!nocheck
-- T-614 (partie animaux) : construit les 9 animaux de la zone 14 (Orage).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 14 seulement.
-- AJOUTER = false : aperçu dans ServerStorage.AnimauxApercu, hors du jeu. AJOUTER = true : ReplicatedStorage.Assets.Animaux
-- (à faire en accord avec P1, qui refait le format des plans d'animaux : taille selon le rang, articulations).
--
-- Style « réaliste féerique » (choix de Loucas, 2026-12-07, comme les zones 11 à 13) : vraies proportions et vrais pelages,
-- aux couleurs de l'orage (ardoise, bleu nuit, nuages noirs) avec des éclairs jaunes en Neon. Yeux lisibles (reflet blanc), pas de joues roses.
-- Ils sont posés sur un socle d'ardoise couvert d'une flaque, qui fait partie du modèle.
--
-- Même repère que animaux_z10 et z11 : chaque Part est décrite vue de face (fx, fw), vue de profil (pz, pw),
-- hauteur (haut, h), en pixels de planche (sol à y = 128). 20 px = 1 stud. L'animal regarde vers -Z (pz grand = devant).
-- Ce fichier est aussi la source de la planche : assets/plans/planche_animaux.ps1 le relit. Garder le format des lignes :
--   { "Nom", fx, fw, pz, pw, haut, h, C.couleur[, NEON] }   et   yeux(l, fxG, fxD, zAvant, haut, taille[, C.couleur])
-- Les détails dépassent d'au moins 1 px de la pièce qu'ils couvrent : jamais deux faces dans le même plan.

local AJOUTER = false
local ZONE = 14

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

-- 1. Grenouille des flaques (Commun) : bleu ardoise, un éclair jaune sur chaque flanc
do
	local C = { peau = "#4A6A8A", peauF = "#36506A", ventre = "#C8D8E8", bouche = "#22303E", eclair = "#FFE040" }
	C.ardoise, C.flaque = "#4A5462", "#5A80B0"
	local l = {
		{ "Socle", 54, 52, 38, 64, 122, 6, C.ardoise },
		{ "Flaque", 56, 48, 40, 60, 121, 2, C.flaque },
		{ "Corps", 64, 32, 52, 34, 96, 24, C.peau },
		{ "Ventre", 68, 24, 85, 2, 104, 14, C.ventre },
		{ "Tete", 62, 36, 74, 20, 86, 18, C.peau },
		{ "Bouche", 64, 32, 94, 1, 98, 2, C.bouche },
		{ "BosseG", 62, 12, 80, 10, 78, 10, C.peau },
		{ "BosseD", 86, 12, 80, 10, 78, 10, C.peau },
		{ "IrisG", 63, 10, 89, 1, 79, 10, C.eclair },
		{ "IrisD", 87, 10, 89, 1, 79, 10, C.eclair },
		{ "MainG", 66, 8, 86, 8, 118, 4, C.peauF },
		{ "MainD", 86, 8, 86, 8, 118, 4, C.peauF },
		{ "CuisseG", 58, 10, 54, 20, 104, 16, C.peauF },
		{ "PiedG", 56, 12, 60, 18, 120, 2, C.peauF },
		{ "CuisseD", 92, 10, 54, 20, 104, 16, C.peauF },
		{ "PiedD", 92, 12, 60, 18, 120, 2, C.peauF },
		{ "EclairG1", 63, 1, 70, 8, 99, 3, C.eclair, NEON },
		{ "EclairG2", 63, 1, 64, 8, 102, 3, C.eclair, NEON },
		{ "EclairG3", 63, 1, 58, 8, 105, 3, C.eclair, NEON },
		{ "EclairD1", 96, 1, 70, 8, 99, 3, C.eclair, NEON },
		{ "EclairD2", 96, 1, 64, 8, 102, 3, C.eclair, NEON },
		{ "EclairD3", 96, 1, 58, 8, 105, 3, C.eclair, NEON },
	}
	yeux(l, 64, 88, 91, 80, 8)
	ANIMAUX.GrenouilleDesFlaques = {
		rang = 1,
		rarete = "Commun",
		nom = "Grenouille des flaques",
		phrase = "Elle saute de flaque en flaque",
		parties = l,
	}
end

-- 2. Corbeau d'orage (Commun) : plumes noires, œil jaune, une plume-éclair sur la tête
do
	local C = { noir = "#22242C", aile = "#30343E", bec = "#4A4C58", patte = "#5A5C68", eclair = "#FFE040" }
	C.ardoise, C.flaque = "#4A5462", "#5A80B0"
	local l = {
		{ "Socle", 54, 52, 36, 66, 120, 8, C.ardoise },
		{ "Flaque", 56, 48, 38, 62, 118, 3, C.flaque },
		{ "Corps", 68, 24, 54, 32, 86, 24, C.noir },
		{ "AileG", 66, 3, 52, 30, 88, 18, C.aile },
		{ "AileD", 91, 3, 52, 30, 88, 18, C.aile },
		{ "Tete", 70, 20, 78, 16, 70, 18, C.noir },
		{ "Bec", 75, 10, 94, 10, 78, 6, C.bec },
		{ "BecPointe", 77, 6, 104, 3, 80, 4, C.bec },
		{ "Queue", 72, 16, 40, 16, 96, 8, C.noir },
		{ "PatteG", 72, 3, 66, 3, 110, 8, C.patte },
		{ "PatteD", 85, 3, 66, 3, 110, 8, C.patte },
		{ "DoigtsG", 70, 7, 64, 8, 116, 2, C.patte },
		{ "DoigtsD", 83, 7, 64, 8, 116, 2, C.patte },
		{ "Plume", 78, 4, 82, 4, 64, 7, C.eclair, NEON },
		{ "EclairG1", 65, 1, 62, 8, 94, 3, C.eclair, NEON },
		{ "EclairG2", 65, 1, 56, 8, 97, 3, C.eclair, NEON },
		{ "EclairD1", 94, 1, 62, 8, 94, 3, C.eclair, NEON },
		{ "EclairD2", 94, 1, 56, 8, 97, 3, C.eclair, NEON },
	}
	yeux(l, 71, 84, 94, 76, 5, C.eclair)
	ANIMAUX.CorbeauDOrage =
		{ rang = 2, rarete = "Commun", nom = "Corbeau d'orage", phrase = "Il annonce l'orage", parties = l }
end

-- 3. Lapin tonnerre (Peu commun) : lièvre gris assis, le bout des oreilles qui brille
do
	local C = { gris = "#7A8494", clair = "#C8D0DC", rose = "#E8A0B0", blanc = "#F0F4F8", eclair = "#FFE040" }
	C.ardoise, C.flaque = "#4A5462", "#5A80B0"
	local l = {
		{ "Socle", 54, 52, 36, 66, 120, 8, C.ardoise },
		{ "Flaque", 56, 48, 38, 62, 118, 3, C.flaque },
		{ "Corps", 68, 24, 56, 26, 86, 32, C.gris },
		{ "Poitrail", 72, 16, 81, 2, 90, 22, C.clair },
		{ "Tete", 68, 24, 66, 22, 64, 22, C.gris },
		{ "Museau", 74, 12, 88, 3, 74, 8, C.clair },
		{ "Nez", 78, 4, 91, 1, 74, 3, C.rose },
		{ "OreilleG", 70, 6, 72, 5, 34, 31, C.gris },
		{ "OreilleGInt", 71, 4, 77, 1, 38, 24, C.clair },
		{ "OreilleGBout", 69, 8, 71, 7, 32, 6, C.eclair, NEON },
		{ "OreilleD", 84, 6, 72, 5, 34, 31, C.gris },
		{ "OreilleDInt", 85, 4, 77, 1, 38, 24, C.clair },
		{ "OreilleDBout", 83, 8, 71, 7, 32, 6, C.eclair, NEON },
		{ "PatteG", 71, 6, 76, 6, 104, 14, C.gris },
		{ "PatteD", 83, 6, 76, 6, 104, 14, C.gris },
		{ "CuisseG", 66, 6, 58, 18, 100, 18, C.gris },
		{ "CuisseD", 88, 6, 58, 18, 100, 18, C.gris },
		{ "PiedG", 66, 8, 72, 12, 114, 4, C.clair },
		{ "PiedD", 86, 8, 72, 12, 114, 4, C.clair },
		{ "Queue", 77, 6, 50, 6, 104, 6, C.blanc },
		{ "EclairG1", 65, 1, 66, 6, 102, 3, C.eclair, NEON },
		{ "EclairG2", 65, 1, 62, 6, 105, 3, C.eclair, NEON },
		{ "EclairD1", 94, 1, 66, 6, 102, 3, C.eclair, NEON },
		{ "EclairD2", 94, 1, 62, 6, 105, 3, C.eclair, NEON },
	}
	yeux(l, 70, 84, 88, 70, 5)
	ANIMAUX.LapinTonnerre = {
		rang = 3,
		rarete = "PeuCommun",
		nom = "Lapin tonnerre",
		phrase = "Ses oreilles captent le tonnerre",
		parties = l,
	}
end

-- 4. Chat éclair (Peu commun) : chat gris rayé d'éclairs, la queue dressée qui brille au bout
do
	local C = { gris = "#5A6272", clair = "#9AA2B2", rose = "#E8A0B0", eclair = "#FFE040" }
	C.ardoise, C.flaque = "#4A5462", "#5A80B0"
	local l = {
		{ "Socle", 54, 52, 30, 80, 120, 8, C.ardoise },
		{ "Flaque", 56, 48, 32, 76, 118, 3, C.flaque },
		{ "Corps", 68, 24, 44, 40, 88, 18, C.gris },
		{ "Tete", 68, 24, 80, 18, 72, 20, C.gris },
		{ "Museau", 74, 12, 98, 4, 82, 8, C.clair },
		{ "Nez", 78, 4, 102, 1, 82, 3, C.rose },
		{ "OreilleG", 68, 7, 84, 5, 64, 9, C.gris },
		{ "OreilleGInt", 69, 5, 89, 1, 66, 6, C.rose },
		{ "OreilleD", 85, 7, 84, 5, 64, 9, C.gris },
		{ "OreilleDInt", 86, 5, 89, 1, 66, 6, C.rose },
		{ "PatteAvG", 69, 6, 84, 6, 104, 14, C.gris },
		{ "PatteAvD", 85, 6, 84, 6, 104, 14, C.gris },
		{ "PatteArG", 69, 6, 46, 6, 104, 14, C.gris },
		{ "PatteArD", 85, 6, 46, 6, 104, 14, C.gris },
		{ "Queue1", 77, 6, 34, 10, 84, 6, C.gris },
		{ "Queue2", 77, 6, 30, 6, 70, 18, C.gris },
		{ "QueueBout", 76, 8, 29, 8, 66, 6, C.eclair, NEON },
		{ "Rayure1", 67, 26, 52, 4, 87, 6, C.eclair, NEON },
		{ "Rayure2", 67, 26, 62, 4, 87, 8, C.eclair, NEON },
		{ "Rayure3", 67, 26, 72, 4, 87, 6, C.eclair, NEON },
		{ "FrontEclair", 78, 4, 98, 1, 73, 5, C.eclair, NEON },
	}
	yeux(l, 70, 84, 98, 76, 5, C.eclair)
	ANIMAUX.ChatEclair =
		{ rang = 4, rarete = "PeuCommun", nom = "Chat éclair", phrase = "Rapide comme l'éclair", parties = l }
end

-- 5. Renard foudre (Rare) : pelage bleu nuit, plastron blanc, la queue qui crépite au bout
do
	local C = { nuit = "#3E4A6E", blanc = "#E8ECF4", noir = "#22242C", eclair = "#FFE040" }
	C.ardoise, C.flaque = "#4A5462", "#5A80B0"
	local l = {
		{ "Socle", 46, 68, 14, 112, 120, 8, C.ardoise },
		{ "Flaque", 48, 64, 16, 108, 118, 3, C.flaque },
		{ "Corps", 68, 24, 46, 44, 84, 20, C.nuit },
		{ "Poitrail", 71, 18, 88, 4, 86, 18, C.blanc },
		{ "Tete", 68, 24, 88, 18, 66, 20, C.nuit },
		{ "Museau", 73, 14, 106, 10, 76, 8, C.blanc },
		{ "Nez", 77, 6, 116, 1, 76, 3, C.noir },
		{ "OreilleG", 68, 8, 92, 5, 54, 13, C.nuit },
		{ "OreilleGBout", 69, 6, 91, 7, 52, 4, C.noir },
		{ "OreilleD", 84, 8, 92, 5, 54, 13, C.nuit },
		{ "OreilleDBout", 85, 6, 91, 7, 52, 4, C.noir },
		{ "PatteAvG", 70, 6, 86, 6, 100, 18, C.noir },
		{ "PatteAvD", 84, 6, 86, 6, 100, 18, C.noir },
		{ "PatteArG", 70, 6, 48, 6, 100, 18, C.noir },
		{ "PatteArD", 84, 6, 48, 6, 100, 18, C.noir },
		{ "CuisseArG", 67, 8, 46, 14, 88, 18, C.nuit },
		{ "CuisseArD", 85, 8, 46, 14, 88, 18, C.nuit },
		{ "Queue1", 74, 12, 30, 18, 82, 12, C.nuit },
		{ "Queue2", 73, 14, 20, 14, 76, 16, C.nuit },
		{ "QueueBout", 74, 12, 16, 8, 72, 14, C.eclair, NEON },
		{ "EclairG1", 67, 1, 74, 8, 86, 3, C.eclair, NEON },
		{ "EclairG2", 67, 1, 68, 8, 89, 3, C.eclair, NEON },
		{ "EclairG3", 67, 1, 62, 8, 92, 3, C.eclair, NEON },
		{ "EclairD1", 92, 1, 74, 8, 86, 3, C.eclair, NEON },
		{ "EclairD2", 92, 1, 68, 8, 89, 3, C.eclair, NEON },
		{ "EclairD3", 92, 1, 62, 8, 92, 3, C.eclair, NEON },
	}
	yeux(l, 70, 84, 106, 70, 5)
	ANIMAUX.RenardFoudre =
		{ rang = 5, rarete = "Rare", nom = "Renard foudre", phrase = "Sa queue crépite d'étincelles", parties = l }
end

-- 6. Coq girouette (Rare) : un coq perché sur une girouette de métal
do
	local C = { plume = "#5A6272", clair = "#8A929E", cou = "#3E4A6E", sombre = "#2A3450", metal = "#8A929E" }
	C.rouge, C.bec, C.eclair, C.ardoise, C.flaque = "#D83A3A", "#F0C030", "#FFE040", "#4A5462", "#5A80B0"
	local l = {
		{ "Socle", 54, 52, 36, 66, 120, 8, C.ardoise },
		{ "Flaque", 56, 48, 38, 62, 118, 3, C.flaque },
		{ "Mat", 78, 4, 66, 4, 76, 42, C.metal },
		{ "Fleche", 79, 2, 44, 48, 80, 2, C.metal },
		{ "FlechePointe", 78, 4, 92, 6, 79, 4, C.metal },
		{ "FlecheEmpenne", 77, 6, 40, 8, 78, 6, C.sombre },
		{ "BrasX", 62, 36, 67, 2, 92, 2, C.metal },
		{ "BrasZ", 79, 2, 50, 36, 92, 2, C.metal },
		{ "Corps", 70, 20, 58, 22, 56, 18, C.plume },
		{ "Poitrail", 72, 16, 80, 2, 58, 14, C.clair },
		{ "Cou", 72, 16, 72, 10, 44, 16, C.cou },
		{ "Tete", 73, 14, 76, 12, 36, 12, C.cou },
		{ "Bec", 77, 6, 88, 5, 42, 3, C.bec },
		{ "Crete", 76, 8, 78, 10, 30, 7, C.rouge },
		{ "Barbillon", 78, 4, 86, 2, 45, 6, C.rouge },
		{ "Queue1", 72, 16, 48, 12, 42, 20, C.sombre },
		{ "Queue2", 73, 14, 44, 8, 34, 14, C.sombre },
		{ "QueueBord", 72, 16, 43, 4, 33, 3, C.eclair, NEON },
		{ "AileG", 69, 2, 60, 18, 58, 12, C.sombre },
		{ "AileD", 89, 2, 60, 18, 58, 12, C.sombre },
		{ "PatteG", 74, 3, 66, 3, 74, 4, C.bec },
		{ "PatteD", 83, 3, 66, 3, 74, 4, C.bec },
	}
	yeux(l, 73, 83, 88, 39, 4)
	ANIMAUX.CoqGirouette = {
		rang = 6,
		rarete = "Rare",
		nom = "Coq girouette",
		phrase = "Il indique d'où vient le vent",
		parties = l,
	}
end

-- 7. Tigre foudre (Épique) : tigre gris ardoise aux rayures d'éclair lumineuses
do
	local C = { gris = "#5A6272", clair = "#C8D0DC", nez = "#2A2C34", noir = "#22242C", eclair = "#FFE040" }
	C.ardoise, C.flaque = "#4A5462", "#5A80B0"
	local l = {
		{ "Socle", 46, 68, 12, 114, 120, 8, C.ardoise },
		{ "Flaque", 48, 64, 14, 110, 118, 3, C.flaque },
		{ "Corps", 64, 32, 40, 56, 72, 24, C.gris },
		{ "Ventre", 66, 28, 48, 40, 94, 4, C.clair },
		{ "Epaules", 63, 34, 80, 16, 70, 20, C.gris },
		{ "Tete", 66, 28, 94, 18, 58, 22, C.gris },
		{ "Museau", 72, 16, 112, 8, 68, 10, C.clair },
		{ "Nez", 76, 8, 120, 1, 68, 4, C.nez },
		{ "OreilleG", 66, 6, 100, 4, 52, 7, C.gris },
		{ "OreilleD", 88, 6, 100, 4, 52, 7, C.gris },
		{ "Rayure1", 63, 34, 48, 4, 71, 8, C.eclair, NEON },
		{ "Rayure2", 63, 34, 58, 4, 71, 10, C.eclair, NEON },
		{ "Rayure3", 63, 34, 68, 4, 71, 8, C.eclair, NEON },
		{ "RayureEpaule", 62, 36, 86, 3, 69, 9, C.eclair, NEON },
		{ "FrontEclair", 78, 4, 112, 1, 59, 6, C.eclair, NEON },
		{ "PatteAvG", 66, 9, 90, 9, 92, 24, C.gris },
		{ "PiedAvG", 65, 11, 92, 10, 116, 4, C.clair },
		{ "PatteAvD", 85, 9, 90, 9, 92, 24, C.gris },
		{ "PiedAvD", 84, 11, 92, 10, 116, 4, C.clair },
		{ "CuisseArG", 63, 10, 40, 20, 74, 24, C.gris },
		{ "PatteArG", 66, 9, 42, 9, 92, 24, C.gris },
		{ "PiedArG", 65, 11, 42, 10, 116, 4, C.clair },
		{ "CuisseArD", 87, 10, 40, 20, 74, 24, C.gris },
		{ "PatteArD", 85, 9, 42, 9, 92, 24, C.gris },
		{ "PiedArD", 84, 11, 42, 10, 116, 4, C.clair },
		{ "Queue1", 76, 8, 24, 18, 74, 7, C.gris },
		{ "Queue2", 77, 6, 16, 10, 64, 16, C.gris },
		{ "QueueRayure", 76, 8, 17, 8, 70, 3, C.eclair, NEON },
		{ "QueueBout", 76, 8, 15, 8, 60, 6, C.noir },
	}
	yeux(l, 69, 85, 112, 62, 6, C.eclair)
	ANIMAUX.TigreFoudre =
		{ rang = 7, rarete = "Epique", nom = "Tigre foudre", phrase = "Des rayures d'éclair", parties = l }
end

-- 8. Lion de l'orage (Mythique) : bleu nuit, crinière en nuage d'orage traversée d'éclairs, paratonnerre à côté
do
	local C = { nuit = "#3E4A6E", nuitC = "#5A6890", nuage = "#2A2C34", nuageC = "#4A4C58", nez = "#1A1C24" }
	C.eclair, C.metal, C.ardoise, C.flaque = "#FFE040", "#8A929E", "#4A5462", "#5A80B0"
	local l = {
		{ "Socle", 40, 80, 10, 126, 120, 8, C.ardoise },
		{ "Flaque", 42, 76, 12, 122, 118, 3, C.flaque },
		{ "Paratonnerre", 44, 2, 24, 2, 50, 70, C.metal },
		{ "ParatonnerrePointe", 43, 4, 23, 4, 46, 6, C.eclair, NEON },
		{ "Corps", 64, 32, 40, 54, 70, 26, C.nuit },
		{ "Ventre", 66, 28, 48, 40, 94, 4, C.nuitC },
		{ "Criniere", 58, 44, 84, 20, 44, 40, C.nuage },
		{ "CriniereHaut", 62, 36, 86, 16, 38, 8, C.nuageC },
		{ "CriniereG", 56, 4, 86, 16, 54, 22, C.nuageC },
		{ "CriniereD", 100, 4, 86, 16, 54, 22, C.nuageC },
		{ "Tete", 66, 28, 96, 18, 50, 26, C.nuit },
		{ "Museau", 72, 16, 114, 8, 62, 12, C.nuitC },
		{ "Nez", 76, 8, 122, 1, 62, 4, C.nez },
		{ "OreilleG", 66, 6, 100, 4, 34, 6, C.nuit },
		{ "OreilleD", 88, 6, 100, 4, 34, 6, C.nuit },
		{ "EclairG1", 55, 2, 92, 4, 58, 5, C.eclair, NEON },
		{ "EclairG2", 53, 3, 92, 4, 62, 5, C.eclair, NEON },
		{ "EclairG3", 55, 2, 92, 4, 66, 6, C.eclair, NEON },
		{ "EclairD1", 103, 2, 92, 4, 58, 5, C.eclair, NEON },
		{ "EclairD2", 104, 3, 92, 4, 62, 5, C.eclair, NEON },
		{ "EclairD3", 103, 2, 92, 4, 66, 6, C.eclair, NEON },
		{ "EclairHaut", 78, 4, 92, 4, 30, 9, C.eclair, NEON },
		{ "PatteAvG", 66, 9, 90, 9, 92, 24, C.nuit },
		{ "PiedAvG", 65, 11, 92, 10, 116, 4, C.nuitC },
		{ "PatteAvD", 85, 9, 90, 9, 92, 24, C.nuit },
		{ "PiedAvD", 84, 11, 92, 10, 116, 4, C.nuitC },
		{ "CuisseArG", 63, 10, 40, 20, 74, 24, C.nuit },
		{ "PatteArG", 66, 9, 42, 9, 92, 24, C.nuit },
		{ "PiedArG", 65, 11, 42, 10, 116, 4, C.nuitC },
		{ "CuisseArD", 87, 10, 40, 20, 74, 24, C.nuit },
		{ "PatteArD", 85, 9, 42, 9, 92, 24, C.nuit },
		{ "PiedArD", 84, 11, 42, 10, 116, 4, C.nuitC },
		{ "Queue1", 76, 8, 24, 18, 74, 7, C.nuit },
		{ "Queue2", 77, 6, 18, 8, 66, 14, C.nuit },
		{ "QueueBout", 75, 10, 16, 10, 60, 10, C.nuage },
	}
	yeux(l, 69, 85, 114, 56, 6, C.eclair)
	ANIMAUX.LionDeLOrage = {
		rang = 8,
		rarete = "Mythique",
		nom = "Lion de l'orage",
		phrase = "Sa crinière est un nuage d'orage",
		parties = l,
	}
end

-- 9. Bison tonnerre (Secret) : un bison bleu nuit, sa bosse est un nuage d'orage d'où partent des éclairs
do
	local C = { nuit = "#2A3450", nuitC = "#3E4A6E", nuage = "#2A2C34", nuageC = "#4A4C58", nez = "#1A1C24" }
	C.corne, C.eclair, C.ardoise, C.flaque = "#C8D0DC", "#FFE040", "#4A5462", "#5A80B0"
	local l = {
		{ "Socle", 36, 88, 14, 120, 120, 8, C.ardoise },
		{ "Flaque", 38, 84, 16, 116, 118, 3, C.flaque },
		{ "Corps", 54, 52, 36, 66, 66, 36, C.nuit },
		{ "Bosse", 52, 56, 64, 34, 48, 24, C.nuage },
		{ "Nuage2", 56, 48, 58, 22, 44, 8, C.nuageC },
		{ "Nuage3", 60, 40, 74, 22, 40, 10, C.nuageC },
		{ "Tete", 60, 40, 98, 22, 58, 36, C.nuage },
		{ "Museau", 66, 28, 120, 6, 74, 18, C.nuitC },
		{ "Naseaux", 70, 20, 126, 1, 80, 4, C.nez },
		{ "Barbe", 66, 28, 112, 10, 94, 10, C.nuage },
		{ "CorneG1", 54, 8, 106, 8, 62, 6, C.corne },
		{ "CorneG2", 52, 6, 108, 6, 52, 11, C.eclair, NEON },
		{ "CorneD1", 98, 8, 106, 8, 62, 6, C.corne },
		{ "CorneD2", 102, 6, 108, 6, 52, 11, C.eclair, NEON },
		{ "PatteAvG", 58, 14, 96, 14, 100, 16, C.nuit },
		{ "SabotAvG", 57, 16, 95, 16, 116, 4, C.nez },
		{ "PatteAvD", 88, 14, 96, 14, 100, 16, C.nuit },
		{ "SabotAvD", 87, 16, 95, 16, 116, 4, C.nez },
		{ "PatteArG", 58, 14, 40, 14, 100, 16, C.nuit },
		{ "SabotArG", 57, 16, 39, 16, 116, 4, C.nez },
		{ "PatteArD", 88, 14, 40, 14, 100, 16, C.nuit },
		{ "SabotArD", 87, 16, 39, 16, 116, 4, C.nez },
		{ "EclairG1", 51, 2, 76, 6, 62, 8, C.eclair, NEON },
		{ "EclairG2", 49, 3, 74, 6, 69, 8, C.eclair, NEON },
		{ "EclairG3", 52, 3, 72, 6, 76, 8, C.eclair, NEON },
		{ "EclairD1", 107, 2, 76, 6, 62, 8, C.eclair, NEON },
		{ "EclairD2", 108, 3, 74, 6, 69, 8, C.eclair, NEON },
		{ "EclairD3", 105, 3, 72, 6, 76, 8, C.eclair, NEON },
		{ "EclairHaut", 78, 4, 70, 4, 32, 10, C.eclair, NEON },
		{ "Queue", 78, 4, 30, 6, 70, 16, C.nuit },
		{ "QueueBout", 77, 6, 29, 6, 84, 6, C.nuage },
	}
	yeux(l, 62, 92, 120, 66, 6, C.eclair)
	ANIMAUX.BisonTonnerre = {
		rang = 0,
		rarete = "Secret",
		nom = "Bison tonnerre",
		phrase = "Quand il court, le ciel gronde",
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
