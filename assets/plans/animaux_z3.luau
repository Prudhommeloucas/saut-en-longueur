--!nocheck
-- ATTENTION (D-47, 2026-12-10) : les supports au sol (rocher, bûche, feuille, branche, eau, neige…) ont été retirés à la main
-- dans Assets.Animaux. Relancer ce plan les remettrait : les enlever d'abord ici (voir Registre des modèles).
-- T-602 (partie animaux) : construit les 9 animaux de la zone 3 (Banquise) dans ReplicatedStorage.Assets.Animaux,
-- d'après la planche Claude Design « Animaux de la zone 3 » (https://claude.ai/artifact/E7XYV8aKDLDQh8NocBAuuH).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 3 seulement.
--
-- Même méthode que animaux_z1.luau : chaque Part est décrite par la planche, vue de face (fx, fw),
-- vue de profil (pz, pw), hauteur (haut, h), en pixels de la planche (sol à y = 128). 20 px = 1 stud.
-- L'animal regarde vers -Z (pz grand = devant).

local S = 1 / 20

local PALETTE = {
	noir = Color3.fromRGB(27, 27, 34),
	blanc = Color3.fromRGB(255, 255, 255),
	joue = Color3.fromRGB(255, 143, 171),
}

-- p = { nom, fx, fw, pz, pw, haut, h, couleur, matiere? }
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
		part.Color = p[8]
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

-- Yeux brillants : œil noir et petit reflet blanc en haut à gauche, posé devant
local function yeux(liste, fxG, fxD, pz, haut, h, couleur)
	h = h or 10
	table.insert(liste, { "OeilG", fxG, 8, pz, 3, haut, h, couleur or PALETTE.noir, couleur and Enum.Material.Neon })
	table.insert(liste, { "OeilD", fxD, 8, pz, 3, haut, h, couleur or PALETTE.noir, couleur and Enum.Material.Neon })
	if not couleur then
		table.insert(liste, { "RefletG", fxG + 1, 3, pz + 3, 1, haut + 1, 3, PALETTE.blanc, Enum.Material.Neon })
		table.insert(liste, { "RefletD", fxD + 1, 3, pz + 3, 1, haut + 1, 3, PALETTE.blanc, Enum.Material.Neon })
	end
end

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local NEON = Enum.Material.Neon
local B = PALETTE.blanc

local ANIMAUX = {}

-- 1. Manchot (Commun) : écharpe rayée, toujours frileux
do
	local noir, noirF, bord = rgb(43, 47, 58), rgb(30, 34, 43), rgb(70, 76, 92)
	local orange, orangeF, rouge = rgb(255, 154, 60), rgb(230, 120, 40), rgb(230, 69, 69)
	local plume = rgb(232, 238, 246)
	local l = {
		{ "Corps", 54, 52, 50, 44, 66, 56, noir },
		{ "Ventre", 62, 36, 93, 2, 76, 44, B },
		{ "VentreRaie1", 66, 28, 94, 1, 108, 2, plume },
		{ "VentreRaie2", 66, 28, 94, 1, 116, 2, plume },
		{ "CoeurVentre", 77, 6, 94, 1, 96, 6, rgb(255, 182, 200) },
		{ "Tete", 56, 48, 60, 44, 28, 42, noir },
		{ "Bonnet", 60, 40, 64, 36, 20, 10, rouge },
		{ "BonnetRaie", 59, 42, 63, 38, 26, 3, B },
		{ "Pompon", 74, 12, 76, 12, 10, 10, B },
		{ "AileGBout", 44, 10, 58, 30, 102, 2, rgb(220, 226, 236) },
		{ "AileDBout", 106, 10, 58, 30, 102, 2, rgb(220, 226, 236) },
		{ "QueueG", 70, 6, 40, 8, 116, 8, noirF },
		{ "QueueD", 86, 6, 40, 8, 116, 8, noirF },
		{ "EcharpePan2", 84, 8, 96, 3, 74, 12, rouge },
		{ "EcharpePan2Raie", 84, 8, 97, 3, 80, 3, B },
		{ "Visage", 64, 32, 103, 2, 40, 26, B },
		{ "Bec", 74, 12, 104, 14, 58, 6, orange },
		{ "BecBout", 76, 8, 116, 4, 60, 4, orangeF },
		{ "JoueG", 63, 8, 104, 2, 58, 4, PALETTE.joue },
		{ "JoueD", 89, 8, 104, 2, 58, 4, PALETTE.joue },
		{ "Echarpe", 53, 54, 56, 42, 68, 7, rouge },
		{ "EcharpeRaie1", 61, 6, 97, 2, 68, 7, B },
		{ "EcharpeRaie2", 77, 6, 97, 2, 68, 7, B },
		{ "EcharpeRaie3", 93, 6, 97, 2, 68, 7, B },
		{ "EcharpePan", 92, 8, 96, 4, 74, 18, rouge },
		{ "EcharpePanRaie", 92, 8, 97, 4, 82, 3, B },
		{ "EcharpeFrange", 92, 8, 96, 4, 92, 3, B },
		{ "AileG", 44, 10, 58, 30, 76, 28, noirF },
		{ "AileGBord", 43, 10, 58, 30, 76, 4, bord },
		{ "AileD", 106, 10, 58, 30, 76, 28, noirF },
		{ "AileDBord", 107, 10, 58, 30, 76, 4, bord },
		{ "PiedG", 58, 16, 82, 20, 122, 6, orange },
		{ "OrteilG1", 58, 4, 100, 3, 124, 4, orangeF },
		{ "OrteilG2", 68, 4, 100, 3, 124, 4, orangeF },
		{ "PiedD", 86, 16, 82, 20, 122, 6, orange },
		{ "OrteilD1", 86, 4, 100, 3, 124, 4, orangeF },
		{ "OrteilD2", 96, 4, 100, 3, 124, 4, orangeF },
		{ "Queue", 74, 12, 42, 10, 112, 8, noir },
	}
	yeux(l, 68, 84, 104, 46)
	ANIMAUX.Manchot = { pc = 72, rang = 1, rarete = "Commun", parties = l }
end

-- 2. Phoque (Commun) : une balle toujours en équilibre
do
	local gris, clair, tache = rgb(217, 222, 230), rgb(242, 245, 249), rgb(174, 182, 194)
	local nez, moust, rouge = rgb(43, 43, 51), rgb(154, 163, 175), rgb(230, 69, 69)
	local l = {
		{ "Corps", 50, 60, 22, 76, 90, 32, gris },
		{ "Ventre", 56, 48, 26, 70, 119, 4, clair },
		{ "Poitrail", 62, 36, 97, 2, 92, 26, clair },
		{ "TacheG1", 49, 1, 40, 8, 96, 8, tache },
		{ "TacheG2", 49, 1, 66, 6, 104, 6, tache },
		{ "TacheD1", 110, 1, 50, 8, 100, 6, tache },
		{ "TacheD2", 110, 1, 76, 6, 108, 6, tache },
		{ "TacheDos", 70, 8, 44, 8, 89, 1, tache },
		{ "TacheTete", 92, 6, 104, 6, 51, 1, tache },
		{ "Tete", 56, 48, 88, 40, 52, 40, gris },
		{ "Museau", 66, 28, 126, 8, 66, 16, clair },
		{ "Nez", 76, 8, 133, 2, 66, 6, nez },
		{ "NezReflet", 77, 3, 134, 1, 67, 2, B, NEON },
		{ "MoustacheG1", 48, 14, 126, 2, 72, 2, moust },
		{ "MoustacheG2", 48, 14, 126, 2, 76, 2, moust },
		{ "MoustacheD1", 98, 14, 126, 2, 72, 2, moust },
		{ "MoustacheD2", 98, 14, 126, 2, 76, 2, moust },
		{ "JoueG", 59, 8, 127, 2, 68, 4, PALETTE.joue },
		{ "JoueD", 93, 8, 127, 2, 68, 4, PALETTE.joue },
		{ "NoeudG", 70, 8, 97, 3, 90, 8, rouge },
		{ "NoeudD", 82, 8, 97, 3, 90, 8, rouge },
		{ "NoeudCentre", 78, 4, 99, 2, 92, 4, rgb(180, 40, 50) },
		{ "NageoireAvG", 40, 14, 96, 16, 108, 14, tache },
		{ "NageoireAvD", 106, 14, 96, 16, 108, 14, tache },
		{ "Queue", 66, 28, 6, 18, 108, 14, tache },
		{ "QueueG", 58, 12, 0, 8, 112, 10, tache },
		{ "QueueD", 90, 12, 0, 8, 112, 10, tache },
		{ "Balle", 66, 28, 96, 26, 26, 24, rgb(255, 111, 145) },
		{ "BalleRaie", 65, 30, 95, 28, 34, 6, rgb(255, 211, 77) },
		{ "BalleRaie2", 77, 6, 95, 28, 27, 22, rgb(79, 163, 255) },
		{ "BalleReflet", 69, 6, 122, 1, 29, 4, B, NEON },
		{ "BalleHaut", 74, 12, 103, 12, 24, 2, rgb(255, 211, 77) },
		{ "PointMuseau1", 70, 2, 134, 1, 72, 2, moust },
		{ "PointMuseau2", 72, 2, 134, 1, 76, 2, moust },
		{ "PointMuseau3", 88, 2, 134, 1, 72, 2, moust },
		{ "PointMuseau4", 86, 2, 134, 1, 76, 2, moust },
		{ "GriffesG", 42, 10, 112, 1, 118, 2, rgb(130, 138, 150) },
		{ "GriffesD", 108, 10, 112, 1, 118, 2, rgb(130, 138, 150) },
		{ "TacheTete2", 62, 6, 96, 6, 51, 1, tache },
		{ "TacheDos2", 86, 6, 64, 8, 89, 1, tache },
	}
	yeux(l, 66, 86, 127, 54)
	ANIMAUX.Phoque = { pc = 60, rang = 2, rarete = "Commun", parties = l }
end

-- 3. Lièvre arctique (Peu commun) : bonnet tricoté à pompon
do
	local corps, tete, ombre = rgb(240, 245, 251), rgb(247, 250, 253), rgb(227, 234, 242)
	local noir, rose, bleu, bleuF = rgb(58, 63, 74), rgb(255, 182, 200), rgb(79, 163, 255), rgb(47, 127, 217)
	local poil = rgb(190, 200, 212)
	local l = {
		{ "Corps", 58, 44, 44, 50, 88, 32, corps },
		{ "Ventre", 66, 28, 93, 2, 94, 22, B },
		{ "CuisseG", 56, 8, 50, 20, 98, 22, corps },
		{ "CuisseD", 96, 8, 50, 20, 98, 22, corps },
		{ "Tete", 54, 52, 80, 46, 50, 40, tete },
		{ "OreilleG", 60, 12, 92, 10, 14, 32, tete },
		{ "OreilleGBout", 60, 12, 92, 10, 6, 8, noir },
		{ "OreilleGInt", 64, 4, 101, 2, 16, 26, rose },
		{ "OreilleD", 88, 12, 92, 10, 14, 32, tete },
		{ "OreilleDBout", 88, 12, 92, 10, 6, 8, noir },
		{ "OreilleDInt", 92, 4, 101, 2, 16, 26, rose },
		{ "Bonnet", 53, 54, 79, 48, 40, 12, bleu },
		{ "BonnetRaie", 52, 56, 78, 50, 44, 2, B },
		{ "BonnetBord", 52, 56, 78, 50, 50, 5, bleuF },
		{ "Pompon", 74, 12, 98, 12, 28, 12, B },
		{ "JoueG", 59, 8, 125, 2, 76, 4, PALETTE.joue },
		{ "JoueD", 93, 8, 125, 2, 76, 4, PALETTE.joue },
		{ "Nez", 77, 6, 126, 2, 76, 4, rose },
		{ "DentG", 77, 3, 126, 1, 82, 3, B },
		{ "DentD", 80, 3, 126, 1, 82, 3, B },
		{ "MoustacheG1", 46, 10, 120, 2, 78, 1, poil },
		{ "MoustacheG2", 46, 10, 120, 2, 82, 1, poil },
		{ "MoustacheD1", 104, 10, 120, 2, 78, 1, poil },
		{ "MoustacheD2", 104, 10, 120, 2, 82, 1, poil },
		{ "PatteAvG", 64, 8, 90, 8, 110, 10, corps },
		{ "PatteAvD", 88, 8, 90, 8, 110, 10, corps },
		{ "PiedG", 56, 18, 50, 30, 120, 8, ombre },
		{ "CoussinetG", 60, 10, 79, 1, 123, 4, rose },
		{ "PiedD", 86, 18, 50, 30, 120, 8, ombre },
		{ "CoussinetD", 90, 10, 79, 1, 123, 4, rose },
		{ "Queue", 74, 12, 34, 12, 92, 12, B },
		{ "QueueTouffe", 76, 8, 30, 6, 90, 8, B },
		{ "BonnetFlocon", 77, 6, 127, 1, 42, 6, B },
		{ "BonnetFloconG", 52, 1, 100, 6, 42, 6, B },
		{ "BonnetFloconD", 107, 1, 100, 6, 42, 6, B },
		{ "TouffeJoueG", 48, 6, 106, 16, 76, 10, tete },
		{ "TouffeJoueD", 106, 6, 106, 16, 76, 10, tete },
		{ "TouffeVentre", 74, 12, 94, 2, 92, 4, B },
		{ "NezReflet", 78, 2, 128, 1, 76, 2, B, NEON },
	}
	yeux(l, 66, 86, 125, 62)
	ANIMAUX.LievreArctique = { pc = 69, rang = 3, rarete = "PeuCommun", parties = l }
end

-- 4. Renard polaire (Peu commun) : une barrette flocon de neige
do
	local blanc, ombre, rose = rgb(244, 247, 251), rgb(224, 231, 240), rgb(255, 199, 214)
	local nez, cyan, poil = rgb(43, 43, 51), rgb(110, 231, 255), rgb(180, 190, 205)
	local l = {
		{ "Corps", 58, 44, 40, 52, 84, 30, blanc },
		{ "Poitrail", 70, 20, 91, 2, 88, 24, B },
		{ "Ventre", 62, 36, 44, 44, 113, 2, B },
		{ "OmbreDos", 66, 28, 50, 30, 83, 1, ombre },
		{ "Tete", 52, 56, 86, 42, 40, 44, blanc },
		{ "Museau", 66, 28, 126, 12, 66, 18, B },
		{ "Nez", 76, 8, 137, 2, 66, 6, nez },
		{ "NezReflet", 77, 3, 138, 1, 67, 2, B, NEON },
		{ "OreilleG", 54, 14, 96, 10, 22, 20, blanc },
		{ "OreilleGInt", 58, 6, 105, 2, 28, 12, rose },
		{ "OreilleD", 92, 14, 96, 10, 22, 20, blanc },
		{ "OreilleDInt", 96, 6, 105, 2, 28, 12, rose },
		{ "JoueG", 59, 8, 127, 2, 70, 4, PALETTE.joue },
		{ "JoueD", 93, 8, 127, 2, 70, 4, PALETTE.joue },
		{ "MoustacheG1", 46, 10, 124, 2, 72, 1, poil },
		{ "MoustacheG2", 46, 10, 124, 2, 76, 1, poil },
		{ "MoustacheD1", 104, 10, 124, 2, 72, 1, poil },
		{ "MoustacheD2", 104, 10, 124, 2, 76, 1, poil },
		{ "Barrette", 90, 10, 112, 10, 36, 10, cyan, NEON },
		{ "BarretteCoeur", 93, 4, 121, 2, 39, 4, B, NEON },
		{ "BarretteBrasH", 88, 14, 116, 2, 40, 2, cyan, NEON },
		{ "BarretteBrasV", 94, 2, 116, 2, 34, 14, cyan, NEON },
		{ "PatteAvG", 60, 10, 80, 10, 112, 12, blanc },
		{ "PiedAvG", 59, 12, 79, 12, 124, 4, ombre },
		{ "PatteAvD", 90, 10, 80, 10, 112, 12, blanc },
		{ "PiedAvD", 89, 12, 79, 12, 124, 4, ombre },
		{ "PatteArG", 60, 10, 44, 10, 112, 12, blanc },
		{ "PiedArG", 59, 12, 43, 12, 124, 4, ombre },
		{ "PatteArD", 90, 10, 44, 10, 112, 12, blanc },
		{ "PiedArD", 89, 12, 43, 12, 124, 4, ombre },
		{ "QueueArriere", 66, 40, 16, 24, 100, 20, B },
		{ "QueueCote", 104, 18, 30, 80, 104, 18, B },
		{ "QueueAvant", 52, 70, 92, 18, 106, 16, B },
		{ "QueueBout", 38, 14, 92, 18, 104, 18, ombre },
		{ "FloconQueue", 60, 6, 110, 1, 108, 6, cyan, NEON },
		{ "TouffePoitrail", 72, 16, 92, 3, 106, 6, B },
		{ "TouffeJoueG", 46, 8, 108, 16, 66, 12, blanc },
		{ "TouffeJoueD", 106, 8, 108, 16, 66, 12, blanc },
		{ "OreilleGPoil", 58, 6, 106, 1, 36, 4, B },
		{ "OreilleDPoil", 96, 6, 106, 1, 36, 4, B },
		{ "CoussinetG", 61, 8, 91, 1, 125, 3, rose },
		{ "CoussinetD", 91, 8, 91, 1, 125, 3, rose },
	}
	yeux(l, 66, 86, 127, 52)
	ANIMAUX.RenardPolaire = { pc = 66, rang = 4, rarete = "PeuCommun", parties = l }
end

-- 5. Morse (Rare) : moustache de grand-père
do
	local brun, fonce, ventre = rgb(185, 138, 110), rgb(147, 102, 77), rgb(207, 165, 138)
	local moust, defense, nez = rgb(227, 195, 164), rgb(255, 246, 220), rgb(90, 58, 42)
	local l = {
		{ "Corps", 40, 80, 24, 80, 80, 42, brun },
		{ "Ventre", 56, 48, 30, 70, 119, 4, ventre },
		{ "Poitrail", 56, 48, 103, 2, 90, 30, ventre },
		{ "Pli1", 39, 82, 50, 3, 86, 36, fonce },
		{ "Pli2", 39, 82, 70, 3, 86, 36, fonce },
		{ "Pli3", 39, 82, 88, 3, 86, 36, fonce },
		{ "Ride1", 60, 40, 40, 4, 79, 1, fonce },
		{ "Ride2", 60, 40, 60, 4, 79, 1, fonce },
		{ "Ride3", 60, 40, 80, 4, 79, 1, fonce },
		{ "Tete", 50, 60, 90, 44, 40, 46, brun },
		{ "TacheTete", 74, 12, 100, 14, 39, 1, fonce },
		{ "SourcilG", 62, 12, 133, 2, 46, 3, moust },
		{ "SourcilD", 86, 12, 133, 2, 46, 3, moust },
		{ "Moustache", 58, 44, 132, 8, 62, 16, moust },
		{ "Point1", 62, 3, 140, 1, 66, 3, fonce },
		{ "Point2", 70, 3, 140, 1, 70, 3, fonce },
		{ "Point3", 78, 3, 140, 1, 66, 3, fonce },
		{ "Point4", 86, 3, 140, 1, 70, 3, fonce },
		{ "Point5", 94, 3, 140, 1, 66, 3, fonce },
		{ "Nez", 74, 12, 134, 6, 58, 6, nez },
		{ "NezReflet", 76, 4, 140, 1, 59, 2, B, NEON },
		{ "DefenseG", 64, 6, 134, 6, 78, 22, defense },
		{ "DefenseGBout", 65, 4, 135, 4, 100, 3, rgb(235, 225, 200) },
		{ "DefenseD", 90, 6, 134, 6, 78, 22, defense },
		{ "DefenseDBout", 91, 4, 135, 4, 100, 3, rgb(235, 225, 200) },
		{ "JoueG", 50, 8, 133, 2, 64, 4, PALETTE.joue },
		{ "JoueD", 102, 8, 133, 2, 64, 4, PALETTE.joue },
		{ "NageoireAvG", 30, 16, 96, 14, 108, 14, fonce },
		{ "NageoireAvD", 114, 16, 96, 14, 108, 14, fonce },
		{ "NageoireArG", 50, 20, 8, 18, 112, 10, fonce },
		{ "NageoireArD", 90, 20, 8, 18, 112, 10, fonce },
		{ "Bonnet", 60, 40, 96, 32, 32, 8, rgb(40, 60, 110) },
		{ "BonnetRevers", 59, 42, 95, 34, 38, 4, rgb(60, 85, 140) },
		{ "BonnetPompon", 76, 8, 108, 8, 26, 6, rgb(230, 69, 69) },
		{ "PoilG", 50, 8, 138, 2, 70, 1, moust },
		{ "PoilD", 102, 8, 138, 2, 70, 1, moust },
		{ "GriffesG", 30, 16, 109, 2, 118, 2, moust },
		{ "GriffesD", 114, 16, 109, 2, 118, 2, moust },
		{ "TacheVentre1", 70, 8, 104, 1, 100, 6, fonce },
		{ "TacheVentre2", 84, 6, 104, 1, 110, 4, fonce },
	}
	yeux(l, 64, 88, 133, 50)
	ANIMAUX.Morse = { pc = 64, rang = 5, rarete = "Rare", parties = l }
end

-- 6. Loup blanc (Rare) : pendentif lune autour du cou
do
	local blanc, gris, rose = rgb(230, 235, 242), rgb(184, 194, 207), rgb(255, 199, 214)
	local nez, bleu, lune, poil = rgb(43, 43, 51), rgb(79, 163, 255), rgb(255, 229, 138), rgb(170, 180, 195)
	local l = {
		{ "Corps", 58, 44, 34, 66, 86, 28, blanc },
		{ "Ventre", 62, 36, 40, 54, 113, 2, B },
		{ "Dos", 62, 36, 38, 58, 85, 1, gris },
		{ "Tete", 52, 56, 92, 40, 36, 42, blanc },
		{ "Front", 74, 12, 130, 3, 36, 10, gris },
		{ "Museau", 64, 32, 128, 16, 60, 18, B },
		{ "Nez", 76, 8, 143, 2, 60, 6, nez },
		{ "NezReflet", 77, 3, 144, 1, 61, 2, B, NEON },
		{ "OreilleG", 54, 14, 100, 10, 18, 20, gris },
		{ "OreilleGInt", 58, 6, 109, 2, 24, 12, rose },
		{ "OreilleD", 92, 14, 100, 10, 18, 20, gris },
		{ "OreilleDInt", 96, 6, 109, 2, 24, 12, rose },
		{ "JoueG", 59, 8, 131, 2, 64, 4, PALETTE.joue },
		{ "JoueD", 93, 8, 131, 2, 64, 4, PALETTE.joue },
		{ "MoustacheG1", 48, 10, 136, 2, 66, 1, poil },
		{ "MoustacheG2", 48, 10, 136, 2, 70, 1, poil },
		{ "MoustacheD1", 102, 10, 136, 2, 66, 1, poil },
		{ "MoustacheD2", 102, 10, 136, 2, 70, 1, poil },
		{ "Collerette", 54, 52, 86, 24, 76, 12, B },
		{ "CollerettePointeG", 56, 6, 108, 3, 86, 6, B },
		{ "CollerettePointeD", 98, 6, 108, 3, 86, 6, B },
		{ "Collier", 57, 46, 88, 22, 84, 4, bleu },
		{ "Pendentif", 75, 10, 110, 3, 88, 10, lune, NEON },
		{ "PendentifCreux", 79, 6, 112, 2, 88, 7, bleu },
		{ "PatteAvG", 58, 10, 86, 10, 112, 12, blanc },
		{ "PiedAvG", 57, 12, 85, 12, 124, 4, B },
		{ "PatteAvD", 92, 10, 86, 10, 112, 12, blanc },
		{ "PiedAvD", 91, 12, 85, 12, 124, 4, B },
		{ "PatteArG", 58, 10, 40, 10, 112, 12, blanc },
		{ "PiedArG", 57, 12, 39, 12, 124, 4, B },
		{ "PatteArD", 92, 10, 40, 10, 112, 12, blanc },
		{ "PiedArD", 91, 12, 39, 12, 124, 4, B },
		{ "Queue", 74, 12, 10, 28, 76, 12, gris },
		{ "QueueBout", 74, 12, 0, 10, 74, 14, B },
		{ "QueueTouffe", 72, 16, 16, 12, 74, 16, gris },
		{ "Dos2", 70, 20, 50, 30, 84, 1, gris },
		{ "TouffeJoueG", 46, 8, 112, 16, 60, 12, blanc },
		{ "TouffeJoueD", 106, 8, 112, 16, 60, 12, blanc },
		{ "TacheYeuxG", 64, 12, 132, 1, 44, 3, gris },
		{ "TacheYeuxD", 84, 12, 132, 1, 44, 3, gris },
		{ "CollierPointG", 66, 3, 110, 1, 84, 3, B },
		{ "CollierPointD", 92, 3, 110, 1, 84, 3, B },
		{ "CoussinetG", 59, 8, 97, 1, 125, 3, rose },
		{ "CoussinetD", 93, 8, 97, 1, 125, 3, rose },
	}
	yeux(l, 66, 86, 131, 48)
	ANIMAUX.LoupBlanc = { pc = 67, rang = 6, rarete = "Rare", parties = l }
end

-- 7. Ours polaire (Épique) : jamais sans son chocolat chaud
do
	local blanc, ombre, museau, rose = rgb(246, 249, 252), rgb(221, 229, 238), rgb(234, 240, 246), rgb(255, 199, 214)
	local nez, rouge, choco, griffe = rgb(43, 43, 51), rgb(230, 69, 69), rgb(107, 62, 38), rgb(150, 150, 165)
	local l = {
		{ "Corps", 44, 72, 24, 76, 76, 46, blanc },
		{ "Ventre", 58, 44, 99, 2, 84, 36, museau },
		{ "Touffe", 74, 12, 100, 2, 80, 4, blanc },
		{ "Tete", 50, 60, 86, 46, 28, 48, blanc },
		{ "TouffeJoueG", 46, 6, 110, 14, 58, 10, blanc },
		{ "TouffeJoueD", 108, 6, 110, 14, 58, 10, blanc },
		{ "Museau", 64, 32, 130, 14, 56, 20, museau },
		{ "Nez", 74, 12, 143, 2, 56, 8, nez },
		{ "NezReflet", 76, 4, 144, 1, 57, 2, B, NEON },
		{ "Bouche", 76, 8, 144, 1, 68, 2, griffe },
		{ "OreilleG", 52, 14, 96, 10, 20, 14, blanc },
		{ "OreilleGInt", 56, 6, 105, 2, 24, 6, rose },
		{ "OreilleD", 94, 14, 96, 10, 20, 14, blanc },
		{ "OreilleDInt", 98, 6, 105, 2, 24, 6, rose },
		{ "JoueG", 57, 8, 131, 2, 58, 4, PALETTE.joue },
		{ "JoueD", 95, 8, 131, 2, 58, 4, PALETTE.joue },
		{ "BrasG", 46, 14, 100, 14, 84, 26, blanc },
		{ "BrasD", 100, 14, 100, 14, 84, 26, blanc },
		{ "Tasse", 66, 28, 104, 24, 88, 24, rouge },
		{ "Anse", 94, 6, 114, 6, 94, 12, rouge },
		{ "Chocolat", 68, 24, 106, 20, 87, 2, choco },
		{ "Guimauve", 72, 8, 110, 8, 82, 6, B },
		{ "Guimauve2", 82, 6, 114, 6, 84, 4, rgb(255, 214, 224) },
		{ "TasseCoeur", 76, 8, 127, 2, 96, 8, B },
		{ "PiedG", 50, 20, 70, 30, 116, 12, ombre },
		{ "CoussinetG", 54, 12, 99, 2, 120, 6, rose },
		{ "GriffeG1", 52, 3, 100, 1, 124, 3, griffe },
		{ "GriffeG2", 64, 3, 100, 1, 124, 3, griffe },
		{ "PiedD", 90, 20, 70, 30, 116, 12, ombre },
		{ "CoussinetD", 94, 12, 99, 2, 120, 6, rose },
		{ "GriffeD1", 92, 3, 100, 1, 124, 3, griffe },
		{ "GriffeD2", 104, 3, 100, 1, 124, 3, griffe },
		{ "Queue", 76, 8, 18, 8, 80, 8, blanc },
		{ "Echarpe", 50, 60, 88, 44, 74, 6, rgb(139, 63, 217) },
		{ "EcharpeRaie", 49, 62, 87, 46, 76, 2, rgb(255, 211, 77) },
		{ "EcharpePan", 52, 10, 126, 4, 78, 16, rgb(139, 63, 217) },
		{ "EcharpeFrange", 52, 10, 126, 4, 94, 2, rgb(255, 211, 77) },
		{ "TasseRaie", 65, 30, 103, 26, 104, 3, B },
		{ "Meche1", 72, 8, 108, 8, 24, 6, blanc },
		{ "Meche2", 80, 6, 112, 6, 22, 8, blanc },
		{ "Flocon", 96, 6, 120, 4, 26, 6, rgb(110, 231, 255), NEON },
	}
	yeux(l, 64, 88, 131, 42)
	ANIMAUX.OursPolaire = { pc = 62, rang = 7, rarete = "Epique", parties = l }
end

-- 8. Orque (Mythique) : couronne de glace, sur son glaçon
do
	local noir, noirF, glace = rgb(35, 40, 56), rgb(26, 30, 42), rgb(223, 243, 255)
	local cyan, cyanC, rose = rgb(110, 231, 255), rgb(191, 246, 255), rgb(255, 143, 171)
	local fissure, orange = rgb(180, 220, 240), rgb(255, 154, 60)
	local l = {
		{ "Corps", 46, 68, 24, 96, 70, 42, noir },
		{ "Selle", 60, 40, 56, 20, 69, 1, rgb(140, 150, 170) },
		{ "Tete", 50, 60, 118, 14, 62, 46, noir },
		{ "Nez", 60, 40, 130, 4, 80, 24, noir },
		{ "Brillance", 60, 10, 120, 8, 61, 1, rgb(70, 78, 100) },
		{ "Ventre", 45, 70, 50, 80, 98, 15, B },
		{ "TacheG", 45, 1, 104, 18, 74, 10, B },
		{ "TacheD", 114, 1, 104, 18, 74, 10, B },
		{ "TacheAvG", 50, 18, 131, 2, 66, 12, B },
		{ "TacheAvD", 92, 18, 131, 2, 66, 12, B },
		{ "JoueG", 52, 8, 132, 2, 84, 4, rose },
		{ "JoueD", 100, 8, 132, 2, 84, 4, rose },
		{ "Sourire", 70, 20, 132, 1, 88, 3, rose },
		{ "Dorsale", 74, 12, 60, 14, 40, 30, noir },
		{ "DorsalePointe", 76, 8, 62, 8, 34, 6, noir },
		{ "NageoireG", 32, 14, 84, 20, 92, 10, noirF },
		{ "NageoireD", 114, 14, 84, 20, 92, 10, noirF },
		{ "Queue", 70, 20, 4, 22, 82, 12, noir },
		{ "NageoireQueue", 50, 60, -4, 10, 84, 6, noir },
		{ "Glacon", 26, 108, 6, 148, 112, 16, glace },
		{ "GlaconDessus", 25, 110, 5, 150, 111, 4, B },
		{ "Fissure1", 40, 16, 154, 1, 118, 2, fissure },
		{ "Fissure2", 100, 14, 154, 1, 120, 2, fissure },
		{ "Neige1", 30, 14, 20, 14, 108, 4, B },
		{ "Neige2", 120, 10, 120, 12, 109, 3, B },
		{ "Poisson", 110, 12, 130, 8, 104, 7, orange },
		{ "PoissonQueue", 104, 6, 132, 4, 105, 5, orange },
		{ "Couronne", 62, 36, 108, 24, 56, 6, cyanC, NEON },
		{ "CouronnePointeG", 64, 6, 116, 8, 48, 8, cyan, NEON },
		{ "CouronnePointe", 77, 6, 116, 8, 44, 12, cyan, NEON },
		{ "CouronnePointeD", 90, 6, 116, 8, 48, 8, cyan, NEON },
		{ "CouronneGemme", 77, 6, 132, 1, 57, 4, rose, NEON },
		{ "CouronneGemmeG", 64, 4, 132, 1, 58, 3, cyan, NEON },
		{ "CouronneGemmeD", 92, 4, 132, 1, 58, 3, cyan, NEON },
		{ "TacheArG", 45, 1, 40, 24, 88, 8, B },
		{ "TacheArD", 114, 1, 40, 24, 88, 8, B },
		{ "Goutte1", 20, 4, 140, 4, 104, 6, rgb(150, 220, 255), NEON },
		{ "Goutte2", 136, 4, 30, 4, 102, 6, rgb(150, 220, 255), NEON },
		{ "Poisson2", 40, 10, 30, 8, 105, 6, rgb(255, 200, 80) },
		{ "Poisson2Queue", 50, 5, 32, 4, 106, 4, rgb(255, 200, 80) },
		{ "PoissonOeil", 112, 2, 138, 1, 106, 2, PALETTE.noir },
		{ "NageoireQueueBout", 48, 64, -6, 4, 85, 4, noirF },
	}
	yeux(l, 56, 96, 132, 68)
	ANIMAUX.Orque = { pc = 76, rang = 8, rarete = "Mythique", parties = l }
end

-- 9. Yéti (Secret) : fait de neige d'étoiles
do
	local indigo, indigoC, visage = rgb(58, 63, 138), rgb(74, 80, 168), rgb(191, 208, 255)
	local cyan, cyanC, violet = rgb(110, 231, 255), rgb(191, 246, 255), rgb(185, 140, 240)
	local l = {
		{ "Corps", 46, 68, 34, 70, 70, 50, indigo },
		{ "Ventre", 60, 40, 103, 2, 80, 36, indigoC },
		{ "Tete", 50, 60, 66, 56, 24, 50, indigo },
		{ "Toupet", 70, 20, 80, 24, 16, 10, indigo },
		{ "Toupet2", 76, 8, 98, 8, 10, 8, indigo },
		{ "Visage", 60, 40, 121, 2, 40, 30, visage },
		{ "CorneG", 50, 8, 84, 8, 14, 14, cyanC, NEON },
		{ "CorneGPointe", 50, 4, 86, 4, 8, 6, cyanC, NEON },
		{ "CorneD", 102, 8, 84, 8, 14, 14, cyanC, NEON },
		{ "CorneDPointe", 106, 4, 86, 4, 8, 6, cyanC, NEON },
		{ "JoueG", 63, 8, 122, 2, 60, 4, violet },
		{ "JoueD", 89, 8, 122, 2, 60, 4, violet },
		{ "Nez", 77, 6, 123, 1, 56, 4, violet },
		{ "Bouche", 74, 12, 122, 1, 62, 3, indigo },
		{ "CrocG", 75, 3, 122, 1, 64, 3, B },
		{ "CrocD", 82, 3, 122, 1, 64, 3, B },
		{ "EpauleG", 44, 8, 66, 16, 68, 6, cyan, NEON },
		{ "EpauleD", 108, 8, 66, 16, 68, 6, cyan, NEON },
		{ "BrasG", 34, 14, 60, 20, 74, 36, indigo },
		{ "MainG", 34, 14, 62, 16, 108, 8, indigoC },
		{ "BrasD", 112, 14, 60, 20, 74, 36, indigo },
		{ "MainD", 112, 14, 62, 16, 108, 8, indigoC },
		{ "PiedG", 50, 24, 64, 40, 118, 10, indigoC },
		{ "GriffeG1", 52, 4, 104, 1, 124, 3, cyanC, NEON },
		{ "GriffeG2", 62, 4, 104, 1, 124, 3, cyanC, NEON },
		{ "PiedD", 86, 24, 64, 40, 118, 10, indigoC },
		{ "GriffeD1", 88, 4, 104, 1, 124, 3, cyanC, NEON },
		{ "GriffeD2", 98, 4, 104, 1, 124, 3, cyanC, NEON },
		{ "Etoile1", 66, 2, 105, 1, 90, 2, B, NEON },
		{ "Etoile2", 92, 2, 105, 1, 104, 2, B, NEON },
		{ "Etoile3", 45, 1, 50, 2, 84, 2, B, NEON },
		{ "Etoile4", 45, 1, 80, 2, 100, 2, cyan, NEON },
		{ "Etoile5", 114, 1, 60, 2, 92, 2, B, NEON },
		{ "Etoile6", 114, 1, 90, 2, 80, 2, cyan, NEON },
		{ "Etoile7", 56, 2, 121, 2, 30, 2, B, NEON },
		{ "Etoile8", 102, 2, 121, 2, 36, 2, cyan, NEON },
		{ "PoignetG", 33, 16, 59, 22, 104, 4, cyan, NEON },
		{ "PoignetD", 111, 16, 59, 22, 104, 4, cyan, NEON },
		{ "CoeurVentre", 76, 8, 105, 1, 94, 6, violet, NEON },
		{ "MecheG", 60, 8, 100, 10, 20, 6, indigo },
		{ "MecheD", 92, 8, 100, 10, 20, 6, indigo },
		{ "EtoileTete", 78, 4, 92, 4, 2, 6, B, NEON },
		{ "GriffeG3", 70, 4, 104, 1, 124, 3, cyanC, NEON },
		{ "GriffeD3", 106, 4, 104, 1, 124, 3, cyanC, NEON },
		{ "OreilleG", 46, 6, 90, 12, 40, 10, indigoC },
		{ "OreilleD", 108, 6, 90, 12, 40, 10, indigoC },
	}
	yeux(l, 66, 86, 122, 46, 10, cyan)
	ANIMAUX.Yeti = { pc = 69, rang = 0, rarete = "Secret", parties = l }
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
	local m = Instance.new("Model")
	m.Name = id
	local corps
	for _, p in a.parties do
		local part = partie(m, a.pc, p)
		if p[1] == "Corps" then
			corps = part
		end
	end
	m.PrimaryPart = corps
	-- Pivot du modèle au sol, sous le centre du corps : PivotTo pose l'animal sur ses pattes
	corps.PivotOffset = corps.CFrame:Inverse() * CFrame.new(corps.Position.X, 0, corps.Position.Z)
	m:SetAttribute("Espece", id)
	m:SetAttribute("Zone", 3)
	m:SetAttribute("Rang", a.rang)
	m:SetAttribute("Rarete", a.rarete)
	m.Parent = dossier
	table.insert(bilan, id .. "=" .. #a.parties)
end
table.sort(bilan)
return table.concat(bilan, ", ")
