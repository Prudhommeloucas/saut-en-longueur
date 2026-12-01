--!nocheck
-- T-402 : effets permanents des raretés, dans ReplicatedStorage.Assets.Effets.Raretes.
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les effets.
--
-- Un dossier par rareté (PeuCommun, Rare, Epique, Legendaire, Mythique, Secret ; Commun n'a rien).
-- Chaque enfant du dossier se clone dans la Part « Corps » de l'animal (Contrats) :
--   - « SolLueur » (Attachment) : se place au sol, Position = corps.PivotOffset.Position ; anneau qui s'élargit ;
--   - « Aura » (Attachment, au centre du corps) : halo, rayons, lumière ;
--   - « Paillettes », « Etoiles » (ParticleEmitter) : partent de la surface du corps et s'en détachent ;
--   - « TraineeHaut », « TraineeBas », « Trainee » (Mythique) : traînée quand l'animal bouge.
-- Réglés pour un animal de base (4 à 6 studs) en plein jour ; Model:ScaleTo agrandit aussi les particules.
-- Vérifier un effet : Studio n'anime les particules que dans le champ de sa vraie caméra, fenêtre au premier plan.

local CARRE = "rbxasset://textures/particles/SquareParticle.png"
local ETOILE = "rbxasset://textures/particles/sparkles_main.dds"
local HALO = "rbxasset://textures/particles/smoke_main.dds"
local ONDE = "rbxasset://textures/particles/explosion01_shockwave_main.dds"

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local function seq(...)
	local t = { ... }
	local k = {}
	for i = 1, #t, 2 do
		table.insert(k, NumberSequenceKeypoint.new(t[i], t[i + 1]))
	end
	return NumberSequence.new(k)
end
local function couleurs(c)
	return typeof(c) == "ColorSequence" and c or ColorSequence.new(c)
end

local function attache(dossier, nom, pos)
	local a = Instance.new("Attachment")
	a.Name = nom
	a.Position = pos or Vector3.zero
	a.Parent = dossier
	return a
end

-- Paillettes : petits carrés (ou étoiles) qui jaillissent de la surface du corps et montent doucement
local function paillettes(parent, nom, couleur, debit, taille, texture)
	local p = Instance.new("ParticleEmitter")
	p.Name = nom
	p.Texture = texture or CARRE
	p.Color = couleurs(couleur)
	p.LightEmission = 0.5
	p.LightInfluence = 0
	p.Rate = debit
	p.Lifetime = NumberRange.new(1.6, 2.4)
	p.Speed = NumberRange.new(2, 3)
	p.Drag = 3
	p.SpreadAngle = Vector2.new(180, 180)
	p.Acceleration = Vector3.new(0, 1.2, 0)
	p.Size = seq(0, 0, 0.2, taille, 0.8, taille * 0.7, 1, 0)
	p.Transparency = seq(0, 1, 0.15, 0, 0.8, 0.2, 1, 1)
	p.Rotation = NumberRange.new(0, 90)
	p.RotSpeed = NumberRange.new(-60, 60)
	p.Shape = Enum.ParticleEmitterShape.Box
	p.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	p.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	p.Parent = parent
	return p
end

-- Halo : grande lueur douce derrière l'animal, qui pulse
local function halo(parent, couleur, taille, transparence, debit)
	local p = Instance.new("ParticleEmitter")
	p.Name = "Halo"
	p.Texture = HALO
	p.Color = couleurs(couleur)
	p.LightEmission = 0.6
	p.LightInfluence = 0
	p.Rate = debit or 1.5
	p.Lifetime = NumberRange.new(2, 2)
	p.Speed = NumberRange.new(0, 0)
	p.Size = seq(0, taille * 0.8, 0.5, taille, 1, taille * 0.8)
	p.Transparency = seq(0, 1, 0.5, transparence, 1, 1)
	p.ZOffset = -2
	p.LockedToPart = true
	p.Parent = parent
	return p
end

-- Anneau au sol : onde à plat qui s'élargit
local function anneau(parent, couleur, taille, debit, opacite)
	local p = Instance.new("ParticleEmitter")
	p.Name = "Anneau"
	p.Texture = ONDE
	p.Color = ColorSequence.new(couleur)
	p.LightEmission = 1
	p.LightInfluence = 0
	p.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
	p.EmissionDirection = Enum.NormalId.Top
	p.Speed = NumberRange.new(0.01, 0.01)
	p.Rate = debit
	p.Lifetime = NumberRange.new(1.8, 1.8)
	p.Size = seq(0, taille * 0.3, 1, taille)
	p.Transparency = seq(0, 1, 0.2, opacite or 0.35, 1, 1)
	p.LockedToPart = true
	p.Parent = parent
	return p
end

-- Rayons : grande étoile qui tourne lentement derrière l'animal
local function rayons(parent, couleur, vitesse)
	local r = Instance.new("ParticleEmitter")
	r.Name = "Rayons"
	r.Texture = ETOILE
	r.Color = couleurs(couleur)
	r.LightEmission = 0.6
	r.LightInfluence = 0
	r.Rate = 0.8
	r.Lifetime = NumberRange.new(3, 3)
	r.Speed = NumberRange.new(0, 0)
	r.Size = seq(0, 6, 0.5, 9, 1, 6)
	r.Transparency = seq(0, 1, 0.3, 0.45, 0.7, 0.45, 1, 1)
	r.Rotation = NumberRange.new(0, 360)
	r.RotSpeed = NumberRange.new(vitesse, vitesse)
	r.ZOffset = -3
	r.LockedToPart = true
	r.Parent = parent
	return r
end

local function lumiere(parent, couleur, portee, intensite)
	local l = Instance.new("PointLight")
	l.Color = couleur
	l.Range = portee
	l.Brightness = intensite
	l.Shadows = false
	l.Parent = parent
	return l
end

local RARETES = {}

-- Peu commun : anneau clair au sol, quelques cubes menthe
RARETES.PeuCommun = function(d)
	local sol = attache(d, "SolLueur")
	anneau(sol, rgb(200, 255, 190), 7, 0.8, 0.15)
	lumiere(sol, rgb(120, 230, 120), 5, 1)
	attache(d, "Aura")
	paillettes(d, "Paillettes", rgb(170, 255, 150), 6, 0.32)
end

-- Rare : cubes bleus qui montent
RARETES.Rare = function(d)
	local sol = attache(d, "SolLueur")
	anneau(sol, rgb(150, 200, 255), 7, 0.6, 0.2)
	local aura = attache(d, "Aura")
	lumiere(aura, rgb(110, 160, 255), 6, 1.2)
	paillettes(d, "Paillettes", rgb(90, 160, 255), 9, 0.36)
end

-- Épique : cubes et étoiles violets, halo violet
RARETES.Epique = function(d)
	local sol = attache(d, "SolLueur")
	anneau(sol, rgb(185, 120, 255), 8, 0.8)
	local aura = attache(d, "Aura")
	halo(aura, rgb(160, 90, 240), 7, 0.6)
	lumiere(aura, rgb(170, 100, 255), 7, 1.5)
	paillettes(d, "Paillettes", rgb(200, 150, 255), 14, 0.33)
	paillettes(d, "Etoiles", rgb(230, 200, 255), 5, 0.65, ETOILE)
end

-- Légendaire : rayons dorés qui tournent, halo doré, cubes et étoiles d'or
RARETES.Legendaire = function(d)
	local sol = attache(d, "SolLueur")
	anneau(sol, rgb(255, 210, 80), 9, 1)
	local aura = attache(d, "Aura")
	halo(aura, rgb(255, 200, 60), 8, 0.55)
	rayons(aura, rgb(255, 215, 90), 25)
	lumiere(aura, rgb(255, 200, 80), 8, 1.5)
	paillettes(d, "Paillettes", rgb(255, 215, 90), 14, 0.33)
	paillettes(d, "Etoiles", rgb(255, 240, 170), 5, 0.78, ETOILE)
end

-- Mythique : aura rose qui pulse, traînée quand il bouge
RARETES.Mythique = function(d)
	local sol = attache(d, "SolLueur")
	anneau(sol, rgb(255, 110, 200), 10, 1.2)
	local aura = attache(d, "Aura")
	halo(aura, rgb(255, 90, 190), 9, 0.5, 2.5)
	lumiere(aura, rgb(255, 110, 200), 8, 1.5)
	paillettes(d, "Paillettes", rgb(255, 140, 215), 16, 0.36)
	paillettes(d, "Etoiles", rgb(255, 210, 240), 6, 0.78, ETOILE)
	local haut = attache(d, "TraineeHaut", Vector3.new(0, 0.8, 0))
	local bas = attache(d, "TraineeBas", Vector3.new(0, -0.8, 0))
	local t = Instance.new("Trail")
	t.Name = "Trainee"
	t.Attachment0 = haut
	t.Attachment1 = bas
	t.Color = ColorSequence.new(rgb(255, 140, 215), rgb(180, 120, 255))
	t.LightEmission = 1
	t.Lifetime = 0.5
	t.Transparency = seq(0, 0.3, 1, 1)
	t.FaceCamera = true
	t.Parent = d
end

-- Secret : couleurs qui changent (cyan, violet, rose), rayons à l'envers, étoiles blanches
RARETES.Secret = function(d)
	local arc = ColorSequence.new({
		ColorSequenceKeypoint.new(0, rgb(110, 231, 255)),
		ColorSequenceKeypoint.new(0.5, rgb(160, 120, 255)),
		ColorSequenceKeypoint.new(1, rgb(255, 130, 210)),
	})
	local sol = attache(d, "SolLueur")
	anneau(sol, rgb(110, 231, 255), 10, 1.2)
	local aura = attache(d, "Aura")
	halo(aura, arc, 9, 0.45)
	rayons(aura, arc, -35)
	lumiere(aura, rgb(120, 200, 255), 8, 1.5)
	paillettes(d, "Paillettes", arc, 22, 0.36)
	paillettes(d, "Etoiles", rgb(255, 255, 255), 10, 0.65, ETOILE)
end

-- Construction
local effets = game:GetService("ReplicatedStorage").Assets.Effets
local racine = effets:FindFirstChild("Raretes")
if racine then
	racine:Destroy()
end
racine = Instance.new("Folder")
racine.Name = "Raretes"
local bilan = {}
for nom, faire in RARETES do
	local d = Instance.new("Folder")
	d.Name = nom
	faire(d)
	d.Parent = racine
	table.insert(bilan, nom .. "=" .. #d:GetDescendants())
end
racine.Parent = effets
table.sort(bilan)
return table.concat(bilan, ", ")
