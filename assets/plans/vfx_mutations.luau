--!nocheck
-- H-043 : apparence des sept mutations (style mixte 1 + 2 choisi par KHALDI) et effets 2D animés.
-- Construit la vitrine Workspace.VitrineMixte : Cheval devant, Tigre derrière. Rien n'est branché en jeu.
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace tout.
-- Images : assets/images/mutations/vfx/ (generer_vfx.py), planches de 4 × 4 images. Réglé pour un animal de 14 studs.
local FLAMME = "rbxassetid://131581988576555"
local BRUME = "rbxassetid://99897620649023"
local ECLAT = "rbxassetid://112056458826120"
local PIECE = "rbxassetid://117966958422394"
local RUBAN = "rbxassetid://134883456919237"
local DIAMANT = "rbxassetid://78194450380142"
local EMERAUDE = "rbxassetid://138483070365132"
local CRISTAL = "rbxassetid://89203230070313"
local FOUDRE = "rbxassetid://83396738195217"

local hex, plage = Color3.fromHex, NumberRange.new
local UNE_FOIS, BOUCLE = Enum.ParticleFlipbookMode.OneShot, Enum.ParticleFlipbookMode.Loop

-- Suite de (temps, valeur, écart)
local function seq(...)
	local t, k = { ... }, {}
	for i = 1, #t, 3 do
		table.insert(k, NumberSequenceKeypoint.new(t[i], t[i + 1], t[i + 2]))
	end
	return NumberSequence.new(k)
end
local function couleurs(...)
	local t, k = { ... }, {}
	if #t == 1 then
		return ColorSequence.new(t[1])
	end
	for i, c in t do
		k[i] = ColorSequenceKeypoint.new((i - 1) / (#t - 1), c)
	end
	return ColorSequence.new(k)
end

local function emetteur(corps, nom, opts)
	local e = Instance.new("ParticleEmitter")
	e.Name = "Vfx" .. nom
	e.LightInfluence = 0
	e.Shape = Enum.ParticleEmitterShape.Box
	e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	e.SpreadAngle = Vector2.new(180, 180)
	e.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
	for k, v in opts do
		e[k] = v
	end
	e.Parent = corps
end

-- Ruban de lumière qui tourne autour du corps : quatre Beam en quart d'ellipse
local function anneau(corps, cf, o)
	local attaches = {}
	for i = 0, 3 do
		local a = i * math.pi / 2
		local pos = Vector3.new(math.cos(a) * o.rx, o.y + math.sin(a) * o.pente, math.sin(a) * o.rz)
		local tangente = Vector3.new(-math.sin(a) * o.rx, math.cos(a) * o.pente, math.cos(a) * o.rz)
		local attache = Instance.new("Attachment")
		attache.Name = "VfxAnneau" .. i
		attache.Parent = corps
		local x = cf:VectorToWorldSpace(tangente.Unit)
		local z = x:Cross(Vector3.yAxis).Unit
		attache.WorldCFrame = CFrame.fromMatrix(cf * pos, x, z:Cross(x))
		attaches[i] = { attache, tangente.Magnitude * 0.5523 } -- quart d'ellipse en courbe de Bézier
	end
	for i = 0, 3 do
		local debut, fin = attaches[i], attaches[(i + 1) % 4]
		local b = Instance.new("Beam")
		b.Name = "VfxRuban" .. i
		b.Attachment0, b.Attachment1 = debut[1], fin[1]
		b.CurveSize0, b.CurveSize1 = debut[2], fin[2]
		b.Texture = RUBAN
		b.TextureMode = Enum.TextureMode.Stretch
		b.TextureLength = 1
		b.TextureSpeed = o.vitesse
		b.FaceCamera = true
		b.Width0, b.Width1 = o.largeur, o.largeur
		b.Segments = 14
		b.LightInfluence, b.LightEmission = 0, 0.5
		b.Color = couleurs(o.couleur)
		b.Transparency = NumberSequence.new(0.05)
		b.Parent = corps
	end
end

-- Objets qui tournent sur eux-mêmes autour de l'animal (pièces, pierres, cristaux)
local function objets(corps, texture, taille, inclinaison)
	emetteur(corps, "Objets", {
		Texture = texture,
		FlipbookMode = BOUCLE,
		FlipbookFramerate = plage(12, 17),
		FlipbookStartRandom = true,
		Rate = 2.4,
		Lifetime = plage(2.2, 2.8),
		Speed = plage(4, 6),
		Drag = 1.3,
		Acceleration = Vector3.new(0, 0.8, 0),
		Rotation = plage(-inclinaison, inclinaison),
		Size = seq(0, 0, 0, 0.18, taille, 0.35, 0.8, taille, 0.35, 1, 0, 0),
	})
end
local function eclats(corps, couleur, taille, debit)
	emetteur(corps, "Eclats", {
		Texture = ECLAT,
		FlipbookMode = UNE_FOIS,
		Color = couleurs(couleur),
		LightEmission = 0.7,
		Rate = debit,
		Lifetime = plage(0.6, 0.9),
		Speed = plage(5, 9),
		Drag = 3,
		Size = seq(0, taille, taille * 0.35, 1, taille, taille * 0.35),
		ZOffset = 1,
	})
end
local function brume(corps, couleur, debit, opacite)
	emetteur(corps, "Brume", {
		Texture = BRUME,
		FlipbookMode = UNE_FOIS,
		Color = couleur,
		LightEmission = 0.35,
		Rate = debit,
		Lifetime = plage(2, 2.8),
		Speed = plage(2.5, 4),
		Drag = 1.2,
		Rotation = plage(0, 360),
		RotSpeed = plage(20, 35),
		Transparency = seq(0, 1, 0, 0.25, 1 - opacite, 0, 0.7, 1.1 - opacite, 0, 1, 1, 0),
		Size = seq(0, 2.5, 0.5, 1, 5.5, 1),
		ZOffset = -1,
	})
end

-- Chaque effet reçoit la pièce Corps, le centre et la taille de l'animal, et la hauteur du corps
local EFFETS = {
	Dore = function(corps, cf, sz, y)
		objets(corps, PIECE, 1.7, 0)
		eclats(corps, hex("FFF0B0"), 2.6, 5)
		anneau(corps, cf, {
			rx = sz.X / 2 + 3,
			rz = sz.Z * 0.58,
			y = y - 0.5,
			pente = 1.6,
			couleur = hex("FFD23C"),
			largeur = 2.4,
			vitesse = 0.45,
		})
	end,
	Diamant = function(corps)
		objets(corps, DIAMANT, 2, 18)
		eclats(corps, hex("FFFFFF"), 3.2, 7)
	end,
	Emeraude = function(corps)
		objets(corps, EMERAUDE, 2, 18)
		eclats(corps, hex("B4FFC8"), 2.8, 5)
	end,
	Cristal = function(corps)
		objets(corps, CRISTAL, 2.6, 28)
		brume(corps, couleurs(hex("FFFFFF"), hex("8CE6FF")), 2, 0.5)
		eclats(corps, hex("D8FAFF"), 2, 4)
	end,
	Flamme = function(corps)
		emetteur(corps, "Flammes", {
			Texture = FLAMME,
			FlipbookMode = UNE_FOIS,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
			ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
			EmissionDirection = Enum.NormalId.Top,
			SpreadAngle = Vector2.new(6, 6),
			LightEmission = 0.25,
			Rate = 11,
			Lifetime = plage(0.8, 1.15),
			Speed = plage(5, 7),
			Drag = 2,
			Rotation = plage(-8, 8),
			Size = seq(0, 1.6, 0.4, 0.3, 4.8, 0.8, 1, 5.2, 0.7),
			ZOffset = 0.2,
		})
		emetteur(corps, "Braises", {
			Texture = ECLAT,
			FlipbookMode = UNE_FOIS,
			Color = couleurs(hex("FFE08A"), hex("FF6A1A")),
			LightEmission = 0.6,
			EmissionDirection = Enum.NormalId.Top,
			SpreadAngle = Vector2.new(40, 40),
			Rate = 5,
			Lifetime = plage(1.1, 1.6),
			Speed = plage(6, 10),
			Drag = 0.8,
			Size = seq(0, 1.6, 0.4, 1, 1.2, 0.3),
			ZOffset = 1,
		})
	end,
	Foudre = function(corps)
		emetteur(corps, "Eclairs", {
			Texture = FOUDRE,
			FlipbookMode = UNE_FOIS,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
			LightEmission = 0.4,
			Rate = 6,
			Lifetime = plage(0.45, 0.7),
			Speed = plage(1, 2),
			Rotation = plage(0, 360),
			Size = seq(0, 5, 1.2, 1, 5, 1.2),
			ZOffset = 1.5,
		})
		eclats(corps, hex("FFE650"), 1.7, 6)
	end,
	Galaxie = function(corps, cf, sz, y)
		brume(corps, couleurs(hex("FF6AD8"), hex("8A4DFF"), hex("4AA8FF")), 3.2, 0.65)
		eclats(corps, hex("FFE6FA"), 2.2, 8)
		anneau(corps, cf, {
			rx = sz.X / 2 + 4.5,
			rz = sz.Z * 0.68,
			y = y,
			pente = 2,
			couleur = hex("C77DFF"),
			largeur = 3,
			vitesse = 0.35,
		})
	end,
}

-- Style mixte : le corps en dégradé (bas, corps, haut), le reste en couleurs franches, studs gardés
-- selene: allow(mixed_table)
local PALETTES = {
	{ "Dore", "DORÉ", bas = "C46A00", corps = "F5A800", haut = "FFD43C", crin = "9A4E00", accent = "FFE88C" },
	{ "Diamant", "DIAMANT", bas = "4AA6F0", corps = "A8E0FF", haut = "FFFFFF", crin = "3C96FF", accent = "FFFFFF" },
	{ "Emeraude", "ÉMERAUDE", bas = "04743A", corps = "12B850", haut = "62EC78", crin = "045C34", accent = "B4FFC0" },
	{ "Cristal", "CRISTAL", bas = "0A78C4", corps = "2CCDEB", haut = "8CF6F6", crin = "E6FFFF", accent = "FFFFFF" },
	{ "Flamme", "FLAMME", bas = "8E1210", corps = "E8301A", haut = "FF8420", crin = "FFC21C", accent = "FF9A1A" },
	{ "Foudre", "FOUDRE", bas = "14247E", corps = "2A5CE0", haut = "4C9BFF", crin = "FFD21E", accent = "FFF08C" },
	{ "Galaxie", "GALAXIE", bas = "21156E", corps = "5A28D0", haut = "A23CF0", crin = "FF5AD0", accent = "5AD8FF" },
}

-- Rôle d'une pièce : la couleur la plus fréquente (et ses nuances) fait le corps, le sombre le crin, le reste l'accent
local function peindre(m, p)
	local pieces, compte, base = {}, {}, nil
	for _, o in m:GetDescendants() do
		if o:IsA("BasePart") and not string.find(o.Name, "^Oeil") and not string.find(o.Name, "^Reflet") then
			table.insert(pieces, o)
			local c = o.Color:ToHex()
			compte[c] = (compte[c] or 0) + 1
			if not base or compte[c] > compte[base] then
				base = c
			end
		end
	end
	local teinte, saturation = hex(base):ToHSV()
	local cf, sz = m:GetBoundingBox()
	for _, o in pieces do
		local h, s, v = o.Color:ToHSV()
		if o.Color:ToHex() == base or (math.abs(h - teinte) < 0.04 and math.abs(s - saturation) < 0.2 and v > 0.25) then
			local t = math.clamp((o.Position.Y - cf.Y) / sz.Y + 0.55, 0, 1)
			o.Color = t < 0.5 and hex(p.bas):Lerp(hex(p.corps), t * 2) or hex(p.corps):Lerp(hex(p.haut), t * 2 - 1)
		else
			o.Color = hex(v < 0.25 and p.crin or p.accent)
		end
	end
end

local ancien = workspace:FindFirstChild("VitrineMixte")
if ancien then
	ancien:Destroy()
end
local vitrine = Instance.new("Folder")
vitrine.Name = "VitrineMixte"
local ORIGINE = Vector3.new(-4000, 800, -3000)

local function bloc(nom, taille, pos, couleur, texte)
	local b = Instance.new("Part")
	b.Name = nom
	b.Anchored = true
	b.Material = Enum.Material.SmoothPlastic
	b.Size, b.Color = taille, hex(couleur)
	b.CFrame = CFrame.new(ORIGINE + pos) * CFrame.Angles(0, math.rad(-90), 0)
	b.Parent = vitrine
	if texte then
		local g = Instance.new("SurfaceGui")
		g.Face = Enum.NormalId.Front
		g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		g.PixelsPerStud = 30
		g.Parent = b
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.TextScaled = true
		t.Font = Enum.Font.FredokaOne
		t.TextColor3 = Color3.new(1, 1, 1)
		t.Text = texte
		t.Parent = g
	end
end

local ECART = 25
for rang, info in { { "Cheval", 14 }, { "Tigre", 12 } } do
	local x, y = -(rang - 1) * 26, (rang - 1) * 20
	bloc("Sol", Vector3.new(ECART * 7 + 6, 2, 26), Vector3.new(x, y - 1, 0), "7D8AA0")
	for i, p in PALETTES do
		local z = (4 - i) * ECART
		local m = game.ReplicatedStorage.Assets.Animaux[info[1]]:Clone()
		m.Name = info[1] .. "_" .. p[1]
		peindre(m, p)
		local _, brut = m:GetBoundingBox()
		m:ScaleTo(m:GetScale() * 14 / brut.Y)
		m:PivotTo(CFrame.new(ORIGINE) * CFrame.Angles(0, math.rad(-25), 0))
		local cf, sz = m:GetBoundingBox()
		EFFETS[p[1]](m.Corps, cf, sz, m.Corps.Position.Y - cf.Y)
		m:ScaleTo(m:GetScale() * info[2] / 14) -- les effets suivent l'échelle
		cf, sz = m:GetBoundingBox()
		m:PivotTo(m:GetPivot() + ORIGINE + Vector3.new(x, y + sz.Y / 2, z) - cf.Position)
		m.Parent = vitrine
		if rang == 1 then
			bloc("Titre", Vector3.new(20, 4, 0.6), Vector3.new(13.5, -3, z), "20283C", p[2])
		end
	end
	task.wait()
end
vitrine.Parent = workspace
