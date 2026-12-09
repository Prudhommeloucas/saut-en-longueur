--!nocheck
-- T-620 (partie animaux) : construit les 9 animaux de la zone 20 (Galaxie).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 20 seulement.
-- AJOUTER = false : aperçu dans ServerStorage.AnimauxApercu, hors du jeu. AJOUTER = true : ReplicatedStorage.Assets.Animaux
-- (à faire en accord avec P1, qui refait le format des plans d'animaux : taille selon le rang, articulations).
--
-- Style « réaliste féerique » (choix de Loucas, 2026-12-07, comme les zones 11 à 19) : vraies proportions et vrais pelages,
-- de la Galaxie (bleu nuit et violet, nébuleuses roses et cyan, étoiles jaune pâle en Neon). Yeux lisibles (reflet blanc),
-- pas de joues roses. Ils sont posés directement au sol, sans socle (choix de Loucas, 2026-12-09).
-- Le narval flotte au-dessus du sol.
--
-- Même repère que animaux_z10 et z11 : chaque Part est décrite vue de face (fx, fw), vue de profil (pz, pw),
-- hauteur (haut, h), en pixels de planche (sol à y = 128). 20 px = 1 stud. L'animal regarde vers -Z (pz grand = devant).
-- Ce fichier est aussi la source de la planche : assets/plans/planche_animaux.ps1 le relit. Garder le format des lignes :
--   { "Nom", fx, fw, pz, pw, haut, h, C.couleur[, NEON] }   et   yeux(l, fxG, fxD, zAvant, haut, taille[, C.couleur])
-- Les détails dépassent d'au moins 1 px de la pièce qu'ils couvrent : jamais deux faces dans le même plan.

local AJOUTER = false
local ZONE = 20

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

-- 1. Hamster des étoiles (Commun) : un hamster gris lavande aux bajoues pleines, des étoiles qui luisent dans le pelage
do
	local C = { pelage = "#C8B8E0", clair = "#F0E8F8", rose = "#E8A8C0", etoile = "#FFF4C0" }
	C.sol, C.poussiere = "#2A2050", "#4A3A80"
	local l = {
		{ "Corps", 64, 32, 48, 36, 98, 30, C.pelage },
		{ "Ventre", 70, 20, 84, 2, 108, 18, C.clair },
		{ "Tete", 66, 28, 72, 22, 84, 24, C.pelage },
		{ "Museau", 74, 12, 94, 4, 96, 8, C.clair },
		{ "Nez", 78, 4, 98, 1, 97, 3, C.rose },
		{ "BajoueG", 62, 6, 82, 10, 96, 10, C.clair },
		{ "BajoueD", 92, 6, 82, 10, 96, 10, C.clair },
		{ "OreilleG", 66, 8, 80, 4, 78, 8, C.pelage },
		{ "OreilleGInt", 67, 6, 84, 1, 79, 6, C.rose },
		{ "OreilleD", 86, 8, 80, 4, 78, 8, C.pelage },
		{ "OreilleDInt", 87, 6, 84, 1, 79, 6, C.rose },
		{ "PatteAvG", 72, 6, 86, 4, 114, 6, C.clair },
		{ "PatteAvD", 82, 6, 86, 4, 114, 6, C.clair },
		{ "PiedG", 64, 8, 58, 14, 126, 2, C.clair },
		{ "PiedD", 88, 8, 58, 14, 126, 2, C.clair },
		{ "Etoile1", 63, 1, 60, 3, 104, 3, C.etoile, NEON },
		{ "Etoile2", 96, 1, 70, 3, 110, 3, C.etoile, NEON },
		{ "Etoile3", 76, 4, 62, 4, 97, 1, C.etoile, NEON },
	}
	yeux(l, 70, 84, 94, 90, 5)
	ANIMAUX.HamsterDesEtoiles = {
		rang = 1,
		rarete = "Commun",
		nom = "Hamster des étoiles",
		phrase = "Il cache des étoiles dans ses joues",
		parties = l,
	}
end

-- 2. Coccinelle constellation (Commun) : une coccinelle bleu nuit dont les points sont des étoiles reliées par un trait
do
	local C = { elytre = "#3A2A6A", tete = "#5A4A90", etoile = "#FFF4C0", trait = "#A090E0", patte = "#1E1830" }
	C.sol, C.poussiere = "#2A2050", "#4A3A80"
	local l = {
		{ "Corps", 64, 32, 44, 44, 106, 18, C.elytre },
		{ "Dome", 68, 24, 48, 36, 100, 7, C.elytre },
		{ "Separation", 79, 2, 46, 40, 99, 2, C.trait },
		{ "Tete", 70, 20, 88, 10, 110, 12, C.tete },
		{ "AntenneG", 72, 2, 96, 2, 102, 8, C.patte },
		{ "AntenneD", 86, 2, 96, 2, 102, 8, C.patte },
		{ "PatteG1", 62, 4, 80, 4, 120, 8, C.patte },
		{ "PatteG2", 62, 4, 66, 4, 120, 8, C.patte },
		{ "PatteG3", 62, 4, 52, 4, 120, 8, C.patte },
		{ "PatteD1", 94, 4, 80, 4, 120, 8, C.patte },
		{ "PatteD2", 94, 4, 66, 4, 120, 8, C.patte },
		{ "PatteD3", 94, 4, 52, 4, 120, 8, C.patte },
		{ "Etoile1", 70, 4, 54, 4, 99, 2, C.etoile, NEON },
		{ "Etoile2", 84, 4, 62, 4, 99, 2, C.etoile, NEON },
		{ "Etoile3", 72, 4, 74, 4, 99, 2, C.etoile, NEON },
		{ "EtoileFlancG", 63, 1, 60, 4, 112, 4, C.etoile, NEON },
		{ "EtoileFlancD", 96, 1, 70, 4, 110, 4, C.etoile, NEON },
		{ "Trait", 63, 1, 64, 12, 113, 1, C.trait },
	}
	yeux(l, 72, 84, 98, 113, 4)
	ANIMAUX.CoccinelleConstellation = {
		rang = 2,
		rarete = "Commun",
		nom = "Coccinelle constellation",
		phrase = "Ses points dessinent une constellation",
		parties = l,
	}
end

-- 3. Manchot nébuleuse (Peu commun) : un manchot au dos bleu nuit traversé de nébuleuses roses et cyan qui luisent
do
	local C = { dos = "#2A2050", ventre = "#F0ECF8", bec = "#FFB040", rose = "#E070C0", cyan = "#70E0FF" }
	C.etoile, C.sol, C.poussiere = "#FFF4C0", "#2A2050", "#4A3A80"
	local l = {
		{ "Corps", 66, 28, 52, 30, 72, 54, C.dos },
		{ "Ventre", 70, 20, 82, 2, 84, 40, C.ventre },
		{ "Tete", 68, 24, 56, 26, 52, 22, C.dos },
		{ "Visage", 72, 16, 82, 2, 60, 12, C.ventre },
		{ "Bec", 76, 8, 82, 10, 66, 5, C.bec },
		{ "AileG", 62, 4, 58, 18, 78, 30, C.dos },
		{ "AileD", 94, 4, 58, 18, 78, 30, C.dos },
		{ "NebuleuseG1", 61, 1, 60, 10, 84, 4, C.rose, NEON },
		{ "NebuleuseG2", 61, 1, 66, 8, 94, 3, C.cyan, NEON },
		{ "NebuleuseD1", 98, 1, 60, 10, 84, 4, C.rose, NEON },
		{ "NebuleuseD2", 98, 1, 66, 8, 94, 3, C.cyan, NEON },
		{ "NebuleuseDos1", 72, 16, 51, 1, 80, 6, C.rose, NEON },
		{ "NebuleuseDos2", 74, 12, 51, 1, 94, 4, C.cyan, NEON },
		{ "Queue", 74, 12, 48, 6, 118, 8, C.dos },
		{ "PiedG", 70, 8, 78, 10, 126, 2, C.bec },
		{ "PiedD", 82, 8, 78, 10, 126, 2, C.bec },
	}
	yeux(l, 73, 84, 85, 62, 3)
	ANIMAUX.ManchotNebuleuse = {
		rang = 3,
		rarete = "PeuCommun",
		nom = "Manchot nébuleuse",
		phrase = "Il porte une nébuleuse sur le dos",
		parties = l,
	}
end

-- 4. Koala stellaire (Peu commun) : un koala gris bleuté, grosses oreilles au bout violet qui luit, gros nez noir
do
	local C = { gris = "#8A90B8", clair = "#D8DCF0", nez = "#1E1E30", etoile = "#FFF4C0", violet = "#B090F0" }
	C.sol, C.poussiere = "#2A2050", "#4A3A80"
	local l = {
		{ "Corps", 64, 32, 48, 36, 90, 34, C.gris },
		{ "Ventre", 70, 20, 84, 2, 98, 22, C.clair },
		{ "Tete", 62, 36, 66, 24, 64, 28, C.gris },
		{ "Nez", 74, 12, 90, 4, 76, 12, C.nez },
		{ "OreilleG", 52, 14, 72, 8, 58, 18, C.gris },
		{ "OreilleGInt", 54, 10, 80, 1, 60, 14, C.clair },
		{ "OreilleD", 94, 14, 72, 8, 58, 18, C.gris },
		{ "OreilleDInt", 96, 10, 80, 1, 60, 14, C.clair },
		{ "BoutOreilleG", 51, 4, 72, 6, 57, 4, C.violet, NEON },
		{ "BoutOreilleD", 105, 4, 72, 6, 57, 4, C.violet, NEON },
		{ "BrasG", 62, 6, 80, 8, 96, 22, C.gris },
		{ "BrasD", 92, 6, 80, 8, 96, 22, C.gris },
		{ "PiedG", 64, 10, 76, 14, 122, 6, C.gris },
		{ "PiedD", 86, 10, 76, 14, 122, 6, C.gris },
		{ "Etoile1", 63, 1, 56, 3, 102, 3, C.etoile, NEON },
		{ "Etoile2", 96, 1, 64, 3, 110, 3, C.etoile, NEON },
	}
	yeux(l, 68, 88, 90, 72, 4)
	ANIMAUX.KoalaStellaire = {
		rang = 4,
		rarete = "PeuCommun",
		nom = "Koala stellaire",
		phrase = "Il s'endort sur la Voie lactée",
		parties = l,
	}
end

-- 5. Panda galactique (Rare) : un panda blanc dont les taches sont bleu nuit semées d'étoiles
do
	local C = { blanc = "#F4F2FA", nuit = "#2A1E4A", etoile = "#FFF4C0", rose = "#E070C0" }
	C.sol, C.poussiere = "#2A2050", "#4A3A80"
	local l = {
		{ "Corps", 64, 32, 40, 50, 88, 26, C.blanc },
		{ "Epaules", 63, 34, 72, 12, 87, 28, C.nuit },
		{ "Tete", 66, 28, 86, 22, 72, 26, C.blanc },
		{ "OreilleG", 64, 8, 94, 6, 66, 8, C.nuit },
		{ "OreilleD", 88, 8, 94, 6, 66, 8, C.nuit },
		{ "TacheOeilG", 69, 9, 108, 1, 78, 9, C.nuit },
		{ "TacheOeilD", 82, 9, 108, 1, 78, 9, C.nuit },
		{ "Museau", 74, 12, 108, 5, 88, 8, C.blanc },
		{ "Nez", 77, 6, 113, 1, 88, 3, C.nuit },
		{ "PatteAvG", 64, 8, 80, 8, 114, 14, C.nuit },
		{ "PatteAvD", 88, 8, 80, 8, 114, 14, C.nuit },
		{ "PatteArG", 64, 8, 44, 8, 114, 14, C.nuit },
		{ "PatteArD", 88, 8, 44, 8, 114, 14, C.nuit },
		{ "Queue", 76, 8, 36, 4, 92, 6, C.blanc },
		{ "Etoile1", 62, 1, 75, 3, 94, 3, C.etoile, NEON },
		{ "Etoile2", 97, 1, 80, 3, 102, 3, C.etoile, NEON },
		{ "Etoile3", 63, 1, 83, 2, 118, 2, C.etoile, NEON },
		{ "Etoile4", 96, 1, 47, 2, 120, 2, C.etoile, NEON },
		{ "Nebuleuse", 70, 4, 74, 4, 86, 1, C.rose, NEON },
	}
	yeux(l, 71, 84, 110, 80, 4)
	ANIMAUX.PandaGalactique = {
		rang = 5,
		rarete = "Rare",
		nom = "Panda galactique",
		phrase = "Ses taches sont des morceaux de ciel",
		parties = l,
	}
end

-- 6. Fennec des étoiles (Rare) : un fennec couleur sable clair, oreilles immenses roses qui luisent, queue en étoile
do
	local C = { pelage = "#E8D0B8", clair = "#FAF0E4", rose = "#E070C0", cyan = "#70E0FF", sombre = "#2A2030" }
	C.etoile, C.sol, C.poussiere = "#FFF4C0", "#2A2050", "#4A3A80"
	local l = {
		{ "Corps", 68, 24, 50, 38, 94, 20, C.pelage },
		{ "Ventre", 72, 16, 52, 34, 113, 2, C.clair },
		{ "Cou", 72, 16, 80, 12, 84, 14, C.pelage },
		{ "Tete", 68, 24, 80, 18, 72, 18, C.pelage },
		{ "Museau", 74, 12, 98, 8, 80, 8, C.clair },
		{ "Nez", 77, 6, 106, 1, 80, 3, C.sombre },
		{ "OreilleG", 62, 10, 84, 4, 46, 28, C.pelage },
		{ "OreilleGInt", 64, 6, 88, 1, 50, 22, C.rose, NEON },
		{ "OreilleD", 88, 10, 84, 4, 46, 28, C.pelage },
		{ "OreilleDInt", 90, 6, 88, 1, 50, 22, C.rose, NEON },
		{ "PatteAvG", 70, 5, 82, 5, 114, 14, C.pelage },
		{ "PatteAvD", 85, 5, 82, 5, 114, 14, C.pelage },
		{ "PatteArG", 70, 5, 54, 5, 114, 14, C.pelage },
		{ "PatteArD", 85, 5, 54, 5, 114, 14, C.pelage },
		{ "Queue", 74, 12, 26, 26, 96, 12, C.pelage },
		{ "QueueBout", 73, 14, 18, 10, 95, 14, C.etoile, NEON },
		{ "Etoile1", 67, 1, 60, 3, 100, 3, C.cyan, NEON },
		{ "Etoile2", 92, 1, 70, 3, 104, 3, C.cyan, NEON },
	}
	yeux(l, 71, 83, 98, 76, 6)
	ANIMAUX.FennecDesEtoiles = {
		rang = 6,
		rarete = "Rare",
		nom = "Fennec des étoiles",
		phrase = "Ses oreilles entendent chanter les étoiles",
		parties = l,
	}
end

-- 7. Cygne de la Voie lactée (Épique) : un cygne blanc, la Voie lactée qui luit le long des ailes, une étoile sur la tête
do
	local C = { blanc = "#F4F4FC", bec = "#FFA040", noir = "#1E1E30", lait = "#E8D8FF", etoile = "#FFF4C0" }
	C.sol, C.poussiere = "#2A2050", "#4A3A80"
	local l = {
		{ "Corps", 64, 32, 42, 44, 96, 26, C.blanc },
		{ "AileG", 62, 4, 40, 40, 92, 22, C.blanc },
		{ "AileD", 94, 4, 40, 40, 92, 22, C.blanc },
		{ "AileHautG", 62, 4, 36, 26, 84, 10, C.blanc },
		{ "AileHautD", 94, 4, 36, 26, 84, 10, C.blanc },
		{ "VoieLacteeG", 61, 1, 44, 34, 98, 4, C.lait, NEON },
		{ "VoieLacteeD", 98, 1, 44, 34, 98, 4, C.lait, NEON },
		{ "EtoileAileG", 61, 1, 56, 2, 94, 2, C.etoile, NEON },
		{ "EtoileAileD", 98, 1, 64, 2, 104, 2, C.etoile, NEON },
		{ "Queue", 72, 16, 34, 10, 94, 10, C.blanc },
		{ "Tete", 74, 12, 82, 16, 38, 12, C.blanc },
		{ "BecBase", 76, 8, 98, 2, 42, 6, C.noir },
		{ "Bec", 77, 6, 100, 10, 44, 4, C.bec },
		{ "EtoileTete", 78, 4, 88, 4, 32, 6, C.etoile, NEON },
	}
	yeux(l, 74, 83, 98, 39, 3)
	-- Cou penché (demande de KHALDI, 2026-12-09) : de l'épaule au dessous de la tête au lieu d'une colonne de cubes
	local A, B = { 78, 28 }, { 88, 82 }
	incline(l, "Cou", 76, 8, A, B, 8, 0, nil, nil, C.blanc)
	incline(l, "CouBase", 75, 10, A, B, 11, 0, 0, 10, C.blanc)
	ANIMAUX.CygneDeLaVoieLactee = {
		rang = 7,
		rarete = "Epique",
		nom = "Cygne de la Voie lactée",
		phrase = "Il a la Voie lactée sur les ailes",
		parties = l,
	}
end

-- 8. Guépard supernova (Mythique) : un guépard doré dont les taches sont des étoiles, une collerette rose qui luit
-- et le bout de la queue qui explose comme une supernova
do
	local C = { pelage = "#F0C060", clair = "#FAF0D8", tache = "#2A1E4A", nova = "#FF7050", rose = "#E070C0" }
	C.etoile, C.sombre, C.sol, C.poussiere = "#FFF4C0", "#1E1E30", "#2A2050", "#4A3A80"
	local l = {
		{ "Corps", 66, 28, 40, 54, 80, 22, C.pelage },
		{ "Ventre", 70, 20, 42, 50, 101, 2, C.clair },
		{ "Nova", 76, 8, 46, 44, 79, 2, C.nova, NEON },
		{ "Collerette", 65, 30, 90, 4, 79, 24, C.rose, NEON },
		{ "Tete", 68, 24, 92, 20, 66, 20, C.pelage },
		{ "Museau", 73, 14, 112, 6, 76, 8, C.clair },
		{ "Nez", 77, 6, 118, 1, 76, 3, C.sombre },
		{ "LarmeG", 72, 2, 112, 1, 74, 10, C.tache },
		{ "LarmeD", 86, 2, 112, 1, 74, 10, C.tache },
		{ "OreilleG", 68, 6, 98, 4, 60, 7, C.pelage },
		{ "OreilleD", 86, 6, 98, 4, 60, 7, C.pelage },
		{ "PatteAvG", 68, 6, 86, 6, 102, 26, C.pelage },
		{ "PatteAvD", 86, 6, 86, 6, 102, 26, C.pelage },
		{ "PatteArG", 68, 6, 44, 6, 102, 26, C.pelage },
		{ "PatteArD", 86, 6, 44, 6, 102, 26, C.pelage },
		{ "Queue", 77, 6, 14, 28, 84, 5, C.pelage },
		{ "QueueBout", 76, 8, 8, 8, 80, 10, C.nova, NEON },
		{ "Etoile1", 65, 1, 50, 3, 86, 3, C.etoile, NEON },
		{ "Etoile2", 65, 1, 66, 3, 92, 3, C.etoile, NEON },
		{ "Etoile3", 65, 1, 80, 3, 84, 3, C.etoile, NEON },
		{ "Etoile4", 94, 1, 56, 3, 90, 3, C.etoile, NEON },
		{ "Etoile5", 94, 1, 72, 3, 84, 3, C.etoile, NEON },
		{ "Etoile6", 94, 1, 84, 3, 92, 3, C.etoile, NEON },
	}
	yeux(l, 71, 83, 112, 70, 5)
	ANIMAUX.GuepardSupernova = {
		rang = 8,
		rarete = "Mythique",
		nom = "Guépard supernova",
		phrase = "Il court plus vite que la lumière",
		parties = l,
	}
end

-- 9. Narval cosmique (Secret) : un narval bleu nuit semé d'étoiles qui flotte, sa longue corne d'étoile spiralée de cyan
do
	local C = { dos = "#3A2A6A", ventre = "#D8D0F0", corne = "#FFF4C0", cyan = "#70E0FF", lait = "#E8D8FF" }
	C.etoile, C.sol, C.poussiere = "#FFF4C0", "#2A2050", "#4A3A80"
	local l = {
		{ "Corps", 60, 40, 30, 70, 72, 30, C.dos },
		{ "Ventre", 66, 28, 40, 60, 101, 2, C.ventre },
		{ "VoieLactee", 70, 20, 40, 50, 71, 2, C.lait, NEON },
		{ "Tete", 62, 36, 100, 18, 74, 26, C.dos },
		{ "Corne", 78, 4, 118, 18, 82, 4, C.corne, NEON },
		{ "Spire1", 77, 6, 120, 2, 81, 6, C.cyan, NEON },
		{ "Spire2", 77, 6, 126, 2, 81, 6, C.cyan, NEON },
		{ "Spire3", 77, 6, 132, 2, 81, 6, C.cyan, NEON },
		{ "NageoireG", 52, 10, 82, 12, 92, 5, C.dos },
		{ "NageoireD", 98, 10, 82, 12, 92, 5, C.dos },
		{ "Queue", 70, 20, 14, 18, 78, 14, C.dos },
		{ "Caudale", 54, 52, 6, 10, 80, 5, C.dos },
		{ "Etoile1", 59, 1, 46, 3, 80, 3, C.etoile, NEON },
		{ "Etoile2", 59, 1, 64, 3, 88, 3, C.etoile, NEON },
		{ "Etoile3", 59, 1, 84, 3, 78, 3, C.etoile, NEON },
		{ "Etoile4", 100, 1, 52, 3, 84, 3, C.etoile, NEON },
		{ "Etoile5", 100, 1, 74, 3, 78, 3, C.etoile, NEON },
		{ "Etoile6", 100, 1, 90, 3, 90, 3, C.etoile, NEON },
	}
	yeux(l, 66, 88, 118, 82, 5)
	ANIMAUX.NarvalCosmique = {
		rang = 0,
		rarete = "Secret",
		nom = "Narval cosmique",
		phrase = "Sa corne montre le chemin des galaxies",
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
