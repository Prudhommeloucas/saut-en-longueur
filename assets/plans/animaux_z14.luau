--!nocheck
-- T-614 (partie animaux) : construit les 9 animaux de la zone 14 (Orage).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 14 seulement.
-- AJOUTER = false : aperçu dans ServerStorage.AnimauxApercu, hors du jeu. AJOUTER = true : ReplicatedStorage.Assets.Animaux
-- (à faire en accord avec P1, qui refait le format des plans d'animaux : taille selon le rang, articulations).
--
-- Style « réaliste féerique » (choix de Loucas, 2026-12-07, comme les zones 11 à 13) : vraies proportions et vrais pelages,
-- aux couleurs de l'orage (ardoise, bleu nuit, nuages noirs) avec des éclairs jaunes en Neon. Yeux lisibles (reflet blanc), pas de joues roses.
-- Ils sont posés directement au sol, sans socle (choix de Loucas, 2026-12-09).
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

-- 1. Grenouille des flaques (Commun) : bleu ardoise, un éclair jaune sur chaque flanc
do
	local C = { peau = "#4A6A8A", peauF = "#36506A", ventre = "#C8D8E8", bouche = "#22303E", eclair = "#FFE040" }
	C.ardoise, C.flaque = "#4A5462", "#5A80B0"
	local l = {
		{ "Corps", 64, 32, 52, 34, 102, 24, C.peau },
		{ "Ventre", 68, 24, 85, 2, 110, 14, C.ventre },
		{ "Tete", 62, 36, 74, 20, 92, 18, C.peau },
		{ "Bouche", 64, 32, 94, 1, 104, 2, C.bouche },
		{ "BosseG", 62, 12, 80, 10, 84, 10, C.peau },
		{ "BosseD", 86, 12, 80, 10, 84, 10, C.peau },
		{ "IrisG", 63, 10, 89, 1, 85, 10, C.eclair },
		{ "IrisD", 87, 10, 89, 1, 85, 10, C.eclair },
		{ "MainG", 66, 8, 86, 8, 124, 4, C.peauF },
		{ "MainD", 86, 8, 86, 8, 124, 4, C.peauF },
		{ "CuisseG", 58, 10, 54, 20, 110, 16, C.peauF },
		{ "PiedG", 56, 12, 60, 18, 126, 2, C.peauF },
		{ "CuisseD", 92, 10, 54, 20, 110, 16, C.peauF },
		{ "PiedD", 92, 12, 60, 18, 126, 2, C.peauF },
		{ "EclairG1", 63, 1, 70, 8, 105, 3, C.eclair, NEON },
		{ "EclairG2", 63, 1, 64, 8, 108, 3, C.eclair, NEON },
		{ "EclairG3", 63, 1, 58, 8, 111, 3, C.eclair, NEON },
		{ "EclairD1", 96, 1, 70, 8, 105, 3, C.eclair, NEON },
		{ "EclairD2", 96, 1, 64, 8, 108, 3, C.eclair, NEON },
		{ "EclairD3", 96, 1, 58, 8, 111, 3, C.eclair, NEON },
	}
	yeux(l, 64, 88, 91, 86, 8)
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
		{ "Corps", 68, 24, 54, 32, 96, 24, C.noir },
		{ "AileG", 66, 3, 52, 30, 98, 18, C.aile },
		{ "AileD", 91, 3, 52, 30, 98, 18, C.aile },
		{ "Tete", 70, 20, 78, 16, 80, 18, C.noir },
		{ "Bec", 75, 10, 94, 10, 88, 6, C.bec },
		{ "BecPointe", 77, 6, 104, 3, 90, 4, C.bec },
		{ "Queue", 72, 16, 40, 16, 106, 8, C.noir },
		{ "PatteG", 72, 3, 66, 3, 120, 8, C.patte },
		{ "PatteD", 85, 3, 66, 3, 120, 8, C.patte },
		{ "DoigtsG", 70, 7, 64, 8, 126, 2, C.patte },
		{ "DoigtsD", 83, 7, 64, 8, 126, 2, C.patte },
		{ "Plume", 78, 4, 82, 4, 74, 7, C.eclair, NEON },
		{ "EclairG1", 65, 1, 62, 8, 104, 3, C.eclair, NEON },
		{ "EclairG2", 65, 1, 56, 8, 107, 3, C.eclair, NEON },
		{ "EclairD1", 94, 1, 62, 8, 104, 3, C.eclair, NEON },
		{ "EclairD2", 94, 1, 56, 8, 107, 3, C.eclair, NEON },
	}
	yeux(l, 71, 84, 94, 86, 5, C.eclair)
	ANIMAUX.CorbeauDOrage =
		{ rang = 2, rarete = "Commun", nom = "Corbeau d'orage", phrase = "Il annonce l'orage", parties = l }
end

-- 3. Lapin tonnerre (Peu commun) : lièvre gris assis, le bout des oreilles qui brille
do
	local C = { gris = "#7A8494", clair = "#C8D0DC", rose = "#E8A0B0", blanc = "#F0F4F8", eclair = "#FFE040" }
	C.ardoise, C.flaque = "#4A5462", "#5A80B0"
	local l = {
		{ "Corps", 68, 24, 56, 26, 96, 32, C.gris },
		{ "Poitrail", 72, 16, 81, 2, 100, 22, C.clair },
		{ "Tete", 68, 24, 66, 22, 74, 22, C.gris },
		{ "Museau", 74, 12, 88, 3, 84, 8, C.clair },
		{ "Nez", 78, 4, 91, 1, 84, 3, C.rose },
		{ "OreilleG", 70, 6, 72, 5, 44, 31, C.gris },
		{ "OreilleGInt", 71, 4, 77, 1, 48, 24, C.clair },
		{ "OreilleGBout", 69, 8, 71, 7, 42, 6, C.eclair, NEON },
		{ "OreilleD", 84, 6, 72, 5, 44, 31, C.gris },
		{ "OreilleDInt", 85, 4, 77, 1, 48, 24, C.clair },
		{ "OreilleDBout", 83, 8, 71, 7, 42, 6, C.eclair, NEON },
		{ "PatteG", 71, 6, 76, 6, 114, 14, C.gris },
		{ "PatteD", 83, 6, 76, 6, 114, 14, C.gris },
		{ "CuisseG", 66, 6, 58, 18, 110, 18, C.gris },
		{ "CuisseD", 88, 6, 58, 18, 110, 18, C.gris },
		{ "PiedG", 66, 8, 72, 12, 124, 4, C.clair },
		{ "PiedD", 86, 8, 72, 12, 124, 4, C.clair },
		{ "Queue", 77, 6, 50, 6, 114, 6, C.blanc },
		{ "EclairG1", 65, 1, 66, 6, 112, 3, C.eclair, NEON },
		{ "EclairG2", 65, 1, 62, 6, 115, 3, C.eclair, NEON },
		{ "EclairD1", 94, 1, 66, 6, 112, 3, C.eclair, NEON },
		{ "EclairD2", 94, 1, 62, 6, 115, 3, C.eclair, NEON },
	}
	yeux(l, 70, 84, 88, 80, 5)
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
		{ "Corps", 68, 24, 44, 40, 98, 18, C.gris },
		{ "Tete", 68, 24, 80, 18, 82, 20, C.gris },
		{ "Museau", 74, 12, 98, 4, 92, 8, C.clair },
		{ "Nez", 78, 4, 102, 1, 92, 3, C.rose },
		{ "OreilleG", 68, 7, 84, 5, 74, 9, C.gris },
		{ "OreilleGInt", 69, 5, 89, 1, 76, 6, C.rose },
		{ "OreilleD", 85, 7, 84, 5, 74, 9, C.gris },
		{ "OreilleDInt", 86, 5, 89, 1, 76, 6, C.rose },
		{ "PatteAvG", 69, 6, 84, 6, 114, 14, C.gris },
		{ "PatteAvD", 85, 6, 84, 6, 114, 14, C.gris },
		{ "PatteArG", 69, 6, 46, 6, 114, 14, C.gris },
		{ "PatteArD", 85, 6, 46, 6, 114, 14, C.gris },
		{ "Queue1", 77, 6, 34, 10, 94, 6, C.gris },
		{ "Queue2", 77, 6, 30, 6, 80, 18, C.gris },
		{ "QueueBout", 76, 8, 29, 8, 76, 6, C.eclair, NEON },
		{ "Rayure1", 67, 26, 52, 4, 97, 6, C.eclair, NEON },
		{ "Rayure2", 67, 26, 62, 4, 97, 8, C.eclair, NEON },
		{ "Rayure3", 67, 26, 72, 4, 97, 6, C.eclair, NEON },
		{ "FrontEclair", 78, 4, 98, 1, 83, 5, C.eclair, NEON },
	}
	yeux(l, 70, 84, 98, 86, 5, C.eclair)
	ANIMAUX.ChatEclair =
		{ rang = 4, rarete = "PeuCommun", nom = "Chat éclair", phrase = "Rapide comme l'éclair", parties = l }
end

-- 5. Renard foudre (Rare) : pelage bleu nuit, plastron blanc, la queue qui crépite au bout
do
	local C = { nuit = "#3E4A6E", blanc = "#E8ECF4", noir = "#22242C", eclair = "#FFE040" }
	C.ardoise, C.flaque = "#4A5462", "#5A80B0"
	local l = {
		{ "Corps", 68, 24, 46, 44, 94, 20, C.nuit },
		{ "Poitrail", 71, 18, 88, 4, 96, 18, C.blanc },
		{ "Tete", 68, 24, 88, 18, 76, 20, C.nuit },
		{ "Museau", 73, 14, 106, 10, 86, 8, C.blanc },
		{ "Nez", 77, 6, 116, 1, 86, 3, C.noir },
		{ "OreilleG", 68, 8, 92, 5, 64, 13, C.nuit },
		{ "OreilleGBout", 69, 6, 91, 7, 62, 4, C.noir },
		{ "OreilleD", 84, 8, 92, 5, 64, 13, C.nuit },
		{ "OreilleDBout", 85, 6, 91, 7, 62, 4, C.noir },
		{ "PatteAvG", 70, 6, 86, 6, 110, 18, C.noir },
		{ "PatteAvD", 84, 6, 86, 6, 110, 18, C.noir },
		{ "PatteArG", 70, 6, 48, 6, 110, 18, C.noir },
		{ "PatteArD", 84, 6, 48, 6, 110, 18, C.noir },
		{ "CuisseArG", 67, 8, 46, 14, 98, 18, C.nuit },
		{ "CuisseArD", 85, 8, 46, 14, 98, 18, C.nuit },
		{ "Queue1", 74, 12, 30, 18, 92, 12, C.nuit },
		{ "Queue2", 73, 14, 20, 14, 86, 16, C.nuit },
		{ "QueueBout", 74, 12, 16, 8, 82, 14, C.eclair, NEON },
		{ "EclairG1", 67, 1, 74, 8, 96, 3, C.eclair, NEON },
		{ "EclairG2", 67, 1, 68, 8, 99, 3, C.eclair, NEON },
		{ "EclairG3", 67, 1, 62, 8, 102, 3, C.eclair, NEON },
		{ "EclairD1", 92, 1, 74, 8, 96, 3, C.eclair, NEON },
		{ "EclairD2", 92, 1, 68, 8, 99, 3, C.eclair, NEON },
		{ "EclairD3", 92, 1, 62, 8, 102, 3, C.eclair, NEON },
	}
	yeux(l, 70, 84, 106, 80, 5)
	ANIMAUX.RenardFoudre =
		{ rang = 5, rarete = "Rare", nom = "Renard foudre", phrase = "Sa queue crépite d'étincelles", parties = l }
end

-- 6. Coq girouette (Rare) : un coq perché sur une girouette de métal
do
	local C = { plume = "#5A6272", clair = "#8A929E", cou = "#3E4A6E", sombre = "#2A3450", metal = "#8A929E" }
	C.rouge, C.bec, C.eclair, C.ardoise, C.flaque = "#D83A3A", "#F0C030", "#FFE040", "#4A5462", "#5A80B0"
	local l = {
		{ "Mat", 78, 4, 66, 4, 86, 42, C.metal },
		{ "Fleche", 79, 2, 44, 48, 90, 2, C.metal },
		{ "FlechePointe", 78, 4, 92, 6, 89, 4, C.metal },
		{ "FlecheEmpenne", 77, 6, 40, 8, 88, 6, C.sombre },
		{ "BrasX", 62, 36, 67, 2, 102, 2, C.metal },
		{ "BrasZ", 79, 2, 50, 36, 102, 2, C.metal },
		{ "Corps", 70, 20, 58, 22, 66, 18, C.plume },
		{ "Poitrail", 72, 16, 80, 2, 68, 14, C.clair },
		{ "Cou", 72, 16, 72, 10, 54, 16, C.cou },
		{ "Tete", 73, 14, 76, 12, 46, 12, C.cou },
		{ "Bec", 77, 6, 88, 5, 52, 3, C.bec },
		{ "Crete", 76, 8, 78, 10, 40, 7, C.rouge },
		{ "Barbillon", 78, 4, 86, 2, 55, 6, C.rouge },
		{ "Queue1", 72, 16, 48, 12, 52, 20, C.sombre },
		{ "Queue2", 73, 14, 44, 8, 44, 14, C.sombre },
		{ "QueueBord", 72, 16, 43, 4, 43, 3, C.eclair, NEON },
		{ "AileG", 69, 2, 60, 18, 68, 12, C.sombre },
		{ "AileD", 89, 2, 60, 18, 68, 12, C.sombre },
		{ "PatteG", 74, 3, 66, 3, 84, 4, C.bec },
		{ "PatteD", 83, 3, 66, 3, 84, 4, C.bec },
	}
	yeux(l, 73, 83, 88, 49, 4)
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
		{ "Corps", 64, 32, 40, 56, 80, 24, C.gris },
		{ "Ventre", 66, 28, 48, 40, 102, 4, C.clair },
		{ "Epaules", 63, 34, 80, 16, 78, 20, C.gris },
		{ "Tete", 66, 28, 94, 18, 66, 22, C.gris },
		{ "Museau", 72, 16, 112, 8, 76, 10, C.clair },
		{ "Nez", 76, 8, 120, 1, 76, 4, C.nez },
		{ "OreilleG", 66, 6, 100, 4, 60, 7, C.gris },
		{ "OreilleD", 88, 6, 100, 4, 60, 7, C.gris },
		{ "Rayure1", 63, 34, 48, 4, 79, 8, C.eclair, NEON },
		{ "Rayure2", 63, 34, 58, 4, 79, 10, C.eclair, NEON },
		{ "Rayure3", 63, 34, 68, 4, 79, 8, C.eclair, NEON },
		{ "RayureEpaule", 62, 36, 86, 3, 77, 9, C.eclair, NEON },
		{ "FrontEclair", 78, 4, 112, 1, 67, 6, C.eclair, NEON },
		{ "PatteAvG", 66, 9, 90, 9, 100, 24, C.gris },
		{ "PiedAvG", 65, 11, 92, 10, 124, 4, C.clair },
		{ "PatteAvD", 85, 9, 90, 9, 100, 24, C.gris },
		{ "PiedAvD", 84, 11, 92, 10, 124, 4, C.clair },
		{ "CuisseArG", 63, 10, 40, 20, 82, 24, C.gris },
		{ "PatteArG", 66, 9, 42, 9, 100, 24, C.gris },
		{ "PiedArG", 65, 11, 42, 10, 124, 4, C.clair },
		{ "CuisseArD", 87, 10, 40, 20, 82, 24, C.gris },
		{ "PatteArD", 85, 9, 42, 9, 100, 24, C.gris },
		{ "PiedArD", 84, 11, 42, 10, 124, 4, C.clair },
		{ "Queue1", 76, 8, 24, 18, 82, 7, C.gris },
		{ "Queue2", 77, 6, 16, 10, 72, 16, C.gris },
		{ "QueueRayure", 76, 8, 17, 8, 78, 3, C.eclair, NEON },
		{ "QueueBout", 76, 8, 15, 8, 68, 6, C.noir },
	}
	yeux(l, 69, 85, 112, 70, 6, C.eclair)
	ANIMAUX.TigreFoudre =
		{ rang = 7, rarete = "Epique", nom = "Tigre foudre", phrase = "Des rayures d'éclair", parties = l }
end

-- 8. Lion de l'orage (Mythique) : bleu nuit, crinière en nuage d'orage traversée d'éclairs, paratonnerre à côté
do
	local C = { nuit = "#3E4A6E", nuitC = "#5A6890", nuage = "#2A2C34", nuageC = "#4A4C58", nez = "#1A1C24" }
	C.eclair, C.metal, C.ardoise, C.flaque = "#FFE040", "#8A929E", "#4A5462", "#5A80B0"
	local l = {
		{ "Paratonnerre", 44, 2, 24, 2, 58, 70, C.metal },
		{ "ParatonnerrePointe", 43, 4, 23, 4, 54, 6, C.eclair, NEON },
		{ "Corps", 64, 32, 40, 54, 78, 26, C.nuit },
		{ "Ventre", 66, 28, 48, 40, 102, 4, C.nuitC },
		{ "Criniere", 58, 44, 84, 20, 52, 40, C.nuage },
		{ "CriniereHaut", 62, 36, 86, 16, 46, 8, C.nuageC },
		{ "CriniereG", 56, 4, 86, 16, 62, 22, C.nuageC },
		{ "CriniereD", 100, 4, 86, 16, 62, 22, C.nuageC },
		{ "Tete", 66, 28, 96, 18, 58, 26, C.nuit },
		{ "Museau", 72, 16, 114, 8, 70, 12, C.nuitC },
		{ "Nez", 76, 8, 122, 1, 70, 4, C.nez },
		{ "OreilleG", 66, 6, 100, 4, 42, 6, C.nuit },
		{ "OreilleD", 88, 6, 100, 4, 42, 6, C.nuit },
		{ "EclairG1", 55, 2, 92, 4, 66, 5, C.eclair, NEON },
		{ "EclairG2", 53, 3, 92, 4, 70, 5, C.eclair, NEON },
		{ "EclairG3", 55, 2, 92, 4, 74, 6, C.eclair, NEON },
		{ "EclairD1", 103, 2, 92, 4, 66, 5, C.eclair, NEON },
		{ "EclairD2", 104, 3, 92, 4, 70, 5, C.eclair, NEON },
		{ "EclairD3", 103, 2, 92, 4, 74, 6, C.eclair, NEON },
		{ "EclairHaut", 78, 4, 92, 4, 38, 9, C.eclair, NEON },
		{ "PatteAvG", 66, 9, 90, 9, 100, 24, C.nuit },
		{ "PiedAvG", 65, 11, 92, 10, 124, 4, C.nuitC },
		{ "PatteAvD", 85, 9, 90, 9, 100, 24, C.nuit },
		{ "PiedAvD", 84, 11, 92, 10, 124, 4, C.nuitC },
		{ "CuisseArG", 63, 10, 40, 20, 82, 24, C.nuit },
		{ "PatteArG", 66, 9, 42, 9, 100, 24, C.nuit },
		{ "PiedArG", 65, 11, 42, 10, 124, 4, C.nuitC },
		{ "CuisseArD", 87, 10, 40, 20, 82, 24, C.nuit },
		{ "PatteArD", 85, 9, 42, 9, 100, 24, C.nuit },
		{ "PiedArD", 84, 11, 42, 10, 124, 4, C.nuitC },
		{ "Queue1", 76, 8, 24, 18, 82, 7, C.nuit },
		{ "Queue2", 77, 6, 18, 8, 74, 14, C.nuit },
		{ "QueueBout", 75, 10, 16, 10, 68, 10, C.nuage },
	}
	yeux(l, 69, 85, 114, 64, 6, C.eclair)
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
		{ "Corps", 54, 52, 36, 66, 74, 36, C.nuit },
		{ "Bosse", 52, 56, 64, 34, 56, 24, C.nuage },
		{ "Nuage2", 56, 48, 58, 22, 52, 8, C.nuageC },
		{ "Nuage3", 60, 40, 74, 22, 48, 10, C.nuageC },
		{ "Tete", 60, 40, 98, 22, 66, 36, C.nuage },
		{ "Museau", 66, 28, 120, 6, 82, 18, C.nuitC },
		{ "Naseaux", 70, 20, 126, 1, 88, 4, C.nez },
		{ "Barbe", 66, 28, 112, 10, 102, 10, C.nuage },
		{ "CorneG1", 54, 8, 106, 8, 70, 6, C.corne },
		{ "CorneG2", 52, 6, 108, 6, 60, 11, C.eclair, NEON },
		{ "CorneD1", 98, 8, 106, 8, 70, 6, C.corne },
		{ "CorneD2", 102, 6, 108, 6, 60, 11, C.eclair, NEON },
		{ "PatteAvG", 58, 14, 96, 14, 108, 16, C.nuit },
		{ "SabotAvG", 57, 16, 95, 16, 124, 4, C.nez },
		{ "PatteAvD", 88, 14, 96, 14, 108, 16, C.nuit },
		{ "SabotAvD", 87, 16, 95, 16, 124, 4, C.nez },
		{ "PatteArG", 58, 14, 40, 14, 108, 16, C.nuit },
		{ "SabotArG", 57, 16, 39, 16, 124, 4, C.nez },
		{ "PatteArD", 88, 14, 40, 14, 108, 16, C.nuit },
		{ "SabotArD", 87, 16, 39, 16, 124, 4, C.nez },
		{ "EclairG1", 51, 2, 76, 6, 70, 8, C.eclair, NEON },
		{ "EclairG2", 49, 3, 74, 6, 77, 8, C.eclair, NEON },
		{ "EclairG3", 52, 3, 72, 6, 84, 8, C.eclair, NEON },
		{ "EclairD1", 107, 2, 76, 6, 70, 8, C.eclair, NEON },
		{ "EclairD2", 108, 3, 74, 6, 77, 8, C.eclair, NEON },
		{ "EclairD3", 105, 3, 72, 6, 84, 8, C.eclair, NEON },
		{ "EclairHaut", 78, 4, 70, 4, 40, 10, C.eclair, NEON },
		{ "Queue", 78, 4, 30, 6, 78, 16, C.nuit },
		{ "QueueBout", 77, 6, 29, 6, 92, 6, C.nuage },
	}
	yeux(l, 62, 92, 120, 74, 6, C.eclair)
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
