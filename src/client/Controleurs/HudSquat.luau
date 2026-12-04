-- HudSquat : barre de progression du squat (HUD.md), construite dans StarterGui par assets/plans/hud_squat.luau.
-- Visible tant que le joueur est à sa machine (PoseSquat), à la place de la barre du sac à dos. Lit les attributs
-- NiveauSquat et Sueur posés par le service Squats : « Niveau N » à gauche, « sueur / sueur du niveau » à droite,
-- remplissage qui glisse à chaque répétition et repart de zéro, avec un rebond, à chaque niveau gagné.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SquatConfig = require(Shared:WaitForChild("Config"):WaitForChild("Squat"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local PoseSquat = require(script.Parent:WaitForChild("PoseSquat"))

local player = Players.LocalPlayer

local BAS = UDim2.new(0.5, 0, 1, -8) -- position du groupe (plan)
local CACHE = UDim2.new(0.5, 0, 1, 80) -- sous le bord de l'écran

local HudSquat = {}

function HudSquat.demarrer()
	local gui = Interface.ecran("HudSquat")
	local sac = Interface.ecran("BarreSacADos")
	local groupe = gui:WaitForChild("Groupe") :: Frame
	Interface.suivreEchelle(groupe:WaitForChild("Echelle") :: UIScale)
	local barre = groupe:WaitForChild("Barre")
	local rempli = barre:WaitForChild("Piste"):WaitForChild("Remplissage") :: Frame
	local lblNiveau = barre:WaitForChild("Niveau") :: TextLabel
	local lblSueur = barre:WaitForChild("Sueur") :: TextLabel

	local niveauAffiche: number? = nil
	local function maj()
		local niveau = player:GetAttribute("NiveauSquat") or 1
		local sueur = player:GetAttribute("Sueur") or 0
		local besoin = SquatConfig.sueurNiveau(niveau)
		lblNiveau.Text = "Niveau " .. Nombres.abreger(niveau)
		lblSueur.Text = Nombres.abreger(math.floor(sueur)) .. " / " .. Nombres.abreger(math.ceil(besoin))
		local part = math.clamp(sueur / besoin, 0, 1)
		if niveauAffiche and niveau > niveauAffiche then
			rempli.Size = UDim2.fromScale(0, 1) -- niveau gagné : la barre repart de zéro
			Interface.rebond(lblNiveau, 1.35)
		end
		niveauAffiche = niveau
		TweenService:Create(rempli, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(part, 1) })
			:Play()
	end
	player:GetAttributeChangedSignal("NiveauSquat"):Connect(maj)
	player:GetAttributeChangedSignal("Sueur"):Connect(maj)
	maj()

	-- Montrée en glissant du bas pendant les squats, à la place du sac à dos
	local visible = false
	RunService.RenderStepped:Connect(function()
		local enSquat = PoseSquat.enSquat()
		if enSquat == visible then
			return
		end
		visible = enSquat
		sac.Enabled = not enSquat
		if enSquat then
			groupe.Position = CACHE
			gui.Enabled = true
			TweenService:Create(groupe, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Position = BAS }):Play()
		else
			gui.Enabled = false
		end
	end)
end

return HudSquat
