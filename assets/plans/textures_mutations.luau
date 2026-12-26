--!nocheck
-- H-043 : apparence des sept mutations. Une matière peinte (MaterialVariant) et un effet signature par mutation.
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace tout.
--   - MaterialService : trois variantes par mutation (Mut<Id>P, M, G), mêmes images, motif de plus en plus grand.
--     HabillageAnimal choisit selon la taille de l'animal.
--   - Effets : un dossier par mutation dans DESTINATION, réglé pour un animal de 6 studs de haut ; HabillageAnimal
--     agrandit les effets avec l'animal. Enfants directs → « Corps » ; « Parties » → les plus grandes pièces.
-- Images : assets/images/mutations/ (appretter.py et generer_particules.py).
local MaterialService = game:GetService("MaterialService")
-- Vitrine tant que KHALDI n'a pas validé ; ensuite ReplicatedStorage.Assets.Effets.Mutations
local DESTINATION = workspace.VitrineMutations.Effets

local MOTIFS = { P = 4, M = 10, G = 26 } -- studs par répétition de l'image
local POLI, MAT = 80281071324299, 106825035871842
-- Pas de carte de métal pour Doré : un métal pur ne montre que le reflet du ciel et devient orange terne.
local TEXTURES = {
	Dore = { couleur = 78770714950141, relief = 132257761214391, rugosite = POLI },
	Cristal = { couleur = 114439295507090, relief = 100404799003274, rugosite = POLI },
	Emeraude = { couleur = 77752447344396, relief = 97466954335497, rugosite = POLI, motif = 1.5 },
	Flamme = {
		couleur = 131949505668524,
		relief = 82400412136318,
		rugosite = MAT,
		lueur = 139333719316079,
		force = 1,
		motif = 0.7,
	},
	Foudre = { couleur = 122214849311711, relief = 124013199939365, rugosite = MAT, lueur = 87522443178171, force = 1 },
	Diamant = { couleur = 108515547535639, relief = 112852538141254, rugosite = POLI, motif = 1.8 },
	Galaxie = {
		couleur = 100692113661594,
		relief = 140549763544010,
		rugosite = MAT,
		lueur = 118531685088159,
		force = 1,
	},
}

local function image(id)
	return if id then Content.fromAssetId(id) else Content.none
end

for id, t in TEXTURES do
	for cle, studs in MOTIFS do
		local nom = "Mut" .. id .. cle
		local ancienne = MaterialService:FindFirstChild(nom)
		if ancienne then
			ancienne:Destroy()
		end
		local v = Instance.new("MaterialVariant")
		v.Name = nom
		v.BaseMaterial = Enum.Material.Plastic
		v.StudsPerTile = studs * (t.motif or 1)
		v.ColorMapContent = image(t.couleur)
		v.NormalMapContent = image(t.relief)
		v.RoughnessMapContent = image(t.rugosite)
		v.EmissiveMaskContent = image(t.lueur)
		v.EmissiveStrength = t.force or 0
		v.Parent = MaterialService
	end
end

local CARRE = "rbxasset://textures/particles/SquareParticle.png"
local ETOILE = "rbxassetid://71528672731786"
local FLOCON = "rbxassetid://107083313341372"
local GEMME = "rbxassetid://104890447297290"
local BRILLANT = "rbxassetid://134253428139418"
local FLAMME = "rbxassetid://129337270831993"
local ECLAIRS = "rbxassetid://131910946466503" -- planche 2 × 2
local DISQUE = "rbxassetid://139068408748631"

local rgb = Color3.fromRGB
local function seq(...)
	local t, k = { ... }, {}
	for i = 1, #t, 2 do
		table.insert(k, NumberSequenceKeypoint.new(t[i], t[i + 1]))
	end
	return NumberSequence.new(k)
end
local function couleurs(...)
	local t, k = { ... }, {}
	if #t == 1 then
		return ColorSequence.new(t[1])
	end
	for i, c in t do
		table.insert(k, ColorSequenceKeypoint.new((i - 1) / (#t - 1), c))
	end
	return ColorSequence.new(k)
end
-- Naît à la surface de la pièce et part vers l'extérieur ; « opts » remplace les réglages voulus
local function emetteur(parent, nom, opts)
	local p = Instance.new("ParticleEmitter")
	p.Name = nom
	p.LightInfluence = 0
	p.Speed = NumberRange.new(0)
	p.Shape = Enum.ParticleEmitterShape.Box
	p.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	p.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	for k, v in opts do
		p[k] = v
	end
	p.Parent = parent
end
local POP = seq(0, 0, 0.2, 1, 0.75, 1, 1, 0)
local function taille(t)
	local k = {}
	for _, p in POP.Keypoints do
		table.insert(k, NumberSequenceKeypoint.new(p.Time, p.Value * t))
	end
	return NumberSequence.new(k)
end
local function lumiere(parent, couleur)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows = couleur, 8, 1, false
	l.Parent = parent
end

-- Autour de l'animal : naît dans le corps, sort de tous les côtés et ralentit (une émission « Surface » ne part que
-- de la face du dessus et s'entasse sur le dos)
local function autour(parent, nom, opts)
	opts.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	opts.SpreadAngle = Vector2.new(180, 180)
	opts.Speed = opts.Speed or NumberRange.new(2.5, 4.5)
	opts.Drag = opts.Drag or 1.5
	emetteur(parent, nom, opts)
end

local EFFETS = {}

-- Doré : étoiles d'or qui brillent sur place, poussière d'or qui tombe
function EFFETS.Dore(corps, _, parties)
	emetteur(parties, "MutEtoiles", {
		Texture = ETOILE,
		Color = couleurs(rgb(255, 246, 190)),
		LightEmission = 0.4,
		Rate = 0.5,
		Lifetime = NumberRange.new(0.8, 1.1),
		Size = seq(0, 0, 0.5, 1.2, 1, 0),
		LockedToPart = true,
		ZOffset = 0.8,
	})
	autour(corps, "MutPoussiere", {
		Texture = CARRE,
		Color = couleurs(rgb(255, 220, 90), rgb(255, 176, 20)),
		Rate = 9,
		Lifetime = NumberRange.new(1, 1.5),
		Acceleration = Vector3.new(0, -3, 0),
		Size = seq(0, 0.2, 1, 0),
		Rotation = NumberRange.new(0, 90),
	})
end

-- Cristal : flocons qui tombent doucement autour de l'animal
function EFFETS.Cristal(corps)
	autour(corps, "MutFlocons", {
		Texture = FLOCON,
		Color = couleurs(rgb(255, 255, 255), rgb(190, 234, 255)),
		Rate = 6,
		Lifetime = NumberRange.new(2, 2.8),
		Acceleration = Vector3.new(0, -1.1, 0),
		Size = taille(0.5),
		Rotation = NumberRange.new(0, 60),
		RotSpeed = NumberRange.new(-50, 50),
	})
end

-- Émeraude : pierres taillées qui montent en flottant
function EFFETS.Emeraude(corps)
	autour(corps, "MutGemmes", {
		Texture = GEMME,
		Color = couleurs(rgb(190, 255, 215), rgb(110, 255, 170)),
		Rate = 5,
		Lifetime = NumberRange.new(1.8, 2.4),
		Acceleration = Vector3.new(0, 1.3, 0),
		Size = taille(0.45),
		Rotation = NumberRange.new(-25, 25),
		RotSpeed = NumberRange.new(-40, 40),
	})
end

-- Flamme : flammes sur le dos, braises qui montent
function EFFETS.Flamme(corps, centre)
	lumiere(centre, rgb(255, 140, 50))
	emetteur(corps, "MutFlammes", {
		Texture = FLAMME,
		Color = couleurs(rgb(255, 214, 70), rgb(255, 130, 24), rgb(226, 44, 16)),
		LightEmission = 0.15,
		Rate = 20,
		Lifetime = NumberRange.new(0.6, 0.9),
		Speed = NumberRange.new(2.5, 4),
		EmissionDirection = Enum.NormalId.Top,
		Size = seq(0, 0.8, 0.25, 1.7, 1, 0.3),
		Transparency = seq(0, 0.1, 0.7, 0.15, 1, 1),
		Rotation = NumberRange.new(-10, 10),
	})
	emetteur(corps, "MutBraises", {
		Texture = CARRE,
		Color = couleurs(rgb(255, 210, 80), rgb(240, 70, 20)),
		LightEmission = 0.3,
		Rate = 7,
		Lifetime = NumberRange.new(1, 1.6),
		Speed = NumberRange.new(1, 2),
		Acceleration = Vector3.new(0, 3, 0),
		Size = seq(0, 0.2, 1, 0),
	})
end

-- Foudre : éclairs cyan très brefs sur tout le corps, étincelles qui sautent
function EFFETS.Foudre(corps, centre, parties)
	lumiere(centre, rgb(90, 190, 255))
	emetteur(parties, "MutEclairs", {
		Texture = ECLAIRS,
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookStartRandom = true,
		Color = couleurs(rgb(130, 236, 255)),
		LightEmission = 0.5,
		Rate = 0.9,
		Lifetime = NumberRange.new(0.14, 0.24),
		Size = seq(0, 1.8, 1, 2.1),
		Transparency = seq(0, 0, 0.6, 0, 1, 1),
		Rotation = NumberRange.new(-50, 50),
		LockedToPart = true,
		ZOffset = 0.8,
	})
	autour(corps, "MutEtincelles", {
		Texture = CARRE,
		Color = couleurs(rgb(170, 240, 255), rgb(60, 140, 255)),
		LightEmission = 0.4,
		Rate = 9,
		Lifetime = NumberRange.new(0.3, 0.5),
		Speed = NumberRange.new(5, 8),
		Drag = 4,
		Size = seq(0, 0.2, 1, 0),
	})
end

-- Diamant : brillants irisés qui flottent, grands éclats blancs
function EFFETS.Diamant(corps, _, parties)
	autour(corps, "MutBrillants", {
		Texture = BRILLANT,
		Color = couleurs(rgb(255, 170, 220), rgb(255, 255, 255), rgb(130, 215, 255)),
		Rate = 5,
		Lifetime = NumberRange.new(1.8, 2.4),
		Size = taille(0.5),
		Rotation = NumberRange.new(-20, 20),
		RotSpeed = NumberRange.new(-30, 30),
	})
	emetteur(parties, "MutEclats", {
		Texture = ETOILE,
		Color = couleurs(rgb(255, 255, 255)),
		LightEmission = 0.6,
		Rate = 0.35,
		Lifetime = NumberRange.new(0.6, 0.8),
		Size = seq(0, 0, 0.5, 1.9, 1, 0),
		RotSpeed = NumberRange.new(40),
		LockedToPart = true,
		ZOffset = 0.8,
	})
end

-- Galaxie : disque d'étoiles qui tourne à plat autour du corps, étoiles colorées qui s'éloignent
function EFFETS.Galaxie(corps, centre)
	emetteur(centre, "MutDisque", {
		Texture = DISQUE,
		Color = couleurs(rgb(200, 70, 255), rgb(90, 90, 255), rgb(200, 70, 255)),
		LightEmission = 0.1,
		Rate = 0.5,
		Lifetime = NumberRange.new(6),
		Speed = NumberRange.new(0.01),
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
		EmissionDirection = Enum.NormalId.Top,
		Size = seq(0, 5.5, 1, 5.5),
		Transparency = seq(0, 1, 0.3, 0.25, 0.7, 0.25, 1, 1),
		RotSpeed = NumberRange.new(45),
		LockedToPart = true,
	})
	autour(corps, "MutAstres", {
		Texture = ETOILE,
		Color = couleurs(rgb(255, 255, 255), rgb(255, 150, 240), rgb(130, 170, 255)),
		LightEmission = 0.4,
		Rate = 6,
		Lifetime = NumberRange.new(1.4, 2),
		Size = taille(0.5),
	})
end

for id, faire in EFFETS do
	local ancien = DESTINATION:FindFirstChild(id)
	local couleur = ancien and ancien:GetAttribute("Couleur") -- couleur du nom dans les écrans : inchangée
	if ancien then
		ancien:Destroy()
	end
	local d = Instance.new("Folder")
	d.Name = id
	d:SetAttribute("Couleur", couleur)
	local centre = Instance.new("Attachment")
	centre.Name = "MutCentre"
	centre.Parent = d
	local parties = Instance.new("Folder")
	parties.Name = "Parties"
	faire(d, centre, parties)
	if #parties:GetChildren() > 0 then
		parties.Parent = d
	end
	d.Parent = DESTINATION
end
