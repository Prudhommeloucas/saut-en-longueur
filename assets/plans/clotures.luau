--!nocheck
-- Clôtures des enclos : cinq styles sur un seul modèle simple, comme la clôture de bois des captures
-- (inspiration/Capture d'écran 2026-12-01 172346.png) : poteaux carrés et deux lisses horizontales, sans barreaux.
-- La rareté ne change que les couleurs, les matériaux et le chapeau des poteaux :
--   1 Bois    : poteaux et lisses en bois, rien de plus ;
--   2 Fer     : gris acier, petit chapeau plus sombre ;
--   3 Or      : doré, chapeau clair et quelques paillettes ;
--   4 Diamant : poteaux blanc nacré, lisses en cristal bleu, chapeau en diamant lumineux et paillettes ;
--   5 Rubis   : poteaux grenat, lisses en cristal rouge, chapeau d'or et rubis lumineux, paillettes.
-- Dix-neuf styles de plus pour les niveaux d'enclos 8 à 26 (T-409, 2026-12-15), d'Émeraude à Infini, sur le même
-- modèle. Ils ajoutent, selon le style : un filet lumineux en Neon sur chaque lisse (filet, filet2 pour la lisse du
-- haut), une autre couleur pour la lisse du haut (lisse2), des lisses en bandes de couleurs (bandes), une gemme en
-- étoile (double) ou en perle (boule), et des paillettes le long des lisses (eclatsLisse).
-- Toute Part nommée « Lisse » s'allonge quand une travée est resserrée (src/server/Clotures.luau) : les bandes et
-- les filets s'appellent donc aussi « Lisse ».
-- Studs sur toutes les faces (Direction artistique). Poteaux et lisses bloquent le joueur ; les chapeaux non.
-- Pas de PointLight : les gemmes brillent par leur cœur en Neon (rien de plus à calculer).
-- Cristal en Plastic un peu transparent, pas en Glass : le matériau Glass n'affiche pas les studs.
--
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace tout. Construit :
--   - ServerStorage.Clotures.<Style> (attribut Niveau) : Models « Poteau » (pivot au sol, au centre)
--     et « Travee » (8 de long, pivot au sol au centre du poteau de départ, le long de +X, sans poteaux) ;
--   - Workspace.VitrineClotures : un petit enclos de chaque style, loin de la map. La supprimer après usage.
-- Pour poser une clôture ensuite : _G.Clotures.construire("Or", { a, b, c, ... }, parent) suit la ligne brisée
-- (Vector3 au sol), un poteau à chaque point et tous les 8 studs au plus. En jeu, c'est src/server/Clotures.luau
-- qui pose la clôture de chaque enclos selon son niveau, à partir de ServerStorage.Clotures (T-305).

local ServerStorage = game:GetService("ServerStorage")

local C = {}
_G.Clotures = C

local HAUT_POTEAU = 4.4 -- la clôture actuelle des enclos fait 4 de haut
local POTEAU = 1 -- section du poteau
local PAS = 8 -- longueur maximale d'une travée
local LISSES = { 1.2, 2.9 } -- bas de chaque lisse
local LISSE_H, LISSE_E = 0.8, 0.4 -- hauteur et épaisseur d'une lisse
local ETINCELLE = "rbxasset://textures/particles/sparkles_main.dds"

C.styles = {
	{ nom = "Bois", niveau = 1, poteau = "#B88A4A", lisse = "#C59C59" },
	{ nom = "Fer", niveau = 2, poteau = "#6E747C", lisse = "#8A9098", chapeau = "#50555C" },
	{ nom = "Or", niveau = 3, poteau = "#F0AE00", lisse = "#FFC21A", chapeau = "#FFF0A0", eclat = "#FFE680" },
	{
		nom = "Diamant",
		niveau = 4,
		poteau = "#E8F3F8",
		lisse = "#7DE6FF",
		verre = true,
		chapeau = "#A8C4D4",
		gemme = "#8EF1FF",
		eclat = "#C8FAFF",
	},
	{
		nom = "Rubis",
		niveau = 5,
		poteau = "#5A1A2E",
		lisse = "#E3164B",
		verre = true,
		chapeau = "#F5C232",
		gemme = "#FF2A55",
		eclat = "#FF6A88",
	},
	-- T-409 : niveaux d'enclos 8 à 26
	{
		nom = "Emeraude",
		niveau = 6,
		poteau = "#0F5A3A",
		lisse = "#1ED67A",
		verre = true,
		chapeau = "#F5C232",
		gemme = "#2BFF8A",
		eclat = "#9CFFC8",
	},
	{
		nom = "Saphir",
		niveau = 7,
		poteau = "#16245E",
		lisse = "#2F6BFF",
		verre = true,
		chapeau = "#D8DEE8",
		gemme = "#3D7BFF",
		eclat = "#A9C4FF",
	},
	{
		nom = "Amethyste",
		niveau = 8,
		poteau = "#3A1A5C",
		lisse = "#A050FF",
		verre = true,
		chapeau = "#F5C232",
		gemme = "#B266FF",
		eclat = "#E0C2FF",
	},
	{
		nom = "Obsidienne",
		niveau = 9,
		poteau = "#15121C",
		lisse = "#2B2633",
		filet = "#9B5CFF",
		chapeau = "#3A3445",
		gemme = "#7A3CFF",
		eclat = "#B58CFF",
	},
	{
		nom = "Platine",
		niveau = 10,
		poteau = "#D9DDE3",
		lisse = "#EEF1F5",
		lisse2 = "#C9D0DA",
		chapeau = "#B8C0CA",
		gemme = "#FFFFFF",
		double = true,
		eclat = "#FFFFFF",
	},
	{
		nom = "Lave",
		niveau = 11,
		poteau = "#2A1A14",
		lisse = "#FF5A00",
		filet = "#FFC400",
		chapeau = "#3A2A22",
		gemme = "#FF7A1A",
		eclat = "#FFB347",
		eclatsLisse = 0.25,
	},
	{
		nom = "ArcEnCiel",
		niveau = 12,
		poteau = "#FFFFFF",
		lisse = "#FF3B3B",
		bandes = { "#FF3B3B", "#FF9A1F", "#FFE11F", "#3BD94A", "#2FA8FF", "#9B5CFF" },
		chapeau = "#FFFFFF",
		gemme = "#FF66CC",
		eclat = { "#FF3B3B", "#FFE11F", "#2FA8FF", "#9B5CFF" },
	},
	{
		nom = "Cosmique",
		niveau = 13,
		poteau = "#1B1040",
		lisse = "#6A3CFF",
		verre = true,
		filet = "#FF4FD8",
		chapeau = "#2A1A5E",
		gemme = "#FF4FD8",
		eclat = "#C79BFF",
		eclatsLisse = 0.25,
	},
	{
		nom = "Galaxie",
		niveau = 14,
		poteau = "#0B0B2A",
		lisse = "#3A1C8C",
		bandes = { "#3A1C8C", "#1F3FA8", "#7A2CA8" },
		verre = true,
		filet = "#FFFFFF",
		chapeau = "#F5C232",
		gemme = "#9A7CFF",
		double = true,
		eclat = { "#FFFFFF", "#C79BFF" },
		eclatsLisse = 0.3,
	},
	{
		nom = "Glace",
		niveau = 15,
		poteau = "#BFE9FF",
		lisse = "#8FE3FF",
		verre = true,
		chapeau = "#FFFFFF",
		gemme = "#C8F6FF",
		double = true,
		eclat = "#E6FBFF",
		eclatsLisse = 0.3,
	},
	{
		nom = "Corail",
		niveau = 16,
		poteau = "#FF7F6A",
		lisse = "#FFB2A0",
		lisse2 = "#FF5C7A",
		chapeau = "#FFE6D6",
		gemme = "#FFF4EC",
		boule = true,
		eclat = "#FFD0D8",
	},
	{
		nom = "Ambre",
		niveau = 17,
		poteau = "#7A3E0A",
		lisse = "#FFA51F",
		verre = true,
		filet = "#FFE08A",
		chapeau = "#F5C232",
		gemme = "#FFB23D",
		eclat = "#FFD58A",
	},
	{
		nom = "Topaze",
		niveau = 18,
		poteau = "#5A3A10",
		lisse = "#FFD21F",
		verre = true,
		filet = "#FFF7C2",
		chapeau = "#FFFFFF",
		gemme = "#FFE14D",
		double = true,
		eclat = "#FFF3A6",
	},
	{
		nom = "Perle",
		niveau = 19,
		poteau = "#F4EEE6",
		lisse = "#FFFFFF",
		lisse2 = "#EADCF2",
		chapeau = "#E8D9C8",
		gemme = "#FFF8F0",
		boule = true,
		eclat = { "#FFFFFF", "#F5D6FF" },
		eclatsLisse = 0.2,
	},
	{
		nom = "Onyx",
		niveau = 20,
		poteau = "#0A0A0A",
		lisse = "#1C1C1C",
		filet = "#F5C232",
		chapeau = "#F5C232",
		gemme = "#F5C232",
		double = true,
		eclat = "#FFE680",
	},
	{
		nom = "Neon",
		niveau = 21,
		poteau = "#111122",
		lisse = "#1A1A33",
		filet = "#00FFC8",
		filet2 = "#FF2BD6",
		chapeau = "#222244",
		gemme = "#00FFC8",
		double = true,
		eclat = { "#00FFC8", "#FF2BD6" },
		eclatsLisse = 0.3,
	},
	{
		nom = "Aurore",
		niveau = 22,
		poteau = "#0E2A3A",
		lisse = "#2BFFB0",
		bandes = { "#2BFFB0", "#2BD9FF", "#9B5CFF", "#FF4FD8" },
		verre = true,
		filet = "#E6FFF8",
		chapeau = "#FFFFFF",
		gemme = "#7CFFD9",
		double = true,
		eclat = { "#2BFFB0", "#9B5CFF", "#FF4FD8" },
		eclatsLisse = 0.35,
	},
	{
		nom = "Stellaire",
		niveau = 23,
		poteau = "#0C0C24",
		lisse = "#2A2A80",
		verre = true,
		filet = "#FFF3A6",
		chapeau = "#F5C232",
		gemme = "#FFF3A6",
		double = true,
		eclat = { "#FFFFFF", "#FFF3A6" },
		eclatsLisse = 0.45,
	},
	{
		nom = "Infini",
		niveau = 24,
		poteau = "#FFFFFF",
		lisse = "#FF9AA8",
		bandes = { "#FF9AA8", "#FFD39A", "#FFF59A", "#A8FFB0", "#9AD8FF", "#C9A8FF" },
		verre = true,
		filet = "#FFFFFF",
		chapeau = "#F5C232",
		gemme = "#FFFFFF",
		double = true,
		eclat = { "#FF9AA8", "#FFF59A", "#9AD8FF", "#C9A8FF" },
		eclatsLisse = 0.5,
	},
}
C.parNom = {}
for _, s in C.styles do
	C.parNom[s.nom] = s
end

local BLANC = Color3.new(1, 1, 1)
local function hex(c)
	return typeof(c) == "Color3" and c or Color3.fromHex(c)
end

-- Cube posé par le centre de son BAS (x, y, z) dans le repère base. o : nom, mat, transp, solide, rot (degrés)
local function cube(m, base, sx, sy, sz, x, y, z, couleur, o)
	o = o or {}
	local cf = base * CFrame.new(x, y + sy / 2, z)
	if o.rot then
		cf = cf * CFrame.Angles(math.rad(o.rot[1]), math.rad(o.rot[2]), math.rad(o.rot[3]))
	end
	local p = Instance.new("Part")
	p.Name = o.nom or "Bloc"
	p.Anchored = true
	p.CanCollide = o.solide == true
	p.CanQuery = o.solide == true
	p.CanTouch = false
	p.Size = Vector3.new(sx, sy, sz)
	p.CFrame = cf
	p.Color = hex(couleur)
	p.Material = o.mat or Enum.Material.Plastic
	p.Transparency = o.transp or 0
	p.TopSurface = Enum.SurfaceType.Studs
	p.FrontSurface = Enum.SurfaceType.Studs
	p.BackSurface = Enum.SurfaceType.Studs
	p.LeftSurface = Enum.SurfaceType.Studs
	p.RightSurface = Enum.SurfaceType.Studs
	p.BottomSurface = Enum.SurfaceType.Inlet
	if o.ombre == false then
		p.CastShadow = false
	end
	p.Parent = m
	return p
end

-- Quelques paillettes autour d'une Part
local function eclats(p, couleur, debit)
	local e = Instance.new("ParticleEmitter")
	e.Name = "Eclats"
	e.Texture = ETINCELLE
	if type(couleur) == "table" then
		local k = {}
		for i, c in couleur do
			table.insert(k, ColorSequenceKeypoint.new((i - 1) / math.max(1, #couleur - 1), hex(c)))
		end
		if #k == 1 then
			table.insert(k, ColorSequenceKeypoint.new(1, k[1].Value))
		end
		e.Color = ColorSequence.new(k)
	else
		e.Color = ColorSequence.new(hex(couleur))
	end
	e.LightEmission = 1
	e.LightInfluence = 0
	e.Rate = debit
	e.Lifetime = NumberRange.new(0.8, 1.4)
	e.Speed = NumberRange.new(0.3, 0.8)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.3, 0.45),
		NumberSequenceKeypoint.new(1, 0),
	})
	e.Rotation = NumberRange.new(0, 360)
	e.Parent = p
end

---------------------------------------------------------------- Poteau
-- base : CFrame au sol, au centre du poteau, X le long de la clôture
function C.poteau(m, s, base)
	cube(m, base, POTEAU, HAUT_POTEAU, POTEAU, 0, 0, 0, s.poteau, { nom = "Poteau", solide = true })
	if not s.chapeau then
		return
	end
	local chapeau = cube(m, base, POTEAU + 0.3, 0.3, POTEAU + 0.3, 0, HAUT_POTEAU, 0, s.chapeau, { nom = "Chapeau" })
	if not s.gemme then
		if s.eclat then
			eclats(chapeau, s.eclat, 0.6)
		end
		return
	end
	local centre = base * CFrame.new(0, HAUT_POTEAU + 0.3 + 0.65, 0)
	local coeurCouleur = hex(s.gemme):Lerp(BLANC, 0.3)
	local g
	if s.boule then
		-- Perle posée sur le chapeau
		g = cube(m, CFrame.new(), 0.9, 0.9, 0.9, 0, 0, 0, s.gemme, { nom = "Gemme" })
		g.Shape = Enum.PartType.Ball
		g.CFrame = base * CFrame.new(0, HAUT_POTEAU + 0.3 + 0.45, 0)
	else
		-- Gemme posée sur une pointe, cœur en Neon ; « double » : une seconde gemme tournée, en étoile
		local cf = centre * CFrame.Angles(math.rad(45), 0, math.rad(35.264))
		g = cube(m, CFrame.new(), 0.75, 0.75, 0.75, 0, 0, 0, s.gemme, { nom = "Gemme", transp = 0.2 })
		g.CFrame = cf
		if s.double then
			local g2 = cube(m, CFrame.new(), 0.75, 0.75, 0.75, 0, 0, 0, s.gemme, { nom = "Gemme", transp = 0.2 })
			g2.CFrame = centre * CFrame.Angles(0, math.rad(45), 0) * CFrame.Angles(math.rad(45), 0, math.rad(35.264))
		end
		local coeur = cube(m, CFrame.new(), 0.4, 0.4, 0.4, 0, 0, 0, coeurCouleur, {
			nom = "Coeur",
			mat = Enum.Material.Neon,
			ombre = false,
		})
		coeur.CFrame = cf
	end
	eclats(g, s.eclat, 1)
end

---------------------------------------------------------------- Travée
-- base : CFrame au sol au centre du poteau de départ, X le long de la clôture ; L : distance entre les deux poteaux
function C.travee(m, s, base, L)
	local o = { nom = "Lisse", solide = true }
	if s.verre then
		o.transp = 0.1 -- Plastic : le verre n'affiche pas les studs
	end
	-- Les lisses vont de poteau à poteau (elles entrent un peu dans les poteaux, sans trou aux angles)
	for i, y in LISSES do
		local couleur = (i == #LISSES and s.lisse2) or s.lisse
		if s.bandes then
			-- Bandes de couleurs le long de la lisse (décalées d'une lisse à l'autre)
			local nb = #s.bandes
			for k = 1, nb do
				local c = s.bandes[(k + i - 2) % nb + 1]
				cube(m, base, L / nb, LISSE_H, LISSE_E, L * (k - 0.5) / nb, y, 0, c, o)
			end
		else
			local lisse = cube(m, base, L, LISSE_H, LISSE_E, L / 2, y, 0, couleur, o)
			if s.eclatsLisse and i == #LISSES then
				eclats(lisse, s.eclat, s.eclatsLisse)
			end
		end
		local filet = (i == #LISSES and s.filet2) or s.filet
		if filet then
			-- Filet lumineux sur le dessus de la lisse
			cube(m, base, L, 0.12, LISSE_E * 0.5, L / 2, y + LISSE_H, 0, filet, {
				nom = "Lisse",
				mat = Enum.Material.Neon,
				ombre = false,
			})
		end
	end
	if s.bandes and s.eclatsLisse then
		local porteur = cube(m, base, L, 0.2, 0.2, L / 2, LISSES[#LISSES], 0, s.lisse, {
			nom = "Lisse",
			transp = 1,
			ombre = false,
		})
		eclats(porteur, s.eclat, s.eclatsLisse)
	end
end

---------------------------------------------------------------- Clôture le long d'une ligne brisée
function C.construire(nomStyle, points, parent)
	local s = assert(C.parNom[nomStyle], "style inconnu : " .. tostring(nomStyle))
	local m = Instance.new("Model")
	m.Name = "Cloture" .. s.nom
	m:SetAttribute("Style", s.nom)
	m:SetAttribute("Niveau", s.niveau)
	for i, a in points do
		local b = points[i + 1]
		local d = (b and (b - a) or (a - points[i - 1])) * Vector3.new(1, 0, 1)
		C.poteau(m, s, CFrame.fromMatrix(a, d.Unit, Vector3.yAxis))
		if b then
			local nbT = math.max(1, math.ceil(d.Magnitude / PAS))
			local L = d.Magnitude / nbT
			for k = 0, nbT - 1 do
				local cf = CFrame.fromMatrix(a + d.Unit * L * k, d.Unit, Vector3.yAxis)
				C.travee(m, s, cf, L)
				if k > 0 then
					C.poteau(m, s, cf)
				end
			end
		end
	end
	m.Parent = parent
	return m
end

---------------------------------------------------------------- Modèles de référence
local dossier = ServerStorage:FindFirstChild("Clotures")
if dossier then
	dossier:Destroy()
end
dossier = Instance.new("Folder")
dossier.Name = "Clotures"
for _, s in C.styles do
	local f = Instance.new("Folder")
	f.Name = s.nom
	f:SetAttribute("Niveau", s.niveau)
	local p = Instance.new("Model")
	p.Name = "Poteau"
	C.poteau(p, s, CFrame.new())
	p.WorldPivot = CFrame.new()
	p.Parent = f
	local t = Instance.new("Model")
	t.Name = "Travee"
	C.travee(t, s, CFrame.new(), PAS)
	t.WorldPivot = CFrame.new()
	t.Parent = f
	f.Parent = dossier
end
dossier.Parent = ServerStorage

---------------------------------------------------------------- Vitrine : un petit enclos de chaque style
local ORIGINE = Vector3.new(0, 300, 3600)
local EX, EZ, PORTE, ECART = 24, 16, 8, 34
local ancienne = workspace:FindFirstChild("VitrineClotures")
if ancienne then
	ancienne:Destroy()
end
local vitrine = Instance.new("Folder")
vitrine.Name = "VitrineClotures"
vitrine.Parent = workspace
local parts = {}
for i, s in C.styles do
	-- Six par rangée
	local x0, z0, y = ORIGINE.X + ((i - 1) % 6) * ECART, ORIGINE.Z + math.floor((i - 1) / 6) * ECART, ORIGINE.Y
	local sol = Instance.new("Part")
	sol.Name = "Sol"
	sol.Anchored = true
	sol.Size = Vector3.new(EX + 6, 1, EZ + 10)
	sol.CFrame = CFrame.new(x0 + EX / 2, y - 0.5, z0 + EZ / 2 - 2)
	sol.Color = Color3.fromHex("#74DC12")
	sol.TopSurface = Enum.SurfaceType.Studs
	sol.Parent = vitrine
	local function v(x, z)
		return Vector3.new(x0 + x, y, z0 + z)
	end
	local pm = (EX - PORTE) / 2
	local c = C.construire(s.nom, { v(pm + PORTE, 0), v(EX, 0), v(EX, EZ), v(0, EZ), v(0, 0), v(pm, 0) }, vitrine)
	c.Name = "Enclos" .. s.nom
	local n = 0
	for _, d in c:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	table.insert(parts, s.nom .. " " .. n)
	task.wait()
end

return "Clôtures construites (Parts par petit enclos) : " .. table.concat(parts, ", ")
