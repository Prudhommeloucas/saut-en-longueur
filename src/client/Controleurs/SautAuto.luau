-- Saut automatique (passe « Saut automatique », T-701, Config/Passes) : bouton « Auto » marche/arrêt à droite de
-- l'écran (ScreenGui SautAuto, construit ici). Allumé, le contrôleur Saut remet le joueur sur l'aire de saut après
-- chaque retour au spawn et arrête la jauge seul à Passes.AUTO_JAUGE : les sauts s'enchaînent jusqu'à ce qu'on
-- l'éteigne. Sans le passe, le bouton propose l'achat. Le bouton reste visible pendant le saut, pour l'éteindre.
-- Il s'efface seulement quand une fenêtre est ouverte (H-031).
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Passes = require(Config:WaitForChild("Passes"))
local Textes = require(Config:WaitForChild("Textes"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))

local player = Players.LocalPlayer

local POLICE = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Bold)
local VERT = Color3.fromHex("2BD94A")
local GRIS = Color3.fromHex("5A5F73")

local SautAuto = {}

local allume = false
local bouton: TextButton
local voyant: Frame

-- Vrai quand les sauts doivent s'enchaîner tout seuls
function SautAuto.actif(): boolean
	return allume and Passes.possede(player, "SautAuto")
end

local function maj()
	if not Passes.possede(player, "SautAuto") then
		allume = false
	end
	bouton.BackgroundColor3 = if allume then VERT else GRIS
	voyant.BackgroundColor3 = if allume then Color3.new(1, 1, 1) else Color3.fromHex("2A2D3A")
end

function SautAuto.demarrer()
	local ecran = Instance.new("ScreenGui")
	ecran.Name = "SautAuto"
	ecran.ResetOnSpawn = false
	ecran.DisplayOrder = 5
	ecran.Parent = player:WaitForChild("PlayerGui")
	-- sous le bouton Animaux du HUD ; l'échelle (Interface) s'applique au bouton seul, ancré au bord droit
	bouton = Instance.new("TextButton")
	bouton.Name = "Auto"
	bouton.AnchorPoint = Vector2.new(1, 0.5)
	bouton.Position = UDim2.new(1, -12, 0.76, 0)
	bouton.Size = UDim2.fromOffset(104, 44)
	bouton.AutoButtonColor = false
	bouton.FontFace = POLICE
	bouton.Text = "   " .. Textes.SAUT_AUTO
	bouton.TextSize = 24
	bouton.TextColor3 = Color3.new(1, 1, 1)
	bouton.Parent = ecran
	local echelle = Instance.new("UIScale")
	echelle.Name = "Echelle"
	echelle.Parent = bouton
	Interface.suivreEchelle(echelle)
	-- glisse hors de l'écran quand un menu est ouvert, comme le reste du HUD : il couvrait les croix de fermeture (H-031)
	Interface.auBord(bouton)
	if Interface.tactile() then
		-- le bas à droite est au bouton de saut de Roblox : sous Animaux, en haut à droite (H-028)
		bouton.AnchorPoint = Vector2.new(1, 0)
		local function placer()
			Interface.deplacer(bouton, UDim2.new(1, -16, 0, 6 + 86 * echelle.Scale))
		end
		echelle:GetPropertyChangedSignal("Scale"):Connect(placer)
		placer()
	end
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(1, 0)
	coin.Parent = bouton
	local contour = Instance.new("UIStroke")
	contour.Thickness = 3
	contour.Color = Color3.fromHex("1B1B2F")
	contour.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	contour.Parent = bouton
	voyant = Instance.new("Frame")
	voyant.Name = "Voyant"
	voyant.AnchorPoint = Vector2.new(0, 0.5)
	voyant.Position = UDim2.new(0, 12, 0.5, 0)
	voyant.Size = UDim2.fromOffset(16, 16)
	voyant.Parent = bouton
	local rond = Instance.new("UICorner")
	rond.CornerRadius = UDim.new(1, 0)
	rond.Parent = voyant
	local bord = Instance.new("UIStroke")
	bord.Thickness = 2
	bord.Color = Color3.fromHex("1B1B2F")
	bord.Parent = voyant

	bouton.Activated:Connect(function()
		if not Passes.possede(player, "SautAuto") then
			MarketplaceService:PromptGamePassPurchase(player, Passes.LISTE.SautAuto.id)
			return
		end
		allume = not allume
		maj()
		Interface.rebond(bouton, 1.12)
	end)
	player:GetAttributeChangedSignal(Passes.attribut("SautAuto")):Connect(maj)
	maj()
end

return SautAuto
