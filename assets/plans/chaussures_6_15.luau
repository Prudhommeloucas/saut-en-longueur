--!nocheck
-- Modèles des chaussures, paires 6 à 15 de la note Chaussures (2026-12-02, P1, demande de KHALDI), dans le style
-- de la version 2 des paires 1 à 5 (`chaussures.luau`) : cubes simples à studs, bouts arrondis par paliers,
-- semelles en couches, détails en fines lamelles. La lave et les flammes sont en Neon.
--   6 Babouches dorées   7 Après-ski   8 Raquettes   9 Patins à glace   10 Semelles de basalte
--   11 Bottes de pompier   12 Bottes magma   13 Sabots nuage   14 Chaussons plume   15 Sandales ailées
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

local AJOUTER = true -- ajoutées au jeu le 2026-12-02, après accord de KHALDI
local VITRINE = true
local ORIGINE_VITRINE = Vector3.new(0, 300, 3000)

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

-- Plume ou plaque inclinée sur le flanc (x = ±x) : part de (y, z), longue de l, montant de « angle » degrés vers
-- l'arrière (+Z)
local function plumeFlanc(m, nom, couleur, x, y, z, l, angle, hauteur, epaisseur)
	local a = math.rad(angle)
	for _, s in { 1, -1 } do
		bloc(
			m,
			nom,
			couleur,
			V(epaisseur or 0.04, hauteur or 0.1, l),
			V(s * x, y + math.sin(a) * l / 2, z + math.cos(a) * l / 2),
			V(-angle, 0, 0)
		)
	end
end

local PAIRES = {
	{
		id = "Babouches",
		numero = 6,
		nom = "Babouches dorées",
		-- Babouches dorées : bout pointu relevé, talon rabattu, semelle de cuir, broderies rouges, pierres turquoise
		construire = function(m)
			local OR, OR_FONCE, CUIR = rgb("#ffc83a"), rgb("#e09a12"), rgb("#8a3a1a")
			local ROUGE, TURQUOISE = rgb("#d8283a"), rgb("#22c9c0")
			boite(m, "Semelle", CUIR, -0.6, 0.6, -0.05, 0.08, -0.85, 0.62)
			boite(m, "Semelle bout", CUIR, -0.42, 0.42, -0.05, 0.08, -1.05, -0.85)
			boite(m, "Semelle pointe", CUIR, -0.2, 0.2, -0.05, 0.08, -1.2, -1.05)
			boite(m, "Talon rabattu", OR_FONCE, -0.6, 0.6, 0.08, 0.16, 0.05, 0.62)
			boite(m, "Dessus", OR, -0.6, 0.6, 0.08, 0.5, -0.85, 0.08)
			boite(m, "Dessus bout", OR, -0.42, 0.42, 0.08, 0.44, -1.05, -0.85)
			boite(m, "Dessus pointe", OR, -0.2, 0.2, 0.08, 0.36, -1.2, -1.05)
			boite(m, "Dessus arrondi", OR, -0.46, 0.46, 0.5, 0.56, -0.78, 0.02)
			boite(m, "Bec", OR, -0.1, 0.1, 0.26, 0.48, -1.3, -1.16)
			boite(m, "Bec bout", OR_FONCE, -0.06, 0.06, 0.48, 0.56, -1.3, -1.22)
			boite(m, "Bord", ROUGE, -0.61, 0.61, 0.44, 0.58, 0.02, 0.12)
			-- Broderies et pierres
			deux(m, "Broderie", ROUGE, 0.6, 0.62, 0.26, 0.32, -0.82, 0.06)
			deux(m, "Broderie bout", ROUGE, 0.42, 0.44, 0.24, 0.3, -1.02, -0.86)
			deux(m, "Pierre flanc", TURQUOISE, 0.61, 0.64, 0.24, 0.34, -0.42, -0.32)
			bloc(m, "Losange", ROUGE, V(0.3, 0.04, 0.3), V(0, 0.575, -0.4), V(0, 45, 0))
			bloc(m, "Pierre", TURQUOISE, V(0.14, 0.06, 0.14), V(0, 0.6, -0.4), V(0, 45, 0))
			for i, z in { -0.7, -0.1 } do
				bloc(m, "Perle" .. i, TURQUOISE, V(0.08, 0.04, 0.08), V(0, 0.575, z))
			end
		end,
	},
	{
		id = "ApresSki",
		numero = 7,
		nom = "Après-ski",
		-- Après-ski : grosses bottes rembourrées turquoise, matelassage, semelle crantée, col de fourrure, laçage
		-- blanc à pompons rouges, flocon sur chaque flanc
		construire = function(m)
			local TURQ, TURQ_FONCE, BLANC = rgb("#3fd0e8"), rgb("#1f9fc0"), rgb("#ffffff")
			local GRIS, GRIS_CLAIR, ROUGE = rgb("#55606e"), rgb("#9aa6b4"), rgb("#ff4d5e")
			boite(m, "Semelle", GRIS, -0.7, 0.7, -0.08, 0.16, -0.95, 0.72)
			boite(m, "Semelle bout", GRIS, -0.56, 0.56, -0.08, 0.16, -1.06, -0.95)
			boite(m, "Rainure", GRIS_CLAIR, -0.71, 0.71, 0.02, 0.06, -0.95, 0.73)
			boite(m, "Rainure bout", GRIS_CLAIR, -0.57, 0.57, 0.02, 0.06, -1.07, -0.95)
			boite(m, "Corps", TURQ, -0.68, 0.68, 0.16, 0.62, -0.92, 0.7)
			boite(m, "Corps bout", TURQ, -0.54, 0.54, 0.16, 0.56, -1.03, -0.92)
			boite(m, "Dessus", TURQ, -0.56, 0.56, 0.62, 0.7, -0.86, -0.36)
			boite(m, "Bout renforce", TURQ_FONCE, -0.69, 0.69, 0.16, 0.32, -0.93, -0.6)
			boite(m, "Bout renforce nez", TURQ_FONCE, -0.55, 0.55, 0.16, 0.32, -1.04, -0.93)
			boite(m, "Tige", TURQ, -0.66, 0.66, 0.62, 1.02, -0.4, 0.68)
			for i, y in { 0.46, 0.74, 0.88 } do
				boite(m, "Matelassage" .. i, TURQ_FONCE, -0.69, 0.69, y - 0.015, y + 0.015, -0.41, 0.71)
			end
			boite(m, "Fourrure", BLANC, -0.72, 0.72, 1.0, 1.16, -0.46, 0.74)
			deux(m, "Touffe", BLANC, 0.4, 0.66, 1.16, 1.22, -0.36, -0.1)
			deux(m, "Touffe", BLANC, 0.3, 0.6, 1.16, 1.22, 0.3, 0.6)
			for i, y in { 0.7, 0.82, 0.94 } do
				boite(m, "Lacet" .. i, BLANC, -0.26, 0.26, y - 0.02, y + 0.02, -0.43, -0.4)
			end
			deux(m, "Pompon", ROUGE, 0.06, 0.18, 0.84, 0.98, -0.56, -0.46)
			-- Flocon : barres verticale et horizontale, deux diagonales
			deux(m, "Flocon", BLANC, 0.68, 0.7, 0.28, 0.52, -0.3, -0.26)
			deux(m, "Flocon", BLANC, 0.68, 0.7, 0.38, 0.42, -0.4, -0.16)
			for _, s in { 1, -1 } do
				for _, a in { 45, -45 } do
					bloc(m, "Flocon", BLANC, V(0.02, 0.24, 0.04), V(s * 0.69, 0.4, -0.28), V(a, 0, 0))
				end
			end
		end,
	},
	{
		id = "Raquettes",
		numero = 8,
		nom = "Raquettes",
		-- Raquettes : cadre de bois ovale à cordage, sous une chaussure de randonnée rouge tenue par des sangles
		construire = function(m)
			local BOIS, CORDE, NOIR, ARGENT = rgb("#b5793a"), rgb("#f2e6c8"), rgb("#26262c"), rgb("#d9dde2")
			local ROUGE, ROUGE_FONCE, JAUNE, SEMELLE = rgb("#d9442b"), rgb("#9e2c1c"), rgb("#ffcf3a"), rgb("#3a2a20")
			-- Cadre et cordage
			deux(m, "Cadre", BOIS, 0.62, 0.74, -0.03, 0.05, -1.15, 0.95)
			deux(m, "Cadre avant", BOIS, 0.38, 0.62, -0.03, 0.05, -1.35, -1.15)
			boite(m, "Cadre pointe", BOIS, -0.38, 0.38, -0.03, 0.05, -1.45, -1.35)
			deux(m, "Cadre arriere", BOIS, 0.3, 0.62, -0.03, 0.05, 0.95, 1.15)
			boite(m, "Cadre queue", BOIS, -0.3, 0.3, -0.03, 0.05, 1.15, 1.25)
			for i = 0, 10 do
				local z = -1.15 + i * 0.21
				boite(m, "Corde" .. i, CORDE, -0.62, 0.62, -0.01, 0.02, z - 0.015, z + 0.015)
			end
			deux(m, "Corde long", CORDE, 0.435, 0.465, -0.01, 0.02, -1.15, 0.95)
			deux(m, "Corde long", CORDE, 0.135, 0.165, -0.01, 0.02, -1.35, 1.15)
			-- Chaussure de randonnée
			boite(m, "Semelle", SEMELLE, -0.58, 0.58, 0.05, 0.14, -0.8, 0.6)
			boite(m, "Semelle bout", SEMELLE, -0.44, 0.44, 0.05, 0.14, -0.92, -0.8)
			boite(m, "Pied", ROUGE, -0.57, 0.57, 0.14, 0.5, -0.78, 0.6)
			boite(m, "Bout", ROUGE, -0.43, 0.43, 0.14, 0.44, -0.9, -0.78)
			boite(m, "Pare-pierres", ROUGE_FONCE, -0.58, 0.58, 0.14, 0.24, -0.79, 0.61)
			boite(m, "Pare-pierres bout", ROUGE_FONCE, -0.44, 0.44, 0.14, 0.24, -0.91, -0.79)
			boite(m, "Tige", ROUGE, -0.57, 0.57, 0.5, 0.9, -0.32, 0.6)
			boite(m, "Col", ROUGE_FONCE, -0.6, 0.6, 0.88, 0.98, -0.34, 0.62)
			boite(m, "Languette", ROUGE_FONCE, -0.24, 0.24, 0.5, 0.96, -0.36, -0.3)
			for i, y in { 0.6, 0.72, 0.84 } do
				boite(m, "Lacet" .. i, JAUNE, -0.28, 0.28, y - 0.02, y + 0.02, -0.38, -0.35)
			end
			-- Sangles et boucles
			boite(m, "Sangle", NOIR, -0.6, 0.6, 0.5, 0.55, -0.58, -0.46)
			deux(m, "Sangle cote", NOIR, 0.57, 0.62, 0.0, 0.5, -0.58, -0.46)
			deux(m, "Boucle", ARGENT, 0.62, 0.65, 0.22, 0.34, -0.6, -0.44)
			boite(m, "Sangle talon", NOIR, -0.6, 0.6, 0.2, 0.28, 0.6, 0.64)
			deux(m, "Sangle talon cote", NOIR, 0.57, 0.6, 0.2, 0.28, 0.2, 0.6)
		end,
	},
	{
		id = "Patins",
		numero = 9,
		nom = "Patins à glace",
		-- Patins à glace : bottine blanche montante, col et languette bleu clair, crochets d'argent, lacets bleus,
		-- flocon, lame d'argent à dents devant sur deux supports
		construire = function(m)
			local BLANC, BLEU, BLEU_FONCE = rgb("#f6f7fb"), rgb("#8fd3ff"), rgb("#3a8fd9")
			local ARGENT, GRIS = rgb("#dfe6ee"), rgb("#9aa4b2")
			-- Lame et supports
			boite(m, "Lame", ARGENT, -0.04, 0.04, -0.3, -0.14, -0.95, 0.7)
			boite(m, "Lame avant", ARGENT, -0.04, 0.04, -0.24, -0.08, -1.08, -0.95)
			boite(m, "Lame bec", ARGENT, -0.04, 0.04, -0.16, 0.0, -1.14, -1.06)
			for i, z in { -1.0, -0.92 } do
				boite(m, "Dent" .. i, ARGENT, -0.04, 0.04, -0.32, -0.24, z - 0.03, z + 0.03)
			end
			boite(m, "Support avant", GRIS, -0.14, 0.14, -0.14, -0.06, -0.78, -0.42)
			boite(m, "Talon", GRIS, -0.42, 0.42, -0.14, -0.06, 0.15, 0.56)
			boite(m, "Semelle", GRIS, -0.56, 0.56, -0.06, 0.04, -0.85, 0.58)
			boite(m, "Semelle bout", GRIS, -0.42, 0.42, -0.06, 0.04, -0.96, -0.85)
			-- Bottine
			boite(m, "Pied", BLANC, -0.56, 0.56, 0.04, 0.48, -0.82, 0.58)
			boite(m, "Bout", BLANC, -0.42, 0.42, 0.04, 0.42, -0.94, -0.82)
			boite(m, "Tige", BLANC, -0.58, 0.58, 0.48, 1.04, -0.34, 0.6)
			boite(m, "Col", BLEU, -0.6, 0.6, 1.02, 1.12, -0.36, 0.62)
			boite(m, "Languette", BLEU, -0.22, 0.22, 0.46, 1.18, -0.4, -0.32)
			for i, y in { 0.56, 0.68, 0.8, 0.92 } do
				boite(m, "Lacet" .. i, BLEU_FONCE, -0.3, 0.3, y - 0.02, y + 0.02, -0.42, -0.39)
				deux(m, "Crochet" .. i, ARGENT, 0.3, 0.38, y - 0.03, y + 0.03, -0.38, -0.32)
			end
			for i, z in { -0.62, -0.48 } do
				boite(m, "Lacet pied" .. i, BLEU_FONCE, -0.26, 0.26, 0.48, 0.51, z - 0.02, z + 0.02)
			end
			-- Flocon sur la tige
			deux(m, "Flocon", BLEU, 0.58, 0.6, 0.68, 0.84, 0.12, 0.16)
			deux(m, "Flocon", BLEU, 0.58, 0.6, 0.74, 0.78, 0.06, 0.22)
			for _, s in { 1, -1 } do
				for _, a in { 45, -45 } do
					bloc(m, "Flocon", BLEU, V(0.02, 0.16, 0.04), V(s * 0.59, 0.76, 0.14), V(a, 0, 0))
				end
			end
		end,
	},
	{
		id = "SemellesBasalte",
		numero = 10,
		nom = "Semelles de basalte",
		-- Semelles de basalte : sandale en pierre noire, semelle épaisse en colonnes de hauteurs variées, lave qui
		-- luit entre les colonnes, dessous et fissures des brides
		construire = function(m)
			local BASALTE, BASALTE_CLAIR, BASALTE_FONCE = rgb("#3b3b44"), rgb("#575763"), rgb("#24242a")
			local LAVE, LAVE_JAUNE = rgb("#ff6a1a"), rgb("#ffc23a")
			neon(boite(m, "Lave dessous", LAVE, -0.58, 0.58, -0.06, -0.02, -0.86, 0.6))
			boite(m, "Semelle", BASALTE, -0.6, 0.6, -0.02, 0.28, -0.9, 0.64)
			boite(m, "Semelle bout", BASALTE, -0.46, 0.46, -0.02, 0.26, -1.02, -0.9)
			neon(deux(m, "Lave flanc", LAVE, 0.6, 0.64, 0.0, 0.24, -0.92, 0.66))
			neon(boite(m, "Lave bout", LAVE, -0.3, 0.3, 0.02, 0.2, -1.03, -1.02))
			for i, c in
				{
					{ -0.82, 0.3 },
					{ -0.58, 0.34 },
					{ -0.34, 0.31 },
					{ -0.1, 0.36 },
					{ 0.14, 0.32 },
					{ 0.38, 0.35 },
					{ 0.56, 0.3 },
				}
			do
				deux(
					m,
					"Colonne" .. i,
					if i % 2 == 0 then BASALTE_CLAIR else BASALTE_FONCE,
					0.6,
					0.67,
					-0.02,
					c[2],
					c[1] - 0.1,
					c[1] + 0.1
				)
			end
			-- Brides en pierre
			boite(m, "Bride avant", BASALTE_CLAIR, -0.6, 0.6, 0.28, 0.54, -0.66, -0.38)
			boite(m, "Bride milieu", BASALTE, -0.6, 0.6, 0.28, 0.58, -0.12, 0.14)
			boite(m, "Talon", BASALTE_CLAIR, -0.6, 0.6, 0.28, 0.62, 0.42, 0.64)
			boite(m, "Talon bord", BASALTE_FONCE, -0.62, 0.62, 0.56, 0.64, 0.4, 0.66)
			-- Fissures de lave
			neon(boite(m, "Fissure", LAVE, -0.3, 0.12, 0.54, 0.56, -0.54, -0.5))
			neon(boite(m, "Fissure", LAVE, 0.08, 0.12, 0.54, 0.56, -0.62, -0.5))
			neon(boite(m, "Fissure", LAVE, -0.12, 0.34, 0.58, 0.6, -0.01, 0.03))
			neon(boite(m, "Fissure", LAVE, -0.12, -0.08, 0.58, 0.6, -0.1, 0.03))
			neon(deux(m, "Fissure", LAVE, 0.6, 0.62, 0.32, 0.5, -0.02, 0.02))
			neon(boite(m, "Braise", LAVE_JAUNE, -0.06, 0.06, 0.38, 0.48, -0.67, -0.66))
		end,
	},
	{
		id = "BottesPompier",
		numero = 11,
		nom = "Bottes de pompier",
		-- Bottes de pompier : caoutchouc noir, semelle rouge crantée, coque d'acier au bout, bandes jaunes
		-- réfléchissantes, tirants jaunes, écusson rouge à flamme
		construire = function(m)
			local NOIR, NOIR_CLAIR, JAUNE = rgb("#24242a"), rgb("#3a3a44"), rgb("#ffd21a")
			local ARGENT, ROUGE, ACIER = rgb("#e6ebf0"), rgb("#d62a1e"), rgb("#9aa3ad")
			boite(m, "Semelle", ROUGE, -0.64, 0.64, -0.06, 0.14, -0.92, 0.66)
			boite(m, "Semelle bout", ROUGE, -0.5, 0.5, -0.06, 0.14, -1.04, -0.92)
			for i, z in { -0.8, -0.5, -0.2, 0.15, 0.45 } do
				boite(m, "Cran" .. i, NOIR, -0.6, 0.6, -0.1, -0.06, z - 0.08, z + 0.08)
			end
			boite(m, "Pied", NOIR, -0.62, 0.62, 0.14, 0.52, -0.9, 0.64)
			boite(m, "Bout", NOIR, -0.48, 0.48, 0.14, 0.46, -1.02, -0.9)
			boite(m, "Coque", ACIER, -0.63, 0.63, 0.14, 0.34, -0.91, -0.66)
			boite(m, "Coque nez", ACIER, -0.49, 0.49, 0.14, 0.34, -1.03, -0.9)
			boite(m, "Tige", NOIR, -0.62, 0.62, 0.52, 1.12, -0.44, 0.64)
			boite(m, "Revers", NOIR_CLAIR, -0.64, 0.64, 1.08, 1.16, -0.46, 0.66)
			-- Bandes réfléchissantes : jaune, liseré argent au milieu
			for i, y in { 0.66, 0.96 } do
				boite(m, "Bande" .. i, JAUNE, -0.64, 0.64, y - 0.07, y + 0.07, -0.46, 0.66)
				boite(m, "Reflet" .. i, ARGENT, -0.65, 0.65, y - 0.025, y + 0.025, -0.47, 0.67)
			end
			boite(m, "Bande pied", JAUNE, -0.63, 0.63, 0.36, 0.42, -0.66, 0.65)
			deux(m, "Tirant", JAUNE, 0.62, 0.68, 1.0, 1.24, -0.06, 0.06)
			boite(m, "Ecusson", ROUGE, -0.12, 0.12, 0.75, 0.87, -0.47, -0.45)
			boite(m, "Flamme", JAUNE, -0.04, 0.04, 0.77, 0.85, -0.48, -0.47)
		end,
	},
	{
		id = "BottesMagma",
		numero = 12,
		nom = "Bottes magma",
		-- Bottes magma : roche sombre en plaques, semelle de lave, veines de lave qui luisent, flammes au col
		construire = function(m)
			local ROCHE, ROCHE_CLAIRE, ROCHE_FONCE = rgb("#2e2628"), rgb("#4a3c3c"), rgb("#1c1618")
			local LAVE, LAVE_JAUNE = rgb("#ff5a14"), rgb("#ffd03a")
			neon(boite(m, "Lave semelle", LAVE, -0.62, 0.62, -0.06, 0.02, -0.92, 0.64))
			neon(boite(m, "Lave semelle bout", LAVE, -0.48, 0.48, -0.06, 0.02, -1.04, -0.92))
			boite(m, "Semelle", ROCHE_FONCE, -0.64, 0.64, 0.02, 0.14, -0.94, 0.66)
			boite(m, "Semelle bout", ROCHE_FONCE, -0.5, 0.5, 0.02, 0.14, -1.06, -0.94)
			boite(m, "Pied", ROCHE, -0.62, 0.62, 0.14, 0.52, -0.9, 0.64)
			boite(m, "Bout", ROCHE, -0.48, 0.48, 0.14, 0.46, -1.02, -0.9)
			boite(m, "Bout pointe", ROCHE_CLAIRE, -0.3, 0.3, 0.14, 0.38, -1.1, -1.02)
			boite(m, "Tige", ROCHE, -0.62, 0.62, 0.52, 1.0, -0.44, 0.64)
			boite(m, "Col", ROCHE_FONCE, -0.64, 0.64, 0.96, 1.02, -0.46, 0.66)
			-- Plaques de roche en relief
			deux(m, "Plaque", ROCHE_CLAIRE, 0.62, 0.66, 0.2, 0.44, -0.7, -0.3)
			deux(m, "Plaque", ROCHE_CLAIRE, 0.62, 0.66, 0.6, 0.9, 0.1, 0.5)
			boite(m, "Plaque devant", ROCHE_CLAIRE, -0.3, 0.3, 0.6, 0.86, -0.48, -0.44)
			-- Veines de lave
			neon(trait(m, "Veine", LAVE, 0.67, -0.86, 0.18, -0.5, 0.5, 0.05, 0.02))
			neon(trait(m, "Veine", LAVE, 0.67, -0.5, 0.5, -0.1, 0.3, 0.05, 0.02))
			neon(trait(m, "Veine", LAVE, 0.67, -0.1, 0.3, 0.2, 0.92, 0.05, 0.02))
			neon(trait(m, "Veine", LAVE, 0.67, 0.2, 0.62, 0.6, 0.4, 0.05, 0.02))
			neon(boite(m, "Veine devant", LAVE, -0.03, 0.03, 0.52, 0.96, -0.5, -0.48))
			neon(boite(m, "Veine bout", LAVE, -0.2, 0.2, 0.46, 0.48, -0.97, -0.93))
			-- Flammes au col : orange, cœur jaune qui dépasse
			local function flamme(x0, x1, z0, z1, h)
				neon(boite(m, "Flamme", LAVE, x0, x1, 1.02, h, z0, z1))
				neon(boite(m, "Flamme coeur", LAVE_JAUNE, x0 + 0.05, x1 - 0.05, 1.02, h + 0.03, z0 + 0.04, z1 - 0.04))
			end
			flamme(-0.2, 0.2, -0.46, -0.3, 1.2)
			flamme(0.4, 0.64, -0.24, 0.08, 1.16)
			flamme(-0.64, -0.4, -0.24, 0.08, 1.16)
			flamme(0.38, 0.64, 0.22, 0.5, 1.1)
			flamme(-0.64, -0.38, 0.22, 0.5, 1.1)
			flamme(-0.22, 0.22, 0.48, 0.66, 1.18)
		end,
	},
	{
		id = "SabotsNuage",
		numero = 13,
		nom = "Sabots nuage",
		-- Sabots nuage : semelle épaisse bleu ciel, dessus en nuage de bosses blanches, talon ouvert, petit
		-- arc-en-ciel sur chaque flanc de la semelle
		construire = function(m)
			local BLANC, NUAGE, OMBRE = rgb("#ffffff"), rgb("#eef4ff"), rgb("#cfdcf2")
			local CIEL, CIEL_FONCE = rgb("#9fd8ff"), rgb("#5fb4f0")
			boite(m, "Semelle", CIEL, -0.6, 0.6, -0.05, 0.22, -0.88, 0.62)
			boite(m, "Semelle bout", CIEL, -0.46, 0.46, -0.05, 0.2, -1.0, -0.88)
			boite(m, "Semelle talon", CIEL, -0.46, 0.46, -0.05, 0.22, 0.62, 0.7)
			boite(m, "Filet", CIEL_FONCE, -0.61, 0.61, 0.0, 0.04, -0.88, 0.63)
			boite(m, "Filet bout", CIEL_FONCE, -0.47, 0.47, 0.0, 0.04, -1.01, -0.88)
			-- Dessus en nuage, fermé devant, ouvert derrière
			boite(m, "Dessus", BLANC, -0.6, 0.6, 0.22, 0.54, -0.86, 0.06)
			boite(m, "Dessus bout", BLANC, -0.46, 0.46, 0.2, 0.48, -0.98, -0.86)
			boite(m, "Bosse", NUAGE, -0.4, 0.06, 0.54, 0.72, -0.8, -0.44)
			boite(m, "Bosse", BLANC, -0.1, 0.42, 0.54, 0.66, -0.58, -0.2)
			boite(m, "Bosse", NUAGE, -0.5, -0.14, 0.54, 0.62, -0.3, 0.02)
			deux(m, "Bosse flanc", NUAGE, 0.6, 0.72, 0.26, 0.5, -0.8, -0.5)
			deux(m, "Bosse flanc", BLANC, 0.6, 0.7, 0.32, 0.58, -0.42, -0.1)
			deux(m, "Bosse flanc", NUAGE, 0.58, 0.66, 0.24, 0.42, -0.08, 0.12)
			boite(m, "Bosse bout", NUAGE, -0.3, 0.3, 0.26, 0.46, -1.06, -0.98)
			deux(m, "Ombre", OMBRE, 0.6, 0.73, 0.22, 0.27, -0.82, -0.48)
			boite(m, "Talon", NUAGE, -0.58, 0.58, 0.22, 0.36, 0.44, 0.66)
			-- Arc-en-ciel sur la semelle
			deux(m, "Arc rouge", rgb("#ff5d6c"), 0.6, 0.62, 0.16, 0.2, 0.0, 0.5)
			deux(m, "Arc jaune", rgb("#ffd23f"), 0.6, 0.62, 0.12, 0.16, 0.04, 0.46)
			deux(m, "Arc vert", rgb("#5be07a"), 0.6, 0.62, 0.08, 0.12, 0.08, 0.42)
		end,
	},
	{
		id = "ChaussonsPlume",
		numero = 14,
		nom = "Chaussons plume",
		-- Chaussons plume : chaussons ronds lilas, col de plumes blanches, roses et bleu ciel tout autour, grande
		-- plume blanche au talon, bijou doré sur le dessus
		construire = function(m)
			local LILAS, LILAS_FONCE, CREME = rgb("#c9b3ff"), rgb("#9d82f0"), rgb("#fff1d6")
			local BLANC, ROSE, CIEL, OR = rgb("#ffffff"), rgb("#ffb3d9"), rgb("#a8dcff"), rgb("#ffd25a")
			boite(m, "Semelle", CREME, -0.62, 0.62, -0.05, 0.12, -0.9, 0.6)
			boite(m, "Semelle bout", CREME, -0.48, 0.48, -0.05, 0.12, -1.0, -0.9)
			boite(m, "Semelle talon", CREME, -0.48, 0.48, -0.05, 0.12, 0.6, 0.68)
			boite(m, "Corps", LILAS, -0.6, 0.6, 0.12, 0.5, -0.88, 0.58)
			boite(m, "Corps bout", LILAS, -0.46, 0.46, 0.12, 0.46, -0.98, -0.88)
			boite(m, "Corps talon", LILAS, -0.46, 0.46, 0.12, 0.46, 0.58, 0.66)
			boite(m, "Dessus", LILAS, -0.48, 0.48, 0.5, 0.6, -0.8, -0.2)
			boite(m, "Col", LILAS_FONCE, -0.64, 0.64, 0.5, 0.62, -0.2, 0.64)
			bloc(m, "Bijou", OR, V(0.16, 0.05, 0.16), V(0, 0.625, -0.5), V(0, 45, 0))
			bloc(m, "Bijou coeur", ROSE, V(0.08, 0.05, 0.08), V(0, 0.65, -0.5), V(0, 45, 0))
			-- Plumes du col : sur les flancs, couchées vers l'extérieur ; derrière, vers l'arrière
			local couleurs = { BLANC, ROSE, CIEL, BLANC }
			for i, z in { -0.12, 0.12, 0.36 } do
				for _, s in { 1, -1 } do
					bloc(m, "Plume", couleurs[i], V(0.42, 0.04, 0.17), V(s * 0.66, 0.7, z), V(0, 0, 35 * s))
				end
			end
			for i, x in { -0.3, 0, 0.3 } do
				bloc(m, "Plume", couleurs[i + 1], V(0.17, 0.04, 0.42), V(x, 0.7, 0.8), V(-35, 0, 0))
			end
			-- Grande plume au talon, penchée en arrière, nervure dorée
			bloc(m, "Grande plume", BLANC, V(0.06, 0.5, 0.22), V(0, 0.9, 0.7), V(20, 0, 0))
			bloc(
				m,
				"Grande plume bout",
				ROSE,
				V(0.06, 0.08, 0.14),
				V(0, 0.9 + 0.29 * math.cos(math.rad(20)), 0.7 + 0.29 * math.sin(math.rad(20))),
				V(20, 0, 0)
			)
			for _, s in { 1, -1 } do
				bloc(m, "Nervure", OR, V(0.01, 0.5, 0.03), V(s * 0.035, 0.9, 0.7), V(20, 0, 0))
			end
		end,
	},
	{
		id = "SandalesAilees",
		numero = 15,
		nom = "Sandales ailées",
		-- Sandales ailées : sandales blanches à brides dorées montant à la cheville (spartiates), une aile blanche
		-- de quatre plumes sur chaque flanc, pierre bleu ciel sur la bride des orteils
		construire = function(m)
			local BLANC, OR, OR_FONCE = rgb("#fbf8f0"), rgb("#ffc83a"), rgb("#d99a1e")
			local AILE, AILE_OMBRE, CIEL = rgb("#ffffff"), rgb("#dfe8f5"), rgb("#8fd3ff")
			boite(m, "Dessous", OR_FONCE, -0.6, 0.6, -0.06, 0.04, -0.66, 0.58)
			boite(m, "Dessous bout", OR_FONCE, -0.46, 0.46, -0.06, 0.04, -0.76, -0.66)
			boite(m, "Semelle", BLANC, -0.58, 0.58, 0.04, 0.18, -0.64, 0.56)
			boite(m, "Semelle bout", BLANC, -0.44, 0.44, 0.04, 0.18, -0.74, -0.64)
			boite(m, "Bord", OR, -0.6, 0.6, 0.18, 0.22, -0.66, 0.58)
			boite(m, "Bord bout", OR, -0.46, 0.46, 0.18, 0.22, -0.76, -0.66)
			-- Brides
			boite(m, "Bride orteils", OR, -0.57, 0.57, 0.22, 0.4, -0.5, -0.32)
			boite(m, "Pierre", CIEL, -0.07, 0.07, 0.26, 0.38, -0.52, -0.5)
			boite(m, "Bride milieu", OR, -0.57, 0.57, 0.22, 0.44, -0.08, 0.08)
			boite(m, "Contrefort", OR, -0.57, 0.57, 0.22, 0.5, 0.44, 0.58)
			for i, y in { 0.56, 0.74, 0.92 } do
				boite(m, "Lien" .. i, OR, -0.56, 0.56, y - 0.04, y + 0.04, -0.32, 0.54)
			end
			boite(m, "Montant devant", OR_FONCE, -0.06, 0.06, 0.4, 0.96, -0.34, -0.3)
			boite(m, "Montant derriere", OR_FONCE, -0.06, 0.06, 0.22, 0.96, 0.52, 0.56)
			deux(m, "Montant cote", OR_FONCE, 0.54, 0.58, 0.22, 0.6, 0.06, 0.18)
			-- Ailes : attache dorée, quatre plumes de plus en plus courtes et basses
			deux(m, "Attache", OR, 0.56, 0.64, 0.68, 0.9, 0.06, 0.26)
			for i, p in { { 0.62, 35 }, { 0.52, 22 }, { 0.42, 10 }, { 0.32, -2 } } do
				plumeFlanc(
					m,
					"Plume" .. i,
					if i % 2 == 1 then AILE else AILE_OMBRE,
					0.62 + i * 0.012,
					0.86 - i * 0.07,
					0.16,
					p[1],
					p[2]
				)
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
