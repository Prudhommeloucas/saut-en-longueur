-- Triche : bouton de test « Force », en Studio seulement (demande de KHALDI, 2026-12-07). Chaque clic envoie
-- « TricheForce » : le service Squats ajoute Squat.TRICHE_NIVEAUX niveaux de squat, donc de la puissance de saut,
-- pour essayer les zones lointaines. Le serveur refuse aussi hors de Studio. Bouton construit ici : outil de test,
-- pas un écran du jeu.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Squat = require(Shared:WaitForChild("Config"):WaitForChild("Squat"))
local Remotes = require(Shared:WaitForChild("Remotes"))

local player = Players.LocalPlayer

local Triche = {}

function Triche.demarrer()
	if not RunService:IsStudio() then
		return
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "Triche"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 50

	local bouton = Instance.new("TextButton")
	bouton.Name = "Force"
	bouton.AnchorPoint = Vector2.new(0, 0.5)
	bouton.Position = UDim2.new(0, 12, 0.72, 0)
	bouton.Size = UDim2.fromOffset(150, 46)
	bouton.BackgroundColor3 = Color3.fromHex("#E0342F")
	bouton.Font = Enum.Font.FredokaOne
	bouton.TextScaled = true
	bouton.TextColor3 = Color3.new(1, 1, 1)
	bouton.Text = string.format("FORCE +%d", Squat.TRICHE_NIVEAUX)
	bouton.AutoButtonColor = true
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0, 10)
	coin.Parent = bouton
	local trait = Instance.new("UIStroke")
	trait.Thickness = 3
	trait.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	trait.Color = Color3.new(0, 0, 0)
	trait.Parent = bouton
	local marge = Instance.new("UIPadding")
	marge.PaddingTop = UDim.new(0, 6)
	marge.PaddingBottom = UDim.new(0, 6)
	marge.Parent = bouton
	bouton.Parent = gui

	bouton.Activated:Connect(function()
		Remotes.TricheForce:FireServer()
	end)
	gui.Parent = player:WaitForChild("PlayerGui")
end

return Triche
