--!nocheck
-- Décor des biomes, étape 0 : outils communs aux modèles.
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit), puis les fichiers des biomes (01 à 10),
-- puis 99_placement.luau. Les fichiers se passent leurs données par _G.Decor.
--
-- Un modèle de décor est une fonction f(r, ctx) qui construit un Model autour de l'origine :
-- pivot au sol (y = 0) au centre du pied ; r est un Random (les variantes viennent de là) ;
-- ctx est facultatif (ctx.hauteur : hauteur du mur, pour les éléments accrochés au mur).
-- Les éléments « mur » sont construits contre le plan z = 0, devant lui vers -Z, et pendent sous y = 0.

local D = {}
_G.Decor = D
D.biomes = {}

local BLANC, NOIR = Color3.new(1, 1, 1), Color3.new(0, 0, 0)

function D.couleur(c)
	if typeof(c) == "Color3" then
		return c
	end
	return Color3.fromHex(c)
end

-- t > 0 éclaircit, t < 0 assombrit
function D.nuance(c, t)
	c = D.couleur(c)
	if t > 0 then
		return c:Lerp(BLANC, t)
	end
	return c:Lerp(NOIR, -t)
end

-- Variante de couleur : un peu plus claire ou plus sombre, au hasard
function D.varie(r, c, ampleur)
	return D.nuance(c, (r:NextNumber() * 2 - 1) * (ampleur or 0.08))
end

function D.entre(r, a, b)
	return a + (b - a) * r:NextNumber()
end

function D.choix(r, t)
	return t[r:NextInteger(1, #t)]
end

function D.modele(nom)
	local m = Instance.new("Model")
	m.Name = nom
	return m
end

-- Pivot à l'origine (au sol, au centre du pied). Avec une PrimaryPart, c'est son PivotOffset
-- qui fixe le pivot du modèle : régler WorldPivot seul ne suffit pas.
function D.finir(m)
	if m.PrimaryPart then
		m.PrimaryPart.PivotOffset = m.PrimaryPart.CFrame:Inverse()
	end
	m.WorldPivot = CFrame.new()
	return m
end

-- Part posée par son CFrame (centre). Studs sur toutes les faces, comme les briques classiques :
-- surfaces Studs (dessus et côtés) et Inlet (dessous), sans Texture (rien de plus à charger).
-- Options : mat, transp, reflet, nom, ombre = false
function D.bloc(m, taille, cf, couleur, o)
	o = o or {}
	local p = Instance.new("Part")
	p.Name = o.nom or "Bloc"
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Size = taille
	p.CFrame = cf
	p.Color = D.couleur(couleur)
	p.Material = o.mat or Enum.Material.Plastic
	p.Transparency = o.transp or 0
	p.Reflectance = o.reflet or 0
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
	if not m.PrimaryPart then
		m.PrimaryPart = p
	end
	return p
end

-- Cube : taille (sx, sy, sz) ; centre en x et z, BAS en y ; couleur ; options de D.bloc, plus
-- rot = { rx, ry, rz } en degrés (autour du centre)
function D.cube(m, sx, sy, sz, x, y, z, couleur, o)
	o = o or {}
	local cf = CFrame.new(x, y + sy / 2, z)
	if o.rot then
		cf = cf * CFrame.Angles(math.rad(o.rot[1]), math.rad(o.rot[2]), math.rad(o.rot[3]))
	end
	return D.bloc(m, Vector3.new(sx, sy, sz), cf, couleur, o)
end

-- Masse de feuillage (ou de roche, de neige) détaillée : un corps, un dessus plus clair, un dessous
-- plus sombre et des bosses sur les côtés. base = CFrame du centre du DESSOUS (avec sa rotation).
-- o.bosses (nombre), o.dessous = false, plus les options de D.bloc
function D.masse(m, r, sx, sy, sz, base, couleur, o)
	o = o or {}
	local c = D.couleur(couleur)
	local corps = D.bloc(m, Vector3.new(sx, sy, sz), base * CFrame.new(0, sy / 2, 0), c, o)
	local dx, dz = D.entre(r, -sx * 0.1, sx * 0.1), D.entre(r, -sz * 0.1, sz * 0.1)
	D.bloc(m, Vector3.new(sx * 0.68, 0.5, sz * 0.68), base * CFrame.new(dx, sy + 0.25, dz), D.nuance(c, 0.14), o)
	if o.dessous ~= false then
		D.bloc(m, Vector3.new(sx * 0.82, 0.5, sz * 0.82), base * CFrame.new(0, -0.25, 0), D.nuance(c, -0.16), o)
	end
	for _ = 1, o.bosses or r:NextInteger(2, 4) do
		local face = r:NextInteger(1, 4)
		local bx, by, bz = D.entre(r, 1.1, 2.1), D.entre(r, 0.9, 1.8), D.entre(r, 1.1, 2.1)
		local y = D.entre(r, sy * 0.2, sy * 0.75)
		local x, z
		if face == 1 then
			x, z = sx / 2, D.entre(r, -sz * 0.3, sz * 0.3)
		elseif face == 2 then
			x, z = -sx / 2, D.entre(r, -sz * 0.3, sz * 0.3)
		elseif face == 3 then
			x, z = D.entre(r, -sx * 0.3, sx * 0.3), sz / 2
		else
			x, z = D.entre(r, -sx * 0.3, sx * 0.3), -sz / 2
		end
		D.bloc(m, Vector3.new(bx, by, bz), base * CFrame.new(x, y, z), D.varie(r, c, 0.12), o)
	end
	return corps
end

-- Masse posée par le centre de son dessous (x, y, z) et un lacet (degrés)
function D.masseEn(m, r, sx, sy, sz, x, y, z, couleur, lacet, o)
	return D.masse(m, r, sx, sy, sz, CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(lacet or 0), 0), couleur, o)
end

-- Tronc : un pilier, quatre racines évasées et des traits d'écorce plus sombres.
-- o.racines = false, o.traits (nombre), o.y (bas du tronc)
function D.tronc(m, r, l, h, couleur, o)
	o = o or {}
	local c = D.couleur(couleur)
	local y0 = o.y or 0
	local t = D.cube(m, l, h, l, 0, y0, 0, c, { nom = "Tronc" })
	if o.racines ~= false then
		local depart = D.entre(r, 0, 90)
		for i = 0, 3 do
			local a = depart + i * 90 + D.entre(r, -12, 12)
			local d = D.dir(a, 0)
			local long = D.entre(r, 0.9, 1.5)
			local e = l / 2 + long / 2 - 0.25
			D.cube(
				m,
				l * 0.42,
				D.entre(r, 0.6, 1.1),
				long,
				d.X * e,
				y0,
				d.Z * e,
				D.nuance(c, -0.08),
				{ rot = { 0, 90 - a, 0 } }
			)
		end
	end
	for _ = 1, o.traits or r:NextInteger(2, 4) do
		local face = r:NextInteger(1, 4)
		local y = y0 + D.entre(r, 0.8, math.max(h - 1.2, 1))
		local hh = D.entre(r, 0.7, 1.6)
		local s = (face % 2 == 0) and 1 or -1
		if face <= 2 then
			D.cube(m, 0.35, hh, 0.12, D.entre(r, -l * 0.3, l * 0.3), y, s * (l / 2 + 0.05), D.nuance(c, -0.2))
		else
			D.cube(m, 0.12, hh, 0.35, s * (l / 2 + 0.05), y, D.entre(r, -l * 0.3, l * 0.3), D.nuance(c, -0.2))
		end
	end
	return t
end

-- Touffes d'herbe autour du pied, dans un anneau de rayon r0 à r1
function D.touffes(m, r, n, r0, r1, couleur)
	local c = D.couleur(couleur)
	for _ = 1, n do
		local d = D.dir(D.entre(r, 0, 360), 0) * D.entre(r, r0, r1)
		local h = D.entre(r, 0.5, 1.1)
		D.cube(
			m,
			0.45,
			h,
			0.45,
			d.X,
			0,
			d.Z,
			D.varie(r, c, 0.12),
			{ rot = { D.entre(r, -12, 12), D.entre(r, 0, 90), D.entre(r, -12, 12) } }
		)
	end
end

-- Petits cailloux autour du pied
function D.cailloux(m, r, n, r0, r1, couleur)
	local c = D.couleur(couleur)
	for _ = 1, n do
		local d = D.dir(D.entre(r, 0, 360), 0) * D.entre(r, r0, r1)
		local t = D.entre(r, 0.4, 0.9)
		D.cube(
			m,
			t,
			t * 0.7,
			t * D.entre(r, 0.8, 1.2),
			d.X,
			0,
			d.Z,
			D.varie(r, c, 0.12),
			{ rot = { 0, D.entre(r, 0, 90), 0 } }
		)
	end
end

-- Direction d'après un lacet (autour de Y) et un tangage (vers le haut), en degrés
function D.dir(lacet, tangage)
	local l, t = math.rad(lacet), math.rad(tangage)
	return Vector3.new(math.cos(t) * math.cos(l), math.sin(t), math.cos(t) * math.sin(l))
end

-- Poutre ou feuille de a à b : largeur l à plat, épaisseur e (e = l par défaut)
function D.poutre(m, a, b, l, e, couleur, o)
	local p = D.cube(m, l, e or l, (b - a).Magnitude, 0, 0, 0, couleur, o)
	local d = (b - a).Unit
	local haut = math.abs(d.Y) > 0.98 and Vector3.xAxis or Vector3.yAxis
	p.CFrame = CFrame.lookAt((a + b) / 2, b, haut)
	return p
end

-- Palme en deux morceaux : elle monte puis retombe. Renvoie le bout.
function D.palme(m, base, lacet, longueur, largeur, couleur, montee, chute)
	local b = base + D.dir(lacet, montee or 25) * longueur * 0.5
	local c = b + D.dir(lacet, chute or -35) * longueur * 0.55
	D.poutre(m, base, b, largeur, 0.35, couleur)
	D.poutre(m, b, c, largeur * 0.8, 0.35, D.nuance(couleur, -0.06))
	return c
end

-- Fumée légère (geysers, rochers fumants)
function D.fumee(p, debit, couleur)
	local e = Instance.new("ParticleEmitter")
	e.Name = "Fumee"
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"
	e.Color = ColorSequence.new(couleur or Color3.fromRGB(120, 115, 115))
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.5), NumberSequenceKeypoint.new(1, 6) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime = NumberRange.new(2.5, 4)
	e.Rate = debit or 3
	e.Speed = NumberRange.new(4, 7)
	e.SpreadAngle = Vector2.new(12, 12)
	e.EmissionDirection = Enum.NormalId.Top
	e.Parent = p
	return e
end

-- Déclare un biome : { arbres = { { nom, f } x3 }, decors = { { nom, f, petit, mur } x5 } }
-- petit : peut aussi se poser au pied des murs du couloir ; mur : s'accroche à la face du mur.
function D.biome(nom, def)
	D.biomes[nom] = def
end

return "Outils du décor chargés"
