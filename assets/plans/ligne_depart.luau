--!nocheck
-- Ligne de départ (H-004, H-005 puis H-006, 2026-12-17, P3) : bande de lumière blanche, droite et régulière, basse,
-- seulement sur la largeur de l'aire de saut, posée devant elle (son bord -X, côté spawn), sans déborder. Demande
-- de Mathieu d'après une capture d'un jeu de référence : on reprend l'idée (une lueur qui marque l'entrée du couloir),
-- rien de son image.
--   - Voile : Part invisible, sans collision ni requête, avec un SurfaceGui de chaque côté : blanc, plus dense au sol,
--     qui s'efface régulièrement en montant ; LightInfluence 0 : il brille de la même façon de jour comme de nuit.
--   - Reflet : SurfaceLight blanc tourné vers le spawn, qui éclaire un peu le sol devant la bande.
-- Pas de particules : la bande reste nette et égale sur toute la largeur.
-- Rien ne bloque le joueur ni les rayons du code (CanCollide, CanQuery et CanTouch à false).
--
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace tout. Construit :
--   Workspace.Map.Spawn.LigneDepart (Model) : Voile.

local Map = workspace:WaitForChild("Map")
local Spawn = Map:WaitForChild("Spawn")
local aire = Spawn:WaitForChild("AireSaut")

local BLANC = Color3.new(1, 1, 1)
local Z_MIN, Z_MAX = aire.Position.Z - aire.Size.Z / 2, aire.Position.Z + aire.Size.Z / 2 -- largeur de l'aire
local BAS = aire.Position.Y + aire.Size.Y / 2 - 0.3 -- un peu sous le sol du spawn : la bande part bien du sol
local HAUTEUR = 6
local X = aire.Position.X - aire.Size.X / 2 -- pile sur le bord de l'aire de saut, côté spawn

local ancien = Spawn:FindFirstChild("LigneDepart")
if ancien then
	ancien:Destroy()
end

local modele = Instance.new("Model")
modele.Name = "LigneDepart"

local largeur = Z_MAX - Z_MIN
local voile = Instance.new("Part")
voile.Name = "Voile"
voile.Anchored = true
voile.CanCollide = false
voile.CanQuery = false
voile.CanTouch = false
voile.CastShadow = false
voile.Transparency = 1
voile.Size = Vector3.new(0.2, HAUTEUR, largeur)
voile.Position = Vector3.new(X, BAS + HAUTEUR / 2, (Z_MIN + Z_MAX) / 2)
voile.Parent = modele

for _, face in { Enum.NormalId.Left, Enum.NormalId.Right } do
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Lueur" .. face.Name
	gui.Face = face
	gui.LightInfluence = 0
	gui.Brightness = 1.4
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 4
	local f = Instance.new("Frame")
	f.Name = "Degrade"
	f.Size = UDim2.fromScale(1, 1)
	f.BorderSizePixel = 0
	f.BackgroundColor3 = BLANC
	f.Parent = gui
	local g = Instance.new("UIGradient")
	g.Rotation = -90 -- du bas (0) vers le haut (1)
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5), -- peu dense : on voit le sol à travers
		NumberSequenceKeypoint.new(1, 1),
	})
	g.Parent = f
	gui.Parent = voile
end

local reflet = Instance.new("SurfaceLight")
reflet.Name = "Reflet"
reflet.Face = Enum.NormalId.Left
reflet.Color = BLANC
reflet.Brightness = 1
reflet.Range = 10
reflet.Angle = 120
reflet.Shadows = false
reflet.Parent = voile

modele.Parent = Spawn
return "LigneDepart : bande blanche de " .. largeur .. " studs sur " .. HAUTEUR .. ", à x = " .. X
