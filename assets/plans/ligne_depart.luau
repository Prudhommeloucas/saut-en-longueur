--!nocheck
-- Ligne de départ (H-004, 2026-12-16, P3) : voile rose lumineux en travers de l'ouverture du couloir, sur le bord +X
-- de l'aire de saut (la ligne de départ, Contrats), d'un mur du spawn à l'autre. Demande de Mathieu d'après une capture
-- d'un jeu de référence : on reprend l'idée (une lueur qui marque l'entrée du couloir), rien de son image.
--   - Voile : Part invisible, sans collision ni requête, avec un SurfaceGui de chaque côté (dégradé rose, plus dense au
--     sol, qui s'efface en montant) ; LightInfluence 0 : il brille de la même façon de jour comme de nuit.
--   - Brume : grosses bulles roses très transparentes qui montent doucement le long de la ligne (ParticleEmitter).
--   - Étincelles : petits points blancs et roses qui montent, pour que la ligne vive.
--   - Reflet : SurfaceLight rose tourné vers le spawn, qui teinte un peu le sol devant l'aire.
-- Rien ne bloque le joueur ni les rayons du code (CanCollide, CanQuery et CanTouch à false).
--
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace tout. Construit :
--   Workspace.Map.Spawn.LigneDepart (Model) : Voile, Brume.

local Map = workspace:WaitForChild("Map")
local Spawn = Map:WaitForChild("Spawn")
local aire = Spawn:WaitForChild("AireSaut")

local ROSE = Color3.fromRGB(255, 92, 168)
local ROSE_CLAIR = Color3.fromRGB(255, 190, 222)
local Z_MIN, Z_MAX = 1066, 1234 -- ouverture du couloir entre les deux murs du spawn (BarriereCouloir comprises)
local BAS = aire.Position.Y + aire.Size.Y / 2 - 6 -- un peu sous le sol du spawn : la lueur sort du bord
local HAUTEUR = 34
local LIGNE = aire.Position.X + aire.Size.X / 2

local ancien = Spawn:FindFirstChild("LigneDepart")
if ancien then
	ancien:Destroy()
end

local modele = Instance.new("Model")
modele.Name = "LigneDepart"

local function partie(nom: string, taille: Vector3, position: Vector3): Part
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p.Size = taille
	p.Position = position
	p.Parent = modele
	return p
end

local largeur = Z_MAX - Z_MIN
local centreZ = (Z_MIN + Z_MAX) / 2

-- Voile en dégradé, visible des deux côtés
local voile = partie("Voile", Vector3.new(0.2, HAUTEUR, largeur), Vector3.new(LIGNE + 0.5, BAS + HAUTEUR / 2, centreZ))
for _, face in { Enum.NormalId.Left, Enum.NormalId.Right } do
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Lueur" .. face.Name
	gui.Face = face
	gui.LightInfluence = 0
	gui.Brightness = 1.6
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 4
	gui.ZOffset = 0
	local f = Instance.new("Frame")
	f.Name = "Degrade"
	f.Size = UDim2.fromScale(1, 1)
	f.BorderSizePixel = 0
	f.BackgroundColor3 = Color3.new(1, 1, 1)
	f.Parent = gui
	local g = Instance.new("UIGradient")
	g.Rotation = -90 -- du bas (0) vers le haut (1)
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, ROSE_CLAIR),
		ColorSequenceKeypoint.new(0.3, ROSE),
		ColorSequenceKeypoint.new(1, ROSE),
	})
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35),
		NumberSequenceKeypoint.new(0.25, 0.5),
		NumberSequenceKeypoint.new(0.6, 0.82),
		NumberSequenceKeypoint.new(1, 1),
	})
	g.Parent = f
	gui.Parent = voile
end

-- Reflet rose sur le sol du spawn, devant l'aire
local reflet = Instance.new("SurfaceLight")
reflet.Name = "Reflet"
reflet.Face = Enum.NormalId.Left
reflet.Color = ROSE
reflet.Brightness = 1.5
reflet.Range = 14
reflet.Angle = 120
reflet.Shadows = false
reflet.Parent = voile

-- Brume et étincelles, le long de la ligne, au ras du sol du spawn
local brume = partie("Brume", Vector3.new(2, 1, largeur - 8), Vector3.new(LIGNE + 0.5, BAS + 6, centreZ))

local nuage = Instance.new("ParticleEmitter")
nuage.Name = "Nuage"
nuage.Color = ColorSequence.new(ROSE_CLAIR, ROSE)
nuage.LightEmission = 0.6
nuage.LightInfluence = 0
nuage.Size = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 6),
	NumberSequenceKeypoint.new(1, 12),
})
nuage.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.3, 0.8),
	NumberSequenceKeypoint.new(1, 1),
})
nuage.Lifetime = NumberRange.new(4, 6)
nuage.Rate = 10
nuage.Speed = NumberRange.new(1, 2.5)
nuage.SpreadAngle = Vector2.new(10, 10)
nuage.EmissionDirection = Enum.NormalId.Top
nuage.Rotation = NumberRange.new(0, 360)
nuage.RotSpeed = NumberRange.new(-10, 10)
nuage.Shape = Enum.ParticleEmitterShape.Box
nuage.Parent = brume

local etincelles = Instance.new("ParticleEmitter")
etincelles.Name = "Etincelles"
etincelles.Color = ColorSequence.new(Color3.new(1, 1, 1), ROSE)
etincelles.LightEmission = 1
etincelles.LightInfluence = 0
etincelles.Size = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.35),
	NumberSequenceKeypoint.new(1, 0),
})
etincelles.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.2),
	NumberSequenceKeypoint.new(1, 1),
})
etincelles.Lifetime = NumberRange.new(2, 3.5)
etincelles.Rate = 14
etincelles.Speed = NumberRange.new(3, 6)
etincelles.SpreadAngle = Vector2.new(15, 15)
etincelles.EmissionDirection = Enum.NormalId.Top
etincelles.Shape = Enum.ParticleEmitterShape.Box
etincelles.Parent = brume

modele.Parent = Spawn
return "LigneDepart : voile de " .. largeur .. " studs sur " .. HAUTEUR .. ", à x = " .. LIGNE
