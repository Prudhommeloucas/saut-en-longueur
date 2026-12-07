--!nocheck
-- Modèles des chaussures, paires 16 à 30 de la note Chaussures (2026-12-07, P2, choisies par Loucas) : trois
-- paires par zone pour les biomes réalistes des zones 6 à 10, dans le style des paires 1 à 15 (`chaussures.luau`,
-- `chaussures_6_15.luau`) : cubes simples à studs, bouts arrondis par paliers, semelles en couches, détails en
-- fines lamelles.
--   Savane : 16 Chaussures de safari   17 Sandales tressées   18 Bottes zèbre
--   Jungle : 19 Bottes d'explorateur   20 Sandales feuille   21 Baskets toucan
--   Marais : 22 Cuissardes de pêcheur   23 Sabots nénuphar   24 Bottes crocodile
--   Canyon : 25 Chaussures de randonnée   26 Mocassins à franges   27 Bottes cactus
--   Montagne : 28 Chaussons d'escalade   29 Bottes d'alpinisme   30 Bottes de glacier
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

local PAIRES = {
	-- Zone 6, savane -----------------------------------------------------------------------------------------
	{
		id = "ChaussuresSafari",
		numero = 16,
		nom = "Chaussures de safari",
		-- Chaussures de safari : bottines kaki à semelle crêpe, bout de cuir, guêtres olive à boucle dorée,
		-- lacets bruns, écusson vert à l'acacia sur chaque flanc
		construire = function(m)
			local KAKI, KAKI_FONCE, CREPE = rgb("#d2bb82"), rgb("#a8915a"), rgb("#d48f48")
			local CUIR, OLIVE, OLIVE_FONCE = rgb("#7a4a24"), rgb("#7c7a3a"), rgb("#5c5a28")
			local OR, VERT, ORANGE = rgb("#ffcf3a"), rgb("#3f8a3a"), rgb("#ff9a2a")
			semelle(m, CREPE, -0.08, 0.12)
			boite(m, "Couture semelle", rgb("#f3e2b8"), -0.63, 0.63, 0.08, 0.11, -0.9, 0.65)
			corps(m, KAKI, 0.12, 0.5)
			boite(m, "Bout cuir", CUIR, -0.61, 0.61, 0.12, 0.3, -0.89, -0.6)
			boite(m, "Bout cuir nez", CUIR, -0.47, 0.47, 0.12, 0.28, -1.0, -0.89)
			boite(m, "Talon cuir", CUIR, -0.61, 0.61, 0.12, 0.36, 0.4, 0.63)
			boite(m, "Tige", KAKI, -0.58, 0.58, 0.5, 0.72, -0.4, 0.6)
			boite(m, "Languette", KAKI_FONCE, -0.24, 0.24, 0.5, 0.78, -0.62, -0.36)
			lacets(m, CUIR, 0.5, -0.82, -0.46, 4)
			-- Guêtres : manchon olive qui couvre la cheville, rabat et boucle sur le côté
			boite(m, "Guetre", OLIVE, -0.64, 0.64, 0.66, 1.12, -0.44, 0.64)
			boite(m, "Guetre bas", OLIVE_FONCE, -0.65, 0.65, 0.64, 0.7, -0.45, 0.65)
			boite(m, "Guetre haut", OLIVE_FONCE, -0.66, 0.66, 1.08, 1.16, -0.46, 0.66)
			ouverture(m, 1.16, 0.52, -0.32, 0.54)
			boite(m, "Sangle", CUIR, -0.65, 0.65, 0.86, 0.92, -0.45, 0.65)
			deux(m, "Boucle", OR, 0.65, 0.69, 0.82, 0.96, -0.1, 0.06)
			deux(m, "Ecusson", VERT, 0.6, 0.62, 0.22, 0.42, -0.2, 0.08)
			deux(m, "Acacia", ORANGE, 0.62, 0.63, 0.36, 0.39, -0.16, 0.04)
			deux(m, "Acacia tronc", ORANGE, 0.62, 0.63, 0.25, 0.36, -0.07, -0.05)
		end,
	},
	{
		id = "SandalesTressees",
		numero = 17,
		nom = "Sandales tressées",
		-- Sandales tressées : semelle de paille épaisse, brides tressées de deux tons, bride de cheville,
		-- perles de couleur sur les brides
		construire = function(m)
			local PAILLE, PAILLE_FONCE, BRUN = rgb("#ecc97a"), rgb("#c99a4a"), rgb("#9a6630")
			local ROUGE, BLEU, BLANC, JAUNE = rgb("#e0302a"), rgb("#2a7ae0"), rgb("#ffffff"), rgb("#ffd23a")
			boite(m, "Semelle", PAILLE, -0.6, 0.6, -0.05, 0.14, -0.86, 0.62)
			boite(m, "Semelle bout", PAILLE, -0.44, 0.44, -0.05, 0.14, -0.98, -0.86)
			for i, z in { -0.8, -0.56, -0.32, -0.08, 0.16, 0.4 } do
				deux(m, "Tresse" .. i, PAILLE_FONCE, 0.6, 0.62, 0.0, 0.1, z, z + 0.12)
			end
			-- Trois brides en travers : deux flancs et un dessus, alternées paille et brun
			for i, b in { { -0.72, -0.56, 0.36 }, { -0.42, -0.26, 0.46 }, { -0.12, 0.04, 0.5 } } do
				local c = if i % 2 == 1 then BRUN else PAILLE_FONCE
				deux(m, "Bride flanc" .. i, c, 0.5, 0.6, 0.14, b[3], b[1], b[2])
				boite(m, "Bride" .. i, c, -0.6, 0.6, b[3], b[3] + 0.08, b[1], b[2])
				boite(m, "Tresse bride" .. i, PAILLE, -0.6, 0.6, b[3] + 0.02, b[3] + 0.06, b[1] + 0.05, b[2] - 0.05)
			end
			-- Bride de cheville et talon
			boite(m, "Talon", BRUN, -0.56, 0.56, 0.14, 0.5, 0.5, 0.6)
			deux(m, "Montant", BRUN, 0.5, 0.6, 0.14, 0.62, 0.2, 0.36)
			boite(m, "Cheville", PAILLE_FONCE, -0.6, 0.6, 0.6, 0.7, 0.2, 0.6)
			-- Perles
			local perles = { ROUGE, BLEU, BLANC, JAUNE, ROUGE }
			for i, c in perles do
				local x = -0.4 + (i - 1) * 0.2
				boite(m, "Perle" .. i, c, x - 0.05, x + 0.05, 0.54, 0.6, -0.39, -0.29)
				boite(m, "Perle cheville" .. i, c, x - 0.05, x + 0.05, 0.7, 0.76, 0.35, 0.45)
			end
			deux(m, "Perle flanc", BLEU, 0.6, 0.64, 0.5, 0.58, 0.24, 0.32)
		end,
	},
	{
		id = "BottesZebre",
		numero = 18,
		nom = "Bottes zèbre",
		-- Bottes zèbre : bottes blanches à rayures noires obliques, crinière noire hérissée à l'arrière de la tige,
		-- museau gris au bout et oreilles en haut de la tige
		construire = function(m)
			local BLANC, NOIR, GRIS, ROSE = rgb("#f4f4f0"), rgb("#1e1e22"), rgb("#55575e"), rgb("#ffa8b8")
			semelle(m, NOIR, -0.08, 0.12)
			corps(m, BLANC, 0.12, 0.52)
			boite(m, "Tige", BLANC, -0.58, 0.58, 0.52, 1.1, -0.42, 0.62)
			boite(m, "Museau", GRIS, -0.47, 0.47, 0.12, 0.46, -1.0, -0.86)
			boite(m, "Museau pointe", GRIS, -0.27, 0.27, 0.12, 0.4, -1.06, -0.99)
			deux(m, "Narine", NOIR, 0.12, 0.2, 0.3, 0.36, -1.065, -1.05)
			-- Rayures obliques sur les flancs, de bas en arrière vers le haut
			for i, z in { -0.74, -0.46, -0.18, 0.1, 0.38 } do
				trait(m, "Rayure" .. i, NOIR, 0.6, z, 0.14, z + 0.18, 0.5, 0.07, 0.04)
			end
			for i, y in { 0.62, 0.78, 0.94 } do
				trait(m, "Rayure tige" .. i, NOIR, 0.58, -0.4, y, 0.6, y + 0.1, 0.07, 0.04)
			end
			for i, z in { -0.7, -0.5, -0.3 } do
				boite(m, "Rayure dessus" .. i, NOIR, -0.3, 0.3, 0.52, 0.54, z, z + 0.08)
			end
			boite(m, "Rayure devant", NOIR, -0.59, 0.59, 0.72, 0.8, -0.43, -0.41)
			-- Crinière à l'arrière et oreilles
			for i, y in { 0.56, 0.7, 0.84, 0.98 } do
				local c = if i % 2 == 1 then NOIR else BLANC
				boite(m, "Criniere" .. i, c, -0.08, 0.08, y, y + 0.14, 0.62, 0.74)
			end
			boite(m, "Criniere haut", NOIR, -0.08, 0.08, 1.1, 1.2, 0.3, 0.74)
			ouverture(m, 1.1, 0.28, -0.32, 0.28)
			deux(m, "Oreille", BLANC, 0.3, 0.5, 1.1, 1.22, 0.1, 0.24)
			deux(m, "Oreille dedans", ROSE, 0.34, 0.46, 1.1, 1.2, 0.09, 0.11)
		end,
	},

	-- Zone 7, jungle -----------------------------------------------------------------------------------------
	{
		id = "BottesExplorateur",
		numero = 19,
		nom = "Bottes d'explorateur",
		-- Bottes d'explorateur : cuir brun, semelle crantée, gros lacets crème sur crochets d'argent, revers clair,
		-- boussole dorée sur chaque flanc
		construire = function(m)
			local CUIR, CUIR_FONCE, CUIR_CLAIR = rgb("#7a4a24"), rgb("#5a3418"), rgb("#b8804a")
			local SEMELLE, CREME, ARGENT = rgb("#2e241e"), rgb("#f3e6c8"), rgb("#d9dde2")
			local OR, BLANC, ROUGE = rgb("#ffcf3a"), rgb("#ffffff"), rgb("#e0302a")
			semelle(m, SEMELLE, -0.1, 0.12)
			for i, z in { -0.9, -0.6, -0.3, 0.0, 0.3, 0.56 } do
				deux(m, "Cran" .. i, SEMELLE, 0.62, 0.66, -0.1, 0.04, z, z + 0.1)
			end
			corps(m, CUIR, 0.12, 0.5)
			boite(m, "Bout", CUIR_FONCE, -0.61, 0.61, 0.12, 0.3, -0.89, -0.62)
			boite(m, "Bout nez", CUIR_FONCE, -0.47, 0.47, 0.12, 0.28, -1.0, -0.89)
			boite(m, "Tige", CUIR, -0.58, 0.58, 0.5, 1.0, -0.42, 0.62)
			boite(m, "Languette", CUIR_CLAIR, -0.22, 0.22, 0.5, 1.02, -0.5, -0.4)
			boite(m, "Revers", CUIR_CLAIR, -0.62, 0.62, 0.92, 1.1, -0.46, 0.66)
			ouverture(m, 1.1, 0.48, -0.32, 0.52)
			boite(m, "Tirant", CUIR_FONCE, -0.08, 0.08, 1.0, 1.2, 0.62, 0.7)
			-- Crochets et lacets croisés
			for i, y in { 0.56, 0.7, 0.84 } do
				deux(m, "Crochet" .. i, ARGENT, 0.2, 0.28, y, y + 0.06, -0.47, -0.41)
				boite(m, "Lacet" .. i, CREME, -0.26, 0.26, y + 0.01, y + 0.05, -0.47, -0.43)
			end
			lacets(m, CREME, 0.5, -0.84, -0.56, 3)
			deux(m, "Noeud", CREME, 0.02, 0.18, 0.86, 0.92, -0.56, -0.44)
			-- Boussole
			deux(m, "Boussole", OR, 0.58, 0.62, 0.62, 0.86, -0.04, 0.2)
			deux(m, "Cadran", BLANC, 0.62, 0.63, 0.66, 0.82, 0.0, 0.16)
			deux(m, "Aiguille", ROUGE, 0.63, 0.64, 0.73, 0.75, 0.02, 0.14)
			deux(m, "Couture", CUIR_CLAIR, 0.6, 0.61, 0.3, 0.33, -0.86, 0.6)
		end,
	},
	{
		id = "SandalesFeuille",
		numero = 20,
		nom = "Sandales feuille",
		-- Sandales feuille : semelle en grande feuille pointue à nervures, brides de liane, fleur d'hibiscus
		-- rouge sur le dessus, petite feuille au talon
		construire = function(m)
			local FEUILLE, FEUILLE_FONCE, NERVURE = rgb("#45c23a"), rgb("#2e8a2a"), rgb("#a8ee7a")
			local LIANE, LIANE_CLAIR = rgb("#5a7a24"), rgb("#7ea43a")
			local HIBISCUS, HIBISCUS_FONCE, JAUNE = rgb("#ff3a5a"), rgb("#c81e40"), rgb("#ffd23a")
			boite(m, "Feuille", FEUILLE, -0.66, 0.66, -0.05, 0.08, -0.9, 0.62)
			boite(m, "Feuille bout", FEUILLE, -0.5, 0.5, -0.05, 0.08, -1.08, -0.9)
			boite(m, "Feuille pointe", FEUILLE, -0.3, 0.3, -0.05, 0.08, -1.22, -1.08)
			boite(m, "Feuille bec", FEUILLE, -0.12, 0.12, -0.05, 0.08, -1.34, -1.22)
			boite(m, "Feuille talon", FEUILLE, -0.48, 0.48, -0.05, 0.08, 0.62, 0.76)
			boite(m, "Dessous", FEUILLE_FONCE, -0.67, 0.67, -0.06, -0.02, -0.91, 0.63)
			boite(m, "Nervure", NERVURE, -0.03, 0.03, 0.08, 0.1, -1.3, 0.74)
			for i, z in { -0.9, -0.55, -0.2, 0.15, 0.48 } do
				for _, s in { 1, -1 } do
					bloc(m, "Nervure" .. i, NERVURE, V(0.42, 0.02, 0.04), V(s * 0.24, 0.09, z + 0.1), V(0, s * -30, 0))
				end
			end
			-- Brides de liane : bride d'orteils, bride du cou-de-pied, montants et bride de cheville
			boite(m, "Liane orteils", LIANE, -0.56, 0.56, 0.32, 0.4, -0.78, -0.66)
			deux(m, "Liane orteils flanc", LIANE, 0.5, 0.58, 0.08, 0.4, -0.78, -0.66)
			boite(m, "Liane dessus", LIANE_CLAIR, -0.58, 0.58, 0.44, 0.52, -0.34, -0.2)
			deux(m, "Liane dessus flanc", LIANE_CLAIR, 0.52, 0.6, 0.08, 0.52, -0.34, -0.2)
			deux(m, "Montant", LIANE, 0.52, 0.6, 0.08, 0.66, 0.3, 0.42)
			boite(m, "Cheville", LIANE, -0.6, 0.6, 0.6, 0.68, 0.3, 0.62)
			deux(m, "Vrille", LIANE_CLAIR, 0.6, 0.62, 0.68, 0.8, 0.4, 0.46)
			-- Hibiscus sur la bride du dessus
			for i, r in { 0, 72, 144, 216, 288 } do
				local a = math.rad(r)
				bloc(
					m,
					"Petale" .. i,
					HIBISCUS,
					V(0.14, 0.05, 0.14),
					V(math.sin(a) * 0.12, 0.55, -0.27 + math.cos(a) * 0.12),
					V(0, r + 45, 0)
				)
			end
			boite(m, "Coeur fleur", HIBISCUS_FONCE, -0.06, 0.06, 0.53, 0.58, -0.33, -0.21)
			boite(m, "Pistil", JAUNE, -0.02, 0.02, 0.58, 0.7, -0.3, -0.26)
			boite(m, "Pollen", JAUNE, -0.04, 0.04, 0.7, 0.74, -0.32, -0.24)
		end,
	},
	{
		id = "BasketsToucan",
		numero = 21,
		nom = "Baskets toucan",
		-- Baskets toucan : baskets noires, semelle blanche, bout en bec orange et jaune à pointe rouge, col jaune,
		-- œil bleu cerclé sur chaque flanc, lacets blancs
		construire = function(m)
			local NOIR, BLANC, ORANGE = rgb("#202028"), rgb("#ffffff"), rgb("#ff8a1a")
			local JAUNE, ROUGE, BLEU, VERT = rgb("#ffd23a"), rgb("#e0302a"), rgb("#3aa0ff"), rgb("#4cd04a")
			semelle(m, BLANC, -0.06, 0.14)
			deux(m, "Liseré", VERT, 0.62, 0.64, 0.08, 0.12, -0.9, 0.64)
			corps(m, NOIR, 0.14, 0.5)
			boite(m, "Col", NOIR, -0.58, 0.58, 0.5, 0.8, -0.34, 0.6)
			boite(m, "Gorge", JAUNE, -0.59, 0.59, 0.5, 0.74, -0.42, -0.3)
			boite(m, "Bord col", JAUNE, -0.6, 0.6, 0.76, 0.84, -0.36, 0.62)
			ouverture(m, 0.84, 0.46, -0.24, 0.5)
			boite(m, "Languette", JAUNE, -0.2, 0.2, 0.5, 0.92, -0.46, -0.36)
			lacets(m, BLANC, 0.5, -0.8, -0.48, 4)
			-- Bec : bout orange, bande jaune, pointe rouge qui dépasse
			boite(m, "Bec", ORANGE, -0.61, 0.61, 0.14, 0.46, -0.89, -0.66)
			boite(m, "Bec bout", ORANGE, -0.47, 0.47, 0.14, 0.42, -1.0, -0.89)
			boite(m, "Bec pointe", ORANGE, -0.27, 0.27, 0.14, 0.36, -1.12, -1.0)
			boite(m, "Bec bande", JAUNE, -0.62, 0.62, 0.38, 0.47, -0.89, -0.66)
			boite(m, "Bec bout rouge", ROUGE, -0.15, 0.15, 0.14, 0.3, -1.2, -1.12)
			deux(m, "Bec trait", NOIR, 0.61, 0.62, 0.26, 0.29, -0.89, -0.66)
			-- Œil
			deux(m, "Oeil", BLEU, 0.6, 0.62, 0.52, 0.72, -0.24, -0.04)
			deux(m, "Pupille", NOIR, 0.62, 0.63, 0.58, 0.66, -0.18, -0.1)
			deux(m, "Reflet", BLANC, 0.63, 0.64, 0.63, 0.66, -0.17, -0.14)
			boite(m, "Queue", ROUGE, -0.3, 0.3, 0.2, 0.4, 0.62, 0.68)
		end,
	},

	-- Zone 8, marais -----------------------------------------------------------------------------------------
	{
		id = "CuissardesPecheur",
		numero = 22,
		nom = "Cuissardes de pêcheur",
		-- Cuissardes de pêcheur : hautes bottes olive à semelle crantée noire, genouillère plus foncée, sangle et
		-- boucle d'argent en haut, mouche de pêche jaune et rouge accrochée au revers
		construire = function(m)
			local OLIVE, OLIVE_FONCE, NOIR = rgb("#6e7e3a"), rgb("#4e5c28"), rgb("#22241e")
			local BRUN, ARGENT, JAUNE, ROUGE = rgb("#6a4a2a"), rgb("#d9dde2"), rgb("#ffd23a"), rgb("#e0302a")
			semelle(m, NOIR, -0.1, 0.14)
			for i, z in { -0.86, -0.56, -0.26, 0.04, 0.34 } do
				boite(m, "Cran" .. i, OLIVE_FONCE, -0.63, 0.63, -0.04, 0.0, z, z + 0.12)
			end
			corps(m, OLIVE, 0.14, 0.52)
			boite(m, "Bout", OLIVE_FONCE, -0.61, 0.61, 0.14, 0.32, -0.89, -0.6)
			boite(m, "Bout nez", OLIVE_FONCE, -0.47, 0.47, 0.14, 0.3, -1.0, -0.89)
			boite(m, "Tige", OLIVE, -0.6, 0.6, 0.52, 1.1, -0.44, 0.62)
			boite(m, "Genouillere", OLIVE_FONCE, -0.62, 0.62, 0.74, 0.98, -0.46, -0.2)
			boite(m, "Revers", OLIVE_FONCE, -0.64, 0.64, 1.06, 1.2, -0.48, 0.66)
			ouverture(m, 1.2, 0.5, -0.36, 0.54)
			boite(m, "Sangle", BRUN, -0.65, 0.65, 0.98, 1.04, -0.47, 0.65)
			deux(m, "Boucle", ARGENT, 0.64, 0.68, 0.94, 1.08, 0.1, 0.24)
			deux(m, "Pli", OLIVE_FONCE, 0.6, 0.61, 0.6, 0.63, -0.4, 0.58)
			-- Mouche de pêche accrochée au revers, devant
			boite(m, "Mouche corps", JAUNE, -0.05, 0.05, 1.02, 1.14, -0.56, -0.48)
			boite(m, "Mouche plume", ROUGE, -0.1, 0.1, 1.1, 1.16, -0.58, -0.5)
			boite(m, "Mouche hamecon", ARGENT, -0.015, 0.015, 0.96, 1.02, -0.54, -0.5)
		end,
	},
	{
		id = "SabotsNenuphar",
		numero = 23,
		nom = "Sabots nénuphar",
		-- Sabots nénuphar : semelle en feuille de nénuphar ronde à encoche, sabot rose pâle, col de pétales de lotus
		-- roses, étamines jaunes, gouttes d'eau sur la feuille
		construire = function(m)
			local FEUILLE, FEUILLE_FONCE = rgb("#3fae4a"), rgb("#2a8034")
			local ROSE_PALE, ROSE, ROSE_FONCE = rgb("#ffe0ec"), rgb("#ff8fc0"), rgb("#e0609a")
			local JAUNE, EAU = rgb("#ffd23a"), rgb("#8fd8ff")
			-- Feuille ronde par paliers, encoche vers l'arrière
			boite(m, "Feuille", FEUILLE, -0.72, 0.72, -0.08, 0.06, -0.8, 0.5)
			boite(m, "Feuille avant", FEUILLE, -0.56, 0.56, -0.08, 0.06, -1.02, -0.8)
			boite(m, "Feuille nez", FEUILLE, -0.32, 0.32, -0.08, 0.06, -1.12, -1.02)
			deux(m, "Feuille arriere", FEUILLE, 0.12, 0.56, -0.08, 0.06, 0.5, 0.74)
			deux(m, "Feuille bord", FEUILLE, 0.72, 0.78, -0.08, 0.06, -0.6, 0.3)
			boite(m, "Feuille dessous", FEUILLE_FONCE, -0.73, 0.73, -0.09, -0.05, -0.81, 0.51)
			for _, r in { -50, -20, 20, 50 } do
				local a = math.rad(r)
				bloc(
					m,
					"Nervure",
					FEUILLE_FONCE,
					V(0.03, 0.02, 0.5),
					V(math.sin(a) * 0.5, 0.065, -0.18 - math.cos(a) * 0.5 + 0.1),
					V(0, r, 0)
				)
			end
			-- Sabot
			boite(m, "Sabot", ROSE_PALE, -0.58, 0.58, 0.06, 0.5, -0.86, 0.52)
			boite(m, "Sabot bout", ROSE_PALE, -0.44, 0.44, 0.06, 0.44, -0.97, -0.86)
			boite(m, "Sabot talon", ROSE_PALE, -0.44, 0.44, 0.06, 0.4, 0.52, 0.6)
			boite(m, "Dessus", ROSE_PALE, -0.46, 0.46, 0.5, 0.58, -0.8, -0.3)
			-- Pétales de lotus autour du col, inclinés vers l'extérieur
			for i, p in { { 0.5, -0.1, 0 }, { 0.5, 0.28, 0 }, { -0.5, -0.1, 0 }, { -0.5, 0.28, 0 } } do
				local s = if p[1] > 0 then 1 else -1
				bloc(
					m,
					"Petale" .. i,
					if i % 2 == 1 then ROSE else ROSE_FONCE,
					V(0.06, 0.4, 0.3),
					V(p[1] + s * 0.08, 0.66, p[2]),
					V(0, 0, -s * 20)
				)
			end
			bloc(m, "Petale avant", ROSE, V(0.34, 0.4, 0.06), V(0, 0.72, -0.34), V(20, 0, 0))
			bloc(m, "Petale arriere", ROSE_FONCE, V(0.34, 0.4, 0.06), V(0, 0.66, 0.58), V(-20, 0, 0))
			-- Étamines sur le bout
			for i, x in { -0.16, 0, 0.16 } do
				boite(m, "Etamine" .. i, JAUNE, x - 0.04, x + 0.04, 0.44, 0.52, -0.9, -0.82)
			end
			-- Gouttes d'eau sur la feuille
			boite(m, "Goutte", EAU, 0.6, 0.68, 0.06, 0.12, -0.7, -0.62)
			boite(m, "Goutte", EAU, -0.66, -0.58, 0.06, 0.12, 0.2, 0.28)
			boite(m, "Goutte", EAU, 0.3, 0.36, 0.06, 0.1, 0.58, 0.64)
		end,
	},
	{
		id = "BottesCrocodile",
		numero = 24,
		nom = "Bottes crocodile",
		-- Bottes crocodile : bottes vertes à écailles en relief, bout en museau allongé avec narines, yeux jaunes
		-- et rangée de dents blanches, ventre crème sur les flancs, crête d'écailles à l'arrière de la tige
		construire = function(m)
			local VERT, VERT_FONCE, CREME = rgb("#3f8a3a"), rgb("#2a6428"), rgb("#ddd89a")
			local BLANC, JAUNE, NOIR = rgb("#ffffff"), rgb("#ffd23a"), rgb("#1e1e22")
			semelle(m, CREME, -0.08, 0.12)
			corps(m, VERT, 0.12, 0.5)
			boite(m, "Museau", VERT, -0.4, 0.4, 0.12, 0.36, -1.24, -1.0)
			boite(m, "Museau bout", VERT, -0.28, 0.28, 0.12, 0.32, -1.34, -1.24)
			boite(m, "Machoire", CREME, -0.41, 0.41, 0.08, 0.16, -1.25, -1.0)
			deux(m, "Narine", NOIR, 0.1, 0.18, 0.32, 0.34, -1.3, -1.24)
			-- Dents le long du museau
			for i, z in { -1.2, -1.1, -1.0, -0.9 } do
				deux(m, "Dent" .. i, BLANC, 0.4, 0.44, 0.16, 0.22, z, z + 0.05)
			end
			-- Yeux sur le dessus du bout
			deux(m, "Oeil", VERT_FONCE, 0.16, 0.34, 0.46, 0.58, -0.86, -0.7)
			deux(m, "Oeil jaune", JAUNE, 0.18, 0.32, 0.5, 0.6, -0.87, -0.74)
			deux(m, "Pupille", NOIR, 0.24, 0.26, 0.52, 0.605, -0.875, -0.78)
			boite(m, "Tige", VERT, -0.58, 0.58, 0.5, 1.04, -0.42, 0.62)
			deux(m, "Ventre", CREME, 0.58, 0.6, 0.18, 0.96, -0.3, 0.3)
			for i, y in { 0.34, 0.54, 0.74 } do
				deux(m, "Ventre trait" .. i, VERT_FONCE, 0.6, 0.61, y, y + 0.03, -0.3, 0.3)
			end
			-- Écailles en relief sur le dessus et la tige
			for i, z in { -0.76, -0.56 } do
				deux(m, "Ecaille" .. i, VERT_FONCE, 0.06, 0.24, 0.5, 0.56, z, z + 0.12)
			end
			for i, y in { 0.6, 0.8 } do
				boite(m, "Ecaille tige" .. i, VERT_FONCE, -0.2, 0.2, y, y + 0.12, -0.45, -0.42)
			end
			for i, y in { 0.56, 0.72, 0.88, 1.02 } do
				boite(m, "Crete" .. i, VERT_FONCE, -0.06, 0.06, y, y + 0.1, 0.62, 0.72)
			end
			boite(m, "Bord", VERT_FONCE, -0.6, 0.6, 1.02, 1.1, -0.44, 0.64)
			ouverture(m, 1.1, 0.48, -0.32, 0.52)
		end,
	},

	-- Zone 9, canyon -----------------------------------------------------------------------------------------
	{
		id = "ChaussuresRando",
		numero = 25,
		nom = "Chaussures de randonnée",
		-- Chaussures de randonnée : tige mi-haute sable et terre cuite, pare-pierres en caoutchouc, semelle brune
		-- crantée, lacets rouges sur œillets, col rembourré, boucle au talon, petite montagne sur le flanc
		construire = function(m)
			local SABLE, TERRE, TERRE_FONCE = rgb("#dcb57e"), rgb("#c8643a"), rgb("#8e4024")
			local CAOUTCHOUC, SEMELLE, ROUGE = rgb("#3a3a40"), rgb("#5a3a24"), rgb("#e0302a")
			local ARGENT, BLANC = rgb("#d9dde2"), rgb("#ffffff")
			semelle(m, SEMELLE, -0.1, 0.1)
			boite(m, "Semelle milieu", SABLE, -0.63, 0.63, 0.06, 0.12, -0.9, 0.65)
			for i, z in { -0.92, -0.62, -0.32, -0.02, 0.28 } do
				deux(m, "Cran" .. i, SEMELLE, 0.62, 0.66, -0.1, 0.02, z, z + 0.12)
			end
			corps(m, SABLE, 0.12, 0.5)
			boite(m, "Pare-pierres", CAOUTCHOUC, -0.61, 0.61, 0.12, 0.24, -0.89, -0.5)
			boite(m, "Pare-pierres nez", CAOUTCHOUC, -0.47, 0.47, 0.12, 0.3, -1.0, -0.89)
			boite(m, "Pare-pierres pointe", CAOUTCHOUC, -0.27, 0.27, 0.12, 0.3, -1.06, -0.99)
			deux(m, "Renfort", TERRE, 0.6, 0.61, 0.24, 0.46, -0.5, 0.3)
			boite(m, "Talon", TERRE, -0.61, 0.61, 0.12, 0.44, 0.36, 0.63)
			boite(m, "Tige", SABLE, -0.58, 0.58, 0.5, 0.82, -0.4, 0.6)
			boite(m, "Col", TERRE_FONCE, -0.6, 0.6, 0.78, 0.9, -0.42, 0.62)
			ouverture(m, 0.9, 0.48, -0.3, 0.5)
			boite(m, "Languette", TERRE, -0.22, 0.22, 0.5, 0.96, -0.52, -0.38)
			lacets(m, ROUGE, 0.5, -0.82, -0.56, 3)
			for i, y in { 0.56, 0.68, 0.8 } do
				deux(m, "Oeillet" .. i, ARGENT, 0.22, 0.3, y, y + 0.05, -0.45, -0.39)
				boite(m, "Lacet haut" .. i, ROUGE, -0.26, 0.26, y + 0.005, y + 0.045, -0.46, -0.42)
			end
			boite(m, "Boucle talon", ROUGE, -0.08, 0.08, 0.78, 1.0, 0.62, 0.68)
			-- Montagne sur le flanc
			deux(m, "Montagne", TERRE_FONCE, 0.61, 0.62, 0.28, 0.36, -0.36, -0.08)
			deux(m, "Montagne haut", TERRE_FONCE, 0.61, 0.62, 0.36, 0.42, -0.3, -0.14)
			deux(m, "Neige", BLANC, 0.62, 0.63, 0.4, 0.43, -0.25, -0.19)
		end,
	},
	{
		id = "Mocassins",
		numero = 26,
		nom = "Mocassins à franges",
		-- Mocassins à franges : cuir souple fauve sans talon, plateau cousu sur le dessus, rabat de cheville à
		-- franges sur les flancs, motif de perles turquoise, rouges et blanches
		construire = function(m)
			local FAUVE, FAUVE_FONCE, FAUVE_CLAIR = rgb("#c08a52"), rgb("#8e5e30"), rgb("#e2b47a")
			local TURQUOISE, ROUGE, BLANC = rgb("#22c9c0"), rgb("#d8283a"), rgb("#ffffff")
			boite(m, "Semelle", FAUVE_FONCE, -0.6, 0.6, -0.05, 0.06, -0.88, 0.62)
			boite(m, "Semelle bout", FAUVE_FONCE, -0.44, 0.44, -0.05, 0.06, -1.0, -0.88)
			boite(m, "Corps", FAUVE, -0.6, 0.6, 0.06, 0.46, -0.86, 0.6)
			boite(m, "Corps bout", FAUVE, -0.44, 0.44, 0.06, 0.4, -0.98, -0.86)
			-- Plateau cousu sur le dessus
			boite(m, "Plateau", FAUVE_CLAIR, -0.4, 0.4, 0.46, 0.52, -0.9, -0.3)
			for i, z in { -0.86, -0.7, -0.54, -0.38 } do
				deux(m, "Point" .. i, FAUVE_FONCE, 0.38, 0.42, 0.48, 0.54, z, z + 0.04)
			end
			boite(m, "Point bout", FAUVE_FONCE, -0.3, 0.3, 0.44, 0.48, -0.94, -0.9)
			-- Perles sur le plateau : losange turquoise, rouges et blanches
			bloc(m, "Perles", TURQUOISE, V(0.24, 0.04, 0.24), V(0, 0.54, -0.6), V(0, 45, 0))
			bloc(m, "Perles coeur", ROUGE, V(0.1, 0.05, 0.1), V(0, 0.56, -0.6), V(0, 45, 0))
			for i, z in { -0.82, -0.38 } do
				boite(m, "Perle" .. i, BLANC, -0.05, 0.05, 0.52, 0.56, z - 0.04, z + 0.04)
			end
			-- Col et rabat de cheville
			boite(m, "Col", FAUVE, -0.58, 0.58, 0.46, 0.7, -0.3, 0.6)
			ouverture(m, 0.7, 0.46, -0.18, 0.48)
			deux(m, "Rabat", FAUVE_CLAIR, 0.58, 0.62, 0.4, 0.74, -0.24, 0.5)
			-- Franges : lanières fines qui pendent du rabat
			for i = 0, 6 do
				local z = -0.2 + i * 0.11
				deux(m, "Frange" .. i, FAUVE_FONCE, 0.62, 0.65, 0.2, 0.42, z, z + 0.04)
			end
			deux(m, "Bande perles", TURQUOISE, 0.62, 0.63, 0.6, 0.66, -0.24, 0.5)
			for i, z in { -0.12, 0.12, 0.36 } do
				deux(m, "Perle flanc" .. i, ROUGE, 0.63, 0.64, 0.6, 0.66, z, z + 0.06)
			end
			boite(m, "Lacet cheville", FAUVE_FONCE, -0.6, 0.6, 0.66, 0.7, -0.32, -0.28)
			deux(m, "Lacet pendant", FAUVE_FONCE, 0.06, 0.1, 0.5, 0.7, -0.34, -0.3)
		end,
	},
	{
		id = "BottesCactus",
		numero = 27,
		nom = "Bottes cactus",
		-- Bottes cactus : bottes vertes à côtes, épines blanches, semelle en pot de terre cuite à bord clair, fleur
		-- rose en haut de la tige, bras de cactus sur chaque flanc
		construire = function(m)
			local VERT, VERT_FONCE, VERT_CLAIR = rgb("#4cae4a"), rgb("#2e7e32"), rgb("#7ed06a")
			local TERRE, TERRE_CLAIR, BLANC = rgb("#c8643a"), rgb("#e08a5a"), rgb("#ffffff")
			local ROSE, ROSE_FONCE, JAUNE = rgb("#ff5aa0"), rgb("#e0307a"), rgb("#ffd23a")
			semelle(m, TERRE, -0.1, 0.16)
			boite(m, "Bord du pot", TERRE_CLAIR, -0.64, 0.64, 0.1, 0.2, -0.92, 0.66)
			boite(m, "Bord du pot bout", TERRE_CLAIR, -0.5, 0.5, 0.1, 0.2, -1.04, -0.92)
			corps(m, VERT, 0.2, 0.52)
			boite(m, "Tige", VERT, -0.56, 0.56, 0.52, 1.0, -0.4, 0.6)
			boite(m, "Tige haut", VERT, -0.46, 0.46, 1.0, 1.08, -0.3, 0.5)
			ouverture(m, 1.08, 0.36, -0.04, 0.42)
			-- Côtes verticales plus foncées sur les flancs et devant
			for i, z in { -0.3, -0.05, 0.2, 0.45 } do
				deux(m, "Cote" .. i, VERT_FONCE, 0.56, 0.58, 0.22, 1.0, z, z + 0.05)
			end
			for i, x in { -0.3, 0.25 } do
				boite(m, "Cote devant" .. i, VERT_FONCE, x, x + 0.05, 0.52, 1.0, -0.42, -0.4)
			end
			boite(m, "Cote dessus", VERT_FONCE, -0.03, 0.03, 0.52, 0.54, -0.9, -0.4)
			-- Épines blanches le long des côtes
			for i, y in { 0.36, 0.62, 0.88 } do
				for _, z in { -0.28, 0.22 } do
					deux(m, "Epine" .. i, BLANC, 0.58, 0.66, y, y + 0.02, z, z + 0.02)
				end
			end
			for i, z in { -0.8, -0.6 } do
				deux(m, "Epine dessus" .. i, BLANC, 0.2, 0.22, 0.52, 0.6, z, z + 0.02)
			end
			-- Bras de cactus sur chaque flanc
			deux(m, "Bras", VERT, 0.56, 0.7, 0.58, 0.68, 0.0, 0.14)
			deux(m, "Bras haut", VERT, 0.6, 0.7, 0.68, 0.9, 0.0, 0.14)
			deux(m, "Bras bout", VERT_CLAIR, 0.6, 0.7, 0.9, 0.94, 0.0, 0.14)
			-- Fleur rose en haut de la tige, côté avant
			for i, r in { 0, 72, 144, 216, 288 } do
				local a = math.rad(r)
				bloc(
					m,
					"Petale" .. i,
					ROSE,
					V(0.14, 0.05, 0.14),
					V(math.sin(a) * 0.11, 1.1, -0.2 + math.cos(a) * 0.11),
					V(0, r + 45, 0)
				)
			end
			boite(m, "Coeur fleur", ROSE_FONCE, -0.06, 0.06, 1.08, 1.14, -0.26, -0.14)
			boite(m, "Pistil", JAUNE, -0.03, 0.03, 1.14, 1.18, -0.23, -0.17)
		end,
	},

	-- Zone 10, montagne --------------------------------------------------------------------------------------
	{
		id = "ChaussonsEscalade",
		numero = 28,
		nom = "Chaussons d'escalade",
		-- Chaussons d'escalade : chaussons serrés violets à bout pointu, gomme noire autour du bout et du talon,
		-- deux brides jaunes à scratch, anneau de talon, petite traînée de magnésie blanche
		construire = function(m)
			local VIOLET, VIOLET_FONCE, NOIR = rgb("#7a3aff"), rgb("#5424c8"), rgb("#202028")
			local JAUNE, JAUNE_FONCE, BLANC = rgb("#ffd23a"), rgb("#e0a81a"), rgb("#ffffff")
			boite(m, "Semelle", NOIR, -0.58, 0.58, -0.05, 0.06, -0.88, 0.62)
			boite(m, "Semelle bout", NOIR, -0.42, 0.42, -0.05, 0.06, -1.04, -0.88)
			boite(m, "Semelle pointe", NOIR, -0.22, 0.22, -0.05, 0.06, -1.14, -1.04)
			boite(m, "Corps", VIOLET, -0.56, 0.56, 0.06, 0.46, -0.86, 0.6)
			boite(m, "Corps bout", VIOLET, -0.4, 0.4, 0.06, 0.36, -1.02, -0.86)
			boite(m, "Corps pointe", VIOLET, -0.2, 0.2, 0.06, 0.26, -1.12, -1.02)
			-- Gomme : bande noire autour du bout et du talon
			boite(m, "Gomme bout", NOIR, -0.57, 0.57, 0.06, 0.2, -0.87, -0.62)
			boite(m, "Gomme nez", NOIR, -0.41, 0.41, 0.06, 0.3, -1.03, -0.87)
			boite(m, "Gomme pointe", NOIR, -0.21, 0.21, 0.06, 0.24, -1.13, -1.03)
			boite(m, "Gomme talon", NOIR, -0.57, 0.57, 0.06, 0.4, 0.36, 0.61)
			boite(m, "Col", VIOLET_FONCE, -0.56, 0.56, 0.46, 0.66, -0.2, 0.6)
			boite(m, "Bord col", NOIR, -0.57, 0.57, 0.62, 0.68, -0.22, 0.62)
			ouverture(m, 0.68, 0.45, -0.1, 0.5)
			boite(m, "Anneau talon", JAUNE, -0.08, 0.08, 0.6, 0.84, 0.6, 0.66)
			-- Brides à scratch
			for i, z in { -0.66, -0.34 } do
				boite(m, "Bride" .. i, JAUNE, -0.58, 0.58, 0.46, 0.54, z, z + 0.16)
				deux(m, "Bride flanc" .. i, JAUNE, 0.56, 0.58, 0.2, 0.54, z, z + 0.16)
				boite(m, "Scratch" .. i, JAUNE_FONCE, 0.1, 0.4, 0.54, 0.56, z + 0.02, z + 0.14)
			end
			deux(m, "Trait", VIOLET_FONCE, 0.56, 0.57, 0.26, 0.3, -0.2, 0.36)
			-- Magnésie
			boite(m, "Magnesie", BLANC, 0.2, 0.36, 0.3, 0.34, -1.02, -0.9)
			boite(m, "Magnesie", BLANC, -0.42, -0.3, 0.36, 0.38, 0.38, 0.5)
		end,
	},
	{
		id = "BottesAlpinisme",
		numero = 29,
		nom = "Bottes d'alpinisme",
		-- Bottes d'alpinisme : grosses bottes rouges à jonc noir, crampons d'argent sous la semelle (pointes vers
		-- le bas et deux pointes avant), sangles noires à boucle, lacets jaunes, guêtre noire en haut
		construire = function(m)
			local ROUGE, ROUGE_FONCE, NOIR = rgb("#e0302a"), rgb("#a01e1a"), rgb("#202028")
			local ARGENT, ARGENT_FONCE, JAUNE = rgb("#d9dde2"), rgb("#8e959e"), rgb("#ffd23a")
			semelle(m, NOIR, -0.06, 0.14)
			corps(m, ROUGE, 0.14, 0.52)
			boite(m, "Jonc", NOIR, -0.61, 0.61, 0.14, 0.26, -0.89, 0.63)
			boite(m, "Jonc nez", NOIR, -0.47, 0.47, 0.14, 0.3, -1.0, -0.89)
			boite(m, "Jonc pointe", NOIR, -0.27, 0.27, 0.14, 0.3, -1.06, -0.99)
			boite(m, "Tige", ROUGE, -0.58, 0.58, 0.52, 1.0, -0.42, 0.62)
			boite(m, "Renfort", ROUGE_FONCE, -0.59, 0.59, 0.52, 0.7, 0.3, 0.63)
			boite(m, "Guetre", NOIR, -0.6, 0.6, 0.96, 1.16, -0.44, 0.64)
			ouverture(m, 1.16, 0.48, -0.32, 0.52)
			boite(m, "Languette", ROUGE_FONCE, -0.22, 0.22, 0.52, 1.0, -0.48, -0.4)
			lacets(m, JAUNE, 0.52, -0.84, -0.52, 4)
			for i, y in { 0.6, 0.74, 0.88 } do
				boite(m, "Lacet haut" .. i, JAUNE, -0.26, 0.26, y, y + 0.04, -0.47, -0.43)
			end
			-- Crampons : cadre d'argent sous la semelle, pointes vers le bas, deux pointes avant
			boite(m, "Cadre crampon", ARGENT_FONCE, -0.5, 0.5, -0.1, -0.06, -0.94, 0.56)
			for i, z in { -0.86, -0.56, -0.26, 0.1, 0.42 } do
				deux(m, "Pointe" .. i, ARGENT, 0.36, 0.46, -0.24, -0.1, z, z + 0.08)
			end
			deux(m, "Pointe avant", ARGENT, 0.1, 0.2, -0.08, 0.0, -1.24, -0.98)
			-- Sangles du crampon
			boite(m, "Sangle avant", NOIR, -0.63, 0.63, 0.26, 0.32, -0.72, -0.6)
			deux(m, "Sangle avant flanc", NOIR, 0.61, 0.63, -0.06, 0.32, -0.72, -0.6)
			boite(m, "Sangle cheville", NOIR, -0.6, 0.6, 0.62, 0.68, -0.43, 0.63)
			deux(m, "Boucle", ARGENT, 0.6, 0.64, 0.58, 0.72, 0.1, 0.22)
		end,
	},
	{
		id = "BottesGlacier",
		numero = 30,
		nom = "Bottes de glacier",
		-- Bottes de glacier : bottes bleu glace en blocs de glace, semelle de neige, bord de neige bosselé en haut,
		-- cristaux lumineux (cœur en Neon) au bout, au talon et sur les flancs
		construire = function(m)
			local GLACE, GLACE_FONCE, GLACE_CLAIR = rgb("#8fd8ff"), rgb("#4aa8e8"), rgb("#d4f2ff")
			local NEIGE, CRISTAL, CYAN = rgb("#ffffff"), rgb("#bff0ff"), rgb("#3ae8ff")
			semelle(m, NEIGE, -0.08, 0.12)
			boite(m, "Semelle ombre", GLACE_CLAIR, -0.63, 0.63, -0.08, -0.02, -0.91, 0.65)
			corps(m, GLACE, 0.12, 0.52)
			boite(m, "Tige", GLACE, -0.58, 0.58, 0.52, 1.02, -0.42, 0.62)
			-- Joints entre les blocs de glace
			deux(m, "Joint", GLACE_FONCE, 0.6, 0.61, 0.32, 0.35, -0.86, 0.6)
			deux(m, "Joint", GLACE_FONCE, 0.58, 0.59, 0.72, 0.75, -0.4, 0.6)
			deux(m, "Joint vertical", GLACE_FONCE, 0.6, 0.61, 0.12, 0.32, -0.3, -0.27)
			deux(m, "Joint vertical", GLACE_FONCE, 0.58, 0.59, 0.52, 0.72, 0.2, 0.23)
			deux(m, "Reflet", GLACE_CLAIR, 0.6, 0.61, 0.38, 0.46, -0.7, -0.5)
			-- Bord de neige bosselé
			boite(m, "Neige", NEIGE, -0.62, 0.62, 1.0, 1.1, -0.46, 0.66)
			ouverture(m, 1.1, 0.48, -0.32, 0.52)
			boite(m, "Bosse", NEIGE, -0.4, 0.1, 1.1, 1.18, -0.46, -0.34)
			boite(m, "Bosse", NEIGE, 0.0, 0.46, 1.1, 1.16, 0.54, 0.66)
			deux(m, "Bosse flanc", NEIGE, 0.5, 0.62, 1.1, 1.17, -0.1, 0.3)
			boite(m, "Neige dessus", NEIGE, -0.3, 0.3, 0.48, 0.56, -0.92, -0.7)
			-- Cristaux : prisme pâle à cœur lumineux
			local function cristal(nom, x, y, z, h, rz)
				bloc(m, nom, CRISTAL, V(0.12, h, 0.12), V(x, y, z), V(0, 45, rz))
				local c = bloc(m, nom .. " coeur", CYAN, V(0.06, h * 0.7, 0.13), V(x, y, z), V(0, 45, rz))
				neon(c)
			end
			cristal("Cristal bout", 0.16, 0.6, -0.76, 0.3, -15)
			cristal("Cristal bout", -0.12, 0.58, -0.8, 0.22, 20)
			cristal("Cristal talon", 0.0, 0.5, 0.68, 0.32, 0)
			for _, s in { 1, -1 } do
				cristal("Cristal flanc", s * 0.62, 0.86, -0.02, 0.26, -s * 25)
				cristal("Cristal flanc", s * 0.63, 0.24, 0.3, 0.18, -s * 30)
			end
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
