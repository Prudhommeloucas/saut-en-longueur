--!nocheck
-- T-401 : construit les 9 animaux de la zone 1 dans ReplicatedStorage.Assets.Animaux,
-- d'après la planche Claude Design « Animaux de la zone 1 » (T-203).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles.
--
-- Chaque Part est décrite par la planche : vue de face (fx, fw), vue de profil (pz, pw), hauteur (haut, h),
-- en pixels de la planche (sol à y = 128). Échelle : 20 px = 1 stud. L'animal regarde vers -Z.

local S = 1 / 20

local PALETTE = {
	noir = Color3.fromRGB(27, 27, 34),
	blanc = Color3.fromRGB(255, 255, 255),
	joue = Color3.fromRGB(255, 143, 171),
}

-- p = { nom, fx, fw, pz, pw, haut, h, couleur, matiere? }
local function partie(modele: Model, pc: number, p)
	local part = Instance.new("Part")
	part.Name = p[1]
	part.Size = Vector3.new(p[3] * S, p[7] * S, p[5] * S)
	part.CFrame = CFrame.new((p[2] + p[3] / 2 - 80) * S, (128 - (p[6] + p[7] / 2)) * S, -((p[4] + p[5] / 2) - pc) * S)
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

local ANIMAUX = {}

-- 1. Poussin (Commun) : à peine sorti de sa coquille
do
	local j, o, c = rgb(255, 216, 74), rgb(242, 185, 46), rgb(255, 248, 231)
	local b, bf, ventre = rgb(255, 154, 60), rgb(230, 120, 40), rgb(255, 236, 150)
	local l = {
		{ "Corps", 54, 52, 48, 52, 84, 40, j },
		{ "Ventre", 62, 36, 100, 1, 92, 26, ventre },
		{ "Tete", 56, 48, 70, 44, 48, 40, j },
		{ "Coquille", 58, 44, 72, 40, 38, 12, c },
		{ "CoquilleTache1", 64, 5, 112, 1, 41, 3, rgb(235, 220, 195) },
		{ "CoquilleTache2", 90, 4, 112, 1, 43, 3, rgb(235, 220, 195) },
		{ "Huppe", 79, 3, 92, 3, 31, 8, j },
		{ "Huppe2", 82, 3, 90, 3, 34, 5, o },
		{ "DentG", 58, 8, 106, 6, 50, 6, c },
		{ "DentM", 76, 8, 106, 6, 50, 6, c },
		{ "DentD", 94, 8, 106, 6, 50, 6, c },
		{ "SourcilG", 65, 10, 113, 2, 56, 2, o },
		{ "SourcilD", 85, 10, 113, 2, 56, 2, o },
		{ "AileG", 46, 10, 54, 22, 90, 18, o },
		{ "AileGPointe", 44, 4, 56, 14, 100, 10, o },
		{ "AileD", 104, 10, 54, 22, 90, 18, o },
		{ "AileDPointe", 112, 4, 56, 14, 100, 10, o },
		{ "JoueG", 59, 8, 113, 2, 74, 4, PALETTE.joue },
		{ "JoueD", 93, 8, 113, 2, 74, 4, PALETTE.joue },
		{ "Bec", 75, 10, 112, 12, 71, 5, b },
		{ "BecBas", 76, 8, 112, 9, 76, 4, bf },
		{ "QueuePlumes", 74, 12, 44, 4, 92, 8, o },
		{ "PiedG", 62, 12, 66, 16, 124, 4, b },
		{ "OrteilG1", 61, 3, 82, 4, 125, 3, b },
		{ "OrteilG2", 66, 3, 82, 4, 125, 3, b },
		{ "OrteilG3", 71, 3, 82, 4, 125, 3, b },
		{ "PiedD", 86, 12, 66, 16, 124, 4, b },
		{ "OrteilD1", 85, 3, 82, 4, 125, 3, b },
		{ "OrteilD2", 90, 3, 82, 4, 125, 3, b },
		{ "OrteilD3", 95, 3, 82, 4, 125, 3, b },
	}
	yeux(l, 66, 86, 112, 60)
	ANIMAUX.Poussin = { pc = 74, rang = 1, rarete = "Commun", parties = l }
end

-- 2. Lapin (Commun) : ne lâche jamais sa carotte
do
	local w, r, f = rgb(247, 243, 238), rgb(255, 182, 200), rgb(230, 222, 211)
	local poil, orange, vert = rgb(190, 180, 170), rgb(225, 110, 30), rgb(93, 187, 63)
	local l = {
		{ "Corps", 58, 44, 46, 48, 92, 30, w },
		{ "Ventre", 64, 32, 94, 1, 100, 18, PALETTE.blanc },
		{ "Tete", 54, 52, 80, 46, 54, 42, w },
		{ "OreilleG", 62, 12, 88, 12, 16, 42, w },
		{ "OreilleGInt", 66, 4, 99, 2, 22, 30, r },
		{ "OreilleD", 86, 12, 88, 12, 36, 22, w },
		{ "OreilleDPli", 92, 16, 88, 12, 28, 12, w },
		{ "OreilleDInt", 90, 4, 99, 2, 42, 12, r },
		{ "SourcilG", 65, 10, 125, 2, 62, 2, f },
		{ "SourcilD", 85, 10, 125, 2, 62, 2, f },
		{ "JoueG", 59, 8, 125, 2, 80, 4, PALETTE.joue },
		{ "JoueD", 93, 8, 125, 2, 80, 4, PALETTE.joue },
		{ "Nez", 77, 6, 126, 2, 80, 4, rgb(255, 143, 171) },
		{ "DentG", 77, 3, 126, 1, 86, 4, PALETTE.blanc },
		{ "DentD", 81, 3, 126, 1, 86, 4, PALETTE.blanc },
		{ "MoustacheG1", 46, 10, 118, 2, 82, 1, poil },
		{ "MoustacheG2", 46, 10, 118, 2, 86, 1, poil },
		{ "MoustacheD1", 104, 10, 118, 2, 82, 1, poil },
		{ "MoustacheD2", 104, 10, 118, 2, 86, 1, poil },
		{ "Carotte", 102, 8, 112, 18, 98, 8, rgb(255, 138, 43) },
		{ "CarotteRaie1", 101, 10, 119, 1, 97, 10, orange },
		{ "CarotteRaie2", 101, 10, 125, 1, 97, 10, orange },
		{ "Fanes", 102, 8, 106, 6, 96, 10, vert },
		{ "Fanes2", 104, 4, 104, 4, 89, 8, vert },
		{ "Fanes3", 100, 4, 106, 4, 91, 6, rgb(130, 210, 90) },
		{ "PatteAvG", 60, 8, 94, 8, 112, 10, w },
		{ "PatteAvD", 97, 8, 116, 8, 100, 8, w },
		{ "PiedG", 58, 16, 54, 24, 120, 8, f },
		{ "CoussinetG", 62, 8, 78, 1, 123, 4, r },
		{ "PiedD", 86, 16, 54, 24, 120, 8, f },
		{ "CoussinetD", 90, 8, 78, 1, 123, 4, r },
		{ "Queue", 74, 12, 34, 14, 90, 14, PALETTE.blanc },
	}
	yeux(l, 66, 86, 124, 66)
	ANIMAUX.Lapin = { pc = 70, rang = 2, rarete = "Commun", parties = l }
end

-- 3. Mouton (Peu commun) : un nuage avec une fleur
do
	local laine, face, oreille, patte = rgb(255, 253, 246), rgb(246, 227, 204), rgb(232, 201, 166), rgb(85, 85, 106)
	local ombre, sabot = rgb(240, 236, 226), rgb(55, 55, 70)
	local l = {
		{ "Corps", 42, 76, 32, 76, 72, 44, laine },
		{ "BosseG", 46, 20, 48, 40, 62, 12, laine },
		{ "BosseD", 94, 20, 48, 40, 62, 12, laine },
		{ "BosseHaut", 66, 28, 56, 30, 64, 8, laine },
		{ "BosseArriere", 50, 60, 27, 5, 78, 32, ombre },
		{ "BoucleG", 40, 3, 48, 14, 84, 14, ombre },
		{ "BoucleG2", 40, 3, 78, 12, 98, 10, ombre },
		{ "BoucleD", 117, 3, 58, 14, 82, 14, ombre },
		{ "BoucleD2", 117, 3, 86, 12, 98, 12, ombre },
		{ "Visage", 62, 36, 94, 32, 60, 34, face },
		{ "Toupet", 60, 40, 92, 30, 50, 14, laine },
		{ "ToupetBoucle", 70, 14, 120, 4, 58, 6, laine },
		{ "OreilleG", 52, 12, 90, 12, 70, 8, oreille },
		{ "OreilleD", 96, 12, 90, 12, 70, 8, oreille },
		{ "Fleur", 90, 10, 100, 10, 44, 10, rgb(255, 143, 177) },
		{ "FleurCoeur", 93, 4, 110, 1, 47, 4, rgb(255, 220, 90) },
		{ "FleurFeuille", 85, 6, 102, 5, 52, 3, rgb(93, 187, 63) },
		{ "SourcilG", 67, 10, 125, 2, 64, 2, oreille },
		{ "SourcilD", 83, 10, 125, 2, 64, 2, oreille },
		{ "JoueG", 64, 8, 125, 2, 82, 4, PALETTE.joue },
		{ "JoueD", 88, 8, 125, 2, 82, 4, PALETTE.joue },
		{ "Nez", 77, 6, 126, 2, 84, 4, rgb(201, 142, 122) },
		{ "Bouche", 75, 10, 126, 1, 90, 2, rgb(170, 110, 95) },
		{ "PatteAvG", 54, 8, 90, 8, 114, 10, patte },
		{ "SabotAvG", 53, 10, 89, 10, 124, 4, sabot },
		{ "PatteAvD", 98, 8, 90, 8, 114, 10, patte },
		{ "SabotAvD", 97, 10, 89, 10, 124, 4, sabot },
		{ "PatteArG", 54, 8, 44, 8, 114, 10, patte },
		{ "SabotArG", 53, 10, 43, 10, 124, 4, sabot },
		{ "PatteArD", 98, 8, 44, 8, 114, 10, patte },
		{ "SabotArD", 97, 10, 43, 10, 124, 4, sabot },
		{ "Queue", 76, 8, 26, 10, 80, 16, laine },
	}
	yeux(l, 68, 84, 124, 68)
	ANIMAUX.Mouton = { pc = 70, rang = 3, rarete = "PeuCommun", parties = l }
end

-- 4. Cochon (Peu commun) : bandana et sourire de pirate
do
	local rose, fonce, rouge = rgb(255, 179, 198), rgb(242, 138, 165), rgb(230, 69, 69)
	local clair, sabot, bouche = rgb(255, 214, 224), rgb(150, 80, 105), rgb(150, 60, 90)
	local l = {
		{ "Corps", 50, 60, 32, 66, 82, 38, rose },
		{ "Ventre", 54, 52, 40, 50, 116, 5, clair },
		{ "TacheG", 49, 2, 44, 16, 88, 12, fonce },
		{ "TacheG2", 49, 2, 68, 8, 104, 8, fonce },
		{ "TacheD", 109, 2, 56, 14, 94, 10, fonce },
		{ "Tete", 54, 52, 88, 44, 54, 42, rose },
		{ "Meche1", 74, 6, 112, 8, 48, 6, rose },
		{ "Meche2", 80, 6, 106, 8, 45, 9, rose },
		{ "OreilleG", 54, 12, 94, 12, 48, 12, fonce },
		{ "OreilleGInt", 57, 6, 106, 1, 51, 6, clair },
		{ "OreilleGPli", 54, 12, 102, 8, 58, 4, fonce },
		{ "OreilleD", 94, 12, 94, 12, 48, 12, fonce },
		{ "OreilleDInt", 97, 6, 106, 1, 51, 6, clair },
		{ "OreilleDPli", 94, 12, 102, 8, 58, 4, fonce },
		{ "SourcilG", 65, 10, 131, 2, 60, 2, fonce },
		{ "SourcilD", 85, 10, 131, 2, 60, 2, fonce },
		{ "JoueG", 59, 8, 131, 2, 78, 4, PALETTE.joue },
		{ "JoueD", 93, 8, 131, 2, 78, 4, PALETTE.joue },
		{ "Groin", 69, 22, 132, 10, 78, 14, fonce },
		{ "GroinBord", 71, 18, 142, 1, 80, 10, clair },
		{ "NarineG", 73, 4, 142, 2, 83, 4, rgb(184, 85, 113) },
		{ "NarineD", 83, 4, 142, 2, 83, 4, rgb(184, 85, 113) },
		{ "Sourire", 74, 12, 132, 8, 92, 2, bouche },
		{ "SourireG", 72, 2, 132, 8, 90, 2, bouche },
		{ "SourireD", 86, 2, 132, 8, 90, 2, bouche },
		{ "Bandana", 53, 54, 87, 46, 96, 6, rouge },
		{ "Pois1", 58, 4, 133, 1, 97, 3, PALETTE.blanc },
		{ "Pois2", 98, 4, 133, 1, 97, 3, PALETTE.blanc },
		{ "PoisG", 52, 1, 106, 4, 97, 3, PALETTE.blanc },
		{ "PoisD", 107, 1, 106, 4, 97, 3, PALETTE.blanc },
		{ "Noeud", 77, 6, 133, 4, 100, 5, rouge },
		{ "NoeudG", 70, 7, 132, 4, 99, 7, rouge },
		{ "NoeudD", 83, 7, 132, 4, 99, 7, rouge },
		{ "PatteAvG", 54, 10, 84, 10, 118, 7, rose },
		{ "SabotAvG", 53, 12, 83, 12, 125, 3, sabot },
		{ "PatteAvD", 96, 10, 84, 10, 118, 7, rose },
		{ "SabotAvD", 95, 12, 83, 12, 125, 3, sabot },
		{ "PatteArG", 54, 10, 40, 10, 118, 7, rose },
		{ "SabotArG", 53, 12, 39, 12, 125, 3, sabot },
		{ "PatteArD", 96, 10, 40, 10, 118, 7, rose },
		{ "SabotArD", 95, 12, 39, 12, 125, 3, sabot },
		{ "Queue", 76, 6, 26, 6, 78, 6, fonce },
		{ "Queue2", 80, 5, 22, 4, 73, 6, fonce },
		{ "Queue3", 75, 6, 20, 4, 70, 4, fonce },
	}
	yeux(l, 66, 86, 130, 64)
	ANIMAUX.Cochon = { pc = 72, rang = 4, rarete = "PeuCommun", parties = l }
end

-- 5. Vache (Rare) : on l'entend arriver de loin
do
	local blanc, noir = rgb(255, 255, 255), rgb(43, 43, 51)
	local corne, rose, sabot = rgb(255, 241, 201), rgb(255, 193, 208), rgb(90, 80, 80)
	local l = {
		{ "Corps", 46, 68, 26, 82, 76, 42, blanc },
		{ "TacheG", 44, 4, 38, 22, 82, 16, noir },
		{ "TacheG2", 44, 4, 80, 14, 100, 10, noir },
		{ "TacheD", 112, 4, 78, 16, 96, 12, noir },
		{ "TacheD2", 112, 4, 40, 18, 84, 14, noir },
		{ "TacheDos", 66, 26, 48, 30, 74, 3, noir },
		{ "Pis", 68, 16, 42, 14, 118, 5, rose },
		{ "Tete", 54, 52, 100, 42, 44, 42, blanc },
		{ "TacheTete", 56, 14, 142, 1, 44, 8, noir },
		{ "Toupet", 72, 10, 118, 12, 39, 6, rgb(240, 225, 205) },
		{ "CorneG", 52, 8, 106, 6, 36, 12, corne },
		{ "CorneGPointe", 49, 5, 106, 6, 31, 6, corne },
		{ "CorneD", 100, 8, 106, 6, 36, 12, corne },
		{ "CorneDPointe", 106, 5, 106, 6, 31, 6, corne },
		{ "OreilleG", 42, 14, 104, 10, 54, 8, noir },
		{ "OreilleGInt", 44, 8, 114, 1, 56, 4, rose },
		{ "OreilleD", 104, 14, 104, 10, 54, 8, noir },
		{ "OreilleDInt", 108, 8, 114, 1, 56, 4, rose },
		{ "Museau", 62, 36, 140, 12, 70, 16, rose },
		{ "NarineG", 68, 5, 152, 1, 74, 4, rgb(200, 110, 135) },
		{ "NarineD", 85, 5, 152, 1, 74, 4, rgb(200, 110, 135) },
		{ "Bouche", 72, 14, 152, 1, 81, 2, rgb(200, 110, 135) },
		{ "Collier", 56, 48, 100, 40, 88, 5, rgb(47, 111, 228) },
		{ "Cloche", 73, 14, 138, 8, 92, 14, rgb(255, 210, 63), Enum.Material.Metal },
		{ "ClocheBattant", 78, 4, 142, 4, 106, 3, rgb(200, 150, 40), Enum.Material.Metal },
		{ "PatteAvG", 54, 10, 92, 10, 116, 8, blanc },
		{ "SabotAvG", 53, 12, 91, 12, 124, 4, sabot },
		{ "PatteAvD", 96, 10, 92, 10, 116, 8, blanc },
		{ "SabotAvD", 95, 12, 91, 12, 124, 4, sabot },
		{ "PatteArG", 54, 10, 34, 10, 116, 8, blanc },
		{ "SabotArG", 53, 12, 33, 12, 124, 4, sabot },
		{ "PatteArD", 96, 10, 34, 10, 116, 8, blanc },
		{ "SabotArD", 95, 12, 33, 12, 124, 4, sabot },
		{ "Queue", 78, 4, 22, 4, 80, 22, blanc },
		{ "QueueTouffe", 77, 6, 21, 6, 100, 7, noir },
	}
	yeux(l, 68, 86, 140, 56)
	ANIMAUX.Vache = { pc = 74, rang = 5, rarete = "Rare", parties = l }
end

-- 6. Âne (Rare) : chapeau de paille, jamais pressé
do
	local gris, clair, paille = rgb(163, 163, 176), rgb(230, 230, 236), rgb(244, 212, 124)
	local fonce, rose, sabot = rgb(85, 85, 106), rgb(240, 200, 210), rgb(70, 65, 75)
	local l = {
		{ "Corps", 50, 60, 26, 74, 78, 38, gris },
		{ "Ventre", 56, 48, 36, 54, 113, 4, clair },
		{ "Cou", 64, 32, 90, 18, 56, 28, gris },
		{ "Criniere", 76, 8, 88, 6, 44, 38, fonce },
		{ "Tete", 58, 44, 98, 40, 40, 44, gris },
		{ "Museau", 64, 32, 134, 14, 66, 18, clair },
		{ "NarineG", 69, 4, 148, 1, 70, 4, fonce },
		{ "NarineD", 83, 4, 148, 1, 70, 4, fonce },
		{ "Bouche", 72, 12, 148, 1, 78, 2, fonce },
		{ "OreilleG", 56, 10, 110, 10, 12, 24, gris },
		{ "OreilleGInt", 58, 6, 120, 1, 16, 18, rose },
		{ "OreilleGBout", 56, 10, 110, 10, 10, 4, fonce },
		{ "OreilleD", 94, 10, 110, 10, 12, 24, gris },
		{ "OreilleDInt", 96, 6, 120, 1, 16, 18, rose },
		{ "OreilleDBout", 94, 10, 110, 10, 10, 4, fonce },
		{ "SourcilG", 67, 10, 137, 2, 46, 2, rgb(130, 130, 145) },
		{ "SourcilD", 83, 10, 137, 2, 46, 2, rgb(130, 130, 145) },
		{ "ChapeauBord", 48, 64, 92, 52, 34, 6, paille },
		{ "ChapeauHaut", 62, 36, 100, 30, 22, 12, paille },
		{ "ChapeauPaille", 47, 4, 118, 4, 38, 4, paille },
		{ "ChapeauPaille2", 109, 4, 104, 4, 38, 5, paille },
		{ "Ruban", 61, 38, 99, 32, 30, 4, rgb(230, 69, 69) },
		{ "Fleur", 90, 7, 128, 4, 24, 7, rgb(255, 143, 177) },
		{ "FleurCoeur", 92, 3, 132, 1, 26, 3, rgb(255, 220, 90) },
		{ "PatteAvG", 56, 10, 86, 10, 108, 16, gris },
		{ "SabotAvG", 55, 12, 85, 12, 124, 4, sabot },
		{ "PatteAvD", 94, 10, 86, 10, 108, 16, gris },
		{ "SabotAvD", 93, 12, 85, 12, 124, 4, sabot },
		{ "PatteArG", 56, 10, 34, 10, 108, 16, gris },
		{ "SabotArG", 55, 12, 33, 12, 124, 4, sabot },
		{ "PatteArD", 94, 10, 34, 10, 108, 16, gris },
		{ "SabotArD", 93, 12, 33, 12, 124, 4, sabot },
		{ "Queue", 78, 4, 22, 4, 80, 22, fonce },
		{ "QueueTouffe", 77, 6, 21, 6, 100, 7, fonce },
	}
	yeux(l, 68, 84, 136, 50)
	ANIMAUX.Ane = { pc = 70, rang = 6, rarete = "Rare", parties = l }
end

-- 7. Cheval (Épique) : crinière d'or tressée
do
	local brun, museau, or_, violet = rgb(176, 106, 48), rgb(138, 81, 36), rgb(255, 211, 77), rgb(139, 63, 217)
	local tresse, sabot, fonce = rgb(225, 170, 40), rgb(70, 45, 30), rgb(90, 50, 20)
	local METAL = Enum.Material.Metal
	local l = {
		{ "Corps", 52, 56, 24, 80, 76, 36, brun },
		{ "Tapis", 50, 60, 52, 30, 72, 18, violet },
		{ "TapisBord", 49, 62, 51, 32, 88, 3, or_ },
		{ "TapisEtoileG", 49, 1, 62, 10, 77, 8, or_ },
		{ "TapisEtoileD", 110, 1, 62, 10, 77, 8, or_ },
		{ "Cou", 62, 36, 92, 24, 44, 36, brun },
		{ "Tete", 60, 40, 100, 44, 24, 30, brun },
		{ "Museau", 64, 32, 134, 20, 46, 18, museau },
		{ "NarineG", 68, 4, 154, 1, 52, 4, fonce },
		{ "NarineD", 84, 4, 154, 1, 52, 4, fonce },
		{ "Bouche", 72, 12, 154, 1, 60, 2, fonce },
		{ "Liste", 76, 8, 143, 2, 30, 14, PALETTE.blanc },
		{ "Toupet", 73, 14, 144, 2, 21, 8, or_, METAL },
		{ "OreilleG", 62, 8, 112, 8, 14, 12, brun },
		{ "OreilleGInt", 64, 4, 120, 1, 16, 8, museau },
		{ "OreilleD", 90, 8, 112, 8, 14, 12, brun },
		{ "OreilleDInt", 92, 4, 120, 1, 16, 8, museau },
		{ "Criniere", 76, 10, 88, 10, 22, 50, or_, METAL },
		{ "Tresse1", 75, 12, 85, 4, 30, 7, tresse, METAL },
		{ "Tresse2", 75, 12, 85, 4, 44, 7, tresse, METAL },
		{ "Tresse3", 75, 12, 85, 4, 58, 7, tresse, METAL },
		{ "PatteAvG", 56, 10, 90, 10, 108, 10, brun },
		{ "ChaussetteG", 56, 10, 90, 10, 118, 6, PALETTE.blanc },
		{ "SabotAvG", 55, 12, 89, 12, 124, 4, sabot },
		{ "PatteAvD", 94, 10, 90, 10, 108, 10, brun },
		{ "ChaussetteD", 94, 10, 90, 10, 118, 6, PALETTE.blanc },
		{ "SabotAvD", 93, 12, 89, 12, 124, 4, sabot },
		{ "PatteArG", 56, 10, 30, 10, 108, 16, brun },
		{ "SabotArG", 55, 12, 29, 12, 124, 4, sabot },
		{ "PatteArD", 94, 10, 30, 10, 108, 16, brun },
		{ "SabotArD", 93, 12, 29, 12, 124, 4, sabot },
		{ "Queue", 76, 10, 14, 10, 72, 40, or_, METAL },
		{ "QueueTresse1", 75, 12, 12, 4, 80, 6, tresse, METAL },
		{ "QueueTresse2", 75, 12, 12, 4, 94, 6, tresse, METAL },
		{ "QueueRuban", 75, 12, 13, 12, 104, 3, violet },
	}
	yeux(l, 66, 86, 141, 34)
	ANIMAUX.Cheval = { pc = 70, rang = 7, rarete = "Epique", parties = l }
end

-- 8. Cerf (Légendaire) : bois d'or en fleurs
do
	local fauve, or_, rose = rgb(201, 139, 82), rgb(255, 211, 77), rgb(255, 143, 177)
	local creme, sombre, sabot = rgb(245, 222, 185), rgb(150, 95, 50), rgb(74, 46, 22)
	local l = {
		{ "Corps", 54, 52, 28, 74, 76, 32, fauve },
		{ "Ventre", 58, 44, 36, 60, 104, 5, creme },
		{ "PointG1", 53, 1, 46, 4, 82, 4, creme },
		{ "PointG2", 53, 1, 62, 4, 88, 4, creme },
		{ "PointG3", 53, 1, 78, 4, 82, 4, creme },
		{ "PointD1", 106, 1, 50, 4, 84, 4, creme },
		{ "PointD2", 106, 1, 68, 4, 90, 4, creme },
		{ "PointD3", 106, 1, 84, 4, 82, 4, creme },
		{ "Cou", 68, 24, 92, 18, 52, 28, fauve },
		{ "Poitrail", 70, 20, 110, 1, 66, 12, creme },
		{ "Tete", 58, 44, 100, 40, 34, 32, fauve },
		{ "Museau", 68, 24, 136, 6, 58, 8, creme },
		{ "Nez", 75, 10, 138, 8, 58, 8, sabot },
		{ "OreilleG", 44, 14, 96, 10, 40, 8, fauve },
		{ "OreilleGInt", 46, 8, 106, 1, 42, 4, rgb(255, 205, 215) },
		{ "OreilleD", 102, 14, 96, 10, 40, 8, fauve },
		{ "OreilleDInt", 106, 8, 106, 1, 42, 4, rgb(255, 205, 215) },
		{ "SourcilG", 65, 10, 140, 1, 42, 2, sombre },
		{ "SourcilD", 85, 10, 140, 1, 42, 2, sombre },
		{ "BoisG", 58, 6, 108, 6, 6, 30, or_, NEON },
		{ "BoisGBranche", 46, 12, 108, 6, 12, 6, or_, NEON },
		{ "BoisGBranche2", 64, 8, 108, 6, 20, 5, or_, NEON },
		{ "BoisGPointe", 46, 4, 108, 6, 4, 8, or_, NEON },
		{ "BoisD", 96, 6, 108, 6, 6, 30, or_, NEON },
		{ "BoisDBranche", 102, 12, 108, 6, 12, 6, or_, NEON },
		{ "BoisDBranche2", 88, 8, 108, 6, 20, 5, or_, NEON },
		{ "BoisDPointe", 110, 4, 108, 6, 4, 8, or_, NEON },
		{ "FleurG", 44, 6, 108, 6, 6, 6, rose },
		{ "FleurG2", 64, 5, 108, 6, 15, 5, rgb(255, 240, 140) },
		{ "FleurD", 110, 6, 108, 6, 6, 6, rose },
		{ "FleurD2", 91, 5, 108, 6, 15, 5, rgb(255, 240, 140) },
		{ "PatteAvG", 58, 8, 90, 8, 104, 20, fauve },
		{ "SabotAvG", 57, 10, 89, 10, 124, 4, sabot },
		{ "PatteAvD", 94, 8, 90, 8, 104, 20, fauve },
		{ "SabotAvD", 93, 10, 89, 10, 124, 4, sabot },
		{ "PatteArG", 58, 8, 36, 8, 104, 20, fauve },
		{ "SabotArG", 57, 10, 35, 10, 124, 4, sabot },
		{ "PatteArD", 94, 8, 36, 8, 104, 20, fauve },
		{ "SabotArD", 93, 10, 35, 10, 124, 4, sabot },
		{ "Queue", 77, 6, 24, 4, 76, 8, creme },
	}
	yeux(l, 66, 86, 138, 46, 12)
	ANIMAUX.Cerf = { pc = 66, rang = 8, rarete = "Legendaire", parties = l }
end

-- 9. Lapin cornu (Secret) : fait de ciel étoilé
do
	local nuit, pied, bleu, cyan = rgb(28, 29, 58), rgb(46, 47, 90), rgb(110, 123, 255), rgb(110, 231, 255)
	local l = {
		{ "Corps", 58, 44, 46, 48, 92, 30, nuit },
		{ "Tete", 54, 52, 80, 46, 54, 42, nuit },
		{ "OreilleG", 62, 12, 88, 12, 16, 42, nuit },
		{ "OreilleGInt", 66, 4, 99, 2, 22, 30, bleu, NEON },
		{ "OreilleD", 86, 12, 88, 12, 16, 42, nuit },
		{ "OreilleDInt", 90, 4, 99, 2, 22, 30, bleu, NEON },
		{ "BoisG", 56, 4, 108, 4, 34, 22, cyan, NEON },
		{ "BoisGBranche", 46, 12, 108, 4, 34, 4, cyan, NEON },
		{ "BoisD", 100, 4, 108, 4, 34, 22, cyan, NEON },
		{ "BoisDBranche", 102, 12, 108, 4, 34, 4, cyan, NEON },
		{ "JoueG", 59, 8, 125, 2, 80, 4, rgb(185, 140, 240) },
		{ "JoueD", 93, 8, 125, 2, 80, 4, rgb(185, 140, 240) },
		{ "Lune", 77, 6, 126, 1, 56, 6, rgb(255, 230, 120), NEON },
		{ "LuneCreux", 79, 4, 127, 1, 55, 5, nuit },
		{ "Nez", 77, 6, 126, 2, 80, 4, bleu },
		{ "MoustacheG1", 46, 10, 118, 2, 82, 1, cyan, NEON },
		{ "MoustacheG2", 46, 10, 118, 2, 86, 1, cyan, NEON },
		{ "MoustacheD1", 104, 10, 118, 2, 82, 1, cyan, NEON },
		{ "MoustacheD2", 104, 10, 118, 2, 86, 1, cyan, NEON },
		{ "Nebuleuse", 57, 1, 56, 26, 96, 18, rgb(60, 45, 120) },
		{ "NebuleuseD", 102, 1, 52, 22, 98, 14, rgb(60, 45, 120) },
		{ "Etoile1", 60, 2, 125, 2, 58, 2, PALETTE.blanc, NEON },
		{ "Etoile2", 90, 2, 93, 2, 108, 2, PALETTE.blanc, NEON },
		{ "Etoile3", 56, 1, 62, 2, 100, 2, PALETTE.blanc, NEON },
		{ "Etoile4", 56, 1, 76, 2, 108, 2, cyan, NEON },
		{ "Etoile5", 103, 1, 58, 2, 104, 2, PALETTE.blanc, NEON },
		{ "Etoile6", 53, 1, 100, 2, 64, 2, cyan, NEON },
		{ "Etoile7", 106, 1, 110, 2, 72, 2, PALETTE.blanc, NEON },
		{ "Etoile8", 70, 2, 60, 2, 91, 1, PALETTE.blanc, NEON },
		{ "PiedG", 58, 16, 54, 24, 120, 8, pied },
		{ "CoussinetG", 62, 8, 78, 1, 123, 4, bleu, NEON },
		{ "PiedD", 86, 16, 54, 24, 120, 8, pied },
		{ "CoussinetD", 90, 8, 78, 1, 123, 4, bleu, NEON },
		{ "Queue", 74, 12, 34, 14, 90, 14, cyan, NEON },
	}
	yeux(l, 66, 86, 124, 66, 10, rgb(110, 231, 255))
	ANIMAUX.LapinCornu = { pc = 70, rang = 0, rarete = "Secret", parties = l }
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
			part.CanCollide = false
		end
	end
	m.PrimaryPart = corps
	-- Pivot du modèle au sol, sous le centre du corps : PivotTo pose l'animal sur ses pattes
	corps.PivotOffset = corps.CFrame:Inverse() * CFrame.new(corps.Position.X, 0, corps.Position.Z)
	m:SetAttribute("Espece", id)
	m:SetAttribute("Zone", 1)
	m:SetAttribute("Rang", a.rang)
	m:SetAttribute("Rarete", a.rarete)
	m.Parent = dossier
	table.insert(bilan, id .. "=" .. #a.parties)
end
table.sort(bilan)
return table.concat(bilan, ", ")
