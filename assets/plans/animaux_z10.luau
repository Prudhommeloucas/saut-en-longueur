--!nocheck
-- ATTENTION (D-47, 2026-12-10) : les supports au sol (rocher, bûche, feuille, branche, eau, neige…) ont été retirés à la main
-- dans Assets.Animaux. Relancer ce plan les remettrait : les enlever d'abord ici (voir Registre des modèles).
-- T-609 (partie animaux) : construit les 9 animaux de la zone 10 (Montagne) dans ReplicatedStorage.Assets.Animaux.
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 10 seulement.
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

-- 1. Marmotte (Commun) : un edelweiss entre les pattes
do
	local C = { brun = "#8A6A48", clair = "#C8AA80", fonce = "#5A4230", nez = "#2A2018", museau = "#B89A78" }
	C.tige, C.fleur, C.coeur = "#6A8A4A", "#F4F2EA", "#E8D060"
	local l = {
		{ "Corps", 64, 26, 58, 22, 72, 44, C.brun },
		{ "Ventre", 69, 16, 79, 2, 78, 34, C.clair },
		{ "Tete", 65, 24, 60, 24, 50, 24, C.brun },
		{ "Museau", 70, 14, 84, 6, 60, 10, C.museau },
		{ "Nez", 74, 6, 90, 1, 60, 4, C.nez },
		{ "OreilleG", 64, 4, 68, 5, 50, 5, C.fonce },
		{ "OreilleD", 85, 4, 68, 5, 50, 5, C.fonce },
		{ "BrasG", 66, 6, 76, 8, 82, 14, C.brun },
		{ "MainG", 66, 6, 82, 5, 94, 4, C.fonce },
		{ "BrasD", 82, 6, 76, 8, 82, 14, C.brun },
		{ "MainD", 82, 6, 82, 5, 94, 4, C.fonce },
		{ "EdelweissTige", 76, 2, 84, 2, 90, 10, C.tige },
		{ "EdelweissFleur", 72, 10, 83, 4, 86, 4, C.fleur },
		{ "EdelweissCoeur", 75, 4, 87, 1, 87, 2, C.coeur },
		{ "CuisseG", 62, 8, 58, 18, 102, 16, C.brun },
		{ "PiedG", 62, 8, 64, 18, 118, 10, C.fonce },
		{ "CuisseD", 84, 8, 58, 18, 102, 16, C.brun },
		{ "PiedD", 84, 8, 64, 18, 118, 10, C.fonce },
		{ "Queue", 74, 6, 46, 12, 108, 8, C.fonce },
	}
	yeux(l, 66, 83, 85, 56, 5)
	ANIMAUX.Marmotte =
		{ rang = 1, rarete = "Commun", nom = "Marmotte", phrase = "Un edelweiss entre les pattes", parties = l }
end

-- 2. Lagopède (Commun) : quelques myrtilles dans la neige
do
	local C = {
		blanc = "#F4F4F2",
		ombre = "#DCDCDA",
		noir = "#1E1E22",
		rouge = "#D8302E",
		bec = "#2A2A2A",
		neige = "#F8FAFF",
	}
	C.baie, C.feuille = "#3A4AA0", "#4A8A3A"
	local l = {
		{ "Neige", 54, 52, 40, 60, 124, 4, C.neige },
		{ "Corps", 66, 28, 50, 34, 86, 36, C.blanc },
		{ "Dos", 68, 24, 52, 28, 83, 4, C.blanc },
		{ "Tete", 70, 20, 76, 18, 66, 22, C.blanc },
		{ "Bec", 77, 6, 94, 4, 76, 4, C.bec },
		{ "CaronculeG", 69, 6, 86, 6, 70, 2, C.rouge },
		{ "CaronculeD", 85, 6, 86, 6, 70, 2, C.rouge },
		{ "Queue", 72, 16, 44, 8, 92, 12, C.blanc },
		{ "QueueNoir", 72, 16, 43, 2, 98, 6, C.noir },
		{ "AileG", 65, 2, 54, 26, 92, 22, C.ombre },
		{ "AileD", 93, 2, 54, 26, 92, 22, C.ombre },
		{ "PiedG", 72, 6, 76, 6, 122, 2, C.ombre },
		{ "PiedD", 82, 6, 76, 6, 122, 2, C.ombre },
		{ "Baie1", 98, 4, 80, 4, 120, 4, C.baie },
		{ "Baie2", 103, 4, 78, 4, 120, 4, C.baie },
		{ "BaieFeuille", 100, 6, 82, 4, 118, 2, C.feuille },
	}
	yeux(l, 69, 86, 95, 73, 5)
	ANIMAUX.Lagopede =
		{ rang = 2, rarete = "Commun", nom = "Lagopède", phrase = "Quelques myrtilles dans la neige", parties = l }
end

-- 3. Chamois (Peu commun) : un flocon posé sur la corne
do
	local C = {
		brun = "#6A4A32",
		fonce = "#2A2220",
		blanc = "#F0E8DA",
		corne = "#1E1A18",
		nez = "#2A2020",
		flocon = "#E8F4FF",
	}
	local l = {
		{ "Corps", 66, 28, 40, 52, 72, 26, C.brun },
		{ "Ventre", 65, 30, 46, 40, 94, 5, C.fonce },
		{ "BandeDos", 76, 8, 42, 48, 71, 1, C.fonce },
		{ "Cou", 71, 18, 84, 14, 54, 24, C.brun },
		{ "Tete", 70, 20, 92, 18, 40, 18, C.blanc },
		{ "Museau", 73, 14, 110, 8, 48, 10, C.blanc },
		{ "Nez", 75, 10, 118, 2, 48, 4, C.nez },
		{ "BandeG", 69, 1, 94, 16, 46, 4, C.fonce },
		{ "BandeD", 90, 1, 94, 16, 46, 4, C.fonce },
		{ "BandeFaceG", 74, 3, 110, 1, 44, 10, C.fonce },
		{ "BandeFaceD", 83, 3, 110, 1, 44, 10, C.fonce },
		{ "CorneG", 73, 3, 96, 3, 28, 12, C.corne },
		{ "CorneGCrochet", 73, 3, 93, 3, 26, 4, C.corne },
		{ "CorneD", 84, 3, 96, 3, 28, 12, C.corne },
		{ "CorneDCrochet", 84, 3, 93, 3, 26, 4, C.corne },
		{ "Flocon", 86, 4, 95, 4, 24, 4, C.flocon },
		{ "OreilleG", 64, 8, 96, 4, 38, 5, C.brun },
		{ "OreilleD", 88, 8, 96, 4, 38, 5, C.brun },
		{ "PatteAvG", 69, 6, 84, 6, 98, 24, C.fonce },
		{ "SabotAvG", 69, 6, 84, 7, 122, 6, C.corne },
		{ "PatteAvD", 85, 6, 84, 6, 98, 24, C.fonce },
		{ "SabotAvD", 85, 6, 84, 7, 122, 6, C.corne },
		{ "CuisseArG", 65, 8, 42, 14, 80, 18, C.brun },
		{ "CuisseArD", 87, 8, 42, 14, 80, 18, C.brun },
		{ "PatteArG", 69, 6, 44, 6, 98, 24, C.fonce },
		{ "SabotArG", 69, 6, 44, 7, 122, 6, C.corne },
		{ "PatteArD", 85, 6, 44, 6, 98, 24, C.fonce },
		{ "SabotArD", 85, 6, 44, 7, 122, 6, C.corne },
		{ "Queue", 77, 6, 37, 4, 74, 8, C.fonce },
	}
	yeux(l, 68, 87, 111, 44, 5)
	ANIMAUX.Chamois =
		{ rang = 3, rarete = "PeuCommun", nom = "Chamois", phrase = "Un flocon posé sur la corne", parties = l }
end

-- 4. Bouquetin (Peu commun) : les plus grandes cornes de la montagne
do
	local C = {
		gris = "#8A7E6E",
		fonce = "#5A5046",
		ventre = "#C8BCA8",
		corne = "#9A8A70",
		ride = "#7A6A54",
		sabot = "#2A2420",
	}
	C.barbe, C.rocher, C.rocherC = "#4A4238", "#8A8A8A", "#A8A8A8"
	local l = {
		{ "Rocher", 54, 52, 32, 70, 122, 6, C.rocher },
		{ "RocherHaut", 58, 44, 36, 62, 121, 1, C.rocherC },
		{ "Corps", 64, 32, 36, 58, 70, 30, C.gris },
		{ "Ventre", 63, 34, 44, 44, 96, 5, C.ventre },
		{ "Cou", 68, 24, 88, 14, 56, 24, C.gris },
		{ "Tete", 69, 22, 96, 20, 44, 20, C.gris },
		{ "Museau", 72, 16, 116, 8, 50, 12, C.fonce },
		{ "Barbe", 74, 12, 110, 8, 64, 10, C.barbe },
		{ "CorneG1", 70, 5, 98, 6, 26, 18, C.corne },
		{ "CorneG2", 70, 5, 90, 8, 16, 12, C.corne },
		{ "CorneG3", 70, 5, 80, 10, 14, 8, C.corne },
		{ "CorneG4", 70, 5, 72, 8, 20, 8, C.corne },
		{ "CorneGRide1", 69, 1, 99, 4, 30, 2, C.ride },
		{ "CorneGRide2", 69, 1, 92, 4, 20, 2, C.ride },
		{ "CorneGRide3", 69, 1, 82, 4, 16, 2, C.ride },
		{ "CorneD1", 85, 5, 98, 6, 26, 18, C.corne },
		{ "CorneD2", 85, 5, 90, 8, 16, 12, C.corne },
		{ "CorneD3", 85, 5, 80, 10, 14, 8, C.corne },
		{ "CorneD4", 85, 5, 72, 8, 20, 8, C.corne },
		{ "CorneDRide1", 90, 1, 99, 4, 30, 2, C.ride },
		{ "CorneDRide2", 90, 1, 92, 4, 20, 2, C.ride },
		{ "CorneDRide3", 90, 1, 82, 4, 16, 2, C.ride },
		{ "OreilleG", 63, 6, 100, 4, 50, 4, C.gris },
		{ "OreilleD", 91, 6, 100, 4, 50, 4, C.gris },
		{ "PatteAvG", 66, 8, 84, 8, 100, 16, C.gris },
		{ "SabotAvG", 66, 8, 84, 9, 116, 6, C.sabot },
		{ "PatteAvD", 86, 8, 84, 8, 100, 16, C.gris },
		{ "SabotAvD", 86, 8, 84, 9, 116, 6, C.sabot },
		{ "PatteArG", 66, 8, 40, 8, 100, 16, C.gris },
		{ "SabotArG", 66, 8, 40, 9, 116, 6, C.sabot },
		{ "PatteArD", 86, 8, 40, 8, 100, 16, C.gris },
		{ "SabotArD", 86, 8, 40, 9, 116, 6, C.sabot },
		{ "Queue", 77, 6, 32, 4, 72, 8, C.fonce },
	}
	yeux(l, 68, 86, 117, 48, 5)
	ANIMAUX.Bouquetin = {
		rang = 4,
		rarete = "PeuCommun",
		nom = "Bouquetin",
		phrase = "Les plus grandes cornes de la montagne",
		parties = l,
	}
end

-- 5. Gypaète barbu (Rare) : le grand barbu des falaises
do
	local C = {
		orange = "#E8904A",
		clair = "#F2B070",
		gris = "#4A4A52",
		grisC = "#6A6A72",
		noir = "#1E1E22",
		bec = "#8A8A8A",
	}
	C.rouge, C.rocher, C.rocherC = "#D8302E", "#8A8A8A", "#A8A8A8"
	local l = {
		{ "Rocher", 58, 44, 44, 44, 112, 16, C.rocher },
		{ "RocherHaut", 62, 36, 48, 36, 110, 2, C.rocherC },
		{ "Corps", 68, 24, 52, 26, 60, 50, C.orange },
		{ "AileG", 64, 4, 46, 34, 58, 46, C.gris },
		{ "AileGBord", 63, 1, 50, 28, 70, 30, C.grisC },
		{ "AileD", 92, 4, 46, 34, 58, 46, C.gris },
		{ "AileDBord", 96, 1, 50, 28, 70, 30, C.grisC },
		{ "Queue", 72, 16, 34, 14, 90, 24, C.gris },
		{ "Tete", 70, 20, 64, 22, 40, 22, C.clair },
		{ "AnneauG", 68, 7, 81, 5, 46, 7, C.rouge },
		{ "AnneauD", 86, 7, 81, 5, 46, 7, C.rouge },
		{ "MasqueG", 69, 2, 72, 14, 53, 4, C.noir },
		{ "MasqueD", 89, 2, 72, 14, 53, 4, C.noir },
		{ "Bec", 74, 12, 86, 12, 48, 8, C.bec },
		{ "BecCrochet", 75, 10, 96, 3, 52, 6, C.bec },
		{ "Barbe", 76, 8, 84, 6, 56, 6, C.noir },
		{ "SerreG", 72, 5, 72, 6, 108, 3, C.grisC },
		{ "SerreD", 83, 5, 72, 6, 108, 3, C.grisC },
	}
	yeux(l, 69, 86, 87, 47, 5)
	ANIMAUX.GypaeteBarbu =
		{ rang = 5, rarete = "Rare", nom = "Gypaète barbu", phrase = "Le grand barbu des falaises", parties = l }
end

-- 6. Lynx boréal (Rare) : pelage d'hiver et neige sur le dos
do
	local C = {
		fauve = "#B8A890",
		clair = "#DCD2C0",
		tache = "#6A5E4E",
		blanc = "#F4F0EA",
		noir = "#221C18",
		nez = "#C08A80",
	}
	C.oeil, C.neige = "#3A3018", "#F8FAFF"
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
		{ "NeigeDos1", 68, 14, 46, 16, 70, 2, C.neige },
		{ "NeigeDos2", 80, 10, 70, 12, 70, 2, C.neige },
		{ "NeigeTete", 70, 12, 100, 10, 50, 2, C.neige },
	}
	yeux(l, 65, 89, 121, 58, 7, C.oeil)
	ANIMAUX.LynxBoreal =
		{ rang = 6, rarete = "Rare", nom = "Lynx boréal", phrase = "Pelage d'hiver et neige sur le dos", parties = l }
end

-- 7. Ours noir (Épique) : une pomme de pin entre les pattes
do
	local C = {
		noir = "#1E1C1E",
		fonce = "#141214",
		museau = "#B8946A",
		nez = "#0E0C0E",
		griffe = "#3A3030",
		blanc = "#E8E0D0",
	}
	C.pomme, C.ecaille = "#8A5A30", "#6A4220"
	C.poil, C.chanfrein = "#2C282A", "#C8A47A"
	local l = {
		{ "Corps", 48, 64, 22, 96, 58, 46, C.noir },
		{ "Bosse", 54, 52, 82, 32, 48, 10, C.noir },
		{ "Croupe", 52, 56, 24, 34, 54, 4, C.noir },
		{ "TachePoitrail", 72, 16, 118, 1, 70, 10, C.blanc },
		{ "TachePoitrailBas", 75, 10, 118, 1, 80, 4, C.blanc },
		{ "PoilBosse1", 58, 12, 96, 10, 46, 2, C.poil },
		{ "PoilBosse2", 86, 12, 88, 12, 46, 2, C.poil },
		{ "PoilBosse3", 70, 18, 104, 8, 46, 2, C.poil },
		{ "PoilFlancG", 47, 2, 50, 34, 66, 4, C.poil },
		{ "PoilFlancG2", 47, 2, 72, 24, 78, 3, C.poil },
		{ "PoilFlancD", 111, 2, 40, 34, 68, 4, C.poil },
		{ "PoilFlancD2", 111, 2, 64, 26, 80, 3, C.poil },
		{ "Tete", 56, 48, 112, 26, 50, 38, C.noir },
		{ "Museau", 68, 24, 138, 12, 68, 18, C.museau },
		{ "Nez", 74, 12, 150, 3, 68, 7, C.nez },
		{ "Bouche", 79, 2, 150, 1, 77, 5, C.fonce },
		{ "BoucheG", 74, 5, 150, 1, 81, 1, C.fonce },
		{ "BoucheD", 81, 5, 150, 1, 81, 1, C.fonce },
		{ "MuseauHaut", 70, 20, 138, 10, 66, 2, C.chanfrein },
		{ "NarineG", 75, 3, 153, 1, 70, 2, C.fonce },
		{ "NarineD", 82, 3, 153, 1, 70, 2, C.fonce },
		{ "ArcadeG", 60, 9, 138, 2, 57, 3, C.noir },
		{ "ArcadeD", 92, 9, 138, 2, 57, 3, C.noir },
		{ "Front", 66, 28, 116, 20, 48, 2, C.poil },
		{ "OreilleG", 56, 12, 118, 8, 40, 10, C.noir },
		{ "OreilleGInt", 58, 8, 126, 1, 42, 7, C.museau },
		{ "OreilleD", 92, 12, 118, 8, 40, 10, C.noir },
		{ "OreilleGHaut", 58, 8, 119, 6, 38, 2, C.noir },
		{ "OreilleDHaut", 94, 8, 119, 6, 38, 2, C.noir },
		{ "OreilleDInt", 94, 8, 126, 1, 42, 7, C.museau },
		{ "PatteAvG", 52, 18, 98, 18, 104, 20, C.fonce },
		{ "PiedAvG", 51, 20, 97, 22, 124, 4, C.fonce },
		{ "GriffeAvG1", 53, 2, 119, 2, 125, 3, C.griffe },
		{ "GriffeAvG2", 57, 2, 119, 2, 125, 3, C.griffe },
		{ "GriffeAvG3", 62, 2, 119, 2, 125, 3, C.griffe },
		{ "GriffeAvG4", 67, 2, 119, 2, 125, 3, C.griffe },
		{ "PatteAvD", 90, 18, 98, 18, 104, 20, C.fonce },
		{ "PiedAvD", 89, 20, 97, 22, 124, 4, C.fonce },
		{ "GriffeAvD1", 91, 2, 119, 2, 125, 3, C.griffe },
		{ "GriffeAvD2", 95, 2, 119, 2, 125, 3, C.griffe },
		{ "GriffeAvD3", 100, 2, 119, 2, 125, 3, C.griffe },
		{ "GriffeAvD4", 105, 2, 119, 2, 125, 3, C.griffe },
		{ "PatteArG", 52, 18, 26, 18, 104, 20, C.fonce },
		{ "PiedArG", 51, 20, 25, 22, 124, 4, C.fonce },
		{ "GriffeArG1", 54, 2, 47, 2, 125, 3, C.griffe },
		{ "GriffeArG2", 60, 2, 47, 2, 125, 3, C.griffe },
		{ "GriffeArG3", 66, 2, 47, 2, 125, 3, C.griffe },
		{ "PatteArD", 90, 18, 26, 18, 104, 20, C.fonce },
		{ "PiedArD", 89, 20, 25, 22, 124, 4, C.fonce },
		{ "GriffeArD1", 92, 2, 47, 2, 125, 3, C.griffe },
		{ "GriffeArD2", 98, 2, 47, 2, 125, 3, C.griffe },
		{ "GriffeArD3", 104, 2, 47, 2, 125, 3, C.griffe },
		{ "Queue", 74, 12, 16, 8, 66, 10, C.noir },
		{ "QueueBout", 76, 8, 14, 4, 68, 6, C.poil },
		{ "PommeDePin", 72, 12, 122, 10, 116, 12, C.pomme },
		{ "PommeEcaille1", 71, 14, 124, 6, 119, 2, C.ecaille },
		{ "PommeEcaille2", 71, 14, 124, 6, 124, 2, C.ecaille },
		{ "PommeBout", 75, 6, 124, 4, 114, 2, C.ecaille },
		{ "PommeEcaille3", 73, 10, 131, 2, 118, 8, C.ecaille },
	}
	yeux(l, 61, 93, 139, 60, 7)
	ANIMAUX.OursNoir =
		{ rang = 7, rarete = "Epique", nom = "Ours noir", phrase = "Une pomme de pin entre les pattes", parties = l }
end

-- 8. Léopard des neiges (Mythique) : une longue queue pour garder chaud
do
	local C = {
		pale = "#D8D8D0",
		clair = "#F4F4EE",
		rosette = "#4A4A50",
		centre = "#A8A8A8",
		nez = "#C8A0A0",
		neige = "#F8FAFF",
	}
	C.oeil, C.flocon = "#6A8A8A", "#FFFFFF"
	local l = {
		{ "Neige", 54, 52, 26, 80, 126, 2, C.neige },
		{ "Corps", 66, 28, 30, 64, 74, 24, C.pale },
		{ "Ventre", 65, 30, 36, 52, 95, 4, C.clair },
		{ "Poitrail", 70, 20, 93, 3, 80, 18, C.clair },
		{ "Cou", 69, 22, 86, 14, 64, 18, C.pale },
		{ "Tete", 66, 28, 96, 22, 52, 24, C.pale },
		{ "Museau", 72, 16, 118, 8, 62, 12, C.clair },
		{ "Nez", 76, 8, 126, 2, 62, 5, C.nez },
		{ "Bouche", 79, 2, 126, 1, 67, 4, C.rosette },
		{ "OreilleG", 66, 8, 100, 5, 46, 7, C.pale },
		{ "OreilleGInt", 67, 6, 105, 1, 47, 5, C.clair },
		{ "OreilleD", 86, 8, 100, 5, 46, 7, C.pale },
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
		{ "PatteAvG", 67, 8, 84, 8, 98, 28, C.pale },
		{ "PatteAvD", 85, 8, 84, 8, 98, 28, C.pale },
		{ "CuisseArG", 64, 10, 32, 16, 82, 18, C.pale },
		{ "CuisseArD", 86, 10, 32, 16, 82, 18, C.pale },
		{ "PatteArG", 67, 8, 34, 8, 98, 28, C.pale },
		{ "PatteArD", 85, 8, 34, 8, 98, 28, C.pale },
		{ "Queue1", 76, 8, 14, 16, 78, 8, C.pale },
		{ "Queue2", 76, 8, 6, 8, 80, 24, C.pale },
		{ "QueueBout", 76, 8, 2, 10, 100, 8, C.rosette },
		{ "Flocon1", 70, 4, 56, 4, 72, 2, C.flocon },
		{ "Flocon2", 84, 4, 70, 4, 72, 2, C.flocon },
	}
	yeux(l, 67, 88, 119, 56, 6, C.oeil)
	ANIMAUX.LeopardDesNeiges = {
		rang = 8,
		rarete = "Mythique",
		nom = "Léopard des neiges",
		phrase = "Une longue queue pour garder chaud",
		parties = l,
	}
end

-- 9. Loup argenté (Secret) : la légende argentée des sommets, sous un croissant de lune
do
	local C = {
		argent = "#C8CCD4",
		clair = "#EEF0F4",
		fonce = "#8A90A0",
		nez = "#2A2A30",
		oeil = "#6EE7FF",
		lune = "#FFF4C0",
	}
	C.etoile = "#BFF6FF"
	local l = {
		{ "Corps", 64, 32, 36, 62, 76, 26, C.argent },
		{ "Dos", 66, 28, 42, 50, 74, 2, C.fonce },
		{ "Poitrail", 70, 20, 97, 3, 80, 20, C.clair },
		{ "Cou", 68, 24, 90, 14, 62, 26, C.argent },
		{ "Tete", 64, 32, 98, 22, 46, 24, C.argent },
		{ "JoueG", 63, 10, 104, 17, 62, 10, C.clair },
		{ "JoueD", 87, 10, 104, 17, 62, 10, C.clair },
		{ "Museau", 72, 16, 120, 16, 58, 8, C.argent },
		{ "MuseauBas", 72, 16, 120, 15, 66, 4, C.clair },
		{ "Nez", 76, 8, 136, 3, 57, 5, C.nez },
		{ "OeilG", 65, 6, 115, 6, 52, 6, C.oeil, NEON },
		{ "OeilD", 89, 6, 115, 6, 52, 6, C.oeil, NEON },
		{ "OreilleG", 64, 12, 104, 6, 32, 14, C.argent },
		{ "OreilleGInt", 66, 8, 110, 1, 36, 10, C.clair },
		{ "OreilleD", 84, 12, 104, 6, 32, 14, C.argent },
		{ "OreilleDInt", 86, 8, 110, 1, 36, 10, C.clair },
		{ "CuisseArG", 63, 10, 38, 14, 90, 14, C.argent },
		{ "CuisseArD", 87, 10, 38, 14, 90, 14, C.argent },
		{ "PatteAvG", 66, 8, 86, 8, 102, 20, C.argent },
		{ "PiedAvG", 66, 8, 86, 9, 122, 6, C.fonce },
		{ "PatteAvD", 86, 8, 86, 8, 102, 20, C.argent },
		{ "PiedAvD", 86, 8, 86, 9, 122, 6, C.fonce },
		{ "PatteArG", 66, 8, 42, 8, 102, 20, C.argent },
		{ "PiedArG", 66, 8, 42, 9, 122, 6, C.fonce },
		{ "PatteArD", 86, 8, 42, 8, 102, 20, C.argent },
		{ "PiedArD", 86, 8, 42, 9, 122, 6, C.fonce },
		{ "Queue1", 70, 20, 18, 20, 84, 16, C.argent },
		{ "Queue2", 71, 18, 8, 14, 94, 18, C.fonce },
		{ "QueueBout", 72, 16, 2, 8, 102, 14, C.clair },
		{ "Lune1", 100, 4, 100, 4, 8, 18, C.lune, NEON },
		{ "Lune2", 104, 4, 100, 4, 6, 4, C.lune, NEON },
		{ "Lune3", 104, 4, 100, 4, 24, 4, C.lune, NEON },
		{ "Etoile1", 63, 1, 50, 2, 82, 2, C.etoile, NEON },
		{ "Etoile2", 96, 1, 70, 2, 86, 2, C.etoile, NEON },
		{ "Etoile3", 116, 2, 96, 2, 16, 2, C.etoile, NEON },
	}
	ANIMAUX.LoupArgente = {
		rang = 0,
		rarete = "Secret",
		nom = "Loup argenté",
		phrase = "La légende argentée des sommets",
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
	m:SetAttribute("Zone", 10)
	m:SetAttribute("Rang", a.rang)
	m:SetAttribute("Rarete", a.rarete)
	m.Parent = dossier
	table.insert(bilan, id .. "=" .. #a.parties)
end
table.sort(bilan)
return table.concat(bilan, ", ")
