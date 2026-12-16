-- HudSquat : barre de progression du squat (HUD.md), construite dans StarterGui par assets/plans/hud_squat.luau.
-- Visible tant que le joueur est à sa machine (PoseSquat), à la place de la barre du sac à dos. Lit les attributs
-- NiveauSquat et Sueur posés par le service Squats : « Niveau N » à gauche, « sueur / sueur du niveau » à droite,
-- remplissage qui glisse à chaque répétition. Fin de niveau : la barre se remplit, s'illumine et rebondit, « +1 »
-- s'envole au-dessus, puis le remplissage repart de zéro. Le bouton « ARRÊTER » fait descendre de la machine.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SquatConfig = require(Shared:WaitForChild("Config"):WaitForChild("Squat"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local PoseSquat = require(script.Parent:WaitForChild("PoseSquat"))
local Style = require(script.Parent.Parent:WaitForChild("Style"))

local player = Players.LocalPlayer

local BAS = UDim2.new(0.5, 0, 1, -14) -- position du groupe (plan)
local CACHE = UDim2.new(0.5, 0, 1, 80) -- sous le bord de l'écran
-- Style de la maquette « 4 · Squat » de la planche Jackpot (T-502) : « NIVEAU N ! » doré, « +1 PUISSANCE » vert
local VERT = Style.ARGENT
local OR = Style.OR
local POLICE = Style.POLICE

local function tween(objet: Instance, duree: number, style: Enum.EasingStyle, props): Tween
	local t = TweenService:Create(objet, TweenInfo.new(duree, style, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

-- Animation de fin de niveau : éclat blanc sur la barre, rebond, texte « Niveau N ! » doré et « +1 Puissance » qui
-- s'envolent au-dessus du bouton Arreter en s'effaçant (rangés dans le groupe, pour passer devant le bouton)
local function finDeNiveau(groupe: Frame, barre: Frame, lblNiveau: TextLabel, niveau: number)
	Interface.rebond(barre, 1.1)
	Interface.rebond(lblNiveau, 1.35)
	local eclat = Instance.new("Frame")
	eclat.Name = "Eclat"
	eclat.Size = UDim2.fromScale(1, 1)
	eclat.BackgroundColor3 = Color3.new(1, 1, 1)
	eclat.BackgroundTransparency = 0.15
	eclat.ZIndex = 3
	Instance.new("UICorner", eclat).CornerRadius = UDim.new(1, 0)
	eclat.Parent = barre
	tween(eclat, 0.45, Enum.EasingStyle.Quad, { BackgroundTransparency = 1 }).Completed:Once(function()
		eclat:Destroy()
	end)
	for i, ligne in { { "NIVEAU " .. Nombres.abreger(niveau) .. " !", OR, 26 }, { "+1 PUISSANCE", VERT, 16 } } do
		local t = Instance.new("TextLabel")
		t.Name = "Envol"
		t.AnchorPoint = Vector2.new(0.5, 1)
		t.Position = UDim2.new(0.5, 0, 0, -54)
		t.Size = UDim2.fromOffset(200, 30)
		t.BackgroundTransparency = 1
		t.FontFace = POLICE
		t.Text = ligne[1]
		t.TextColor3 = ligne[2]
		t.TextSize = ligne[3]
		t.ZIndex = 7
		local contour = Instance.new("UIStroke")
		contour.Color = Style.ENCRE
		contour.Thickness = 2.5
		contour.Parent = t
		local echelle = Instance.new("UIScale")
		echelle.Scale = 0.3
		echelle.Parent = t
		t.Parent = groupe
		task.delay((i - 1) * 0.12, function()
			tween(echelle, 0.3, Enum.EasingStyle.Back, { Scale = 1 })
			tween(t, 1.1, Enum.EasingStyle.Quad, { Position = t.Position - UDim2.fromOffset(0, 60 - (i - 1) * 30) })
			task.wait(0.6)
			tween(contour, 0.5, Enum.EasingStyle.Quad, { Transparency = 1 })
			tween(t, 0.5, Enum.EasingStyle.Quad, { TextTransparency = 1 }).Completed:Once(function()
				t:Destroy()
			end)
		end)
	end
end

local HudSquat = {}

function HudSquat.demarrer()
	local gui = Interface.ecran("HudSquat")
	local sac = Interface.ecran("BarreSacADos")
	local groupe = gui:WaitForChild("Groupe") :: Frame
	Interface.suivreEchelle(groupe:WaitForChild("Echelle") :: UIScale)
	local barre = groupe:WaitForChild("Barre") :: Frame
	local rempli = barre:WaitForChild("Piste"):WaitForChild("Remplissage") :: Frame
	local lblNiveau = barre:WaitForChild("Niveau") :: TextLabel
	local lblSueur = barre:WaitForChild("Sueur") :: TextLabel

	local arreter = groupe:WaitForChild("Arreter") :: GuiButton
	arreter.Activated:Connect(PoseSquat.quitter)

	local niveauAffiche: number? = nil
	local remplissage: Tween? = nil
	local cible = 0 -- part de la barre à atteindre
	local montee = false -- fin de niveau en cours : les mises à jour suivantes ne font que changer la cible
	local function maj()
		local niveau = player:GetAttribute("NiveauSquat") or 1
		local sueur = player:GetAttribute("Sueur") or 0
		local besoin = SquatConfig.sueurNiveau(niveau)
		lblNiveau.Text = "NIVEAU " .. Nombres.abreger(niveau)
		lblSueur.Text = Nombres.abreger(math.floor(sueur)) .. " / " .. Nombres.abreger(math.ceil(besoin))
		cible = math.clamp(sueur / besoin, 0, 1)
		local gagne = niveauAffiche ~= nil and niveau > niveauAffiche
		niveauAffiche = niveau
		if gagne and gui.Enabled then
			-- La barre finit de se remplir, s'illumine, puis repart de zéro vers la cible
			montee = true
			if remplissage then
				remplissage:Cancel()
			end
			local t = tween(rempli, 0.12, Enum.EasingStyle.Quad, { Size = UDim2.fromScale(1, 1) })
			remplissage = t
			t.Completed:Once(function(etat)
				if etat == Enum.PlaybackState.Completed then
					montee = false
					finDeNiveau(groupe, barre, lblNiveau, niveau)
					rempli.Size = UDim2.fromScale(0, 1)
					remplissage = tween(rempli, 0.3, Enum.EasingStyle.Quad, { Size = UDim2.fromScale(cible, 1) })
				end
			end)
		elseif not montee then
			if remplissage then
				remplissage:Cancel()
			end
			remplissage = tween(rempli, 0.25, Enum.EasingStyle.Quad, { Size = UDim2.fromScale(cible, 1) })
		end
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
