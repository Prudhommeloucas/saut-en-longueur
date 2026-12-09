--!nocheck
-- T-601 (partie animaux) : construit les 9 animaux de la zone 2 (Désert) dans ReplicatedStorage.Assets.Animaux,
-- d'après la planche Claude Design « Animaux de la zone 2 » (https://claude.ai/artifact/P96HQS9JKFV3QQDutJ1S9T).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 2 seulement.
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

local ANIMAUX = {}

-- 1. Gerboise (Commun) : saute plus loin que toi
do
	local fauve, creme, rose = rgb(232, 192, 138), rgb(255, 243, 224), rgb(255, 182, 200)
	local pied, dos, noir = rgb(217, 168, 108), rgb(214, 170, 112), rgb(43, 43, 51)
	local poil, rouge = rgb(200, 170, 130), rgb(230, 69, 69)
	local l = {
		{ "Corps", 62, 36, 46, 40, 88, 32, fauve },
		{ "Ventre", 68, 24, 86, 1, 92, 26, creme },
		{ "RaieDos", 70, 20, 46, 30, 86, 4, dos },
		{ "Tete", 56, 48, 78, 44, 50, 40, fauve },
		{ "Meche", 76, 8, 100, 10, 46, 6, fauve },
		{ "Museau", 70, 20, 120, 4, 72, 12, creme },
		{ "Nez", 77, 6, 124, 2, 74, 4, rose },
		{ "DentG", 77, 3, 123, 1, 80, 3, PALETTE.blanc },
		{ "DentD", 80, 3, 123, 1, 80, 3, PALETTE.blanc },
		{ "OreilleG", 48, 18, 86, 14, 16, 38, fauve },
		{ "OreilleGInt", 53, 8, 99, 2, 22, 28, rose },
		{ "OreilleD", 94, 18, 86, 14, 16, 38, fauve },
		{ "OreilleDInt", 99, 8, 99, 2, 22, 28, rose },
		{ "JoueG", 59, 8, 121, 2, 76, 4, PALETTE.joue },
		{ "JoueD", 93, 8, 121, 2, 76, 4, PALETTE.joue },
		{ "MoustacheG1", 46, 10, 116, 2, 78, 1, poil },
		{ "MoustacheG2", 46, 10, 116, 2, 82, 1, poil },
		{ "MoustacheD1", 104, 10, 116, 2, 78, 1, poil },
		{ "MoustacheD2", 104, 10, 116, 2, 82, 1, poil },
		{ "PatteAvG", 66, 6, 84, 6, 104, 10, fauve },
		{ "PatteAvD", 88, 6, 84, 6, 104, 10, fauve },
		{ "CuisseG", 56, 8, 50, 20, 100, 20, fauve },
		{ "CuisseD", 96, 8, 50, 20, 100, 20, fauve },
		{ "PiedG", 54, 18, 50, 30, 120, 8, pied },
		{ "CoussinetG", 58, 10, 79, 1, 124, 4, rose },
		{ "PiedD", 88, 18, 50, 30, 120, 8, pied },
		{ "CoussinetD", 92, 10, 79, 1, 124, 4, rose },
		{ "Queue", 78, 4, 12, 36, 100, 4, fauve },
		{ "Pompon", 76, 8, 2, 12, 94, 12, noir },
		{ "PomponBout", 76, 8, -4, 6, 96, 8, PALETTE.blanc },
		{ "QueueRaie", 78, 4, 30, 3, 99, 6, dos },
		{ "Bandeau", 55, 50, 77, 46, 54, 5, rouge },
		{ "BandeauRaie", 55, 50, 77, 46, 56, 1, PALETTE.blanc },
		{ "BandeauNoeud", 76, 8, 72, 6, 52, 8, rouge },
		{ "BandeauPan", 78, 4, 66, 6, 58, 10, rouge },
		{ "OreilleGBout", 48, 18, 86, 14, 14, 4, dos },
		{ "OreilleDBout", 94, 18, 86, 14, 14, 4, dos },
		{ "TouffeG", 52, 6, 100, 16, 78, 10, creme },
		{ "TouffeD", 102, 6, 100, 16, 78, 10, creme },
	}
	yeux(l, 66, 86, 120, 62)
	ANIMAUX.Gerboise = { pc = 66, rang = 1, rarete = "Commun", parties = l }
end

-- 2. Scorpion (Commun) : pinces en avant, cœur tendre
do
	local orange, fonce, coeur = rgb(240, 138, 75), rgb(200, 96, 42), rgb(255, 111, 145)
	local visage, bouche = rgb(255, 196, 150), rgb(138, 58, 20)
	local l = {
		{ "Corps", 48, 64, 36, 70, 84, 32, orange },
		{ "Carapace", 50, 60, 40, 62, 80, 6, fonce },
		{ "Segment1", 47, 66, 54, 4, 82, 10, fonce },
		{ "Segment2", 47, 66, 70, 4, 82, 10, fonce },
		{ "Visage", 56, 48, 105, 2, 88, 24, visage },
		{ "JoueG", 59, 8, 107, 2, 104, 4, PALETTE.joue },
		{ "JoueD", 93, 8, 107, 2, 104, 4, PALETTE.joue },
		{ "Sourire", 76, 8, 107, 1, 106, 3, bouche },
		{ "Queue1", 74, 12, 26, 14, 70, 20, orange },
		{ "Queue2", 74, 12, 22, 14, 50, 20, fonce },
		{ "Queue3", 74, 12, 28, 16, 34, 18, orange },
		{ "Queue4", 74, 12, 44, 18, 28, 12, fonce },
		{ "Dard", 70, 20, 58, 12, 20, 10, coeur },
		{ "DardLobeG", 70, 9, 58, 12, 14, 6, coeur },
		{ "DardLobeD", 81, 9, 58, 12, 14, 6, coeur },
		{ "DardPointe", 76, 8, 60, 8, 30, 6, coeur },
		{ "BrasG", 30, 20, 96, 10, 96, 8, fonce },
		{ "BrasD", 110, 20, 96, 10, 96, 8, fonce },
		{ "AvantBrasG", 26, 8, 100, 16, 96, 8, fonce },
		{ "AvantBrasD", 126, 8, 100, 16, 96, 8, fonce },
		{ "PinceGHaut", 16, 18, 110, 20, 84, 10, orange },
		{ "PinceGBas", 16, 18, 110, 20, 98, 10, orange },
		{ "PinceDHaut", 126, 18, 110, 20, 84, 10, orange },
		{ "PinceDBas", 126, 18, 110, 20, 98, 10, orange },
		{ "PatteG1", 40, 8, 44, 6, 114, 14, fonce },
		{ "PatteG2", 40, 8, 60, 6, 114, 14, fonce },
		{ "PatteG3", 40, 8, 76, 6, 114, 14, fonce },
		{ "PatteG4", 40, 8, 92, 6, 114, 14, fonce },
		{ "PatteD1", 112, 8, 44, 6, 114, 14, fonce },
		{ "PatteD2", 112, 8, 60, 6, 114, 14, fonce },
		{ "PatteD3", 112, 8, 76, 6, 114, 14, fonce },
		{ "PatteD4", 112, 8, 92, 6, 114, 14, fonce },
		{ "RefletCarapace", 56, 10, 90, 8, 79, 1, rgb(255, 190, 140) },
		{ "RefletCarapace2", 94, 6, 50, 6, 79, 1, rgb(255, 190, 140) },
		{ "Pois1", 64, 6, 60, 6, 79, 1, coeur },
		{ "Pois2", 88, 6, 76, 6, 79, 1, coeur },
		{ "Pois3", 72, 6, 90, 6, 79, 1, coeur },
		{ "PinceGDent", 30, 4, 126, 4, 94, 4, rgb(255, 230, 200) },
		{ "PinceDDent", 126, 4, 126, 4, 94, 4, rgb(255, 230, 200) },
		{ "DardReflet", 72, 4, 70, 1, 16, 4, PALETTE.blanc, NEON },
		{ "QueueAnneau", 73, 14, 25, 16, 64, 3, fonce },
	}
	yeux(l, 66, 86, 106, 90)
	ANIMAUX.Scorpion = { pc = 71, rang = 2, rarete = "Commun", parties = l }
end

-- 3. Lézard (Peu commun) : lunettes de soleil sur le front
do
	local vert, ventre, tache = rgb(124, 197, 90), rgb(216, 240, 176), rgb(93, 168, 62)
	local crete, lunette, verre, bouche = rgb(242, 185, 46), rgb(43, 43, 51), rgb(143, 231, 255), rgb(63, 122, 42)
	local l = {
		{ "Corps", 52, 56, 40, 60, 94, 24, vert },
		{ "Poitrail", 64, 32, 99, 1, 96, 20, ventre },
		{ "TacheG", 51, 1, 52, 6, 100, 6, tache },
		{ "TacheG2", 51, 1, 74, 6, 104, 6, tache },
		{ "TacheD", 108, 1, 60, 6, 100, 6, tache },
		{ "TacheD2", 108, 1, 84, 6, 104, 6, tache },
		{ "TacheDos", 70, 6, 56, 6, 93, 1, tache },
		{ "TacheDos2", 84, 6, 76, 6, 93, 1, tache },
		{ "Crete1", 77, 6, 46, 6, 88, 6, crete },
		{ "Crete2", 77, 6, 60, 6, 88, 6, crete },
		{ "Crete3", 77, 6, 74, 6, 88, 6, crete },
		{ "Tete", 52, 56, 92, 44, 58, 36, vert },
		{ "Machoire", 54, 52, 94, 42, 92, 6, ventre },
		{ "Bouche", 66, 28, 136, 1, 86, 2, bouche },
		{ "NarineG", 72, 3, 136, 1, 72, 3, tache },
		{ "NarineD", 85, 3, 136, 1, 72, 3, tache },
		{ "JoueG", 59, 8, 136, 2, 78, 4, PALETTE.joue },
		{ "JoueD", 93, 8, 136, 2, 78, 4, PALETTE.joue },
		{ "Monture", 54, 52, 128, 6, 52, 4, lunette },
		{ "VerreG", 58, 18, 130, 4, 44, 10, lunette },
		{ "VerreD", 84, 18, 130, 4, 44, 10, lunette },
		{ "RefletVerreG", 61, 6, 134, 1, 46, 3, verre, NEON },
		{ "RefletVerreD", 87, 6, 134, 1, 46, 3, verre, NEON },
		{ "BrancheG", 52, 3, 100, 30, 52, 3, lunette },
		{ "BrancheD", 105, 3, 100, 30, 52, 3, lunette },
		{ "PatteAvG", 40, 14, 84, 10, 106, 10, vert },
		{ "PiedAvG", 36, 12, 82, 14, 120, 8, tache },
		{ "PatteAvD", 106, 14, 84, 10, 106, 10, vert },
		{ "PiedAvD", 112, 12, 82, 14, 120, 8, tache },
		{ "PatteArG", 40, 14, 46, 10, 106, 10, vert },
		{ "PiedArG", 36, 12, 44, 14, 120, 8, tache },
		{ "PatteArD", 106, 14, 46, 10, 106, 10, vert },
		{ "PiedArD", 112, 12, 44, 14, 120, 8, tache },
		{ "Queue", 74, 12, 12, 28, 108, 8, vert },
		{ "Queue2", 76, 8, -6, 20, 112, 6, vert },
		{ "QueueBout", 77, 6, -14, 10, 106, 6, tache },
		{ "OrteilAvG1", 34, 4, 96, 4, 124, 4, tache },
		{ "OrteilAvG2", 42, 4, 96, 4, 124, 4, tache },
		{ "OrteilAvD1", 114, 4, 96, 4, 124, 4, tache },
		{ "OrteilAvD2", 122, 4, 96, 4, 124, 4, tache },
		{ "TacheTete", 60, 6, 108, 6, 57, 1, tache },
		{ "TacheTete2", 92, 6, 116, 6, 57, 1, tache },
		{ "Langue", 78, 4, 136, 4, 87, 3, rgb(255, 92, 122) },
		{ "Crete4", 77, 6, 100, 6, 52, 6, crete },
	}
	yeux(l, 66, 86, 135, 64)
	ANIMAUX.Lezard = { pc = 70, rang = 3, rarete = "PeuCommun", parties = l }
end

-- 4. Fennec (Peu commun) : oreilles géantes, foulard au vent
do
	local sable, creme, rose, brun = rgb(242, 211, 162), rgb(255, 246, 232), rgb(255, 199, 181), rgb(138, 90, 43)
	local pied, turq, turqF, nez = rgb(217, 176, 122), rgb(47, 183, 168), rgb(30, 140, 128), rgb(58, 42, 32)
	local poil = rgb(170, 130, 90)
	local l = {
		{ "Corps", 60, 40, 38, 54, 90, 30, sable },
		{ "Poitrail", 68, 24, 91, 1, 94, 22, creme },
		{ "Ventre", 62, 36, 40, 50, 118, 2, creme },
		{ "Tete", 54, 52, 86, 42, 46, 42, sable },
		{ "Masque", 62, 36, 126, 4, 64, 24, creme },
		{ "Museau", 70, 20, 128, 10, 70, 14, creme },
		{ "Nez", 76, 8, 137, 2, 70, 6, nez },
		{ "OreilleG", 36, 24, 92, 16, 6, 44, sable },
		{ "OreilleGBout", 42, 12, 94, 12, 0, 8, sable },
		{ "OreilleGInt", 41, 14, 107, 2, 14, 34, rose },
		{ "OreilleGPoil", 44, 8, 108, 1, 40, 8, creme },
		{ "OreilleD", 100, 24, 92, 16, 6, 44, sable },
		{ "OreilleDBout", 106, 12, 94, 12, 0, 8, sable },
		{ "OreilleDInt", 105, 14, 107, 2, 14, 34, rose },
		{ "OreilleDPoil", 108, 8, 108, 1, 40, 8, creme },
		{ "JoueG", 59, 8, 127, 2, 72, 4, PALETTE.joue },
		{ "JoueD", 93, 8, 127, 2, 72, 4, PALETTE.joue },
		{ "MoustacheG1", 46, 10, 124, 2, 76, 1, poil },
		{ "MoustacheG2", 46, 10, 124, 2, 80, 1, poil },
		{ "MoustacheD1", 104, 10, 124, 2, 76, 1, poil },
		{ "MoustacheD2", 104, 10, 124, 2, 80, 1, poil },
		{ "Foulard", 56, 48, 84, 36, 86, 6, turq },
		{ "FoulardNoeud", 94, 10, 118, 4, 90, 8, turqF },
		{ "FoulardPan", 96, 8, 118, 3, 96, 12, turq },
		{ "PatteAvG", 62, 10, 80, 10, 114, 10, sable },
		{ "PiedAvG", 60, 12, 79, 12, 122, 6, pied },
		{ "PatteAvD", 88, 10, 80, 10, 114, 10, sable },
		{ "PiedAvD", 88, 12, 79, 12, 122, 6, pied },
		{ "PatteArG", 62, 10, 42, 10, 114, 10, sable },
		{ "PiedArG", 60, 12, 41, 12, 122, 6, pied },
		{ "PatteArD", 88, 10, 42, 10, 114, 10, sable },
		{ "PiedArD", 88, 12, 41, 12, 122, 6, pied },
		{ "Queue", 74, 12, 10, 28, 88, 16, sable },
		{ "QueueTouffe", 72, 16, 2, 12, 86, 20, sable },
		{ "QueueBout", 73, 14, -6, 10, 86, 18, brun },
		{ "QueueRaie", 72, 16, 8, 2, 86, 20, rgb(225, 190, 140) },
		{ "FoulardPois1", 62, 4, 120, 1, 87, 3, PALETTE.blanc },
		{ "FoulardPois2", 76, 4, 120, 1, 87, 3, PALETTE.blanc },
		{ "FoulardPois3", 88, 4, 120, 1, 87, 3, PALETTE.blanc },
		{ "LarmeG", 64, 3, 129, 1, 68, 6, rgb(200, 150, 100) },
		{ "LarmeD", 93, 3, 129, 1, 68, 6, rgb(200, 150, 100) },
		{ "Meche", 74, 12, 110, 14, 42, 6, sable },
		{ "NezReflet", 77, 3, 139, 1, 71, 2, PALETTE.blanc, NEON },
	}
	yeux(l, 66, 86, 127, 58)
	ANIMAUX.Fennec = { pc = 65, rang = 4, rarete = "PeuCommun", parties = l }
end

-- 5. Tatou (Rare) : roulé en boule au moindre bruit
do
	local carap, bande, peau, museau = rgb(184, 160, 138), rgb(156, 132, 112), rgb(240, 201, 176), rgb(230, 174, 148)
	local nez, clair, rose, griffe = rgb(138, 90, 74), rgb(206, 186, 164), rgb(255, 182, 200), rgb(110, 90, 80)
	local l = {
		{ "Corps", 44, 72, 28, 78, 72, 44, carap },
		{ "DosHaut", 50, 60, 36, 62, 64, 8, carap },
		{ "Bande1", 43, 74, 44, 4, 66, 48, bande },
		{ "Bande2", 43, 74, 58, 4, 66, 48, bande },
		{ "Bande3", 43, 74, 72, 4, 66, 48, bande },
		{ "Bande4", 43, 74, 86, 4, 66, 48, bande },
		{ "Rebord", 43, 74, 30, 76, 112, 4, bande },
		{ "Ecaille1", 60, 8, 48, 6, 62, 2, clair },
		{ "Ecaille2", 92, 8, 48, 6, 62, 2, clair },
		{ "Ecaille3", 76, 8, 64, 6, 62, 2, clair },
		{ "Ecaille4", 60, 8, 78, 6, 62, 2, clair },
		{ "Ecaille5", 92, 8, 78, 6, 62, 2, clair },
		{ "Ventre", 54, 52, 32, 72, 114, 4, peau },
		{ "Tete", 60, 40, 100, 30, 50, 36, peau },
		{ "Casque", 60, 40, 100, 30, 46, 8, carap },
		{ "CasqueBande", 62, 36, 112, 3, 44, 10, bande },
		{ "Museau", 70, 20, 128, 16, 74, 12, museau },
		{ "Nez", 74, 12, 143, 2, 76, 6, nez },
		{ "OreilleG", 56, 10, 104, 8, 36, 16, peau },
		{ "OreilleGInt", 58, 6, 111, 1, 39, 10, rose },
		{ "OreilleD", 94, 10, 104, 8, 36, 16, peau },
		{ "OreilleDInt", 96, 6, 111, 1, 39, 10, rose },
		{ "JoueG", 61, 8, 129, 2, 76, 4, PALETTE.joue },
		{ "JoueD", 91, 8, 129, 2, 76, 4, PALETTE.joue },
		{ "PiedAvG", 52, 12, 90, 12, 116, 12, museau },
		{ "GriffeAvG", 52, 12, 101, 2, 124, 4, griffe },
		{ "PiedAvD", 96, 12, 90, 12, 116, 12, museau },
		{ "GriffeAvD", 96, 12, 101, 2, 124, 4, griffe },
		{ "PiedArG", 52, 12, 38, 12, 116, 12, museau },
		{ "GriffeArG", 52, 12, 49, 2, 124, 4, griffe },
		{ "PiedArD", 96, 12, 38, 12, 116, 12, museau },
		{ "GriffeArD", 96, 12, 49, 2, 124, 4, griffe },
		{ "Queue", 74, 12, 6, 24, 104, 8, bande },
		{ "QueueBout", 76, 8, -2, 10, 106, 6, bande },
		{ "Ecaille6", 76, 8, 48, 6, 62, 2, clair },
		{ "Ecaille7", 76, 8, 90, 6, 62, 2, clair },
		{ "EcailleG1", 42, 1, 50, 6, 80, 6, clair },
		{ "EcailleG2", 42, 1, 64, 6, 94, 6, clair },
		{ "EcailleD1", 117, 1, 50, 6, 80, 6, clair },
		{ "EcailleD2", 117, 1, 64, 6, 94, 6, clair },
		{ "Fleur", 92, 8, 108, 8, 32, 8, rgb(255, 143, 177) },
		{ "FleurCoeur", 94, 4, 115, 2, 34, 4, rgb(255, 220, 90) },
	}
	yeux(l, 67, 85, 129, 62)
	ANIMAUX.Tatou = { pc = 67, rang = 5, rarete = "Rare", parties = l }
end

-- 6. Serpent à sonnette (Rare) : sa queue fait des maracas
do
	local jaune, motif, ventre = rgb(226, 176, 74), rgb(168, 106, 42), rgb(255, 240, 194)
	local son1, son2, langue = rgb(245, 226, 176), rgb(227, 201, 138), rgb(255, 92, 122)
	local l = {
		{ "Corps", 36, 88, 28, 88, 108, 20, jaune },
		{ "Anneau2", 46, 68, 38, 68, 92, 18, jaune },
		{ "Anneau3", 56, 48, 50, 44, 80, 14, jaune },
		{ "Motif1", 48, 8, 115, 2, 112, 8, motif },
		{ "Motif2", 76, 8, 115, 2, 112, 8, motif },
		{ "Motif3", 104, 8, 115, 2, 112, 8, motif },
		{ "Motif4", 60, 8, 105, 2, 96, 8, motif },
		{ "Motif5", 92, 8, 105, 2, 96, 8, motif },
		{ "Motif6", 35, 2, 50, 8, 112, 8, motif },
		{ "Motif7", 123, 2, 70, 8, 112, 8, motif },
		{ "Motif8", 74, 12, 60, 10, 79, 1, motif },
		{ "Cou", 68, 24, 84, 20, 62, 30, jaune },
		{ "CouVentre", 72, 16, 103, 2, 64, 28, ventre },
		{ "Tete", 52, 56, 88, 40, 38, 30, jaune },
		{ "Machoire", 56, 48, 90, 38, 66, 6, ventre },
		{ "MotifTete", 74, 12, 96, 14, 36, 2, motif },
		{ "MotifTeteG", 64, 6, 112, 8, 36, 2, motif },
		{ "MotifTeteD", 90, 6, 112, 8, 36, 2, motif },
		{ "NarineG", 73, 3, 128, 1, 66, 2, motif },
		{ "NarineD", 84, 3, 128, 1, 66, 2, motif },
		{ "JoueG", 57, 8, 128, 2, 62, 4, PALETTE.joue },
		{ "JoueD", 95, 8, 128, 2, 62, 4, PALETTE.joue },
		{ "Langue", 77, 6, 128, 10, 70, 3, langue },
		{ "LangueG", 75, 3, 136, 4, 72, 3, langue },
		{ "LangueD", 82, 3, 136, 4, 72, 3, langue },
		{ "Queue", 112, 10, 30, 10, 88, 20, jaune },
		{ "Sonnette1", 113, 10, 30, 10, 80, 8, son1 },
		{ "Sonnette2", 113, 10, 30, 10, 72, 8, son2 },
		{ "Sonnette3", 113, 10, 30, 10, 64, 8, son1 },
		{ "Sonnette4", 114, 8, 31, 8, 58, 6, son2 },
		{ "SonnetteReflet", 114, 3, 40, 1, 66, 4, PALETTE.blanc, NEON },
		{ "CouRaie1", 72, 16, 105, 1, 72, 1, son2 },
		{ "CouRaie2", 72, 16, 105, 1, 80, 1, son2 },
		{ "CouRaie3", 72, 16, 105, 1, 88, 1, son2 },
		{ "Motif9", 66, 8, 93, 2, 84, 6, motif },
		{ "Motif10", 86, 8, 93, 2, 84, 6, motif },
		{ "Motif11", 45, 2, 60, 8, 96, 8, motif },
		{ "Motif12", 113, 2, 80, 8, 96, 8, motif },
	}
	yeux(l, 64, 88, 127, 48)
	ANIMAUX.SerpentASonnette = { pc = 72, rang = 6, rarete = "Rare", parties = l }
end

-- 7. Dromadaire (Épique) : tapis brodé sur sa bosse
do
	local fauve, fonce, museau, sabot = rgb(217, 160, 102), rgb(184, 125, 69), rgb(240, 194, 138), rgb(138, 90, 43)
	local violet, or_, rose, bouche = rgb(139, 63, 217), rgb(255, 211, 77), rgb(255, 143, 177), rgb(150, 100, 60)
	local l = {
		{ "Corps", 48, 64, 28, 76, 74, 34, fauve },
		{ "Ventre", 54, 52, 34, 64, 106, 2, museau },
		{ "Bosse", 62, 36, 46, 40, 56, 20, fauve },
		{ "BosseHaut", 68, 24, 54, 24, 50, 8, fauve },
		{ "Tapis", 54, 52, 42, 48, 60, 22, violet },
		{ "TapisBord", 53, 54, 41, 50, 80, 4, or_ },
		{ "TapisMotif", 76, 8, 89, 2, 66, 8, or_ },
		{ "TapisMotifG", 53, 1, 62, 8, 66, 8, or_ },
		{ "TapisMotifD", 106, 1, 62, 8, 66, 8, or_ },
		{ "GlandG1", 53, 4, 44, 4, 84, 8, or_ },
		{ "GlandG2", 53, 4, 84, 4, 84, 8, or_ },
		{ "GlandD1", 103, 4, 44, 4, 84, 8, or_ },
		{ "GlandD2", 103, 4, 84, 4, 84, 8, or_ },
		{ "LicolNez", 63, 34, 134, 14, 50, 3, rgb(230, 69, 69) },
		{ "LicolG", 63, 2, 120, 14, 40, 14, rgb(230, 69, 69) },
		{ "LicolD", 95, 2, 120, 14, 40, 14, rgb(230, 69, 69) },
		{ "LicolPompon", 76, 8, 148, 2, 40, 8, or_ },
		{ "Tete", 58, 44, 104, 36, 22, 32, fauve },
		{ "Toupet", 68, 24, 108, 24, 16, 8, fonce },
		{ "Museau", 64, 32, 132, 16, 46, 16, museau },
		{ "NarineG", 71, 3, 147, 1, 50, 3, sabot },
		{ "NarineD", 86, 3, 147, 1, 50, 3, sabot },
		{ "Bouche", 74, 12, 147, 1, 56, 2, bouche },
		{ "OreilleG", 50, 8, 112, 6, 24, 8, fonce },
		{ "OreilleD", 102, 8, 112, 6, 24, 8, fonce },
		{ "Fleur", 100, 8, 116, 8, 18, 8, rose },
		{ "FleurCoeur", 102, 4, 123, 2, 20, 4, or_ },
		{ "JoueG", 61, 8, 139, 2, 46, 4, PALETTE.joue },
		{ "JoueD", 91, 8, 139, 2, 46, 4, PALETTE.joue },
		{ "PatteAvG", 54, 10, 88, 10, 106, 18, fauve },
		{ "SabotAvG", 53, 12, 87, 12, 122, 6, sabot },
		{ "PatteAvD", 96, 10, 88, 10, 106, 18, fauve },
		{ "SabotAvD", 95, 12, 87, 12, 122, 6, sabot },
		{ "PatteArG", 54, 10, 34, 10, 106, 18, fauve },
		{ "SabotArG", 53, 12, 33, 12, 122, 6, sabot },
		{ "PatteArD", 96, 10, 34, 10, 106, 18, fauve },
		{ "SabotArD", 95, 12, 33, 12, 122, 6, sabot },
		{ "Queue", 77, 6, 22, 6, 80, 20, fonce },
		{ "QueueTouffe", 76, 8, 20, 8, 98, 6, fonce },
	}
	yeux(l, 66, 86, 139, 32)
	-- Cou penché (demande de KHALDI, 2026-12-09) : de l'épaule au dessous de la tête au lieu d'une colonne de cubes
	local A, B = { 96, 46 }, { 114, 86 }
	incline(l, "Cou", 70, 20, A, B, 18, 0, nil, nil, fauve)
	incline(l, "CouBase", 69, 22, A, B, 24, 0, 0, 14, fauve)
	incline(l, "CollierCloche", 68, 24, A, B, 22, 0, 16, 20, violet)
	table.insert(l, { "Clochette", 76, 8, 112, 6, 70, 8, or_ })
	ANIMAUX.Dromadaire = { pc = 66, rang = 7, rarete = "Epique", parties = l }
end

-- 8. Caracal (Légendaire) : pompons d'or au bout des oreilles
do
	local fauve, creme, rose, dos = rgb(208, 138, 74), rgb(255, 245, 230), rgb(255, 199, 181), rgb(60, 40, 30)
	local or_, ligne, nez, gemme = rgb(255, 211, 77), rgb(138, 78, 36), rgb(255, 143, 171), rgb(255, 143, 177)
	local tache = rgb(190, 120, 60)
	local l = {
		{ "Corps", 58, 44, 34, 66, 84, 30, fauve },
		{ "Poitrail", 70, 20, 99, 1, 88, 24, creme },
		{ "Ventre", 62, 36, 40, 54, 113, 2, creme },
		{ "TacheG", 57, 1, 50, 6, 94, 6, tache },
		{ "TacheD", 102, 1, 70, 6, 96, 6, tache },
		{ "Tete", 52, 56, 92, 42, 40, 44, fauve },
		{ "Museau", 64, 32, 132, 6, 64, 20, creme },
		{ "Menton", 70, 20, 130, 6, 82, 4, creme },
		{ "Nez", 76, 8, 137, 2, 66, 6, nez },
		{ "LigneG", 64, 4, 133, 1, 44, 8, ligne },
		{ "LigneD", 92, 4, 133, 1, 44, 8, ligne },
		{ "OreilleG", 54, 14, 104, 10, 12, 30, fauve },
		{ "OreilleGDos", 55, 12, 103, 2, 14, 26, dos },
		{ "OreilleGInt", 58, 6, 113, 2, 20, 18, rose },
		{ "PomponG", 56, 10, 104, 10, 0, 12, or_, NEON },
		{ "PomponGPointe", 58, 6, 106, 6, -6, 6, or_, NEON },
		{ "OreilleD", 92, 14, 104, 10, 12, 30, fauve },
		{ "OreilleDDos", 93, 12, 103, 2, 14, 26, dos },
		{ "OreilleDInt", 96, 6, 113, 2, 20, 18, rose },
		{ "PomponD", 94, 10, 104, 10, 0, 12, or_, NEON },
		{ "PomponDPointe", 96, 6, 106, 6, -6, 6, or_, NEON },
		{ "JoueG", 59, 8, 133, 2, 70, 4, PALETTE.joue },
		{ "JoueD", 93, 8, 133, 2, 70, 4, PALETTE.joue },
		{ "MoustacheG1", 46, 10, 128, 2, 72, 1, creme },
		{ "MoustacheG2", 46, 10, 128, 2, 76, 1, creme },
		{ "MoustacheD1", 104, 10, 128, 2, 72, 1, creme },
		{ "MoustacheD2", 104, 10, 128, 2, 76, 1, creme },
		{ "Collier", 57, 46, 88, 14, 84, 5, or_ },
		{ "Gemme", 76, 8, 101, 2, 86, 8, gemme, NEON },
		{ "PatteAvG", 58, 10, 86, 10, 112, 12, fauve },
		{ "PiedAvG", 57, 12, 85, 12, 124, 4, creme },
		{ "PatteAvD", 92, 10, 86, 10, 112, 12, fauve },
		{ "PiedAvD", 91, 12, 85, 12, 124, 4, creme },
		{ "PatteArG", 58, 10, 40, 10, 112, 12, fauve },
		{ "PiedArG", 57, 12, 39, 12, 124, 4, creme },
		{ "PatteArD", 92, 10, 40, 10, 112, 12, fauve },
		{ "PiedArD", 91, 12, 39, 12, 124, 4, creme },
		{ "Queue", 77, 6, 10, 24, 88, 8, fauve },
		{ "QueueBout", 76, 8, 2, 10, 84, 10, ligne },
		{ "LarmeG", 64, 3, 133, 1, 62, 8, ligne },
		{ "LarmeD", 93, 3, 133, 1, 62, 8, ligne },
		{ "PointMuseauG", 68, 3, 138, 1, 72, 3, ligne },
		{ "PointMuseauD", 89, 3, 138, 1, 72, 3, ligne },
		{ "PerleG", 62, 4, 101, 2, 86, 4, PALETTE.blanc },
		{ "PerleD", 94, 4, 101, 2, 86, 4, PALETTE.blanc },
	}
	yeux(l, 66, 86, 133, 52, 12)
	ANIMAUX.Caracal = { pc = 67, rang = 8, rarete = "Legendaire", parties = l }
end

-- 9. Sphinx (Secret) : garde le secret des dunes
do
	local nuit, nuitC, or_ = rgb(42, 35, 80), rgb(58, 50, 112), rgb(255, 211, 77)
	local cyan, cyanC, violet = rgb(110, 231, 255), rgb(191, 246, 255), rgb(185, 140, 240)
	local l = {
		{ "Corps", 40, 80, 24, 88, 96, 24, nuit },
		{ "Hanche", 42, 76, 24, 30, 84, 20, nuit },
		{ "Poitrail", 60, 40, 108, 4, 84, 30, nuit },
		{ "PatteAvG", 44, 24, 100, 42, 116, 12, nuit },
		{ "GriffesG", 44, 24, 141, 2, 122, 4, nuitC },
		{ "PatteAvD", 92, 24, 100, 42, 116, 12, nuit },
		{ "GriffesD", 92, 24, 141, 2, 122, 4, nuitC },
		{ "Tete", 56, 48, 92, 40, 36, 46, nuit },
		{ "Dos", 44, 72, 30, 80, 92, 4, nuit },
		{ "Coiffe", 54, 52, 90, 42, 24, 14, or_ },
		{ "CoiffeHaut", 60, 40, 96, 30, 18, 6, or_ },
		{ "CoiffeRaie", 54, 52, 90, 43, 28, 2, cyan, NEON },
		{ "Pectoral", 58, 44, 104, 8, 80, 8, or_ },
		{ "PectoralRaie", 58, 44, 104, 9, 84, 2, cyan, NEON },
		{ "PectoralGemme", 76, 8, 113, 1, 82, 6, violet, NEON },
		{ "Etoile10", 120, 1, 30, 2, 110, 2, PALETTE.blanc, NEON },
		{ "Etoile11", 52, 2, 36, 2, 91, 1, cyan, NEON },
		{ "CoiffeBande", 52, 56, 88, 46, 36, 4, cyan, NEON },
		{ "Bijou", 76, 8, 133, 2, 26, 8, cyanC, NEON },
		{ "PanG", 44, 14, 96, 30, 40, 46, or_ },
		{ "PanGRaie1", 44, 14, 95, 32, 52, 4, cyan, NEON },
		{ "PanGRaie2", 44, 14, 95, 32, 66, 4, cyan, NEON },
		{ "PanD", 102, 14, 96, 30, 40, 46, or_ },
		{ "PanDRaie1", 102, 14, 95, 32, 52, 4, cyan, NEON },
		{ "PanDRaie2", 102, 14, 95, 32, 66, 4, cyan, NEON },
		{ "Barbe", 74, 12, 124, 8, 82, 12, or_ },
		{ "BarbeRaie", 74, 12, 124, 9, 88, 2, cyan, NEON },
		{ "JoueG", 59, 8, 131, 2, 64, 4, violet },
		{ "JoueD", 93, 8, 131, 2, 64, 4, violet },
		{ "Nez", 77, 6, 132, 1, 64, 4, violet },
		{ "Queue", 77, 6, 6, 18, 110, 6, nuit },
		{ "QueueBout", 76, 8, 0, 8, 104, 8, cyanC, NEON },
		{ "Etoile1", 60, 2, 131, 2, 74, 2, PALETTE.blanc, NEON },
		{ "Etoile2", 98, 2, 131, 2, 46, 2, PALETTE.blanc, NEON },
		{ "Etoile3", 39, 1, 40, 2, 100, 2, PALETTE.blanc, NEON },
		{ "Etoile4", 39, 1, 70, 2, 108, 2, cyan, NEON },
		{ "Etoile5", 120, 1, 50, 2, 104, 2, PALETTE.blanc, NEON },
		{ "Etoile6", 120, 1, 84, 2, 100, 2, cyan, NEON },
		{ "Etoile7", 70, 2, 40, 2, 95, 1, PALETTE.blanc, NEON },
		{ "Etoile8", 90, 2, 60, 2, 95, 1, PALETTE.blanc, NEON },
		{ "Etoile9", 43, 1, 120, 2, 120, 2, cyan, NEON },
	}
	yeux(l, 66, 86, 131, 50, 10, cyan)
	ANIMAUX.Sphinx = { pc = 68, rang = 0, rarete = "Secret", parties = l }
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
	m:SetAttribute("Zone", 2)
	m:SetAttribute("Rang", a.rang)
	m:SetAttribute("Rarete", a.rarete)
	m.Parent = dossier
	table.insert(bilan, id .. "=" .. #a.parties)
end
table.sort(bilan)
return table.concat(bilan, ", ")
