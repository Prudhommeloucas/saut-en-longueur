-- HudPrincipal : écran de jeu permanent (HUD.md). Les écrans HudPrincipal et BarreSacADos sont construits dans
-- StarterGui (assets/plans/hud_principal.luau) ; ce contrôleur met à jour la puissance et l'argent, et cache le HUD
-- pendant le mode saut. Regler, Index, Boutique et Animaux ouvrent chacun un écran, géré par son propre contrôleur
-- (PanneauPuissance, EcranIndex, EcranBoutique, EcranAnimaux).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SautConfig = require(Shared:WaitForChild("Config"):WaitForChild("Saut"))
local Squat = require(Shared:WaitForChild("Config"):WaitForChild("Squat"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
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
	-- Glissent au bord le plus proche quand un menu s'ouvre
	local gauche = hud:WaitForChild("Gauche")
	for _, objet in
		{
			gauche:WaitForChild("Index"),
			gauche:WaitForChild("Boutique"),
			hud:WaitForChild("Droite"):WaitForChild("Animaux"),
			valeurs,
			ecrans[2]:WaitForChild("Barre"),
		}
	do
		Interface.auBord(objet :: GuiObject)
	end
	local lblPuissance = valeurs:WaitForChild("Puissance"):WaitForChild("Valeur") :: TextLabel
	local lblArgent = valeurs:WaitForChild("Argent"):WaitForChild("Valeur") :: TextLabel

	-- Puissance du prochain saut : celle choisie au panneau, sinon le maximum
	local function majPuissance()
		local max = player:GetAttribute("PuissanceMax")
		local avant = lblPuissance.Text
		lblPuissance.Text = Nombres.abreger(
			SautConfig.puissanceUtilisee(
				player:GetAttribute("PuissanceChoisie"),
				if type(max) == "number" then max else Squat.PUISSANCE_DEPART,
				Squat.PUISSANCE_DEPART
			)
		)
		if lblPuissance.Text ~= avant then
			Interface.rebond(lblPuissance, 1.3)
		end
	end
	player:GetAttributeChangedSignal("PuissanceMax"):Connect(majPuissance)
	player:GetAttributeChangedSignal("PuissanceChoisie"):Connect(majPuissance)
	majPuissance()

	task.spawn(function()
		local argent = player:WaitForChild("leaderstats"):WaitForChild("Argent") :: NumberValue
		local function majArgent()
			lblArgent.Text = "$" .. Nombres.abreger(argent.Value)
		end
		argent.Changed:Connect(function()
			majArgent()
			Interface.rebond(lblArgent, 1.3)
		end)
		majArgent()
	end)
end

return HudPrincipal
