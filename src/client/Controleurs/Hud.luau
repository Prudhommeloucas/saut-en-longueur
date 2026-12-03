-- Hud : messages du serveur (événement Notif) et « +1 » d'entraînement au-dessus de la tête.
-- Provisoire : l'écran est encore créé par le code ; il sera construit dans Studio (T-307).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Textes = require(Shared:WaitForChild("Config"):WaitForChild("Textes"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))

local player = Players.LocalPlayer

local Hud = {}

local gui: ScreenGui
local lblNotif: TextLabel
local finNotif = 0

local function construire()
	gui = Instance.new("ScreenGui")
	gui.Name = "HudMessages"
	gui.ResetOnSpawn = false
	gui.Parent = player:WaitForChild("PlayerGui")

	lblNotif = Instance.new("TextLabel")
	lblNotif.Name = "Notif"
	lblNotif.AnchorPoint = Vector2.new(0.5, 0.5)
	lblNotif.Position = UDim2.fromScale(0.5, 0.78)
	lblNotif.Size = UDim2.fromScale(0.6, 0.05)
	lblNotif.BackgroundTransparency = 1
	lblNotif.Font = Enum.Font.Arcade
	lblNotif.TextScaled = true
	lblNotif.TextColor3 = Color3.new(1, 1, 1)
	lblNotif.TextStrokeTransparency = 0
	lblNotif.Text = ""
	lblNotif.Parent = gui
end

-- Petit "+1" qui s'envole au-dessus de la tête pendant l'entraînement
local function popup(message: string, couleur: Color3)
	local char = player.Character
	local tete = char and char:FindFirstChild("Head")
	if not tete then
		return
	end
	local bg = Instance.new("BillboardGui")
	bg.Size = UDim2.fromScale(4, 1.5)
	bg.StudsOffset = Vector3.new(math.random(-15, 15) / 10, 2, 0)
	bg.AlwaysOnTop = true
	bg.Adornee = tete
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.Arcade
	t.TextScaled = true
	t.TextColor3 = couleur
	t.TextStrokeTransparency = 0
	t.Text = message
	t.Parent = bg
	bg.Parent = gui
	local info = TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(bg, info, { StudsOffset = bg.StudsOffset + Vector3.new(0, 3, 0) }):Play()
	TweenService:Create(t, info, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	task.delay(0.85, function()
		bg:Destroy()
	end)
end

local function suivreGain(attr: string, couleur: Color3)
	local ancien = player:GetAttribute(attr)
	player:GetAttributeChangedSignal(attr):Connect(function()
		local nouveau = player:GetAttribute(attr)
		-- Pas de « + » pour un saut de valeur (chargement des données)
		if ancien and nouveau and nouveau > ancien and nouveau - ancien <= 1000 then
			local gain = math.floor((nouveau - ancien) * 10 + 0.5) / 10
			popup(string.format(Textes.GAIN_STAT, Nombres.abreger(gain)), couleur)
		end
		ancien = nouveau
	end)
end

function Hud.demarrer()
	construire()
	suivreGain("Puissance", Color3.fromRGB(255, 120, 120))
	suivreGain("Vitesse", Color3.fromRGB(130, 180, 255))

	Remotes.Notif.OnClientEvent:Connect(function(message)
		finNotif = os.clock() + 3
		lblNotif.Text = message
	end)
	RunService.Heartbeat:Connect(function()
		if os.clock() > finNotif then
			lblNotif.Text = ""
		end
	end)
end

return Hud
