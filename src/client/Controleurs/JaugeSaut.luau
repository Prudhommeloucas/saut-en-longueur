-- JaugeSaut (T-303) : écran HudSaut, la jauge verticale au centre de l'écran pendant le mode saut. Le curseur monte
-- et descend ; au clic il s'arrête et montre « +bonus » ou « Parfait ! ». Effet fictif (D-27) : rien n'est envoyé
-- au serveur, la distance ne dépend que de la puissance choisie. Provisoire : construit par le code (T-307).
-- Style de la maquette « 2 · Jauge » de la planche Jackpot (T-502) : jauge épaisse avec reflet et zone « parfait »
-- pointillée, curseur blanc lumineux, « +14 » en or ou « PARFAIT ! » en vert, consigne en bas qui bat, bords sombres.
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
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local Style = require(script.Parent.Parent:WaitForChild("Style"))
local nouveau = Style.nouveau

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

local function bonus(h: number): number
	return math.floor(h * SautConfig.JAUGE_BONUS_MAX + 0.5)
end

local function construire()
	gui = Instance.new("ScreenGui")
	gui.Name = "HudSaut"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	-- Bords de l'écran assombris (vignette de la planche)
	for _, b in
		{
			{ UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.22), 90 },
			{ UDim2.fromScale(0, 0.78), UDim2.fromScale(1, 0.22), -90 },
			{ UDim2.fromScale(0, 0), UDim2.fromScale(0.2, 1), 0 },
			{ UDim2.fromScale(0.8, 0), UDim2.fromScale(0.2, 1), 180 },
		}
	do
		local bord = nouveau("Frame", {
			Name = "Vignette",
			Position = b[1],
			Size = b[2],
			BackgroundColor3 = Style.ENCRE,
			BackgroundTransparency = 0.55,
			BorderSizePixel = 0,
			ZIndex = 0,
		}, gui)
		nouveau("UIGradient", {
			Rotation = b[3],
			Transparency = NumberSequence.new(0, 1),
		}, bord)
	end

	-- Jauge épaisse : vert en haut, jaune, rouge en bas ; contour sombre, liseré clair, reflet en haut
	local barre = nouveau("Frame", {
		Name = "Jauge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.45),
		Size = UDim2.fromScale(0, 0.62),
		BackgroundColor3 = Style.BLANC,
	}, gui)
	nouveau("UIAspectRatioConstraint", {
		AspectRatio = 58 / 270,
		AspectType = Enum.AspectType.ScaleWithParentSize,
		DominantAxis = Enum.DominantAxis.Height, -- la hauteur fixe la largeur
	}, barre)
	nouveau("UICorner", { CornerRadius = UDim.new(1, 0) }, barre)
	nouveau("UIStroke", { Color = Style.ENCRE, Thickness = 4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, barre)
	nouveau("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("5EF08E")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("FFE24A")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("FF3B5C")),
		}),
	}, barre)
	local lisere = nouveau("Frame", {
		Name = "Lisere",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -6, 1, -6),
		BackgroundTransparency = 1,
	}, barre)
	nouveau("UICorner", { CornerRadius = UDim.new(1, 0) }, lisere)
	nouveau("UIStroke", { Color = Style.BLANC, Thickness = 3, Transparency = 0.65 }, lisere)
	local brillant = nouveau("Frame", {
		Name = "Brillant",
		Position = UDim2.new(0.1, 0, 0, 6),
		Size = UDim2.fromScale(0.8, 0.4),
		BackgroundColor3 = Style.BLANC,
		BorderSizePixel = 0,
	}, barre)
	nouveau("UICorner", { CornerRadius = UDim.new(1, 0) }, brillant)
	nouveau("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.45, 1) }, brillant)
	-- Quatre traits noirs en travers de la jauge, comme la première jauge (retour de Mathieu, 2026-12-16)
	for i = 1, 4 do
		nouveau("Frame", {
			Name = "Barre",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, i / 5),
			Size = UDim2.new(1, 0, 0, 4),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
		}, barre)
	end
	-- Zone « Parfait » en haut, sous un trait pointillé
	local pointilles = nouveau("Frame", {
		Name = "Parfait",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 1 - SautConfig.JAUGE_PARFAIT),
		Size = UDim2.new(0.86, 0, 0, 3),
		BackgroundTransparency = 1,
	}, barre)
	nouveau("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0.08, 0),
	}, pointilles)
	for _ = 1, 5 do
		nouveau("Frame", {
			Name = "Trait",
			Size = UDim2.fromScale(0.12, 1),
			BackgroundColor3 = Style.ENCRE,
			BorderSizePixel = 0,
		}, pointilles)
	end

	-- Curseur blanc lumineux, plus large que la jauge
	curseur = nouveau("Frame", {
		Name = "Curseur",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromScale(1.55, 0.06),
		BackgroundColor3 = Style.BLANC,
		ZIndex = 3,
	}, barre)
	nouveau("UICorner", { CornerRadius = UDim.new(1, 0) }, curseur)
	nouveau("UIStroke", { Color = Style.ENCRE, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, curseur)
	nouveau("UIGradient", { Rotation = 90, Color = ColorSequence.new(Style.BLANC, Color3.fromHex("DDE3F0")) }, curseur)
	local lueur = nouveau("Frame", {
		Name = "Lueur",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 12, 1, 12),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, curseur)
	nouveau("UICorner", { CornerRadius = UDim.new(1, 0) }, lueur)
	nouveau("UIStroke", { Color = Style.BLANC, Thickness = 6, Transparency = 0.55 }, lueur)

	-- « +14 » en or (« PARFAIT ! » en vert) à droite du curseur
	lblBonus = Style.texte("Bonus", Style.OR, 40, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(1, 14, 0.5, 0),
		Size = UDim2.fromOffset(240, 50),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
	}, curseur)

	-- Consigne en bas de l'écran, qui bat
	lblConsigne = Style.texte("Consigne", Style.BLANC, 30, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -40),
		Size = UDim2.fromOffset(700, 44),
	}, gui)
	local battement = nouveau("UIScale", { Name = "Battement" }, lblConsigne)
	TweenService:Create(
		battement,
		TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Scale = 1.12 }
	):Play()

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
	lblConsigne.Text = Style.majuscules(
		if Interface.manette()
			then string.format(Textes.SAUT_CONSIGNE_MANETTE, Interface.nomTouche(Enum.KeyCode.ButtonA))
			elseif
				UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
			then Textes.SAUT_CONSIGNE_TACTILE
			else Textes.SAUT_CONSIGNE
	)
	lblConsigne.Visible = true
	lblBonus.TextSize = 40
	lblBonus.TextColor3 = Style.OR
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
		lblBonus.Text = Style.majuscules(Textes.SAUT_PARFAIT)
		lblBonus.TextColor3 = Style.ARGENT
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
