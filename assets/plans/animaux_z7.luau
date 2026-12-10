--!nocheck
-- ATTENTION (D-47, 2026-12-10) : les supports au sol (rocher, bûche, feuille, branche, eau, neige…) ont été retirés à la main
-- dans Assets.Animaux. Relancer ce plan les remettrait : les enlever d'abord ici (voir Registre des modèles).
-- T-606 (partie animaux) : construit les 9 animaux de la zone 7 (Jungle) dans ReplicatedStorage.Assets.Animaux.
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 7 seulement.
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

-- 1. Grenouille dorée (Commun) : une goutte de rosée, assise sur sa feuille
do
	local C = { jaune = "#F2C21E", fonce = "#D89A10", ventre = "#F8E27A", feuille = "#3E9A3A", nervure = "#2E7A2A" }
	C.rosee = "#BFE8FF"
	local l = {
		{ "Feuille", 48, 64, 40, 70, 124, 4, C.feuille },
		{ "FeuilleNervure", 79, 2, 38, 74, 123, 1, C.nervure },
		{ "Corps", 60, 40, 56, 40, 96, 24, C.jaune },
		{ "Dos", 64, 32, 60, 30, 92, 4, C.jaune },
		{ "Ventre", 66, 28, 95, 2, 106, 14, C.ventre },
		{ "Tete", 62, 36, 84, 18, 90, 18, C.jaune },
		{ "Bouche", 64, 32, 101, 2, 104, 2, C.fonce },
		{ "BosseG", 62, 10, 88, 10, 82, 10, C.jaune },
		{ "BosseD", 88, 10, 88, 10, 82, 10, C.jaune },
		{ "Rosee", 78, 4, 74, 4, 88, 4, C.rosee },
		{ "PatteAvG", 58, 8, 92, 8, 116, 8, C.fonce },
		{ "DoigtsAvG", 56, 12, 96, 8, 122, 2, C.fonce },
		{ "PatteAvD", 94, 8, 92, 8, 116, 8, C.fonce },
		{ "DoigtsAvD", 92, 12, 96, 8, 122, 2, C.fonce },
		{ "CuisseG", 54, 10, 58, 22, 104, 14, C.jaune },
		{ "PiedArG", 52, 12, 66, 22, 118, 6, C.fonce },
		{ "CuisseD", 96, 10, 58, 22, 104, 14, C.jaune },
		{ "PiedArD", 96, 12, 66, 22, 118, 6, C.fonce },
	}
	yeux(l, 63, 90, 99, 84, 7)
	ANIMAUX.GrenouilleDoree = {
		rang = 1,
		rarete = "Commun",
		nom = "Grenouille dorée",
		phrase = "Une goutte de rosée sur sa feuille",
		parties = l,
	}
end

-- 2. Toucan (Commun) : un bec plus grand que la tête, perché sur sa branche
do
	local C = {
		noir = "#1E1C22",
		blanc = "#F4F0E4",
		bec = "#FF8A1E",
		pointe = "#E04A1A",
		becNoir = "#2A2420",
		arete = "#FFD23A",
	}
	C.bleu, C.rouge, C.branche, C.feuille, C.patte = "#3AA0E0", "#D9302E", "#6E4E30", "#3E9A3A", "#4A90C0"
	local l = {
		{ "Branche", 40, 80, 60, 10, 108, 8, C.branche },
		{ "PoteauG", 44, 6, 62, 6, 116, 12, C.branche },
		{ "PoteauD", 110, 6, 62, 6, 116, 12, C.branche },
		{ "Feuille", 108, 14, 58, 14, 100, 8, C.feuille },
		{ "FeuilleB", 40, 10, 60, 12, 102, 6, C.feuille },
		{ "Corps", 68, 24, 52, 24, 66, 42, C.noir },
		{ "Gorge", 70, 20, 75, 3, 66, 16, C.blanc },
		{ "Tete", 68, 24, 60, 24, 46, 22, C.noir },
		{ "GorgeHaut", 69, 22, 80, 5, 56, 12, C.blanc },
		{ "AnneauG", 67, 8, 76, 8, 50, 8, C.bleu },
		{ "AnneauD", 85, 8, 76, 8, 50, 8, C.bleu },
		{ "Bec1", 72, 16, 84, 16, 50, 14, C.bec },
		{ "Bec2", 74, 12, 100, 14, 52, 12, C.bec },
		{ "Bec3", 75, 10, 114, 12, 58, 8, C.pointe },
		{ "BecPointe", 76, 8, 126, 4, 60, 6, C.becNoir },
		{ "BecArete", 73, 14, 84, 30, 49, 2, C.arete },
		{ "AileG", 66, 4, 52, 24, 70, 32, C.noir },
		{ "AileD", 90, 4, 52, 24, 70, 32, C.noir },
		{ "Queue", 72, 16, 40, 14, 96, 26, C.noir },
		{ "SousQueue", 70, 20, 53, 4, 104, 4, C.rouge },
		{ "PatteG", 72, 4, 64, 6, 104, 4, C.patte },
		{ "PatteD", 84, 4, 64, 6, 104, 4, C.patte },
	}
	yeux(l, 68, 86, 85, 51, 5)
	ANIMAUX.Toucan =
		{ rang = 2, rarete = "Commun", nom = "Toucan", phrase = "Un bec plus grand que la tête", parties = l }
end

-- 3. Paresseux (Peu commun) : une fleur d'hibiscus, sans se presser
do
	local C = {
		brun = "#9A8466",
		clair = "#C2B092",
		masque = "#E8DCC0",
		bande = "#4A3A2A",
		griffe = "#E8E0D0",
		nez = "#2A2220",
	}
	C.oeil, C.fleur, C.coeur, C.algue = "#141210", "#F04A6A", "#FFD23A", "#8AA060"
	local l = {
		{ "Corps", 62, 36, 56, 32, 74, 46, C.brun },
		{ "Ventre", 68, 24, 87, 2, 82, 34, C.clair },
		{ "Tete", 64, 32, 64, 26, 48, 28, C.brun },
		{ "Visage", 68, 24, 89, 2, 52, 22, C.masque },
		{ "BandeG", 69, 10, 90, 2, 58, 6, C.bande },
		{ "BandeD", 81, 10, 90, 2, 58, 6, C.bande },
		{ "Nez", 77, 6, 91, 2, 66, 4, C.nez },
		{ "Sourire", 75, 10, 91, 1, 71, 2, C.bande },
		{ "BrasG", 60, 8, 80, 16, 92, 8, C.brun },
		{ "GriffesG", 66, 4, 96, 4, 92, 10, C.griffe },
		{ "BrasD", 92, 8, 80, 16, 92, 8, C.brun },
		{ "GriffesD", 90, 4, 96, 4, 92, 10, C.griffe },
		{ "Fleur", 74, 12, 92, 6, 90, 10, C.fleur },
		{ "FleurCoeur", 78, 4, 98, 1, 93, 4, C.coeur },
		{ "JambeG", 62, 12, 84, 16, 112, 10, C.brun },
		{ "GriffesPiedG", 62, 12, 100, 2, 118, 4, C.griffe },
		{ "JambeD", 86, 12, 84, 16, 112, 10, C.brun },
		{ "GriffesPiedD", 86, 12, 100, 2, 118, 4, C.griffe },
		{ "Algue1", 66, 10, 60, 10, 73, 1, C.algue },
		{ "Algue2", 61, 1, 62, 10, 90, 8, C.algue },
		{ "Algue3", 98, 1, 70, 10, 96, 8, C.algue },
	}
	yeux(l, 72, 84, 93, 58, 5, C.oeil)
	ANIMAUX.Paresseux = {
		rang = 3,
		rarete = "PeuCommun",
		nom = "Paresseux",
		phrase = "Une fleur d'hibiscus, sans se presser",
		parties = l,
	}
end

-- 4. Perroquet ara (Peu commun) : une noix de palme au bout du bec
do
	local C =
		{ rouge = "#E0281E", jaune = "#FFD23A", bleu = "#2A6AD9", vert = "#3AA040", blanc = "#F4F0E4", bec = "#F2E6D0" }
	C.becNoir, C.branche, C.patte, C.noix = "#2A2420", "#6E4E30", "#6A6A6A", "#8A5A2A"
	local l = {
		{ "Branche", 40, 80, 60, 10, 104, 8, C.branche },
		{ "PoteauG", 44, 6, 62, 6, 112, 16, C.branche },
		{ "PoteauD", 110, 6, 62, 6, 112, 16, C.branche },
		{ "Corps", 68, 24, 54, 22, 64, 40, C.rouge },
		{ "Tete", 68, 24, 60, 22, 44, 22, C.rouge },
		{ "VisageG", 67, 4, 72, 10, 50, 12, C.blanc },
		{ "VisageD", 89, 4, 72, 10, 50, 12, C.blanc },
		{ "BecHaut", 72, 16, 82, 10, 50, 10, C.bec },
		{ "BecCrochet", 74, 12, 92, 4, 54, 10, C.bec },
		{ "BecBas", 74, 12, 82, 8, 60, 8, C.becNoir },
		{ "Noix", 77, 6, 90, 6, 62, 6, C.noix },
		{ "AileGJaune", 64, 4, 54, 22, 66, 10, C.jaune },
		{ "AileGVert", 64, 4, 54, 22, 76, 8, C.vert },
		{ "AileGBleu", 64, 4, 52, 24, 84, 22, C.bleu },
		{ "AileDJaune", 92, 4, 54, 22, 66, 10, C.jaune },
		{ "AileDVert", 92, 4, 54, 22, 76, 8, C.vert },
		{ "AileDBleu", 92, 4, 52, 24, 84, 22, C.bleu },
		{ "Queue1", 74, 12, 42, 12, 100, 20, C.rouge },
		{ "Queue2", 76, 8, 34, 10, 118, 10, C.bleu },
		{ "PatteG", 72, 4, 66, 6, 102, 4, C.patte },
		{ "PatteD", 84, 4, 66, 6, 102, 4, C.patte },
	}
	yeux(l, 66, 89, 83, 52, 5)
	ANIMAUX.PerroquetAra = {
		rang = 4,
		rarete = "PeuCommun",
		nom = "Perroquet ara",
		phrase = "Une noix de palme au bout du bec",
		parties = l,
	}
end

-- 5. Singe capucin (Rare) : une banane bien gardée
do
	local C = { brun = "#5A3E2A", creme = "#F2E2C4", visage = "#E8C8A8", museau = "#D8B090", noir = "#2A1E18" }
	C.oeil, C.banane, C.bananeB = "#3A2418", "#FFE04A", "#8A6A2A"
	local l = {
		{ "Corps", 66, 28, 58, 26, 80, 36, C.brun },
		{ "Poitrail", 70, 20, 83, 3, 82, 22, C.creme },
		{ "Tete", 66, 28, 62, 24, 54, 26, C.creme },
		{ "Calotte", 65, 30, 61, 26, 52, 6, C.noir },
		{ "Visage", 70, 20, 85, 2, 62, 16, C.visage },
		{ "Museau", 74, 12, 86, 4, 70, 8, C.museau },
		{ "Nez", 77, 6, 90, 1, 70, 3, C.noir },
		{ "Bouche", 76, 8, 90, 1, 75, 1, C.noir },
		{ "OreilleG", 62, 4, 70, 6, 62, 8, C.visage },
		{ "OreilleD", 94, 4, 70, 6, 62, 8, C.visage },
		{ "BrasG", 62, 6, 70, 16, 84, 24, C.brun },
		{ "BrasD", 92, 6, 70, 16, 84, 24, C.brun },
		{ "MainG", 66, 6, 86, 6, 100, 6, C.noir },
		{ "MainD", 88, 6, 86, 6, 100, 6, C.noir },
		{ "Banane", 68, 26, 88, 6, 96, 6, C.banane },
		{ "BananeTige", 92, 4, 89, 4, 94, 4, C.bananeB },
		{ "BananeBout", 66, 3, 89, 4, 97, 4, C.bananeB },
		{ "JambeG", 64, 10, 78, 18, 110, 10, C.brun },
		{ "PiedG", 64, 10, 92, 6, 120, 8, C.noir },
		{ "JambeD", 86, 10, 78, 18, 110, 10, C.brun },
		{ "PiedD", 86, 10, 92, 6, 120, 8, C.noir },
		{ "Queue1", 78, 4, 46, 12, 108, 4, C.brun },
		{ "Queue2", 78, 4, 40, 6, 88, 24, C.brun },
		{ "Queue3", 78, 4, 42, 8, 84, 4, C.brun },
	}
	yeux(l, 71, 84, 88, 64, 5, C.oeil)
	ANIMAUX.SingeCapucin =
		{ rang = 5, rarete = "Rare", nom = "Singe capucin", phrase = "Une banane bien gardée", parties = l }
end

-- 6. Tapir (Rare) : une goyave au bout de la trompe
do
	local C = { noir = "#222020", blanc = "#ECE8E0", gris = "#3A3636", rose = "#E88A9A", vert = "#6AA03A" }
	local l = {
		{ "Corps", 58, 44, 30, 72, 72, 34, C.noir },
		{ "Selle", 57, 46, 44, 34, 71, 28, C.blanc },
		{ "Tete", 64, 32, 98, 24, 70, 26, C.noir },
		{ "Trompe", 72, 16, 122, 12, 78, 14, C.noir },
		{ "TrompeBout", 74, 12, 134, 6, 82, 12, C.gris },
		{ "Goyave", 74, 12, 138, 10, 94, 10, C.rose },
		{ "GoyaveFeuille", 78, 4, 141, 4, 91, 3, C.vert },
		{ "OreilleG", 62, 8, 100, 6, 60, 10, C.noir },
		{ "OreilleGBord", 62, 8, 100, 6, 58, 2, C.blanc },
		{ "OreilleD", 90, 8, 100, 6, 60, 10, C.noir },
		{ "OreilleDBord", 90, 8, 100, 6, 58, 2, C.blanc },
		{ "PatteAvG", 62, 12, 88, 12, 106, 22, C.noir },
		{ "OngleAvG", 62, 12, 99, 2, 124, 4, C.gris },
		{ "PatteAvD", 86, 12, 88, 12, 106, 22, C.noir },
		{ "OngleAvD", 86, 12, 99, 2, 124, 4, C.gris },
		{ "PatteArG", 62, 12, 34, 12, 106, 22, C.noir },
		{ "PatteArD", 86, 12, 34, 12, 106, 22, C.noir },
		{ "Queue", 78, 4, 26, 4, 76, 8, C.noir },
	}
	yeux(l, 63, 92, 115, 78, 5)
	ANIMAUX.Tapir =
		{ rang = 6, rarete = "Rare", nom = "Tapir", phrase = "Une goyave au bout de la trompe", parties = l }
end

-- 7. Gorille (Épique) : une pousse de bambou pour le goûter
do
	local C = {
		noir = "#2A2626",
		gris = "#9A9A98",
		visage = "#5E524C",
		peau = "#6E605A",
		bambou = "#9AC04A",
		noeud = "#6A8A2A",
	}
	C.oeil = "#3A2418"
	local l = {
		{ "Corps", 54, 52, 40, 50, 56, 48, C.noir },
		{ "Dos", 58, 44, 42, 40, 54, 4, C.gris },
		{ "SelleG", 53, 1, 44, 36, 62, 20, C.gris },
		{ "SelleD", 106, 1, 44, 36, 62, 20, C.gris },
		{ "Tete", 64, 32, 84, 24, 34, 30, C.noir },
		{ "Crete", 70, 20, 86, 16, 28, 6, C.noir },
		{ "Visage", 68, 24, 107, 2, 42, 20, C.visage },
		{ "Front", 67, 26, 107, 3, 39, 3, C.noir },
		{ "Museau", 70, 20, 108, 6, 52, 10, C.peau },
		{ "Nez", 72, 16, 114, 2, 52, 5, C.visage },
		{ "OreilleG", 62, 3, 94, 6, 46, 6, C.peau },
		{ "OreilleD", 95, 3, 94, 6, 46, 6, C.peau },
		{ "BrasG", 50, 14, 86, 14, 58, 58, C.noir },
		{ "PoingG", 50, 14, 86, 16, 116, 12, C.peau },
		{ "BrasD", 96, 14, 86, 14, 58, 58, C.noir },
		{ "PoingD", 96, 14, 86, 16, 116, 12, C.peau },
		{ "JambeG", 58, 14, 44, 16, 100, 20, C.noir },
		{ "PiedG", 58, 14, 44, 20, 120, 8, C.peau },
		{ "JambeD", 88, 14, 44, 16, 100, 20, C.noir },
		{ "PiedD", 88, 14, 44, 20, 120, 8, C.peau },
		{ "Bambou", 104, 4, 100, 4, 46, 70, C.bambou },
		{ "BambouNoeud1", 103, 6, 99, 6, 70, 2, C.noeud },
		{ "BambouNoeud2", 103, 6, 99, 6, 94, 2, C.noeud },
		{ "BambouFeuille", 108, 8, 100, 4, 44, 4, C.noeud },
	}
	yeux(l, 70, 85, 110, 45, 5, C.oeil)
	ANIMAUX.Gorille =
		{ rang = 7, rarete = "Epique", nom = "Gorille", phrase = "Une pousse de bambou pour le goûter", parties = l }
end

-- 8. Tigre (Mythique) : il se rafraîchit les pattes dans une flaque
do
	local C =
		{ orange = "#E8781E", blanc = "#F6F0E6", noir = "#1E1A18", nez = "#D98A7A", eau = "#7CC8F0", eauC = "#B8E4FA" }
	C.oeil = "#3A3018"
	local l = {
		{ "Corps", 60, 40, 28, 76, 64, 32, C.orange },
		{ "Ventre", 59, 42, 36, 60, 93, 4, C.blanc },
		{ "Cou", 64, 32, 96, 14, 54, 24, C.orange },
		{ "Tete", 60, 40, 104, 26, 42, 30, C.orange },
		{ "JoueG", 58, 10, 112, 19, 58, 16, C.blanc },
		{ "JoueD", 92, 10, 112, 19, 58, 16, C.blanc },
		{ "Museau", 70, 20, 130, 8, 56, 14, C.blanc },
		{ "Nez", 75, 10, 138, 2, 56, 5, C.nez },
		{ "Bouche", 79, 2, 138, 1, 61, 5, C.noir },
		{ "TacheYeuxG", 64, 8, 130, 1, 46, 4, C.blanc },
		{ "TacheYeuxD", 88, 8, 130, 1, 46, 4, C.blanc },
		{ "OreilleG", 62, 10, 108, 6, 34, 10, C.orange },
		{ "OreilleGDos", 62, 10, 107, 1, 34, 10, C.noir },
		{ "OreilleGInt", 64, 6, 114, 1, 36, 7, C.blanc },
		{ "OreilleD", 88, 10, 108, 6, 34, 10, C.orange },
		{ "OreilleDDos", 88, 10, 107, 1, 34, 10, C.noir },
		{ "OreilleDInt", 90, 6, 114, 1, 36, 7, C.blanc },
		{ "RayureG1", 59, 1, 38, 4, 64, 22, C.noir },
		{ "RayureG2", 59, 1, 54, 4, 64, 26, C.noir },
		{ "RayureG3", 59, 1, 70, 4, 64, 22, C.noir },
		{ "RayureG4", 59, 1, 86, 4, 64, 24, C.noir },
		{ "RayureD1", 100, 1, 42, 4, 64, 24, C.noir },
		{ "RayureD2", 100, 1, 58, 4, 64, 22, C.noir },
		{ "RayureD3", 100, 1, 74, 4, 64, 26, C.noir },
		{ "RayureD4", 100, 1, 90, 4, 64, 20, C.noir },
		{ "RayureDos1", 64, 32, 40, 4, 63, 1, C.noir },
		{ "RayureDos2", 64, 32, 56, 4, 63, 1, C.noir },
		{ "RayureDos3", 64, 32, 72, 4, 63, 1, C.noir },
		{ "RayureDos4", 64, 32, 88, 4, 63, 1, C.noir },
		{ "RayureFront1", 74, 3, 110, 3, 41, 1, C.noir },
		{ "RayureFront2", 83, 3, 110, 3, 41, 1, C.noir },
		{ "RayureTeteG", 59, 1, 106, 6, 48, 3, C.noir },
		{ "RayureTeteD", 100, 1, 106, 6, 48, 3, C.noir },
		{ "PatteAvG", 62, 10, 92, 10, 96, 32, C.orange },
		{ "PatteAvD", 88, 10, 92, 10, 96, 32, C.orange },
		{ "CuisseArG", 58, 12, 30, 18, 76, 24, C.orange },
		{ "CuisseArD", 90, 12, 30, 18, 76, 24, C.orange },
		{ "PatteArG", 62, 10, 32, 10, 96, 32, C.orange },
		{ "PatteArD", 88, 10, 32, 10, 96, 32, C.orange },
		{ "Queue1", 78, 4, 12, 16, 70, 4, C.orange },
		{ "Queue2", 78, 4, 8, 6, 72, 22, C.orange },
		{ "QueueAnneau", 77, 6, 7, 8, 86, 3, C.noir },
		{ "QueueBout", 78, 4, 8, 6, 94, 6, C.noir },
		{ "Flaque", 52, 56, 82, 40, 127, 1, C.eau },
		{ "FlaqueReflet", 60, 12, 110, 8, 126, 1, C.eauC },
	}
	yeux(l, 64, 89, 131, 51, 7, C.oeil)
	ANIMAUX.Tigre = {
		rang = 8,
		rarete = "Mythique",
		nom = "Tigre",
		phrase = "Il se rafraîchit les pattes dans une flaque",
		parties = l,
	}
end

-- 9. Jaguar noir (Secret) : la légende noire de la jungle, aux yeux d'or
do
	local C = {
		noir = "#1E1C22",
		clair = "#2E2A32",
		rosette = "#3A3640",
		nez = "#3A3238",
		oeil = "#F2D04A",
		pupille = "#1B1B22",
	}
	C.pied, C.chapeau = "#DDE8F0", "#6EE7FF"
	local l = {
		{ "Corps", 66, 28, 30, 64, 74, 24, C.noir },
		{ "Ventre", 65, 30, 36, 52, 95, 4, C.clair },
		{ "Poitrail", 70, 20, 93, 3, 80, 18, C.clair },
		{ "Cou", 69, 22, 86, 14, 64, 18, C.noir },
		{ "Tete", 66, 28, 96, 22, 52, 24, C.noir },
		{ "Museau", 72, 16, 118, 8, 62, 12, C.clair },
		{ "Nez", 76, 8, 126, 2, 62, 5, C.nez },
		{ "Bouche", 79, 2, 126, 1, 67, 4, C.rosette },
		{ "OreilleG", 66, 8, 100, 5, 46, 7, C.noir },
		{ "OreilleGInt", 67, 6, 105, 1, 47, 5, C.clair },
		{ "OreilleD", 86, 8, 100, 5, 46, 7, C.noir },
		{ "OreilleDInt", 87, 6, 105, 1, 47, 5, C.clair },
		{ "OeilG", 67, 6, 113, 6, 56, 6, C.oeil, NEON },
		{ "PupilleG", 69, 2, 119, 1, 56, 6, C.pupille },
		{ "OeilD", 88, 6, 113, 6, 56, 6, C.oeil, NEON },
		{ "PupilleD", 90, 2, 119, 1, 56, 6, C.pupille },
		{ "RosetteG1", 65, 1, 38, 6, 78, 6, C.rosette },
		{ "RosetteG2", 65, 1, 52, 6, 86, 6, C.rosette },
		{ "RosetteG3", 65, 1, 66, 6, 78, 6, C.rosette },
		{ "RosetteG4", 65, 1, 80, 6, 86, 6, C.rosette },
		{ "RosetteD1", 94, 1, 44, 6, 84, 6, C.rosette },
		{ "RosetteD2", 94, 1, 58, 6, 77, 6, C.rosette },
		{ "RosetteD3", 94, 1, 72, 6, 86, 6, C.rosette },
		{ "RosetteD4", 94, 1, 84, 6, 78, 6, C.rosette },
		{ "RosetteDos1", 74, 5, 44, 5, 73, 1, C.rosette },
		{ "RosetteDos2", 82, 5, 60, 5, 73, 1, C.rosette },
		{ "RosetteDos3", 76, 5, 76, 5, 73, 1, C.rosette },
		{ "PatteAvG", 67, 8, 84, 8, 98, 30, C.noir },
		{ "PatteAvD", 85, 8, 84, 8, 98, 30, C.noir },
		{ "CuisseArG", 64, 10, 32, 16, 82, 18, C.noir },
		{ "CuisseArD", 86, 10, 32, 16, 82, 18, C.noir },
		{ "PatteArG", 67, 8, 34, 8, 98, 30, C.noir },
		{ "PatteArD", 85, 8, 34, 8, 98, 30, C.noir },
		{ "Queue1", 78, 4, 14, 16, 80, 4, C.noir },
		{ "Queue2", 78, 4, 8, 6, 82, 24, C.noir },
		{ "QueueBout", 78, 4, 2, 8, 102, 4, C.noir },
		{ "ChampignonPied1", 54, 3, 98, 3, 122, 6, C.pied },
		{ "ChampignonChapeau1", 51, 9, 95, 9, 118, 4, C.chapeau, NEON },
		{ "ChampignonPied2", 104, 3, 60, 3, 123, 5, C.pied },
		{ "ChampignonChapeau2", 101, 9, 57, 9, 120, 3, C.chapeau, NEON },
	}
	ANIMAUX.JaguarNoir = {
		rang = 0,
		rarete = "Secret",
		nom = "Jaguar noir",
		phrase = "La légende noire de la jungle, aux yeux d'or",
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
	m:SetAttribute("Zone", 7)
	m:SetAttribute("Rang", a.rang)
	m:SetAttribute("Rarete", a.rarete)
	m.Parent = dossier
	table.insert(bilan, id .. "=" .. #a.parties)
end
table.sort(bilan)
return table.concat(bilan, ", ")
