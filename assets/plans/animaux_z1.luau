--!nocheck
-- T-401 : construit les 9 animaux de la zone 1 dans ReplicatedStorage.Assets.Animaux,
-- d'après la planche Claude Design « Animaux de la zone 1 » (T-203).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles.
--
-- Chaque Part est décrite par la planche : vue de face (fx, fw), vue de profil (pz, pw), hauteur (haut, h),
-- en pixels de la planche (sol à y = 128). Échelle : selon le rang (HAUTEUR_RANG). L'animal regarde vers -Z.

local S = 1 / 20 -- recalculée pour chaque animal d'après HAUTEUR_RANG

local PALETTE = {
	noir = Color3.fromRGB(27, 27, 34),
	blanc = Color3.fromRGB(255, 255, 255),
	joue = Color3.fromRGB(255, 143, 171),
}

-- Arêtes arrondies en escalier (demande de KHALDI, 2026-12-09) : un gros bloc devient trois blocs croisés
-- (arêtes coupées de r), plus un quatrième en retrait de r / 2 qui fait une seconde marche. Le modèle reste lisible
-- en grande taille (Colossal, Titan) au lieu d'un gros pavé plat. Seuls les blocs d'au moins ARRONDI_MIN px
-- d'épaisseur sont arrondis ; les détails fins et le Neon restent des cubes.
-- VITRINE = true : construit Workspace.VitrineAnimaux (avant / après, en taille normale et Colossal) au lieu
-- de ReplicatedStorage.Assets.Animaux.
local ARRONDIR = true
local VITRINE = false
local ARRONDI_MIN = 6 -- px de planche
local ARRONDI_PART = 0.22 -- r = ARRONDI_PART × la plus petite dimension

local function bloc(modele, nom, taille, cf, p)
	local part = Instance.new("Part")
	part.Name = nom
	part.Size = taille * S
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

-- p = { nom, fx, fw, pz, pw, haut, h, couleur, matiere?, inclinaison? } ; renvoie la Part qui porte le nom
-- (le cœur du bloc). inclinaison (radians) penche le haut du bloc vers l'avant, autour de son centre.
local function partie(modele: Model, pc: number, p, arrondir: boolean?)
	local w, h, d = p[3], p[7], p[5]
	local c = CFrame.new(Vector3.new(p[2] + w / 2 - 80, 128 - (p[6] + h / 2), -((p[4] + d / 2) - pc)) * S)
		* CFrame.Angles(-(p[10] or 0), 0, 0)
	local m = math.min(w, h, d)
	local r = math.floor(m * ARRONDI_PART + 0.5)
	if not arrondir or p[9] == Enum.Material.Neon or m < ARRONDI_MIN or r < 1 then
		return bloc(modele, p[1], Vector3.new(w, h, d), c, p)
	end
	-- Le cœur garde le nom, toute la hauteur (dessus à studs, pivot inchangé) et le centre du bloc
	local coeur = bloc(modele, p[1], Vector3.new(w - 2 * r, h, d - 2 * r), c, p)
	bloc(modele, p[1] .. "_X", Vector3.new(w, h - 2 * r, d - 2 * r), c, p)
	bloc(modele, p[1] .. "_Z", Vector3.new(w - 2 * r, h - 2 * r, d), c, p)
	if r >= 2 then
		bloc(modele, p[1] .. "_R", Vector3.new(w - r, h - r, d - r), c, p)
	end
	return coeur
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

-- Bloc penché le long d'un axe de profil A -> B ({ pz, hauteur au-dessus du sol }, en px de planche) : pour un cou
-- en pente au lieu d'un escalier de cubes. ep = épaisseur perpendiculaire à l'axe ; decal = décalage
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

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local NEON = Enum.Material.Neon

-- Hauteur du modèle en studs selon le rang (demande de KHALDI, 2026-12-05) : les deux plus communs bien plus
-- petits que le joueur (environ 5 studs), les deux suivants à sa hauteur, puis de plus en plus grands.
-- L'échelle de chaque animal en découle (S = hauteur / hauteur de la planche) ; la zone multiplie ensuite
-- (Config/Animaux.echelle), puis la taille tirée (Config/Tailles).
local HAUTEUR_RANG = { [1] = 2.5, [2] = 2.5, [3] = 5, [4] = 5, [5] = 7.5, [6] = 7.5, [7] = 10, [8] = 10, [0] = 12 }

local ANIMAUX = {}

-- 1. Poussin (Commun) : à peine sorti de sa coquille
do
	local j, o, c = rgb(255, 216, 74), rgb(242, 185, 46), rgb(255, 248, 231)
	local b, bf, ventre = rgb(255, 154, 60), rgb(230, 120, 40), rgb(255, 236, 150)
	local l = {
		{ "Corps", 54, 52, 48, 52, 74, 40, j },
		{ "Ventre", 62, 36, 100, 1, 82, 26, ventre },
		{ "Tete", 56, 48, 70, 44, 38, 40, j },
		{ "Coquille", 58, 44, 72, 40, 28, 12, c },
		{ "CoquilleTache1", 64, 5, 112, 1, 31, 3, rgb(235, 220, 195) },
		{ "CoquilleTache2", 90, 4, 112, 1, 33, 3, rgb(235, 220, 195) },
		{ "Huppe", 79, 3, 92, 3, 21, 8, j },
		{ "Huppe2", 82, 3, 90, 3, 24, 5, o },
		{ "DentG", 58, 8, 106, 6, 40, 6, c },
		{ "DentM", 76, 8, 106, 6, 40, 6, c },
		{ "DentD", 94, 8, 106, 6, 40, 6, c },
		{ "SourcilG", 65, 10, 113, 2, 46, 2, o },
		{ "SourcilD", 85, 10, 113, 2, 46, 2, o },
		{ "AileG", 46, 10, 54, 22, 80, 18, o },
		{ "AileGPointe", 44, 4, 56, 14, 90, 10, o },
		{ "AileD", 104, 10, 54, 22, 80, 18, o },
		{ "AileDPointe", 112, 4, 56, 14, 90, 10, o },
		{ "AileGPlume1", 46, 4, 56, 4, 98, 4, o },
		{ "AileGPlume2", 46, 4, 64, 4, 98, 3, o },
		{ "AileDPlume1", 110, 4, 56, 4, 98, 4, o },
		{ "AileDPlume2", 110, 4, 64, 4, 98, 3, o },
		{ "DuvetG", 53, 2, 70, 6, 86, 4, rgb(255, 232, 120) },
		{ "DuvetD", 105, 2, 64, 6, 90, 4, rgb(255, 232, 120) },
		{ "CoquilleFissure", 80, 2, 112, 1, 30, 6, rgb(220, 205, 180) },
		{ "BecNarineG", 77, 2, 120, 2, 60, 1, bf },
		{ "BecNarineD", 81, 2, 120, 2, 60, 1, bf },
		{ "CilG", 64, 3, 113, 2, 49, 2, PALETTE.noir },
		{ "CilD", 92, 3, 113, 2, 49, 2, PALETTE.noir },
		{ "JoueG", 59, 8, 113, 2, 64, 4, PALETTE.joue },
		{ "JoueD", 93, 8, 113, 2, 64, 4, PALETTE.joue },
		{ "Bec", 75, 10, 112, 12, 61, 5, b },
		{ "BecBas", 76, 8, 112, 9, 66, 4, bf },
		{ "QueuePlumes", 74, 12, 44, 4, 82, 8, o },
		{ "PatteG", 66, 4, 72, 4, 110, 14, b },
		{ "PatteD", 90, 4, 72, 4, 110, 14, b },
		{ "PiedG", 62, 12, 66, 16, 124, 4, b },
		{ "OrteilG1", 61, 3, 82, 4, 125, 3, b },
		{ "OrteilG2", 66, 3, 82, 4, 125, 3, b },
		{ "OrteilG3", 71, 3, 82, 4, 125, 3, b },
		{ "PiedD", 86, 12, 66, 16, 124, 4, b },
		{ "OrteilD1", 85, 3, 82, 4, 125, 3, b },
		{ "OrteilD2", 90, 3, 82, 4, 125, 3, b },
		{ "OrteilD3", 95, 3, 82, 4, 125, 3, b },
	}
	yeux(l, 66, 86, 112, 50)
	ANIMAUX.Poussin = { pc = 74, rang = 1, rarete = "Commun", parties = l }
end

-- 2. Lapin (Commun) : ne lâche jamais sa carotte
do
	local w, r, f = rgb(247, 243, 238), rgb(255, 182, 200), rgb(230, 222, 211)
	local poil, orange, vert = rgb(190, 180, 170), rgb(225, 110, 30), rgb(93, 187, 63)
	local l = {
		{ "Corps", 58, 44, 46, 48, 86, 30, w },
		{ "Ventre", 64, 32, 94, 1, 94, 18, PALETTE.blanc },
		{ "Tete", 54, 52, 80, 46, 48, 42, w },
		{ "OreilleG", 62, 12, 88, 12, 10, 42, w },
		{ "OreilleGInt", 66, 4, 99, 2, 16, 30, r },
		{ "OreilleD", 86, 12, 88, 12, 30, 22, w },
		{ "OreilleDPli", 92, 16, 88, 12, 22, 12, w },
		{ "OreilleDInt", 90, 4, 99, 2, 36, 12, r },
		{ "OreilleGBout", 64, 8, 89, 10, 8, 2, w },
		{ "TouffeJoueG", 52, 3, 104, 10, 78, 6, w },
		{ "TouffeJoueD", 105, 3, 104, 10, 78, 6, w },
		{ "CilG", 64, 3, 125, 2, 59, 2, PALETTE.noir },
		{ "CilD", 92, 3, 125, 2, 59, 2, PALETTE.noir },
		{ "DosPoil", 72, 14, 60, 10, 84, 2, f },
		{ "CarotteBout", 104, 4, 130, 3, 94, 4, rgb(240, 120, 30) },
		{ "QueuePompon", 76, 8, 32, 4, 86, 10, PALETTE.blanc },
		{ "SourcilG", 65, 10, 125, 2, 56, 2, f },
		{ "SourcilD", 85, 10, 125, 2, 56, 2, f },
		{ "JoueG", 59, 8, 125, 2, 74, 4, PALETTE.joue },
		{ "JoueD", 93, 8, 125, 2, 74, 4, PALETTE.joue },
		{ "Nez", 77, 6, 126, 2, 74, 4, rgb(255, 143, 171) },
		{ "DentG", 77, 3, 126, 1, 80, 4, PALETTE.blanc },
		{ "DentD", 81, 3, 126, 1, 80, 4, PALETTE.blanc },
		{ "MoustacheG1", 46, 10, 118, 2, 76, 1, poil },
		{ "MoustacheG2", 46, 10, 118, 2, 80, 1, poil },
		{ "MoustacheD1", 104, 10, 118, 2, 76, 1, poil },
		{ "MoustacheD2", 104, 10, 118, 2, 80, 1, poil },
		{ "Carotte", 102, 8, 112, 18, 92, 8, rgb(255, 138, 43) },
		{ "CarotteRaie1", 101, 10, 119, 1, 91, 10, orange },
		{ "CarotteRaie2", 101, 10, 125, 1, 91, 10, orange },
		{ "Fanes", 102, 8, 106, 6, 90, 10, vert },
		{ "Fanes2", 104, 4, 104, 4, 83, 8, vert },
		{ "Fanes3", 100, 4, 106, 4, 85, 6, rgb(130, 210, 90) },
		{ "PatteAvG", 60, 8, 94, 8, 106, 16, w },
		{ "PatteAvD", 97, 8, 116, 8, 94, 8, w },
		{ "CuisseG", 60, 12, 56, 18, 106, 16, w },
		{ "CuisseD", 88, 12, 56, 18, 106, 16, w },
		{ "PiedG", 58, 16, 54, 24, 120, 8, f },
		{ "CoussinetG", 62, 8, 78, 1, 123, 4, r },
		{ "PiedD", 86, 16, 54, 24, 120, 8, f },
		{ "CoussinetD", 90, 8, 78, 1, 123, 4, r },
		{ "Queue", 74, 12, 34, 14, 84, 14, PALETTE.blanc },
	}
	yeux(l, 66, 86, 124, 60)
	ANIMAUX.Lapin = { pc = 70, rang = 2, rarete = "Commun", parties = l }
end

-- 3. Mouton (Peu commun) : un nuage avec une fleur
do
	local laine, face, oreille, patte = rgb(255, 253, 246), rgb(246, 227, 204), rgb(232, 201, 166), rgb(85, 85, 106)
	local ombre, sabot = rgb(240, 236, 226), rgb(55, 55, 70)
	local l = {
		{ "Corps", 42, 76, 32, 76, 62, 44, laine },
		{ "BosseG", 46, 20, 48, 40, 52, 12, laine },
		{ "BosseD", 94, 20, 48, 40, 52, 12, laine },
		{ "BosseHaut", 66, 28, 56, 30, 54, 8, laine },
		{ "BosseArriere", 50, 60, 27, 5, 68, 32, ombre },
		{ "BoucleG", 40, 3, 48, 14, 74, 14, ombre },
		{ "BoucleG2", 40, 3, 78, 12, 88, 10, ombre },
		{ "BoucleD", 117, 3, 58, 14, 72, 14, ombre },
		{ "BoucleD2", 117, 3, 86, 12, 88, 12, ombre },
		{ "Boucle3", 56, 10, 70, 10, 48, 4, laine },
		{ "Boucle4", 98, 10, 60, 10, 48, 4, laine },
		{ "Boucle5", 74, 10, 62, 8, 50, 4, ombre },
		{ "BoucleAvG", 50, 10, 108, 2, 74, 10, ombre },
		{ "BoucleAvD", 100, 10, 108, 2, 80, 10, ombre },
		{ "ToupetBoucle2", 84, 10, 120, 4, 44, 6, laine },
		{ "CilG", 66, 3, 125, 2, 57, 2, PALETTE.noir },
		{ "CilD", 91, 3, 125, 2, 57, 2, PALETTE.noir },
		{ "OreilleGInt", 55, 6, 102, 1, 62, 4, rgb(250, 200, 200) },
		{ "OreilleDInt", 99, 6, 102, 1, 62, 4, rgb(250, 200, 200) },
		{ "Visage", 62, 36, 94, 32, 50, 34, face },
		{ "Toupet", 60, 40, 92, 30, 40, 14, laine },
		{ "ToupetBoucle", 70, 14, 120, 4, 48, 6, laine },
		{ "OreilleG", 52, 12, 90, 12, 60, 8, oreille },
		{ "OreilleD", 96, 12, 90, 12, 60, 8, oreille },
		{ "Fleur", 90, 10, 100, 10, 34, 10, rgb(255, 143, 177) },
		{ "FleurCoeur", 93, 4, 110, 1, 37, 4, rgb(255, 220, 90) },
		{ "FleurFeuille", 85, 6, 102, 5, 42, 3, rgb(93, 187, 63) },
		{ "SourcilG", 67, 10, 125, 2, 54, 2, oreille },
		{ "SourcilD", 83, 10, 125, 2, 54, 2, oreille },
		{ "JoueG", 64, 8, 125, 2, 72, 4, PALETTE.joue },
		{ "JoueD", 88, 8, 125, 2, 72, 4, PALETTE.joue },
		{ "Nez", 77, 6, 126, 2, 74, 4, rgb(201, 142, 122) },
		{ "Bouche", 75, 10, 126, 1, 80, 2, rgb(170, 110, 95) },
		{ "PatteAvG", 54, 8, 90, 8, 104, 20, patte },
		{ "SabotAvG", 53, 10, 89, 10, 124, 4, sabot },
		{ "PatteAvD", 98, 8, 90, 8, 104, 20, patte },
		{ "SabotAvD", 97, 10, 89, 10, 124, 4, sabot },
		{ "PatteArG", 54, 8, 44, 8, 104, 20, patte },
		{ "SabotArG", 53, 10, 43, 10, 124, 4, sabot },
		{ "PatteArD", 98, 8, 44, 8, 104, 20, patte },
		{ "SabotArD", 97, 10, 43, 10, 124, 4, sabot },
		{ "Queue", 76, 8, 26, 10, 70, 16, laine },
	}
	yeux(l, 68, 84, 124, 58)
	ANIMAUX.Mouton = { pc = 70, rang = 3, rarete = "PeuCommun", parties = l }
end

-- 4. Cochon (Peu commun) : bandana et sourire de pirate
do
	local rose, fonce, rouge = rgb(255, 179, 198), rgb(242, 138, 165), rgb(230, 69, 69)
	local clair, sabot, bouche = rgb(255, 214, 224), rgb(150, 80, 105), rgb(150, 60, 90)
	local l = {
		{ "Corps", 50, 60, 32, 66, 74, 38, rose },
		{ "Ventre", 54, 52, 40, 50, 108, 5, clair },
		{ "TacheG", 49, 2, 44, 16, 80, 12, fonce },
		{ "TacheG2", 49, 2, 68, 8, 96, 8, fonce },
		{ "TacheD", 109, 2, 56, 14, 86, 10, fonce },
		{ "TacheD2", 109, 2, 74, 8, 96, 8, fonce },
		{ "TacheDos", 70, 16, 50, 14, 72, 2, fonce },
		{ "CilG", 64, 3, 131, 2, 55, 2, PALETTE.noir },
		{ "CilD", 92, 3, 131, 2, 55, 2, PALETTE.noir },
		{ "GroinReflet", 74, 3, 143, 1, 73, 2, PALETTE.blanc },
		{ "PoisG2", 52, 1, 120, 4, 89, 3, PALETTE.blanc },
		{ "PoisD2", 107, 1, 120, 4, 89, 3, PALETTE.blanc },
		{ "FenteAvG", 58, 2, 95, 1, 125, 3, rgb(110, 55, 80) },
		{ "FenteAvD", 100, 2, 95, 1, 125, 3, rgb(110, 55, 80) },
		{ "QueueBout", 77, 4, 18, 2, 60, 3, fonce },
		{ "Tete", 54, 52, 88, 44, 46, 42, rose },
		{ "Meche1", 74, 6, 112, 8, 40, 6, rose },
		{ "Meche2", 80, 6, 106, 8, 37, 9, rose },
		{ "OreilleG", 54, 12, 94, 12, 40, 12, fonce },
		{ "OreilleGInt", 57, 6, 106, 1, 43, 6, clair },
		{ "OreilleGPli", 54, 12, 102, 8, 50, 4, fonce },
		{ "OreilleD", 94, 12, 94, 12, 40, 12, fonce },
		{ "OreilleDInt", 97, 6, 106, 1, 43, 6, clair },
		{ "OreilleDPli", 94, 12, 102, 8, 50, 4, fonce },
		{ "SourcilG", 65, 10, 131, 2, 52, 2, fonce },
		{ "SourcilD", 85, 10, 131, 2, 52, 2, fonce },
		{ "JoueG", 59, 8, 131, 2, 70, 4, PALETTE.joue },
		{ "JoueD", 93, 8, 131, 2, 70, 4, PALETTE.joue },
		{ "Groin", 69, 22, 132, 10, 70, 14, fonce },
		{ "GroinBord", 71, 18, 142, 1, 72, 10, clair },
		{ "NarineG", 73, 4, 142, 2, 75, 4, rgb(184, 85, 113) },
		{ "NarineD", 83, 4, 142, 2, 75, 4, rgb(184, 85, 113) },
		{ "Sourire", 74, 12, 132, 8, 84, 2, bouche },
		{ "SourireG", 72, 2, 132, 8, 82, 2, bouche },
		{ "SourireD", 86, 2, 132, 8, 82, 2, bouche },
		{ "Bandana", 53, 54, 87, 46, 88, 6, rouge },
		{ "Pois1", 58, 4, 133, 1, 89, 3, PALETTE.blanc },
		{ "Pois2", 98, 4, 133, 1, 89, 3, PALETTE.blanc },
		{ "PoisG", 52, 1, 106, 4, 89, 3, PALETTE.blanc },
		{ "PoisD", 107, 1, 106, 4, 89, 3, PALETTE.blanc },
		{ "Noeud", 77, 6, 133, 4, 92, 5, rouge },
		{ "NoeudG", 70, 7, 132, 4, 91, 7, rouge },
		{ "NoeudD", 83, 7, 132, 4, 91, 7, rouge },
		{ "PatteAvG", 54, 10, 84, 10, 110, 15, rose },
		{ "SabotAvG", 53, 12, 83, 12, 125, 3, sabot },
		{ "PatteAvD", 96, 10, 84, 10, 110, 15, rose },
		{ "SabotAvD", 95, 12, 83, 12, 125, 3, sabot },
		{ "PatteArG", 54, 10, 40, 10, 110, 15, rose },
		{ "SabotArG", 53, 12, 39, 12, 125, 3, sabot },
		{ "PatteArD", 96, 10, 40, 10, 110, 15, rose },
		{ "SabotArD", 95, 12, 39, 12, 125, 3, sabot },
		{ "Queue", 76, 6, 26, 6, 70, 6, fonce },
		{ "Queue2", 80, 5, 22, 4, 65, 6, fonce },
		{ "Queue3", 75, 6, 20, 4, 62, 4, fonce },
	}
	yeux(l, 66, 86, 130, 56)
	ANIMAUX.Cochon = { pc = 72, rang = 4, rarete = "PeuCommun", parties = l }
end

-- 5. Vache (Rare) : on l'entend arriver de loin
do
	local blanc, noir = rgb(255, 255, 255), rgb(43, 43, 51)
	local corne, rose, sabot = rgb(255, 241, 201), rgb(255, 193, 208), rgb(90, 80, 80)
	local l = {
		{ "Corps", 46, 68, 26, 82, 64, 42, blanc },
		{ "TacheG", 44, 4, 38, 22, 70, 16, noir },
		{ "TacheG2", 44, 4, 80, 14, 88, 10, noir },
		{ "TacheD", 112, 4, 78, 16, 84, 12, noir },
		{ "TacheD2", 112, 4, 40, 18, 72, 14, noir },
		{ "TacheGBord", 44, 4, 32, 8, 78, 10, noir },
		{ "TacheGBord2", 44, 4, 60, 6, 74, 8, noir },
		{ "TacheG3", 44, 4, 58, 10, 92, 6, noir },
		{ "TacheDBord", 112, 4, 72, 8, 92, 8, noir },
		{ "TacheDBord2", 112, 4, 56, 6, 76, 8, noir },
		{ "TacheDos", 66, 26, 48, 30, 62, 3, noir },
		{ "Pis", 68, 16, 42, 14, 106, 5, rose },
		{ "PisTetin1", 70, 2, 44, 2, 111, 2, rgb(240, 160, 180) },
		{ "PisTetin2", 80, 2, 44, 2, 111, 2, rgb(240, 160, 180) },
		{ "PisTetin3", 70, 2, 52, 2, 111, 2, rgb(240, 160, 180) },
		{ "PisTetin4", 80, 2, 52, 2, 111, 2, rgb(240, 160, 180) },
		{ "Tete", 54, 52, 100, 42, 32, 42, blanc },
		{ "TacheTete", 56, 14, 142, 1, 32, 8, noir },
		{ "Toupet", 72, 10, 118, 12, 27, 6, rgb(240, 225, 205) },
		{ "Toupet2", 77, 6, 128, 8, 24, 4, rgb(240, 225, 205) },
		{ "Toupet3", 70, 5, 124, 6, 25, 3, rgb(228, 210, 188) },
		{ "CilG", 66, 3, 141, 2, 43, 2, noir },
		{ "CilD", 93, 3, 141, 2, 43, 2, noir },
		{ "CorneG", 52, 8, 106, 6, 24, 12, corne },
		{ "CorneGPointe", 49, 5, 106, 6, 19, 6, corne },
		{ "CorneD", 100, 8, 106, 6, 24, 12, corne },
		{ "CorneDPointe", 106, 5, 106, 6, 19, 6, corne },
		{ "OreilleG", 42, 14, 104, 10, 42, 8, noir },
		{ "OreilleGInt", 44, 8, 114, 1, 44, 4, rose },
		{ "OreilleD", 104, 14, 104, 10, 42, 8, noir },
		{ "OreilleDInt", 108, 8, 114, 1, 44, 4, rose },
		{ "Museau", 62, 36, 140, 12, 58, 16, rose },
		{ "NarineG", 68, 5, 152, 1, 62, 4, rgb(200, 110, 135) },
		{ "NarineD", 85, 5, 152, 1, 62, 4, rgb(200, 110, 135) },
		{ "Bouche", 72, 14, 152, 1, 69, 2, rgb(200, 110, 135) },
		{ "MuseauHaut", 62, 36, 152, 1, 58, 2, rgb(255, 214, 224) },
		{ "MuseauBas", 62, 36, 140, 12, 74, 1, rgb(235, 170, 188) },
		{ "Collier", 56, 48, 100, 40, 76, 5, rgb(47, 111, 228) },
		{ "Cloche", 73, 14, 138, 8, 80, 14, rgb(255, 210, 63), Enum.Material.Metal },
		{ "ClocheBattant", 78, 4, 142, 4, 94, 3, rgb(200, 150, 40), Enum.Material.Metal },
		{ "ClocheReflet", 75, 3, 146, 1, 82, 6, rgb(255, 245, 190), NEON },
		{ "ClocheBord", 72, 16, 137, 10, 92, 2, rgb(225, 175, 45), Enum.Material.Metal },
		{ "CollierBoucle", 60, 6, 140, 1, 76, 5, rgb(255, 210, 63), Enum.Material.Metal },
		{ "PatteAvG", 54, 10, 92, 10, 104, 20, blanc },
		{ "SabotAvG", 53, 12, 91, 12, 124, 4, sabot },
		{ "FenteAvG", 58, 2, 103, 1, 124, 4, rgb(50, 44, 44) },
		{ "PatteAvD", 96, 10, 92, 10, 104, 20, blanc },
		{ "SabotAvD", 95, 12, 91, 12, 124, 4, sabot },
		{ "FenteAvD", 100, 2, 103, 1, 124, 4, rgb(50, 44, 44) },
		{ "PatteArG", 54, 10, 34, 10, 104, 20, blanc },
		{ "SabotArG", 53, 12, 33, 12, 124, 4, sabot },
		{ "PatteArD", 96, 10, 34, 10, 104, 20, blanc },
		{ "SabotArD", 95, 12, 33, 12, 124, 4, sabot },
		{ "Queue", 78, 4, 22, 4, 68, 22, blanc },
		{ "QueueTouffe", 77, 6, 21, 6, 88, 7, noir },
		{ "QueueTouffe2", 76, 8, 20, 8, 92, 4, noir },
		{ "QueueMeche", 79, 2, 20, 2, 94, 4, noir },
	}
	yeux(l, 68, 86, 140, 44)
	ANIMAUX.Vache = { pc = 74, rang = 5, rarete = "Rare", parties = l }
end

-- 6. Âne (Rare) : chapeau de paille, jamais pressé
do
	local gris, clair, paille = rgb(163, 163, 176), rgb(230, 230, 236), rgb(244, 212, 124)
	local fonce, rose, sabot = rgb(85, 85, 106), rgb(240, 200, 210), rgb(70, 65, 75)
	local l = {
		{ "Corps", 50, 60, 26, 74, 68, 38, gris },
		{ "Ventre", 56, 48, 36, 54, 103, 4, clair },
		{ "Cou", 64, 32, 88, 18, 52, 22, gris },
		{ "Cou2", 66, 28, 94, 14, 42, 14, gris },
		{ "CouArriere", 68, 24, 84, 6, 58, 12, gris },
		{ "Gorge", 70, 20, 104, 4, 62, 10, clair },
		{ "Criniere", 76, 8, 88, 6, 34, 38, fonce },
		{ "CriniereMeche1", 75, 10, 86, 4, 38, 6, fonce },
		{ "CriniereMeche2", 75, 10, 86, 4, 52, 6, fonce },
		{ "CriniereMeche3", 75, 10, 86, 4, 66, 6, fonce },
		{ "RaieDos", 77, 6, 40, 50, 66, 2, fonce },
		{ "Toupet", 74, 12, 138, 2, 30, 6, fonce },
		{ "CilG", 66, 3, 137, 2, 39, 2, fonce },
		{ "CilD", 90, 3, 137, 2, 39, 2, fonce },
		{ "MuseauHaut", 64, 32, 148, 1, 56, 2, rgb(245, 245, 250) },
		{ "ChapeauPaille3", 70, 4, 144, 2, 26, 4, paille },
		{ "Tete", 58, 44, 98, 40, 30, 44, gris },
		{ "Museau", 64, 32, 134, 14, 56, 18, clair },
		{ "NarineG", 69, 4, 148, 1, 60, 4, fonce },
		{ "NarineD", 83, 4, 148, 1, 60, 4, fonce },
		{ "Bouche", 72, 12, 148, 1, 68, 2, fonce },
		{ "OreilleG", 56, 10, 110, 10, 2, 24, gris },
		{ "OreilleGInt", 58, 6, 120, 1, 6, 18, rose },
		{ "OreilleGBout", 56, 10, 110, 10, 0, 4, fonce },
		{ "OreilleD", 94, 10, 110, 10, 2, 24, gris },
		{ "OreilleDInt", 96, 6, 120, 1, 6, 18, rose },
		{ "OreilleDBout", 94, 10, 110, 10, 0, 4, fonce },
		{ "SourcilG", 67, 10, 137, 2, 36, 2, rgb(130, 130, 145) },
		{ "SourcilD", 83, 10, 137, 2, 36, 2, rgb(130, 130, 145) },
		{ "ChapeauBord", 48, 64, 92, 52, 24, 6, paille },
		{ "ChapeauHaut", 62, 36, 100, 30, 12, 12, paille },
		{ "ChapeauPaille", 47, 4, 118, 4, 28, 4, paille },
		{ "ChapeauPaille2", 109, 4, 104, 4, 28, 5, paille },
		{ "Ruban", 61, 38, 99, 32, 20, 4, rgb(230, 69, 69) },
		{ "Fleur", 90, 7, 128, 4, 14, 7, rgb(255, 143, 177) },
		{ "FleurCoeur", 92, 3, 132, 1, 16, 3, rgb(255, 220, 90) },
		{ "PatteAvG", 56, 10, 86, 10, 98, 26, gris },
		{ "SabotAvG", 55, 12, 85, 12, 124, 4, sabot },
		{ "FenteAvG", 60, 2, 97, 1, 124, 4, rgb(40, 38, 45) },
		{ "PatteAvD", 94, 10, 86, 10, 98, 26, gris },
		{ "SabotAvD", 93, 12, 85, 12, 124, 4, sabot },
		{ "FenteAvD", 98, 2, 97, 1, 124, 4, rgb(40, 38, 45) },
		{ "PatteArG", 56, 10, 34, 10, 98, 26, gris },
		{ "SabotArG", 55, 12, 33, 12, 124, 4, sabot },
		{ "PatteArD", 94, 10, 34, 10, 98, 26, gris },
		{ "SabotArD", 93, 12, 33, 12, 124, 4, sabot },
		{ "Queue", 78, 4, 22, 4, 70, 22, fonce },
		{ "QueueTouffe", 77, 6, 21, 6, 90, 7, fonce },
		{ "QueueTouffe2", 76, 8, 20, 8, 94, 4, fonce },
	}
	yeux(l, 68, 84, 136, 40)
	ANIMAUX.Ane = { pc = 70, rang = 6, rarete = "Rare", parties = l }
end

-- 7. Cheval (Épique) : crinière d'or tressée
do
	local brun, museau, or_, violet = rgb(176, 106, 48), rgb(138, 81, 36), rgb(255, 211, 77), rgb(139, 63, 217)
	local tresse, sabot, fonce = rgb(225, 170, 40), rgb(70, 45, 30), rgb(90, 50, 20)
	local METAL = Enum.Material.Metal
	local l = {
		{ "Corps", 52, 56, 24, 80, 64, 36, brun },
		{ "Tapis", 50, 60, 52, 30, 60, 18, violet },
		{ "TapisBord", 49, 62, 51, 32, 76, 3, or_ },
		{ "TapisEtoileG", 49, 1, 62, 10, 65, 8, or_ },
		{ "TapisEtoileD", 110, 1, 62, 10, 65, 8, or_ },
		{ "TapisFrangeG1", 49, 1, 55, 2, 79, 3, or_ },
		{ "TapisFrangeG2", 49, 1, 65, 2, 79, 3, or_ },
		{ "TapisFrangeG3", 49, 1, 75, 2, 79, 3, or_ },
		{ "TapisFrangeD1", 110, 1, 55, 2, 79, 3, or_ },
		{ "TapisFrangeD2", 110, 1, 65, 2, 79, 3, or_ },
		{ "TapisFrangeD3", 110, 1, 75, 2, 79, 3, or_ },
		{ "CilG", 64, 3, 142, 2, 21, 2, fonce },
		{ "CilD", 92, 3, 142, 2, 21, 2, fonce },
		{ "FenteAvG", 60, 2, 101, 1, 124, 4, rgb(40, 25, 15) },
		{ "FenteAvD", 98, 2, 101, 1, 124, 4, rgb(40, 25, 15) },
		{ "QueueBout", 77, 8, 15, 8, 100, 4, or_, METAL },
		{ "Poitrail", 64, 32, 104, 8, 58, 10, brun },
		{ "Tete", 60, 40, 100, 44, 12, 30, brun },
		{ "Museau", 64, 32, 134, 20, 34, 18, museau },
		{ "NarineG", 68, 4, 154, 1, 40, 4, fonce },
		{ "NarineD", 84, 4, 154, 1, 40, 4, fonce },
		{ "Bouche", 72, 12, 154, 1, 48, 2, fonce },
		{ "Liste", 76, 8, 143, 2, 18, 14, PALETTE.blanc },
		{ "Toupet", 73, 14, 144, 2, 9, 8, or_, METAL },
		{ "OreilleG", 62, 8, 112, 8, 2, 12, brun },
		{ "OreilleGInt", 64, 4, 120, 1, 4, 8, museau },
		{ "OreilleD", 90, 8, 112, 8, 2, 12, brun },
		{ "OreilleDInt", 92, 4, 120, 1, 4, 8, museau },
		{ "PatteAvG", 56, 10, 90, 10, 96, 22, brun },
		{ "ChaussetteG", 56, 10, 90, 10, 118, 6, PALETTE.blanc },
		{ "SabotAvG", 55, 12, 89, 12, 124, 4, sabot },
		{ "PatteAvD", 94, 10, 90, 10, 96, 22, brun },
		{ "ChaussetteD", 94, 10, 90, 10, 118, 6, PALETTE.blanc },
		{ "SabotAvD", 93, 12, 89, 12, 124, 4, sabot },
		{ "PatteArG", 56, 10, 30, 10, 96, 28, brun },
		{ "SabotArG", 55, 12, 29, 12, 124, 4, sabot },
		{ "PatteArD", 94, 10, 30, 10, 96, 28, brun },
		{ "SabotArD", 93, 12, 29, 12, 124, 4, sabot },
		{ "Queue", 76, 10, 14, 10, 60, 40, or_, METAL },
		{ "QueueTresse1", 75, 12, 12, 4, 68, 6, tresse, METAL },
		{ "QueueTresse2", 75, 12, 12, 4, 82, 6, tresse, METAL },
		{ "QueueRuban", 75, 12, 13, 12, 92, 3, violet },
	}
	yeux(l, 66, 86, 141, 22)
	-- Cou penché (2026-12-09) : de l'épaule au dessous de la tête, plus épais à la base ; crinière et tresses
	-- couchées sur la nuque au lieu d'un mur vertical
	local A, B = { 94, 58 }, { 110, 96 }
	incline(l, "Cou", 66, 28, A, B, 20, 0, nil, nil, brun)
	incline(l, "CouBase", 65, 30, A, B, 26, 0, 0, 18, brun)
	incline(l, "Gorge", 71, 18, A, B, 2, 10.5, 16, 34, museau)
	incline(l, "Criniere", 76, 10, A, B, 8, -12, -2, 62, or_, METAL)
	for i, s0 in { 8, 24, 40 } do
		incline(l, "Tresse" .. i, 75, 12, A, B, 12, -12, s0, s0 + 6, tresse, METAL)
	end
	ANIMAUX.Cheval = { pc = 70, rang = 7, rarete = "Epique", parties = l }
end

-- 8. Cerf (Légendaire) : bois d'or en fleurs
do
	local fauve, or_, rose = rgb(201, 139, 82), rgb(255, 211, 77), rgb(255, 143, 177)
	local creme, sombre, sabot = rgb(245, 222, 185), rgb(150, 95, 50), rgb(74, 46, 22)
	local l = {
		{ "Corps", 54, 52, 28, 74, 70, 32, fauve },
		{ "Ventre", 58, 44, 36, 60, 98, 5, creme },
		{ "PointG1", 53, 1, 46, 4, 76, 4, creme },
		{ "PointG2", 53, 1, 62, 4, 82, 4, creme },
		{ "PointG3", 53, 1, 78, 4, 76, 4, creme },
		{ "PointD1", 106, 1, 50, 4, 78, 4, creme },
		{ "PointD2", 106, 1, 68, 4, 84, 4, creme },
		{ "PointD3", 106, 1, 84, 4, 76, 4, creme },
		{ "PointDos1", 66, 4, 50, 4, 68, 2, creme },
		{ "PointDos2", 88, 4, 62, 4, 68, 2, creme },
		{ "PointDos3", 72, 4, 80, 4, 68, 2, creme },
		{ "Miroir", 68, 24, 27, 1, 74, 14, creme },
		{ "CilG", 64, 3, 139, 2, 39, 2, sombre },
		{ "CilD", 93, 3, 139, 2, 39, 2, sombre },
		{ "NezReflet", 77, 3, 146, 1, 54, 2, rgb(120, 80, 50) },
		{ "FleurG3", 55, 4, 107, 8, 20, 4, rose },
		{ "FleurD3", 101, 4, 107, 8, 20, 4, rose },
		{ "FenteAvG", 61, 2, 99, 1, 124, 4, rgb(40, 25, 10) },
		{ "FenteAvD", 97, 2, 99, 1, 124, 4, rgb(40, 25, 10) },
		{ "Tete", 58, 44, 100, 40, 28, 32, fauve },
		{ "Museau", 68, 24, 136, 6, 52, 8, creme },
		{ "Nez", 75, 10, 138, 8, 52, 8, sabot },
		{ "OreilleG", 44, 14, 96, 10, 34, 8, fauve },
		{ "OreilleGInt", 46, 8, 106, 1, 36, 4, rgb(255, 205, 215) },
		{ "OreilleD", 102, 14, 96, 10, 34, 8, fauve },
		{ "OreilleDInt", 106, 8, 106, 1, 36, 4, rgb(255, 205, 215) },
		{ "SourcilG", 65, 10, 140, 1, 36, 2, sombre },
		{ "SourcilD", 85, 10, 140, 1, 36, 2, sombre },
		{ "BoisG", 58, 6, 108, 6, 0, 30, or_, NEON },
		{ "BoisGBranche", 46, 12, 108, 6, 6, 6, or_, NEON },
		{ "BoisGBranche2", 64, 8, 108, 6, 14, 5, or_, NEON },
		{ "BoisGPointe", 46, 4, 108, 6, -2, 8, or_, NEON },
		{ "BoisD", 96, 6, 108, 6, 0, 30, or_, NEON },
		{ "BoisDBranche", 102, 12, 108, 6, 6, 6, or_, NEON },
		{ "BoisDBranche2", 88, 8, 108, 6, 14, 5, or_, NEON },
		{ "BoisDPointe", 110, 4, 108, 6, -2, 8, or_, NEON },
		{ "FleurG", 44, 6, 108, 6, 0, 6, rose },
		{ "FleurG2", 64, 5, 108, 6, 9, 5, rgb(255, 240, 140) },
		{ "FleurD", 110, 6, 108, 6, 0, 6, rose },
		{ "FleurD2", 91, 5, 108, 6, 9, 5, rgb(255, 240, 140) },
		{ "PatteAvG", 58, 8, 90, 8, 98, 26, fauve },
		{ "SabotAvG", 57, 10, 89, 10, 124, 4, sabot },
		{ "PatteAvD", 94, 8, 90, 8, 98, 26, fauve },
		{ "SabotAvD", 93, 10, 89, 10, 124, 4, sabot },
		{ "PatteArG", 58, 8, 36, 8, 98, 26, fauve },
		{ "SabotArG", 57, 10, 35, 10, 124, 4, sabot },
		{ "PatteArD", 94, 8, 36, 8, 98, 26, fauve },
		{ "SabotArD", 93, 10, 35, 10, 124, 4, sabot },
		{ "Queue", 77, 6, 24, 4, 70, 8, creme },
	}
	yeux(l, 66, 86, 138, 40, 12)
	-- Cou penché (2026-12-09), plus fin que celui du cheval, gorge crème
	local A, B = { 92, 50 }, { 108, 84 }
	incline(l, "Cou", 69, 22, A, B, 16, 0, nil, nil, fauve)
	incline(l, "CouBase", 67, 26, A, B, 22, 0, 0, 14, fauve)
	incline(l, "Gorge", 74, 12, A, B, 2, 8.5, 12, 26, creme)
	ANIMAUX.Cerf = { pc = 66, rang = 8, rarete = "Legendaire", parties = l }
end

-- 9. Lapin cornu (Secret) : fait de ciel étoilé
do
	local nuit, pied, bleu, cyan = rgb(28, 29, 58), rgb(46, 47, 90), rgb(110, 123, 255), rgb(110, 231, 255)
	local l = {
		{ "Corps", 58, 44, 46, 48, 86, 30, nuit },
		{ "Tete", 54, 52, 80, 46, 48, 42, nuit },
		{ "OreilleG", 62, 12, 88, 12, 10, 42, nuit },
		{ "OreilleGInt", 66, 4, 99, 2, 16, 30, bleu, NEON },
		{ "OreilleD", 86, 12, 88, 12, 10, 42, nuit },
		{ "OreilleDInt", 90, 4, 99, 2, 16, 30, bleu, NEON },
		{ "BoisG", 56, 4, 108, 4, 28, 22, cyan, NEON },
		{ "BoisGBranche", 46, 12, 108, 4, 28, 4, cyan, NEON },
		{ "BoisD", 100, 4, 108, 4, 28, 22, cyan, NEON },
		{ "BoisDBranche", 102, 12, 108, 4, 28, 4, cyan, NEON },
		{ "BoisGBranche2", 60, 6, 108, 4, 38, 3, cyan, NEON },
		{ "BoisDBranche2", 94, 6, 108, 4, 38, 3, cyan, NEON },
		{ "OreilleGBout", 64, 8, 89, 10, 8, 2, nuit },
		{ "OreilleDBout", 88, 8, 89, 10, 8, 2, nuit },
		{ "TouffeJoueG", 52, 3, 104, 10, 78, 6, nuit },
		{ "TouffeJoueD", 105, 3, 104, 10, 78, 6, nuit },
		{ "Etoile9", 66, 2, 93, 2, 94, 2, PALETTE.blanc, NEON },
		{ "Etoile10", 84, 2, 45, 2, 98, 2, cyan, NEON },
		{ "QueueEtincelle", 78, 4, 32, 2, 88, 4, PALETTE.blanc, NEON },
		{ "OrteilG1", 60, 3, 78, 1, 120, 2, bleu, NEON },
		{ "OrteilG2", 67, 3, 78, 1, 120, 2, bleu, NEON },
		{ "OrteilD1", 88, 3, 78, 1, 120, 2, bleu, NEON },
		{ "OrteilD2", 95, 3, 78, 1, 120, 2, bleu, NEON },
		{ "JoueG", 59, 8, 125, 2, 74, 4, rgb(185, 140, 240) },
		{ "JoueD", 93, 8, 125, 2, 74, 4, rgb(185, 140, 240) },
		{ "Lune", 77, 6, 126, 1, 50, 6, rgb(255, 230, 120), NEON },
		{ "LuneCreux", 79, 4, 127, 1, 49, 5, nuit },
		{ "Nez", 77, 6, 126, 2, 74, 4, bleu },
		{ "MoustacheG1", 46, 10, 118, 2, 76, 1, cyan, NEON },
		{ "MoustacheG2", 46, 10, 118, 2, 80, 1, cyan, NEON },
		{ "MoustacheD1", 104, 10, 118, 2, 76, 1, cyan, NEON },
		{ "MoustacheD2", 104, 10, 118, 2, 80, 1, cyan, NEON },
		{ "Nebuleuse", 57, 1, 56, 26, 90, 18, rgb(60, 45, 120) },
		{ "NebuleuseD", 102, 1, 52, 22, 92, 14, rgb(60, 45, 120) },
		{ "Etoile1", 60, 2, 125, 2, 52, 2, PALETTE.blanc, NEON },
		{ "Etoile2", 90, 2, 93, 2, 102, 2, PALETTE.blanc, NEON },
		{ "Etoile3", 56, 1, 62, 2, 94, 2, PALETTE.blanc, NEON },
		{ "Etoile4", 56, 1, 76, 2, 102, 2, cyan, NEON },
		{ "Etoile5", 103, 1, 58, 2, 98, 2, PALETTE.blanc, NEON },
		{ "Etoile6", 53, 1, 100, 2, 58, 2, cyan, NEON },
		{ "Etoile7", 106, 1, 110, 2, 66, 2, PALETTE.blanc, NEON },
		{ "Etoile8", 70, 2, 60, 2, 85, 1, PALETTE.blanc, NEON },
		{ "CuisseG", 60, 12, 56, 18, 106, 16, nuit },
		{ "CuisseD", 88, 12, 56, 18, 106, 16, nuit },
		{ "PiedG", 58, 16, 54, 24, 120, 8, pied },
		{ "CoussinetG", 62, 8, 78, 1, 123, 4, bleu, NEON },
		{ "PiedD", 86, 16, 54, 24, 120, 8, pied },
		{ "CoussinetD", 90, 8, 78, 1, 123, 4, bleu, NEON },
		{ "Queue", 74, 12, 34, 14, 84, 14, cyan, NEON },
	}
	yeux(l, 66, 86, 124, 60, 10, rgb(110, 231, 255))
	ANIMAUX.LapinCornu = { pc = 70, rang = 0, rarete = "Secret", parties = l }
end

-- Construction
local function construire(id, a, arrondir)
	local m = Instance.new("Model")
	m.Name = id
	local haut = math.huge
	for _, p in a.parties do
		haut = math.min(haut, p[6])
	end
	S = HAUTEUR_RANG[a.rang] / (128 - haut)
	local corps
	for _, p in a.parties do
		local part = partie(m, a.pc, p, arrondir)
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
	return m
end

local ORDRE = { "Poussin", "Lapin", "Mouton", "Cochon", "Vache", "Ane", "Cheval", "Cerf", "LapinCornu" }
local bilan = {}

if VITRINE then
	-- Trois rangées, loin de la map : après en taille normale, puis avant et après en Colossal (× 3)
	local ORIGINE = Vector3.new(0, 0, 3000)
	local vieille = workspace:FindFirstChild("VitrineAnimaux")
	if vieille then
		vieille:Destroy()
	end
	local vitrine = Instance.new("Folder")
	vitrine.Name = "VitrineAnimaux"
	local sol = Instance.new("Part")
	sol.Name = "Sol"
	sol.Anchored = true
	sol.Size = Vector3.new(440, 1, 300)
	sol.CFrame = CFrame.new(ORIGINE + Vector3.new(0, -0.5, 100))
	sol.Color = Color3.fromRGB(124, 196, 90)
	sol.TopSurface = Enum.SurfaceType.Studs
	sol.Parent = vitrine
	local RANGEES = {
		{ nom = "ApresNormal", arrondir = true, echelle = 1, z = 0, pas = 16 },
		{ nom = "AvantColossal", arrondir = false, echelle = 3, z = 90, pas = 44 },
		{ nom = "ApresColossal", arrondir = true, echelle = 3, z = 200, pas = 44 },
	}
	for _, rg in RANGEES do
		local dossier = Instance.new("Folder")
		dossier.Name = rg.nom
		dossier.Parent = vitrine
		for i, id in ORDRE do
			local m = construire(id, ANIMAUX[id], rg.arrondir)
			m:ScaleTo(rg.echelle)
			-- Ils regardent vers -Z : on les voit de face depuis le côté -Z de chaque rangée
			m:PivotTo(CFrame.new(ORIGINE + Vector3.new((i - 5) * rg.pas, 0, rg.z)))
			m.Parent = dossier
			if rg.nom == "ApresNormal" then
				table.insert(bilan, id .. "=" .. #m:GetChildren())
			end
		end
	end
	vitrine.Parent = workspace
	return "Vitrine construite (Parts après arrondi) : " .. table.concat(bilan, ", ")
end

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
for id, a in ANIMAUX do
	local ancien = dossier:FindFirstChild(id)
	if ancien then
		ancien:Destroy()
	end
	local m = construire(id, a, ARRONDIR)
	m.Parent = dossier
	table.insert(bilan, id .. "=" .. #m:GetChildren())
end
table.sort(bilan)
return table.concat(bilan, ", ")
