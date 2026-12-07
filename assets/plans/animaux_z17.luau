--!nocheck
-- T-617 (partie animaux) : construit les 9 animaux de la zone 17 (Enfers de lave).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles de la zone 17 seulement.
-- AJOUTER = false : aperçu dans ServerStorage.AnimauxApercu, hors du jeu. AJOUTER = true : ReplicatedStorage.Assets.Animaux
-- (à faire en accord avec P1, qui refait le format des plans d'animaux : taille selon le rang, articulations).
--
-- Style « réaliste féerique » (choix de Loucas, 2026-12-07, comme les zones 11 à 16) : vraies proportions et vrais pelages,
-- des enfers de lave (obsidienne noire fendue de lave, flammes et cristaux de feu en Neon). Yeux lisibles (reflet blanc), pas de joues roses.
-- Ils sont posés sur un socle d'obsidienne à croûte rouge sombre, fendu de lave, qui fait partie du modèle.
--
-- Même repère que animaux_z10 et z11 : chaque Part est décrite vue de face (fx, fw), vue de profil (pz, pw),
-- hauteur (haut, h), en pixels de planche (sol à y = 128). 20 px = 1 stud. L'animal regarde vers -Z (pz grand = devant).
-- Ce fichier est aussi la source de la planche : assets/plans/planche_animaux.ps1 le relit. Garder le format des lignes :
--   { "Nom", fx, fw, pz, pw, haut, h, C.couleur[, NEON] }   et   yeux(l, fxG, fxD, zAvant, haut, taille[, C.couleur])
-- Les détails dépassent d'au moins 1 px de la pièce qu'ils couvrent : jamais deux faces dans le même plan.

local AJOUTER = false
local ZONE = 17

local S = 1 / 20
local NEON = Enum.Material.Neon
local OEIL, REFLET = "#1B1B22", "#FFFFFF"

-- p = { nom, fx, fw, pz, pw, haut, h, couleur (hex), matiere? } ; pc = centre du corps en profil
local function partie(modele: Model, pc: number, p)
	local part = Instance.new("Part")
	part.Name = p[1]
	part.Size = Vector3.new(p[3] * S, p[7] * S, p[5] * S)
	part.CFrame = CFrame.new((p[2] + p[3] / 2 - 80) * S, (128 - (p[6] + p[7] / 2)) * S, -((p[4] + p[5] / 2) - pc) * S)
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

-- 1. Scarabée de braise (Commun) : un scarabée-rhinocéros d'obsidienne, fendu de lave, qui roule une braise
do
	local C = { obsi = "#2A2228", obsiC = "#3E3440", lave = "#FF7020", braise = "#FFB040", croute = "#4A2A26" }
	local l = {
		{ "Socle", 54, 52, 36, 66, 120, 8, C.obsi },
		{ "Croute", 56, 48, 38, 62, 118, 3, C.croute },
		{ "Fissure", 62, 20, 102, 1, 123, 2, C.lave, NEON },
		{ "Corps", 68, 24, 50, 32, 96, 16, C.obsi },
		{ "Ligne", 79, 2, 50, 32, 95, 2, C.lave, NEON },
		{ "FissureG", 67, 1, 58, 12, 100, 3, C.lave, NEON },
		{ "FissureD", 92, 1, 58, 12, 100, 3, C.lave, NEON },
		{ "Pronotum", 70, 20, 82, 8, 98, 12, C.obsiC },
		{ "Tete", 74, 12, 90, 6, 100, 8, C.obsi },
		{ "Corne", 78, 4, 94, 6, 90, 10, C.obsiC },
		{ "CorneBout", 78, 4, 98, 2, 86, 6, C.braise, NEON },
		{ "PatteG1", 64, 4, 84, 2, 106, 12, C.obsi },
		{ "PatteG2", 62, 6, 70, 2, 106, 12, C.obsi },
		{ "PatteG3", 62, 6, 56, 2, 106, 12, C.obsi },
		{ "PatteD1", 92, 4, 84, 2, 106, 12, C.obsi },
		{ "PatteD2", 92, 6, 70, 2, 106, 12, C.obsi },
		{ "PatteD3", 92, 6, 56, 2, 106, 12, C.obsi },
		{ "Boule", 74, 12, 36, 12, 106, 12, C.braise, NEON },
	}
	yeux(l, 74, 83, 96, 101, 3, C.braise)
	ANIMAUX.ScarabeeDeBraise = {
		rang = 1,
		rarete = "Commun",
		nom = "Scarabée de braise",
		phrase = "Il roule une braise brûlante",
		parties = l,
	}
end

-- 2. Rat des cendres (Commun) : un rat gris cendre, des braises sur le dos et au bout de la queue
do
	local C = { cendre = "#5A5458", clair = "#8A8488", rose = "#E07080", lave = "#FF7020", braise = "#FFB040" }
	C.obsi, C.croute, C.oeil = "#2A2228", "#4A2A26", "#E83020"
	local l = {
		{ "Socle", 54, 52, 36, 66, 120, 8, C.obsi },
		{ "Croute", 56, 48, 38, 62, 118, 3, C.croute },
		{ "Fissure", 62, 20, 102, 1, 123, 2, C.lave, NEON },
		{ "Corps", 66, 28, 50, 34, 96, 22, C.cendre },
		{ "Ventre", 70, 20, 84, 2, 102, 14, C.clair },
		{ "Tete", 69, 22, 80, 16, 94, 18, C.cendre },
		{ "Museau", 73, 14, 96, 8, 100, 10, C.clair },
		{ "Nez", 77, 6, 104, 1, 102, 3, C.rose },
		{ "OreilleG", 64, 10, 84, 4, 84, 12, C.cendre },
		{ "OreilleGInt", 66, 6, 88, 1, 86, 8, C.rose },
		{ "OreilleD", 86, 10, 84, 4, 84, 12, C.cendre },
		{ "OreilleDInt", 88, 6, 88, 1, 86, 8, C.rose },
		{ "PatteAvG", 70, 6, 88, 6, 112, 6, C.rose },
		{ "PatteAvD", 84, 6, 88, 6, 112, 6, C.rose },
		{ "PatteArG", 66, 8, 54, 10, 112, 6, C.rose },
		{ "PatteArD", 86, 8, 54, 10, 112, 6, C.rose },
		{ "Queue", 78, 4, 30, 20, 112, 3, C.rose },
		{ "QueueBout", 77, 6, 26, 5, 110, 6, C.braise, NEON },
		{ "Braise1", 72, 4, 60, 4, 94, 3, C.braise, NEON },
		{ "Braise2", 82, 4, 72, 4, 94, 3, C.braise, NEON },
	}
	yeux(l, 71, 85, 96, 98, 4, C.oeil)
	ANIMAUX.RatDesCendres = {
		rang = 2,
		rarete = "Commun",
		nom = "Rat des cendres",
		phrase = "Il dort dans les cendres chaudes",
		parties = l,
	}
end

-- 3. Iguane d'obsidienne (Peu commun) : un iguane de pierre noire, crête et anneaux de queue en lave
do
	local C = { obsi = "#2A2228", obsiC = "#3E3440", lave = "#FF7020", braise = "#FFB040", sombre = "#6A1E1E" }
	C.croute = "#4A2A26"
	local l = {
		{ "Socle", 46, 68, 20, 110, 120, 8, C.obsi },
		{ "Croute", 48, 64, 22, 106, 118, 3, C.croute },
		{ "Fissure", 56, 24, 130, 1, 123, 2, C.lave, NEON },
		{ "Corps", 66, 28, 48, 44, 96, 18, C.obsi },
		{ "Pic1", 78, 4, 56, 6, 91, 6, C.lave, NEON },
		{ "Pic2", 78, 4, 66, 6, 89, 8, C.lave, NEON },
		{ "Pic3", 78, 4, 76, 6, 89, 8, C.lave, NEON },
		{ "Pic4", 78, 4, 86, 6, 91, 6, C.lave, NEON },
		{ "FissureG", 65, 1, 58, 24, 104, 2, C.lave, NEON },
		{ "FissureD", 94, 1, 58, 24, 104, 2, C.lave, NEON },
		{ "Cou", 68, 24, 90, 10, 94, 16, C.obsi },
		{ "Tete", 69, 22, 98, 18, 92, 16, C.obsi },
		{ "Museau", 71, 18, 116, 8, 96, 10, C.obsiC },
		{ "Fanon", 76, 8, 104, 6, 108, 10, C.sombre },
		{ "PatteAvG", 60, 8, 90, 8, 104, 14, C.obsi },
		{ "PiedAvG", 58, 10, 92, 10, 116, 2, C.obsiC },
		{ "PatteAvD", 92, 8, 90, 8, 104, 14, C.obsi },
		{ "PiedAvD", 92, 10, 92, 10, 116, 2, C.obsiC },
		{ "PatteArG", 60, 8, 52, 8, 104, 14, C.obsi },
		{ "PiedArG", 58, 10, 52, 10, 116, 2, C.obsiC },
		{ "PatteArD", 92, 8, 52, 8, 104, 14, C.obsi },
		{ "PiedArD", 92, 10, 52, 10, 116, 2, C.obsiC },
		{ "Queue1", 74, 12, 30, 18, 104, 10, C.obsi },
		{ "Queue2", 76, 8, 22, 10, 108, 8, C.obsi },
		{ "Bande1", 73, 14, 36, 2, 103, 12, C.lave, NEON },
		{ "Bande2", 75, 10, 25, 2, 107, 10, C.lave, NEON },
	}
	yeux(l, 69, 87, 116, 98, 4, C.braise)
	ANIMAUX.IguaneDObsidienne = {
		rang = 3,
		rarete = "PeuCommun",
		nom = "Iguane d'obsidienne",
		phrase = "Ses écailles sont en pierre noire",
		parties = l,
	}
end

-- 4. Vipère de magma (Peu commun) : une vipère noire enroulée, rayée de lave, la langue rouge
do
	local C = { obsi = "#2A2228", obsiC = "#3E3440", lave = "#FF7020", braise = "#FFB040", sombre = "#6A1E1E" }
	C.langue, C.croute = "#E83020", "#4A2A26"
	local l = {
		{ "Socle", 46, 68, 20, 110, 120, 8, C.obsi },
		{ "Croute", 48, 64, 22, 106, 118, 3, C.croute },
		{ "Fissure", 56, 24, 130, 1, 123, 2, C.lave, NEON },
		{ "Anneau1", 56, 48, 44, 52, 108, 10, C.obsi },
		{ "Anneau2", 60, 40, 50, 40, 98, 10, C.obsi },
		{ "Anneau3", 64, 32, 56, 30, 88, 10, C.obsi },
		{ "BandeA1", 55, 50, 60, 4, 110, 4, C.lave, NEON },
		{ "BandeA2", 59, 42, 62, 4, 100, 4, C.lave, NEON },
		{ "BandeA3", 63, 34, 66, 4, 90, 4, C.lave, NEON },
		{ "QueueBout", 100, 8, 90, 6, 112, 4, C.braise, NEON },
		{ "Corps", 72, 16, 74, 12, 62, 28, C.obsi },
		{ "Ventre", 74, 12, 86, 1, 66, 22, C.sombre },
		{ "BandeCou", 71, 18, 76, 2, 74, 4, C.lave, NEON },
		{ "Tete", 70, 20, 80, 20, 52, 14, C.obsi },
		{ "Machoires", 68, 24, 80, 12, 56, 10, C.obsi },
		{ "Museau", 74, 12, 100, 4, 56, 8, C.obsiC },
		{ "Langue", 78, 4, 104, 6, 62, 2, C.langue },
	}
	yeux(l, 70, 86, 100, 56, 4, C.braise)
	ANIMAUX.VipereDeMagma = {
		rang = 4,
		rarete = "PeuCommun",
		nom = "Vipère de magma",
		phrase = "Elle nage dans la lave",
		parties = l,
	}
end

-- 5. Loup des enfers (Rare) : un loup noir fendu de lave, une crinière et une queue de flammes
do
	local C = { obsi = "#2A2228", obsiC = "#3E3440", lave = "#FF7020", braise = "#FFB040", nez = "#111014" }
	C.croute = "#4A2A26"
	local l = {
		{ "Socle", 46, 68, 20, 110, 120, 8, C.obsi },
		{ "Croute", 48, 64, 22, 106, 118, 3, C.croute },
		{ "Fissure", 56, 24, 130, 1, 123, 2, C.lave, NEON },
		{ "Corps", 66, 28, 40, 52, 70, 26, C.obsi },
		{ "Poitrail", 68, 24, 90, 4, 72, 22, C.obsiC },
		{ "Cou", 70, 20, 84, 14, 56, 24, C.obsi },
		{ "Tete", 69, 22, 92, 18, 50, 20, C.obsi },
		{ "Museau", 73, 14, 110, 12, 60, 10, C.obsiC },
		{ "Nez", 76, 8, 122, 1, 60, 4, C.nez },
		{ "OreilleG", 69, 7, 94, 5, 40, 10, C.obsi },
		{ "OreilleD", 84, 7, 94, 5, 40, 10, C.obsi },
		{ "Flamme1", 75, 10, 80, 10, 48, 9, C.lave, NEON },
		{ "Flamme2", 75, 10, 66, 10, 64, 7, C.lave, NEON },
		{ "Flamme3", 75, 10, 52, 10, 66, 5, C.lave, NEON },
		{ "FissureG1", 65, 1, 54, 20, 78, 2, C.lave, NEON },
		{ "FissureG2", 65, 1, 64, 2, 76, 14, C.lave, NEON },
		{ "FissureD1", 94, 1, 54, 20, 78, 2, C.lave, NEON },
		{ "FissureD2", 94, 1, 64, 2, 76, 14, C.lave, NEON },
		{ "PatteAvG", 68, 6, 84, 6, 96, 20, C.obsi },
		{ "PiedAvG", 67, 8, 84, 8, 116, 4, C.obsiC },
		{ "PatteAvD", 86, 6, 84, 6, 96, 20, C.obsi },
		{ "PiedAvD", 85, 8, 84, 8, 116, 4, C.obsiC },
		{ "CuisseArG", 66, 9, 42, 14, 78, 22, C.obsi },
		{ "PatteArG", 68, 6, 44, 6, 96, 20, C.obsi },
		{ "PiedArG", 67, 8, 44, 8, 116, 4, C.obsiC },
		{ "CuisseArD", 85, 9, 42, 14, 78, 22, C.obsi },
		{ "PatteArD", 86, 6, 44, 6, 96, 20, C.obsi },
		{ "PiedArD", 85, 8, 44, 8, 116, 4, C.obsiC },
		{ "Queue", 76, 8, 28, 12, 66, 10, C.obsi },
		{ "QueueFlamme", 75, 10, 22, 8, 58, 12, C.lave, NEON },
	}
	yeux(l, 71, 85, 110, 56, 4, C.braise)
	ANIMAUX.LoupDesEnfers = {
		rang = 5,
		rarete = "Rare",
		nom = "Loup des enfers",
		phrase = "Ses yeux brûlent dans le noir",
		parties = l,
	}
end

-- 6. Taureau de lave (Rare) : un taureau d'obsidienne, cornes d'os à pointe de feu, naseaux qui rougeoient
do
	local C = { obsi = "#2A2228", museau = "#5A3A3A", lave = "#FF7020", braise = "#FFB040", os = "#E8DCC8" }
	C.sabot, C.croute = "#1A1418", "#4A2A26"
	local l = {
		{ "Socle", 42, 76, 14, 122, 120, 8, C.obsi },
		{ "Croute", 44, 72, 16, 118, 118, 3, C.croute },
		{ "Fissure", 52, 30, 136, 1, 123, 2, C.lave, NEON },
		{ "Corps", 62, 36, 36, 60, 62, 34, C.obsi },
		{ "Bosse", 64, 32, 76, 18, 56, 12, C.obsi },
		{ "FissureG1", 61, 1, 46, 2, 66, 26, C.lave, NEON },
		{ "FissureG2", 61, 1, 46, 30, 78, 2, C.lave, NEON },
		{ "FissureD1", 98, 1, 46, 2, 66, 26, C.lave, NEON },
		{ "FissureD2", 98, 1, 46, 30, 78, 2, C.lave, NEON },
		{ "Tete", 68, 24, 96, 18, 56, 26, C.obsi },
		{ "Museau", 70, 20, 114, 8, 68, 14, C.museau },
		{ "NaseauG", 72, 4, 122, 1, 72, 4, C.lave, NEON },
		{ "NaseauD", 84, 4, 122, 1, 72, 4, C.lave, NEON },
		{ "CorneG", 58, 10, 100, 6, 54, 6, C.os },
		{ "CorneGHaut", 54, 6, 100, 6, 44, 10, C.os },
		{ "CorneGBout", 54, 6, 100, 6, 40, 4, C.braise, NEON },
		{ "CorneD", 92, 10, 100, 6, 54, 6, C.os },
		{ "CorneDHaut", 100, 6, 100, 6, 44, 10, C.os },
		{ "CorneDBout", 100, 6, 100, 6, 40, 4, C.braise, NEON },
		{ "PatteAvG", 64, 10, 84, 10, 96, 20, C.obsi },
		{ "SabotAvG", 64, 10, 84, 11, 116, 4, C.sabot },
		{ "PatteAvD", 86, 10, 84, 10, 96, 20, C.obsi },
		{ "SabotAvD", 86, 10, 84, 11, 116, 4, C.sabot },
		{ "PatteArG", 64, 10, 40, 10, 96, 20, C.obsi },
		{ "SabotArG", 64, 10, 40, 11, 116, 4, C.sabot },
		{ "PatteArD", 86, 10, 40, 10, 96, 20, C.obsi },
		{ "SabotArD", 86, 10, 40, 11, 116, 4, C.sabot },
		{ "Queue", 78, 4, 32, 4, 66, 26, C.obsi },
		{ "QueueBout", 76, 8, 31, 6, 90, 8, C.braise, NEON },
	}
	yeux(l, 68, 88, 114, 62, 4, C.lave)
	ANIMAUX.TaureauDeLave = {
		rang = 6,
		rarete = "Rare",
		nom = "Taureau de lave",
		phrase = "Il souffle des étincelles",
		parties = l,
	}
end

-- 7. Rhinocéros d'obsidienne (Épique) : un rhinocéros cuirassé de plaques noires, une corne de cristal de feu
do
	local C = { obsi = "#2A2228", obsiC = "#3E3440", lave = "#FF7020", braise = "#FFB040", croute = "#4A2A26" }
	local l = {
		{ "Socle", 42, 76, 14, 122, 120, 8, C.obsi },
		{ "Croute", 44, 72, 16, 118, 118, 3, C.croute },
		{ "Fissure", 52, 30, 136, 1, 123, 2, C.lave, NEON },
		{ "Corps", 60, 40, 36, 62, 58, 40, C.obsi },
		{ "PlaqueG", 59, 1, 44, 46, 62, 30, C.obsiC },
		{ "PlaqueD", 100, 1, 44, 46, 62, 30, C.obsiC },
		{ "FissureG1", 58, 1, 52, 2, 64, 26, C.lave, NEON },
		{ "FissureG2", 58, 1, 70, 2, 66, 24, C.lave, NEON },
		{ "FissureD1", 101, 1, 52, 2, 64, 26, C.lave, NEON },
		{ "FissureD2", 101, 1, 70, 2, 66, 24, C.lave, NEON },
		{ "Tete", 66, 28, 94, 24, 64, 26, C.obsi },
		{ "Museau", 68, 24, 118, 8, 72, 16, C.obsiC },
		{ "Corne1", 76, 8, 118, 8, 52, 20, C.lave, NEON },
		{ "Corne1Bout", 78, 4, 120, 4, 44, 8, C.braise, NEON },
		{ "Corne2", 77, 6, 108, 6, 54, 10, C.lave, NEON },
		{ "OreilleG", 64, 6, 96, 4, 56, 10, C.obsi },
		{ "OreilleD", 90, 6, 96, 4, 56, 10, C.obsi },
		{ "PatteAvG", 62, 12, 84, 12, 98, 18, C.obsi },
		{ "PiedAvG", 61, 14, 84, 13, 116, 4, C.obsiC },
		{ "PatteAvD", 86, 12, 84, 12, 98, 18, C.obsi },
		{ "PiedAvD", 85, 14, 84, 13, 116, 4, C.obsiC },
		{ "PatteArG", 62, 12, 40, 12, 98, 18, C.obsi },
		{ "PiedArG", 61, 14, 40, 13, 116, 4, C.obsiC },
		{ "PatteArD", 86, 12, 40, 12, 98, 18, C.obsi },
		{ "PiedArD", 85, 14, 40, 13, 116, 4, C.obsiC },
		{ "Queue", 78, 4, 32, 4, 64, 20, C.obsi },
	}
	yeux(l, 66, 90, 118, 74, 4, C.braise)
	ANIMAUX.RhinocerosDObsidienne = {
		rang = 7,
		rarete = "Epique",
		nom = "Rhinocéros d'obsidienne",
		phrase = "Sa corne est un cristal de feu",
		parties = l,
	}
end

-- 8. Cerbère (Mythique) : un grand chien noir à trois têtes, colliers de lave et queue de flammes
do
	local C = { obsi = "#2A2228", obsiC = "#3E3440", lave = "#FF7020", braise = "#FFB040", nez = "#111014" }
	C.croute = "#4A2A26"
	local l = {
		{ "Socle", 42, 76, 14, 122, 120, 8, C.obsi },
		{ "Croute", 44, 72, 16, 118, 118, 3, C.croute },
		{ "Fissure", 52, 30, 136, 1, 123, 2, C.lave, NEON },
		{ "Corps", 60, 40, 38, 56, 64, 30, C.obsi },
		{ "FlammeDos", 72, 16, 50, 30, 62, 3, C.lave, NEON },
		{ "Poitrail", 64, 32, 92, 4, 66, 26, C.obsiC },
		{ "CouM", 72, 16, 86, 14, 48, 26, C.obsi },
		{ "TeteM", 70, 20, 94, 18, 40, 18, C.obsi },
		{ "MuseauM", 73, 14, 112, 10, 48, 9, C.obsiC },
		{ "NezM", 77, 6, 122, 1, 48, 3, C.nez },
		{ "OreilleMG", 70, 5, 96, 4, 32, 8, C.obsi },
		{ "OreilleMD", 85, 5, 96, 4, 32, 8, C.obsi },
		{ "CollierM", 71, 18, 88, 12, 66, 4, C.lave, NEON },
		{ "CouG", 54, 14, 84, 14, 56, 22, C.obsi },
		{ "TeteG", 48, 20, 90, 18, 48, 18, C.obsi },
		{ "MuseauG", 51, 14, 108, 10, 56, 9, C.obsiC },
		{ "NezG", 55, 6, 118, 1, 56, 3, C.nez },
		{ "CollierG", 53, 16, 86, 12, 70, 4, C.lave, NEON },
		{ "OeilGG", 50, 4, 104, 4, 52, 4, C.braise },
		{ "OeilGD", 62, 4, 104, 4, 52, 4, C.braise },
		{ "CouD", 92, 14, 84, 14, 56, 22, C.obsi },
		{ "TeteD", 92, 20, 90, 18, 48, 18, C.obsi },
		{ "MuseauD", 95, 14, 108, 10, 56, 9, C.obsiC },
		{ "NezD", 99, 6, 118, 1, 56, 3, C.nez },
		{ "CollierD", 91, 16, 86, 12, 70, 4, C.lave, NEON },
		{ "OeilDG", 94, 4, 104, 4, 52, 4, C.braise },
		{ "OeilDD", 106, 4, 104, 4, 52, 4, C.braise },
		{ "PatteAvG", 62, 10, 82, 10, 94, 22, C.obsi },
		{ "PiedAvG", 61, 12, 82, 12, 116, 4, C.obsiC },
		{ "PatteAvD", 88, 10, 82, 10, 94, 22, C.obsi },
		{ "PiedAvD", 87, 12, 82, 12, 116, 4, C.obsiC },
		{ "CuisseArG", 60, 12, 40, 16, 72, 26, C.obsi },
		{ "PatteArG", 62, 10, 42, 10, 94, 22, C.obsi },
		{ "PiedArG", 61, 12, 42, 12, 116, 4, C.obsiC },
		{ "CuisseArD", 88, 12, 40, 16, 72, 26, C.obsi },
		{ "PatteArD", 88, 10, 42, 10, 94, 22, C.obsi },
		{ "PiedArD", 87, 12, 42, 12, 116, 4, C.obsiC },
		{ "Queue", 78, 4, 28, 12, 66, 6, C.obsi },
		{ "QueueFlamme", 77, 6, 22, 8, 58, 12, C.lave, NEON },
	}
	yeux(l, 72, 84, 112, 44, 4, C.braise)
	ANIMAUX.Cerbere = {
		rang = 8,
		rarete = "Mythique",
		nom = "Cerbère",
		phrase = "Trois têtes, aucune peur",
		parties = l,
	}
end

-- 9. Béhémoth de lave (Secret) : une bête géante d'obsidienne, une rivière de lave et des cristaux de feu sur le dos
do
	local C = { obsi = "#2A2228", obsiC = "#3E3440", lave = "#FF7020", braise = "#FFB040", os = "#E8DCC8" }
	C.croute = "#4A2A26"
	local l = {
		{ "Socle", 34, 92, 14, 122, 120, 8, C.obsi },
		{ "Croute", 36, 88, 16, 118, 118, 3, C.croute },
		{ "Fissure", 50, 40, 136, 1, 123, 2, C.lave, NEON },
		{ "Corps", 46, 68, 32, 70, 54, 48, C.obsi },
		{ "LaveDos", 56, 48, 38, 58, 50, 6, C.lave, NEON },
		{ "Cristal1", 58, 8, 48, 8, 38, 14, C.braise, NEON },
		{ "Cristal2", 76, 8, 62, 8, 32, 20, C.braise, NEON },
		{ "Cristal3", 94, 8, 76, 8, 40, 12, C.braise, NEON },
		{ "FissureG1", 45, 1, 46, 2, 60, 36, C.lave, NEON },
		{ "FissureG2", 45, 1, 46, 40, 80, 2, C.lave, NEON },
		{ "FissureG3", 45, 1, 84, 2, 70, 26, C.lave, NEON },
		{ "FissureD1", 114, 1, 46, 2, 60, 36, C.lave, NEON },
		{ "FissureD2", 114, 1, 46, 40, 80, 2, C.lave, NEON },
		{ "FissureD3", 114, 1, 84, 2, 70, 26, C.lave, NEON },
		{ "Tete", 54, 52, 98, 26, 60, 36, C.obsi },
		{ "Museau", 52, 56, 120, 12, 74, 24, C.obsiC },
		{ "NaseauG", 60, 6, 132, 1, 78, 4, C.lave, NEON },
		{ "NaseauD", 94, 6, 132, 1, 78, 4, C.lave, NEON },
		{ "DentG", 62, 4, 130, 3, 96, 6, C.os },
		{ "DentD", 94, 4, 130, 3, 96, 6, C.os },
		{ "OreilleG", 54, 8, 100, 4, 54, 8, C.obsi },
		{ "OreilleD", 98, 8, 100, 4, 54, 8, C.obsi },
		{ "PatteAvG", 50, 16, 84, 16, 98, 20, C.obsi },
		{ "PiedAvG", 49, 18, 84, 17, 116, 4, C.obsiC },
		{ "PatteAvD", 94, 16, 84, 16, 98, 20, C.obsi },
		{ "PiedAvD", 93, 18, 84, 17, 116, 4, C.obsiC },
		{ "PatteArG", 50, 16, 36, 16, 98, 20, C.obsi },
		{ "PiedArG", 49, 18, 36, 17, 116, 4, C.obsiC },
		{ "PatteArD", 94, 16, 36, 16, 98, 20, C.obsi },
		{ "PiedArD", 93, 18, 36, 17, 116, 4, C.obsiC },
		{ "Queue", 78, 4, 28, 4, 64, 20, C.obsi },
	}
	yeux(l, 58, 92, 124, 66, 6, C.lave)
	ANIMAUX.BehemothDeLave = {
		rang = 0,
		rarete = "Secret",
		nom = "Béhémoth de lave",
		phrase = "La lave coule sur son dos",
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
