--!nocheck
-- H-043 : effets 2D animés des mutations, à l'essai dans Workspace.VitrineStyles (quatre mutations sur sept).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace tout.
-- Images : assets/images/mutations/vfx/ (generer_vfx.py), planches de 4 × 4 images. Réglé pour un animal de 14 studs.
local VITRINE = workspace.VitrineStyles

local FLAMME = "rbxassetid://131581988576555"
local BRUME = "rbxassetid://99897620649023"
local ECLAT = "rbxassetid://112056458826120"
local PIECE = "rbxassetid://117966958422394"
local RUBAN = "rbxassetid://134883456919237"
local DIAMANT = "rbxassetid://78194450380142" -- émeraude, même planche : 138483070365132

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

local EFFETS = {}

-- Doré : pièces qui tournent sur elles-mêmes, éclats, ruban d'or
function EFFETS.Dore(corps, cf, y)
	emetteur(corps, "Pieces", {
		Texture = PIECE,
		FlipbookMode = BOUCLE,
		FlipbookFramerate = plage(13, 18),
		FlipbookStartRandom = true,
		Rate = 2.4,
		Lifetime = plage(2.2, 2.8),
		Speed = plage(4, 6),
		Drag = 1.3,
		Acceleration = Vector3.new(0, 1, 0),
		Size = seq(0, 0, 0, 0.18, 1.7, 0.3, 0.8, 1.7, 0.3, 1, 0, 0),
	})
	emetteur(corps, "Eclats", {
		Texture = ECLAT,
		FlipbookMode = UNE_FOIS,
		Color = couleurs(hex("FFF0B0")),
		LightEmission = 0.8,
		Rate = 6,
		Lifetime = plage(0.6, 0.9),
		Speed = plage(5, 9),
		Drag = 3,
		Size = seq(0, 2.6, 0.9, 1, 2.6, 0.9),
		ZOffset = 1,
	})
	anneau(
		corps,
		cf,
		{ rx = 5, rz = 8.5, y = y - 0.5, pente = 1.6, couleur = hex("FFD23C"), largeur = 2.4, vitesse = 0.45 }
	)
end

-- Diamant : pierres taillées qui tournent, éclats blancs
function EFFETS.Diamant(corps)
	emetteur(corps, "Diamants", {
		Texture = DIAMANT,
		FlipbookMode = BOUCLE,
		FlipbookFramerate = plage(12, 16),
		FlipbookStartRandom = true,
		Rate = 2.4,
		Lifetime = plage(2.2, 2.8),
		Speed = plage(4, 6),
		Drag = 1.3,
		Acceleration = Vector3.new(0, 0.6, 0),
		Rotation = plage(-18, 18),
		Size = seq(0, 0, 0, 0.18, 2, 0.4, 0.8, 2, 0.4, 1, 0, 0),
	})
	emetteur(corps, "Eclats", {
		Texture = ECLAT,
		FlipbookMode = UNE_FOIS,
		LightEmission = 0.7,
		Rate = 8,
		Lifetime = plage(0.5, 0.8),
		Speed = plage(5, 9),
		Drag = 3,
		Size = seq(0, 3.2, 1.2, 1, 3.2, 1.2),
		ZOffset = 1,
	})
end

-- Flamme : langues de feu qui se déchirent sur le dos, braises
function EFFETS.Flamme(corps)
	emetteur(corps, "Flammes", {
		Texture = FLAMME,
		FlipbookMode = UNE_FOIS,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
		EmissionDirection = Enum.NormalId.Top,
		SpreadAngle = Vector2.new(6, 6),
		LightEmission = 0.25,
		Rate = 13,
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
		Color = couleurs(hex("FFD070"), hex("FF5A1A")),
		LightEmission = 0.6,
		EmissionDirection = Enum.NormalId.Top,
		SpreadAngle = Vector2.new(30, 30),
		Rate = 7,
		Lifetime = plage(1, 1.6),
		Speed = plage(4, 7),
		Acceleration = Vector3.new(0, 2, 0),
		Size = seq(0, 1.1, 0.3, 1, 0.7, 0.2),
	})
	local lumiere = Instance.new("PointLight")
	lumiere.Name = "VfxLumiere"
	lumiere.Color = hex("FF8C32")
	lumiere.Range = 16
	lumiere.Brightness = 0.8
	lumiere.Parent = corps
end

-- Galaxie : volutes de nébuleuse, étoiles, ruban violet
function EFFETS.Galaxie(corps, cf, y)
	emetteur(corps, "Brume", {
		Texture = BRUME,
		FlipbookMode = UNE_FOIS,
		Color = couleurs(hex("FF6AD8"), hex("8A4DFF"), hex("4AA8FF")),
		LightEmission = 0.35,
		Rate = 3.2,
		Lifetime = plage(2, 2.8),
		Speed = plage(2.5, 4),
		Drag = 1.2,
		Rotation = plage(0, 360),
		RotSpeed = plage(20, 35),
		Transparency = seq(0, 1, 0, 0.25, 0.35, 0, 0.7, 0.45, 0, 1, 1, 0),
		Size = seq(0, 2.5, 0.5, 1, 5.5, 1),
		ZOffset = -1,
	})
	emetteur(corps, "Etoiles", {
		Texture = ECLAT,
		FlipbookMode = UNE_FOIS,
		Color = couleurs(hex("FFFFFF"), hex("FFC4F2")),
		LightEmission = 0.7,
		Rate = 9,
		Lifetime = plage(0.7, 1.1),
		Speed = plage(5, 10),
		Drag = 3,
		Size = seq(0, 2.2, 1, 1, 2.2, 1),
		ZOffset = 1,
	})
	anneau(corps, cf, { rx = 6.5, rz = 10, y = y, pente = 2, couleur = hex("C77DFF"), largeur = 3, vitesse = 0.35 })
end

for _, e in VITRINE:GetDescendants() do
	if string.sub(e.Name, 1, 3) == "Vfx" then
		e:Destroy()
	end
end
for _, m in VITRINE:GetChildren() do
	if m:IsA("Model") then
		local cf = m:GetBoundingBox()
		EFFETS[string.match(m.Name, "_(%a+)$")](m.Corps, cf, m.Corps.Position.Y - cf.Y)
	end
end
