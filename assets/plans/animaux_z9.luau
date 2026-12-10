--!nocheck
-- ATTENTION (D-47, 2026-12-10) : les supports au sol (rocher, bûche, feuille, branche, eau, neige…) ont été retirés à la main
-- dans Assets.Animaux. Relancer ce plan les remettrait : les enlever d'abord ici (voir Registre des modèles).
-- T-608 (partie animaux) : construit les 9 animaux de la zone 9 (Canyon) dans ReplicatedStorage.Assets.Animaux.
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 9 seulement.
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

-- 1. Chien de prairie (Commun) : une graine de tournesol devant son terrier
do
	local C = {
		fauve = "#C8A070",
		clair = "#E8D4B0",
		fonce = "#8A6A44",
		nez = "#3A2A20",
		terre = "#A8683A",
		trou = "#3A2418",
	}
	C.graine, C.raie = "#3A3A3A", "#E8E0D0"
	local l = {
		{ "Butte", 92, 30, 50, 30, 120, 8, C.terre },
		{ "ButteHaut", 96, 22, 54, 22, 116, 4, C.terre },
		{ "Trou", 100, 14, 58, 14, 115, 1, C.trou },
		{ "Corps", 66, 22, 60, 18, 76, 40, C.fauve },
		{ "Ventre", 70, 14, 77, 2, 82, 30, C.clair },
		{ "Tete", 67, 20, 62, 20, 58, 18, C.fauve },
		{ "Museau", 72, 10, 82, 6, 66, 8, C.clair },
		{ "Nez", 75, 4, 88, 1, 66, 3, C.nez },
		{ "OreilleG", 66, 3, 70, 4, 60, 4, C.fonce },
		{ "OreilleD", 87, 3, 70, 4, 60, 4, C.fonce },
		{ "BrasG", 68, 5, 76, 8, 84, 12, C.fauve },
		{ "MainG", 68, 5, 82, 4, 94, 4, C.fonce },
		{ "BrasD", 81, 5, 76, 8, 84, 12, C.fauve },
		{ "MainD", 81, 5, 82, 4, 94, 4, C.fonce },
		{ "Graine", 74, 6, 82, 4, 92, 5, C.graine },
		{ "GraineRaie", 76, 2, 86, 1, 92, 5, C.raie },
		{ "CuisseG", 64, 8, 60, 16, 104, 14, C.fauve },
		{ "PiedG", 64, 8, 66, 16, 118, 10, C.fonce },
		{ "CuisseD", 82, 8, 60, 16, 104, 14, C.fauve },
		{ "PiedD", 82, 8, 66, 16, 118, 10, C.fonce },
		{ "Queue", 75, 4, 52, 8, 110, 8, C.fonce },
	}
	yeux(l, 67, 82, 83, 62, 5)
	ANIMAUX.ChienDePrairie = {
		rang = 1,
		rarete = "Commun",
		nom = "Chien de prairie",
		phrase = "Une graine de tournesol devant son terrier",
		parties = l,
	}
end

-- 2. Lapin à queue blanche (Commun) : un brin de sauge du désert à croquer
do
	local C = {
		gris = "#9A8670",
		clair = "#C8B8A0",
		blanc = "#F4F0EA",
		fonce = "#6A5A48",
		nez = "#D88A90",
		oreille = "#D8B0A8",
	}
	C.sauge, C.fleur = "#8AA07A", "#9A7AC8"
	local l = {
		{ "Corps", 64, 30, 50, 36, 92, 30, C.gris },
		{ "Poitrail", 70, 18, 85, 2, 96, 20, C.clair },
		{ "Tete", 66, 26, 76, 22, 70, 26, C.gris },
		{ "Museau", 72, 14, 98, 6, 82, 10, C.clair },
		{ "Nez", 77, 4, 104, 1, 82, 3, C.nez },
		{ "OreilleG", 68, 6, 82, 6, 38, 32, C.gris },
		{ "OreilleGInt", 69, 4, 88, 1, 42, 26, C.oreille },
		{ "OreilleD", 82, 6, 82, 6, 38, 32, C.gris },
		{ "OreilleDInt", 83, 4, 88, 1, 42, 26, C.oreille },
		{ "PatteAvG", 68, 6, 86, 8, 116, 12, C.gris },
		{ "PatteAvD", 86, 6, 86, 8, 116, 12, C.gris },
		{ "CuisseG", 62, 10, 54, 24, 106, 16, C.gris },
		{ "PiedG", 62, 10, 60, 30, 122, 6, C.fonce },
		{ "CuisseD", 88, 10, 54, 24, 106, 16, C.gris },
		{ "PiedD", 88, 10, 60, 30, 122, 6, C.fonce },
		{ "QueueBlanche", 72, 14, 42, 10, 100, 14, C.blanc },
		{ "SaugeTige", 52, 2, 84, 2, 108, 20, C.sauge },
		{ "SaugeFleur1", 50, 6, 82, 6, 104, 4, C.fleur },
		{ "SaugeFleur2", 51, 4, 83, 4, 99, 4, C.fleur },
	}
	yeux(l, 65, 87, 99, 76, 6)
	ANIMAUX.LapinQueueBlanche = {
		rang = 2,
		rarete = "Commun",
		nom = "Lapin à queue blanche",
		phrase = "Un brin de sauge du désert à croquer",
		parties = l,
	}
end

-- 3. Monstre de Gila (Peu commun) : il se chauffe sur un rocher plat
do
	local C = { noir = "#2A2224", rose = "#E88A6A", orange = "#F0A060", rocher = "#B86A44", rocherC = "#D08A5A" }
	local l = {
		{ "Rocher", 50, 60, 30, 90, 120, 8, C.rocher },
		{ "RocherHaut", 54, 52, 36, 80, 118, 2, C.rocherC },
		{ "Corps", 64, 32, 50, 44, 104, 14, C.noir },
		{ "Bande1", 63, 34, 56, 6, 103, 10, C.rose },
		{ "Bande2", 63, 34, 68, 6, 103, 10, C.rose },
		{ "Bande3", 63, 34, 80, 6, 103, 10, C.rose },
		{ "Point1", 70, 4, 62, 4, 103, 1, C.orange },
		{ "Point2", 84, 4, 74, 4, 103, 1, C.orange },
		{ "Point3", 76, 4, 86, 4, 103, 1, C.orange },
		{ "Tete", 68, 24, 92, 18, 104, 12, C.noir },
		{ "TacheTete", 74, 12, 96, 6, 103, 1, C.rose },
		{ "Museau", 71, 18, 110, 6, 106, 9, C.noir },
		{ "Queue", 70, 20, 22, 28, 106, 12, C.noir },
		{ "QueueBande", 69, 22, 34, 6, 105, 10, C.rose },
		{ "QueueBout", 74, 12, 12, 10, 110, 8, C.noir },
		{ "PatteAvG", 58, 8, 84, 8, 112, 6, C.noir },
		{ "PatteAvD", 94, 8, 84, 8, 112, 6, C.noir },
		{ "PatteArG", 58, 8, 54, 8, 112, 6, C.noir },
		{ "PatteArD", 94, 8, 54, 8, 112, 6, C.noir },
	}
	yeux(l, 67, 88, 111, 106, 5)
	ANIMAUX.MonstreDeGila = {
		rang = 3,
		rarete = "PeuCommun",
		nom = "Monstre de Gila",
		phrase = "Il se chauffe sur un rocher plat",
		parties = l,
	}
end

-- 4. Coyote (Peu commun) : un virevoltant qui roule à côté de lui
do
	local C = { fauve = "#B89A70", gris = "#8A7E70", clair = "#E8DCC8", fonce = "#5A4E42", nez = "#1E1A18" }
	C.virevoltant, C.virevoltantF, C.virevoltantC = "#B89A60", "#A0844A", "#C8AA70"
	local l = {
		{ "Corps", 64, 32, 36, 62, 76, 26, C.fauve },
		{ "Dos", 66, 28, 42, 50, 74, 2, C.gris },
		{ "Poitrail", 70, 20, 97, 3, 80, 20, C.clair },
		{ "Cou", 68, 24, 90, 14, 62, 26, C.fauve },
		{ "Tete", 64, 32, 98, 22, 46, 24, C.fauve },
		{ "JoueG", 63, 10, 104, 17, 62, 10, C.clair },
		{ "JoueD", 87, 10, 104, 17, 62, 10, C.clair },
		{ "Museau", 72, 16, 120, 16, 58, 8, C.fauve },
		{ "MuseauBas", 72, 16, 120, 15, 66, 4, C.clair },
		{ "Nez", 76, 8, 136, 3, 57, 5, C.nez },
		{ "OreilleG", 64, 12, 104, 6, 30, 16, C.fauve },
		{ "OreilleGInt", 66, 8, 110, 1, 34, 12, C.clair },
		{ "OreilleD", 84, 12, 104, 6, 30, 16, C.fauve },
		{ "OreilleDInt", 86, 8, 110, 1, 34, 12, C.clair },
		{ "CuisseArG", 63, 10, 38, 14, 90, 14, C.fauve },
		{ "CuisseArD", 87, 10, 38, 14, 90, 14, C.fauve },
		{ "PatteAvG", 66, 8, 86, 8, 102, 20, C.fauve },
		{ "PiedAvG", 66, 8, 86, 9, 122, 6, C.fonce },
		{ "PatteAvD", 86, 8, 86, 8, 102, 20, C.fauve },
		{ "PiedAvD", 86, 8, 86, 9, 122, 6, C.fonce },
		{ "PatteArG", 66, 8, 42, 8, 102, 20, C.fauve },
		{ "PiedArG", 66, 8, 42, 9, 122, 6, C.fonce },
		{ "PatteArD", 86, 8, 42, 8, 102, 20, C.fauve },
		{ "PiedArD", 86, 8, 42, 9, 122, 6, C.fonce },
		{ "Queue1", 70, 20, 18, 20, 84, 16, C.fauve },
		{ "Queue2", 71, 18, 8, 14, 94, 18, C.gris },
		{ "QueueBout", 72, 16, 2, 8, 102, 14, C.fonce },
		{ "Virevoltant", 104, 16, 30, 16, 108, 16, C.virevoltant },
		{ "Virevoltant2", 102, 20, 32, 12, 110, 12, C.virevoltantF },
		{ "Virevoltant3", 106, 12, 28, 20, 110, 12, C.virevoltantC },
	}
	yeux(l, 65, 89, 121, 52, 6)
	ANIMAUX.Coyote = {
		rang = 4,
		rarete = "PeuCommun",
		nom = "Coyote",
		phrase = "Un virevoltant qui roule à côté de lui",
		parties = l,
	}
end

-- 5. Mouflon canadien (Rare) : toujours perché sur son rocher
do
	local C = {
		brun = "#8A6A4A",
		clair = "#F0E8D8",
		corne = "#C8B088",
		corneF = "#A89068",
		sabot = "#3A3028",
		nez = "#4A3A30",
	}
	C.queue, C.rocher, C.rocherC = "#5A4232", "#B86A44", "#D08A5A"
	local l = {
		{ "Rocher", 54, 52, 32, 70, 122, 6, C.rocher },
		{ "RocherHaut", 58, 44, 36, 62, 121, 1, C.rocherC },
		{ "Corps", 64, 32, 36, 58, 70, 30, C.brun },
		{ "Croupe", 66, 28, 35, 2, 74, 22, C.clair },
		{ "Ventre", 63, 34, 44, 44, 96, 5, C.clair },
		{ "Cou", 68, 24, 88, 14, 58, 24, C.brun },
		{ "Tete", 68, 24, 96, 20, 46, 22, C.brun },
		{ "Museau", 71, 18, 116, 8, 54, 14, C.clair },
		{ "Nez", 74, 12, 124, 2, 56, 4, C.nez },
		{ "OreilleG", 62, 6, 100, 4, 56, 4, C.brun },
		{ "OreilleD", 92, 6, 100, 4, 56, 4, C.brun },
		{ "CorneG1", 60, 10, 98, 12, 40, 10, C.corne },
		{ "CorneG2", 56, 8, 88, 12, 44, 16, C.corne },
		{ "CorneG3", 56, 8, 92, 12, 60, 10, C.corneF },
		{ "CorneG4", 58, 6, 102, 8, 64, 8, C.corne },
		{ "CorneGRaie", 55, 1, 90, 8, 50, 2, C.corneF },
		{ "CorneD1", 90, 10, 98, 12, 40, 10, C.corne },
		{ "CorneD2", 96, 8, 88, 12, 44, 16, C.corne },
		{ "CorneD3", 96, 8, 92, 12, 60, 10, C.corneF },
		{ "CorneD4", 96, 6, 102, 8, 64, 8, C.corne },
		{ "CorneDRaie", 104, 1, 90, 8, 50, 2, C.corneF },
		{ "PatteAvG", 66, 8, 84, 8, 100, 16, C.brun },
		{ "SabotAvG", 66, 8, 84, 9, 116, 6, C.sabot },
		{ "PatteAvD", 86, 8, 84, 8, 100, 16, C.brun },
		{ "SabotAvD", 86, 8, 84, 9, 116, 6, C.sabot },
		{ "PatteArG", 66, 8, 40, 8, 100, 16, C.brun },
		{ "SabotArG", 66, 8, 40, 9, 116, 6, C.sabot },
		{ "PatteArD", 86, 8, 40, 8, 100, 16, C.brun },
		{ "SabotArD", 86, 8, 40, 9, 116, 6, C.sabot },
		{ "Queue", 77, 6, 32, 4, 72, 8, C.queue },
	}
	yeux(l, 67, 88, 117, 52, 5)
	ANIMAUX.MouflonCanadien =
		{ rang = 5, rarete = "Rare", nom = "Mouflon canadien", phrase = "Toujours perché sur son rocher", parties = l }
end

-- 6. Vautour (Rare) : perché sur une vieille souche blanchie
do
	local C = { plume = "#3A2E28", plumeC = "#5A4A40", bord = "#8A7A6A", tete = "#C8483A", bec = "#E8E0D0" }
	C.souche, C.soucheF, C.patte = "#9A8A7A", "#7A6A5A", "#D8A898"
	local l = {
		{ "Souche", 64, 32, 52, 32, 106, 22, C.souche },
		{ "SoucheBranche", 96, 16, 62, 6, 100, 6, C.souche },
		{ "SoucheCerne", 66, 28, 54, 28, 105, 1, C.soucheF },
		{ "Corps", 66, 28, 50, 30, 62, 40, C.plume },
		{ "AileG", 62, 6, 46, 36, 60, 40, C.plumeC },
		{ "AileGBord", 61, 1, 48, 30, 92, 6, C.bord },
		{ "AileD", 92, 6, 46, 36, 60, 40, C.plumeC },
		{ "AileDBord", 98, 1, 48, 30, 92, 6, C.bord },
		{ "Queue", 72, 16, 40, 12, 92, 16, C.plume },
		{ "Collerette", 68, 24, 66, 14, 60, 6, C.plume },
		{ "Cou", 74, 12, 72, 10, 52, 12, C.tete },
		{ "Tete", 72, 16, 78, 14, 42, 14, C.tete },
		{ "Bec", 75, 10, 92, 8, 46, 7, C.bec },
		{ "BecCrochet", 76, 8, 98, 3, 50, 6, C.bec },
		{ "PatteG", 72, 4, 68, 6, 102, 4, C.patte },
		{ "PatteD", 84, 4, 68, 6, 102, 4, C.patte },
	}
	yeux(l, 71, 84, 93, 45, 5)
	ANIMAUX.Vautour =
		{ rang = 6, rarete = "Rare", nom = "Vautour", phrase = "Perché sur une vieille souche blanchie", parties = l }
end

-- 7. Bison (Épique) : il soulève la poussière
do
	local C = {
		brun = "#6A4A30",
		fonce = "#3E2A1C",
		laine = "#8A6440",
		corne = "#2A2420",
		sabot = "#2A2220",
		nez = "#1E1612",
	}
	C.poussiere = "#D8C0A0"
	local l = {
		{ "Corps", 54, 52, 22, 80, 70, 38, C.brun },
		{ "Bosse", 52, 56, 70, 36, 52, 22, C.laine },
		{ "Manteau", 51, 58, 72, 32, 74, 26, C.laine },
		{ "Tete", 62, 36, 100, 22, 66, 34, C.fonce },
		{ "Toupet", 60, 40, 104, 16, 58, 12, C.laine },
		{ "Museau", 68, 24, 122, 6, 84, 14, C.fonce },
		{ "Nez", 72, 16, 128, 2, 86, 6, C.nez },
		{ "Barbe", 70, 20, 112, 12, 100, 14, C.fonce },
		{ "CorneG", 56, 8, 108, 6, 64, 6, C.corne },
		{ "CorneGPointe", 54, 4, 108, 6, 56, 8, C.corne },
		{ "CorneD", 96, 8, 108, 6, 64, 6, C.corne },
		{ "CorneDPointe", 102, 4, 108, 6, 56, 8, C.corne },
		{ "PatteAvG", 58, 14, 86, 14, 100, 22, C.fonce },
		{ "SabotAvG", 58, 14, 86, 15, 122, 6, C.sabot },
		{ "PatteAvD", 88, 14, 86, 14, 100, 22, C.fonce },
		{ "SabotAvD", 88, 14, 86, 15, 122, 6, C.sabot },
		{ "PatteArG", 60, 12, 28, 14, 108, 14, C.brun },
		{ "SabotArG", 60, 12, 28, 15, 122, 6, C.sabot },
		{ "PatteArD", 88, 12, 28, 14, 108, 14, C.brun },
		{ "SabotArD", 88, 12, 28, 15, 122, 6, C.sabot },
		{ "Queue", 78, 4, 16, 6, 76, 20, C.brun },
		{ "QueueTouffe", 77, 6, 15, 6, 96, 8, C.fonce },
		{ "Poussiere1", 50, 8, 100, 8, 120, 6, C.poussiere },
		{ "Poussiere2", 100, 8, 90, 8, 122, 5, C.poussiere },
		{ "Poussiere3", 104, 6, 30, 6, 122, 4, C.poussiere },
	}
	yeux(l, 63, 92, 123, 76, 6)
	ANIMAUX.Bison =
		{ rang = 7, rarete = "Epique", nom = "Bison", phrase = "Il soulève la poussière du canyon", parties = l }
end

-- 8. Puma (Mythique) : à côté d'un cactus en fleur
do
	local C = { fauve = "#C8945A", clair = "#F2E6D2", noir = "#2A2220", nez = "#D88A80", oeil = "#6A4A20" }
	C.cactus, C.cactusF, C.fleur = "#5A8A3A", "#4A7430", "#F04A8A"
	local l = {
		{ "Corps", 66, 28, 30, 64, 74, 24, C.fauve },
		{ "Ventre", 65, 30, 36, 52, 95, 4, C.clair },
		{ "Poitrail", 70, 20, 93, 3, 80, 18, C.clair },
		{ "Cou", 69, 22, 86, 14, 64, 18, C.fauve },
		{ "Tete", 66, 28, 96, 22, 52, 24, C.fauve },
		{ "Museau", 72, 16, 118, 8, 62, 12, C.clair },
		{ "Nez", 76, 8, 126, 2, 62, 5, C.nez },
		{ "Bouche", 79, 2, 126, 1, 67, 4, C.noir },
		{ "TacheMuseauG", 71, 1, 118, 6, 64, 4, C.noir },
		{ "TacheMuseauD", 88, 1, 118, 6, 64, 4, C.noir },
		{ "OreilleG", 66, 8, 100, 5, 46, 7, C.fauve },
		{ "OreilleGDos", 66, 8, 99, 1, 46, 7, C.noir },
		{ "OreilleD", 86, 8, 100, 5, 46, 7, C.fauve },
		{ "OreilleDDos", 86, 8, 99, 1, 46, 7, C.noir },
		{ "PatteAvG", 67, 8, 84, 8, 98, 30, C.fauve },
		{ "PatteAvD", 85, 8, 84, 8, 98, 30, C.fauve },
		{ "CuisseArG", 64, 10, 32, 16, 82, 18, C.fauve },
		{ "CuisseArD", 86, 10, 32, 16, 82, 18, C.fauve },
		{ "PatteArG", 67, 8, 34, 8, 98, 30, C.fauve },
		{ "PatteArD", 85, 8, 34, 8, 98, 30, C.fauve },
		{ "Queue1", 78, 4, 14, 16, 80, 4, C.fauve },
		{ "Queue2", 78, 4, 8, 6, 82, 24, C.fauve },
		{ "QueueBout", 78, 4, 2, 8, 102, 4, C.noir },
		{ "Cactus", 104, 8, 50, 8, 96, 32, C.cactus },
		{ "CactusBras", 112, 6, 51, 6, 100, 6, C.cactusF },
		{ "CactusBrasHaut", 114, 4, 52, 4, 90, 10, C.cactus },
		{ "CactusFleur", 105, 6, 51, 6, 92, 4, C.fleur },
	}
	yeux(l, 67, 88, 119, 56, 6, C.oeil)
	ANIMAUX.Puma = {
		rang = 8,
		rarete = "Mythique",
		nom = "Puma",
		phrase = "Le roi du canyon, près d'un cactus en fleur",
		parties = l,
	}
end

-- 9. Aigle royal doré (Secret) : la légende dorée des falaises
do
	local C =
		{ brun = "#4A3424", brunC = "#6A4E36", dore = "#E8B040", bec = "#3A3A3A", cire = "#F2D040", oeil = "#8A5A1A" }
	C.rocher, C.rocherC, C.etoile = "#B86A44", "#D08A5A", "#FFE58A"
	local l = {
		{ "Rocher", 56, 48, 40, 48, 112, 16, C.rocher },
		{ "RocherHaut", 60, 40, 44, 40, 110, 2, C.rocherC },
		{ "Corps", 66, 28, 50, 28, 66, 44, C.brun },
		{ "Poitrail", 70, 20, 77, 2, 70, 30, C.brunC },
		{ "AileG", 40, 26, 52, 8, 58, 36, C.brun },
		{ "AileGBout", 34, 8, 52, 8, 62, 26, C.brunC },
		{ "AileD", 94, 26, 52, 8, 58, 36, C.brun },
		{ "AileDBout", 118, 8, 52, 8, 62, 26, C.brunC },
		{ "Queue", 72, 16, 40, 12, 96, 20, C.brunC },
		{ "Tete", 68, 24, 60, 24, 44, 22, C.brun },
		{ "Nuque", 67, 26, 58, 16, 42, 14, C.dore },
		{ "NuqueEclat", 72, 16, 57, 2, 44, 8, C.dore, NEON },
		{ "Bec", 73, 14, 84, 8, 52, 10, C.cire },
		{ "BecPointe", 75, 10, 92, 4, 58, 10, C.bec },
		{ "SerreG", 70, 6, 72, 8, 108, 4, C.cire },
		{ "SerreD", 84, 6, 72, 8, 108, 4, C.cire },
		{ "Etoile1", 38, 2, 51, 1, 66, 2, C.etoile, NEON },
		{ "Etoile2", 120, 2, 51, 1, 70, 2, C.etoile, NEON },
		{ "Etoile3", 65, 1, 64, 2, 84, 2, C.etoile, NEON },
	}
	yeux(l, 67, 87, 85, 50, 6, C.oeil)
	ANIMAUX.AigleRoyalDore = {
		rang = 0,
		rarete = "Secret",
		nom = "Aigle royal doré",
		phrase = "La légende dorée des falaises",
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
	m:SetAttribute("Zone", 9)
	m:SetAttribute("Rang", a.rang)
	m:SetAttribute("Rarete", a.rarete)
	m.Parent = dossier
	table.insert(bilan, id .. "=" .. #a.parties)
end
table.sort(bilan)
return table.concat(bilan, ", ")
