--!nocheck
-- Modèles des chaussures, paires 31 à 60 de la note Chaussures (2026-12-07, P2, noms validés par Loucas) : trois
-- paires par zone pour les biomes de fantaisie des zones 11 à 20, dans le style des paires 1 à 30
-- (`chaussures.luau`, `chaussures_6_15.luau`, `chaussures_16_30.luau`) : cubes simples à studs, bouts arrondis par
-- paliers, semelles en couches, détails en fines lamelles, lueurs en Neon.
--   Nuages : 31 Chaussons cumulus   32 Bottes arc-en-ciel   33 Bottes montgolfière
--   Bonbons : 34 Tennis guimauve   35 Bottes réglisse   36 Baskets sucre d'orge
--   Cristaux : 37 Sabots quartz   38 Baskets prisme   39 Bottes diamant
--   Orage : 40 Bottes de pluie   41 Baskets éclair   42 Bottes tonnerre
--   Forêt enchantée : 43 Sabots champignon   44 Chaussons mousse   45 Bottes lucioles
--   Royaume des géants : 46 Pantoufles royales   47 Solerets de chevalier   48 Bottes de sept lieues
--   Enfers de lave : 49 Sabots d'obsidienne   50 Baskets de braise   51 Bottes cornues
--   Lune : 52 Bottes lunaires   53 Bottes antigravité   54 Bottes-fusées
--   Planètes : 55 Bottes martiennes   56 Baskets à anneaux   57 Bottes astéroïde
--   Galaxie : 58 Baskets comète   59 Bottes nébuleuse   60 Chaussures supernova
--
-- Même convention que `chaussures.luau` : un Model par paire, UNE chaussure symétrique clonée sur chaque pied,
-- PrimaryPart « Poignee » au centre du dessous du pied, pointe vers −Z, rien au-dessus de 1,25.
--
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les modèles.
-- AJOUTER = false : les modèles vont dans ServerStorage.ChaussuresApercu (aperçu, hors du jeu).
-- AJOUTER = true : ils vont dans ReplicatedStorage.Assets.Chaussures (à faire une fois validés, avec la config).
-- VITRINE = true construit Workspace.VitrineChaussures loin de la map ; la supprimer après usage.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local AJOUTER = true -- validées par Loucas le 2026-12-07
local VITRINE = false
local ORIGINE_VITRINE = Vector3.new(0, 300, 3100)

local V = Vector3.new

local function rgb(hex)
	return Color3.fromRGB(tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16))
end

-- Part à studs sur toutes les faces (dessous en Inlet). pos : centre ; rot : degrés (x, y, z), facultative.
local function bloc(parent, nom, couleur, taille, pos, rot)
	local p = Instance.new("Part")
	p.Name = nom
	p.Color = couleur
	p.Size = taille
	p.Material = Enum.Material.Plastic
	local cf = CFrame.new(pos)
	if rot then
		cf *= CFrame.Angles(math.rad(rot.X), math.rad(rot.Y), math.rad(rot.Z))
	end
	p.CFrame = cf
	p.TopSurface = Enum.SurfaceType.Studs
	p.FrontSurface = Enum.SurfaceType.Studs
	p.BackSurface = Enum.SurfaceType.Studs
	p.LeftSurface = Enum.SurfaceType.Studs
	p.RightSurface = Enum.SurfaceType.Studs
	p.BottomSurface = Enum.SurfaceType.Inlet
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Massless = true
	p.Parent = parent
	return p
end

-- Bloc donné par ses bornes : x de x0 à x1, y de y0 à y1, z de z0 à z1
local function boite(m, nom, couleur, x0, x1, y0, y1, z0, z1, rot)
	return bloc(m, nom, couleur, V(x1 - x0, y1 - y0, z1 - z0), V((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), rot)
end

-- Même boîte à droite (x0 à x1, x0 ≥ 0) et en miroir à gauche
local function deux(m, nom, couleur, x0, x1, y0, y1, z0, z1)
	return boite(m, nom, couleur, x0, x1, y0, y1, z0, z1), boite(m, nom, couleur, -x1, -x0, y0, y1, z0, z1)
end

-- Barre sur les deux flancs (x = ±x), du point (z0, y0) au point (z1, y1), d'épaisseur e
local function trait(m, nom, couleur, x, z0, y0, z1, y1, e, saillie)
	local dz, dy = z1 - z0, y1 - y0
	local longueur = math.sqrt(dz * dz + dy * dy)
	local angle = math.deg(math.atan2(-dy, dz))
	local t = {}
	for _, s in { 1, -1 } do
		table.insert(
			t,
			bloc(
				m,
				nom,
				couleur,
				V(saillie or 0.04, e, longueur),
				V(s * x, (y0 + y1) / 2, (z0 + z1) / 2),
				V(angle, 0, 0)
			)
		)
	end
	return table.unpack(t)
end

-- Passe les Parts données en Neon (lave, flammes) : elles brillent
local function neon(...)
	for _, p in { ... } do
		p.Material = Enum.Material.Neon
	end
end

-- Formes de base, communes à plusieurs paires : bouts arrondis par paliers, comme les paires 1 à 15.
-- Semelle de y0 à y1, sur toute la longueur du pied (pointe vers −Z)
local function semelle(m, couleur, y0, y1)
	boite(m, "Semelle", couleur, -0.62, 0.62, y0, y1, -0.9, 0.64)
	boite(m, "Semelle bout", couleur, -0.48, 0.48, y0, y1, -1.02, -0.9)
	boite(m, "Semelle pointe", couleur, -0.28, 0.28, y0, y1, -1.08, -1.02)
end

-- Corps de la chaussure au-dessus de la semelle, le bout un peu plus bas
local function corps(m, couleur, y0, y1)
	boite(m, "Corps", couleur, -0.6, 0.6, y0, y1, -0.88, 0.62)
	boite(m, "Corps bout", couleur, -0.46, 0.46, y0, y1 - 0.04, -0.99, -0.88)
	boite(m, "Corps pointe", couleur, -0.26, 0.26, y0, y1 - 0.1, -1.05, -0.99)
end

-- Lacets en travers du dessus, de z0 à z1, à la hauteur y
local function lacets(m, couleur, y, z0, z1, n, demi)
	for i = 0, n - 1 do
		local z = z0 + (z1 - z0) * i / math.max(n - 1, 1)
		boite(m, "Lacet" .. i, couleur, -(demi or 0.26), demi or 0.26, y, y + 0.04, z - 0.025, z + 0.025)
	end
end

-- Ouverture sombre en haut de la tige (de demi-largeur x, de z0 à z1, posée sur y) : sans elle, le dessus d'une
-- botte se lit comme un couvercle fermé. En jeu, la jambe passe dedans.
local function ouverture(m, y, x, z0, z1)
	boite(m, "Ouverture", rgb("#2a2420"), -x, x, y, y + 0.012, z0, z1)
end

-- Prisme pâle à cœur lumineux en Neon (cristaux, minerai)
local function cristal(m, nom, couleur, coeur, x, y, z, h, rz)
	bloc(m, nom, couleur, V(0.12, h, 0.12), V(x, y, z), V(0, 45, rz))
	neon(bloc(m, nom .. " coeur", coeur, V(0.06, h * 0.7, 0.13), V(x, y, z), V(0, 45, rz)))
end

-- Anneau plat horizontal (quatre barres) autour du pied, à la hauteur y : demi-largeur x, de z0 à z1, épaisseur e
local function anneau(m, nom, couleur, y, x, z0, z1, e)
	local a = boite(m, nom .. " avant", couleur, -x, x, y, y + 0.03, z0, z0 + e)
	local b = boite(m, nom .. " arriere", couleur, -x, x, y, y + 0.03, z1 - e, z1)
	local c, d = deux(m, nom .. " flanc", couleur, x - e, x, y, y + 0.03, z0 + e, z1 - e)
	return a, b, c, d
end

-- Tige de botte au-dessus du corps, de y0 à y1
local function tige(m, couleur, y0, y1)
	return boite(m, "Tige", couleur, -0.58, 0.58, y0, y1, -0.42, 0.62)
end

-- Tige basse et col d'une basket, avec languette et lacets
local function basket(m, couleurTige, couleurCol, couleurLanguette, couleurLacets)
	boite(m, "Tige", couleurTige, -0.56, 0.56, 0.48, 0.66, -0.3, 0.62)
	boite(m, "Col", couleurCol, -0.58, 0.58, 0.62, 0.72, -0.32, 0.64)
	ouverture(m, 0.72, 0.44, -0.2, 0.52)
	boite(m, "Languette", couleurLanguette, -0.22, 0.22, 0.48, 0.76, -0.5, -0.28)
	lacets(m, couleurLacets, 0.48, -0.82, -0.36, 4)
end

-- Sabot fermé devant, ouvert derrière, posé sur une semelle de y0 à y1, haut jusqu'à h
local function sabot(m, couleur, y1, h)
	boite(m, "Sabot", couleur, -0.6, 0.6, y1, h, -0.88, 0.0)
	boite(m, "Sabot bout", couleur, -0.46, 0.46, y1, h - 0.06, -0.99, -0.88)
	boite(m, "Sabot pointe", couleur, -0.26, 0.26, y1, h - 0.14, -1.05, -0.99)
	boite(m, "Talon", couleur, -0.6, 0.6, y1, y1 + 0.14, 0.0, 0.62)
	ouverture(m, h, 0.44, -0.3, 0.0)
end

local PAIRES = {
	-- Zone 11, nuages ----------------------------------------------------------------------------------------
	{
		id = "ChaussonsCumulus",
		numero = 31,
		nom = "Chaussons cumulus",
		-- Chaussons cumulus : chaussons blancs tout ronds, faits de bouffées de nuage, semelle bleu ciel,
		-- deux gouttes de pluie sur les flancs
		construire = function(m)
			local BLANC, NUAGE, CIEL, BLEU = rgb("#ffffff"), rgb("#e8f2ff"), rgb("#9fd4ff"), rgb("#4aa8ff")
			semelle(m, CIEL, -0.06, 0.08)
			corps(m, BLANC, 0.08, 0.44)
			boite(m, "Col", BLANC, -0.6, 0.6, 0.44, 0.6, -0.2, 0.62)
			boite(m, "Bouffee col", NUAGE, -0.64, 0.64, 0.58, 0.7, 0.1, 0.66)
			ouverture(m, 0.7, 0.42, -0.08, 0.5)
			boite(m, "Bouffee", BLANC, -0.62, -0.1, 0.3, 0.5, -0.9, -0.5)
			boite(m, "Bouffee", NUAGE, 0.05, 0.62, 0.34, 0.54, -0.7, -0.3)
			boite(m, "Bouffee dessus", BLANC, -0.3, 0.3, 0.44, 0.58, -0.86, -0.56)
			deux(m, "Bouffee flanc", NUAGE, 0.6, 0.64, 0.18, 0.38, -0.2, 0.3)
			deux(m, "Goutte", BLEU, 0.6, 0.63, 0.1, 0.18, 0.42, 0.5)
			deux(m, "Goutte pointe", BLEU, 0.6, 0.63, 0.18, 0.22, 0.44, 0.48)
		end,
	},
	{
		id = "BottesArcEnCiel",
		numero = 32,
		nom = "Bottes arc-en-ciel",
		-- Bottes arc-en-ciel : bottes blanches, tige rayée des six couleurs de l'arc-en-ciel, bord en nuage bosselé,
		-- petit arc-en-ciel sur le bout
		construire = function(m)
			local BLANC, CIEL = rgb("#ffffff"), rgb("#9fd4ff")
			local ARC =
				{ rgb("#e0302a"), rgb("#ff9a2a"), rgb("#ffd23a"), rgb("#45c23a"), rgb("#2a7ae0"), rgb("#7a3aff") }
			semelle(m, CIEL, -0.08, 0.12)
			corps(m, BLANC, 0.12, 0.5)
			tige(m, BLANC, 0.5, 1.0)
			for i, c in ARC do
				local y = 0.5 + (i - 1) * 0.08
				boite(m, "Bande" .. i, c, -0.59, 0.59, y, y + 0.08, -0.43, 0.63)
			end
			for i = 1, 3 do
				local z = -0.92 + (i - 1) * 0.07
				boite(m, "Arc bout" .. i, ARC[i], -0.4 + i * 0.06, 0.4 - i * 0.06, 0.45, 0.47 + i * 0.01, z, z + 0.07)
			end
			boite(m, "Nuage", BLANC, -0.62, 0.62, 0.98, 1.1, -0.46, 0.66)
			ouverture(m, 1.1, 0.48, -0.32, 0.52)
			boite(m, "Bosse", BLANC, -0.4, 0.1, 1.1, 1.18, -0.46, -0.32)
			boite(m, "Bosse", BLANC, 0.0, 0.46, 1.1, 1.16, 0.54, 0.66)
			deux(m, "Bosse flanc", BLANC, 0.5, 0.62, 1.1, 1.17, -0.1, 0.3)
		end,
	},
	{
		id = "BottesMontgolfiere",
		numero = 33,
		nom = "Bottes montgolfière",
		-- Bottes montgolfière : le pied est une nacelle d'osier tressé, la tige un ballon rayé rouge et jaune
		-- tenu par des cordes, une petite flamme du brûleur qui luit devant
		construire = function(m)
			local OSIER, OSIER_FONCE, CORDE = rgb("#d8a868"), rgb("#9a6630"), rgb("#f0e0c0")
			local ROUGE, JAUNE, ORANGE = rgb("#e0302a"), rgb("#ffd23a"), rgb("#ff9a2a")
			semelle(m, OSIER_FONCE, -0.08, 0.12)
			corps(m, OSIER, 0.12, 0.48)
			for i, z in { -0.8, -0.5, -0.2, 0.1, 0.4 } do
				deux(m, "Tressage" .. i, OSIER_FONCE, 0.6, 0.62, 0.18, 0.42, z, z + 0.08)
			end
			boite(m, "Bord nacelle", OSIER_FONCE, -0.62, 0.62, 0.44, 0.52, -0.9, 0.64)
			deux(m, "Corde avant", CORDE, 0.48, 0.52, 0.52, 0.7, -0.32, -0.28)
			deux(m, "Corde arriere", CORDE, 0.48, 0.52, 0.52, 0.7, 0.52, 0.56)
			boite(m, "Ballon", ROUGE, -0.62, 0.62, 0.68, 1.12, -0.46, 0.66)
			for i, z in { -0.3, 0.06, 0.42 } do
				boite(m, "Fuseau" .. i, JAUNE, -0.63, 0.63, 0.68, 1.12, z, z + 0.12)
			end
			boite(m, "Fuseau avant", JAUNE, -0.12, 0.12, 0.68, 1.12, -0.47, -0.45)
			boite(m, "Sommet", ROUGE, -0.5, 0.5, 1.12, 1.2, -0.34, 0.54)
			ouverture(m, 1.2, 0.4, -0.24, 0.44)
			boite(m, "Bruleur", OSIER_FONCE, -0.08, 0.08, 0.52, 0.56, -0.52, -0.42)
			neon(boite(m, "Flamme", ORANGE, -0.06, 0.06, 0.56, 0.66, -0.5, -0.44))
		end,
	},
	-- Zone 12, bonbons ---------------------------------------------------------------------------------------
	{
		id = "TennisGuimauve",
		numero = 34,
		nom = "Tennis guimauve",
		-- Tennis guimauve : tennis rose bonbon sur une épaisse semelle de guimauve blanche à liseré rose,
		-- cubes de guimauve sur les flancs, vermicelles de couleur sur le bout
		construire = function(m)
			local ROSE, ROSE_CLAIR, BLANC = rgb("#ff9cc0"), rgb("#ffd8e4"), rgb("#fff4f8")
			semelle(m, BLANC, -0.08, 0.16)
			boite(m, "Liseré", ROSE, -0.63, 0.63, 0.02, 0.06, -0.91, 0.65)
			corps(m, ROSE, 0.16, 0.48)
			boite(m, "Bout", BLANC, -0.47, 0.47, 0.16, 0.4, -1.0, -0.87)
			boite(m, "Bout pointe", BLANC, -0.27, 0.27, 0.16, 0.34, -1.06, -0.99)
			basket(m, ROSE, BLANC, BLANC, BLANC)
			deux(m, "Guimauve", BLANC, 0.6, 0.66, 0.22, 0.38, -0.3, -0.14)
			deux(m, "Guimauve", ROSE_CLAIR, 0.6, 0.66, 0.24, 0.4, 0.1, 0.26)
			for i, c in { rgb("#45c27a"), rgb("#ffd23a"), rgb("#2a9ae0"), rgb("#ff5a3a") } do
				local x = -0.3 + (i - 1) * 0.18
				boite(m, "Vermicelle" .. i, c, x, x + 0.1, 0.4, 0.42, -0.96 + (i % 2) * 0.03, -0.92 + (i % 2) * 0.03)
			end
		end,
	},
	{
		id = "BottesReglisse",
		numero = 35,
		nom = "Bottes réglisse",
		-- Bottes réglisse : bottes noires brillantes striées comme un rouleau de réglisse, bandes rose, blanche et
		-- jaune de bonbon assorti autour de la tige, spirale rose sur les flancs
		construire = function(m)
			local NOIR, NOIR_BRILLANT = rgb("#1e1a1e"), rgb("#3a2e3a")
			local ROSE, BLANC, JAUNE = rgb("#ff7ab0"), rgb("#ffffff"), rgb("#ffd23a")
			semelle(m, NOIR, -0.08, 0.12)
			corps(m, NOIR, 0.12, 0.5)
			tige(m, NOIR, 0.5, 1.0)
			for i, z in { -0.8, -0.6, -0.4 } do
				boite(m, "Strie" .. i, NOIR_BRILLANT, -0.61, 0.61, 0.12, 0.5, z, z + 0.04)
			end
			boite(m, "Bande rose", ROSE, -0.59, 0.59, 0.62, 0.7, -0.43, 0.63)
			boite(m, "Bande blanche", BLANC, -0.59, 0.59, 0.7, 0.76, -0.43, 0.63)
			boite(m, "Bande jaune", JAUNE, -0.59, 0.59, 0.76, 0.84, -0.43, 0.63)
			boite(m, "Rouleau", NOIR_BRILLANT, -0.62, 0.62, 1.0, 1.12, -0.46, 0.66)
			ouverture(m, 1.12, 0.48, -0.32, 0.52)
			deux(m, "Spirale", ROSE, 0.6, 0.62, 0.2, 0.44, -0.5, -0.26)
			deux(m, "Spirale creux", NOIR, 0.62, 0.63, 0.25, 0.39, -0.45, -0.31)
			deux(m, "Spirale coeur", ROSE, 0.63, 0.64, 0.29, 0.35, -0.41, -0.35)
		end,
	},
	{
		id = "BasketsSucreDOrge",
		numero = 36,
		nom = "Baskets sucre d'orge",
		-- Baskets sucre d'orge : baskets blanches à rayures rouges obliques, lacets menthe, crosse de sucre d'orge
		-- rayée qui se dresse au talon
		construire = function(m)
			local BLANC, ROUGE, MENTHE = rgb("#ffffff"), rgb("#e0302a"), rgb("#45c27a")
			semelle(m, ROUGE, -0.08, 0.12)
			corps(m, BLANC, 0.12, 0.48)
			basket(m, BLANC, ROUGE, BLANC, MENTHE)
			for i, z in { -0.8, -0.5, -0.2, 0.1, 0.38 } do
				trait(m, "Rayure" .. i, ROUGE, 0.6, z, 0.14, z + 0.2, 0.46, 0.07, 0.04)
			end
			boite(m, "Crosse", BLANC, -0.06, 0.06, 0.66, 1.0, 0.6, 0.72)
			boite(m, "Crosse haut", BLANC, -0.06, 0.06, 0.96, 1.08, 0.3, 0.72)
			boite(m, "Crosse bout", BLANC, -0.06, 0.06, 0.86, 1.0, 0.3, 0.42)
			boite(m, "Crosse rayure", ROUGE, -0.07, 0.07, 0.74, 0.8, 0.59, 0.73)
			boite(m, "Crosse rayure", ROUGE, -0.07, 0.07, 0.88, 0.94, 0.59, 0.73)
			boite(m, "Crosse rayure haut", ROUGE, -0.07, 0.07, 0.95, 1.09, 0.5, 0.56)
		end,
	},
	-- Zone 13, cristaux --------------------------------------------------------------------------------------
	{
		id = "SabotsQuartz",
		numero = 37,
		nom = "Sabots quartz",
		-- Sabots quartz : sabots taillés dans le quartz rose, facettes claires et sombres, trois pointes de cristal
		-- à cœur rose lumineux sur le dessus
		construire = function(m)
			local QUARTZ, CLAIR, FONCE = rgb("#f4b8d0"), rgb("#ffe0ee"), rgb("#d890b0")
			local POINTE, COEUR = rgb("#fff4fa"), rgb("#ff7ab8")
			semelle(m, FONCE, -0.08, 0.2)
			sabot(m, QUARTZ, 0.2, 0.62)
			deux(m, "Facette", CLAIR, 0.6, 0.61, 0.3, 0.5, -0.7, -0.4)
			deux(m, "Facette", FONCE, 0.6, 0.61, 0.24, 0.42, -0.3, -0.05)
			boite(m, "Facette dessus", CLAIR, -0.3, 0.1, 0.62, 0.63, -0.8, -0.5)
			cristal(m, "Cristal", POINTE, COEUR, 0.2, 0.72, -0.68, 0.3, -15)
			cristal(m, "Cristal", POINTE, COEUR, -0.16, 0.7, -0.58, 0.26, 18)
			cristal(m, "Cristal", POINTE, COEUR, 0.0, 0.66, -0.86, 0.2, 0)
		end,
	},
	{
		id = "BasketsPrisme",
		numero = 38,
		nom = "Baskets prisme",
		-- Baskets prisme : baskets de verre bleuté, prisme en escalier sur chaque flanc, un faisceau blanc y entre
		-- et en ressort en six rayons de l'arc-en-ciel qui luisent
		construire = function(m)
			local VERRE, VERRE_FONCE, BLANC = rgb("#d8f0ff"), rgb("#a8d8f8"), rgb("#ffffff")
			local ARC =
				{ rgb("#ff3a3a"), rgb("#ff9a2a"), rgb("#ffe23a"), rgb("#45e25a"), rgb("#3a9aff"), rgb("#a05aff") }
			semelle(m, BLANC, -0.08, 0.12)
			corps(m, VERRE, 0.12, 0.48)
			basket(m, VERRE, BLANC, VERRE_FONCE, BLANC)
			deux(m, "Prisme", VERRE_FONCE, 0.6, 0.62, 0.16, 0.22, -0.5, -0.2)
			deux(m, "Prisme", VERRE_FONCE, 0.6, 0.62, 0.22, 0.3, -0.45, -0.25)
			deux(m, "Prisme", VERRE_FONCE, 0.6, 0.62, 0.3, 0.38, -0.4, -0.3)
			neon(deux(m, "Faisceau", BLANC, 0.6, 0.62, 0.26, 0.3, -0.86, -0.5))
			for i, c in ARC do
				local y = 0.14 + i * 0.04
				neon(deux(m, "Rayon" .. i, c, 0.6, 0.62, y, y + 0.03, -0.2, 0.56))
			end
		end,
	},
	{
		id = "BottesDiamant",
		numero = 39,
		nom = "Bottes diamant",
		-- Bottes diamant : bottes blanc glacé à facettes bleu pâle, bord d'argent, gros diamant à cœur lumineux sur
		-- le devant de la tige, petit diamant sur le bout, éclats qui brillent
		construire = function(m)
			local DIAMANT, PALE, BLANC = rgb("#e8f8ff"), rgb("#b8e8ff"), rgb("#ffffff")
			local ARGENT, CYAN = rgb("#d9dde2"), rgb("#3ae8ff")
			semelle(m, ARGENT, -0.08, 0.12)
			corps(m, DIAMANT, 0.12, 0.5)
			tige(m, DIAMANT, 0.5, 1.02)
			deux(m, "Facette", PALE, 0.58, 0.59, 0.6, 0.8, -0.3, 0.0)
			deux(m, "Facette", BLANC, 0.58, 0.59, 0.8, 0.98, 0.1, 0.4)
			deux(m, "Facette", PALE, 0.6, 0.61, 0.2, 0.4, -0.6, -0.3)
			boite(m, "Bord", ARGENT, -0.6, 0.6, 1.0, 1.1, -0.44, 0.64)
			ouverture(m, 1.1, 0.48, -0.32, 0.52)
			bloc(m, "Diamant", BLANC, V(0.3, 0.3, 0.06), V(0, 0.8, -0.45), V(0, 0, 45))
			neon(bloc(m, "Diamant coeur", CYAN, V(0.16, 0.16, 0.07), V(0, 0.8, -0.45), V(0, 0, 45)))
			bloc(m, "Diamant bout", BLANC, V(0.18, 0.18, 0.18), V(0, 0.52, -0.74), V(0, 45, 0))
			neon(boite(m, "Eclat", BLANC, 0.3, 0.34, 1.1, 1.14, 0.2, 0.24))
			neon(boite(m, "Eclat", BLANC, -0.4, -0.36, 1.1, 1.13, -0.2, -0.16))
			neon(deux(m, "Eclat flanc", BLANC, 0.6, 0.62, 0.42, 0.46, -0.76, -0.72))
		end,
	},
	-- Zone 14, orage -----------------------------------------------------------------------------------------
	{
		id = "BottesDePluie",
		numero = 40,
		nom = "Bottes de pluie",
		-- Bottes de pluie : bottes jaunes à semelle grise, bord et anse plus foncés, petit nuage gris et trois
		-- gouttes bleues sur chaque flanc
		construire = function(m)
			local JAUNE, JAUNE_FONCE, GRIS = rgb("#ffd23a"), rgb("#e0a81a"), rgb("#55575e")
			local NUAGE, BLEU = rgb("#e8eef4"), rgb("#2a7ae0")
			semelle(m, GRIS, -0.08, 0.12)
			corps(m, JAUNE, 0.12, 0.5)
			boite(m, "Bout", JAUNE_FONCE, -0.47, 0.47, 0.12, 0.24, -1.0, -0.86)
			tige(m, JAUNE, 0.5, 1.02)
			boite(m, "Bord", JAUNE_FONCE, -0.6, 0.6, 1.0, 1.1, -0.44, 0.64)
			ouverture(m, 1.1, 0.48, -0.32, 0.52)
			boite(m, "Anse", JAUNE_FONCE, -0.06, 0.06, 1.0, 1.2, 0.64, 0.7)
			deux(m, "Nuage", NUAGE, 0.58, 0.6, 0.72, 0.86, -0.2, 0.2)
			deux(m, "Nuage bosse", NUAGE, 0.58, 0.6, 0.86, 0.92, -0.1, 0.1)
			deux(m, "Goutte", BLEU, 0.58, 0.6, 0.6, 0.68, -0.14, -0.08)
			deux(m, "Goutte", BLEU, 0.58, 0.6, 0.54, 0.62, 0.02, 0.08)
			deux(m, "Goutte", BLEU, 0.58, 0.6, 0.62, 0.7, 0.14, 0.2)
		end,
	},
	{
		id = "BasketsEclair",
		numero = 41,
		nom = "Baskets éclair",
		-- Baskets éclair : baskets bleu marine sur semelle bleu électrique, col et lacets jaunes, éclair jaune en
		-- zigzag qui luit sur chaque flanc et au talon
		construire = function(m)
			local MARINE, MARINE_CLAIR, ELEC, JAUNE = rgb("#1e2850"), rgb("#3a4a80"), rgb("#3a9aff"), rgb("#ffe23a")
			semelle(m, ELEC, -0.08, 0.12)
			corps(m, MARINE, 0.12, 0.48)
			basket(m, MARINE, JAUNE, MARINE_CLAIR, JAUNE)
			neon(trait(m, "Eclair", JAUNE, 0.6, -0.72, 0.44, -0.36, 0.26, 0.08, 0.03))
			neon(trait(m, "Eclair", JAUNE, 0.6, -0.36, 0.26, -0.18, 0.34, 0.07, 0.03))
			neon(trait(m, "Eclair", JAUNE, 0.6, -0.18, 0.34, 0.24, 0.14, 0.08, 0.03))
			neon(boite(m, "Eclair talon", JAUNE, -0.04, 0.04, 0.3, 0.6, 0.62, 0.66))
		end,
	},
	{
		id = "BottesTonnerre",
		numero = 42,
		nom = "Bottes tonnerre",
		-- Bottes tonnerre : bottes gris ardoise coiffées d'un nuage d'orage bosselé, éclairs jaunes qui luisent
		-- et descendent le long de la tige
		construire = function(m)
			local ARDOISE, ORAGE, NUIT, JAUNE = rgb("#4a5468"), rgb("#2e3440"), rgb("#202028"), rgb("#ffe23a")
			semelle(m, NUIT, -0.08, 0.12)
			corps(m, ARDOISE, 0.12, 0.5)
			tige(m, ARDOISE, 0.5, 0.96)
			boite(m, "Nuage", ORAGE, -0.64, 0.64, 0.94, 1.12, -0.48, 0.68)
			ouverture(m, 1.12, 0.46, -0.3, 0.48)
			boite(m, "Bosse", ORAGE, -0.42, 0.1, 1.12, 1.2, -0.48, -0.32)
			boite(m, "Bosse", ORAGE, 0.0, 0.46, 1.12, 1.18, 0.5, 0.68)
			deux(m, "Bosse flanc", ORAGE, 0.52, 0.64, 1.12, 1.2, -0.1, 0.3)
			neon(trait(m, "Eclair", JAUNE, 0.59, -0.1, 0.94, 0.1, 0.72, 0.07, 0.04))
			neon(trait(m, "Eclair", JAUNE, 0.59, 0.1, 0.72, -0.05, 0.66, 0.06, 0.04))
			neon(trait(m, "Eclair", JAUNE, 0.6, -0.05, 0.66, 0.2, 0.36, 0.07, 0.04))
			neon(boite(m, "Eclair devant", JAUNE, -0.04, 0.04, 0.6, 0.94, -0.44, -0.42))
		end,
	},
	-- Zone 15, forêt enchantée -------------------------------------------------------------------------------
	{
		id = "SabotsChampignon",
		numero = 43,
		nom = "Sabots champignon",
		-- Sabots champignon : sabots crème comme un pied de champignon, coiffés au bout d'un chapeau rouge à pois
		-- blancs, lamelles dessous, touffe de mousse au talon
		construire = function(m)
			local CREME, LAMELLE, BRUN = rgb("#f4ead0"), rgb("#e0d0b0"), rgb("#7a4a24")
			local ROUGE, BLANC, MOUSSE = rgb("#e0302a"), rgb("#ffffff"), rgb("#5aa83a")
			semelle(m, BRUN, -0.08, 0.14)
			boite(m, "Sabot", CREME, -0.58, 0.58, 0.14, 0.42, -0.7, 0.0)
			boite(m, "Pied", CREME, -0.46, 0.46, 0.14, 0.42, -0.98, -0.7)
			boite(m, "Talon", CREME, -0.58, 0.58, 0.14, 0.3, 0.0, 0.62)
			ouverture(m, 0.42, 0.42, -0.3, 0.0)
			boite(m, "Lamelles", LAMELLE, -0.63, 0.63, 0.4, 0.43, -0.99, -0.41)
			boite(m, "Chapeau", ROUGE, -0.64, 0.64, 0.42, 0.62, -1.0, -0.4)
			boite(m, "Chapeau dessus", ROUGE, -0.48, 0.48, 0.62, 0.72, -0.9, -0.5)
			boite(m, "Pois", BLANC, -0.3, -0.14, 0.72, 0.74, -0.8, -0.66)
			boite(m, "Pois", BLANC, 0.1, 0.26, 0.72, 0.74, -0.7, -0.56)
			deux(m, "Pois flanc", BLANC, 0.64, 0.66, 0.48, 0.58, -0.8, -0.66)
			boite(m, "Pois devant", BLANC, -0.1, 0.1, 0.48, 0.56, -1.01, -0.99)
			boite(m, "Mousse", MOUSSE, -0.4, 0.4, 0.3, 0.36, 0.3, 0.6)
		end,
	},
	{
		id = "ChaussonsMousse",
		numero = 44,
		nom = "Chaussons mousse",
		-- Chaussons mousse : chaussons de mousse verte sur une semelle de bois, touffes plus claires, deux petites
		-- fleurs, un champignon rose au talon et une luciole qui luit
		construire = function(m)
			local MOUSSE, CLAIRE, FONCEE, BOIS = rgb("#5aa83a"), rgb("#8ad05a"), rgb("#3e8a2a"), rgb("#9a6630")
			local ROSE, BLANC, JAUNE, CREME, LUCIOLE =
				rgb("#ff7ab8"), rgb("#ffffff"), rgb("#ffd23a"), rgb("#f4ead0"), rgb("#e8ff5a")
			semelle(m, BOIS, -0.06, 0.06)
			corps(m, MOUSSE, 0.06, 0.42)
			boite(m, "Col", FONCEE, -0.6, 0.6, 0.42, 0.56, -0.24, 0.62)
			ouverture(m, 0.56, 0.44, -0.12, 0.5)
			boite(m, "Touffe", CLAIRE, -0.5, -0.1, 0.42, 0.5, -0.86, -0.56)
			boite(m, "Touffe", CLAIRE, 0.1, 0.44, 0.42, 0.48, -0.6, -0.3)
			deux(m, "Touffe flanc", FONCEE, 0.6, 0.63, 0.14, 0.32, -0.5, -0.1)
			boite(m, "Fleur", ROSE, -0.36, -0.24, 0.5, 0.54, -0.76, -0.64)
			boite(m, "Coeur fleur", JAUNE, -0.32, -0.28, 0.54, 0.56, -0.72, -0.68)
			boite(m, "Fleur", BLANC, 0.2, 0.32, 0.48, 0.52, -0.5, -0.38)
			boite(m, "Coeur fleur", JAUNE, 0.24, 0.28, 0.52, 0.54, -0.46, -0.42)
			boite(m, "Pied champignon", CREME, 0.3, 0.36, 0.56, 0.66, 0.4, 0.46)
			boite(m, "Chapeau champignon", ROSE, 0.24, 0.42, 0.66, 0.72, 0.34, 0.52)
			neon(boite(m, "Luciole", LUCIOLE, -0.5, -0.44, 0.62, 0.68, 0.2, 0.26))
		end,
	},
	{
		id = "BottesLucioles",
		numero = 45,
		nom = "Bottes lucioles",
		-- Bottes lucioles : bottes vert nuit à bord de feuilles, une liane sur chaque flanc et des lucioles
		-- jaune-vert qui luisent tout autour
		construire = function(m)
			local NUIT, FEUILLE, BOIS, LUMIERE = rgb("#1e3a3a"), rgb("#3e8a2a"), rgb("#4a3018"), rgb("#e8ff5a")
			semelle(m, BOIS, -0.08, 0.12)
			corps(m, NUIT, 0.12, 0.5)
			tige(m, NUIT, 0.5, 1.02)
			boite(m, "Bord", FEUILLE, -0.6, 0.6, 1.0, 1.1, -0.44, 0.64)
			ouverture(m, 1.1, 0.48, -0.32, 0.52)
			deux(m, "Feuille", FEUILLE, 0.5, 0.62, 1.1, 1.18, -0.3, -0.1)
			boite(m, "Feuille avant", FEUILLE, -0.12, 0.12, 1.1, 1.2, -0.46, -0.34)
			boite(m, "Feuille arriere", FEUILLE, -0.12, 0.12, 1.1, 1.18, 0.54, 0.66)
			trait(m, "Liane", FEUILLE, 0.59, -0.4, 0.96, 0.5, 0.56, 0.04, 0.03)
			for i, p in
				{ { 0.6, 0.3, -0.6 }, { 0.58, 0.7, -0.1 }, { 0.58, 0.9, 0.3 }, { 0.6, 0.36, 0.2 }, { 0.58, 0.6, 0.4 } }
			do
				neon(deux(m, "Luciole" .. i, LUMIERE, p[1], p[1] + 0.03, p[2], p[2] + 0.06, p[3], p[3] + 0.06))
			end
			neon(boite(m, "Luciole bout", LUMIERE, 0.1, 0.16, 0.46, 0.5, -0.96, -0.9))
		end,
	},
	-- Zone 16, royaume des géants ----------------------------------------------------------------------------
	{
		id = "PantouflesRoyales",
		numero = 46,
		nom = "Pantoufles royales",
		-- Pantoufles royales : pantoufles de velours pourpre, galon d'or, col d'hermine blanche mouchetée de noir,
		-- petite couronne d'or à joyau rouge sur le bout
		construire = function(m)
			local POURPRE, OR, OR_FONCE = rgb("#a01e3a"), rgb("#ffcf3a"), rgb("#c8961e")
			local BLANC, NOIR, RUBIS = rgb("#ffffff"), rgb("#1e1e22"), rgb("#ff3a5a")
			semelle(m, OR_FONCE, -0.06, 0.06)
			corps(m, POURPRE, 0.06, 0.42)
			boite(m, "Galon", OR, -0.61, 0.61, 0.06, 0.12, -0.89, 0.63)
			boite(m, "Hermine", BLANC, -0.62, 0.62, 0.42, 0.56, -0.26, 0.64)
			ouverture(m, 0.56, 0.46, -0.14, 0.52)
			boite(m, "Moucheture", NOIR, -0.3, -0.24, 0.56, 0.58, 0.0, 0.06)
			boite(m, "Moucheture", NOIR, 0.2, 0.26, 0.56, 0.58, 0.3, 0.36)
			deux(m, "Moucheture flanc", NOIR, 0.62, 0.63, 0.46, 0.52, 0.1, 0.16)
			boite(m, "Couronne", OR, -0.16, 0.16, 0.42, 0.52, -0.82, -0.62)
			for i, x in { -0.16, -0.03, 0.1 } do
				boite(m, "Fleuron" .. i, OR, x, x + 0.06, 0.52, 0.6, -0.82, -0.76)
			end
			boite(m, "Joyau", RUBIS, -0.04, 0.04, 0.45, 0.5, -0.83, -0.81)
		end,
	},
	{
		id = "SoleretsChevalier",
		numero = 47,
		nom = "Solerets de chevalier",
		-- Solerets de chevalier : chaussures d'armure en lames d'acier, pointe allongée, grève à arête, bord et
		-- rivets d'or, plumet rouge et petit éperon au talon
		construire = function(m)
			local ACIER, CLAIR, FONCE = rgb("#c8ced6"), rgb("#e4e8ee"), rgb("#6e757e")
			local OR, ROUGE = rgb("#ffcf3a"), rgb("#e0302a")
			semelle(m, FONCE, -0.08, 0.1)
			corps(m, ACIER, 0.1, 0.48)
			for i, z in { -0.76, -0.58, -0.4, -0.22 } do
				boite(m, "Lame" .. i, FONCE, -0.61, 0.61, 0.12, 0.49, z, z + 0.03)
			end
			boite(m, "Pointe", ACIER, -0.14, 0.14, 0.1, 0.26, -1.2, -1.04)
			boite(m, "Greve", ACIER, -0.58, 0.58, 0.48, 1.0, -0.42, 0.62)
			boite(m, "Greve arete", CLAIR, -0.06, 0.06, 0.48, 1.0, -0.44, -0.42)
			boite(m, "Bord", OR, -0.6, 0.6, 1.0, 1.08, -0.44, 0.64)
			ouverture(m, 1.08, 0.48, -0.32, 0.52)
			for i, p in { { 0.3, -0.5 }, { 0.7, 0.1 }, { 0.86, 0.4 } } do
				local x = if p[1] < 0.5 then 0.6 else 0.58
				deux(m, "Rivet" .. i, OR, x, x + 0.03, p[1], p[1] + 0.05, p[2], p[2] + 0.05)
			end
			boite(m, "Plumet", ROUGE, -0.05, 0.05, 1.08, 1.24, 0.5, 0.66)
			boite(m, "Eperon", OR, -0.03, 0.03, 0.2, 0.26, 0.62, 0.8)
		end,
	},
	{
		id = "BottesSeptLieues",
		numero = 48,
		nom = "Bottes de sept lieues",
		-- Bottes de sept lieues : grandes bottes de cuir à large revers, sangle à boucle d'or, un 7 doré sur le
		-- revers et trois traits de vitesse dorés qui luisent au talon
		construire = function(m)
			local CUIR, CLAIR, FONCE = rgb("#8a5428"), rgb("#b8804a"), rgb("#4a2a14")
			local OR, LUEUR = rgb("#ffcf3a"), rgb("#ffe08a")
			semelle(m, FONCE, -0.08, 0.14)
			corps(m, CUIR, 0.14, 0.52)
			tige(m, CUIR, 0.52, 0.98)
			boite(m, "Revers", CLAIR, -0.64, 0.64, 0.94, 1.18, -0.48, 0.68)
			ouverture(m, 1.18, 0.5, -0.34, 0.54)
			boite(m, "Sangle", FONCE, -0.59, 0.59, 0.6, 0.7, -0.43, 0.63)
			deux(m, "Boucle", OR, 0.59, 0.65, 0.56, 0.74, -0.1, 0.08)
			deux(m, "Boucle trou", FONCE, 0.65, 0.66, 0.6, 0.7, -0.06, 0.04)
			deux(m, "Sept haut", OR, 0.64, 0.66, 1.1, 1.14, -0.2, 0.0)
			trait(m, "Sept barre", OR, 0.655, 0.0, 1.12, -0.12, 0.98, 0.04, 0.03)
			for i, y in { 0.2, 0.3, 0.4 } do
				neon(deux(m, "Vitesse" .. i, LUEUR, 0.6, 0.62, y, y + 0.04, 0.2 + i * 0.06, 0.64))
			end
		end,
	},
	-- Zone 17, enfers de lave --------------------------------------------------------------------------------
	{
		id = "SabotsObsidienne",
		numero = 49,
		nom = "Sabots d'obsidienne",
		-- Sabots d'obsidienne : sabots de verre volcanique noir à facettes, fendus de lave orange qui luit, filet
		-- de lave sous la semelle
		construire = function(m)
			local NOIR, OBSI, OBSI_CLAIR, LAVE = rgb("#1a1418"), rgb("#2a2230"), rgb("#4a3e58"), rgb("#ff6a1a")
			semelle(m, NOIR, -0.08, 0.18)
			neon(boite(m, "Lave semelle", LAVE, -0.63, 0.63, -0.02, 0.02, -0.91, 0.65))
			sabot(m, OBSI, 0.18, 0.6)
			deux(m, "Facette", OBSI_CLAIR, 0.6, 0.61, 0.36, 0.54, -0.7, -0.4)
			boite(m, "Reflet", OBSI_CLAIR, -0.3, 0.0, 0.6, 0.61, -0.8, -0.5)
			neon(trait(m, "Fissure", LAVE, 0.6, -0.8, 0.2, -0.5, 0.5, 0.04, 0.03))
			neon(trait(m, "Fissure", LAVE, 0.6, -0.5, 0.5, -0.2, 0.3, 0.04, 0.03))
			neon(trait(m, "Fissure", LAVE, 0.6, -0.2, 0.3, 0.3, 0.24, 0.04, 0.03))
			neon(boite(m, "Fissure dessus", LAVE, -0.04, 0.04, 0.6, 0.62, -0.84, -0.5))
		end,
	},
	{
		id = "BasketsBraise",
		numero = 50,
		nom = "Baskets de braise",
		-- Baskets de braise : baskets couleur charbon semées de braises qui luisent, semelle orange à liseré de
		-- flamme, col rouge braise et flamme au talon
		construire = function(m)
			local CHARBON, CLAIR, BRAISE = rgb("#2e2a2a"), rgb("#4a4444"), rgb("#c8321a")
			local ORANGE, JAUNE, LUEUR = rgb("#ff7a1a"), rgb("#ffd23a"), rgb("#ff5a1a")
			semelle(m, ORANGE, -0.08, 0.12)
			neon(boite(m, "Flamme semelle", JAUNE, -0.63, 0.63, 0.0, 0.05, -0.91, 0.65))
			corps(m, CHARBON, 0.12, 0.48)
			basket(m, CHARBON, BRAISE, CLAIR, ORANGE)
			for i, p in { { 0.2, -0.7 }, { 0.36, -0.4 }, { 0.24, -0.1 }, { 0.4, 0.2 }, { 0.22, 0.44 } } do
				neon(deux(m, "Braise" .. i, LUEUR, 0.6, 0.62, p[1], p[1] + 0.05, p[2], p[2] + 0.05))
			end
			neon(boite(m, "Flamme talon", ORANGE, -0.2, 0.2, 0.12, 0.42, 0.62, 0.66))
			neon(boite(m, "Flamme talon pointe", JAUNE, -0.1, 0.1, 0.42, 0.56, 0.62, 0.66))
		end,
	},
	{
		id = "BottesCornues",
		numero = 51,
		nom = "Bottes cornues",
		-- Bottes cornues : bottes rouge sombre à bord noir, deux cornes d'os à pointe noire sur la tige, trois
		-- griffes au bout, piques noires au dos et deux yeux de lave qui luisent sur le bout
		construire = function(m)
			local ROUGE, NOIR, OS, LAVE = rgb("#8a1a1a"), rgb("#1e1a1e"), rgb("#e8dcc0"), rgb("#ff6a1a")
			semelle(m, NOIR, -0.08, 0.12)
			corps(m, ROUGE, 0.12, 0.5)
			tige(m, ROUGE, 0.5, 1.0)
			boite(m, "Bord", NOIR, -0.6, 0.6, 0.98, 1.06, -0.44, 0.64)
			ouverture(m, 1.06, 0.48, -0.32, 0.52)
			deux(m, "Corne base", OS, 0.58, 0.7, 0.86, 0.96, 0.0, 0.12)
			deux(m, "Corne milieu", OS, 0.68, 0.76, 0.94, 1.08, 0.02, 0.1)
			deux(m, "Corne pointe", NOIR, 0.72, 0.78, 1.08, 1.2, 0.03, 0.09)
			for i, x in { -0.2, 0.0, 0.2 } do
				boite(m, "Griffe" .. i, OS, x - 0.05, x + 0.05, 0.12, 0.2, -1.12, -1.0)
			end
			for i, y in { 0.6, 0.8 } do
				boite(m, "Pique" .. i, NOIR, -0.05, 0.05, y, y + 0.08, 0.62, 0.74)
			end
			neon(deux(m, "Oeil", LAVE, 0.1, 0.22, 0.46, 0.48, -0.98, -0.92))
		end,
	},
	-- Zone 18, lune ------------------------------------------------------------------------------------------
	{
		id = "BottesLunaires",
		numero = 52,
		nom = "Bottes lunaires",
		-- Bottes lunaires : grosses bottes blanches matelassées sur semelle grise, sangle bleu nuit, croissant de
		-- lune jaune pâle sur les flancs et petites étoiles bleues qui luisent
		construire = function(m)
			local BLANC, GRIS, CLAIR = rgb("#f4f4f8"), rgb("#8a8f98"), rgb("#d0d4dc")
			local NUIT, LUNE, ETOILE = rgb("#2a3a6a"), rgb("#fff0a0"), rgb("#a0d8ff")
			semelle(m, GRIS, -0.08, 0.16)
			corps(m, BLANC, 0.16, 0.54)
			boite(m, "Tige", BLANC, -0.6, 0.6, 0.54, 1.04, -0.44, 0.64)
			boite(m, "Couture", CLAIR, -0.61, 0.61, 0.34, 0.37, -0.89, 0.63)
			for i, y in { 0.66, 0.86 } do
				boite(m, "Couture" .. i, CLAIR, -0.61, 0.61, y, y + 0.03, -0.45, 0.65)
			end
			boite(m, "Col", CLAIR, -0.62, 0.62, 1.02, 1.12, -0.46, 0.66)
			ouverture(m, 1.12, 0.5, -0.34, 0.54)
			boite(m, "Sangle", NUIT, -0.61, 0.61, 0.5, 0.58, -0.7, -0.54)
			deux(m, "Lune", LUNE, 0.6, 0.62, 0.7, 0.84, -0.2, -0.12)
			deux(m, "Lune haut", LUNE, 0.6, 0.62, 0.82, 0.88, -0.12, -0.02)
			deux(m, "Lune bas", LUNE, 0.6, 0.62, 0.66, 0.72, -0.12, -0.02)
			neon(deux(m, "Etoile", ETOILE, 0.6, 0.62, 0.92, 0.96, 0.2, 0.24))
			neon(deux(m, "Etoile", ETOILE, 0.62, 0.64, 0.24, 0.28, -0.4, -0.36))
		end,
	},
	{
		id = "BottesAntigravite",
		numero = 53,
		nom = "Bottes antigravité",
		-- Bottes antigravité : bottes d'argent à bande cyan lumineuse, col bleu nuit, ailerons au talon, coussins
		-- cyan sous la semelle et un anneau lumineux qui flotte dessous
		construire = function(m)
			local ARGENT, FONCE, NUIT = rgb("#d9dde2"), rgb("#8e959e"), rgb("#2a3a6a")
			local CYAN, CYAN_CLAIR = rgb("#3ae8ff"), rgb("#bff6ff")
			semelle(m, FONCE, -0.02, 0.14)
			corps(m, ARGENT, 0.14, 0.5)
			boite(m, "Tige", ARGENT, -0.56, 0.56, 0.5, 0.98, -0.4, 0.6)
			neon(boite(m, "Bande", CYAN, -0.57, 0.57, 0.7, 0.74, -0.41, 0.61))
			boite(m, "Col", NUIT, -0.58, 0.58, 0.96, 1.04, -0.42, 0.62)
			ouverture(m, 1.04, 0.46, -0.3, 0.5)
			deux(m, "Aileron", NUIT, 0.56, 0.62, 0.6, 0.9, 0.4, 0.62)
			neon(boite(m, "Fleche", CYAN, -0.04, 0.04, 0.5, 0.52, -0.84, -0.6))
			neon(boite(m, "Coussin avant", CYAN, -0.36, 0.36, -0.08, -0.02, -0.9, -0.5))
			neon(boite(m, "Coussin arriere", CYAN, -0.3, 0.3, -0.08, -0.02, 0.2, 0.56))
			neon(anneau(m, "Anneau", CYAN_CLAIR, -0.2, 0.5, -0.96, 0.6, 0.06))
		end,
	},
	{
		id = "BottesFusees",
		numero = 54,
		nom = "Bottes-fusées",
		-- Bottes-fusées : bottes blanches en fusée, ogive rouge au bout, hublot bleu cerclé de gris, ailerons
		-- rouges et tuyère au talon d'où sort une flamme qui luit
		construire = function(m)
			local BLANC, ROUGE, GRIS, CLAIR = rgb("#f4f4f8"), rgb("#e0302a"), rgb("#55575e"), rgb("#c8ced6")
			local BLEU, ORANGE, JAUNE = rgb("#5ac8ff"), rgb("#ff7a1a"), rgb("#ffd23a")
			semelle(m, GRIS, -0.08, 0.12)
			corps(m, BLANC, 0.12, 0.5)
			boite(m, "Tige", BLANC, -0.56, 0.56, 0.5, 1.0, -0.4, 0.6)
			boite(m, "Bord", ROUGE, -0.58, 0.58, 0.98, 1.06, -0.42, 0.62)
			ouverture(m, 1.06, 0.46, -0.3, 0.5)
			boite(m, "Ogive", ROUGE, -0.47, 0.47, 0.12, 0.46, -1.0, -0.8)
			boite(m, "Ogive pointe", ROUGE, -0.27, 0.27, 0.12, 0.4, -1.06, -0.99)
			deux(m, "Hublot cadre", CLAIR, 0.56, 0.58, 0.66, 0.9, -0.14, 0.1)
			deux(m, "Hublot", BLEU, 0.57, 0.59, 0.7, 0.86, -0.1, 0.06)
			deux(m, "Aileron", ROUGE, 0.6, 0.74, 0.12, 0.46, 0.4, 0.62)
			boite(m, "Aileron dos", ROUGE, -0.04, 0.04, 0.5, 0.86, 0.6, 0.76)
			boite(m, "Tuyere", GRIS, -0.2, 0.2, 0.14, 0.34, 0.62, 0.7)
			neon(boite(m, "Flamme", ORANGE, -0.14, 0.14, 0.16, 0.32, 0.7, 0.84))
			neon(boite(m, "Flamme coeur", JAUNE, -0.08, 0.08, 0.2, 0.28, 0.84, 0.92))
		end,
	},
	-- Zone 19, planètes --------------------------------------------------------------------------------------
	{
		id = "BottesMartiennes",
		numero = 55,
		nom = "Bottes martiennes",
		-- Bottes martiennes : bottes rouille couvertes de poussière de Mars, semelle à crampons de rover, cratères
		-- sur les flancs, les deux petites lunes grises de Mars sur la tige
		construire = function(m)
			local ROUILLE, FONCE, SABLE = rgb("#b85a3a"), rgb("#8a3a24"), rgb("#d88a68")
			local BRUN, GRIS, ORANGE = rgb("#5a2a1a"), rgb("#9a9aa0"), rgb("#ffa040")
			semelle(m, BRUN, -0.08, 0.14)
			for i, z in { -0.8, -0.5, -0.2, 0.1, 0.4 } do
				boite(m, "Crampon" .. i, BRUN, -0.56, 0.56, -0.12, -0.08, z, z + 0.12)
			end
			corps(m, ROUILLE, 0.14, 0.52)
			tige(m, ROUILLE, 0.52, 1.0)
			boite(m, "Poussiere", SABLE, -0.59, 0.59, 0.52, 0.6, -0.43, 0.63)
			boite(m, "Bord", FONCE, -0.6, 0.6, 0.98, 1.08, -0.44, 0.64)
			ouverture(m, 1.08, 0.48, -0.32, 0.52)
			boite(m, "Languette", FONCE, -0.22, 0.22, 0.52, 0.98, -0.48, -0.4)
			lacets(m, ORANGE, 0.52, -0.84, -0.52, 4)
			deux(m, "Cratere", FONCE, 0.6, 0.61, 0.24, 0.36, -0.6, -0.48)
			deux(m, "Cratere", FONCE, 0.58, 0.59, 0.76, 0.86, 0.1, 0.2)
			deux(m, "Lune", GRIS, 0.58, 0.6, 0.84, 0.92, -0.24, -0.16)
			deux(m, "Lune", GRIS, 0.58, 0.6, 0.7, 0.74, -0.08, -0.04)
		end,
	},
	{
		id = "BasketsAAnneaux",
		numero = 56,
		nom = "Baskets à anneaux",
		-- Baskets à anneaux : baskets couleur sable à bandes ocre comme Saturne, et un grand anneau doré qui luit
		-- tout autour de la chaussure
		construire = function(m)
			local SABLE, OCRE, BLANC, ANNEAU = rgb("#e8c890"), rgb("#c89858"), rgb("#ffffff"), rgb("#ffe0a0")
			semelle(m, BLANC, -0.08, 0.12)
			corps(m, SABLE, 0.12, 0.48)
			boite(m, "Bande", OCRE, -0.61, 0.61, 0.2, 0.26, -0.89, 0.63)
			boite(m, "Bande", OCRE, -0.61, 0.61, 0.38, 0.42, -0.89, 0.63)
			basket(m, SABLE, OCRE, SABLE, BLANC)
			neon(anneau(m, "Anneau", ANNEAU, 0.3, 0.84, -1.22, 0.84, 0.08))
		end,
	},
	{
		id = "BottesAsteroide",
		numero = 57,
		nom = "Bottes astéroïde",
		-- Bottes astéroïde : bottes de roche grise bosselée et cratérisée, bord déchiqueté, éclats de minerai
		-- violet qui luisent
		construire = function(m)
			local ROCHE, CLAIRE, FONCE = rgb("#7a7068"), rgb("#9a9088"), rgb("#4a4440")
			local VIOLET, COEUR = rgb("#d8c8ff"), rgb("#b090f0")
			semelle(m, FONCE, -0.08, 0.14)
			corps(m, ROCHE, 0.14, 0.52)
			tige(m, ROCHE, 0.52, 1.0)
			deux(m, "Bosse", ROCHE, 0.6, 0.66, 0.2, 0.4, -0.7, -0.4)
			deux(m, "Bosse", CLAIRE, 0.58, 0.64, 0.66, 0.86, -0.2, 0.1)
			boite(m, "Bosse dessus", ROCHE, -0.3, 0.2, 0.5, 0.58, -0.8, -0.5)
			deux(m, "Cratere", FONCE, 0.66, 0.67, 0.26, 0.34, -0.6, -0.5)
			deux(m, "Cratere", FONCE, 0.58, 0.59, 0.56, 0.62, 0.3, 0.4)
			boite(m, "Bord", FONCE, -0.6, 0.6, 0.98, 1.06, -0.44, 0.64)
			ouverture(m, 1.06, 0.48, -0.32, 0.52)
			boite(m, "Pic", ROCHE, -0.4, -0.2, 1.06, 1.16, -0.44, -0.3)
			boite(m, "Pic", ROCHE, 0.2, 0.4, 1.06, 1.14, 0.5, 0.64)
			cristal(m, "Minerai", VIOLET, COEUR, 0.6, 0.5, 0.24, 0.16, -30)
			cristal(m, "Minerai", VIOLET, COEUR, -0.6, 0.78, -0.1, 0.16, 30)
			cristal(m, "Minerai", VIOLET, COEUR, -0.1, 0.6, -0.66, 0.14, 15)
		end,
	},
	-- Zone 20, galaxie ---------------------------------------------------------------------------------------
	{
		id = "BasketsComete",
		numero = 58,
		nom = "Baskets comète",
		-- Baskets comète : baskets bleu nuit, tête de comète glacée qui luit sur le bout, longue traînée cyan puis
		-- bleue le long des flancs, une étoile sur chaque flanc
		construire = function(m)
			local NUIT, CLAIR, BLANC = rgb("#1e2a5a"), rgb("#3a4a8a"), rgb("#ffffff")
			local GLACE, CYAN, BLEU, ETOILE = rgb("#e0faff"), rgb("#70e0ff"), rgb("#3a8aff"), rgb("#fff4c0")
			semelle(m, BLANC, -0.08, 0.12)
			corps(m, NUIT, 0.12, 0.48)
			basket(m, NUIT, BLANC, CLAIR, CYAN)
			neon(boite(m, "Tete comete", GLACE, -0.3, 0.3, 0.42, 0.54, -0.98, -0.78))
			neon(deux(m, "Queue", CYAN, 0.6, 0.62, 0.3, 0.4, -0.8, -0.4))
			neon(deux(m, "Queue", CYAN, 0.6, 0.62, 0.26, 0.34, -0.4, 0.0))
			neon(deux(m, "Queue", BLEU, 0.6, 0.62, 0.24, 0.3, 0.0, 0.6))
			neon(deux(m, "Etoile", ETOILE, 0.6, 0.62, 0.4, 0.44, 0.2, 0.24))
		end,
	},
	{
		id = "BottesNebuleuse",
		numero = 59,
		nom = "Bottes nébuleuse",
		-- Bottes nébuleuse : bottes violet nuit traversées de nébuleuses roses et cyan, semées d'étoiles qui luisent
		construire = function(m)
			local VIOLET, NUIT = rgb("#3a2a6a"), rgb("#2a2050")
			local ROSE, CYAN, ETOILE = rgb("#e070c0"), rgb("#70e0ff"), rgb("#fff4c0")
			semelle(m, NUIT, -0.08, 0.12)
			corps(m, VIOLET, 0.12, 0.5)
			tige(m, VIOLET, 0.5, 1.02)
			boite(m, "Bord", NUIT, -0.6, 0.6, 1.0, 1.1, -0.44, 0.64)
			ouverture(m, 1.1, 0.48, -0.32, 0.52)
			deux(m, "Nebuleuse", ROSE, 0.58, 0.6, 0.6, 0.84, -0.3, 0.1)
			neon(deux(m, "Nebuleuse cyan", CYAN, 0.6, 0.61, 0.68, 0.78, -0.16, 0.24))
			deux(m, "Nebuleuse bas", ROSE, 0.6, 0.62, 0.2, 0.36, -0.7, -0.3)
			neon(deux(m, "Nebuleuse bas cyan", CYAN, 0.62, 0.63, 0.26, 0.32, -0.5, -0.36))
			neon(boite(m, "Nebuleuse devant", CYAN, -0.2, 0.2, 0.6, 0.8, -0.44, -0.42))
			for i, p in { { 0.58, 0.92, -0.2 }, { 0.58, 0.54, 0.4 }, { 0.6, 0.42, 0.1 }, { 0.6, 0.18, -0.1 } } do
				neon(deux(m, "Etoile" .. i, ETOILE, p[1], p[1] + 0.03, p[2], p[2] + 0.04, p[3], p[3] + 0.04))
			end
		end,
	},
	{
		id = "ChaussuresSupernova",
		numero = 60,
		nom = "Chaussures supernova",
		-- Chaussures supernova : chaussures blanc doré, bandes orange et corail en bas, une étoile qui explose sur
		-- le bout (cœur jaune et huit rayons qui luisent), éclats sur les flancs
		construire = function(m)
			local BLANC, OR, ORANGE, CORAIL, COEUR =
				rgb("#fff8e8"), rgb("#ffcf3a"), rgb("#ff9a40"), rgb("#ff7050"), rgb("#fff4a0")
			semelle(m, OR, -0.08, 0.12)
			corps(m, BLANC, 0.12, 0.48)
			boite(m, "Bande", CORAIL, -0.61, 0.61, 0.12, 0.2, -0.89, 0.63)
			boite(m, "Bande", ORANGE, -0.61, 0.61, 0.2, 0.28, -0.89, 0.63)
			basket(m, BLANC, OR, BLANC, OR)
			neon(boite(m, "Coeur", COEUR, -0.14, 0.14, 0.44, 0.58, -0.84, -0.6))
			neon(boite(m, "Rayon avant", ORANGE, -0.04, 0.04, 0.46, 0.54, -1.0, -0.84))
			neon(boite(m, "Rayon gauche", ORANGE, -0.36, -0.14, 0.46, 0.54, -0.76, -0.68))
			neon(boite(m, "Rayon droit", ORANGE, 0.14, 0.36, 0.46, 0.54, -0.76, -0.68))
			neon(bloc(m, "Rayon diagonal", CORAIL, V(0.05, 0.06, 0.52), V(0, 0.5, -0.72), V(0, 45, 0)))
			neon(bloc(m, "Rayon diagonal", CORAIL, V(0.05, 0.06, 0.52), V(0, 0.5, -0.72), V(0, -45, 0)))
			neon(deux(m, "Eclat flanc", COEUR, 0.6, 0.62, 0.3, 0.38, -0.3, -0.2))
			neon(trait(m, "Eclat rayon", ORANGE, 0.6, -0.44, 0.44, -0.3, 0.36, 0.03, 0.02))
			neon(trait(m, "Eclat rayon", ORANGE, 0.6, -0.2, 0.36, -0.06, 0.44, 0.03, 0.02))
		end,
	},
}

-- Modèles ---------------------------------------------------------------------------------------------------

local dossier
if AJOUTER then
	dossier = ReplicatedStorage:WaitForChild("Assets"):FindFirstChild("Chaussures")
else
	dossier = ServerStorage:FindFirstChild("ChaussuresApercu")
end
if not dossier then
	dossier = Instance.new("Folder")
	dossier.Name = if AJOUTER then "Chaussures" else "ChaussuresApercu"
	dossier.Parent = if AJOUTER then ReplicatedStorage.Assets else ServerStorage
end

local modeles = {}
for _, def in PAIRES do
	local ancien = dossier:FindFirstChild(def.id)
	if ancien then
		ancien:Destroy()
	end
	local m = Instance.new("Model")
	m.Name = def.id
	local poignee = Instance.new("Part")
	poignee.Name = "Poignee"
	poignee.Size = V(0.2, 0.2, 0.2)
	poignee.CFrame = CFrame.new()
	poignee.Transparency = 1
	poignee.Anchored = true
	poignee.CanCollide = false
	poignee.CanTouch = false
	poignee.CanQuery = false
	poignee.Massless = true
	poignee.Parent = m
	m.PrimaryPart = poignee
	def.construire(m)
	m:SetAttribute("Numero", def.numero)
	m:SetAttribute("Nom", def.nom)
	m.Parent = dossier
	modeles[def.numero] = m
end

-- Vitrine (même mise en scène que chaussures.luau) ------------------------------------------------------------

local function mannequin(type, cfRacine, parent)
	local d = Instance.new("HumanoidDescription")
	local gris = rgb("#8c929c")
	d.HeadColor, d.TorsoColor = gris, gris
	d.LeftArmColor, d.RightArmColor, d.LeftLegColor, d.RightLegColor = gris, gris, gris, gris
	local v = Players:CreateHumanoidModelFromDescription(d, type)
	local animate = v:FindFirstChild("Animate")
	if animate then
		animate:Destroy()
	end
	local h = v:FindFirstChildOfClass("Humanoid")
	h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	h.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	for _, p in v:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored = true
			p.CanCollide = false
		end
	end
	-- Hors simulation, on pose les membres d'après leurs Motor6D (R6) ou leurs « …RigAttachment » (R15)
	local root = v:FindFirstChild("HumanoidRootPart")
	root.CFrame = cfRacine
	local poses = { [root] = true }
	local encore = true
	while encore do
		encore = false
		for _, j in v:GetDescendants() do
			if j:IsA("Motor6D") and poses[j.Part0] and not poses[j.Part1] then
				j.Part1.CFrame = j.Part0.CFrame * j.C0 * j.C1:Inverse()
				poses[j.Part1] = true
				encore = true
			end
		end
		for _, a in v:GetDescendants() do
			if a:IsA("Attachment") and a.Name:match("RigAttachment$") and poses[a.Parent] then
				for _, p in v:GetChildren() do
					local b = p:IsA("BasePart") and not poses[p] and p:FindFirstChild(a.Name)
					if b and b:IsA("Attachment") then
						p.CFrame = a.WorldCFrame * b.CFrame:Inverse()
						poses[p] = true
						encore = true
					end
				end
			end
		end
	end
	v.PrimaryPart = root
	local bas = math.huge
	for _, nom in { "LeftFoot", "RightFoot", "Left Leg", "Right Leg" } do
		local pied = v:FindFirstChild(nom)
		if pied then
			bas = math.min(bas, (pied.CFrame * CFrame.new(0, -pied.Size.Y / 2, 0)).Position.Y)
		end
	end
	v:PivotTo(v:GetPivot() + V(0, cfRacine.Position.Y - bas, 0))
	v.Parent = parent
	return v
end

local function chausser(v, modele)
	for _, nom in { "LeftFoot", "RightFoot", "Left Leg", "Right Leg" } do
		local pied = v:FindFirstChild(nom)
		if pied then
			local c = modele:Clone()
			c:PivotTo(pied.CFrame * CFrame.new(0, -pied.Size.Y / 2, 0))
			c.Parent = v
		end
	end
end

local function etiquette(socle, texte)
	local g = Instance.new("SurfaceGui")
	g.Face = Enum.NormalId.Back
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 50
	g.LightInfluence = 0
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 0.8)
	t.Position = UDim2.fromScale(0, 0.1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Text = texte
	local s = Instance.new("UIStroke")
	s.Thickness = 4
	s.Color = rgb("#5a3a16")
	s.Parent = t
	t.Parent = g
	g.Parent = socle
end

local ancienne = workspace:FindFirstChild("VitrineChaussures")
if ancienne then
	ancienne:Destroy()
end
if VITRINE then
	local vitrine = Instance.new("Model")
	vitrine.Name = "VitrineChaussures"
	vitrine.Parent = workspace
	local PAS = 24
	local sol = bloc(
		vitrine,
		"Sol",
		rgb("#86ff3c"),
		V(PAS * #PAIRES + 8, 1, 26),
		ORIGINE_VITRINE + V(PAS * (#PAIRES - 1) / 2, -0.5, 0)
	)
	sol.CanCollide = true
	for i, def in PAIRES do
		local base = ORIGINE_VITRINE + V((i - 1) * PAS, 0, 0)
		local socle = bloc(vitrine, "Socle", rgb("#e3bd64"), V(6, 2, 6), base + V(0, 1, -5))
		etiquette(socle, def.numero .. ". " .. def.nom)
		-- Chaussure en grand (× 4), de trois quarts, centrée sur le socle
		local grand = modeles[def.numero]:Clone()
		grand:ScaleTo(4)
		grand:PivotTo(CFrame.new(base + V(0, 2, -5)) * CFrame.Angles(0, math.rad(145), 0))
		local cfBoite, tailleBoite = grand:GetBoundingBox()
		grand:PivotTo(
			grand:GetPivot()
				+ V(
					base.X - cfBoite.Position.X,
					base.Y + 2 - (cfBoite.Position.Y - tailleBoite.Y / 2),
					base.Z - 5 - cfBoite.Position.Z
				)
		)
		grand.Parent = vitrine
		local face = CFrame.Angles(0, math.pi, 0)
		chausser(
			mannequin(Enum.HumanoidRigType.R15, CFrame.new(base + V(-7, 0, -4)) * face, vitrine),
			modeles[def.numero]
		)
		chausser(
			mannequin(Enum.HumanoidRigType.R6, CFrame.new(base + V(7, 0, -4)) * face, vitrine),
			modeles[def.numero]
		)
		task.wait()
	end
end

-- Bilan : Parts et hauteur maximale de chaque chaussure
local n = {}
for _, def in PAIRES do
	local parts, haut = 0, -math.huge
	for _, d in modeles[def.numero]:GetDescendants() do
		if d:IsA("BasePart") and d.Name ~= "Poignee" then
			parts += 1
			local taille = d.Size
			-- Demi-hauteur d'une Part tournée : somme des projections de ses trois demi-axes
			local ext = math.abs(d.CFrame.RightVector.Y) * taille.X / 2
				+ math.abs(d.CFrame.UpVector.Y) * taille.Y / 2
				+ math.abs(d.CFrame.LookVector.Y) * taille.Z / 2
			haut = math.max(haut, d.Position.Y + ext)
		end
	end
	table.insert(n, string.format("%s %d (%.2f)", def.id, parts + 1, haut))
end
return "Parts par chaussure (hauteur max) : " .. table.concat(n, ", ")
