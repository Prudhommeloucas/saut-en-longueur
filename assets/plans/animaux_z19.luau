--!nocheck
-- T-619 (partie animaux) : construit les 9 animaux de la zone 19 (Planètes).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 19 seulement.
-- AJOUTER = false : aperçu dans ServerStorage.AnimauxApercu, hors du jeu. AJOUTER = true : ReplicatedStorage.Assets.Animaux
-- (à faire en accord avec P1, qui refait le format des plans d'animaux : taille selon le rang, articulations).
--
-- Style « réaliste féerique » (choix de Loucas, 2026-12-07, comme les zones 11 à 18) : vraies proportions et vrais pelages,
-- aux couleurs d'une planète chacun (Mars rouille, bandes de Jupiter, nuages jaunes de Vénus, anneaux de Saturne, bleu de Neptune,
-- traînée de comète), lueurs en Neon. Yeux lisibles (reflet blanc), pas de joues roses.
-- Ils sont posés directement au sol, sans socle (choix de Loucas, 2026-12-09). L'orque flotte au-dessus du sol.
--
-- Même repère que animaux_z10 et z11 : chaque Part est décrite vue de face (fx, fw), vue de profil (pz, pw),
-- hauteur (haut, h), en pixels de planche (sol à y = 128). 20 px = 1 stud. L'animal regarde vers -Z (pz grand = devant).
-- Ce fichier est aussi la source de la planche : assets/plans/planche_animaux.ps1 le relit. Garder le format des lignes :
--   { "Nom", fx, fw, pz, pw, haut, h, C.couleur[, NEON] }   et   yeux(l, fxG, fxD, zAvant, haut, taille[, C.couleur])
-- Les détails dépassent d'au moins 1 px de la pièce qu'ils couvrent : jamais deux faces dans le même plan.

local AJOUTER = false
local ZONE = 19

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

-- 1. Gerboise de Mars (Commun) : une gerboise couleur sable rouge, grands pieds, grandes oreilles, touffe de queue orange
do
	local C = { pelage = "#D8A878", clair = "#F0DCC0", rose = "#E0A8A0", orange = "#FFA040" }
	C.sol, C.poussiere, C.galet = "#A0523A", "#C8744E", "#6A6488"
	local l = {
		{ "Corps", 70, 20, 56, 24, 102, 20, C.pelage },
		{ "Ventre", 74, 12, 80, 2, 108, 12, C.clair },
		{ "Tete", 70, 20, 74, 18, 88, 18, C.pelage },
		{ "Museau", 75, 10, 92, 4, 98, 6, C.clair },
		{ "Nez", 78, 4, 96, 1, 99, 2, C.rose },
		{ "OreilleG", 68, 6, 78, 4, 68, 22, C.pelage },
		{ "OreilleGInt", 69, 4, 82, 1, 70, 18, C.rose },
		{ "OreilleD", 86, 6, 78, 4, 68, 22, C.pelage },
		{ "OreilleDInt", 87, 4, 82, 1, 70, 18, C.rose },
		{ "CuisseG", 64, 8, 58, 18, 108, 14, C.pelage },
		{ "CuisseD", 88, 8, 58, 18, 108, 14, C.pelage },
		{ "JambeG", 65, 4, 58, 4, 122, 4, C.pelage },
		{ "JambeD", 91, 4, 58, 4, 122, 4, C.pelage },
		{ "PiedG", 64, 6, 58, 26, 126, 2, C.clair },
		{ "PiedD", 90, 6, 58, 26, 126, 2, C.clair },
		{ "BrasG", 74, 4, 82, 4, 114, 6, C.clair },
		{ "BrasD", 82, 4, 82, 4, 114, 6, C.clair },
		{ "Queue", 78, 4, 20, 36, 112, 3, C.pelage },
		{ "QueueTouffe", 76, 8, 14, 8, 108, 8, C.orange, NEON },
	}
	yeux(l, 72, 84, 92, 92, 4)
	ANIMAUX.GerboiseDeMars = {
		rang = 1,
		rarete = "Commun",
		nom = "Gerboise de Mars",
		phrase = "Elle bondit sur le sable rouge",
		parties = l,
	}
end

-- 2. Escargot planète (Commun) : un escargot mauve pâle dont la coquille est une petite planète à bandes et à anneau
do
	local C = { peau = "#C8B8D8", claire = "#E0D4EC", coquille = "#D89858", bande = "#B86838", anneau = "#FFE0A0" }
	C.sol, C.poussiere, C.galet = "#A0523A", "#C8744E", "#6A6488"
	local l = {
		{ "Corps", 66, 28, 40, 56, 118, 10, C.peau },
		{ "Tete", 70, 20, 82, 16, 94, 24, C.peau },
		{ "CorneG", 72, 3, 92, 3, 78, 16, C.peau },
		{ "BoutCorneG", 71, 5, 91, 5, 74, 5, C.claire },
		{ "CorneD", 85, 3, 92, 3, 78, 16, C.peau },
		{ "BoutCorneD", 84, 5, 91, 5, 74, 5, C.claire },
		{ "Coquille", 62, 36, 38, 40, 76, 42, C.coquille },
		{ "Bande1", 61, 38, 37, 42, 88, 6, C.bande },
		{ "Bande2", 61, 38, 37, 42, 104, 5, C.bande },
		{ "Anneau", 54, 52, 46, 24, 95, 3, C.anneau, NEON },
	}
	yeux(l, 72, 84, 98, 100, 4)
	ANIMAUX.EscargotPlanete = {
		rang = 2,
		rarete = "Commun",
		nom = "Escargot planète",
		phrase = "Il porte sa planète sur le dos",
		parties = l,
	}
end

-- 3. Tatou comète (Peu commun) : un tatou à carapace gris-bleu d'astéroïde, avec une traînée de comète qui luit
do
	local C = { carapace = "#8A8CA8", bande = "#6A6C88", peau = "#C8A890", sombre = "#3A3440", cyan = "#80F0FF" }
	C.blanc, C.sol, C.poussiere, C.galet = "#E0FAFF", "#A0523A", "#C8744E", "#6A6488"
	local l = {
		{ "Corps", 64, 32, 46, 44, 94, 26, C.carapace },
		{ "Bande1", 63, 34, 56, 3, 93, 27, C.bande },
		{ "Bande2", 63, 34, 66, 3, 93, 27, C.bande },
		{ "Bande3", 63, 34, 76, 3, 93, 27, C.bande },
		{ "Tete", 72, 16, 88, 14, 104, 12, C.peau },
		{ "Museau", 75, 10, 102, 6, 108, 7, C.peau },
		{ "Nez", 77, 6, 108, 1, 109, 3, C.sombre },
		{ "OreilleG", 72, 4, 92, 4, 98, 7, C.peau },
		{ "OreilleD", 84, 4, 92, 4, 98, 7, C.peau },
		{ "PatteAvG", 66, 6, 80, 6, 120, 8, C.peau },
		{ "PatteAvD", 88, 6, 80, 6, 120, 8, C.peau },
		{ "PatteArG", 66, 6, 50, 6, 120, 8, C.peau },
		{ "PatteArD", 88, 6, 50, 6, 120, 8, C.peau },
		{ "Queue", 76, 8, 34, 14, 110, 6, C.carapace },
		{ "Trainee1", 70, 20, 36, 14, 90, 10, C.cyan, NEON },
		{ "Trainee2", 73, 14, 22, 16, 86, 8, C.cyan, NEON },
		{ "Trainee3", 76, 8, 10, 14, 82, 6, C.blanc, NEON },
	}
	yeux(l, 73, 84, 102, 106, 3)
	ANIMAUX.TatouComete = {
		rang = 3,
		rarete = "PeuCommun",
		nom = "Tatou comète",
		phrase = "Il roule comme une comète",
		parties = l,
	}
end

-- 4. Chameau de Mars (Peu commun) : un chameau rouille à deux bosses, la poussière orange de Mars luit sur ses bosses
do
	local C = { pelage = "#B85A3A", clair = "#D88A68", sombre = "#5A2A1A", orange = "#FFA040" }
	C.sol, C.poussiere, C.galet = "#A0523A", "#C8744E", "#6A6488"
	local l = {
		{ "Corps", 64, 32, 40, 52, 72, 26, C.pelage },
		{ "BosseAv", 68, 24, 70, 16, 60, 14, C.pelage },
		{ "BosseAr", 68, 24, 44, 16, 60, 14, C.pelage },
		{ "LueurAv", 74, 12, 74, 8, 59, 2, C.orange, NEON },
		{ "LueurAr", 74, 12, 48, 8, 59, 2, C.orange, NEON },
		{ "Tete", 70, 20, 92, 18, 44, 16, C.pelage },
		{ "Museau", 72, 16, 110, 8, 50, 10, C.clair },
		{ "Nez", 76, 8, 118, 1, 52, 2, C.sombre },
		{ "OreilleG", 70, 4, 94, 4, 40, 6, C.pelage },
		{ "OreilleD", 86, 4, 94, 4, 40, 6, C.pelage },
		{ "PatteAvG", 66, 8, 82, 8, 98, 30, C.pelage },
		{ "PatteAvD", 86, 8, 82, 8, 98, 30, C.pelage },
		{ "PatteArG", 66, 8, 44, 8, 98, 30, C.pelage },
		{ "PatteArD", 86, 8, 44, 8, 98, 30, C.pelage },
		{ "SabotAvG", 65, 10, 81, 10, 124, 4, C.sombre },
		{ "SabotAvD", 85, 10, 81, 10, 124, 4, C.sombre },
		{ "SabotArG", 65, 10, 43, 10, 124, 4, C.sombre },
		{ "SabotArD", 85, 10, 43, 10, 124, 4, C.sombre },
		{ "Queue", 78, 4, 34, 6, 76, 18, C.pelage },
		{ "QueueTouffe", 77, 6, 33, 7, 92, 6, C.sombre },
	}
	yeux(l, 71, 85, 110, 48, 4)
	-- Cou penché (demande de KHALDI, 2026-12-09) : de l'épaule au dessous de la tête au lieu d'une colonne de cubes
	local A, B = { 86, 48 }, { 100, 76 }
	incline(l, "Cou", 72, 16, A, B, 12, 0, nil, nil, C.pelage)
	incline(l, "CouBase", 71, 18, A, B, 16, 0, 0, 10, C.pelage)
	ANIMAUX.ChameauDeMars = {
		rang = 4,
		rarete = "PeuCommun",
		nom = "Chameau de Mars",
		phrase = "Ses bosses gardent l'eau de Mars",
		parties = l,
	}
end

-- 5. Caméléon de Jupiter (Rare) : un caméléon crème à bandes orange et brunes, la grande tache rouge sur les flancs
do
	local C = { creme = "#F0D8B0", orange = "#D88848", brun = "#A05A30", rouge = "#C83A2A", oeil = "#E8B060" }
	C.sombre, C.vif, C.sol, C.poussiere, C.galet = "#2A1A14", "#FF9A40", "#A0523A", "#C8744E", "#6A6488"
	local l = {
		{ "Corps", 66, 28, 46, 48, 90, 26, C.creme },
		{ "Bande1", 65, 30, 45, 50, 96, 4, C.orange },
		{ "Bande2", 65, 30, 45, 50, 106, 4, C.brun },
		{ "Crete", 76, 8, 48, 44, 86, 5, C.vif, NEON },
		{ "TacheG", 64, 1, 64, 10, 99, 6, C.rouge },
		{ "TacheD", 95, 1, 64, 10, 99, 6, C.rouge },
		{ "Tete", 68, 24, 92, 22, 88, 22, C.creme },
		{ "Casque", 72, 16, 90, 16, 80, 10, C.orange },
		{ "Bouche", 70, 20, 114, 1, 104, 2, C.sombre },
		{ "PatteAvG", 64, 6, 84, 6, 114, 14, C.creme },
		{ "PatteAvD", 90, 6, 84, 6, 114, 14, C.creme },
		{ "PatteArG", 64, 6, 50, 6, 114, 14, C.creme },
		{ "PatteArD", 90, 6, 50, 6, 114, 14, C.creme },
		{ "Queue1", 76, 8, 34, 14, 106, 6, C.creme },
		{ "Queue2", 76, 8, 26, 8, 106, 18, C.orange },
		{ "Queue3", 76, 8, 34, 6, 118, 6, C.brun },
	}
	yeux(l, 66, 86, 110, 92, 8, C.oeil)
	ANIMAUX.CameleonDeJupiter = {
		rang = 5,
		rarete = "Rare",
		nom = "Caméléon de Jupiter",
		phrase = "Il a la tempête de Jupiter sur le dos",
		parties = l,
	}
end

-- 6. Flamant de Vénus (Rare) : un flamant rose orangé sur une patte, le bout des ailes jaune comme les nuages de Vénus
do
	local C = { rose = "#F0A0A8", fonce = "#E07888", bec = "#F0E0D0", noir = "#2A2028", jaune = "#FFE080" }
	C.patte, C.sol, C.poussiere, C.galet = "#E89098", "#A0523A", "#C8744E", "#6A6488"
	local l = {
		{ "Corps", 64, 32, 50, 40, 68, 22, C.rose },
		{ "AileG", 62, 4, 52, 34, 70, 16, C.fonce },
		{ "AileD", 94, 4, 52, 34, 70, 16, C.fonce },
		{ "PlumeG", 61, 4, 50, 8, 72, 10, C.jaune, NEON },
		{ "PlumeD", 95, 4, 50, 8, 72, 10, C.jaune, NEON },
		{ "Queue", 70, 20, 42, 10, 70, 10, C.fonce },
		{ "Tete", 74, 12, 90, 16, 26, 12, C.rose },
		{ "Bec", 76, 8, 106, 8, 30, 6, C.bec },
		{ "BoutBec", 76, 8, 110, 5, 35, 6, C.noir },
		{ "Jambe", 78, 4, 68, 4, 90, 38, C.patte },
		{ "PatteRepliee", 82, 4, 60, 12, 102, 4, C.patte },
		{ "Pied", 76, 8, 66, 10, 126, 2, C.patte },
	}
	yeux(l, 74, 83, 106, 29, 3)
	-- Cou penché (demande de KHALDI, 2026-12-09) : de l'épaule au dessous de la tête au lieu d'une colonne de cubes
	local A, B = { 84, 56 }, { 97, 94 }
	incline(l, "Cou", 76, 8, A, B, 8, 0, nil, nil, C.rose)
	incline(l, "CouBase", 75, 10, A, B, 11, 0, 0, 8, C.rose)
	ANIMAUX.FlamantDeVenus = {
		rang = 6,
		rarete = "Rare",
		nom = "Flamant de Vénus",
		phrase = "Il dort sur une patte dans les nuages de Vénus",
		parties = l,
	}
end

-- 7. Lémurien des anneaux (Épique) : un maki gris au masque noir, sa longue queue dressée a les anneaux de Saturne
do
	local C = { gris = "#9A9AA8", clair = "#E8E8F0", noir = "#2A2A34", oeil = "#FFA020", anneau = "#FFD870" }
	C.sol, C.poussiere, C.galet = "#A0523A", "#C8744E", "#6A6488"
	local l = {
		{ "Corps", 66, 28, 52, 34, 86, 28, C.gris },
		{ "Ventre", 70, 20, 86, 2, 92, 20, C.clair },
		{ "Tete", 68, 24, 76, 22, 64, 22, C.gris },
		{ "Visage", 70, 20, 98, 1, 68, 16, C.clair },
		{ "MasqueG", 70, 9, 99, 1, 70, 8, C.noir },
		{ "MasqueD", 81, 9, 99, 1, 70, 8, C.noir },
		{ "Museau", 75, 10, 98, 8, 76, 8, C.clair },
		{ "Nez", 77, 6, 106, 1, 77, 3, C.noir },
		{ "OreilleG", 66, 6, 80, 4, 58, 10, C.gris },
		{ "OreilleD", 92, 6, 80, 4, 58, 10, C.gris },
		{ "BrasG", 66, 6, 80, 6, 94, 22, C.gris },
		{ "BrasD", 88, 6, 80, 6, 94, 22, C.gris },
		{ "PiedG", 66, 8, 74, 16, 122, 6, C.gris },
		{ "PiedD", 86, 8, 74, 16, 122, 6, C.gris },
		{ "QueueBase", 76, 8, 40, 14, 106, 8, C.gris },
		{ "Queue1", 76, 8, 34, 8, 98, 10, C.noir },
		{ "Queue2", 76, 8, 34, 8, 88, 10, C.clair },
		{ "Queue3", 76, 8, 34, 8, 78, 10, C.noir },
		{ "Queue4", 76, 8, 34, 8, 68, 10, C.clair },
		{ "Queue5", 76, 8, 34, 8, 58, 10, C.noir },
		{ "Queue6", 76, 8, 34, 8, 48, 10, C.clair },
		{ "QueueBout", 76, 8, 38, 10, 40, 8, C.noir },
		{ "Anneau1", 74, 12, 32, 12, 80, 2, C.anneau, NEON },
		{ "Anneau2", 74, 12, 32, 12, 60, 2, C.anneau, NEON },
	}
	yeux(l, 72, 83, 101, 72, 5, C.oeil)
	ANIMAUX.LemurienDesAnneaux = {
		rang = 7,
		rarete = "Epique",
		nom = "Lémurien des anneaux",
		phrase = "Sa queue a les anneaux de Saturne",
		parties = l,
	}
end

-- 8. Orque de Neptune (Mythique) : une orque bleu nuit et blanche qui flotte, ceinte d'un anneau de glace qui luit
do
	local C = { bleu = "#1E2E6A", blanc = "#F0F4FF", cyan = "#80E8FF" }
	C.sol, C.poussiere, C.galet = "#A0523A", "#C8744E", "#6A6488"
	local l = {
		{ "Corps", 62, 36, 36, 72, 70, 30, C.bleu },
		{ "Ventre", 68, 24, 50, 60, 99, 2, C.blanc },
		{ "Tete", 64, 32, 108, 18, 74, 24, C.bleu },
		{ "Machoire", 66, 28, 108, 20, 94, 6, C.blanc },
		{ "TacheOeilG", 63, 1, 110, 10, 78, 5, C.blanc },
		{ "TacheOeilD", 96, 1, 110, 10, 78, 5, C.blanc },
		{ "Aileron", 78, 4, 70, 14, 46, 26, C.bleu },
		{ "AileronHaut", 78, 4, 66, 8, 38, 10, C.bleu },
		{ "NageoireG", 54, 10, 88, 14, 92, 5, C.bleu },
		{ "NageoireD", 96, 10, 88, 14, 92, 5, C.bleu },
		{ "Queue", 70, 20, 18, 20, 78, 14, C.bleu },
		{ "Caudale", 56, 48, 10, 10, 80, 5, C.bleu },
		{ "AnneauGlace", 61, 38, 76, 3, 69, 32, C.cyan, NEON },
		{ "Cristal1", 76, 8, 58, 6, 68, 3, C.cyan, NEON },
		{ "Cristal2", 76, 8, 90, 6, 68, 3, C.cyan, NEON },
	}
	yeux(l, 66, 90, 126, 82, 4)
	ANIMAUX.OrqueDeNeptune = {
		rang = 8,
		rarete = "Mythique",
		nom = "Orque de Neptune",
		phrase = "Elle nage dans les vents glacés de Neptune",
		parties = l,
	}
end

-- 9. Pieuvre de Saturne (Secret) : une pieuvre géante couleur sable à bandes, un anneau qui luit autour de la tête
-- et une petite lune qui tourne autour
do
	local C = { peau = "#D8A860", bande = "#B8783A", clair = "#F0D8A8", anneau = "#FFE8A0", ventouse = "#F0C8A0" }
	C.sol, C.poussiere, C.galet = "#A0523A", "#C8744E", "#6A6488"
	local l = {
		{ "Corps", 58, 44, 52, 44, 51, 44, C.peau },
		{ "Sommet", 64, 32, 58, 32, 43, 9, C.peau },
		{ "Bande1", 57, 46, 51, 46, 63, 6, C.bande },
		{ "Bande2", 57, 46, 51, 46, 77, 5, C.bande },
		{ "Anneau", 34, 92, 46, 56, 71, 3, C.anneau, NEON },
		{ "Lune", 108, 8, 80, 8, 55, 8, C.clair, NEON },
		{ "Jupe", 60, 40, 56, 36, 95, 26, C.peau },
		{ "TentAvG", 60, 8, 90, 30, 121, 7, C.peau },
		{ "TentAvD", 92, 8, 90, 30, 121, 7, C.peau },
		{ "BoutAvG", 60, 8, 118, 6, 113, 8, C.peau },
		{ "BoutAvD", 92, 8, 118, 6, 113, 8, C.peau },
		{ "VentouseG", 61, 6, 124, 1, 115, 4, C.ventouse },
		{ "VentouseD", 93, 6, 124, 1, 115, 4, C.ventouse },
		{ "TentLatG", 44, 20, 70, 8, 121, 7, C.peau },
		{ "TentLatD", 96, 20, 70, 8, 121, 7, C.peau },
		{ "TentArG", 58, 10, 26, 30, 121, 7, C.peau },
		{ "TentArD", 92, 10, 26, 30, 121, 7, C.peau },
	}
	yeux(l, 64, 88, 98, 81, 8)
	ANIMAUX.PieuvreDeSaturne = {
		rang = 0,
		rarete = "Secret",
		nom = "Pieuvre de Saturne",
		phrase = "Ses huit bras tournent autour de Saturne",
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
