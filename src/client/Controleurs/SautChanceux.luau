-- Saut chanceux et chance du serveur (T-702, Config/Produits, Conception/Monétisation.md). Provisoire : construit par
-- le code (ScreenGui SautChanceux), style à reprendre à T-502.
-- Offre « × 100 CHANCE » en haut à droite, pendant la jauge du saut (écran HudSaut) : avec des sauts en réserve
-- (attribut SautsChanceux), elle active ou coupe leur dépense, un par saut (attribut SautChanceuxActif, posé par le
-- serveur) ; sans réserve, elle propose l'achat d'un saut chanceux, activé dès qu'il arrive. Cachée là où les
-- tirages payants sont interdits (attribut TiragesPayantsInterdits).
-- Badge de la chance du serveur en haut au centre tant qu'elle dure : multiplicateur, temps restant, acheteur.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Produits = require(Config:WaitForChild("Produits"))
local Textes = require(Config:WaitForChild("Textes"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))

local player = Players.LocalPlayer

local POLICE = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Bold)
local VIOLET = Color3.fromHex("944FFF")
local VIOLET_FONCE = Color3.fromHex("4C00D6")
local VERT = Color3.fromHex("2BD94A")
local CONTOUR = Color3.fromHex("1B1B2F")

local SautChanceux = {}

local offre: TextButton
local titre: TextLabel
local sousTitre: TextLabel
local badge: TextLabel
local jauge: ScreenGui?
local achatEnCours = false -- achat d'un saut lancé depuis l'offre : l'activer dès qu'il arrive

local function texte(parent: Instance, taille: number): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.FontFace = POLICE
	t.TextSize = taille
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextStrokeTransparency = 0
	t.TextStrokeColor3 = CONTOUR
	t.Parent = parent
	return t
end

local function reserve(): number
	local n = player:GetAttribute("SautsChanceux")
	return if type(n) == "number" then n else 0
end

local function maj()
	local permis = player:GetAttribute("TiragesPayantsInterdits") == false
	offre.Visible = permis and jauge ~= nil and jauge.Enabled
	local actif = player:GetAttribute("SautChanceuxActif") == true
	titre.Text = string.format(Textes.SAUT_CHANCEUX, Produits.SAUT_CHANCEUX)
	if actif then
		sousTitre.Text = Textes.SAUT_CHANCEUX_ACTIF .. " · " .. string.format(Textes.SAUT_CHANCEUX_RESERVE, reserve())
	elseif reserve() > 0 then
		sousTitre.Text = string.format(Textes.SAUT_CHANCEUX_RESERVE, reserve())
	else
		sousTitre.Text = string.format(Textes.BOUTIQUE_PRIX, Produits.LISTE.SautChanceux.prix)
	end
	offre.BackgroundColor3 = if actif then VERT else VIOLET
end

local function duree(s: number): string
	s = math.max(math.floor(s), 0)
	return string.format("%d:%02d", s // 60, s % 60)
end

local function majBadge()
	local m = Produits.chanceServeur()
	local fin = Workspace:GetAttribute("ChanceServeurFin")
	badge.Visible = m > 1 and type(fin) == "number"
	if badge.Visible then
		badge.Text = string.format(Textes.CHANCE_SERVEUR, m)
			.. "  "
			.. duree((fin :: number) - Workspace:GetServerTimeNow())
	end
end

local function construire()
	local ecran = Instance.new("ScreenGui")
	ecran.Name = "SautChanceux"
	ecran.ResetOnSpawn = false
	ecran.DisplayOrder = 6
	ecran.Parent = player:WaitForChild("PlayerGui")

	offre = Instance.new("TextButton")
	offre.Name = "Offre"
	offre.AnchorPoint = Vector2.new(1, 0)
	offre.Position = UDim2.new(1, -12, 0, 12)
	offre.Size = UDim2.fromOffset(190, 70)
	offre.AutoButtonColor = false
	offre.Text = ""
	offre.Visible = false
	offre.Parent = ecran
	local echelle = Instance.new("UIScale")
	echelle.Name = "Echelle"
	echelle.Parent = offre
	Interface.suivreEchelle(echelle)
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0, 14)
	coin.Parent = offre
	local contour = Instance.new("UIStroke")
	contour.Thickness = 3
	contour.Color = CONTOUR
	contour.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	contour.Parent = offre
	local degrade = Instance.new("UIGradient")
	degrade.Color = ColorSequence.new(Color3.new(1, 1, 1), VIOLET_FONCE:Lerp(Color3.new(1, 1, 1), 0.3))
	degrade.Rotation = 90
	degrade.Parent = offre
	titre = texte(offre, 28)
	titre.Size = UDim2.fromScale(1, 0.6)
	sousTitre = texte(offre, 18)
	sousTitre.Position = UDim2.fromScale(0, 0.55)
	sousTitre.Size = UDim2.fromScale(1, 0.4)

	badge = texte(ecran, 22)
	badge.Name = "ChanceServeur"
	badge.AnchorPoint = Vector2.new(0.5, 0)
	badge.Position = UDim2.new(0.5, 0, 0, 8)
	badge.Size = UDim2.fromOffset(320, 30)
	badge.TextColor3 = Color3.fromHex("FFE14D")
	badge.Visible = false
end

function SautChanceux.demarrer()
	construire()
	task.spawn(function()
		local hud = player:WaitForChild("PlayerGui"):WaitForChild("HudSaut") :: ScreenGui
		jauge = hud
		hud:GetPropertyChangedSignal("Enabled"):Connect(maj)
		maj()
	end)

	offre.Activated:Connect(function()
		Interface.rebond(offre, 1.08)
		if reserve() > 0 then
			Remotes.ActiverSautChanceux:FireServer(player:GetAttribute("SautChanceuxActif") ~= true)
		elseif Produits.LISTE.SautChanceux.id ~= 0 then
			achatEnCours = true
			MarketplaceService:PromptProductPurchase(player, Produits.LISTE.SautChanceux.id)
		end
	end)
	MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId: number, _id: number, achete: boolean)
		if userId == player.UserId and not achete then
			achatEnCours = false
		end
	end)
	player:GetAttributeChangedSignal("SautsChanceux"):Connect(function()
		if achatEnCours and reserve() > 0 then
			achatEnCours = false
			Remotes.ActiverSautChanceux:FireServer(true)
		end
		maj()
	end)
	player:GetAttributeChangedSignal("SautChanceuxActif"):Connect(maj)
	player:GetAttributeChangedSignal("TiragesPayantsInterdits"):Connect(maj)

	task.spawn(function()
		while true do
			majBadge()
			task.wait(1)
		end
	end)
end

return SautChanceux
