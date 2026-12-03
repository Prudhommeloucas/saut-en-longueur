-- PanneauPuissance (provisoire, T-303) : réglage de la puissance du saut, sous les stats à gauche. Curseur de la
-- puissance de départ au maximum, bouton MAX, sous-zone d'atterrissage en direct. C'est le seul réglage qui change
-- la distance du saut ([[Saut]]). Caché pendant un saut. Sera refait avec le HUD (T-307).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local SautConfig = require(Config:WaitForChild("Saut"))
local Squat = require(Config:WaitForChild("Squat"))
local Textes = require(Config:WaitForChild("Textes"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Map = require(Shared:WaitForChild("Util"):WaitForChild("Map"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))

local player = Players.LocalPlayer
local MIN = Squat.PUISSANCE_DEPART

local Panneau = {}

local gui: ScreenGui
local lblTitre: TextLabel, lblArrivee: TextLabel
local barre: Frame, rempli: Frame, bouton: Frame
local valeur = MIN
local glisse = false

local function maximum(): number
	local max = player:GetAttribute("PuissanceMax")
	return math.max(MIN, if type(max) == "number" then max else MIN)
end

local function afficher(v: number)
	valeur = v
	local max = maximum()
	local part = if max > MIN then (v - MIN) / (max - MIN) else 1
	lblTitre.Text = string.format(Textes.PUISSANCE_REGLAGE, Nombres.abreger(v), Nombres.abreger(max))
	rempli.Size = UDim2.fromScale(part, 1)
	bouton.Position = UDim2.fromScale(part, 0.5)
	local _, sz = Map.atterrissage(v)
	lblArrivee.Text = if sz
		then string.format(
			Textes.PUISSANCE_ATTERRISSAGE,
			sz:GetAttribute("Zone") or 0,
			sz:GetAttribute("SousZone") or 0
		)
		else Textes.PUISSANCE_ATTERRISSAGE_INCONNU
end

local function majDepuisServeur()
	if not glisse then
		afficher(SautConfig.puissanceUtilisee(player:GetAttribute("PuissanceChoisie"), maximum(), MIN))
	end
end

local function regler(x: number)
	local part = math.clamp((x - barre.AbsolutePosition.X) / math.max(1, barre.AbsoluteSize.X), 0, 1)
	afficher(math.floor(MIN + part * (maximum() - MIN) + 0.5))
end

local function estAppui(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function construire()
	gui = Instance.new("ScreenGui")
	gui.Name = "PanneauPuissance"
	gui.ResetOnSpawn = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local cadre = Instance.new("Frame")
	cadre.Name = "Cadre"
	cadre.Position = UDim2.new(0, 12, 0.5, 52)
	cadre.Size = UDim2.fromOffset(210, 92)
	cadre.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
	cadre.BackgroundTransparency = 0.3
	cadre.Parent = gui
	Instance.new("UICorner", cadre).CornerRadius = UDim.new(0, 10)

	local function label(y: number, taille: number): TextLabel
		local t = Instance.new("TextLabel")
		t.Position = UDim2.fromOffset(12, y)
		t.Size = UDim2.new(1, -24, 0, 22)
		t.BackgroundTransparency = 1
		t.Font = Enum.Font.FredokaOne
		t.TextSize = taille
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextColor3 = Color3.new(1, 1, 1)
		t.Parent = cadre
		return t
	end
	lblTitre = label(6, 18)
	lblArrivee = label(64, 15)
	lblArrivee.TextColor3 = Color3.fromRGB(200, 220, 255)

	barre = Instance.new("Frame")
	barre.Name = "Barre"
	barre.Position = UDim2.fromOffset(14, 38)
	barre.Size = UDim2.new(1, -86, 0, 14)
	barre.BackgroundColor3 = Color3.fromRGB(60, 60, 75)
	barre.Active = true
	barre.Parent = cadre
	Instance.new("UICorner", barre).CornerRadius = UDim.new(1, 0)

	rempli = Instance.new("Frame")
	rempli.BackgroundColor3 = Color3.fromRGB(255, 120, 120)
	rempli.Parent = barre
	Instance.new("UICorner", rempli).CornerRadius = UDim.new(1, 0)

	bouton = Instance.new("Frame")
	bouton.AnchorPoint = Vector2.new(0.5, 0.5)
	bouton.Size = UDim2.fromOffset(22, 22)
	bouton.BackgroundColor3 = Color3.new(1, 1, 1)
	bouton.ZIndex = 2
	bouton.Parent = barre
	Instance.new("UICorner", bouton).CornerRadius = UDim.new(1, 0)

	local max = Instance.new("TextButton")
	max.Name = "Max"
	max.AnchorPoint = Vector2.new(1, 0)
	max.Position = UDim2.new(1, -10, 0, 32)
	max.Size = UDim2.fromOffset(56, 26)
	max.BackgroundColor3 = Color3.fromRGB(70, 190, 90)
	max.Font = Enum.Font.FredokaOne
	max.TextSize = 16
	max.TextColor3 = Color3.new(1, 1, 1)
	max.Text = Textes.PUISSANCE_MAX
	max.Parent = cadre
	Instance.new("UICorner", max).CornerRadius = UDim.new(0, 8)

	max.Activated:Connect(function()
		afficher(maximum())
		Remotes.ChoisirPuissance:FireServer(maximum())
	end)
	barre.InputBegan:Connect(function(input)
		if estAppui(input) then
			glisse = true
			regler(input.Position.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if
			glisse
			and (
				input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			regler(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if glisse and estAppui(input) then
			glisse = false
			Remotes.ChoisirPuissance:FireServer(valeur)
		end
	end)
end

-- Montre ou cache le panneau (caché pendant un saut)
function Panneau.montrer(visible: boolean)
	gui.Enabled = visible
	glisse = false
	if visible then
		majDepuisServeur()
	end
end

function Panneau.demarrer()
	construire()
	player:GetAttributeChangedSignal("PuissanceMax"):Connect(majDepuisServeur)
	player:GetAttributeChangedSignal("PuissanceChoisie"):Connect(majDepuisServeur)
	majDepuisServeur()
end

return Panneau
