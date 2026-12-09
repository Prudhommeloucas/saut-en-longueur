--!nocheck
-- T-611 (partie animaux) : construit les 9 animaux de la zone 11 (Nuages).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 11 seulement.
-- AJOUTER = false : aperçu dans ServerStorage.AnimauxApercu, hors du jeu. AJOUTER = true : ReplicatedStorage.Assets.Animaux
-- (à faire en accord avec P1, qui refait le format des plans d'animaux : taille selon le rang, articulations).
--
-- Style « réaliste féerique » (choix de Loucas, 2026-12-07) : vraies proportions et vrais plumages comme les zones 5 à 10,
-- avec des touches de ciel (laine-nuage, ailes nacrées, reflets dorés). Yeux lisibles (reflet blanc), pas de joues roses.
-- La plupart flottent un peu au-dessus d'un petit nuage en cubes (6 px, choix de Loucas, 2026-12-09), qui fait partie du modèle.
--
-- Même repère que animaux_z10 : chaque Part est décrite vue de face (fx, fw), vue de profil (pz, pw),
-- hauteur (haut, h), en pixels de planche (sol à y = 128). 20 px = 1 stud. L'animal regarde vers -Z (pz grand = devant).
-- Ce fichier est aussi la source de la planche : assets/plans/planche_animaux.ps1 le relit. Garder le format des lignes :
--   { "Nom", fx, fw, pz, pw, haut, h, C.couleur[, NEON] }   et   yeux(l, fxG, fxD, zAvant, haut, taille[, C.couleur])
-- Les détails dépassent d'au moins 1 px de la pièce qu'ils couvrent : jamais deux faces dans le même plan.

local AJOUTER = false
local ZONE = 11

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

-- 1. Colombe (Commun) : perchée sur un petit nuage
do
	local C = { blanc = "#F6F6F8", gris = "#D8DCE4", fonce = "#A8AEBA", creme = "#FBF8F2", bec = "#C89AA0" }
	C.becBout, C.irise, C.rose = "#4A4046", "#9AD8C8", "#D88A8A"
	C.nuage, C.nuageOmbre = "#FFFFFF", "#DCE8F6"
	local l = {
		{ "Nuage", 56, 48, 40, 56, 116, 12, C.nuage },
		{ "NuageOmbre", 55, 50, 39, 58, 124, 4, C.nuageOmbre },
		{ "NuageBosse1", 60, 18, 46, 18, 110, 7, C.nuage },
		{ "NuageBosse2", 84, 16, 76, 16, 111, 6, C.nuage },
		{ "Corps", 68, 24, 54, 30, 78, 24, C.blanc },
		{ "Ventre", 70, 20, 80, 5, 84, 16, C.creme },
		{ "Cou", 70, 20, 82, 10, 78, 6, C.irise },
		{ "Tete", 71, 18, 80, 16, 64, 18, C.blanc },
		{ "Bec", 77, 6, 96, 5, 73, 3, C.bec },
		{ "BecBout", 77, 6, 100, 2, 73, 3, C.becBout },
		{ "AileG", 66, 3, 50, 30, 80, 18, C.gris },
		{ "AileGPointe", 66, 3, 42, 8, 90, 6, C.fonce },
		{ "AileD", 91, 3, 50, 30, 80, 18, C.gris },
		{ "AileDPointe", 91, 3, 42, 8, 90, 6, C.fonce },
		{ "Queue", 72, 16, 38, 16, 92, 5, C.gris },
		{ "QueueBout", 71, 18, 37, 3, 91, 7, C.fonce },
		{ "PatteG", 74, 3, 68, 3, 102, 8, C.rose },
		{ "PatteD", 83, 3, 68, 3, 102, 8, C.rose },
	}
	yeux(l, 70, 85, 97, 68, 5)
	ANIMAUX.Colombe =
		{ rang = 1, rarete = "Commun", nom = "Colombe", phrase = "Perchée sur un petit nuage", parties = l }
end

-- 2. Agneau nuage (Commun) : sa laine est un vrai nuage, qui laisse tomber quelques gouttes
do
	local C = { laine = "#F6F8FC", laine2 = "#E4ECF8", visage = "#EAD8C8", museau = "#F0C8C0", nez = "#4A3A3A" }
	C.rose, C.sabot, C.goutte = "#F2B8B8", "#5A4A48", "#8FD0FF"
	local l = {
		{ "Corps", 62, 36, 44, 44, 70, 32, C.laine },
		{ "Laine1", 60, 18, 48, 20, 66, 14, C.laine2 },
		{ "Laine2", 82, 18, 62, 22, 64, 14, C.laine2 },
		{ "Laine3", 70, 20, 40, 14, 74, 20, C.laine2 },
		{ "Laine4", 66, 28, 78, 12, 62, 12, C.laine },
		{ "Tete", 70, 20, 86, 18, 56, 22, C.visage },
		{ "Toupet", 72, 16, 92, 10, 52, 8, C.laine },
		{ "Museau", 74, 12, 104, 4, 68, 9, C.museau },
		{ "Nez", 77, 6, 108, 1, 68, 3, C.nez },
		{ "OreilleG", 62, 9, 94, 5, 62, 4, C.visage },
		{ "OreilleGInt", 63, 6, 99, 1, 62, 3, C.rose },
		{ "OreilleD", 89, 9, 94, 5, 62, 4, C.visage },
		{ "OreilleDInt", 91, 6, 99, 1, 62, 3, C.rose },
		{ "PatteAvG", 66, 7, 80, 7, 100, 22, C.visage },
		{ "SabotAvG", 66, 7, 80, 8, 122, 6, C.sabot },
		{ "PatteAvD", 87, 7, 80, 7, 100, 22, C.visage },
		{ "SabotAvD", 87, 7, 80, 8, 122, 6, C.sabot },
		{ "PatteArG", 66, 7, 48, 7, 100, 22, C.visage },
		{ "SabotArG", 66, 7, 48, 8, 122, 6, C.sabot },
		{ "PatteArD", 87, 7, 48, 7, 100, 22, C.visage },
		{ "SabotArD", 87, 7, 48, 8, 122, 6, C.sabot },
		{ "Queue", 74, 12, 38, 6, 76, 10, C.laine },
		{ "Goutte1", 60, 2, 60, 2, 108, 3, C.goutte },
		{ "Goutte2", 97, 2, 70, 2, 112, 3, C.goutte },
		{ "Goutte3", 62, 2, 76, 2, 116, 3, C.goutte },
	}
	yeux(l, 69, 86, 105, 62, 5)
	ANIMAUX.AgneauNuage =
		{ rang = 2, rarete = "Commun", nom = "Agneau nuage", phrase = "Sa laine est un vrai nuage", parties = l }
end

-- 3. Papillon céleste (Peu commun) : des ailes couleur de ciel, posé sur un nuage
do
	local C = { corps = "#2A2A40", pattes = "#1A1A28", bleu = "#4AA8F0", bleuC = "#8FD0FF", nuit = "#1E3A6A" }
	C.dore, C.blanc = "#F2C84A", "#FFFFFF"
	C.nuage, C.nuageOmbre = "#FFFFFF", "#DCE8F6"
	local l = {
		{ "Nuage", 58, 44, 40, 50, 118, 10, C.nuage },
		{ "NuageOmbre", 57, 46, 39, 52, 124, 4, C.nuageOmbre },
		{ "NuageBosse", 64, 20, 46, 20, 112, 7, C.nuage },
		{ "Corps", 77, 6, 56, 26, 90, 6, C.corps },
		{ "Pattes", 78, 4, 62, 10, 96, 10, C.pattes },
		{ "Tete", 76, 8, 82, 7, 88, 8, C.corps },
		{ "AntenneG", 75, 1, 87, 1, 74, 14, C.corps },
		{ "AntenneGBout", 74, 3, 86, 3, 72, 3, C.dore },
		{ "AntenneD", 84, 1, 87, 1, 74, 14, C.corps },
		{ "AntenneDBout", 83, 3, 86, 3, 72, 3, C.dore },
		{ "AileHautG", 50, 27, 66, 2, 52, 38, C.bleu },
		{ "AileHautGBord", 49, 6, 65, 4, 51, 20, C.nuit },
		{ "AileBasG", 56, 21, 63, 2, 84, 22, C.bleuC },
		{ "TacheG1", 56, 4, 68, 1, 58, 4, C.dore },
		{ "TacheG2", 64, 3, 68, 1, 70, 3, C.blanc },
		{ "TacheG3", 62, 3, 65, 1, 96, 3, C.dore },
		{ "AileHautD", 83, 27, 66, 2, 52, 38, C.bleu },
		{ "AileHautDBord", 105, 6, 65, 4, 51, 20, C.nuit },
		{ "AileBasD", 83, 21, 63, 2, 84, 22, C.bleuC },
		{ "TacheD1", 100, 4, 68, 1, 58, 4, C.dore },
		{ "TacheD2", 93, 3, 68, 1, 70, 3, C.blanc },
		{ "TacheD3", 95, 3, 65, 1, 96, 3, C.dore },
	}
	yeux(l, 75, 82, 90, 89, 3)
	ANIMAUX.PapillonCeleste = {
		rang = 3,
		rarete = "PeuCommun",
		nom = "Papillon céleste",
		phrase = "Ses ailes ont la couleur du ciel",
		parties = l,
	}
end

-- 4. Hibou du ciel (Peu commun) : il veille au-dessus des nuages, une étoile dans les plumes
do
	local C = { plume = "#E8EEF6", ventre = "#F8FAFF", gris = "#A8B4C8", aile = "#B8C8DC", bec = "#5A5048" }
	C.dore, C.nuage, C.nuageOmbre = "#F2C84A", "#FFFFFF", "#DCE8F6"
	local l = {
		{ "Nuage", 54, 52, 38, 60, 116, 12, C.nuage },
		{ "NuageOmbre", 53, 54, 37, 62, 124, 4, C.nuageOmbre },
		{ "NuageBosse", 84, 20, 74, 20, 110, 7, C.nuage },
		{ "Corps", 64, 32, 50, 30, 68, 42, C.plume },
		{ "Ventre", 69, 22, 79, 2, 78, 28, C.ventre },
		{ "Tache1", 72, 3, 80, 2, 84, 2, C.gris },
		{ "Tache2", 83, 3, 80, 2, 90, 2, C.gris },
		{ "Tache3", 75, 3, 80, 2, 98, 2, C.gris },
		{ "Tache4", 86, 2, 80, 2, 102, 2, C.gris },
		{ "Tete", 62, 36, 56, 28, 38, 32, C.plume },
		{ "Disque", 66, 28, 84, 2, 42, 24, C.ventre },
		{ "IrisG", 69, 10, 86, 1, 48, 10, C.dore },
		{ "IrisD", 81, 10, 86, 1, 48, 10, C.dore },
		{ "Bec", 78, 4, 86, 3, 58, 6, C.bec },
		{ "AigretteG", 62, 6, 64, 6, 30, 10, C.gris },
		{ "AigretteD", 92, 6, 64, 6, 30, 10, C.gris },
		{ "Etoile", 88, 4, 76, 4, 35, 4, C.dore, NEON },
		{ "AileG", 62, 3, 52, 26, 72, 34, C.aile },
		{ "AileGPointe", 61, 3, 50, 10, 98, 10, C.gris },
		{ "AileD", 95, 3, 52, 26, 72, 34, C.aile },
		{ "AileDPointe", 96, 3, 50, 10, 98, 10, C.gris },
		{ "PiedG", 68, 8, 72, 8, 106, 4, C.bec },
		{ "PiedD", 84, 8, 72, 8, 106, 4, C.bec },
		{ "Queue", 70, 20, 46, 6, 102, 10, C.gris },
	}
	yeux(l, 71, 83, 88, 50, 6)
	ANIMAUX.HibouDuCiel = {
		rang = 4,
		rarete = "PeuCommun",
		nom = "Hibou du ciel",
		phrase = "Il veille au-dessus des nuages",
		parties = l,
	}
end

-- 5. Raie volante (Rare) : elle glisse sur le vent, au-dessus d'un nuage
do
	local C = { dos = "#3A5A8A", ventre = "#F2F6FC", bout = "#2A4068", vent = "#D8F0FF" }
	C.nuage, C.nuageOmbre = "#FFFFFF", "#DCE8F6"
	local l = {
		{ "Nuage", 50, 60, 30, 70, 114, 14, C.nuage },
		{ "NuageOmbre", 49, 62, 29, 72, 124, 4, C.nuageOmbre },
		{ "NuageBosse1", 56, 22, 40, 24, 108, 7, C.nuage },
		{ "NuageBosse2", 84, 20, 70, 22, 109, 6, C.nuage },
		{ "Corps", 64, 32, 50, 40, 70, 10, C.dos },
		{ "Ventre", 65, 30, 52, 36, 79, 2, C.ventre },
		{ "TacheG", 66, 8, 70, 10, 69, 1, C.ventre },
		{ "TacheD", 86, 8, 70, 10, 69, 1, C.ventre },
		{ "AileG1", 44, 20, 56, 28, 72, 6, C.dos },
		{ "AileGDessous", 45, 18, 57, 26, 77, 2, C.ventre },
		{ "AileG2", 30, 14, 62, 16, 70, 6, C.dos },
		{ "AileGPointe", 22, 8, 66, 8, 66, 6, C.bout },
		{ "AileD1", 96, 20, 56, 28, 72, 6, C.dos },
		{ "AileDDessous", 97, 18, 57, 26, 77, 2, C.ventre },
		{ "AileD2", 116, 14, 62, 16, 70, 6, C.dos },
		{ "AileDPointe", 130, 8, 66, 8, 66, 6, C.bout },
		{ "CorneG", 64, 4, 90, 8, 72, 6, C.bout },
		{ "CorneD", 92, 4, 90, 8, 72, 6, C.bout },
		{ "Bouche", 70, 20, 90, 2, 74, 4, C.bout },
		{ "Queue", 79, 2, 14, 36, 74, 2, C.bout },
		{ "Vent1", 40, 12, 40, 2, 84, 1, C.vent },
		{ "Vent2", 108, 14, 44, 2, 82, 1, C.vent },
		{ "Vent3", 70, 10, 30, 2, 64, 1, C.vent },
	}
	yeux(l, 63, 93, 91, 74, 4)
	ANIMAUX.RaieVolante =
		{ rang = 5, rarete = "Rare", nom = "Raie volante", phrase = "Elle glisse sur le vent", parties = l }
end

-- 6. Aigle tempête (Rare) : il plane au cœur des orages, un éclair doré entre les serres
do
	local C = { gris = "#5A6274", poitrail = "#7A8296", blanc = "#F0F2F6", bec = "#F2C84A", crochet = "#C8962A" }
	C.aile, C.fonce, C.griffe, C.dore = "#4A5264", "#343A48", "#2A2A2A", "#FFD84A"
	C.nuage, C.nuageOmbre = "#B8C2D0", "#949EAE"
	local l = {
		{ "Nuage", 52, 56, 34, 66, 114, 14, C.nuage },
		{ "NuageOmbre", 51, 58, 33, 68, 124, 4, C.nuageOmbre },
		{ "NuageBosse", 56, 20, 40, 22, 108, 7, C.nuage },
		{ "Corps", 66, 28, 48, 34, 66, 34, C.gris },
		{ "Poitrail", 70, 20, 81, 2, 70, 26, C.poitrail },
		{ "Tete", 68, 24, 72, 22, 44, 24, C.blanc },
		{ "Sourcils", 67, 26, 90, 4, 50, 3, C.blanc },
		{ "Bec", 74, 12, 94, 8, 52, 8, C.bec },
		{ "BecCrochet", 75, 10, 100, 4, 60, 5, C.crochet },
		{ "AileG", 52, 14, 46, 30, 50, 36, C.aile },
		{ "AileGPlumes", 46, 8, 50, 22, 40, 26, C.fonce },
		{ "AileD", 94, 14, 46, 30, 50, 36, C.aile },
		{ "AileDPlumes", 106, 8, 50, 22, 40, 26, C.fonce },
		{ "PatteG", 70, 6, 66, 8, 100, 8, C.bec },
		{ "SerreG", 69, 8, 72, 4, 106, 2, C.griffe },
		{ "PatteD", 84, 6, 66, 8, 100, 8, C.bec },
		{ "SerreD", 83, 8, 72, 4, 106, 2, C.griffe },
		{ "Queue", 70, 20, 36, 14, 92, 14, C.gris },
		{ "QueueBout", 69, 22, 34, 4, 100, 8, C.fonce },
		{ "Eclair1", 92, 4, 82, 2, 86, 8, C.dore, NEON },
		{ "Eclair2", 89, 7, 82, 2, 93, 3, C.dore, NEON },
		{ "Eclair3", 89, 4, 82, 2, 95, 9, C.dore, NEON },
	}
	yeux(l, 67, 88, 95, 54, 5)
	ANIMAUX.AigleTempete =
		{ rang = 6, rarete = "Rare", nom = "Aigle tempête", phrase = "Il plane au cœur des orages", parties = l }
end

-- 7. Pégase (Épique) : un cheval blanc aux ailes bordées d'or, sabots dorés
do
	local C = { blanc = "#F6F6FA", ombre = "#E0E4EE", naseau = "#C8B8C0", criniere = "#9FD8F8", plume = "#EEF2FA" }
	C.dore, C.nuage, C.nuageOmbre = "#F2C84A", "#FFFFFF", "#DCE8F6"
	local l = {
		{ "Nuage", 46, 68, 20, 110, 120, 8, C.nuage },
		{ "NuageOmbre", 45, 70, 19, 112, 125, 3, C.nuageOmbre },
		{ "Corps", 66, 28, 40, 56, 60, 28, C.blanc },
		{ "Ventre", 65, 30, 46, 44, 86, 4, C.ombre },
		{ "Tete", 70, 20, 102, 16, 20, 18, C.blanc },
		{ "Museau", 72, 16, 116, 12, 28, 12, C.blanc },
		{ "Naseaux", 74, 12, 128, 1, 32, 4, C.naseau },
		{ "OreilleG", 71, 4, 106, 4, 12, 9, C.blanc },
		{ "OreilleD", 85, 4, 106, 4, 12, 9, C.blanc },
		{ "Toupet", 76, 8, 114, 5, 16, 8, C.criniere },
		{ "AileG1", 54, 12, 50, 36, 42, 24, C.plume },
		{ "AileG2", 42, 14, 44, 34, 28, 28, C.plume },
		{ "AileG3", 32, 12, 38, 30, 14, 28, C.plume },
		{ "AileGBord", 31, 14, 37, 32, 12, 4, C.dore },
		{ "AileD1", 94, 12, 50, 36, 42, 24, C.plume },
		{ "AileD2", 104, 14, 44, 34, 28, 28, C.plume },
		{ "AileD3", 116, 12, 38, 30, 14, 28, C.plume },
		{ "AileDBord", 115, 14, 37, 32, 12, 4, C.dore },
		{ "PatteAvG", 68, 7, 86, 7, 88, 22, C.blanc },
		{ "SabotAvG", 68, 7, 86, 8, 110, 4, C.dore },
		{ "PatteAvD", 85, 7, 86, 7, 88, 22, C.blanc },
		{ "SabotAvD", 85, 7, 86, 8, 110, 4, C.dore },
		{ "CuisseArG", 65, 9, 42, 16, 70, 22, C.blanc },
		{ "PatteArG", 68, 7, 46, 7, 88, 22, C.blanc },
		{ "SabotArG", 68, 7, 46, 8, 110, 4, C.dore },
		{ "CuisseArD", 86, 9, 42, 16, 70, 22, C.blanc },
		{ "PatteArD", 85, 7, 46, 7, 88, 22, C.blanc },
		{ "SabotArD", 85, 7, 46, 8, 110, 4, C.dore },
		{ "Queue1", 76, 8, 32, 8, 62, 16, C.criniere },
		{ "Queue2", 75, 10, 28, 8, 74, 22, C.criniere },
	}
	yeux(l, 69, 86, 119, 23, 5)
	-- Cou penché (demande de KHALDI, 2026-12-09) : de l'épaule au dessous de la tête au lieu d'une colonne de cubes
	local A, B = { 90, 62 }, { 109, 96 }
	incline(l, "Cou", 71, 18, A, B, 14, 0, nil, nil, C.blanc)
	incline(l, "CouBase", 70, 20, A, B, 20, 0, 0, 14, C.blanc)
	incline(l, "Criniere1", 78, 4, A, B, 5, -11, 2, 14, C.criniere)
	incline(l, "Criniere2", 78, 4, A, B, 5, -8, 14, 40, C.criniere)
	ANIMAUX.Pegase = { rang = 7, rarete = "Epique", nom = "Pégase", phrase = "Des ailes bordées d'or", parties = l }
end

-- 8. Griffon (Mythique) : moitié aigle, moitié lion, tout en or
do
	local C = { fauve = "#D8A858", fauveF = "#B88840", creme = "#F0D8A0", plumeB = "#F4EEDC", aile = "#A87838" }
	C.dore, C.doreF, C.griffe = "#F2C84A", "#C8962A", "#3A3030"
	C.nuage, C.nuageOmbre = "#FFFFFF", "#DCE8F6"
	local l = {
		{ "Nuage", 44, 72, 18, 116, 120, 8, C.nuage },
		{ "NuageOmbre", 43, 74, 17, 118, 125, 3, C.nuageOmbre },
		{ "Corps", 64, 32, 38, 58, 58, 30, C.fauve },
		{ "Ventre", 63, 34, 44, 40, 86, 4, C.creme },
		{ "Poitrail", 66, 28, 92, 8, 56, 30, C.plumeB },
		{ "Cou", 68, 24, 94, 14, 38, 26, C.plumeB },
		{ "Tete", 67, 26, 98, 22, 24, 24, C.plumeB },
		{ "Bec", 74, 12, 120, 10, 34, 8, C.dore },
		{ "BecCrochet", 75, 10, 126, 5, 40, 6, C.doreF },
		{ "PlumeTeteG", 67, 5, 98, 6, 16, 10, C.dore },
		{ "PlumeTeteD", 88, 5, 98, 6, 16, 10, C.dore },
		{ "PatteAvG", 68, 7, 90, 7, 88, 22, C.dore },
		{ "SerreAvG", 67, 9, 92, 9, 110, 4, C.griffe },
		{ "PatteAvD", 85, 7, 90, 7, 88, 22, C.dore },
		{ "SerreAvD", 84, 9, 92, 9, 110, 4, C.griffe },
		{ "CuisseArG", 63, 10, 40, 18, 66, 24, C.fauve },
		{ "PatteArG", 67, 7, 44, 8, 88, 22, C.fauve },
		{ "PiedArG", 66, 9, 44, 10, 110, 4, C.fauveF },
		{ "CuisseArD", 87, 10, 40, 18, 66, 24, C.fauve },
		{ "PatteArD", 86, 7, 44, 8, 88, 22, C.fauve },
		{ "PiedArD", 85, 9, 44, 10, 110, 4, C.fauveF },
		{ "AileG1", 52, 12, 52, 40, 38, 24, C.aile },
		{ "AileG2", 40, 14, 46, 38, 22, 30, C.aile },
		{ "AileG3", 30, 12, 40, 34, 8, 30, C.aile },
		{ "AileGBord", 29, 14, 39, 36, 6, 4, C.dore },
		{ "AileD1", 96, 12, 52, 40, 38, 24, C.aile },
		{ "AileD2", 106, 14, 46, 38, 22, 30, C.aile },
		{ "AileD3", 118, 12, 40, 34, 8, 30, C.aile },
		{ "AileDBord", 117, 14, 39, 36, 6, 4, C.dore },
		{ "Queue1", 77, 6, 26, 12, 64, 6, C.fauve },
		{ "Queue2", 77, 6, 18, 8, 68, 20, C.fauve },
		{ "QueueTouffe", 75, 10, 14, 10, 86, 10, C.fauveF },
	}
	yeux(l, 66, 89, 121, 30, 5)
	ANIMAUX.Griffon = {
		rang = 8,
		rarete = "Mythique",
		nom = "Griffon",
		phrase = "Moitié aigle, moitié lion, tout en or",
		parties = l,
	}
end

-- 9. Baleine des nuages (Secret) : elle nage dans le ciel, constellée d'étoiles, et souffle un petit nuage
do
	local C = { bleu = "#B8D8F4", dos = "#9AC4EC", blanc = "#F6FAFF", pli = "#D0E4F6", fonce = "#5A7AA0" }
	C.dore, C.oeil, C.nuage = "#FFE07A", "#1B1B22", "#FFFFFF"
	local l = {
		{ "Nuage1", 30, 50, 20, 50, 114, 14, C.nuage },
		{ "Nuage2", 84, 46, 76, 60, 116, 12, C.nuage },
		{ "Corps", 52, 56, 40, 80, 44, 46, C.bleu },
		{ "Tete", 54, 52, 116, 20, 48, 40, C.bleu },
		{ "Ventre", 55, 50, 48, 90, 86, 8, C.blanc },
		{ "Pli1", 62, 36, 110, 26, 93, 2, C.pli },
		{ "Pli2", 70, 20, 112, 22, 94, 2, C.pli },
		{ "Dos", 56, 48, 46, 70, 41, 4, C.dos },
		{ "Dorsale", 76, 8, 54, 12, 34, 8, C.dos },
		{ "NageoireG", 34, 18, 92, 14, 74, 6, C.dos },
		{ "NageoireGBout", 26, 10, 90, 10, 78, 5, C.dos },
		{ "NageoireD", 108, 18, 92, 14, 74, 6, C.dos },
		{ "NageoireDBout", 124, 10, 90, 10, 78, 5, C.dos },
		{ "Queue1", 64, 32, 22, 20, 52, 30, C.bleu },
		{ "Caudale", 46, 68, 10, 14, 58, 8, C.dos },
		{ "CaudaleG", 40, 8, 8, 10, 54, 8, C.dos },
		{ "CaudaleD", 112, 8, 8, 10, 54, 8, C.dos },
		{ "Bouche", 53, 54, 122, 14, 74, 2, C.fonce },
		{ "Souffle1", 76, 8, 100, 6, 30, 15, C.blanc },
		{ "Souffle2", 70, 20, 98, 10, 22, 10, C.blanc },
		{ "Souffle3", 64, 10, 100, 8, 16, 8, C.blanc },
		{ "Souffle4", 86, 10, 96, 8, 14, 8, C.blanc },
		{ "OeilG", 53, 2, 126, 5, 64, 5, C.oeil },
		{ "RefletG", 52, 1, 129, 2, 65, 2, "#FFFFFF", NEON },
		{ "OeilD", 105, 2, 126, 5, 64, 5, C.oeil },
		{ "RefletD", 107, 1, 129, 2, 65, 2, "#FFFFFF", NEON },
		{ "Etoile1", 51, 2, 70, 3, 56, 2, C.dore, NEON },
		{ "Etoile2", 51, 2, 92, 3, 66, 2, C.dore, NEON },
		{ "Etoile3", 107, 2, 80, 3, 58, 2, C.dore, NEON },
		{ "Etoile4", 107, 2, 100, 3, 70, 2, C.dore, NEON },
		{ "Etoile5", 70, 2, 60, 3, 40, 2, C.dore, NEON },
		{ "Etoile6", 90, 2, 84, 3, 40, 2, C.dore, NEON },
	}
	ANIMAUX.BaleineDesNuages = {
		rang = 0,
		rarete = "Secret",
		nom = "Baleine des nuages",
		phrase = "Elle nage dans le ciel",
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
