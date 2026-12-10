--!nocheck
-- ATTENTION (D-47, 2026-12-10) : les supports au sol (rocher, bûche, feuille, branche, eau, neige…) ont été retirés à la main
-- dans Assets.Animaux. Relancer ce plan les remettrait : les enlever d'abord ici (voir Registre des modèles).
-- T-604 (partie animaux) : construit les 9 animaux de la zone 5 (Forêt) dans ReplicatedStorage.Assets.Animaux.
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 5 seulement.
--
-- Style réaliste (demande de Loucas, 2026-12-04) : vraies proportions et vraies couleurs, en cubes à studs,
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

-- 1. Écureuil (Commun) : assis, une noisette entre les pattes
do
	local C = { roux = "#C8642A", fonce = "#9A4A1E", clair = "#E07A3A", creme = "#F3E4C9", touffe = "#6E3416" }
	C.nez, C.oreille, C.noisette, C.cupule, C.griffe, C.poil = "#3A2620", "#D98C6A", "#B07A3C", "#6B4A24", "#4A3020", "#2A2A2A"
	local l = {
		{ "Corps", 66, 28, 50, 30, 98, 22, C.roux },
		{ "Poitrail", 68, 24, 76, 14, 88, 26, C.roux },
		{ "Ventre", 72, 16, 89, 2, 92, 22, C.creme },
		{ "Tete", 68, 24, 82, 22, 66, 22, C.roux },
		{ "Machoire", 70, 20, 96, 9, 80, 9, C.creme },
		{ "Museau", 74, 12, 103, 6, 74, 9, C.roux },
		{ "Nez", 77, 6, 108, 2, 74, 3, C.nez },
		{ "MoustacheG", 68, 6, 107, 1, 77, 1, C.poil },
		{ "MoustacheD", 86, 6, 107, 1, 77, 1, C.poil },
		{ "OreilleG", 69, 6, 88, 5, 58, 8, C.roux },
		{ "OreilleGTouffe", 69, 6, 88, 5, 52, 6, C.touffe },
		{ "OreilleGInt", 70, 4, 93, 1, 60, 5, C.oreille },
		{ "OreilleD", 85, 6, 88, 5, 58, 8, C.roux },
		{ "OreilleDTouffe", 85, 6, 88, 5, 52, 6, C.touffe },
		{ "OreilleDInt", 86, 4, 93, 1, 60, 5, C.oreille },
		{ "BrasG", 70, 6, 88, 8, 92, 8, C.roux },
		{ "BrasD", 84, 6, 88, 8, 92, 8, C.roux },
		{ "MainG", 71, 6, 96, 6, 96, 5, C.fonce },
		{ "MainD", 83, 6, 96, 6, 96, 5, C.fonce },
		{ "Noisette", 76, 8, 97, 8, 94, 9, C.noisette },
		{ "Cupule", 75, 10, 96, 10, 91, 3, C.cupule },
		{ "CuisseG", 64, 8, 56, 22, 104, 16, C.roux },
		{ "CuisseD", 88, 8, 56, 22, 104, 16, C.roux },
		{ "PiedG", 64, 8, 62, 24, 120, 8, C.fonce },
		{ "PiedD", 88, 8, 62, 24, 120, 8, C.fonce },
		{ "GriffeG", 64, 8, 86, 2, 125, 3, C.griffe },
		{ "GriffeD", 88, 8, 86, 2, 125, 3, C.griffe },
		{ "Queue1", 70, 20, 36, 16, 100, 20, C.roux },
		{ "Queue2", 69, 22, 30, 16, 76, 26, C.roux },
		{ "Queue3", 70, 20, 34, 18, 56, 22, C.roux },
		{ "Queue4", 72, 16, 48, 12, 50, 12, C.roux },
		{ "QueueBord", 69, 22, 29, 2, 80, 20, C.fonce },
		{ "QueueReflet", 71, 18, 36, 14, 55, 2, C.clair },
		{ "QueuePoils", 73, 14, 50, 10, 49, 2, C.clair },
	}
	yeux(l, 67, 87, 105, 70, 6)
	ANIMAUX.Ecureuil = { rang = 1, rarete = "Commun", nom = "Écureuil", phrase = "Une noisette de côté pour l'hiver", parties = l }
end

-- 2. Hérisson (Commun) : une feuille d'automne restée piquée sur le dos
do
	local C = { pique = "#6B5440", pointe = "#B8A58A", visage = "#C9AE8C", nez = "#1E1A18", pied = "#8A6E58" }
	C.feuille, C.nervure, C.tige = "#E0892A", "#B5561A", "#7A4A22"
	local l = {
		{ "Corps", 58, 44, 40, 52, 96, 24, C.pique },
		{ "Dome", 62, 36, 44, 44, 86, 10, C.pique },
		{ "DomeHaut", 68, 24, 50, 32, 80, 6, C.pique },
		{ "Frange", 62, 36, 86, 6, 90, 8, C.pique },
		{ "Pointe1", 61, 4, 50, 4, 85, 3, C.pointe },
		{ "Pointe2", 92, 4, 62, 4, 85, 3, C.pointe },
		{ "Pointe3", 74, 4, 58, 4, 79, 3, C.pointe },
		{ "Pointe4", 84, 4, 72, 4, 79, 3, C.pointe },
		{ "Pointe5", 57, 1, 56, 4, 102, 3, C.pointe },
		{ "Pointe6", 57, 1, 76, 4, 108, 3, C.pointe },
		{ "Pointe7", 102, 1, 50, 4, 106, 3, C.pointe },
		{ "Pointe8", 102, 1, 70, 4, 100, 3, C.pointe },
		{ "Pointe9", 66, 4, 87, 1, 92, 3, C.pointe },
		{ "Pointe10", 90, 4, 87, 1, 92, 3, C.pointe },
		{ "Tete", 66, 28, 88, 16, 98, 20, C.visage },
		{ "Museau", 72, 16, 104, 8, 104, 10, C.visage },
		{ "Nez", 76, 8, 112, 4, 104, 6, C.nez },
		{ "OreilleG", 64, 6, 92, 4, 94, 5, C.visage },
		{ "OreilleD", 90, 6, 92, 4, 94, 5, C.visage },
		{ "PiedAvG", 64, 8, 90, 8, 120, 8, C.pied },
		{ "PiedAvD", 88, 8, 90, 8, 120, 8, C.pied },
		{ "PiedArG", 62, 8, 44, 8, 120, 8, C.pied },
		{ "PiedArD", 90, 8, 44, 8, 120, 8, C.pied },
		{ "Feuille", 72, 14, 58, 14, 77, 3, C.feuille },
		{ "FeuilleNervure", 78, 2, 56, 18, 76, 1, C.nervure },
		{ "FeuilleTige", 78, 2, 52, 4, 76, 2, C.tige },
		{ "FeuillePointe", 75, 8, 72, 4, 78, 2, C.feuille },
	}
	yeux(l, 65, 89, 105, 100, 6)
	ANIMAUX.Herisson = { rang = 2, rarete = "Commun", nom = "Hérisson", phrase = "Une feuille d'automne piquée sur le dos", parties = l }
end

-- 3. Blaireau (Peu commun) : masque rayé, une fraise des bois dans la gueule
do
	local C = { gris = "#8C8A86", clair = "#B5B0A8", noir = "#1F1D1C", blanc = "#F1EFEA", nez = "#151313", griffe = "#D8D2C6" }
	C.oeil, C.fraise, C.graine, C.feuille = "#5A3420", "#D9302E", "#F5D35A", "#3F8A2E"
	local l = {
		{ "Corps", 56, 48, 26, 74, 86, 24, C.gris },
		{ "Dos", 60, 40, 30, 66, 82, 4, C.gris },
		{ "Dessous", 58, 44, 30, 66, 110, 8, C.noir },
		{ "Poil1", 64, 4, 40, 4, 81, 1, C.clair },
		{ "Poil2", 90, 4, 56, 4, 81, 1, C.clair },
		{ "Poil3", 74, 4, 74, 4, 81, 1, C.clair },
		{ "Poil4", 55, 1, 50, 4, 94, 4, C.clair },
		{ "Poil5", 104, 1, 70, 4, 92, 4, C.clair },
		{ "PatteAvG", 58, 12, 82, 12, 116, 12, C.noir },
		{ "PatteAvD", 90, 12, 82, 12, 116, 12, C.noir },
		{ "PatteArG", 58, 12, 32, 12, 116, 12, C.noir },
		{ "PatteArD", 90, 12, 32, 12, 116, 12, C.noir },
		{ "GriffeAvG", 58, 12, 94, 2, 125, 3, C.griffe },
		{ "GriffeAvD", 90, 12, 94, 2, 125, 3, C.griffe },
		{ "Tete", 62, 36, 96, 18, 78, 26, C.blanc },
		{ "Museau", 68, 24, 114, 10, 86, 14, C.blanc },
		{ "MuseauBout", 72, 16, 124, 6, 90, 10, C.blanc },
		{ "Nez", 74, 12, 130, 2, 90, 5, C.nez },
		{ "BandeG", 63, 12, 95, 20, 77, 22, C.noir },
		{ "BandeD", 85, 12, 95, 20, 77, 22, C.noir },
		{ "MuseauBandeG", 69, 6, 113, 12, 85, 8, C.noir },
		{ "MuseauBandeD", 85, 6, 113, 12, 85, 8, C.noir },
		{ "OreilleG", 62, 8, 98, 6, 72, 7, C.noir },
		{ "OreilleGBord", 62, 8, 98, 6, 70, 2, C.blanc },
		{ "OreilleD", 90, 8, 98, 6, 72, 7, C.noir },
		{ "OreilleDBord", 90, 8, 98, 6, 70, 2, C.blanc },
		{ "Queue", 74, 12, 18, 10, 90, 10, C.gris },
		{ "QueueBout", 76, 8, 14, 6, 92, 8, C.clair },
		{ "Fraise", 76, 8, 127, 8, 98, 9, C.fraise },
		{ "FraiseGraine1", 78, 2, 135, 1, 100, 2, C.graine },
		{ "FraiseGraine2", 82, 2, 135, 1, 104, 2, C.graine },
		{ "FraiseFeuille", 75, 10, 126, 6, 96, 3, C.feuille },
	}
	yeux(l, 63, 91, 116, 86, 6, C.oeil)
	ANIMAUX.Blaireau = { rang = 3, rarete = "PeuCommun", nom = "Blaireau", phrase = "Le masque rayé du gardien des terriers", parties = l }
end

-- 4. Renard roux (Peu commun) : un brin de fougère derrière l'oreille
do
	local C = { roux = "#D9682A", fonce = "#B24F1C", blanc = "#F6EEE4", noir = "#2A201C", nez = "#1A1412" }
	C.fougere, C.fougereC = "#4E9A34", "#7CC04E"
	local l = {
		{ "Corps", 64, 32, 36, 62, 76, 26, C.roux },
		{ "Dos", 66, 28, 42, 50, 74, 2, C.fonce },
		{ "Poitrail", 70, 20, 97, 3, 80, 20, C.blanc },
		{ "Cou", 68, 24, 90, 14, 62, 26, C.roux },
		{ "Tete", 64, 32, 98, 22, 46, 24, C.roux },
		{ "JoueG", 63, 10, 104, 17, 62, 10, C.blanc },
		{ "JoueD", 87, 10, 104, 17, 62, 10, C.blanc },
		{ "Museau", 72, 16, 120, 16, 58, 8, C.roux },
		{ "MuseauBas", 72, 16, 120, 15, 66, 4, C.blanc },
		{ "Nez", 76, 8, 136, 3, 57, 5, C.nez },
		{ "OreilleG", 64, 12, 104, 6, 34, 12, C.roux },
		{ "OreilleGPointe", 66, 6, 105, 4, 26, 8, C.noir },
		{ "OreilleGInt", 66, 8, 110, 1, 36, 10, C.blanc },
		{ "OreilleD", 84, 12, 104, 6, 34, 12, C.roux },
		{ "OreilleDPointe", 88, 6, 105, 4, 26, 8, C.noir },
		{ "OreilleDInt", 86, 8, 110, 1, 36, 10, C.blanc },
		{ "CuisseArG", 63, 10, 38, 14, 90, 14, C.roux },
		{ "CuisseArD", 87, 10, 38, 14, 90, 14, C.roux },
		{ "PatteAvG", 66, 8, 86, 8, 102, 16, C.roux },
		{ "ChaussetteAvG", 66, 8, 86, 8, 118, 10, C.noir },
		{ "PatteAvD", 86, 8, 86, 8, 102, 16, C.roux },
		{ "ChaussetteAvD", 86, 8, 86, 8, 118, 10, C.noir },
		{ "PatteArG", 66, 8, 42, 8, 102, 16, C.roux },
		{ "ChaussetteArG", 66, 8, 42, 8, 118, 10, C.noir },
		{ "PatteArD", 86, 8, 42, 8, 102, 16, C.roux },
		{ "ChaussetteArD", 86, 8, 42, 8, 118, 10, C.noir },
		{ "Queue1", 70, 20, 18, 20, 82, 18, C.roux },
		{ "Queue2", 69, 22, 8, 14, 92, 20, C.roux },
		{ "QueueBout", 71, 18, 0, 10, 98, 16, C.blanc },
		{ "FougereTige", 60, 2, 104, 2, 36, 16, C.fougere },
		{ "FougereFeuille1", 56, 4, 103, 4, 38, 3, C.fougereC },
		{ "FougereFeuille2", 56, 4, 103, 4, 44, 3, C.fougereC },
		{ "FougereFeuille3", 57, 3, 103, 4, 50, 3, C.fougereC },
		{ "FougereBout", 59, 4, 103, 4, 33, 3, C.fougereC },
	}
	yeux(l, 65, 89, 121, 52, 6)
	ANIMAUX.RenardRoux = { rang = 4, rarete = "PeuCommun", nom = "Renard roux", phrase = "Un brin de fougère derrière l'oreille", parties = l }
end

-- 5. Hibou grand-duc (Rare) : perché sur sa souche moussue
do
	local C = { brun = "#8A6440", fonce = "#5E4128", beige = "#D9B98A", raie = "#4A3220", disque = "#C9925A" }
	C.orange, C.pupille, C.bec, C.serre, C.bois, C.cerne, C.mousse = "#F08A1E", "#141210", "#2E2A26", "#3A3330", "#6E4E30", "#A8835A", "#5E9A3A"
	local l = {
		{ "Buche", 56, 48, 50, 40, 112, 16, C.bois },
		{ "BucheDessus", 58, 44, 52, 36, 110, 2, C.cerne },
		{ "Mousse", 54, 16, 60, 20, 108, 6, C.mousse },
		{ "Corps", 62, 36, 56, 30, 60, 50, C.brun },
		{ "Ventre", 68, 24, 85, 2, 70, 38, C.beige },
		{ "VentreRaie1", 72, 4, 87, 1, 76, 2, C.raie },
		{ "VentreRaie2", 84, 4, 87, 1, 80, 2, C.raie },
		{ "VentreRaie3", 77, 4, 87, 1, 88, 2, C.raie },
		{ "VentreRaie4", 70, 4, 87, 1, 96, 2, C.raie },
		{ "VentreRaie5", 86, 4, 87, 1, 98, 2, C.raie },
		{ "Tete", 62, 36, 58, 30, 30, 30, C.brun },
		{ "BordDisqueG", 64, 4, 87, 2, 34, 26, C.raie },
		{ "BordDisqueD", 92, 4, 87, 2, 34, 26, C.raie },
		{ "Disque", 66, 28, 88, 3, 36, 22, C.disque },
		{ "OeilG", 68, 10, 90, 2, 40, 10, C.orange },
		{ "PupilleG", 71, 5, 92, 1, 43, 5, C.pupille },
		{ "RefletG", 71, 2, 93, 1, 43, 2, "#FFFFFF", NEON },
		{ "OeilD", 82, 10, 90, 2, 40, 10, C.orange },
		{ "PupilleD", 84, 5, 92, 1, 43, 5, C.pupille },
		{ "RefletD", 84, 2, 93, 1, 43, 2, "#FFFFFF", NEON },
		{ "Bec", 77, 6, 90, 4, 50, 8, C.bec },
		{ "AigretteG", 62, 8, 66, 10, 20, 10, C.fonce },
		{ "AigretteGPointe", 60, 6, 68, 6, 14, 6, C.fonce },
		{ "AigretteD", 90, 8, 66, 10, 20, 10, C.fonce },
		{ "AigretteDPointe", 94, 6, 68, 6, 14, 6, C.fonce },
		{ "AileG", 58, 6, 58, 26, 62, 42, C.fonce },
		{ "AileD", 96, 6, 58, 26, 62, 42, C.fonce },
		{ "AileGRaie1", 57, 1, 62, 20, 74, 2, C.beige },
		{ "AileGRaie2", 57, 1, 62, 20, 86, 2, C.beige },
		{ "AileDRaie1", 102, 1, 62, 20, 74, 2, C.beige },
		{ "AileDRaie2", 102, 1, 62, 20, 86, 2, C.beige },
		{ "Queue", 70, 20, 48, 10, 100, 14, C.fonce },
		{ "PatteG", 66, 10, 80, 10, 104, 6, C.beige },
		{ "PatteD", 84, 10, 80, 10, 104, 6, C.beige },
		{ "SerreG", 66, 10, 86, 6, 108, 3, C.serre },
		{ "SerreD", 84, 10, 86, 6, 108, 3, C.serre },
		{ "Tache1", 70, 4, 62, 4, 29, 1, C.raie },
		{ "Tache2", 84, 4, 74, 4, 29, 1, C.raie },
		{ "Tache3", 61, 1, 64, 4, 40, 4, C.raie },
		{ "Tache4", 98, 1, 76, 4, 46, 4, C.raie },
	}
	ANIMAUX.HibouGrandDuc = { rang = 5, rarete = "Rare", nom = "Hibou grand-duc", phrase = "Ses aigrettes écoutent toute la forêt", parties = l }
end

-- 6. Sanglier (Rare) : défenses blanches, crinière hérissée, éclaboussures de boue
do
	local C = { brun = "#5A4232", fonce = "#3E2C22", crete = "#2A1E18", groin = "#8A6A5A", defense = "#F2EDE0" }
	C.sabot, C.boue = "#2A2220", "#7A5A3A"
	local l = {
		{ "Corps", 54, 52, 30, 70, 66, 46, C.brun },
		{ "Epaules", 56, 48, 70, 30, 58, 8, C.brun },
		{ "Crete1", 74, 12, 72, 28, 52, 6, C.crete },
		{ "Crete2", 74, 12, 36, 34, 61, 5, C.crete },
		{ "Tete", 60, 40, 98, 22, 62, 34, C.brun },
		{ "JoueG", 58, 6, 100, 16, 82, 14, C.fonce },
		{ "JoueD", 96, 6, 100, 16, 82, 14, C.fonce },
		{ "Groin", 68, 24, 120, 14, 74, 18, C.brun },
		{ "GroinBout", 70, 20, 134, 4, 76, 14, C.groin },
		{ "NarineG", 73, 4, 138, 1, 82, 4, C.fonce },
		{ "NarineD", 83, 4, 138, 1, 82, 4, C.fonce },
		{ "DefenseG", 64, 4, 128, 4, 80, 10, C.defense },
		{ "DefenseGPointe", 64, 4, 130, 4, 74, 6, C.defense },
		{ "DefenseD", 92, 4, 128, 4, 80, 10, C.defense },
		{ "DefenseDPointe", 92, 4, 130, 4, 74, 6, C.defense },
		{ "OreilleG", 60, 10, 100, 6, 52, 12, C.fonce },
		{ "OreilleD", 90, 10, 100, 6, 52, 12, C.fonce },
		{ "PatteAvG", 60, 12, 84, 12, 112, 12, C.fonce },
		{ "SabotAvG", 60, 12, 84, 12, 124, 4, C.sabot },
		{ "PatteAvD", 88, 12, 84, 12, 112, 12, C.fonce },
		{ "SabotAvD", 88, 12, 84, 12, 124, 4, C.sabot },
		{ "PatteArG", 60, 12, 34, 12, 112, 12, C.fonce },
		{ "SabotArG", 60, 12, 34, 12, 124, 4, C.sabot },
		{ "PatteArD", 88, 12, 34, 12, 112, 12, C.fonce },
		{ "SabotArD", 88, 12, 34, 12, 124, 4, C.sabot },
		{ "Queue", 78, 4, 24, 6, 70, 14, C.fonce },
		{ "QueueTouffe", 77, 6, 24, 6, 84, 6, C.crete },
		{ "Poil1", 53, 1, 44, 4, 76, 6, C.fonce },
		{ "Poil2", 53, 1, 74, 4, 70, 6, C.fonce },
		{ "Poil3", 106, 1, 60, 4, 74, 6, C.fonce },
		{ "BoueG1", 53, 1, 40, 12, 98, 10, C.boue },
		{ "BoueG2", 53, 1, 62, 8, 104, 6, C.boue },
		{ "BoueD1", 106, 1, 50, 14, 100, 8, C.boue },
		{ "BoueDos", 64, 10, 50, 10, 65, 1, C.boue },
		{ "BouePatteG", 59, 14, 83, 14, 118, 3, C.boue },
		{ "BouePatteD", 87, 14, 83, 14, 118, 3, C.boue },
	}
	yeux(l, 62, 93, 121, 70, 5)
	ANIMAUX.Sanglier = { rang = 6, rarete = "Rare", nom = "Sanglier", phrase = "Défenses blanches et poil hérissé", parties = l }
end

-- 7. Lynx (Épique) : pinceaux noirs aux oreilles, un papillon bleu posé sur l'une d'elles
do
	local C = { fauve = "#C9A274", clair = "#E2C9A2", tache = "#7A5A3A", blanc = "#F4EEE4", noir = "#221C18", nez = "#C77A6A" }
	C.oeil, C.papillon, C.papillonN = "#3A3018", "#4A8FE0", "#1E2A44"
	local l = {
		{ "Corps", 62, 36, 36, 60, 72, 30, C.fauve },
		{ "Poitrail", 68, 24, 95, 3, 80, 22, C.blanc },
		{ "Cou", 66, 28, 88, 14, 64, 16, C.fauve },
		{ "Tete", 62, 36, 96, 24, 52, 28, C.fauve },
		{ "CollG", 58, 8, 100, 16, 68, 20, C.clair },
		{ "CollD", 94, 8, 100, 16, 68, 20, C.clair },
		{ "CollRaieG", 57, 1, 104, 10, 76, 2, C.noir },
		{ "CollRaieD", 102, 1, 104, 10, 76, 2, C.noir },
		{ "Menton", 66, 28, 108, 13, 80, 8, C.blanc },
		{ "Museau", 70, 20, 120, 8, 66, 14, C.blanc },
		{ "Nez", 76, 8, 128, 2, 66, 5, C.nez },
		{ "Bouche", 79, 2, 128, 1, 71, 4, C.noir },
		{ "OreilleG", 64, 10, 102, 6, 40, 12, C.fauve },
		{ "OreilleGInt", 66, 6, 108, 1, 42, 9, C.blanc },
		{ "PinceauG", 66, 4, 103, 4, 30, 10, C.noir },
		{ "OreilleD", 86, 10, 102, 6, 40, 12, C.fauve },
		{ "OreilleDInt", 88, 6, 108, 1, 42, 9, C.blanc },
		{ "PinceauD", 90, 4, 103, 4, 30, 10, C.noir },
		{ "TacheG1", 61, 1, 44, 6, 80, 6, C.tache },
		{ "TacheG2", 61, 1, 60, 6, 90, 6, C.tache },
		{ "TacheG3", 61, 1, 76, 6, 78, 6, C.tache },
		{ "TacheD1", 98, 1, 50, 6, 84, 6, C.tache },
		{ "TacheD2", 98, 1, 68, 6, 92, 6, C.tache },
		{ "TacheD3", 98, 1, 84, 6, 80, 6, C.tache },
		{ "TacheDos", 74, 6, 54, 6, 71, 1, C.tache },
		{ "TacheFront", 77, 6, 104, 4, 51, 1, C.tache },
		{ "PatteAvG", 64, 10, 84, 10, 102, 20, C.fauve },
		{ "PiedAvG", 63, 12, 83, 13, 122, 6, C.clair },
		{ "PatteAvD", 86, 10, 84, 10, 102, 20, C.fauve },
		{ "PiedAvD", 85, 12, 83, 13, 122, 6, C.clair },
		{ "CuisseArG", 61, 12, 38, 18, 86, 20, C.fauve },
		{ "CuisseArD", 87, 12, 38, 18, 86, 20, C.fauve },
		{ "PatteArG", 64, 10, 40, 10, 102, 20, C.fauve },
		{ "PiedArG", 63, 12, 39, 13, 122, 6, C.clair },
		{ "PatteArD", 86, 10, 40, 10, 102, 20, C.fauve },
		{ "PiedArD", 85, 12, 39, 13, 122, 6, C.clair },
		{ "Queue", 76, 8, 26, 10, 74, 10, C.fauve },
		{ "QueueBout", 76, 8, 22, 4, 74, 10, C.noir },
		{ "PapillonCorps", 102, 2, 103, 4, 33, 9, C.papillonN },
		{ "PapillonAileHG", 96, 6, 104, 2, 34, 6, C.papillon },
		{ "PapillonAileHD", 104, 6, 104, 2, 34, 6, C.papillon },
		{ "PapillonAileBG", 97, 5, 104, 2, 40, 4, C.papillon },
		{ "PapillonAileBD", 104, 5, 104, 2, 40, 4, C.papillon },
	}
	yeux(l, 65, 89, 121, 58, 7, C.oeil)
	ANIMAUX.Lynx = { rang = 7, rarete = "Epique", nom = "Lynx", phrase = "Les pinceaux noirs au bout des oreilles", parties = l }
end

-- 8. Ours brun (Mythique) : le roi de la forêt, un rayon de miel entre les pattes
do
	local C = { brun = "#6E4A2E", fonce = "#4E3420", clair = "#8E6844", nez = "#1E1614", griffe = "#3A3028" }
	C.miel, C.mielC, C.cire = "#F2A81E", "#FFD25A", "#E8B23A"
	local l = {
		{ "Corps", 48, 64, 22, 96, 58, 46, C.brun },
		{ "Bosse", 54, 52, 82, 32, 48, 10, C.brun },
		{ "Croupe", 52, 56, 24, 34, 54, 4, C.brun },
		{ "Tete", 56, 48, 112, 26, 50, 38, C.brun },
		{ "Museau", 68, 24, 138, 12, 68, 18, C.clair },
		{ "Nez", 74, 12, 150, 3, 68, 7, C.nez },
		{ "Bouche", 79, 2, 150, 1, 77, 5, C.fonce },
		{ "OreilleG", 56, 12, 118, 8, 40, 10, C.brun },
		{ "OreilleGInt", 58, 8, 126, 1, 42, 7, C.fonce },
		{ "OreilleD", 92, 12, 118, 8, 40, 10, C.brun },
		{ "OreilleDInt", 94, 8, 126, 1, 42, 7, C.fonce },
		{ "PatteAvG", 52, 18, 98, 18, 104, 20, C.fonce },
		{ "PiedAvG", 51, 20, 97, 22, 124, 4, C.fonce },
		{ "GriffesAvG", 52, 18, 119, 2, 125, 3, C.griffe },
		{ "PatteAvD", 90, 18, 98, 18, 104, 20, C.fonce },
		{ "PiedAvD", 89, 20, 97, 22, 124, 4, C.fonce },
		{ "GriffesAvD", 90, 18, 119, 2, 125, 3, C.griffe },
		{ "PatteArG", 52, 18, 26, 18, 104, 20, C.fonce },
		{ "PiedArG", 51, 20, 25, 22, 124, 4, C.fonce },
		{ "PatteArD", 90, 18, 26, 18, 104, 20, C.fonce },
		{ "PiedArD", 89, 20, 25, 22, 124, 4, C.fonce },
		{ "Queue", 74, 12, 16, 8, 66, 10, C.brun },
		{ "Poil1", 47, 1, 40, 6, 70, 8, C.fonce },
		{ "Poil2", 47, 1, 70, 6, 82, 8, C.fonce },
		{ "Poil3", 112, 1, 50, 6, 76, 8, C.fonce },
		{ "Poil4", 112, 1, 86, 6, 66, 8, C.fonce },
		{ "PoilBosse", 66, 8, 92, 8, 47, 1, C.clair },
		{ "Rayon", 66, 28, 120, 12, 116, 12, C.cire },
		{ "Alveole1", 69, 5, 132, 1, 118, 4, C.mielC },
		{ "Alveole2", 77, 5, 132, 1, 118, 4, C.mielC },
		{ "Alveole3", 85, 5, 132, 1, 118, 4, C.mielC },
		{ "Alveole4", 73, 5, 132, 1, 123, 4, C.mielC },
		{ "Alveole5", 81, 5, 132, 1, 123, 4, C.mielC },
		{ "MielCoule", 70, 4, 124, 4, 115, 1, C.miel },
		{ "MielMenton", 78, 6, 149, 2, 86, 3, C.miel },
		{ "GoutteMiel", 80, 3, 149, 3, 89, 5, C.miel },
	}
	yeux(l, 61, 93, 139, 60, 7)
	ANIMAUX.OursBrun = { rang = 8, rarete = "Mythique", nom = "Ours brun", phrase = "Le roi de la forêt, le museau plein de miel", parties = l }
end

-- 9. Cerf blanc (Secret) : la légende des forêts, des lucioles dans les bois
do
	local C = { blanc = "#F4F2EC", ombre = "#E2DDD2", bois = "#E9DCC0", boisF = "#CDBB98", nez = "#C9A6A0", rose = "#F0C8C8" }
	C.sabot, C.luciole, C.etoile = "#8A7E72", "#D8FF7A", "#BFF6FF"
	local l = {
		{ "Corps", 64, 32, 36, 64, 62, 28, C.blanc },
		{ "VentreOmbre", 63, 34, 44, 50, 87, 4, C.ombre },
		{ "Poitrail", 68, 24, 99, 3, 66, 22, C.ombre },
		{ "Queue", 76, 8, 30, 6, 62, 10, C.blanc },
		{ "Tete", 66, 28, 100, 22, 24, 20, C.blanc },
		{ "Museau", 72, 16, 122, 12, 32, 12, C.blanc },
		{ "Nez", 75, 10, 134, 2, 32, 6, C.nez },
		{ "OreilleG", 56, 10, 104, 4, 24, 6, C.blanc },
		{ "OreilleGInt", 57, 8, 108, 1, 25, 4, C.rose },
		{ "OreilleD", 94, 10, 104, 4, 24, 6, C.blanc },
		{ "OreilleDInt", 95, 8, 108, 1, 25, 4, C.rose },
		{ "BoisG1", 68, 4, 106, 4, 12, 12, C.bois },
		{ "BoisG2", 60, 10, 106, 4, 8, 4, C.bois },
		{ "BoisG3", 58, 4, 106, 4, 0, 8, C.bois },
		{ "AndouillerG", 68, 4, 110, 8, 14, 3, C.boisF },
		{ "BoisD1", 88, 4, 106, 4, 12, 12, C.bois },
		{ "BoisD2", 90, 10, 106, 4, 8, 4, C.bois },
		{ "BoisD3", 98, 4, 106, 4, 0, 8, C.bois },
		{ "AndouillerD", 88, 4, 110, 8, 14, 3, C.boisF },
		{ "Luciole1", 52, 3, 110, 3, 4, 3, C.luciole, NEON },
		{ "Luciole2", 105, 3, 100, 3, 10, 3, C.luciole, NEON },
		{ "Luciole3", 62, 3, 96, 3, 18, 3, C.luciole, NEON },
		{ "Luciole4", 100, 3, 116, 3, 0, 3, C.luciole, NEON },
		{ "PatteAvG", 68, 6, 90, 6, 90, 32, C.blanc },
		{ "SabotAvG", 68, 6, 90, 7, 122, 6, C.sabot },
		{ "PatteAvD", 86, 6, 90, 6, 90, 32, C.blanc },
		{ "SabotAvD", 86, 6, 90, 7, 122, 6, C.sabot },
		{ "CuisseArG", 63, 8, 40, 14, 80, 20, C.blanc },
		{ "CuisseArD", 89, 8, 40, 14, 80, 20, C.blanc },
		{ "PatteArG", 68, 6, 42, 6, 90, 32, C.blanc },
		{ "SabotArG", 68, 6, 42, 7, 122, 6, C.sabot },
		{ "PatteArD", 86, 6, 42, 6, 90, 32, C.blanc },
		{ "SabotArD", 86, 6, 42, 7, 122, 6, C.sabot },
		{ "Etoile1", 63, 1, 60, 2, 70, 2, C.etoile, NEON },
		{ "Etoile2", 96, 1, 70, 2, 76, 2, C.etoile, NEON },
	}
	yeux(l, 65, 89, 123, 28, 6)
	-- Cou penché (demande de KHALDI, 2026-12-09) : de l'épaule au dessous de la tête au lieu d'une colonne de cubes
	local A, B = { 92, 62 }, { 107, 92 }
	incline(l, "Cou", 70, 20, A, B, 14, 0, nil, nil, C.blanc)
	incline(l, "CouBase", 69, 22, A, B, 18, 0, 0, 10, C.blanc)
	incline(l, "Etoile3", 68, 3, A, B, 2, 0, 16, 18, C.etoile, NEON)
	ANIMAUX.CerfBlanc = { rang = 0, rarete = "Secret", nom = "Cerf blanc", phrase = "Le gardien blanc des légendes de la forêt", parties = l }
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
	m:SetAttribute("Zone", 5)
	m:SetAttribute("Rang", a.rang)
	m:SetAttribute("Rarete", a.rarete)
	m.Parent = dossier
	table.insert(bilan, id .. "=" .. #a.parties)
end
table.sort(bilan)
return table.concat(bilan, ", ")
