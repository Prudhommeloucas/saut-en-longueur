-- HudPrincipal : écran de jeu permanent (HUD.md). Les écrans HudPrincipal et BarreSacADos sont construits dans
-- StarterGui (assets/plans/hud_principal.luau) ; ce contrôleur met à jour la puissance et l'argent, et cache le HUD
-- pendant le mode saut. Les boutons Index, Boutique, Animaux et Regler n'ouvrent encore rien (écrans à venir).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Nombres = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Util"):WaitForChild("Nombres"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))

local player = Players.LocalPlayer

local HudPrincipal = {}

local ecrans: { ScreenGui } = {}

-- Visible hors du mode saut (appelé par le contrôleur Saut)
function HudPrincipal.montrer(visible: boolean)
	for _, e in ecrans do
		e.Enabled = visible
	end
end

function HudPrincipal.demarrer()
	local hud = Interface.ecran("HudPrincipal")
	ecrans = { hud, Interface.ecran("BarreSacADos") }
	for _, e in ecrans do
		for _, d in e:GetDescendants() do
			if d:IsA("UIScale") and d.Name == "Echelle" then
				Interface.suivreEchelle(d)
			end
		end
	end

	local valeurs = hud:WaitForChild("Valeurs")
	local lblPuissance = valeurs:WaitForChild("Puissance"):WaitForChild("Valeur") :: TextLabel
	local lblArgent = valeurs:WaitForChild("Argent"):WaitForChild("Valeur") :: TextLabel

	local function majPuissance()
		local p = player:GetAttribute("PuissanceMax")
		lblPuissance.Text = Nombres.abreger(if type(p) == "number" then p else 0)
	end
	player:GetAttributeChangedSignal("PuissanceMax"):Connect(majPuissance)
	majPuissance()

	task.spawn(function()
		local argent = player:WaitForChild("leaderstats"):WaitForChild("Argent") :: IntValue
		local function majArgent()
			lblArgent.Text = "$" .. Nombres.abreger(argent.Value)
		end
		argent.Changed:Connect(majArgent)
		majArgent()
	end)
end

return HudPrincipal
