--!nocheck
-- T-603 (partie animaux) : construit les 9 animaux de la zone 4 (Volcan) dans ReplicatedStorage.Assets.Animaux,
-- d'après la planche Claude Design « Animaux de la zone 4 » (https://claude.ai/artifact/MCTEKvmAtsuYPB4ogRm2RJ).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 4 seulement.
--
-- Même méthode que animaux_z1.luau : chaque Part est décrite par la planche, vue de face (fx, fw),
-- vue de profil (pz, pw), hauteur (haut, h), en pixels de la planche (sol à y = 128). 20 px = 1 stud.
-- L'animal regarde vers -Z (pz grand = devant). Lave, flammes et braises en Neon.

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

-- 1. Salamandre (Commun) : une petite flamme au bout de la queue
do
	local orange, fonce, ventre = rgb(255, 122, 61), rgb(224, 96, 42), rgb(255, 192, 138)
	local jaune, rouge, bouche, braise = rgb(255, 211, 77), rgb(255, 90, 42), rgb(184, 64, 26), rgb(255, 138, 61)
	local l = {
		{ "Corps", 52, 56, 38, 62, 94, 26, orange },
		{ "Ventre", 60, 40, 42, 54, 119, 2, ventre },
		{ "Poitrail", 64, 32, 99, 2, 98, 20, ventre },
		{ "TacheDos1", 60, 6, 50, 6, 93, 1, jaune },
		{ "TacheDos2", 92, 6, 64, 6, 93, 1, jaune },
		{ "TacheDos3", 74, 8, 80, 6, 93, 1, jaune },
		{ "TacheG", 51, 1, 56, 6, 100, 6, jaune },
		{ "TacheD", 108, 1, 74, 6, 102, 6, jaune },
		{ "Tete", 50, 60, 92, 46, 52, 44, orange },
		{ "TacheTeteG", 56, 6, 138, 1, 56, 6, jaune },
		{ "TacheTeteD", 98, 6, 138, 1, 60, 6, jaune },
		{ "TacheTeteHaut", 78, 5, 104, 6, 51, 1, jaune },
		{ "Crete", 76, 8, 108, 10, 46, 6, jaune },
		{ "JoueG", 57, 8, 138, 2, 80, 4, PALETTE.joue },
		{ "JoueD", 95, 8, 138, 2, 80, 4, PALETTE.joue },
		{ "Sourire", 72, 16, 138, 1, 86, 3, bouche },
		{ "NarineG", 74, 3, 138, 1, 74, 2, fonce },
		{ "NarineD", 83, 3, 138, 1, 74, 2, fonce },
		{ "Perle1", 64, 4, 101, 2, 94, 4, braise, NEON },
		{ "Perle2", 74, 4, 101, 2, 96, 4, braise, NEON },
		{ "Perle3", 84, 4, 101, 2, 94, 4, braise, NEON },
		{ "PatteAvG", 42, 14, 84, 10, 106, 12, fonce },
		{ "PiedAvG", 38, 14, 82, 14, 120, 8, fonce },
		{ "OrteilAvG", 38, 4, 96, 2, 124, 4, jaune },
		{ "PatteAvD", 104, 14, 84, 10, 106, 12, fonce },
		{ "PiedAvD", 108, 14, 82, 14, 120, 8, fonce },
		{ "OrteilAvD", 118, 4, 96, 2, 124, 4, jaune },
		{ "PatteArG", 42, 14, 46, 10, 106, 12, fonce },
		{ "PiedArG", 38, 14, 44, 14, 120, 8, fonce },
		{ "PatteArD", 104, 14, 46, 10, 106, 12, fonce },
		{ "PiedArD", 108, 14, 44, 14, 120, 8, fonce },
		{ "Queue", 74, 12, 6, 34, 106, 8, orange },
		{ "QueueBout", 76, 8, 0, 8, 104, 8, orange },
		{ "Flamme", 74, 12, -6, 10, 86, 18, jaune, NEON },
		{ "FlammeCoeur", 76, 8, -4, 6, 94, 8, rouge, NEON },
		{ "FlammePointe", 78, 4, -4, 4, 80, 6, jaune, NEON },
		{ "FlammeG", 72, 4, -4, 4, 90, 8, rouge, NEON },
		{ "FlammeD", 84, 4, -6, 4, 92, 8, jaune, NEON },
		{ "TachePatteG", 41, 1, 86, 4, 108, 4, jaune },
		{ "TachePatteD", 118, 1, 86, 4, 108, 4, jaune },
		{ "TacheJoueG", 54, 2, 138, 1, 70, 2, jaune },
		{ "TacheJoueD", 104, 2, 138, 1, 70, 2, jaune },
		{ "VentreRaie1", 64, 32, 101, 1, 106, 2, rgb(255, 170, 110) },
		{ "VentreRaie2", 64, 32, 101, 1, 112, 2, rgb(255, 170, 110) },
	}
	yeux(l, 64, 88, 137, 64)
	ANIMAUX.Salamandre = { pc = 69, rang = 1, rarete = "Commun", parties = l }
end

-- 2. Crabe des braises (Commun) : pinces chaudes, câlins tièdes
do
	local rouge, fonce, lave = rgb(226, 72, 58), rgb(184, 48, 42), rgb(255, 176, 58)
	local creme, bouche = rgb(255, 242, 224), rgb(138, 32, 24)
	local l = {
		{ "Corps", 46, 68, 30, 84, 82, 36, rouge },
		{ "Dessus", 50, 60, 36, 72, 79, 4, rouge },
		{ "Dessous", 54, 52, 38, 70, 112, 6, fonce },
		{ "FissureAv1", 56, 20, 113, 2, 88, 3, lave, NEON },
		{ "FissureAv2", 88, 16, 113, 2, 92, 3, lave, NEON },
		{ "FissureHaut1", 60, 20, 56, 4, 78, 1, lave, NEON },
		{ "FissureHaut2", 84, 16, 80, 4, 78, 1, lave, NEON },
		{ "FissureG", 45, 1, 50, 20, 94, 3, lave, NEON },
		{ "FissureD", 114, 1, 70, 16, 98, 3, lave, NEON },
		{ "TigeG", 62, 6, 98, 6, 62, 22, fonce },
		{ "TigeD", 92, 6, 98, 6, 62, 22, fonce },
		{ "BlancOeilG", 58, 14, 96, 10, 50, 14, creme },
		{ "BlancOeilD", 88, 14, 96, 10, 50, 14, creme },
		{ "JoueG", 54, 8, 114, 2, 98, 4, PALETTE.joue },
		{ "JoueD", 98, 8, 114, 2, 98, 4, PALETTE.joue },
		{ "Sourire", 74, 12, 114, 1, 100, 3, bouche },
		{ "BrasG", 30, 16, 96, 12, 88, 8, fonce },
		{ "BrasD", 114, 16, 96, 12, 88, 8, fonce },
		{ "PinceGHaut", 12, 20, 106, 22, 72, 12, rouge },
		{ "PinceGBas", 12, 20, 106, 22, 88, 10, rouge },
		{ "PinceGBout", 12, 6, 127, 2, 72, 4, lave, NEON },
		{ "PinceGDent", 18, 4, 106, 22, 84, 4, creme },
		{ "PinceDHaut", 128, 20, 106, 22, 72, 12, rouge },
		{ "PinceDBas", 128, 20, 106, 22, 88, 10, rouge },
		{ "PinceDBout", 142, 6, 127, 2, 72, 4, lave, NEON },
		{ "PinceDDent", 138, 4, 106, 22, 84, 4, creme },
		{ "PatteG1", 38, 8, 48, 6, 110, 18, fonce },
		{ "PatteG2", 38, 8, 68, 6, 110, 18, fonce },
		{ "PatteG3", 38, 8, 88, 6, 110, 18, fonce },
		{ "PatteD1", 114, 8, 48, 6, 110, 18, fonce },
		{ "PatteD2", 114, 8, 68, 6, 110, 18, fonce },
		{ "PatteD3", 114, 8, 88, 6, 110, 18, fonce },
		{ "Etincelle1", 50, 3, 70, 3, 66, 3, lave, NEON },
		{ "Etincelle2", 104, 3, 52, 3, 70, 3, lave, NEON },
		{ "Vapeur1", 66, 4, 60, 4, 68, 6, rgb(200, 190, 185) },
		{ "Vapeur2", 70, 3, 62, 3, 60, 4, rgb(220, 212, 208) },
		{ "PoisDos1", 52, 4, 44, 4, 78, 1, creme },
		{ "PoisDos2", 100, 4, 60, 4, 78, 1, creme },
		{ "PatteG1Bout", 38, 8, 48, 6, 126, 2, lave, NEON },
		{ "PatteG3Bout", 38, 8, 88, 6, 126, 2, lave, NEON },
		{ "PatteD1Bout", 114, 8, 48, 6, 126, 2, lave, NEON },
		{ "PatteD3Bout", 114, 8, 88, 6, 126, 2, lave, NEON },
	}
	yeux(l, 61, 91, 105, 52)
	ANIMAUX.CrabeDesBraises = { pc = 72, rang = 2, rarete = "Commun", parties = l }
end

-- 3. Chauve-souris (Peu commun) : sa petite lanterne de lave
do
	local violet, aile, ventre, rose = rgb(107, 74, 138), rgb(74, 52, 102), rgb(156, 123, 184), rgb(255, 154, 184)
	local lave, lanterne, metal, nervure = rgb(255, 138, 61), rgb(255, 176, 58), rgb(58, 42, 42), rgb(95, 70, 125)
	local l = {
		{ "Corps", 56, 48, 46, 44, 72, 40, violet },
		{ "Ventre", 66, 28, 89, 2, 80, 28, ventre },
		{ "Tete", 54, 52, 64, 48, 36, 40, violet },
		{ "Toupet", 74, 12, 96, 10, 32, 6, ventre },
		{ "OreilleG", 54, 14, 76, 10, 16, 22, violet },
		{ "OreilleGPointe", 56, 8, 78, 6, 10, 6, violet },
		{ "OreilleGInt", 58, 6, 85, 2, 22, 14, rose },
		{ "OreilleD", 92, 14, 76, 10, 16, 22, violet },
		{ "OreilleDPointe", 96, 8, 78, 6, 10, 6, violet },
		{ "OreilleDInt", 96, 6, 85, 2, 22, 14, rose },
		{ "JoueG", 59, 8, 112, 2, 62, 4, PALETTE.joue },
		{ "JoueD", 93, 8, 112, 2, 62, 4, PALETTE.joue },
		{ "Nez", 76, 8, 112, 2, 58, 3, rgb(80, 56, 100) },
		{ "Croc", 80, 4, 112, 1, 66, 5, B },
		{ "AileG", 14, 40, 66, 4, 60, 34, aile },
		{ "AileGBord", 14, 40, 65, 6, 58, 4, lave, NEON },
		{ "AileGFeston1", 14, 12, 66, 4, 94, 8, aile },
		{ "AileGFeston2", 32, 12, 66, 4, 94, 6, aile },
		{ "AileGNervure1", 26, 2, 65, 6, 62, 30, nervure },
		{ "AileGNervure2", 40, 2, 65, 6, 62, 30, nervure },
		{ "AileD", 106, 40, 66, 4, 60, 34, aile },
		{ "AileDBord", 106, 40, 65, 6, 58, 4, lave, NEON },
		{ "AileDFeston1", 134, 12, 66, 4, 94, 8, aile },
		{ "AileDFeston2", 116, 12, 66, 4, 94, 6, aile },
		{ "AileDNervure1", 132, 2, 65, 6, 62, 30, nervure },
		{ "AileDNervure2", 118, 2, 65, 6, 62, 30, nervure },
		{ "BrasG", 60, 8, 86, 10, 88, 8, violet },
		{ "BrasD", 92, 8, 86, 10, 88, 8, violet },
		{ "Lanterne", 74, 12, 92, 12, 96, 14, lanterne, NEON },
		{ "LanterneHaut", 76, 8, 94, 8, 92, 4, metal },
		{ "LanterneBas", 75, 10, 93, 10, 110, 2, metal },
		{ "LanterneAnse", 79, 2, 97, 2, 86, 6, metal },
		{ "PiedG", 64, 10, 64, 10, 110, 18, aile },
		{ "PiedD", 86, 10, 64, 10, 110, 18, aile },
		{ "AileGTache", 30, 6, 65, 6, 70, 6, lave, NEON },
		{ "AileDTache", 124, 6, 65, 6, 70, 6, lave, NEON },
		{ "CoeurVentre", 77, 6, 90, 1, 88, 6, rose },
		{ "FlammeLanterne", 78, 4, 104, 1, 100, 6, rgb(255, 240, 180), NEON },
		{ "GriffeG", 64, 10, 74, 1, 124, 4, metal },
		{ "GriffeD", 86, 10, 74, 1, 124, 4, metal },
		{ "Toupet2", 80, 6, 100, 6, 30, 4, ventre },
		{ "Collier", 55, 50, 63, 50, 74, 3, metal },
		{ "CollierGemme", 78, 4, 113, 1, 74, 4, lave, NEON },
	}
	yeux(l, 66, 86, 111, 48)
	ANIMAUX.ChauveSouris = { pc = 68, rang = 3, rarete = "PeuCommun", parties = l }
end

-- 4. Bélier de cendre (Peu commun) : laine de cendre, cornes de braise
do
	local laine, laineC, visage, museau = rgb(142, 138, 136), rgb(168, 164, 162), rgb(58, 52, 52), rgb(90, 80, 80)
	local corne, corneF, braise, nez, sabot =
		rgb(232, 154, 74), rgb(200, 116, 58), rgb(255, 138, 61), rgb(42, 36, 36), rgb(40, 34, 34)
	local l = {
		{ "Corps", 40, 80, 26, 80, 70, 44, laine },
		{ "BosseArG", 44, 22, 34, 26, 62, 10, laine },
		{ "BosseArD", 94, 22, 34, 26, 62, 10, laine },
		{ "BosseMilieu", 66, 28, 50, 40, 60, 10, laine },
		{ "BosseAvG", 44, 22, 70, 26, 62, 10, laine },
		{ "BosseAvD", 94, 22, 70, 26, 62, 10, laine },
		{ "Braise1", 39, 1, 40, 4, 84, 4, braise, NEON },
		{ "Braise2", 39, 1, 70, 4, 100, 4, braise, NEON },
		{ "Braise3", 120, 1, 50, 4, 94, 4, braise, NEON },
		{ "Braise4", 120, 1, 86, 4, 80, 4, braise, NEON },
		{ "Braise5", 60, 4, 60, 4, 59, 1, braise, NEON },
		{ "Braise6", 96, 4, 44, 4, 61, 1, braise, NEON },
		{ "Tete", 62, 36, 96, 32, 56, 36, visage },
		{ "Museau", 66, 28, 126, 12, 76, 16, museau },
		{ "Nez", 74, 12, 137, 2, 80, 4, nez },
		{ "Toupet", 60, 40, 94, 30, 46, 12, laineC },
		{ "Toupet2", 70, 20, 110, 14, 42, 6, laineC },
		{ "OreilleG", 50, 12, 104, 8, 66, 6, visage },
		{ "OreilleD", 98, 12, 104, 8, 66, 6, visage },
		{ "CorneG", 44, 14, 100, 18, 50, 20, corne },
		{ "CorneGBoucle", 40, 10, 108, 12, 66, 10, corneF },
		{ "CorneGBout", 42, 6, 118, 4, 72, 6, corne },
		{ "CorneD", 102, 14, 100, 18, 50, 20, corne },
		{ "CorneDBoucle", 110, 10, 108, 12, 66, 10, corneF },
		{ "CorneDBout", 112, 6, 118, 4, 72, 6, corne },
		{ "JoueG", 63, 8, 128, 2, 74, 4, PALETTE.joue },
		{ "JoueD", 89, 8, 128, 2, 74, 4, PALETTE.joue },
		{ "PatteAvG", 52, 10, 90, 10, 110, 14, visage },
		{ "SabotAvG", 51, 12, 89, 12, 124, 4, sabot },
		{ "PatteAvD", 98, 10, 90, 10, 110, 14, visage },
		{ "SabotAvD", 97, 12, 89, 12, 124, 4, sabot },
		{ "PatteArG", 52, 10, 34, 10, 110, 14, visage },
		{ "SabotArG", 51, 12, 33, 12, 124, 4, sabot },
		{ "PatteArD", 98, 10, 34, 10, 110, 14, visage },
		{ "SabotArD", 97, 12, 33, 12, 124, 4, sabot },
		{ "Queue", 74, 12, 18, 10, 74, 10, laineC },
		{ "CorneGRaie", 44, 14, 100, 18, 56, 2, corneF },
		{ "CorneDRaie", 102, 14, 100, 18, 56, 2, corneF },
		{ "CorneGLueur", 42, 6, 118, 4, 78, 2, braise, NEON },
		{ "CorneDLueur", 112, 6, 118, 4, 78, 2, braise, NEON },
		{ "BraisePoitrail1", 58, 4, 106, 1, 96, 4, braise, NEON },
		{ "BraisePoitrail2", 98, 4, 106, 1, 104, 4, braise, NEON },
		{ "Collier", 64, 32, 104, 4, 90, 3, rgb(200, 60, 40) },
		{ "Clochette", 76, 8, 106, 4, 92, 8, rgb(255, 211, 77) },
	}
	yeux(l, 68, 84, 127, 62)
	ANIMAUX.BelierDeCendre = { pc = 66, rang = 4, rarete = "PeuCommun", parties = l }
end

-- 5. Tortue volcanique (Rare) : un petit volcan sur le dos
do
	local peau, peauF, carap, bord = rgb(110, 138, 90), rgb(88, 112, 72), rgb(74, 58, 54), rgb(106, 86, 80)
	local volcan, lave, lave2, bouche, plaque =
		rgb(90, 70, 64), rgb(255, 122, 42), rgb(255, 200, 80), rgb(58, 80, 48), rgb(60, 46, 42)
	local l = {
		{ "Corps", 36, 88, 24, 82, 72, 40, carap },
		{ "DosHaut", 44, 72, 32, 66, 66, 8, carap },
		{ "Bord", 34, 92, 22, 86, 104, 8, bord },
		{ "PlaqueG1", 35, 1, 36, 14, 80, 14, plaque },
		{ "PlaqueG2", 35, 1, 64, 14, 84, 12, plaque },
		{ "PlaqueD1", 124, 1, 40, 14, 80, 14, plaque },
		{ "PlaqueD2", 124, 1, 70, 14, 84, 12, plaque },
		{ "FissureG", 35, 1, 50, 10, 92, 3, lave, NEON },
		{ "FissureD", 124, 1, 56, 12, 90, 3, lave, NEON },
		{ "FissureAv1", 42, 16, 105, 1, 80, 3, lave, NEON },
		{ "FissureAv2", 104, 14, 105, 1, 88, 3, lave, NEON },
		{ "Volcan", 62, 36, 46, 34, 46, 26, volcan },
		{ "VolcanHaut", 68, 24, 52, 22, 38, 10, volcan },
		{ "Cratere", 72, 16, 56, 14, 36, 3, lave, NEON },
		{ "Coulee", 74, 4, 79, 2, 40, 22, lave, NEON },
		{ "Coulee2", 86, 4, 79, 2, 50, 14, lave2, NEON },
		{ "Fumee", 76, 8, 58, 8, 28, 6, rgb(120, 110, 105) },
		{ "Fumee2", 80, 6, 62, 6, 20, 6, rgb(150, 140, 135) },
		{ "Tete", 60, 40, 102, 32, 78, 32, peau },
		{ "TacheTete1", 70, 6, 110, 6, 77, 1, peauF },
		{ "TacheTete2", 84, 6, 120, 6, 77, 1, peauF },
		{ "JoueG", 61, 8, 134, 2, 100, 4, PALETTE.joue },
		{ "JoueD", 91, 8, 134, 2, 100, 4, PALETTE.joue },
		{ "Sourire", 74, 12, 134, 1, 104, 3, bouche },
		{ "NarineG", 74, 3, 134, 1, 92, 2, peauF },
		{ "NarineD", 83, 3, 134, 1, 92, 2, peauF },
		{ "PatteAvG", 44, 16, 88, 16, 108, 18, peau },
		{ "GriffeAvG", 44, 16, 103, 2, 124, 4, peauF },
		{ "PatteAvD", 100, 16, 88, 16, 108, 18, peau },
		{ "GriffeAvD", 100, 16, 103, 2, 124, 4, peauF },
		{ "PatteArG", 44, 16, 34, 16, 108, 18, peau },
		{ "GriffeArG", 44, 16, 49, 2, 124, 4, peauF },
		{ "PatteArD", 100, 16, 34, 16, 108, 18, peau },
		{ "GriffeArD", 100, 16, 49, 2, 124, 4, peauF },
		{ "Queue", 74, 12, 12, 12, 100, 8, peau },
		{ "Fumee3", 78, 4, 60, 4, 12, 6, rgb(180, 170, 165) },
		{ "GoutteDos1", 50, 4, 40, 4, 65, 1, lave, NEON },
		{ "GoutteDos2", 104, 4, 70, 4, 65, 1, lave, NEON },
		{ "Pierre1", 64, 6, 50, 6, 44, 4, rgb(110, 90, 85) },
		{ "Pierre2", 92, 6, 66, 6, 44, 4, rgb(110, 90, 85) },
		{ "TachePatteG", 43, 1, 92, 6, 112, 6, peauF },
		{ "TachePatteD", 116, 1, 92, 6, 112, 6, peauF },
	}
	yeux(l, 66, 86, 133, 86)
	ANIMAUX.TortueVolcanique = { pc = 65, rang = 5, rarete = "Rare", parties = l }
end

-- 6. Lion de magma (Rare) : une crinière de lave qui coule
do
	local fauve, creme, lave, lave2 = rgb(217, 137, 74), rgb(242, 192, 137), rgb(255, 122, 42), rgb(255, 176, 58)
	local jaune, nez, poil, oreille = rgb(255, 211, 77), rgb(106, 58, 42), rgb(200, 150, 100), rgb(255, 180, 160)
	local l = {
		{ "Corps", 56, 48, 34, 66, 84, 30, fauve },
		{ "Ventre", 62, 36, 40, 54, 113, 2, creme },
		{ "FissureG", 55, 1, 50, 12, 92, 3, lave, NEON },
		{ "FissureD", 104, 1, 64, 12, 96, 3, lave, NEON },
		{ "Criniere", 44, 72, 86, 40, 30, 64, lave },
		{ "CriniereInt", 50, 60, 125, 2, 36, 52, lave2 },
		{ "CoulureG", 46, 8, 90, 10, 94, 8, jaune, NEON },
		{ "CoulureD", 106, 8, 90, 10, 94, 8, jaune, NEON },
		{ "CoulureG2", 60, 6, 92, 8, 94, 6, lave2, NEON },
		{ "CoulureD2", 94, 6, 92, 8, 94, 6, lave2, NEON },
		{ "Tete", 56, 48, 100, 36, 42, 42, fauve },
		{ "OreilleG", 54, 12, 108, 8, 30, 12, fauve },
		{ "OreilleGInt", 57, 6, 115, 1, 33, 6, oreille },
		{ "OreilleD", 94, 12, 108, 8, 30, 12, fauve },
		{ "OreilleDInt", 97, 6, 115, 1, 33, 6, oreille },
		{ "Museau", 66, 28, 132, 14, 64, 18, creme },
		{ "Nez", 74, 12, 145, 2, 64, 6, nez },
		{ "Bouche", 78, 4, 146, 1, 72, 4, nez },
		{ "MoustacheG1", 52, 12, 140, 2, 70, 1, poil },
		{ "MoustacheG2", 52, 12, 140, 2, 74, 1, poil },
		{ "MoustacheD1", 96, 12, 140, 2, 70, 1, poil },
		{ "MoustacheD2", 96, 12, 140, 2, 74, 1, poil },
		{ "JoueG", 59, 8, 136, 2, 66, 4, PALETTE.joue },
		{ "JoueD", 93, 8, 136, 2, 66, 4, PALETTE.joue },
		{ "PatteAvG", 58, 10, 86, 10, 112, 12, fauve },
		{ "PiedAvG", 57, 12, 85, 12, 124, 4, creme },
		{ "PatteAvD", 92, 10, 86, 10, 112, 12, fauve },
		{ "PiedAvD", 91, 12, 85, 12, 124, 4, creme },
		{ "PatteArG", 58, 10, 40, 10, 112, 12, fauve },
		{ "PiedArG", 57, 12, 39, 12, 124, 4, creme },
		{ "PatteArD", 92, 10, 40, 10, 112, 12, fauve },
		{ "PiedArD", 91, 12, 39, 12, 124, 4, creme },
		{ "Queue", 77, 6, 8, 26, 86, 6, fauve },
		{ "QueueTouffe", 74, 12, 0, 10, 80, 14, lave, NEON },
		{ "MecheHautG", 50, 10, 88, 30, 24, 8, lave },
		{ "MecheHautD", 100, 10, 88, 30, 24, 8, lave },
		{ "MecheG", 38, 8, 90, 30, 50, 20, lave },
		{ "MecheD", 114, 8, 90, 30, 50, 20, lave },
		{ "EtincelleG", 52, 4, 126, 1, 44, 6, jaune, NEON },
		{ "EtincelleD", 104, 4, 126, 1, 44, 6, jaune, NEON },
		{ "NezReflet", 76, 4, 147, 1, 65, 2, B, NEON },
		{ "FissureAv", 74, 12, 100, 1, 100, 3, lave, NEON },
	}
	yeux(l, 66, 86, 135, 52)
	ANIMAUX.LionDeMagma = { pc = 67, rang = 6, rarete = "Rare", parties = l }
end

-- 7. Golem de lave (Épique) : un cœur de lave qui bat
do
	-- Roche plus claire que le basalte du volcan, sinon le golem se perd dans le décor
	local roche, rocheF, rocheC = rgb(122, 104, 98), rgb(100, 84, 78), rgb(140, 120, 112)
	local lave, coeur, cristal, bouche = rgb(255, 138, 61), rgb(255, 90, 42), rgb(255, 176, 58), rgb(60, 46, 42)
	local l = {
		{ "Corps", 42, 76, 30, 72, 58, 54, roche },
		{ "EpauleG", 36, 16, 44, 40, 56, 14, rocheC },
		{ "EpauleD", 108, 16, 44, 40, 56, 14, rocheC },
		{ "PierreG", 40, 8, 50, 8, 52, 4, rocheF },
		{ "PierreD", 112, 8, 50, 8, 52, 4, rocheF },
		{ "BrasG", 24, 18, 46, 36, 62, 40, roche },
		{ "BrasGFissure", 23, 1, 60, 8, 70, 3, lave, NEON },
		{ "PoingG", 20, 24, 42, 40, 98, 18, rocheC },
		{ "PoingGFissure", 20, 24, 81, 2, 104, 3, lave, NEON },
		{ "BrasD", 118, 18, 46, 36, 62, 40, roche },
		{ "BrasDFissure", 136, 1, 60, 8, 70, 3, lave, NEON },
		{ "PoingD", 116, 24, 42, 40, 98, 18, rocheC },
		{ "PoingDFissure", 116, 24, 81, 2, 104, 3, lave, NEON },
		{ "JambeG", 50, 20, 50, 30, 108, 20, rocheF },
		{ "JambeD", 90, 20, 50, 30, 108, 20, rocheF },
		{ "OrteilG1", 50, 6, 80, 2, 122, 6, rocheC },
		{ "OrteilG2", 62, 6, 80, 2, 122, 6, rocheC },
		{ "OrteilD1", 90, 6, 80, 2, 122, 6, rocheC },
		{ "OrteilD2", 102, 6, 80, 2, 122, 6, rocheC },
		{ "FissureAv1", 52, 3, 101, 2, 66, 20, lave, NEON },
		{ "FissureAv2", 104, 3, 101, 2, 72, 18, lave, NEON },
		{ "FissureAv3", 60, 16, 101, 2, 98, 3, lave, NEON },
		{ "FissureG", 41, 1, 40, 3, 70, 20, lave, NEON },
		{ "FissureD", 118, 1, 60, 3, 74, 16, lave, NEON },
		{ "FissureDos", 60, 20, 30, 1, 70, 3, lave, NEON },
		{ "Coeur", 72, 16, 101, 2, 76, 8, coeur, NEON },
		{ "CoeurLobeG", 72, 7, 101, 2, 70, 6, coeur, NEON },
		{ "CoeurLobeD", 81, 7, 101, 2, 70, 6, coeur, NEON },
		{ "CoeurPointe", 76, 8, 101, 2, 84, 4, coeur, NEON },
		{ "Tete", 58, 44, 66, 44, 26, 34, rocheC },
		{ "FissureTete", 70, 10, 80, 6, 25, 1, lave, NEON },
		{ "JoueG", 61, 8, 110, 2, 50, 4, PALETTE.joue },
		{ "JoueD", 91, 8, 110, 2, 50, 4, PALETTE.joue },
		{ "Bouche", 74, 12, 110, 1, 54, 3, bouche },
		{ "Cristal", 92, 8, 84, 8, 18, 8, cristal, NEON },
		{ "Cristal2", 86, 4, 90, 4, 22, 6, lave, NEON },
		{ "CristalEpauleG", 38, 4, 56, 4, 50, 6, cristal, NEON },
		{ "CristalEpauleD", 116, 4, 56, 4, 50, 6, cristal, NEON },
		{ "JambeGFissure", 49, 1, 60, 8, 112, 3, lave, NEON },
		{ "JambeDFissure", 110, 1, 60, 8, 112, 3, lave, NEON },
		{ "Fleur", 64, 6, 90, 6, 21, 5, rgb(255, 143, 177) },
		{ "FleurCoeur", 66, 2, 96, 1, 22, 2, rgb(255, 220, 90) },
		{ "PierrePoingG", 22, 6, 60, 6, 96, 3, rocheF },
		{ "PierrePoingD", 132, 6, 60, 6, 96, 3, rocheF },
	}
	yeux(l, 66, 86, 109, 36)
	ANIMAUX.GolemDeLave = { pc = 66, rang = 7, rarete = "Epique", parties = l }
end

-- 8. Phénix (Mythique) : renaît de ses cendres en souriant
do
	local rouge, orange, ambre = rgb(255, 90, 42), rgb(255, 122, 42), rgb(255, 176, 58)
	local jaune, pale, patte = rgb(255, 211, 77), rgb(255, 229, 138), rgb(200, 64, 26)
	local l = {
		{ "Corps", 52, 56, 40, 56, 64, 50, rouge },
		{ "Ventre", 64, 32, 95, 2, 72, 40, ambre },
		{ "PlumeVentre1", 66, 8, 96, 1, 80, 6, jaune },
		{ "PlumeVentre2", 86, 8, 96, 1, 80, 6, jaune },
		{ "PlumeVentre3", 76, 8, 96, 1, 92, 6, jaune },
		{ "Tete", 56, 48, 74, 44, 30, 38, rouge },
		{ "Bec", 74, 12, 118, 14, 50, 8, pale },
		{ "BecBas", 76, 8, 118, 10, 56, 4, jaune },
		{ "CreteG", 66, 8, 86, 8, 14, 18, jaune, NEON },
		{ "Crete", 76, 8, 90, 8, 8, 24, ambre, NEON },
		{ "CreteD", 86, 8, 86, 8, 14, 18, jaune, NEON },
		{ "JoueG", 59, 8, 118, 2, 56, 4, PALETTE.joue },
		{ "JoueD", 93, 8, 118, 2, 56, 4, PALETTE.joue },
		{ "AileG", 22, 34, 56, 30, 40, 40, orange },
		{ "AileGPlume1", 18, 14, 58, 24, 32, 16, jaune, NEON },
		{ "AileGPlume2", 30, 10, 60, 20, 28, 12, pale, NEON },
		{ "AileGPlume3", 22, 8, 56, 20, 80, 10, orange },
		{ "AileGPlume4", 34, 8, 58, 18, 80, 8, ambre },
		{ "AileD", 104, 34, 56, 30, 40, 40, orange },
		{ "AileDPlume1", 128, 14, 58, 24, 32, 16, jaune, NEON },
		{ "AileDPlume2", 120, 10, 60, 20, 28, 12, pale, NEON },
		{ "AileDPlume3", 130, 8, 56, 20, 80, 10, orange },
		{ "AileDPlume4", 118, 8, 58, 18, 80, 8, ambre },
		{ "Queue", 70, 20, 10, 30, 88, 8, orange },
		{ "Queue2", 72, 16, 2, 30, 80, 8, ambre, NEON },
		{ "Queue3", 74, 12, -6, 20, 96, 10, pale, NEON },
		{ "QueueG", 66, 8, 4, 20, 98, 6, jaune },
		{ "QueueD", 86, 8, 4, 20, 98, 6, jaune },
		{ "PatteG", 64, 10, 64, 10, 114, 14, patte },
		{ "GriffeG", 63, 12, 74, 4, 124, 4, patte },
		{ "PatteD", 86, 10, 64, 10, 114, 14, patte },
		{ "GriffeD", 85, 12, 74, 4, 124, 4, patte },
		{ "Braise1", 44, 3, 50, 3, 20, 3, ambre, NEON },
		{ "Braise2", 112, 3, 70, 3, 26, 3, ambre, NEON },
		{ "Braise3", 76, 3, 40, 3, 10, 3, pale, NEON },
		{ "TouffeJoueG", 50, 6, 96, 14, 46, 10, ambre },
		{ "TouffeJoueD", 104, 6, 96, 14, 46, 10, ambre },
		{ "AileGRaie", 21, 36, 55, 32, 58, 3, jaune },
		{ "AileDRaie", 103, 36, 55, 32, 58, 3, jaune },
		{ "Queue4", 78, 4, -10, 10, 90, 6, jaune, NEON },
		{ "QueueEtincelle", 70, 3, -12, 3, 100, 3, pale, NEON },
		{ "PlumeVentre4", 70, 6, 96, 1, 102, 6, jaune },
		{ "PlumeVentre5", 84, 6, 96, 1, 102, 6, jaune },
	}
	yeux(l, 66, 86, 117, 42)
	ANIMAUX.Phenix = { pc = 68, rang = 8, rarete = "Mythique", parties = l }
end

-- 9. Dragon de lave (Secret) : né d'une étoile tombée dans le volcan
do
	local nuit, nuitC, aile = rgb(36, 24, 46), rgb(46, 32, 64), rgb(58, 38, 72)
	local lave, lave2, jaune, corne = rgb(255, 122, 42), rgb(255, 106, 58), rgb(255, 211, 77), rgb(255, 176, 58)
	local cyan, cyanC, violet = rgb(110, 231, 255), rgb(191, 246, 255), rgb(185, 140, 240)
	local l = {
		{ "Corps", 50, 60, 38, 62, 70, 48, nuit },
		{ "Ventre", 64, 32, 99, 2, 78, 38, lave, NEON },
		{ "VentreRaie1", 64, 32, 100, 2, 88, 3, jaune },
		{ "VentreRaie2", 64, 32, 100, 2, 100, 3, jaune },
		{ "Tete", 52, 56, 88, 44, 30, 42, nuit },
		{ "Museau", 64, 32, 130, 14, 56, 16, nuitC },
		{ "NarineG", 70, 4, 143, 2, 60, 3, lave, NEON },
		{ "NarineD", 86, 4, 143, 2, 60, 3, lave, NEON },
		{ "CorneG", 54, 8, 100, 8, 16, 16, corne, NEON },
		{ "CorneGPointe", 54, 4, 102, 4, 10, 6, jaune, NEON },
		{ "CorneD", 98, 8, 100, 8, 16, 16, corne, NEON },
		{ "CorneDPointe", 102, 4, 102, 4, 10, 6, jaune, NEON },
		{ "Pic1", 77, 6, 50, 6, 64, 6, corne, NEON },
		{ "Pic2", 77, 6, 66, 6, 64, 6, corne, NEON },
		{ "Pic3", 77, 6, 82, 6, 64, 6, corne, NEON },
		{ "AileG", 20, 34, 64, 4, 44, 36, aile },
		{ "AileGMembrane", 24, 26, 63, 6, 50, 24, lave2, NEON },
		{ "AileGBras", 20, 34, 63, 6, 42, 3, nuitC },
		{ "AileD", 106, 34, 64, 4, 44, 36, aile },
		{ "AileDMembrane", 110, 26, 63, 6, 50, 24, lave2, NEON },
		{ "AileDBras", 106, 34, 63, 6, 42, 3, nuitC },
		{ "Queue", 74, 12, 6, 32, 100, 10, nuit },
		{ "QueuePointe", 72, 16, 0, 8, 94, 12, corne, NEON },
		{ "PiedAvG", 56, 16, 80, 16, 116, 12, nuitC },
		{ "GriffeAvG", 56, 16, 95, 2, 124, 3, cyanC, NEON },
		{ "PiedAvD", 88, 16, 80, 16, 116, 12, nuitC },
		{ "GriffeAvD", 88, 16, 95, 2, 124, 3, cyanC, NEON },
		{ "PiedArG", 56, 16, 42, 14, 116, 12, nuitC },
		{ "PiedArD", 88, 16, 42, 14, 116, 12, nuitC },
		{ "JoueG", 59, 8, 132, 2, 52, 4, violet },
		{ "JoueD", 93, 8, 132, 2, 52, 4, violet },
		{ "Etoile1", 49, 1, 50, 2, 80, 2, B, NEON },
		{ "Etoile2", 49, 1, 76, 2, 96, 2, cyan, NEON },
		{ "Etoile3", 110, 1, 60, 2, 86, 2, B, NEON },
		{ "Etoile4", 110, 1, 88, 2, 76, 2, cyan, NEON },
		{ "Etoile5", 66, 2, 100, 2, 29, 1, B, NEON },
		{ "Etoile6", 92, 2, 116, 2, 29, 1, cyan, NEON },
		{ "Pic4", 77, 6, 34, 6, 64, 6, corne, NEON },
		{ "CrocG", 72, 3, 143, 1, 70, 3, B },
		{ "CrocD", 85, 3, 143, 1, 70, 3, B },
		{ "FumeeG", 70, 4, 146, 4, 54, 4, rgb(120, 110, 120) },
		{ "FumeeD", 86, 4, 146, 4, 54, 4, rgb(120, 110, 120) },
		{ "VentreRaie3", 64, 32, 100, 2, 108, 3, jaune },
		{ "AileGGriffe", 18, 4, 63, 6, 40, 4, corne, NEON },
		{ "AileDGriffe", 138, 4, 63, 6, 40, 4, corne, NEON },
		{ "EtoileAileG", 30, 2, 69, 1, 46, 2, B, NEON },
		{ "EtoileAileD", 120, 2, 69, 1, 46, 2, cyan, NEON },
	}
	yeux(l, 66, 86, 131, 40, 10, cyan)
	ANIMAUX.DragonDeLave = { pc = 69, rang = 0, rarete = "Secret", parties = l }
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
	m:SetAttribute("Zone", 4)
	m:SetAttribute("Rang", a.rang)
	m:SetAttribute("Rarete", a.rarete)
	m.Parent = dossier
	table.insert(bilan, id .. "=" .. #a.parties)
end
table.sort(bilan)
return table.concat(bilan, ", ")
