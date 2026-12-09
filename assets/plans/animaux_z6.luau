--!nocheck
-- T-605 (partie animaux) : construit les 9 animaux de la zone 6 (Savane) dans ReplicatedStorage.Assets.Animaux.
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 6 seulement.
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

-- 1. Suricate (Commun) : debout pour guetter, un scarabée entre les pattes
do
	local C = { fauve = "#C8A878", fonce = "#8A6E4E", clair = "#E6D3B0", masque = "#4A3A2A", nez = "#2A2220" }
	C.scarabee, C.scarabeeC = "#2E6B4A", "#4FA070"
	local l = {
		{ "Corps", 70, 20, 66, 16, 70, 44, C.fauve },
		{ "Ventre", 74, 12, 81, 2, 76, 34, C.clair },
		{ "Raie1", 71, 18, 65, 1, 78, 2, C.fonce },
		{ "Raie2", 71, 18, 65, 1, 86, 2, C.fonce },
		{ "Raie3", 71, 18, 65, 1, 94, 2, C.fonce },
		{ "Tete", 71, 18, 68, 18, 52, 18, C.fauve },
		{ "Museau", 75, 10, 86, 8, 60, 8, C.clair },
		{ "Nez", 77, 6, 94, 2, 60, 4, C.nez },
		{ "MasqueG", 70, 6, 81, 6, 56, 8, C.masque },
		{ "MasqueD", 84, 6, 81, 6, 56, 8, C.masque },
		{ "OreilleG", 69, 4, 74, 6, 56, 6, C.fonce },
		{ "OreilleD", 87, 4, 74, 6, 56, 6, C.fonce },
		{ "BrasG", 72, 5, 80, 6, 80, 14, C.fauve },
		{ "BrasD", 83, 5, 80, 6, 80, 14, C.fauve },
		{ "MainG", 72, 5, 82, 6, 94, 4, C.fonce },
		{ "MainD", 83, 5, 82, 6, 94, 4, C.fonce },
		{ "Scarabee", 76, 8, 84, 6, 94, 6, C.scarabee },
		{ "ScarabeeDos", 77, 6, 85, 4, 93, 2, C.scarabeeC },
		{ "ScarabeePattes", 75, 10, 86, 2, 98, 1, C.nez },
		{ "CuisseG", 68, 8, 64, 16, 102, 14, C.fauve },
		{ "CuisseD", 84, 8, 64, 16, 102, 14, C.fauve },
		{ "PiedG", 68, 8, 68, 16, 116, 12, C.fonce },
		{ "PiedD", 84, 8, 68, 16, 116, 12, C.fonce },
		{ "Queue", 78, 4, 56, 10, 108, 6, C.fauve },
		{ "QueueBas", 78, 4, 48, 8, 114, 6, C.fonce },
		{ "QueuePointe", 78, 4, 42, 6, 120, 4, C.masque },
	}
	yeux(l, 71, 84, 88, 58, 5)
	ANIMAUX.Suricate = {
		rang = 1,
		rarete = "Commun",
		nom = "Suricate",
		phrase = "Toujours debout pour guetter la savane",
		parties = l,
	}
end

-- 2. Gazelle (Commun) : une fleur jaune piquée sur la corne
do
	local C = {
		fauve = "#C98A4A",
		clair = "#F2E6D2",
		bande = "#3A2A1E",
		corne = "#3A3028",
		sabot = "#2A2420",
		nez = "#2A2020",
	}
	C.fleur, C.coeur = "#FFD23A", "#E08A1A"
	local l = {
		{ "Corps", 68, 24, 40, 52, 74, 22, C.fauve },
		{ "Ventre", 67, 26, 46, 40, 92, 5, C.clair },
		{ "BandeG", 67, 1, 46, 40, 87, 5, C.bande },
		{ "BandeD", 92, 1, 46, 40, 87, 5, C.bande },
		{ "Croupe", 70, 20, 39, 2, 76, 16, C.clair },
		{ "Queue", 78, 4, 36, 4, 76, 8, C.bande },
		{ "Tete", 70, 20, 92, 18, 40, 16, C.fauve },
		{ "Museau", 74, 12, 110, 10, 46, 10, C.fauve },
		{ "Menton", 74, 12, 109, 10, 55, 2, C.clair },
		{ "Nez", 76, 8, 120, 2, 47, 4, C.nez },
		{ "OreilleG", 64, 8, 96, 4, 38, 6, C.fauve },
		{ "OreilleGInt", 65, 6, 100, 1, 39, 4, C.clair },
		{ "OreilleD", 88, 8, 96, 4, 38, 6, C.fauve },
		{ "OreilleDInt", 89, 6, 100, 1, 39, 4, C.clair },
		{ "CorneG", 74, 3, 96, 4, 26, 14, C.corne },
		{ "CorneGBout", 74, 3, 92, 4, 20, 6, C.corne },
		{ "CorneD", 83, 3, 96, 4, 26, 14, C.corne },
		{ "CorneDBout", 83, 3, 92, 4, 20, 6, C.corne },
		{ "Fleur", 85, 6, 95, 4, 30, 6, C.fleur },
		{ "FleurCoeur", 87, 2, 99, 1, 32, 2, C.coeur },
		{ "PatteAvG", 70, 5, 84, 5, 96, 26, C.fauve },
		{ "SabotAvG", 70, 5, 84, 6, 122, 6, C.sabot },
		{ "PatteAvD", 85, 5, 84, 5, 96, 26, C.fauve },
		{ "SabotAvD", 85, 5, 84, 6, 122, 6, C.sabot },
		{ "CuisseArG", 66, 8, 42, 14, 80, 18, C.fauve },
		{ "CuisseArD", 86, 8, 42, 14, 80, 18, C.fauve },
		{ "PatteArG", 70, 5, 44, 5, 96, 26, C.fauve },
		{ "SabotArG", 70, 5, 44, 6, 122, 6, C.sabot },
		{ "PatteArD", 85, 5, 44, 5, 96, 26, C.fauve },
		{ "SabotArD", 85, 5, 44, 6, 122, 6, C.sabot },
	}
	yeux(l, 69, 86, 111, 44, 5)
	-- Cou penché (demande de KHALDI, 2026-12-09) : de l'épaule au dessous de la tête au lieu d'une colonne de cubes
	local A, B = { 86, 48 }, { 100, 78 }
	incline(l, "Cou", 72, 16, A, B, 12, 0, nil, nil, C.fauve)
	incline(l, "CouBase", 71, 18, A, B, 16, 0, 0, 10, C.fauve)
	ANIMAUX.Gazelle =
		{ rang = 2, rarete = "Commun", nom = "Gazelle", phrase = "Une fleur jaune piquée sur la corne", parties = l }
end

-- 3. Hyène (Peu commun) : dos en pente, un os à ronger
do
	local C =
		{ sable = "#B8A07A", tache = "#4A3A2A", fonce = "#3A2E24", museau = "#2E2620", nez = "#1A1614", os = "#F2EDE0" }
	local l = {
		{ "Corps", 66, 28, 34, 66, 76, 22, C.sable },
		{ "Garrot", 64, 32, 66, 35, 64, 14, C.sable },
		{ "Criniere1", 76, 8, 68, 30, 60, 5, C.fonce },
		{ "Criniere2", 76, 8, 48, 20, 72, 5, C.fonce },
		{ "Tete", 66, 28, 96, 20, 54, 24, C.sable },
		{ "Museau", 72, 16, 116, 12, 64, 12, C.museau },
		{ "Nez", 75, 10, 128, 2, 64, 5, C.nez },
		{ "Os", 64, 32, 122, 4, 72, 3, C.os },
		{ "OsBoutG", 62, 4, 121, 6, 70, 7, C.os },
		{ "OsBoutD", 94, 4, 121, 6, 70, 7, C.os },
		{ "OreilleG", 64, 10, 100, 4, 44, 10, C.sable },
		{ "OreilleGInt", 66, 6, 104, 1, 46, 6, C.fonce },
		{ "OreilleD", 86, 10, 100, 4, 44, 10, C.sable },
		{ "OreilleDInt", 88, 6, 104, 1, 46, 6, C.fonce },
		{ "TacheG1", 63, 1, 74, 6, 68, 6, C.tache },
		{ "TacheG2", 63, 1, 88, 6, 72, 6, C.tache },
		{ "TacheG3", 65, 1, 44, 6, 82, 6, C.tache },
		{ "TacheG4", 65, 1, 56, 6, 88, 5, C.tache },
		{ "TacheD1", 96, 1, 80, 6, 70, 6, C.tache },
		{ "TacheD2", 96, 1, 92, 6, 66, 6, C.tache },
		{ "TacheD3", 94, 1, 40, 6, 86, 6, C.tache },
		{ "TacheD4", 94, 1, 52, 6, 80, 6, C.tache },
		{ "TacheDos", 70, 6, 40, 6, 75, 1, C.tache },
		{ "PatteAvG", 66, 8, 88, 8, 98, 24, C.sable },
		{ "PiedAvG", 66, 8, 88, 9, 122, 6, C.fonce },
		{ "PatteAvD", 86, 8, 88, 8, 98, 24, C.sable },
		{ "PiedAvD", 86, 8, 88, 9, 122, 6, C.fonce },
		{ "PatteArG", 67, 8, 38, 8, 98, 24, C.sable },
		{ "PiedArG", 67, 8, 38, 9, 122, 6, C.fonce },
		{ "PatteArD", 85, 8, 38, 8, 98, 24, C.sable },
		{ "PiedArD", 85, 8, 38, 9, 122, 6, C.fonce },
		{ "Queue", 78, 4, 28, 6, 78, 14, C.sable },
		{ "QueueBout", 77, 6, 26, 6, 92, 8, C.fonce },
	}
	yeux(l, 67, 88, 117, 60, 5)
	ANIMAUX.Hyene =
		{ rang = 3, rarete = "PeuCommun", nom = "Hyène", phrase = "Un os à ronger et un grand sourire", parties = l }
end

-- 4. Zèbre (Peu commun) : un pique-bœuf pour ami sur le dos
do
	local C = { blanc = "#F2F0EA", noir = "#1E1C1C", museau = "#2A2626", sabot = "#2A2424" }
	C.oiseau, C.oiseauF, C.bec = "#8A6A4A", "#5A4430", "#E04A2A"
	local l = {
		{ "Corps", 66, 28, 34, 60, 66, 26, C.blanc },
		{ "RayureG1", 65, 1, 40, 5, 66, 24, C.noir },
		{ "RayureG2", 65, 1, 52, 5, 66, 24, C.noir },
		{ "RayureG3", 65, 1, 64, 5, 66, 24, C.noir },
		{ "RayureG4", 65, 1, 76, 5, 66, 24, C.noir },
		{ "RayureD1", 94, 1, 40, 5, 66, 24, C.noir },
		{ "RayureD2", 94, 1, 52, 5, 66, 24, C.noir },
		{ "RayureD3", 94, 1, 64, 5, 66, 24, C.noir },
		{ "RayureD4", 94, 1, 76, 5, 66, 24, C.noir },
		{ "RayureDos1", 68, 24, 40, 5, 65, 1, C.noir },
		{ "RayureDos2", 68, 24, 52, 5, 65, 1, C.noir },
		{ "RayureDos3", 68, 24, 64, 5, 65, 1, C.noir },
		{ "RayureDos4", 68, 24, 76, 5, 65, 1, C.noir },
		{ "Tete", 70, 20, 96, 16, 34, 18, C.blanc },
		{ "Museau", 72, 16, 112, 12, 42, 12, C.museau },
		{ "OreilleG", 69, 5, 100, 4, 26, 10, C.blanc },
		{ "OreilleGBout", 69, 5, 100, 4, 22, 4, C.noir },
		{ "OreilleD", 86, 5, 100, 4, 26, 10, C.blanc },
		{ "OreilleDBout", 86, 5, 100, 4, 22, 4, C.noir },
		{ "PatteAvG", 68, 6, 86, 6, 92, 30, C.blanc },
		{ "SabotAvG", 68, 6, 86, 7, 122, 6, C.sabot },
		{ "PatteAvD", 86, 6, 86, 6, 92, 30, C.blanc },
		{ "SabotAvD", 86, 6, 86, 7, 122, 6, C.sabot },
		{ "PatteArG", 68, 6, 38, 6, 92, 30, C.blanc },
		{ "SabotArG", 68, 6, 38, 7, 122, 6, C.sabot },
		{ "PatteArD", 86, 6, 38, 6, 92, 30, C.blanc },
		{ "SabotArD", 86, 6, 38, 7, 122, 6, C.sabot },
		{ "Queue", 78, 4, 28, 6, 68, 20, C.blanc },
		{ "QueueBout", 77, 6, 27, 6, 88, 8, C.noir },
		{ "OiseauCorps", 76, 6, 60, 10, 59, 6, C.oiseau },
		{ "OiseauTete", 77, 4, 70, 4, 56, 5, C.oiseau },
		{ "OiseauBec", 78, 2, 74, 3, 58, 2, C.bec },
		{ "OiseauQueue", 77, 4, 56, 4, 60, 3, C.oiseauF },
	}
	yeux(l, 69, 86, 113, 36, 5)
	-- Cou penché (demande de KHALDI, 2026-12-09) : de l'épaule au dessous de la tête au lieu d'une colonne de cubes
	local A, B = { 86, 54 }, { 103, 82 }
	incline(l, "Cou", 70, 20, A, B, 14, 0, nil, nil, C.blanc)
	incline(l, "CouBase", 69, 22, A, B, 18, 0, 0, 8, C.blanc)
	incline(l, "Criniere", 77, 6, A, B, 6, -9, 2, 34, C.noir)
	incline(l, "RayureCouG1", 69, 3, A, B, 10, 0, 21, 25, C.noir)
	incline(l, "RayureCouG2", 69, 3, A, B, 10, 0, 11, 15, C.noir)
	incline(l, "RayureCouD1", 88, 3, A, B, 10, 0, 21, 25, C.noir)
	incline(l, "RayureCouD2", 88, 3, A, B, 10, 0, 11, 15, C.noir)
	ANIMAUX.Zebre =
		{ rang = 4, rarete = "PeuCommun", nom = "Zèbre", phrase = "Un pique-bœuf pour ami sur le dos", parties = l }
end

-- 5. Rhinocéros (Rare) : deux cornes, une touffe d'herbe sèche au coin des lèvres
do
	local C = { gris = "#8E8A84", fonce = "#6A6660", clair = "#A8A49E", corne = "#CFC4AE", sabot = "#4A4642" }
	C.herbe, C.herbeV = "#C8B050", "#8AA040"
	local l = {
		{ "Corps", 52, 56, 26, 84, 62, 44, C.gris },
		{ "Bosse", 58, 44, 84, 24, 56, 6, C.gris },
		{ "Ventre", 54, 52, 30, 76, 105, 2, C.clair },
		{ "PliG1", 51, 1, 84, 3, 66, 36, C.fonce },
		{ "PliG2", 51, 1, 46, 3, 66, 36, C.fonce },
		{ "PliD1", 108, 1, 84, 3, 66, 36, C.fonce },
		{ "PliD2", 108, 1, 46, 3, 66, 36, C.fonce },
		{ "Tete", 62, 36, 106, 28, 70, 30, C.gris },
		{ "Museau", 66, 28, 134, 14, 78, 22, C.gris },
		{ "Levre", 70, 20, 148, 2, 92, 6, C.fonce },
		{ "CorneAv", 75, 10, 140, 8, 62, 16, C.corne },
		{ "CorneAvPointe", 77, 6, 142, 5, 54, 8, C.corne },
		{ "CorneAvBout", 78, 4, 141, 4, 48, 6, C.corne },
		{ "CorneAr", 76, 8, 128, 8, 64, 8, C.corne },
		{ "OreilleG", 62, 8, 108, 6, 58, 12, C.gris },
		{ "OreilleGInt", 63, 6, 114, 1, 60, 8, C.fonce },
		{ "OreilleD", 90, 8, 108, 6, 58, 12, C.gris },
		{ "OreilleDInt", 91, 6, 114, 1, 60, 8, C.fonce },
		{ "PatteAvG", 56, 16, 88, 16, 106, 18, C.gris },
		{ "PiedAvG", 55, 18, 87, 18, 124, 4, C.fonce },
		{ "OngleAvG", 56, 16, 105, 2, 125, 3, C.sabot },
		{ "PatteAvD", 88, 16, 88, 16, 106, 18, C.gris },
		{ "PiedAvD", 87, 18, 87, 18, 124, 4, C.fonce },
		{ "OngleAvD", 88, 16, 105, 2, 125, 3, C.sabot },
		{ "PatteArG", 56, 16, 30, 16, 106, 18, C.gris },
		{ "PiedArG", 55, 18, 29, 18, 124, 4, C.fonce },
		{ "PatteArD", 88, 16, 30, 16, 106, 18, C.gris },
		{ "PiedArD", 87, 18, 29, 18, 124, 4, C.fonce },
		{ "Queue", 78, 4, 20, 6, 68, 20, C.gris },
		{ "QueueBout", 77, 6, 20, 6, 88, 6, C.fonce },
		{ "HerbeTouffe", 72, 16, 147, 4, 96, 4, C.herbe },
		{ "Herbe1", 70, 3, 148, 3, 99, 6, C.herbeV },
		{ "Herbe2", 86, 3, 148, 3, 99, 7, C.herbe },
	}
	yeux(l, 61, 94, 125, 80, 5)
	ANIMAUX.Rhinoceros = {
		rang = 5,
		rarete = "Rare",
		nom = "Rhinocéros",
		phrase = "Une touffe d'herbe sèche au coin des lèvres",
		parties = l,
	}
end

-- 6. Léopard (Rare) : rosettes, une fleur de baobab derrière l'oreille
do
	local C = { jaune = "#D9A848", clair = "#F2E2B8", rosette = "#3A2A1E", centre = "#B87830", nez = "#C07A6A" }
	C.oeil, C.fleur, C.coeur = "#4A5A20", "#F8F4E8", "#E8C040"
	local l = {
		{ "Corps", 66, 28, 30, 64, 74, 24, C.jaune },
		{ "Ventre", 65, 30, 36, 52, 95, 4, C.clair },
		{ "Poitrail", 70, 20, 93, 3, 80, 18, C.clair },
		{ "Cou", 69, 22, 86, 14, 64, 18, C.jaune },
		{ "Tete", 66, 28, 96, 22, 52, 24, C.jaune },
		{ "Museau", 72, 16, 118, 8, 62, 12, C.clair },
		{ "Nez", 76, 8, 126, 2, 62, 5, C.nez },
		{ "Bouche", 79, 2, 126, 1, 67, 4, C.rosette },
		{ "OreilleG", 66, 8, 100, 5, 46, 7, C.jaune },
		{ "OreilleGInt", 67, 6, 105, 1, 47, 5, C.clair },
		{ "OreilleD", 86, 8, 100, 5, 46, 7, C.jaune },
		{ "OreilleDInt", 87, 6, 105, 1, 47, 5, C.clair },
		{ "RosetteG1", 65, 1, 38, 6, 78, 6, C.rosette },
		{ "RosetteG2", 65, 1, 52, 6, 86, 6, C.rosette },
		{ "RosetteG3", 65, 1, 66, 6, 78, 6, C.rosette },
		{ "RosetteG4", 65, 1, 80, 6, 86, 6, C.rosette },
		{ "RosetteD1", 94, 1, 44, 6, 84, 6, C.rosette },
		{ "RosetteD2", 94, 1, 58, 6, 77, 6, C.rosette },
		{ "RosetteD3", 94, 1, 72, 6, 86, 6, C.rosette },
		{ "RosetteD4", 94, 1, 84, 6, 78, 6, C.rosette },
		{ "CentreG1", 64, 1, 53, 4, 87, 4, C.centre },
		{ "CentreG2", 64, 1, 67, 4, 79, 4, C.centre },
		{ "CentreD1", 95, 1, 59, 4, 78, 4, C.centre },
		{ "CentreD2", 95, 1, 73, 4, 87, 4, C.centre },
		{ "RosetteDos1", 74, 5, 44, 5, 73, 1, C.rosette },
		{ "RosetteDos2", 82, 5, 60, 5, 73, 1, C.rosette },
		{ "RosetteDos3", 76, 5, 76, 5, 73, 1, C.rosette },
		{ "TacheTete1", 72, 3, 100, 3, 51, 1, C.rosette },
		{ "TacheTete2", 84, 3, 106, 3, 51, 1, C.rosette },
		{ "PatteAvG", 67, 8, 84, 8, 98, 30, C.jaune },
		{ "PatteAvD", 85, 8, 84, 8, 98, 30, C.jaune },
		{ "CuisseArG", 64, 10, 32, 16, 82, 18, C.jaune },
		{ "CuisseArD", 86, 10, 32, 16, 82, 18, C.jaune },
		{ "PatteArG", 67, 8, 34, 8, 98, 30, C.jaune },
		{ "PatteArD", 85, 8, 34, 8, 98, 30, C.jaune },
		{ "Queue1", 78, 4, 14, 16, 80, 4, C.jaune },
		{ "Queue2", 78, 4, 8, 6, 82, 24, C.jaune },
		{ "QueueBout", 78, 4, 2, 8, 102, 4, C.rosette },
		{ "Fleur", 60, 6, 100, 5, 44, 6, C.fleur },
		{ "FleurCoeur", 59, 2, 102, 2, 46, 2, C.coeur },
	}
	yeux(l, 67, 88, 119, 56, 6, C.oeil)
	ANIMAUX.Leopard =
		{ rang = 6, rarete = "Rare", nom = "Léopard", phrase = "Une fleur de baobab derrière l'oreille", parties = l }
end

-- 7. Girafe (Épique) : une feuille d'acacia au bord des lèvres
do
	local C = { fauve = "#E8C890", tache = "#B06A2E", fonce = "#7A4A22", ossicone = "#6A4A2A", bout = "#3A2A1A" }
	C.sabot, C.nez, C.feuille, C.feuilleC = "#3A3028", "#8A6A4A", "#6A9A3A", "#8AB84A"
	local l = {
		{ "Corps", 68, 24, 52, 40, 64, 24, C.fauve },
		{ "Garrot", 70, 20, 76, 18, 58, 6, C.fauve },
		{ "Tete", 71, 16, 96, 18, 8, 14, C.fauve },
		{ "Museau", 73, 12, 114, 10, 14, 10, C.fauve },
		{ "MuseauBout", 74, 10, 124, 2, 15, 8, C.nez },
		{ "OssiconeG", 73, 3, 100, 3, 2, 6, C.ossicone },
		{ "OssiconeGBout", 72, 5, 99, 5, 0, 3, C.bout },
		{ "OssiconeD", 82, 3, 100, 3, 2, 6, C.ossicone },
		{ "OssiconeDBout", 81, 5, 99, 5, 0, 3, C.bout },
		{ "OreilleG", 65, 6, 102, 4, 10, 4, C.fauve },
		{ "OreilleD", 87, 6, 102, 4, 10, 4, C.fauve },
		{ "TacheG1", 67, 1, 56, 10, 66, 8, C.tache },
		{ "TacheG2", 67, 1, 70, 10, 76, 8, C.tache },
		{ "TacheG3", 67, 1, 82, 8, 66, 10, C.tache },
		{ "TacheD1", 92, 1, 60, 10, 72, 8, C.tache },
		{ "TacheD2", 92, 1, 76, 10, 66, 8, C.tache },
		{ "TacheDos", 74, 8, 60, 10, 63, 1, C.tache },
		{ "PatteAvG", 70, 6, 84, 6, 88, 34, C.fauve },
		{ "SabotAvG", 70, 6, 84, 7, 122, 6, C.sabot },
		{ "PatteAvD", 84, 6, 84, 6, 88, 34, C.fauve },
		{ "SabotAvD", 84, 6, 84, 7, 122, 6, C.sabot },
		{ "PatteArG", 70, 6, 56, 6, 88, 34, C.fauve },
		{ "SabotArG", 70, 6, 56, 7, 122, 6, C.sabot },
		{ "PatteArD", 84, 6, 56, 6, 88, 34, C.fauve },
		{ "SabotArD", 84, 6, 56, 7, 122, 6, C.sabot },
		{ "Queue", 78, 4, 48, 4, 66, 22, C.fauve },
		{ "QueueTouffe", 77, 6, 47, 6, 88, 8, C.fonce },
		{ "Feuille", 84, 8, 118, 4, 22, 3, C.feuille },
		{ "FeuilleBout", 88, 4, 118, 4, 20, 3, C.feuilleC },
	}
	yeux(l, 70, 85, 115, 9, 5)
	-- Cou penché (demande de KHALDI, 2026-12-09) : de l'épaule au dessous de la tête au lieu d'une colonne de cubes
	local A, B = { 84, 60 }, { 102, 110 }
	incline(l, "Cou", 73, 12, A, B, 12, 0, nil, nil, C.fauve)
	incline(l, "CouBase", 71, 16, A, B, 16, 0, 0, 22, C.fauve)
	incline(l, "Criniere1", 77, 4, A, B, 3, -8.5, 4, 22, C.fonce)
	incline(l, "Criniere2", 77, 4, A, B, 3, -6.5, 22, 52, C.fonce)
	incline(l, "TacheCouG1", 70, 3, A, B, 6, 0, 10, 17, C.tache)
	incline(l, "TacheCouG2", 72, 3, A, B, 5, 0, 34, 41, C.tache)
	incline(l, "TacheCouD1", 84, 3, A, B, 5, 0, 26, 32, C.tache)
	incline(l, "TacheCouD2", 84, 3, A, B, 5, 0, 42, 48, C.tache)
	ANIMAUX.Girafe = {
		rang = 7,
		rarete = "Epique",
		nom = "Girafe",
		phrase = "Une feuille d'acacia au bord des lèvres",
		parties = l,
	}
end

-- 8. Éléphant (Mythique) : une douche fraîche au bout de la trompe
do
	local C = { gris = "#8A8480", fonce = "#6A6460", oreille = "#A88C86", defense = "#F2EDE0", ongle = "#D8D0C0" }
	C.eau, C.eauC = "#7CC8F0", "#B8E4FA"
	local l = {
		{ "Corps", 50, 60, 28, 80, 44, 52, C.gris },
		{ "Dos", 56, 48, 36, 64, 40, 4, C.gris },
		{ "PliG1", 49, 1, 50, 3, 50, 40, C.fonce },
		{ "PliG2", 49, 1, 80, 3, 50, 40, C.fonce },
		{ "PliD1", 110, 1, 50, 3, 50, 40, C.fonce },
		{ "PliD2", 110, 1, 80, 3, 50, 40, C.fonce },
		{ "Tete", 58, 44, 104, 30, 34, 42, C.gris },
		{ "Front", 62, 36, 106, 24, 30, 4, C.gris },
		{ "OreilleG", 38, 20, 108, 6, 32, 40, C.gris },
		{ "OreilleGInt", 40, 16, 114, 1, 36, 32, C.oreille },
		{ "OreilleGBas", 42, 14, 108, 6, 72, 8, C.gris },
		{ "OreilleD", 102, 20, 108, 6, 32, 40, C.gris },
		{ "OreilleDInt", 104, 16, 114, 1, 36, 32, C.oreille },
		{ "OreilleDBas", 104, 14, 108, 6, 72, 8, C.gris },
		{ "Trompe1", 72, 16, 134, 10, 56, 22, C.gris },
		{ "Trompe2", 74, 12, 136, 10, 78, 20, C.gris },
		{ "Trompe3", 75, 10, 140, 10, 98, 12, C.gris },
		{ "Trompe4", 75, 10, 146, 10, 104, 8, C.gris },
		{ "TrompePli1", 73, 14, 144, 1, 66, 2, C.fonce },
		{ "TrompePli2", 75, 10, 146, 1, 86, 2, C.fonce },
		{ "Eau1", 77, 6, 152, 4, 96, 6, C.eauC },
		{ "Eau2", 75, 4, 154, 4, 88, 4, C.eau },
		{ "Eau3", 82, 4, 150, 4, 90, 4, C.eau },
		{ "Goutte", 78, 3, 156, 3, 82, 3, C.eauC },
		{ "DefenseG", 66, 5, 132, 12, 72, 5, C.defense },
		{ "DefenseGBout", 66, 5, 142, 5, 66, 6, C.defense },
		{ "DefenseD", 89, 5, 132, 12, 72, 5, C.defense },
		{ "DefenseDBout", 89, 5, 142, 5, 66, 6, C.defense },
		{ "PatteAvG", 54, 20, 86, 20, 96, 28, C.gris },
		{ "PiedAvG", 53, 22, 85, 22, 124, 4, C.fonce },
		{ "OngleAvG", 54, 20, 106, 2, 124, 4, C.ongle },
		{ "PatteAvD", 86, 20, 86, 20, 96, 28, C.gris },
		{ "PiedAvD", 85, 22, 85, 22, 124, 4, C.fonce },
		{ "OngleAvD", 86, 20, 106, 2, 124, 4, C.ongle },
		{ "PatteArG", 54, 20, 32, 20, 96, 28, C.gris },
		{ "PiedArG", 53, 22, 31, 22, 124, 4, C.fonce },
		{ "PatteArD", 86, 20, 32, 20, 96, 28, C.gris },
		{ "PiedArD", 85, 22, 31, 22, 124, 4, C.fonce },
		{ "Queue", 78, 4, 22, 6, 50, 30, C.gris },
		{ "QueueTouffe", 77, 6, 21, 6, 80, 8, C.fonce },
	}
	yeux(l, 57, 97, 131, 48, 6)
	ANIMAUX.Elephant = {
		rang = 8,
		rarete = "Mythique",
		nom = "Éléphant",
		phrase = "Une douche fraîche au bout de la trompe",
		parties = l,
	}
end

-- 9. Éléphant blanc (Secret) : la légende blanche de la savane, couronnée de fleurs
do
	local C = { blanc = "#EEE8E2", ombre = "#D8D0C8", oreille = "#F2C8C4", defense = "#FFF8E8", ongle = "#C8BCA8" }
	C.fleur, C.fleurC, C.etoile = "#FF9EC0", "#FFF0A0", "#BFF6FF"
	local l = {
		{ "Corps", 50, 60, 28, 80, 44, 52, C.blanc },
		{ "Dos", 56, 48, 36, 64, 40, 4, C.blanc },
		{ "PliG1", 49, 1, 50, 3, 50, 40, C.ombre },
		{ "PliG2", 49, 1, 80, 3, 50, 40, C.ombre },
		{ "PliD1", 110, 1, 50, 3, 50, 40, C.ombre },
		{ "PliD2", 110, 1, 80, 3, 50, 40, C.ombre },
		{ "Tete", 58, 44, 104, 30, 34, 42, C.blanc },
		{ "Front", 62, 36, 106, 24, 30, 4, C.blanc },
		{ "Fleur1", 60, 6, 116, 6, 28, 4, C.fleur },
		{ "Fleur2", 70, 6, 110, 6, 27, 4, C.fleurC },
		{ "Fleur3", 84, 6, 110, 6, 27, 4, C.fleur },
		{ "Fleur4", 94, 6, 116, 6, 28, 4, C.fleurC },
		{ "OreilleG", 38, 20, 108, 6, 32, 40, C.blanc },
		{ "OreilleGInt", 40, 16, 114, 1, 36, 32, C.oreille },
		{ "OreilleGBas", 42, 14, 108, 6, 72, 8, C.blanc },
		{ "OreilleD", 102, 20, 108, 6, 32, 40, C.blanc },
		{ "OreilleDInt", 104, 16, 114, 1, 36, 32, C.oreille },
		{ "OreilleDBas", 104, 14, 108, 6, 72, 8, C.blanc },
		{ "Trompe1", 72, 16, 134, 10, 56, 22, C.blanc },
		{ "Trompe2", 74, 12, 136, 10, 78, 20, C.blanc },
		{ "Trompe3", 75, 10, 140, 10, 98, 12, C.blanc },
		{ "Trompe4", 75, 10, 146, 10, 104, 8, C.blanc },
		{ "TrompePli1", 73, 14, 144, 1, 66, 2, C.ombre },
		{ "TrompePli2", 75, 10, 146, 1, 86, 2, C.ombre },
		{ "DefenseG", 66, 5, 132, 12, 72, 5, C.defense },
		{ "DefenseGBout", 66, 5, 142, 5, 66, 6, C.defense },
		{ "DefenseD", 89, 5, 132, 12, 72, 5, C.defense },
		{ "DefenseDBout", 89, 5, 142, 5, 66, 6, C.defense },
		{ "PatteAvG", 54, 20, 86, 20, 96, 28, C.blanc },
		{ "PiedAvG", 53, 22, 85, 22, 124, 4, C.ombre },
		{ "OngleAvG", 54, 20, 106, 2, 124, 4, C.ongle },
		{ "PatteAvD", 86, 20, 86, 20, 96, 28, C.blanc },
		{ "PiedAvD", 85, 22, 85, 22, 124, 4, C.ombre },
		{ "OngleAvD", 86, 20, 106, 2, 124, 4, C.ongle },
		{ "PatteArG", 54, 20, 32, 20, 96, 28, C.blanc },
		{ "PiedArG", 53, 22, 31, 22, 124, 4, C.ombre },
		{ "PatteArD", 86, 20, 32, 20, 96, 28, C.blanc },
		{ "PiedArD", 85, 22, 31, 22, 124, 4, C.ombre },
		{ "Queue", 78, 4, 22, 6, 50, 30, C.blanc },
		{ "QueueTouffe", 77, 6, 21, 6, 80, 8, C.ombre },
		{ "Etoile1", 49, 1, 60, 2, 66, 2, C.etoile, NEON },
		{ "Etoile2", 110, 1, 66, 2, 74, 2, C.etoile, NEON },
		{ "Etoile3", 57, 1, 120, 2, 44, 2, C.etoile, NEON },
	}
	yeux(l, 57, 97, 131, 48, 6)
	ANIMAUX.ElephantBlanc = {
		rang = 0,
		rarete = "Secret",
		nom = "Éléphant blanc",
		phrase = "La légende blanche de la savane, couronnée de fleurs",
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
	m:SetAttribute("Zone", 6)
	m:SetAttribute("Rang", a.rang)
	m:SetAttribute("Rarete", a.rarete)
	m.Parent = dossier
	table.insert(bilan, id .. "=" .. #a.parties)
end
table.sort(bilan)
return table.concat(bilan, ", ")
