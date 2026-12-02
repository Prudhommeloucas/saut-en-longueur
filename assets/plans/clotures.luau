--!nocheck
-- Clôtures des enclos : cinq styles sur un seul modèle simple, comme la clôture de bois des captures
-- (inspiration/Capture d'écran 2026-12-01 172346.png) : poteaux carrés et deux lisses horizontales, sans barreaux.
-- La rareté ne change que les couleurs, les matériaux et le chapeau des poteaux :
--   1 Bois    : poteaux et lisses en bois, rien de plus ;
--   2 Fer     : gris acier, petit chapeau plus sombre ;
--   3 Or      : doré, chapeau clair et quelques paillettes ;
--   4 Diamant : poteaux blanc nacré, lisses en cristal bleu, chapeau en diamant lumineux et paillettes ;
--   5 Rubis   : poteaux grenat, lisses en cristal rouge, chapeau d'or et rubis lumineux, paillettes.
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
	e.Color = ColorSequence.new(hex(couleur))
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
	local n = s.niveau
	cube(m, base, POTEAU, HAUT_POTEAU, POTEAU, 0, 0, 0, s.poteau, { nom = "Poteau", solide = true })
	if n == 1 then
		return
	end
	local chapeau = cube(m, base, POTEAU + 0.3, 0.3, POTEAU + 0.3, 0, HAUT_POTEAU, 0, s.chapeau, { nom = "Chapeau" })
	if n == 3 then
		eclats(chapeau, s.eclat, 0.6)
	elseif n >= 4 then
		-- Gemme posée sur une pointe, cœur en Neon
		local cf = base * CFrame.new(0, HAUT_POTEAU + 0.3 + 0.65, 0) * CFrame.Angles(math.rad(45), 0, math.rad(35.264))
		local g = cube(m, CFrame.new(), 0.75, 0.75, 0.75, 0, 0, 0, s.gemme, {
			nom = "Gemme",
			transp = 0.2,
		})
		g.CFrame = cf
		local coeur = cube(m, CFrame.new(), 0.4, 0.4, 0.4, 0, 0, 0, hex(s.gemme):Lerp(BLANC, 0.3), {
			nom = "Coeur",
			mat = Enum.Material.Neon,
			ombre = false,
		})
		coeur.CFrame = cf
		eclats(g, s.eclat, 1)
	end
end

---------------------------------------------------------------- Travée
-- base : CFrame au sol au centre du poteau de départ, X le long de la clôture ; L : distance entre les deux poteaux
function C.travee(m, s, base, L)
	local o = { nom = "Lisse", solide = true }
	if s.verre then
		o.transp = 0.1 -- Plastic : le verre n'affiche pas les studs
	end
	-- Les lisses vont de poteau à poteau (elles entrent un peu dans les poteaux, sans trou aux angles)
	for _, y in LISSES do
		cube(m, base, L, LISSE_H, LISSE_E, L / 2, y, 0, s.lisse, o)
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
	local x0, z0, y = ORIGINE.X + (i - 1) * ECART, ORIGINE.Z, ORIGINE.Y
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
