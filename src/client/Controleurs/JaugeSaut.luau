-- JaugeSaut (T-303) : écran HudSaut, la jauge verticale au centre de l'écran pendant le mode saut. Le curseur monte
-- et descend ; au clic il s'arrête et montre « +bonus » ou « Parfait ! ». Effet fictif (D-27) : rien n'est envoyé
-- au serveur, la distance ne dépend que de la puissance choisie. Provisoire : construit par le code (T-307).
-- Sons (T-406) : un bourdonnement en boucle dont la hauteur suit le curseur, et un tintement sur « Parfait ! ».
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local SautConfig = require(Config:WaitForChild("Saut"))
local Sons = require(Config:WaitForChild("Sons"))
local Textes = require(Config:WaitForChild("Textes"))

local player = Players.LocalPlayer

local Jauge = {}

local gui: ScreenGui
local curseur: Frame
local lblBonus: TextLabel
local lblConsigne: TextLabel
local connexion: RBXScriptConnection?
local hauteur = 0
local sonCharge: Sound
local sonParfait: Sound

local function texte(parent: Instance, taille: number): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextSize = taille
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextStrokeTransparency = 0
	t.Parent = parent
	return t
end

local function arrondir(parent: Instance, epaisseur: number)
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(1, 0)
	coin.Parent = parent
	local trait = Instance.new("UIStroke")
	trait.Thickness = epaisseur
	trait.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	trait.Parent = parent
end

local function bonus(h: number): number
	return math.floor(h * SautConfig.JAUGE_BONUS_MAX + 0.5)
end

local function construire()
	gui = Instance.new("ScreenGui")
	gui.Name = "HudSaut"
	gui.ResetOnSpawn = false
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local barre = Instance.new("Frame")
	barre.Name = "Jauge"
	barre.AnchorPoint = Vector2.new(0.5, 0.5)
	barre.Position = UDim2.fromScale(0.5, 0.45)
	barre.Size = UDim2.fromScale(0, 0.55)
	barre.BackgroundColor3 = Color3.new(1, 1, 1)
	barre.Parent = gui
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 0.22
	ratio.AspectType = Enum.AspectType.ScaleWithParentSize
	ratio.DominantAxis = Enum.DominantAxis.Height -- la hauteur (55 % de l'écran) fixe la largeur
	ratio.Parent = barre
	arrondir(barre, 4)
	local degrade = Instance.new("UIGradient")
	degrade.Rotation = 90 -- vert en haut, rouge en bas
	degrade.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(90, 230, 90)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(240, 230, 80)),
		ColorSequenceKeypoint.new(0.75, Color3.fromRGB(250, 150, 60)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 60, 60)),
	})
	degrade.Parent = barre
	for i = 1, 4 do
		local trait = Instance.new("Frame")
		trait.AnchorPoint = Vector2.new(0, 0.5)
		trait.Position = UDim2.fromScale(0, i / 5)
		trait.Size = UDim2.new(1, 0, 0, 4)
		trait.BackgroundColor3 = Color3.new(0, 0, 0)
		trait.BorderSizePixel = 0
		trait.Parent = barre
	end

	curseur = Instance.new("Frame")
	curseur.Name = "Curseur"
	curseur.AnchorPoint = Vector2.new(0.5, 0.5)
	curseur.Size = UDim2.fromScale(1.3, 0.065)
	curseur.BackgroundColor3 = Color3.new(1, 1, 1)
	curseur.ZIndex = 2
	curseur.Parent = barre
	arrondir(curseur, 3)

	lblBonus = texte(curseur, 44)
	lblBonus.Name = "Bonus"
	lblBonus.AnchorPoint = Vector2.new(0, 0.5)
	lblBonus.Position = UDim2.new(1, 14, 0.5, 0)
	lblBonus.Size = UDim2.fromOffset(200, 50)
	lblBonus.TextXAlignment = Enum.TextXAlignment.Left

	lblConsigne = texte(barre, 40)
	lblConsigne.Name = "Consigne"
	lblConsigne.AnchorPoint = Vector2.new(0.5, 0)
	lblConsigne.Position = UDim2.new(0.5, 0, 1, 14)
	lblConsigne.Size = UDim2.fromOffset(600, 50)

	sonCharge = Instance.new("Sound")
	sonCharge.Name = "SonJaugeCharge"
	sonCharge.SoundId = Sons.JaugeCharge
	sonCharge.Volume = Sons.VOLUMES.JaugeCharge
	sonCharge.Looped = true
	sonCharge.Parent = SoundService
	sonParfait = Instance.new("Sound")
	sonParfait.Name = "SonJaugeParfait"
	sonParfait.SoundId = Sons.JaugeParfait
	sonParfait.Volume = Sons.VOLUMES.JaugeParfait
	sonParfait.Parent = SoundService
end

local function placer(h: number)
	hauteur = h
	sonCharge.PlaybackSpeed = Sons.JAUGE_VITESSE_BAS + h * (Sons.JAUGE_VITESSE_HAUT - Sons.JAUGE_VITESSE_BAS)
	curseur.Position = UDim2.fromScale(0.5, 1 - h)
	lblBonus.Text = string.format(Textes.SAUT_BONUS, bonus(h))
end

-- Montre la jauge, curseur en mouvement
function Jauge.afficher()
	lblConsigne.Text = if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
		then Textes.SAUT_CONSIGNE_TACTILE
		else Textes.SAUT_CONSIGNE
	lblConsigne.Visible = true
	lblBonus.TextSize = 44
	local debut = os.clock()
	if connexion then
		connexion:Disconnect()
	end
	connexion = RunService.RenderStepped:Connect(function()
		placer(0.5 - 0.5 * math.cos(2 * math.pi * (os.clock() - debut) / SautConfig.JAUGE_PERIODE))
	end)
	placer(0)
	gui.Enabled = true
	sonCharge:Play()
end

-- Arrête le curseur et montre le résultat (fictif) ; renvoie la hauteur, de 0 à 1
function Jauge.arreter(): number
	if connexion then
		connexion:Disconnect()
		connexion = nil
	end
	sonCharge:Stop()
	lblConsigne.Visible = false
	if hauteur >= SautConfig.JAUGE_PARFAIT then
		lblBonus.Text = Textes.SAUT_PARFAIT
		sonParfait:Play()
	end
	lblBonus.TextSize = 30
	TweenService:Create(lblBonus, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		TextSize = if hauteur >= SautConfig.JAUGE_PARFAIT then 60 else 52,
	}):Play()
	return hauteur
end

-- Hauteur actuelle du curseur, de 0 à 1 (saut automatique : passe « Saut automatique », T-701)
function Jauge.hauteur(): number
	return hauteur
end

function Jauge.cacher()
	if connexion then
		connexion:Disconnect()
		connexion = nil
	end
	sonCharge:Stop()
	gui.Enabled = false
end

function Jauge.demarrer()
	construire()
end

return Jauge
