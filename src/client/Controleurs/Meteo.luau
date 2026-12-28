-- Météo par biome (H-052) : flocons, braises, feuilles, sable, pluie, lucioles, étoiles filantes… autour de la caméra,
-- selon le biome de la zone du couloir sous le joueur (lu par Ambiance). Rien au spawn.
-- Deux Parts locales invisibles suivent la caméra (une au-dessus pour ce qui tombe ou flotte, une au-dessous pour
-- ce qui monte) ; les émetteurs d'un biome sont créés à sa première visite. En changeant de biome, les anciens
-- émetteurs s'arrêtent (leurs particules finissent leur vie) et les nouveaux démarrent. Réglages dans Config/Meteo.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Meteo"))
local Ambiance = require(script.Parent:WaitForChild("Ambiance"))

local Meteo = {}

local dessus: Part
local dessous: Part
local emetteurs: { [string]: { ParticleEmitter } } = {}
local biomeActuel: string? = nil

local function source(nom: string): Part
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p.Size = Vector3.new(Config.TAILLE, 1, Config.TAILLE)
	p.Parent = workspace
	return p
end

local function plage(t: { number }): NumberRange
	return NumberRange.new(t[1], t[2])
end

local function creer(biome: string): { ParticleEmitter }?
	local couches = Config.BIOMES[biome]
	if not couches then
		return nil
	end
	local tactile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local liste = {}
	for i, couche in couches do
		local g = Config.GENRES[couche.genre]
		if g then
			local e = Instance.new("ParticleEmitter")
			e.Name = biome .. i
			e.Texture = g.texture
			e.Color = ColorSequence.new(couche.couleur)
			e.LightEmission = g.lumiere or 0
			local t = (g.taille[1] + g.taille[2]) / 2
			e.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, t, (g.taille[2] - g.taille[1]) / 2),
				NumberSequenceKeypoint.new(1, t * (g.fin or 1)),
			})
			if g.scintille then
				e.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.2, 0.1),
					NumberSequenceKeypoint.new(0.4, 0.7),
					NumberSequenceKeypoint.new(0.6, 0.1),
					NumberSequenceKeypoint.new(0.8, 0.6),
					NumberSequenceKeypoint.new(1, 1),
				})
			else
				e.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.1, 0.1),
					NumberSequenceKeypoint.new(0.85, 0.1),
					NumberSequenceKeypoint.new(1, 1),
				})
			end
			e.Lifetime = plage(g.duree)
			e.Rate = couche.debit * (if tactile then Config.FACTEUR_TACTILE else 1)
			e.Speed = plage(g.vitesse)
			e.SpreadAngle = Vector2.new(g.ecart or 0, g.ecart or 0)
			e.Rotation = if g.etire then NumberRange.new(0) else NumberRange.new(0, 360)
			e.RotSpeed = NumberRange.new(-(g.rotation or 0), g.rotation or 0)
			e.Acceleration = g.acceleration or Vector3.zero
			e.EmissionDirection = if g.sens == "haut" then Enum.NormalId.Top else Enum.NormalId.Bottom
			e.Shape = Enum.ParticleEmitterShape.Box
			e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
			if g.etire then
				e.Orientation = Enum.ParticleOrientation.VelocityParallel
				e.Squash = NumberSequence.new(Config.ETIREMENT)
			end
			e.LockedToPart = false
			e.Enabled = false
			e.Parent = if g.sens == "haut" then dessous else dessus
			table.insert(liste, e)
		end
	end
	emetteurs[biome] = liste
	return liste
end

local function changer(biome: string?)
	if biome == biomeActuel then
		return
	end
	if biomeActuel and emetteurs[biomeActuel] then
		for _, e in emetteurs[biomeActuel] do
			e.Enabled = false
		end
	end
	biomeActuel = biome
	local liste = biome and (emetteurs[biome] or creer(biome))
	if liste then
		for _, e in liste do
			e.Enabled = true
		end
	end
end

function Meteo.demarrer()
	dessus = source("MeteoDessus")
	dessous = source("MeteoDessous")
	RunService.RenderStepped:Connect(function()
		changer(Ambiance.biome())
		if not biomeActuel then
			return
		end
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		local cf = camera.CFrame
		local avant = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
		local centre = cf.Position + (if avant.Magnitude > 0.01 then avant.Unit * Config.AVANCE else Vector3.zero)
		dessus.CFrame = CFrame.new(centre + Vector3.new(0, Config.HAUTEUR, 0))
		dessous.CFrame = CFrame.new(centre - Vector3.new(0, Config.PROFONDEUR, 0))
	end)
end

return Meteo
