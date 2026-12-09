--!nocheck
-- T-612 (partie animaux) : construit les 9 animaux de la zone 12 (Bonbons).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 12 seulement.
-- AJOUTER = false : aperçu dans ServerStorage.AnimauxApercu, hors du jeu. AJOUTER = true : ReplicatedStorage.Assets.Animaux
-- (à faire en accord avec P1, qui refait le format des plans d'animaux : taille selon le rang, articulations).
--
-- Style « réaliste féerique » (choix de Loucas, 2026-12-07, comme la zone 11) : vraies proportions et vrais pelages,
-- faits de bonbons (gomme, guimauve, réglisse, caramel, chocolat, glace). Yeux lisibles (reflet blanc), pas de joues roses.
-- Ils sont posés directement au sol, sans biscuit, pastille ni gaufrette (choix de Loucas, 2026-12-09).
--
-- Même repère que animaux_z10 et z11 : chaque Part est décrite vue de face (fx, fw), vue de profil (pz, pw),
-- hauteur (haut, h), en pixels de planche (sol à y = 128). 20 px = 1 stud. L'animal regarde vers -Z (pz grand = devant).
-- Ce fichier est aussi la source de la planche : assets/plans/planche_animaux.ps1 le relit. Garder le format des lignes :
--   { "Nom", fx, fw, pz, pw, haut, h, C.couleur[, NEON] }   et   yeux(l, fxG, fxD, zAvant, haut, taille[, C.couleur])
-- Les détails dépassent d'au moins 1 px de la pièce qu'ils couvrent : jamais deux faces dans le même plan.

local AJOUTER = false
local ZONE = 12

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
-- devant l'œil, en haut vers l'extérieur
local function yeux(l, fxG, fxD, zAvant, haut, t, couleur)
	local c = couleur or OEIL
	table.insert(l, { "OeilG", fxG, t, zAvant - t, t, haut, t, c })
	table.insert(l, { "OeilD", fxD, t, zAvant - t, t, haut, t, c })
	table.insert(l, { "RefletG", fxG + 1, 2, zAvant, 1, haut + 1, 2, REFLET, NEON })
	table.insert(l, { "RefletD", fxD + t - 3, 2, zAvant, 1, haut + 1, 2, REFLET, NEON })
end

local ANIMAUX = {}

-- 1. Ourson gélifié (Commun) : un ourson tout en gomme sucrée, sur un biscuit glacé
do
	local C = { gomme = "#E8484A", gommeC = "#FF8A8A", gommeF = "#A82830", sucre = "#FFFFFF" }
	C.biscuit, C.glacage, C.verm1, C.verm2 = "#D8A868", "#FFC8DC", "#5AC8F0", "#FFE070"
	local l = {
		{ "Corps", 66, 28, 54, 36, 94, 22, C.gomme },
		{ "Brillant", 70, 6, 60, 10, 93, 1, C.gommeC },
		{ "Tete", 68, 24, 86, 18, 80, 22, C.gomme },
		{ "BrillantTete", 71, 5, 90, 6, 79, 1, C.gommeC },
		{ "Museau", 74, 12, 104, 6, 90, 9, C.gommeC },
		{ "Nez", 77, 6, 110, 1, 90, 3, C.gommeF },
		{ "OreilleG", 67, 7, 92, 5, 74, 7, C.gomme },
		{ "OreilleD", 86, 7, 92, 5, 74, 7, C.gomme },
		{ "PatteAvG", 67, 8, 80, 8, 116, 12, C.gomme },
		{ "PatteAvD", 85, 8, 80, 8, 116, 12, C.gomme },
		{ "PatteArG", 67, 8, 56, 8, 116, 12, C.gomme },
		{ "PatteArD", 85, 8, 56, 8, 116, 12, C.gomme },
		{ "Queue", 77, 6, 50, 4, 98, 6, C.gomme },
		{ "Sucre1", 65, 1, 66, 2, 100, 2, C.sucre },
		{ "Sucre2", 94, 1, 74, 2, 106, 2, C.sucre },
		{ "Sucre3", 84, 2, 72, 2, 93, 1, C.sucre },
	}
	yeux(l, 70, 86, 105, 86, 4)
	ANIMAUX.OursonGelifie =
		{ rang = 1, rarete = "Commun", nom = "Ourson gélifié", phrase = "Tout en gomme sucrée", parties = l }
end

-- 2. Chaton guimauve (Commun) : assis à côté d'un cube de guimauve rose
do
	local C = { blanc = "#FFF4F6", creme = "#FFFFFF", rose = "#F48AA8", roseC = "#FFC8D8" }
	C.biscuit, C.glacage, C.verm1, C.verm2 = "#D8A868", "#B8F0D8", "#FF8AC0", "#FFE070"
	local l = {
		{ "Corps", 68, 24, 56, 26, 96, 32, C.blanc },
		{ "Poitrail", 72, 16, 81, 2, 100, 22, C.creme },
		{ "Tete", 66, 28, 66, 22, 72, 24, C.blanc },
		{ "Museau", 74, 12, 88, 3, 84, 8, C.creme },
		{ "Nez", 78, 4, 91, 1, 84, 3, C.rose },
		{ "OreilleG", 67, 8, 72, 6, 64, 9, C.blanc },
		{ "OreilleGInt", 68, 6, 78, 1, 66, 6, C.rose },
		{ "OreilleD", 85, 8, 72, 6, 64, 9, C.blanc },
		{ "OreilleDInt", 86, 6, 78, 1, 66, 6, C.rose },
		{ "Rayure1", 76, 8, 70, 10, 71, 1, C.roseC },
		{ "Rayure2", 67, 1, 60, 4, 102, 10, C.roseC },
		{ "Rayure3", 92, 1, 66, 4, 106, 10, C.roseC },
		{ "PatteG", 71, 6, 76, 6, 114, 14, C.blanc },
		{ "PatteD", 83, 6, 76, 6, 114, 14, C.blanc },
		{ "CuisseG", 66, 6, 58, 16, 114, 14, C.blanc },
		{ "CuisseD", 88, 6, 58, 16, 114, 14, C.blanc },
		{ "Queue", 77, 6, 44, 12, 122, 6, C.blanc },
		{ "QueueBout", 76, 8, 40, 5, 121, 7, C.rose },
		{ "Guimauve", 92, 8, 84, 8, 120, 8, C.roseC },
	}
	yeux(l, 69, 84, 89, 78, 6)
	ANIMAUX.ChatonGuimauve =
		{ rang = 2, rarete = "Commun", nom = "Chaton guimauve", phrase = "Doux comme la guimauve", parties = l }
end

-- 3. Escargot sucre d'orge (Peu commun) : sa coquille est un sucre d'orge
do
	local C = { peau = "#F0C8A8", peauF = "#C89070", blanc = "#FFF6F0", rouge = "#E0303A" }
	C.biscuit, C.glacage, C.verm1 = "#D8A868", "#FFC8DC", "#5AC8F0"
	local l = {
		{ "Corps", 72, 16, 40, 56, 118, 10, C.peau },
		{ "Cou", 73, 14, 84, 10, 102, 18, C.peau },
		{ "Tete", 72, 16, 88, 12, 94, 14, C.peau },
		{ "CorneG", 74, 2, 94, 2, 80, 14, C.peau },
		{ "CorneGBout", 73, 4, 93, 4, 78, 4, C.peauF },
		{ "CorneD", 84, 2, 94, 2, 80, 14, C.peau },
		{ "CorneDBout", 83, 4, 93, 4, 78, 4, C.peauF },
		{ "Coquille", 64, 32, 46, 38, 76, 42, C.blanc },
		{ "Rayure1", 63, 34, 50, 4, 75, 42, C.rouge },
		{ "Rayure2", 63, 34, 60, 4, 75, 42, C.rouge },
		{ "Rayure3", 63, 34, 70, 4, 75, 42, C.rouge },
		{ "Rayure4", 63, 34, 79, 4, 75, 42, C.rouge },
		{ "SpiraleG", 62, 2, 62, 14, 90, 14, C.blanc },
		{ "SpiraleGCoeur", 61, 1, 66, 6, 94, 6, C.rouge },
		{ "SpiraleD", 96, 2, 62, 14, 90, 14, C.blanc },
		{ "SpiraleDCoeur", 98, 1, 66, 6, 94, 6, C.rouge },
	}
	yeux(l, 73, 83, 101, 98, 4)
	ANIMAUX.EscargotSucreDOrge = {
		rang = 3,
		rarete = "PeuCommun",
		nom = "Escargot sucre d'orge",
		phrase = "Sa coquille est un sucre d'orge",
		parties = l,
	}
end

-- 4. Grenouille réglisse (Peu commun) : noire et brillante, assise sur une pastille à la menthe
do
	local C = { noir = "#24202A", noirC = "#3A3442", rose = "#FF9AC8", jaune = "#FFE070", dore = "#E8B040" }
	C.menthe, C.mentheF, C.sucre = "#8FE0B8", "#5CC898", "#FFFFFF"
	local l = {
		{ "Corps", 64, 32, 52, 34, 102, 24, C.noir },
		{ "VentreRose", 68, 24, 85, 2, 110, 8, C.rose },
		{ "VentreJaune", 68, 24, 85, 2, 118, 6, C.jaune },
		{ "Tete", 62, 36, 74, 20, 92, 18, C.noir },
		{ "Bouche", 64, 32, 94, 1, 104, 2, C.rose },
		{ "BosseG", 62, 12, 80, 10, 84, 10, C.noir },
		{ "BosseD", 86, 12, 80, 10, 84, 10, C.noir },
		{ "IrisG", 63, 10, 89, 1, 85, 10, C.dore },
		{ "IrisD", 87, 10, 89, 1, 85, 10, C.dore },
		{ "MainG", 66, 8, 86, 8, 124, 4, C.noir },
		{ "MainD", 86, 8, 86, 8, 124, 4, C.noir },
		{ "CuisseG", 58, 10, 54, 20, 110, 16, C.noirC },
		{ "PiedG", 56, 12, 60, 18, 126, 2, C.noir },
		{ "CuisseD", 92, 10, 54, 20, 110, 16, C.noirC },
		{ "PiedD", 92, 12, 60, 18, 126, 2, C.noir },
		{ "Grain1", 70, 2, 70, 2, 101, 1, C.sucre },
		{ "Grain2", 84, 2, 60, 2, 101, 1, C.sucre },
		{ "Grain3", 76, 2, 82, 2, 91, 1, C.sucre },
	}
	yeux(l, 64, 88, 91, 86, 8)
	ANIMAUX.GrenouilleReglisse = {
		rang = 4,
		rarete = "PeuCommun",
		nom = "Grenouille réglisse",
		phrase = "Noire et brillante comme la réglisse",
		parties = l,
	}
end

-- 5. Poney sucette (Rare) : une crinière aux couleurs des sucettes, et sa sucette plantée à côté
do
	local C = { robe = "#F4E4F4", robeF = "#E0C8E8", museau = "#F0C0D8", naseau = "#B88898", sabot = "#B888C8" }
	C.rose, C.bleu, C.jaune, C.blanc = "#FF8AC0", "#8AD8FF", "#FFE070", "#FFFFFF"
	C.biscuit, C.glacage = "#D8A868", "#FFC8DC"
	local l = {
		{ "Corps", 66, 28, 44, 48, 86, 26, C.robe },
		{ "Ventre", 65, 30, 50, 36, 110, 4, C.robeF },
		{ "Tete", 70, 20, 96, 16, 56, 18, C.robe },
		{ "Museau", 72, 16, 110, 10, 64, 12, C.museau },
		{ "Naseaux", 74, 12, 120, 1, 68, 3, C.naseau },
		{ "OreilleG", 71, 4, 100, 4, 50, 8, C.robe },
		{ "OreilleD", 85, 4, 100, 4, 50, 8, C.robe },
		{ "Toupet", 74, 12, 110, 4, 54, 8, C.jaune },
		{ "PatteAvG", 68, 7, 82, 7, 112, 12, C.robe },
		{ "SabotAvG", 68, 7, 82, 8, 124, 4, C.sabot },
		{ "PatteAvD", 85, 7, 82, 7, 112, 12, C.robe },
		{ "SabotAvD", 85, 7, 82, 8, 124, 4, C.sabot },
		{ "CuisseArG", 65, 9, 46, 14, 94, 20, C.robe },
		{ "PatteArG", 68, 7, 48, 7, 112, 12, C.robe },
		{ "SabotArG", 68, 7, 48, 8, 124, 4, C.sabot },
		{ "CuisseArD", 86, 9, 46, 14, 94, 20, C.robe },
		{ "PatteArD", 85, 7, 48, 7, 112, 12, C.robe },
		{ "SabotArD", 85, 7, 48, 8, 124, 4, C.sabot },
		{ "Queue1", 75, 10, 36, 8, 88, 14, C.rose },
		{ "Queue2", 74, 12, 32, 8, 100, 20, C.bleu },
		{ "Baton", 104, 2, 64, 2, 86, 42, C.blanc },
		{ "Sucette", 96, 18, 62, 6, 68, 18, C.rose },
		{ "Spirale1", 100, 10, 68, 1, 72, 10, C.blanc },
		{ "Spirale2", 103, 4, 69, 1, 75, 4, C.jaune },
	}
	yeux(l, 69, 86, 113, 59, 5)
	-- Cou penché (demande de KHALDI, 2026-12-09) : de l'épaule au dessous de la tête au lieu d'une colonne de cubes
	local A, B = { 86, 38 }, { 102, 62 }
	incline(l, "Cou", 70, 20, A, B, 14, 0, nil, nil, C.robe)
	incline(l, "CouBase", 69, 22, A, B, 18, 0, 0, 8, C.robe)
	incline(l, "Criniere1", 76, 8, A, B, 6, -10, 0, 14, C.rose)
	incline(l, "Criniere2", 76, 8, A, B, 6, -9, 14, 30, C.bleu)
	ANIMAUX.PoneySucette = {
		rang = 5,
		rarete = "Rare",
		nom = "Poney sucette",
		phrase = "Sa crinière a le goût des sucettes",
		parties = l,
	}
end

-- 6. Écureuil caramel (Rare) : il serre une praline dorée, la queue nappée de caramel
do
	local C = { caramel = "#C87830", caramelC = "#E8A050", caramelF = "#8A4A1A", creme = "#F8E4C0", nez = "#3A2418" }
	C.dore, C.biscuit, C.glacage = "#E8B040", "#D8A868", "#7A4A2A"
	local l = {
		{ "Corps", 68, 24, 56, 24, 98, 30, C.caramel },
		{ "Ventre", 72, 16, 79, 2, 102, 22, C.creme },
		{ "Tete", 68, 24, 70, 20, 76, 24, C.caramel },
		{ "Museau", 74, 12, 90, 4, 88, 8, C.creme },
		{ "Nez", 78, 4, 94, 1, 88, 3, C.nez },
		{ "OreilleG", 69, 5, 74, 5, 66, 10, C.caramel },
		{ "PlumetG", 69, 5, 75, 3, 62, 4, C.caramelF },
		{ "OreilleD", 86, 5, 74, 5, 66, 10, C.caramel },
		{ "PlumetD", 86, 5, 75, 3, 62, 4, C.caramelF },
		{ "MainG", 71, 6, 82, 8, 106, 6, C.caramel },
		{ "MainD", 83, 6, 82, 8, 106, 6, C.caramel },
		{ "Praline", 75, 10, 88, 8, 104, 8, C.dore },
		{ "CuisseG", 66, 6, 58, 18, 114, 14, C.caramel },
		{ "CuisseD", 88, 6, 58, 18, 114, 14, C.caramel },
		{ "PiedG", 66, 8, 72, 14, 124, 4, C.caramelF },
		{ "PiedD", 86, 8, 72, 14, 124, 4, C.caramelF },
		{ "Queue1", 72, 16, 44, 12, 94, 30, C.caramel },
		{ "Queue2", 71, 18, 40, 14, 68, 28, C.caramel },
		{ "Queue3", 72, 16, 46, 12, 58, 12, C.caramelC },
		{ "Coulure1", 70, 2, 46, 4, 70, 14, C.caramelF },
		{ "Coulure2", 88, 2, 42, 4, 74, 10, C.caramelF },
	}
	yeux(l, 69, 85, 91, 82, 5)
	ANIMAUX.EcureuilCaramel =
		{ rang = 6, rarete = "Rare", nom = "Écureuil caramel", phrase = "Il serre une praline dorée", parties = l }
end

-- 7. Licorne barbe à papa (Épique) : crinière et queue en barbe à papa, corne dorée
do
	local C = { blanc = "#F8F6FA", ombre = "#E4E0EE", naseau = "#D8B8C8", sabot = "#F0A8C8" }
	C.rose, C.bleu, C.dore, C.doreF, C.doreC = "#FFB8D8", "#A8E0FF", "#F2C84A", "#C8962A", "#FFF0A0"
	C.socle, C.socleF = "#FFC0DC", "#F098C0"
	local l = {
		{ "Corps", 66, 28, 40, 56, 74, 28, C.blanc },
		{ "Ventre", 65, 30, 46, 44, 100, 4, C.ombre },
		{ "Tete", 70, 20, 102, 16, 34, 18, C.blanc },
		{ "Museau", 72, 16, 116, 12, 42, 12, C.blanc },
		{ "Naseaux", 74, 12, 128, 1, 46, 4, C.naseau },
		{ "OreilleG", 71, 4, 104, 4, 26, 9, C.blanc },
		{ "OreilleD", 85, 4, 104, 4, 26, 9, C.blanc },
		{ "Corne1", 77, 6, 110, 6, 22, 12, C.dore },
		{ "Corne2", 78, 4, 111, 4, 14, 8, C.dore },
		{ "Corne3", 79, 2, 112, 2, 8, 6, C.doreC },
		{ "CorneSpirale", 76, 8, 112, 2, 26, 2, C.doreF },
		{ "Toupet", 74, 12, 116, 4, 34, 6, C.rose },
		{ "PatteAvG", 68, 7, 86, 7, 102, 22, C.blanc },
		{ "SabotAvG", 68, 7, 86, 8, 124, 4, C.sabot },
		{ "PatteAvD", 85, 7, 86, 7, 102, 22, C.blanc },
		{ "SabotAvD", 85, 7, 86, 8, 124, 4, C.sabot },
		{ "CuisseArG", 65, 9, 42, 16, 84, 22, C.blanc },
		{ "PatteArG", 68, 7, 46, 7, 102, 22, C.blanc },
		{ "SabotArG", 68, 7, 46, 8, 124, 4, C.sabot },
		{ "CuisseArD", 86, 9, 42, 16, 84, 22, C.blanc },
		{ "PatteArD", 85, 7, 46, 7, 102, 22, C.blanc },
		{ "SabotArD", 85, 7, 46, 8, 124, 4, C.sabot },
		{ "Queue1", 74, 12, 30, 10, 74, 18, C.rose },
		{ "Queue2", 73, 14, 24, 10, 90, 24, C.bleu },
		{ "Queue3", 75, 10, 26, 8, 112, 10, C.rose },
		{ "Paillette1", 64, 2, 70, 2, 78, 2, C.doreC, NEON },
		{ "Paillette2", 94, 2, 56, 2, 82, 2, C.doreC, NEON },
	}
	yeux(l, 69, 86, 119, 37, 5)
	-- Cou penché (demande de KHALDI, 2026-12-09) : de l'épaule au dessous de la tête au lieu d'une colonne de cubes
	local A, B = { 90, 48 }, { 109, 82 }
	incline(l, "Cou", 71, 18, A, B, 14, 0, nil, nil, C.blanc)
	incline(l, "CouBase", 70, 20, A, B, 20, 0, 0, 14, C.blanc)
	incline(l, "Criniere1", 74, 12, A, B, 8, -12, 0, 20, C.rose)
	incline(l, "Criniere2", 75, 10, A, B, 7, -9.5, 20, 42, C.bleu)
	incline(l, "Criniere3", 72, 4, A, B, 6, -10, 6, 16, C.bleu)
	incline(l, "Paillette3", 71, 2, A, B, 2, -13, 11, 13, C.doreC)
	ANIMAUX.LicorneBarbeAPapa = {
		rang = 7,
		rarete = "Epique",
		nom = "Licorne barbe à papa",
		phrase = "Une crinière en barbe à papa",
		parties = l,
	}
end

-- 8. Dragon chocolat (Mythique) : un dragon en chocolat praliné, filets de chocolat blanc
do
	local C = { choco = "#6A3A22", chocoF = "#40220F", lait = "#9A5A32", blanc = "#F4E4C8", caramel = "#D89040" }
	C.biscuit, C.biscuitF = "#D8A868", "#B88848"
	local l = {
		{ "Corps", 64, 32, 40, 54, 76, 28, C.choco },
		{ "Ventre", 66, 28, 48, 42, 102, 4, C.blanc },
		{ "Poitrail", 70, 20, 92, 6, 78, 24, C.blanc },
		{ "Filet1", 63, 34, 60, 2, 75, 1, C.blanc },
		{ "Filet2", 63, 34, 74, 2, 75, 1, C.blanc },
		{ "Cou", 70, 20, 90, 14, 56, 24, C.choco },
		{ "Tete", 68, 24, 98, 20, 40, 20, C.choco },
		{ "Museau", 71, 18, 116, 14, 48, 12, C.choco },
		{ "NaseauG", 73, 3, 130, 1, 50, 3, C.chocoF },
		{ "NaseauD", 84, 3, 130, 1, 50, 3, C.chocoF },
		{ "CorneG", 69, 4, 100, 4, 28, 14, C.blanc },
		{ "CorneGBout", 69, 4, 96, 4, 24, 6, C.blanc },
		{ "CorneD", 87, 4, 100, 4, 28, 14, C.blanc },
		{ "CorneDBout", 87, 4, 96, 4, 24, 6, C.blanc },
		{ "Crete1", 78, 4, 50, 6, 70, 7, C.caramel },
		{ "Crete2", 78, 4, 64, 6, 70, 7, C.caramel },
		{ "Crete3", 78, 4, 78, 6, 70, 7, C.caramel },
		{ "Crete4", 78, 4, 94, 6, 50, 7, C.caramel },
		{ "AileG1", 52, 12, 52, 40, 48, 24, C.lait },
		{ "AileG2", 40, 14, 46, 38, 32, 30, C.lait },
		{ "AileG3", 30, 12, 40, 34, 18, 30, C.lait },
		{ "AileGBord", 29, 14, 39, 36, 16, 4, C.chocoF },
		{ "AileD1", 96, 12, 52, 40, 48, 24, C.lait },
		{ "AileD2", 106, 14, 46, 38, 32, 30, C.lait },
		{ "AileD3", 118, 12, 40, 34, 18, 30, C.lait },
		{ "AileDBord", 117, 14, 39, 36, 16, 4, C.chocoF },
		{ "PatteAvG", 67, 8, 84, 8, 104, 20, C.choco },
		{ "GriffeAvG", 66, 10, 86, 9, 124, 4, C.blanc },
		{ "PatteAvD", 85, 8, 84, 8, 104, 20, C.choco },
		{ "GriffeAvD", 84, 10, 86, 9, 124, 4, C.blanc },
		{ "CuisseArG", 62, 10, 42, 18, 84, 22, C.choco },
		{ "PatteArG", 66, 8, 44, 8, 104, 20, C.choco },
		{ "GriffeArG", 65, 10, 44, 10, 124, 4, C.blanc },
		{ "CuisseArD", 88, 10, 42, 18, 84, 22, C.choco },
		{ "PatteArD", 86, 8, 44, 8, 104, 20, C.choco },
		{ "GriffeArD", 85, 10, 44, 10, 124, 4, C.blanc },
		{ "Queue1", 74, 12, 26, 14, 88, 10, C.choco },
		{ "Queue2", 76, 8, 14, 12, 96, 8, C.choco },
		{ "Queue3", 77, 6, 6, 8, 102, 6, C.choco },
		{ "QueuePointe", 75, 10, 2, 6, 100, 10, C.caramel },
	}
	yeux(l, 67, 88, 119, 44, 5)
	ANIMAUX.DragonChocolat = {
		rang = 8,
		rarete = "Mythique",
		nom = "Dragon chocolat",
		phrase = "Un dragon en chocolat praliné",
		parties = l,
	}
end

-- 9. Hippo glace (Secret) : une glace à la fraise qui ne fond jamais, cerise sur la tête, sur une gaufrette
do
	local C = { fraise = "#FFB0C8", fraiseF = "#F890B0", vanille = "#FFF4D8", narine = "#5A3A2A" }
	C.cerise, C.tige, C.gaufre, C.gaufreF = "#E02040", "#4A8A3A", "#E0A860", "#B87838"
	C.bleu, C.jaune, C.vert, C.blanc = "#5AC8F0", "#FFE070", "#7AE08A", "#FFFFFF"
	local l = {
		{ "Corps", 54, 52, 40, 74, 74, 40, C.fraise },
		{ "Ventre", 56, 48, 46, 64, 112, 4, C.fraiseF },
		{ "Coulure1", 53, 4, 60, 4, 108, 10, C.fraise },
		{ "Coulure2", 103, 4, 80, 4, 108, 12, C.fraise },
		{ "Coulure3", 53, 4, 96, 4, 108, 8, C.fraise },
		{ "Tete", 58, 44, 108, 22, 66, 36, C.vanille },
		{ "Museau", 56, 48, 126, 14, 80, 26, C.vanille },
		{ "NarineG", 62, 6, 140, 1, 84, 4, C.narine },
		{ "NarineD", 92, 6, 140, 1, 84, 4, C.narine },
		{ "Bouche", 55, 50, 132, 8, 98, 2, C.fraiseF },
		{ "OreilleG", 60, 8, 112, 4, 60, 8, C.vanille },
		{ "OreilleD", 92, 8, 112, 4, 60, 8, C.vanille },
		{ "Cerise", 76, 8, 116, 8, 56, 10, C.cerise },
		{ "CeriseTige", 79, 2, 120, 2, 48, 8, C.tige },
		{ "PatteAvG", 60, 12, 96, 12, 112, 16, C.fraise },
		{ "PatteAvD", 88, 12, 96, 12, 112, 16, C.fraise },
		{ "PatteArG", 60, 12, 46, 12, 112, 16, C.fraise },
		{ "PatteArD", 88, 12, 46, 12, 112, 16, C.fraise },
		{ "Queue", 77, 6, 36, 4, 82, 10, C.fraise },
		{ "Vermicelle1", 62, 4, 60, 2, 73, 1, C.bleu, NEON },
		{ "Vermicelle2", 86, 4, 72, 2, 73, 1, C.jaune, NEON },
		{ "Vermicelle3", 70, 2, 90, 4, 73, 1, C.vert, NEON },
		{ "Vermicelle4", 92, 2, 50, 4, 73, 1, C.blanc, NEON },
		{ "Vermicelle5", 64, 4, 116, 2, 65, 1, C.bleu, NEON },
		{ "Vermicelle6", 90, 2, 122, 4, 65, 1, C.jaune, NEON },
	}
	yeux(l, 62, 90, 131, 70, 6)
	ANIMAUX.HippoGlace = {
		rang = 0,
		rarete = "Secret",
		nom = "Hippo glace",
		phrase = "Une glace à la fraise qui ne fond jamais",
		parties = l,
	}
end

-- Construction
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local dossier
if AJOUTER then
	local assets = RS:FindFirstChild("Assets") or Instance.new("Folder")
	assets.Name = "Assets"
	assets.Parent = RS
	dossier = assets:FindFirstChild("Animaux")
	if not dossier then
		dossier = Instance.new("Folder")
		dossier.Name = "Animaux"
		dossier.Parent = assets
	end
else
	dossier = SS:FindFirstChild("AnimauxApercu")
	if not dossier then
		dossier = Instance.new("Folder")
		dossier.Name = "AnimauxApercu"
		dossier.Parent = SS
	end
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
	m:SetAttribute("Zone", ZONE)
	m:SetAttribute("Rang", a.rang)
	m:SetAttribute("Rarete", a.rarete)
	m.Parent = dossier
	table.insert(bilan, id .. "=" .. #a.parties)
end
table.sort(bilan)
return table.concat(bilan, ", ")
