--!nocheck
-- T-403 : effets des tailles, dans ReplicatedStorage.Assets.Effets.Tailles (les mutations : vfx_mutations.luau, H-043).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace les effets.
--
-- Tailles (Geant, Colossal, Titan ; rien pour Normale, Grand, Enorme) : enfants à cloner dans « Corps ».
--   - « TailleSol » (Attachment) : se place juste au-dessus du sol,
--     Position = corps.PivotOffset.Position + Vector3.new(0, 0.2, 0), avant Model:ScaleTo. Contient l'ombre
--     (permanente) et « Poussiere » (Rate 0 : le code l'émet quand l'animal retombe d'un bond).
--   - L'échelle du modèle (Model:ScaleTo) suit le tableau des tailles de Conception/Animaux.md.
-- Noms préfixés « Taille » pour ne pas se mélanger aux effets de rareté (Contrats).
-- Réglés pour un animal de base (4 à 6 studs) en plein jour ; Model:ScaleTo agrandit aussi les particules.

local FUMEE = "rbxasset://textures/particles/smoke_main.dds"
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
local function couleurs(...)
	local t = { ... }
	if #t == 1 then
		return typeof(t[1]) == "ColorSequence" and t[1] or ColorSequence.new(t[1])
	end
	local k = {}
	for i, c in t do
		table.insert(k, ColorSequenceKeypoint.new((i - 1) / (#t - 1), c))
	end
	return ColorSequence.new(k)
end

local function attache(dossier, nom)
	local a = Instance.new("Attachment")
	a.Name = nom
	a.Parent = dossier
	return a
end

-- Émetteur de base ; « opts » remplace les réglages voulus
local function emetteur(parent, nom, opts)
	local p = Instance.new("ParticleEmitter")
	p.Name = nom
	p.LightInfluence = 0
	for k, v in opts do
		p[k] = v
	end
	p.Parent = parent
	return p
end

-- Tailles au-delà de Géant : ombre plus marquée au sol, poussière quand l'animal retombe
local TAILLES = {
	Geant = { ombre = 0.4, poussiere = 14 },
	Colossal = { ombre = 0.3, poussiere = 20 },
	Titan = { ombre = 0.2, poussiere = 28 },
}

local function faireTaille(d, reglage)
	local sol = attache(d, "TailleSol")
	emetteur(sol, "Ombre", {
		Texture = FUMEE,
		Color = couleurs(rgb(20, 25, 20)),
		LightEmission = 0,
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
		EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(0.01, 0.01),
		Rate = 2,
		Lifetime = NumberRange.new(2, 2),
		Size = seq(0, 5.5, 1, 5.5),
		Transparency = seq(0, 1, 0.25, reglage.ombre, 0.75, reglage.ombre, 1, 1),
		LockedToPart = true,
		ZOffset = -0.5,
	})
	emetteur(sol, "Poussiere", {
		Texture = FUMEE,
		Color = couleurs(rgb(225, 215, 190)),
		LightInfluence = 0.6,
		Rate = 0,
		Lifetime = NumberRange.new(0.8, 1.2),
		Speed = NumberRange.new(4, 7),
		Drag = 3,
		SpreadAngle = Vector2.new(5, 180),
		EmissionDirection = Enum.NormalId.Right,
		Acceleration = Vector3.new(0, 1, 0),
		Size = seq(0, 0.8, 1, 2.2),
		Transparency = seq(0, 0.35, 1, 1),
		Rotation = NumberRange.new(0, 360),
	}):SetAttribute("Nombre", reglage.poussiere)
	emetteur(sol, "Onde", {
		Texture = ONDE,
		Color = couleurs(rgb(235, 225, 200)),
		LightEmission = 0.3,
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
		EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(0.01, 0.01),
		Rate = 0,
		Lifetime = NumberRange.new(0.5, 0.5),
		Size = seq(0, 1, 1, 7),
		Transparency = seq(0, 0.3, 1, 1),
		LockedToPart = true,
	}):SetAttribute("Nombre", 1)
end

-- Construction
local effets = game:GetService("ReplicatedStorage").Assets.Effets
local ancien = effets:FindFirstChild("Tailles")
if ancien then
	ancien:Destroy()
end
local bilan = {}

local tailles = Instance.new("Folder")
tailles.Name = "Tailles"
for nom, reglage in TAILLES do
	local d = Instance.new("Folder")
	d.Name = nom
	faireTaille(d, reglage)
	d.Parent = tailles
	table.insert(bilan, nom .. "=" .. #d:GetDescendants())
end
tailles.Parent = effets

table.sort(bilan)
return table.concat(bilan, ", ")
