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
	local b = rgb(255, 154, 60)
	local l = {
		{ "Corps", 54, 52, 48, 52, 84, 40, j },
		{ "Tete", 56, 48, 70, 44, 48, 40, j },
		{ "Coquille", 58, 44, 72, 40, 38, 12, c },
		{ "DentG", 58, 8, 106, 6, 50, 6, c },
		{ "DentM", 76, 8, 106, 6, 50, 6, c },
		{ "DentD", 94, 8, 106, 6, 50, 6, c },
		{ "AileG", 46, 10, 54, 22, 90, 18, o },
		{ "AileD", 104, 10, 54, 22, 90, 18, o },
		{ "JoueG", 59, 8, 113, 2, 74, 4, PALETTE.joue },
		{ "JoueD", 93, 8, 113, 2, 74, 4, PALETTE.joue },
		{ "Bec", 75, 10, 112, 12, 72, 8, b },
		{ "PiedG", 62, 12, 66, 16, 124, 4, b },
		{ "PiedD", 86, 12, 66, 16, 124, 4, b },
	}
	yeux(l, 66, 86, 112, 60)
	ANIMAUX.Poussin = { pc = 74, rang = 1, rarete = "Commun", parties = l }
end

-- 2. Lapin (Commun) : ne lâche jamais sa carotte
do
	local w, r, f = rgb(247, 243, 238), rgb(255, 182, 200), rgb(230, 222, 211)
	local l = {
		{ "Corps", 58, 44, 46, 48, 92, 30, w },
		{ "Tete", 54, 52, 80, 46, 54, 42, w },
		{ "OreilleG", 62, 12, 88, 12, 16, 42, w },
		{ "OreilleGInt", 66, 4, 99, 2, 22, 30, r },
		{ "OreilleD", 86, 12, 88, 12, 36, 22, w },
		{ "OreilleDPli", 92, 16, 88, 12, 28, 12, w },
		{ "OreilleDInt", 90, 4, 99, 2, 42, 12, r },
		{ "JoueG", 59, 8, 125, 2, 80, 4, PALETTE.joue },
		{ "JoueD", 93, 8, 125, 2, 80, 4, PALETTE.joue },
		{ "Nez", 77, 6, 126, 2, 80, 4, rgb(255, 143, 171) },
		{ "Carotte", 102, 8, 112, 18, 98, 8, rgb(255, 138, 43) },
		{ "Fanes", 102, 8, 106, 6, 96, 10, rgb(93, 187, 63) },
		{ "PiedG", 58, 16, 54, 24, 120, 8, f },
		{ "PiedD", 86, 16, 54, 24, 120, 8, f },
		{ "Queue", 74, 12, 34, 14, 90, 14, PALETTE.blanc },
	}
	yeux(l, 66, 86, 124, 66)
	ANIMAUX.Lapin = { pc = 70, rang = 2, rarete = "Commun", parties = l }
end

-- 3. Mouton (Peu commun) : un nuage avec une fleur
do
	local laine, face, oreille, patte = rgb(255, 253, 246), rgb(246, 227, 204), rgb(232, 201, 166), rgb(85, 85, 106)
	local l = {
		{ "Corps", 42, 76, 32, 76, 72, 44, laine },
		{ "BosseG", 46, 20, 48, 40, 62, 12, laine },
		{ "BosseD", 94, 20, 48, 40, 62, 12, laine },
		{ "Visage", 62, 36, 94, 32, 60, 34, face },
		{ "Toupet", 60, 40, 92, 30, 50, 14, laine },
		{ "OreilleG", 52, 12, 90, 12, 70, 8, oreille },
		{ "OreilleD", 96, 12, 90, 12, 70, 8, oreille },
		{ "Fleur", 90, 10, 100, 10, 44, 10, rgb(255, 143, 177) },
		{ "JoueG", 64, 8, 125, 2, 82, 4, PALETTE.joue },
		{ "JoueD", 88, 8, 125, 2, 82, 4, PALETTE.joue },
		{ "Nez", 77, 6, 126, 2, 84, 4, rgb(201, 142, 122) },
		{ "PatteAvG", 54, 8, 90, 8, 114, 14, patte },
		{ "PatteAvD", 98, 8, 90, 8, 114, 14, patte },
		{ "PatteArG", 54, 8, 44, 8, 114, 14, patte },
		{ "PatteArD", 98, 8, 44, 8, 114, 14, patte },
		{ "Queue", 76, 8, 26, 10, 80, 16, laine },
	}
	yeux(l, 68, 84, 124, 68)
	ANIMAUX.Mouton = { pc = 70, rang = 3, rarete = "PeuCommun", parties = l }
end

-- 4. Cochon (Peu commun) : bandana et sourire de pirate
do
	local rose, fonce, rouge = rgb(255, 179, 198), rgb(242, 138, 165), rgb(230, 69, 69)
	local l = {
		{ "Corps", 50, 60, 32, 66, 82, 38, rose },
		{ "Tete", 54, 52, 88, 44, 54, 42, rose },
		{ "OreilleG", 54, 12, 94, 12, 48, 12, fonce },
		{ "OreilleD", 94, 12, 94, 12, 48, 12, fonce },
		{ "JoueG", 59, 8, 131, 2, 78, 4, PALETTE.joue },
		{ "JoueD", 93, 8, 131, 2, 78, 4, PALETTE.joue },
		{ "Groin", 69, 22, 132, 10, 78, 14, fonce },
		{ "NarineG", 73, 4, 141, 2, 83, 4, rgb(184, 85, 113) },
		{ "NarineD", 83, 4, 141, 2, 83, 4, rgb(184, 85, 113) },
		{ "Bandana", 53, 54, 87, 46, 96, 6, rouge },
		{ "Noeud", 74, 12, 130, 6, 100, 10, rouge },
		{ "PatteAvG", 54, 10, 84, 10, 118, 10, fonce },
		{ "PatteAvD", 96, 10, 84, 10, 118, 10, fonce },
		{ "PatteArG", 54, 10, 40, 10, 118, 10, fonce },
		{ "PatteArD", 96, 10, 40, 10, 118, 10, fonce },
		{ "Queue", 76, 6, 24, 8, 74, 8, fonce },
	}
	yeux(l, 66, 86, 130, 64)
	ANIMAUX.Cochon = { pc = 72, rang = 4, rarete = "PeuCommun", parties = l }
end

-- 5. Vache (Rare) : on l'entend arriver de loin
do
	local blanc, noir = rgb(255, 255, 255), rgb(43, 43, 51)
	local l = {
		{ "Corps", 46, 68, 26, 82, 76, 42, blanc },
		{ "TacheG", 44, 4, 38, 22, 82, 16, noir },
		{ "TacheD", 112, 4, 78, 16, 96, 12, noir },
		{ "Tete", 54, 52, 100, 42, 44, 42, blanc },
		{ "CorneG", 52, 8, 106, 6, 36, 12, rgb(255, 241, 201) },
		{ "CorneD", 100, 8, 106, 6, 36, 12, rgb(255, 241, 201) },
		{ "OreilleG", 42, 14, 104, 10, 54, 8, noir },
		{ "OreilleD", 104, 14, 104, 10, 54, 8, noir },
		{ "Museau", 62, 36, 140, 12, 70, 16, rgb(255, 193, 208) },
		{ "Collier", 56, 48, 100, 40, 88, 5, rgb(47, 111, 228) },
		{ "Cloche", 73, 14, 138, 8, 92, 14, rgb(255, 210, 63), Enum.Material.Metal },
		{ "PatteAvG", 54, 10, 92, 10, 116, 12, blanc },
		{ "PatteAvD", 96, 10, 92, 10, 116, 12, blanc },
		{ "PatteArG", 54, 10, 34, 10, 116, 12, blanc },
		{ "PatteArD", 96, 10, 34, 10, 116, 12, blanc },
	}
	yeux(l, 68, 86, 140, 56)
	ANIMAUX.Vache = { pc = 74, rang = 5, rarete = "Rare", parties = l }
end

-- 6. Âne (Rare) : chapeau de paille, jamais pressé
do
	local gris, clair, paille = rgb(163, 163, 176), rgb(230, 230, 236), rgb(244, 212, 124)
	local l = {
		{ "Corps", 50, 60, 26, 74, 78, 38, gris },
		{ "Cou", 64, 32, 90, 18, 56, 28, gris },
		{ "Tete", 58, 44, 98, 40, 40, 44, gris },
		{ "Museau", 64, 32, 134, 14, 66, 18, clair },
		{ "OreilleG", 56, 10, 110, 10, 12, 24, gris },
		{ "OreilleD", 94, 10, 110, 10, 12, 24, gris },
		{ "ChapeauBord", 48, 64, 92, 52, 34, 6, paille },
		{ "ChapeauHaut", 62, 36, 100, 30, 22, 12, paille },
		{ "Ruban", 61, 38, 99, 32, 30, 4, rgb(230, 69, 69) },
		{ "Fleur", 90, 7, 128, 4, 24, 7, rgb(255, 143, 177) },
		{ "PatteAvG", 56, 10, 86, 10, 108, 20, gris },
		{ "PatteAvD", 94, 10, 86, 10, 108, 20, gris },
		{ "PatteArG", 56, 10, 34, 10, 108, 20, gris },
		{ "PatteArD", 94, 10, 34, 10, 108, 20, gris },
		{ "Queue", 78, 4, 22, 4, 80, 22, rgb(85, 85, 106) },
	}
	yeux(l, 68, 84, 136, 50)
	ANIMAUX.Ane = { pc = 70, rang = 6, rarete = "Rare", parties = l }
end

-- 7. Cheval (Épique) : crinière d'or tressée
do
	local brun, museau, or_, violet = rgb(176, 106, 48), rgb(138, 81, 36), rgb(255, 211, 77), rgb(139, 63, 217)
	local l = {
		{ "Corps", 52, 56, 24, 80, 76, 36, brun },
		{ "Tapis", 50, 60, 52, 30, 72, 18, violet },
		{ "Cou", 62, 36, 92, 24, 44, 36, brun },
		{ "Tete", 60, 40, 100, 44, 24, 30, brun },
		{ "Museau", 64, 32, 134, 20, 46, 18, museau },
		{ "Liste", 76, 8, 143, 2, 30, 14, PALETTE.blanc },
		{ "OreilleG", 62, 8, 112, 8, 14, 12, brun },
		{ "OreilleD", 90, 8, 112, 8, 14, 12, brun },
		{ "Criniere", 76, 10, 88, 10, 22, 50, or_, Enum.Material.Metal },
		{ "PatteAvG", 56, 10, 90, 10, 108, 20, brun },
		{ "PatteAvD", 94, 10, 90, 10, 108, 20, brun },
		{ "ChaussetteG", 56, 10, 90, 10, 118, 10, PALETTE.blanc },
		{ "ChaussetteD", 94, 10, 90, 10, 118, 10, PALETTE.blanc },
		{ "PatteArG", 56, 10, 30, 10, 108, 20, brun },
		{ "PatteArD", 94, 10, 30, 10, 108, 20, brun },
		{ "Queue", 76, 10, 14, 10, 72, 40, or_, Enum.Material.Metal },
	}
	yeux(l, 66, 86, 141, 34)
	ANIMAUX.Cheval = { pc = 70, rang = 7, rarete = "Epique", parties = l }
end

-- 8. Cerf (Légendaire) : bois d'or en fleurs
do
	local fauve, or_, rose = rgb(201, 139, 82), rgb(255, 211, 77), rgb(255, 143, 177)
	local l = {
		{ "Corps", 54, 52, 28, 74, 76, 32, fauve },
		{ "Cou", 68, 24, 92, 18, 52, 28, fauve },
		{ "Tete", 58, 44, 100, 40, 34, 32, fauve },
		{ "Nez", 75, 10, 138, 8, 58, 8, rgb(74, 46, 22) },
		{ "OreilleG", 44, 14, 96, 10, 40, 8, fauve },
		{ "OreilleD", 102, 14, 96, 10, 40, 8, fauve },
		{ "BoisG", 58, 6, 108, 6, 6, 30, or_, NEON },
		{ "BoisGBranche", 46, 12, 108, 6, 12, 6, or_, NEON },
		{ "BoisD", 96, 6, 108, 6, 6, 30, or_, NEON },
		{ "BoisDBranche", 102, 12, 108, 6, 12, 6, or_, NEON },
		{ "FleurG", 44, 6, 108, 6, 6, 6, rose },
		{ "FleurD", 110, 6, 108, 6, 6, 6, rose },
		{ "PatteAvG", 58, 8, 90, 8, 104, 24, fauve },
		{ "PatteAvD", 94, 8, 90, 8, 104, 24, fauve },
		{ "PatteArG", 58, 8, 36, 8, 104, 24, fauve },
		{ "PatteArD", 94, 8, 36, 8, 104, 24, fauve },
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
		{ "Etoile1", 60, 2, 125, 2, 58, 2, PALETTE.blanc, NEON },
		{ "Etoile2", 90, 2, 93, 2, 108, 2, PALETTE.blanc, NEON },
		{ "PiedG", 58, 16, 54, 24, 120, 8, pied },
		{ "PiedD", 86, 16, 54, 24, 120, 8, pied },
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
