--!nocheck
-- T-618 (partie animaux) : construit les 9 animaux de la zone 18 (Lune).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 18 seulement.
-- AJOUTER = false : aperçu dans ServerStorage.AnimauxApercu, hors du jeu. AJOUTER = true : ReplicatedStorage.Assets.Animaux
-- (à faire en accord avec P1, qui refait le format des plans d'animaux : taille selon le rang, articulations).
--
-- Style « réaliste féerique » (choix de Loucas, 2026-12-07, comme les zones 11 à 17) : vraies proportions et vrais pelages,
-- de la Lune (gris lunaire et blanc, lueurs bleu pâle et poussière d'étoiles en Neon). Yeux lisibles (reflet blanc), pas de joues roses.
-- Ils sont posés directement au sol, sans socle (choix de Loucas, 2026-12-09).
--
-- Même repère que animaux_z10 et z11 : chaque Part est décrite vue de face (fx, fw), vue de profil (pz, pw),
-- hauteur (haut, h), en pixels de planche (sol à y = 128). 20 px = 1 stud. L'animal regarde vers -Z (pz grand = devant).
-- Ce fichier est aussi la source de la planche : assets/plans/planche_animaux.ps1 le relit. Garder le format des lignes :
--   { "Nom", fx, fw, pz, pw, haut, h, C.couleur[, NEON] }   et   yeux(l, fxG, fxD, zAvant, haut, taille[, C.couleur])
-- Les détails dépassent d'au moins 1 px de la pièce qu'ils couvrent : jamais deux faces dans le même plan.

local AJOUTER = false
local ZONE = 18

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

-- 1. Tardigrade lunaire (Commun) : un gros tardigrade gris-bleu, plissé, à huit pattes courtes et taches qui luisent
do
	local C = { corps = "#B8C4D0", pli = "#8A96A4", bouche = "#5A6470", bleu = "#A0D8FF" }
	C.sol, C.poussiere, C.cratere = "#9A9AA0", "#D0D0D6", "#7A7A82"
	local l = {
		{ "Corps", 66, 28, 48, 40, 102, 22, C.corps },
		{ "Pli1", 65, 30, 58, 2, 101, 24, C.pli },
		{ "Pli2", 65, 30, 70, 2, 101, 24, C.pli },
		{ "Tete", 70, 20, 86, 10, 104, 16, C.corps },
		{ "Bouche", 76, 8, 96, 1, 110, 6, C.bouche },
		{ "PatteG1", 62, 6, 80, 6, 120, 8, C.corps },
		{ "PatteG2", 62, 6, 68, 6, 120, 8, C.corps },
		{ "PatteG3", 62, 6, 56, 6, 120, 8, C.corps },
		{ "PatteD1", 92, 6, 80, 6, 120, 8, C.corps },
		{ "PatteD2", 92, 6, 68, 6, 120, 8, C.corps },
		{ "PatteD3", 92, 6, 56, 6, 120, 8, C.corps },
		{ "PatteArG", 70, 6, 44, 6, 118, 10, C.corps },
		{ "PatteArD", 84, 6, 44, 6, 118, 10, C.corps },
		{ "Lueur1", 72, 4, 60, 4, 101, 2, C.bleu, NEON },
		{ "Lueur2", 84, 4, 76, 4, 101, 2, C.bleu, NEON },
	}
	yeux(l, 72, 85, 96, 107, 3)
	ANIMAUX.TardigradeLunaire = {
		rang = 1,
		rarete = "Commun",
		nom = "Tardigrade lunaire",
		phrase = "Il survit même dans l'espace",
		parties = l,
	}
end

-- 2. Chinchilla des cratères (Commun) : un chinchilla gris tout doux, grandes oreilles rondes, poussière d'étoile
do
	local C = { gris = "#A8A8B0", clair = "#E8E8EC", rose = "#D8B0B8", etoile = "#FFF4C0" }
	C.sol, C.poussiere, C.cratere = "#9A9AA0", "#D0D0D6", "#7A7A82"
	local l = {
		{ "Corps", 64, 32, 50, 34, 100, 28, C.gris },
		{ "Ventre", 70, 20, 84, 2, 108, 18, C.clair },
		{ "Tete", 66, 28, 76, 20, 88, 24, C.gris },
		{ "Museau", 74, 12, 96, 4, 100, 8, C.clair },
		{ "Nez", 78, 4, 100, 1, 101, 3, C.rose },
		{ "OreilleG", 64, 12, 82, 4, 72, 18, C.gris },
		{ "OreilleGInt", 66, 8, 86, 1, 74, 14, C.rose },
		{ "OreilleD", 84, 12, 82, 4, 72, 18, C.gris },
		{ "OreilleDInt", 86, 8, 86, 1, 74, 14, C.rose },
		{ "MoustacheG", 66, 8, 98, 1, 104, 1, C.clair },
		{ "MoustacheD", 86, 8, 98, 1, 104, 1, C.clair },
		{ "PatteAvG", 70, 6, 86, 6, 122, 6, C.clair },
		{ "PatteAvD", 84, 6, 86, 6, 122, 6, C.clair },
		{ "PiedArG", 62, 8, 58, 18, 126, 2, C.gris },
		{ "PiedArD", 90, 8, 58, 18, 126, 2, C.gris },
		{ "Queue", 74, 12, 32, 18, 104, 14, C.gris },
		{ "Etoile1", 63, 1, 62, 3, 106, 3, C.etoile, NEON },
		{ "Etoile2", 96, 1, 70, 3, 110, 3, C.etoile, NEON },
	}
	yeux(l, 69, 85, 96, 94, 6)
	ANIMAUX.ChinchillaDesCrateres = {
		rang = 2,
		rarete = "Commun",
		nom = "Chinchilla des cratères",
		phrase = "Il saute de cratère en cratère",
		parties = l,
	}
end

-- 3. Kangourou lunaire (Peu commun) : un kangourou gris clair dressé sur ses grands pieds, des taches qui luisent
do
	local C = { pelage = "#C8C0B8", clair = "#E8E0D8", poche = "#D8C8B8", sombre = "#3A3430", rose = "#D8B0B8" }
	C.bleu, C.sol, C.poussiere, C.cratere = "#A0D8FF", "#9A9AA0", "#D0D0D6", "#7A7A82"
	local l = {
		{ "Corps", 66, 28, 50, 30, 76, 36, C.pelage },
		{ "Ventre", 70, 20, 80, 2, 82, 26, C.clair },
		{ "Poche", 72, 16, 82, 2, 98, 12, C.poche },
		{ "Cou", 70, 20, 62, 14, 62, 18, C.pelage },
		{ "Tete", 70, 20, 66, 22, 44, 20, C.pelage },
		{ "Museau", 74, 12, 88, 10, 52, 10, C.pelage },
		{ "Nez", 77, 6, 98, 1, 53, 3, C.sombre },
		{ "OreilleG", 68, 6, 70, 6, 26, 20, C.pelage },
		{ "OreilleGInt", 69, 4, 76, 1, 28, 16, C.rose },
		{ "OreilleD", 86, 6, 70, 6, 26, 20, C.pelage },
		{ "OreilleDInt", 87, 4, 76, 1, 28, 16, C.rose },
		{ "BrasG", 64, 4, 76, 8, 82, 16, C.pelage },
		{ "BrasD", 92, 4, 76, 8, 82, 16, C.pelage },
		{ "CuisseG", 62, 10, 48, 30, 100, 22, C.pelage },
		{ "PiedG", 62, 10, 54, 40, 124, 4, C.pelage },
		{ "CuisseD", 88, 10, 48, 30, 100, 22, C.pelage },
		{ "PiedD", 88, 10, 54, 40, 124, 4, C.pelage },
		{ "Queue", 74, 12, 22, 30, 110, 10, C.pelage },
		{ "TacheG", 65, 1, 58, 6, 84, 6, C.bleu, NEON },
		{ "TacheD", 94, 1, 58, 6, 84, 6, C.bleu, NEON },
	}
	yeux(l, 72, 84, 88, 50, 4)
	ANIMAUX.KangourouLunaire = {
		rang = 3,
		rarete = "PeuCommun",
		nom = "Kangourou lunaire",
		phrase = "Il bondit loin sur la Lune",
		parties = l,
	}
end

-- 4. Chien de l'espace (Peu commun) : un chien en combinaison blanche, sac à dos et antenne qui clignote
do
	local C = { pelage = "#C89A60", clair = "#F0E0C8", combi = "#F0F0F4", gris = "#8A8A90", nez = "#2A2020" }
	C.bande, C.bleu, C.sol, C.poussiere, C.cratere = "#3A6AC8", "#A0D8FF", "#9A9AA0", "#D0D0D6", "#7A7A82"
	local l = {
		{ "Corps", 66, 28, 44, 46, 86, 24, C.combi },
		{ "Bande", 65, 30, 60, 4, 85, 26, C.bande },
		{ "EcussonG", 65, 1, 70, 8, 92, 8, C.bleu, NEON },
		{ "EcussonD", 94, 1, 70, 8, 92, 8, C.bleu, NEON },
		{ "Cou", 70, 20, 84, 10, 72, 18, C.pelage },
		{ "Col", 68, 24, 82, 14, 80, 6, C.gris },
		{ "Tete", 69, 22, 88, 18, 62, 20, C.pelage },
		{ "Museau", 73, 14, 106, 10, 72, 10, C.clair },
		{ "Nez", 76, 8, 116, 1, 72, 4, C.nez },
		{ "OreilleG", 64, 6, 90, 6, 66, 18, C.pelage },
		{ "OreilleD", 90, 6, 90, 6, 66, 18, C.pelage },
		{ "SacDos", 68, 24, 48, 22, 78, 10, C.gris },
		{ "Antenne", 78, 2, 52, 2, 62, 16, C.gris },
		{ "AntenneBout", 77, 4, 51, 4, 58, 4, C.bleu, NEON },
		{ "PatteAvG", 68, 6, 82, 6, 110, 14, C.combi },
		{ "BotteAvG", 67, 8, 82, 8, 124, 4, C.gris },
		{ "PatteAvD", 86, 6, 82, 6, 110, 14, C.combi },
		{ "BotteAvD", 85, 8, 82, 8, 124, 4, C.gris },
		{ "PatteArG", 68, 6, 48, 6, 110, 14, C.combi },
		{ "BotteArG", 67, 8, 48, 8, 124, 4, C.gris },
		{ "PatteArD", 86, 6, 48, 6, 110, 14, C.combi },
		{ "BotteArD", 85, 8, 48, 8, 124, 4, C.gris },
		{ "Queue", 77, 6, 36, 8, 84, 6, C.pelage },
		{ "QueueBout", 77, 6, 32, 4, 80, 6, C.clair },
	}
	yeux(l, 71, 85, 106, 68, 4)
	ANIMAUX.ChienDeLEspace = {
		rang = 4,
		rarete = "PeuCommun",
		nom = "Chien de l'espace",
		phrase = "Le premier chien sur la Lune",
		parties = l,
	}
end

-- 5. Grue lunaire (Rare) : une grue blanche au cou noir, une couronne bleu pâle qui brille
do
	local C = { blanc = "#F0F0F4", gris = "#8A8A90", noir = "#2A2A30", bec = "#C8C0A0", bleu = "#A0D8FF" }
	C.sol, C.poussiere, C.cratere = "#9A9AA0", "#D0D0D6", "#7A7A82"
	local l = {
		{ "Corps", 68, 24, 48, 40, 68, 22, C.blanc },
		{ "AileG", 66, 3, 46, 38, 70, 16, C.gris },
		{ "AileD", 91, 3, 46, 38, 70, 16, C.gris },
		{ "Queue", 70, 20, 36, 14, 70, 14, C.noir },
		{ "Tete", 74, 12, 90, 14, 24, 12, C.noir },
		{ "Couronne", 75, 10, 92, 8, 22, 3, C.bleu, NEON },
		{ "JoueG", 73, 1, 96, 6, 28, 6, C.blanc },
		{ "JoueD", 86, 1, 96, 6, 28, 6, C.blanc },
		{ "Bec", 78, 4, 104, 12, 29, 4, C.bec },
		{ "PatteG", 73, 3, 66, 3, 90, 38, C.noir },
		{ "PiedG", 71, 7, 64, 8, 126, 2, C.noir },
		{ "PatteD", 84, 3, 66, 3, 90, 38, C.noir },
		{ "PiedD", 82, 7, 64, 8, 126, 2, C.noir },
	}
	yeux(l, 74, 83, 104, 26, 3, C.bleu)
	-- Cou penché (demande de KHALDI, 2026-12-09) : de l'épaule au dessous de la tête au lieu d'une colonne de cubes
	local A, B = { 82, 56 }, { 95, 96 }
	incline(l, "Cou", 74, 12, A, B, 8, 0, 0, 32, C.blanc)
	incline(l, "CouBase", 73, 14, A, B, 12, 0, 0, 8, C.blanc)
	incline(l, "CouHaut", 75, 10, A, B, 9, 0, 30, nil, C.noir)
	ANIMAUX.GrueLunaire = {
		rang = 5,
		rarete = "Rare",
		nom = "Grue lunaire",
		phrase = "Elle danse sous la Terre",
		parties = l,
	}
end

-- 6. Lama des étoiles (Rare) : un lama blanc laineux, une couverture bleue semée d'étoiles qui brillent
do
	local C = { blanc = "#F0ECE4", museau = "#E0D8CC", nez = "#3A3430", bleu = "#5A7AC8", etoile = "#FFF4C0" }
	C.lueur, C.sol, C.poussiere, C.cratere = "#A0D8FF", "#9A9AA0", "#D0D0D6", "#7A7A82"
	local l = {
		{ "Corps", 64, 32, 46, 44, 72, 30, C.blanc },
		{ "Couverture", 63, 34, 58, 22, 70, 16, C.bleu },
		{ "Bordure", 62, 36, 57, 24, 85, 3, C.lueur, NEON },
		{ "Etoile1", 62, 1, 62, 3, 74, 3, C.etoile, NEON },
		{ "Etoile2", 62, 1, 72, 3, 78, 3, C.etoile, NEON },
		{ "Etoile3", 97, 1, 62, 3, 74, 3, C.etoile, NEON },
		{ "Etoile4", 97, 1, 72, 3, 78, 3, C.etoile, NEON },
		{ "Tete", 70, 20, 88, 18, 30, 16, C.blanc },
		{ "Museau", 73, 14, 106, 8, 36, 10, C.museau },
		{ "Nez", 76, 8, 114, 1, 38, 4, C.nez },
		{ "OreilleG", 70, 5, 92, 4, 18, 14, C.blanc },
		{ "OreilleD", 85, 5, 92, 4, 18, 14, C.blanc },
		{ "PatteAvG", 66, 8, 80, 8, 102, 22, C.blanc },
		{ "PiedAvG", 66, 8, 80, 9, 124, 4, C.nez },
		{ "PatteAvD", 86, 8, 80, 8, 102, 22, C.blanc },
		{ "PiedAvD", 86, 8, 80, 9, 124, 4, C.nez },
		{ "PatteArG", 66, 8, 48, 8, 102, 22, C.blanc },
		{ "PiedArG", 66, 8, 48, 9, 124, 4, C.nez },
		{ "PatteArD", 86, 8, 48, 8, 102, 22, C.blanc },
		{ "PiedArD", 86, 8, 48, 9, 124, 4, C.nez },
		{ "Queue", 76, 8, 40, 6, 70, 10, C.blanc },
	}
	yeux(l, 71, 85, 106, 34, 4)
	-- Cou penché (demande de KHALDI, 2026-12-09) : de l'épaule au dessous de la tête au lieu d'une colonne de cubes
	local A, B = { 84, 52 }, { 96, 88 }
	incline(l, "Cou", 70, 20, A, B, 12, 0, nil, nil, C.blanc)
	incline(l, "CouBase", 69, 22, A, B, 16, 0, 0, 10, C.blanc)
	ANIMAUX.LamaDesEtoiles = {
		rang = 6,
		rarete = "Rare",
		nom = "Lama des étoiles",
		phrase = "Il porte les étoiles sur son dos",
		parties = l,
	}
end

-- 7. Méduse de lune (Épique) : une grande méduse bleu pâle qui flotte au-dessus d'un cratère, tentacules lumineux
do
	local C = { cloche = "#B8E0F8", dome = "#D8F0FF", bleu = "#A0D8FF", bras = "#D8C8F8", etoile = "#FFF4C0" }
	C.sol, C.poussiere, C.cratere = "#9A9AA0", "#D0D0D6", "#7A7A82"
	local l = {
		{ "Corps", 56, 48, 50, 40, 38, 26, C.cloche },
		{ "Dome", 62, 36, 56, 28, 30, 8, C.dome },
		{ "Bord", 54, 52, 48, 44, 62, 4, C.bleu, NEON },
		{ "Point1", 58, 4, 90, 1, 46, 4, C.etoile, NEON },
		{ "Point2", 98, 4, 90, 1, 46, 4, C.etoile, NEON },
		{ "Tentacule1", 60, 3, 58, 3, 66, 34, C.bleu, NEON },
		{ "Tentacule2", 68, 3, 72, 3, 66, 44, C.bleu, NEON },
		{ "Tentacule3", 77, 3, 62, 3, 66, 50, C.bleu, NEON },
		{ "Tentacule4", 86, 3, 76, 3, 66, 44, C.bleu, NEON },
		{ "Tentacule5", 95, 3, 64, 3, 66, 34, C.bleu, NEON },
		{ "Bras1", 72, 6, 66, 6, 66, 22, C.bras },
		{ "Bras2", 82, 6, 70, 6, 66, 26, C.bras },
	}
	yeux(l, 70, 86, 90, 48, 4)
	ANIMAUX.MeduseDeLune = {
		rang = 7,
		rarete = "Epique",
		nom = "Méduse de lune",
		phrase = "Elle flotte sans eau",
		parties = l,
	}
end

-- 8. Chat de l'éclipse (Mythique) : un chat noir assis, un croissant de lune argenté au front, des yeux bleu pâle
do
	local C = { noir = "#22222A", gris = "#3A3A44", nez = "#8A8AA0", oreille = "#5A5A70", argent = "#C0C8D8" }
	C.lune, C.bleu, C.oeil = "#E0F0FF", "#A0D8FF", "#80D0FF"
	C.sol, C.poussiere, C.cratere = "#9A9AA0", "#D0D0D6", "#7A7A82"
	local l = {
		{ "Corps", 66, 28, 52, 30, 92, 36, C.noir },
		{ "Poitrail", 70, 20, 80, 4, 96, 24, C.gris },
		{ "Collier", 68, 24, 78, 10, 88, 4, C.argent },
		{ "Pendentif", 78, 4, 88, 2, 92, 6, C.lune, NEON },
		{ "Tete", 66, 28, 66, 22, 66, 26, C.noir },
		{ "Museau", 74, 12, 88, 4, 80, 8, C.gris },
		{ "Nez", 78, 4, 92, 1, 80, 3, C.nez },
		{ "Croissant", 76, 8, 88, 1, 68, 6, C.lune, NEON },
		{ "OreilleG", 66, 8, 72, 6, 56, 12, C.noir },
		{ "OreilleGInt", 68, 4, 78, 1, 58, 8, C.oreille },
		{ "OreilleD", 86, 8, 72, 6, 56, 12, C.noir },
		{ "OreilleDInt", 88, 4, 78, 1, 58, 8, C.oreille },
		{ "PatteAvG", 70, 6, 76, 6, 118, 10, C.noir },
		{ "PatteAvD", 84, 6, 76, 6, 118, 10, C.noir },
		{ "CuisseG", 62, 8, 54, 20, 108, 20, C.noir },
		{ "CuisseD", 90, 8, 54, 20, 108, 20, C.noir },
		{ "Queue1", 76, 8, 40, 14, 118, 6, C.noir },
		{ "Queue2", 76, 8, 36, 6, 94, 24, C.noir },
		{ "QueueEtoile1", 75, 10, 37, 4, 106, 3, C.bleu, NEON },
		{ "QueueEtoile2", 75, 10, 37, 4, 98, 3, C.bleu, NEON },
	}
	yeux(l, 70, 84, 88, 74, 6, C.oeil)
	ANIMAUX.ChatDeLEclipse = {
		rang = 8,
		rarete = "Mythique",
		nom = "Chat de l'éclipse",
		phrase = "Il avale la lumière de la Lune",
		parties = l,
	}
end

-- 9. Axolotl cosmique (Secret) : un axolotl géant blanc rosé, branchies bleu pâle lumineuses, taches d'étoiles
do
	local C = { peau = "#F0E8F8", crete = "#D8C8F0", bouche = "#C890C0", bleu = "#A0D8FF", etoile = "#FFF4C0" }
	C.sol, C.poussiere, C.cratere = "#9A9AA0", "#D0D0D6", "#7A7A82"
	local l = {
		{ "Corps", 60, 40, 40, 60, 100, 26, C.peau },
		{ "Crete", 74, 12, 44, 52, 96, 5, C.crete },
		{ "Tete", 56, 48, 96, 28, 92, 30, C.peau },
		{ "Bouche", 64, 32, 124, 1, 112, 2, C.bouche },
		{ "BrancheG1", 48, 8, 104, 6, 84, 6, C.bleu, NEON },
		{ "BrancheG2", 46, 10, 104, 6, 94, 6, C.bleu, NEON },
		{ "BrancheG3", 48, 8, 104, 6, 104, 6, C.bleu, NEON },
		{ "BrancheD1", 104, 8, 104, 6, 84, 6, C.bleu, NEON },
		{ "BrancheD2", 104, 10, 104, 6, 94, 6, C.bleu, NEON },
		{ "BrancheD3", 104, 8, 104, 6, 104, 6, C.bleu, NEON },
		{ "Queue", 72, 16, 18, 24, 104, 18, C.peau },
		{ "QueueNageoire", 74, 12, 16, 26, 96, 8, C.crete },
		{ "PatteAvG", 54, 8, 90, 8, 118, 10, C.peau },
		{ "PatteAvD", 98, 8, 90, 8, 118, 10, C.peau },
		{ "PatteArG", 54, 8, 48, 8, 118, 10, C.peau },
		{ "PatteArD", 98, 8, 48, 8, 118, 10, C.peau },
		{ "Tache1", 59, 1, 56, 4, 106, 4, C.etoile, NEON },
		{ "Tache2", 59, 1, 74, 4, 110, 4, C.etoile, NEON },
		{ "Tache3", 100, 1, 60, 4, 108, 4, C.etoile, NEON },
		{ "Tache4", 100, 1, 78, 4, 106, 4, C.etoile, NEON },
	}
	yeux(l, 62, 92, 124, 100, 6)
	ANIMAUX.AxolotlCosmique = {
		rang = 0,
		rarete = "Secret",
		nom = "Axolotl cosmique",
		phrase = "Il sourit à toutes les étoiles",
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
