-- Notifications : messages du serveur (Remotes.Notif) affichés en petits bandeaux en haut de l'écran, sous l'annonce
-- au serveur, avec un son : `ui_erreur` pour un refus (genre « erreur » : pas assez d'argent, enclos plein…),
-- `ui_notification` sinon (achat fait, cadeau reçu…). Sons et musique.md (Interface), T-406.
-- Les bandeaux s'empilent (les plus récents en haut), NOTIF_MAX au plus ; un même message reçu deux fois de suite
-- relance le bandeau au lieu d'en ajouter un.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("Remotes"))
local Sons = require(Shared:WaitForChild("Config"):WaitForChild("Sons"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local Audio = require(script.Parent:WaitForChild("Audio"))

local player = Players.LocalPlayer

local POLICE = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Bold)
local CONTOUR = Color3.fromHex("1B1B2F")
local FOND_INFO = Color3.fromHex("2A2D3A")
local FOND_ERREUR = Color3.fromHex("D93A3A")

local Notifications = {}

type Bandeau = { cadre: Frame, texte: string, jeton: {} }

local liste: Frame
local bandeaux: { Bandeau } = {}
local ordre = 0

local function retirer(b: Bandeau)
	local i = table.find(bandeaux, b)
	if not i then
		return
	end
	table.remove(bandeaux, i)
	local t = TweenService:Create(b.cadre, TweenInfo.new(0.25), { BackgroundTransparency = 1 })
	for _, d in b.cadre:GetDescendants() do
		if d:IsA("TextLabel") then
			TweenService:Create(d, TweenInfo.new(0.25), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		elseif d:IsA("UIStroke") then
			TweenService:Create(d, TweenInfo.new(0.25), { Transparency = 1 }):Play()
		end
	end
	t.Completed:Connect(function()
		b.cadre:Destroy()
	end)
	t:Play()
end

-- Garde le bandeau DUREE secondes à partir de maintenant (un nouveau jeton annule l'ancienne fin)
local function programmerFin(b: Bandeau)
	local jeton = {}
	b.jeton = jeton
	task.delay(Sons.NOTIF_DUREE, function()
		if b.jeton == jeton then
			retirer(b)
		end
	end)
end

local function afficher(message: string, erreur: boolean)
	Audio.ui(if erreur then "Erreur" else "Notification")
	-- Même message que le plus récent : on le relance au lieu d'empiler
	local dernier = bandeaux[#bandeaux]
	if dernier and dernier.texte == message then
		Interface.rebond(dernier.cadre, 1.08)
		programmerFin(dernier)
		return
	end
	while #bandeaux >= Sons.NOTIF_MAX do
		retirer(bandeaux[1])
	end

	ordre -= 1
	local cadre = Instance.new("Frame")
	cadre.Name = "Notif"
	cadre.AutomaticSize = Enum.AutomaticSize.XY
	cadre.BackgroundColor3 = if erreur then FOND_ERREUR else FOND_INFO
	cadre.LayoutOrder = ordre
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0, 10)
	coin.Parent = cadre
	local bord = Instance.new("UIStroke")
	bord.Thickness = 3
	bord.Color = CONTOUR
	bord.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	bord.Parent = cadre
	local marge = Instance.new("UIPadding")
	marge.PaddingTop = UDim.new(0, 6)
	marge.PaddingBottom = UDim.new(0, 6)
	marge.PaddingLeft = UDim.new(0, 14)
	marge.PaddingRight = UDim.new(0, 14)
	marge.Parent = cadre
	local texte = Instance.new("TextLabel")
	texte.BackgroundTransparency = 1
	texte.AutomaticSize = Enum.AutomaticSize.XY
	texte.FontFace = POLICE
	texte.TextSize = 20
	texte.TextColor3 = Color3.new(1, 1, 1)
	texte.TextStrokeTransparency = 0
	texte.TextStrokeColor3 = CONTOUR
	texte.Text = message
	texte.Parent = cadre
	cadre.Parent = liste

	local b: Bandeau = { cadre = cadre, texte = message, jeton = {} }
	table.insert(bandeaux, b)
	Interface.rebond(cadre, 1.12)
	programmerFin(b)
end

function Notifications.demarrer()
	local ecran = Instance.new("ScreenGui")
	ecran.Name = "Notifications"
	ecran.ResetOnSpawn = false
	ecran.DisplayOrder = 20
	ecran.Parent = player:WaitForChild("PlayerGui")

	liste = Instance.new("Frame")
	liste.Name = "Liste"
	liste.BackgroundTransparency = 1
	liste.AnchorPoint = Vector2.new(0.5, 0)
	liste.Position = UDim2.new(0.5, 0, 0, Sons.NOTIF_HAUT)
	liste.Size = UDim2.fromOffset(600, 0)
	liste.AutomaticSize = Enum.AutomaticSize.Y
	liste.Parent = ecran
	local echelle = Instance.new("UIScale")
	echelle.Name = "Echelle"
	echelle.Parent = liste
	Interface.suivreEchelle(echelle)
	local disposition = Instance.new("UIListLayout")
	disposition.SortOrder = Enum.SortOrder.LayoutOrder
	disposition.HorizontalAlignment = Enum.HorizontalAlignment.Center
	disposition.Padding = UDim.new(0, 6)
	disposition.Parent = liste

	Remotes.Notif.OnClientEvent:Connect(function(message: string, genre: string?)
		if type(message) == "string" and message ~= "" then
			afficher(message, genre == "erreur")
		end
	end)
end

return Notifications
