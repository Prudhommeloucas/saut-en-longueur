-- HudSquat : barre de progression du squat (HUD.md), construite dans StarterGui par assets/plans/hud_squat.luau.
-- Visible tant que le joueur est à sa machine (PoseSquat), à la place de la barre du sac à dos. Lit les attributs
-- NiveauSquat et Sueur posés par le service Squats : « Niveau N » à gauche, « sueur / sueur du niveau » à droite,
-- remplissage qui glisse à chaque répétition. Fin de niveau : la barre se remplit, s'illumine et rebondit, « NIVEAU N ! »
-- s'envole au-dessus, puis le remplissage repart de zéro. Le bouton « ARRÊTER » fait descendre de la machine.
-- Gains partis du joueur (demande de Mathieu, 2026-12-18) : goutte et sueur gagnée à chaque répétition, explosion
-- « bras +N » à chaque niveau (1 niveau = 1 de puissance), dont le bras vole jusqu'au compteur de force du HUD.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SquatConfig = require(Shared:WaitForChild("Config"):WaitForChild("Squat"))
local Textes = require(Shared:WaitForChild("Config"):WaitForChild("Textes"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local PoseSquat = require(script.Parent:WaitForChild("PoseSquat"))
local Style = require(script.Parent.Parent:WaitForChild("Style"))

local player = Players.LocalPlayer

local BAS = UDim2.new(0.5, 0, 1, -14) -- position du groupe (plan)
local CACHE = UDim2.new(0.5, 0, 1, 80) -- sous le bord de l'écran
-- Style de la maquette « 4 · Squat » de la planche Jackpot (T-502) : « NIVEAU N ! » doré, « +N PUISSANCE » vert
local VERT = Style.ARGENT
local OR = Style.OR
local POLICE = Style.POLICE

local function tween(objet: Instance, duree: number, style: Enum.EasingStyle, props): Tween
	local t = TweenService:Create(objet, TweenInfo.new(duree, style, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

-- Gains à l'écran, partis du joueur (dans l'écran HudSquat, au-dessus de tout) :
-- - à chaque répétition, une pastille « goutte + 563 T » qui jaillit de la tête, monte en biais et s'efface ;
-- - à chaque niveau, une explosion au-dessus du joueur : rayons dorés qui tournent, anneau blanc qui s'élargit, bras
--   de la force qui grossit avec « +1 » vert, puis le bras vole jusqu'au compteur de force du HUD, qui rebondit.
local ICONE_SUEUR = "rbxassetid://90601489338445" -- hud_sueur (goutte 3D, P2, T-503)
local ICONE_FORCE = "rbxassetid://92615896778042" -- hud_force_v2 (bras en autocollant, comme le compteur du HUD)

-- Point de l'écran au-dessus de la tête, dans les coordonnées de `gui` (nil si hors de l'écran)
local function auDessusTete(gui: ScreenGui, hauteur: number): Vector2?
	local char = player.Character
	local tete = char and char:FindFirstChild("Head") :: BasePart?
	local camera = workspace.CurrentCamera
	if not (tete and camera) then
		return nil
	end
	local v, devant = camera:WorldToViewportPoint(tete.Position + Vector3.new(0, hauteur, 0))
	if not devant then
		return nil
	end
	return Vector2.new(v.X, v.Y) - gui.AbsolutePosition
end

local function texteGain(texte: string, couleur: Color3, taille: number, parent: Instance): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = "Texte"
	t.AutomaticSize = Enum.AutomaticSize.X
	t.Size = UDim2.fromOffset(0, taille)
	t.BackgroundTransparency = 1
	t.FontFace = POLICE
	t.Text = texte
	t.TextColor3 = couleur
	t.TextSize = taille
	t.ZIndex = 21
	local contour = Instance.new("UIStroke")
	contour.Color = Style.ENCRE
	contour.Thickness = math.max(2, taille / 9)
	contour.Parent = t
	t.Parent = parent
	return t
end

local function effacer(racine: GuiObject, duree: number)
	for _, d in racine:GetDescendants() do
		if d:IsA("TextLabel") then
			tween(d, duree, Enum.EasingStyle.Quad, { TextTransparency = 1 })
		elseif d:IsA("ImageLabel") then
			tween(d, duree, Enum.EasingStyle.Quad, { ImageTransparency = 1 })
		elseif d:IsA("UIStroke") then
			tween(d, duree, Enum.EasingStyle.Quad, { Transparency = 1 })
		end
	end
end

-- Pastille d'une répétition : goutte et sueur gagnée
local function gainSueur(gui: ScreenGui, echelle: number, texte: string)
	local depart = auDessusTete(gui, 1)
	if not depart then
		return
	end
	local p = Instance.new("Frame")
	p.Name = "GainSueur"
	p.AnchorPoint = Vector2.new(0.5, 0.5)
	p.AutomaticSize = Enum.AutomaticSize.X
	p.Size = UDim2.fromOffset(0, 44)
	p.BackgroundTransparency = 1
	p.Position = UDim2.fromOffset(depart.X + math.random(-30, 30) * echelle, depart.Y)
	p.ZIndex = 20
	local liste = Instance.new("UIListLayout")
	liste.FillDirection = Enum.FillDirection.Horizontal
	liste.VerticalAlignment = Enum.VerticalAlignment.Center
	liste.Padding = UDim.new(0, 2)
	liste.Parent = p
	local goutte = Instance.new("ImageLabel")
	goutte.Name = "Icone"
	goutte.BackgroundTransparency = 1
	goutte.Size = UDim2.fromOffset(40, 40)
	goutte.Image = ICONE_SUEUR
	goutte.ZIndex = 21
	goutte.Parent = p
	texteGain(texte, Color3.new(1, 1, 1), 28, p)
	local taille = Instance.new("UIScale")
	taille.Scale = 0.2 * echelle
	taille.Parent = p
	p.Parent = gui
	local cote = if math.random() < 0.5 then -1 else 1
	tween(taille, 0.22, Enum.EasingStyle.Back, { Scale = echelle })
	tween(p, 0.9, Enum.EasingStyle.Quad, {
		Position = p.Position + UDim2.fromOffset(cote * math.random(20, 60) * echelle, -110 * echelle),
		Rotation = cote * 8,
	})
	task.delay(0.45, function()
		effacer(p, 0.45)
		task.wait(0.46)
		p:Destroy()
	end)
end

-- Explosion d'un niveau gagné : rayons, anneau, bras et « +N », puis le bras vole jusqu'au compteur de force
local function gainForce(gui: ScreenGui, echelle: number, texte: string)
	local centre = auDessusTete(gui, 3.2)
	if not centre then
		return
	end
	local e = Instance.new("Frame")
	e.Name = "GainForce"
	e.AnchorPoint = Vector2.new(0.5, 0.5)
	e.Size = UDim2.fromOffset(240, 240)
	e.Position = UDim2.fromOffset(centre.X, centre.Y)
	e.BackgroundTransparency = 1
	e.ZIndex = 30
	local taille = Instance.new("UIScale")
	taille.Scale = 0.1 * echelle
	taille.Parent = e

	-- Rayons dorés qui tournent
	local rayons = Instance.new("Frame")
	rayons.Name = "Rayons"
	rayons.AnchorPoint = Vector2.new(0.5, 0.5)
	rayons.Position = UDim2.fromScale(0.5, 0.5)
	rayons.Size = UDim2.fromScale(1, 1)
	rayons.BackgroundTransparency = 1
	rayons.ZIndex = 30
	rayons.Parent = e
	for k = 0, 5 do
		local r = Instance.new("Frame")
		r.AnchorPoint = Vector2.new(0.5, 0.5)
		r.Position = UDim2.fromScale(0.5, 0.5)
		r.Size = UDim2.new(0, 26, 1, 0)
		r.Rotation = k * 30
		r.BackgroundColor3 = OR
		r.BorderSizePixel = 0
		r.ZIndex = 30
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.15),
			NumberSequenceKeypoint.new(1, 1),
		})
		g.Parent = r
		r.Parent = rayons
	end

	-- Anneau blanc qui s'élargit
	local anneau = Instance.new("Frame")
	anneau.Name = "Anneau"
	anneau.AnchorPoint = Vector2.new(0.5, 0.5)
	anneau.Position = UDim2.fromScale(0.5, 0.5)
	anneau.Size = UDim2.fromOffset(60, 60)
	anneau.BackgroundTransparency = 1
	anneau.ZIndex = 30
	Instance.new("UICorner", anneau).CornerRadius = UDim.new(1, 0)
	local trait = Instance.new("UIStroke")
	trait.Color = Color3.new(1, 1, 1)
	trait.Thickness = 6
	trait.Parent = anneau
	anneau.Parent = e

	-- Bras de la force et « +N »
	local bras = Instance.new("ImageLabel")
	bras.Name = "Icone"
	bras.AnchorPoint = Vector2.new(0.5, 0.5)
	bras.Position = UDim2.new(0.5, -34, 0.5, 0)
	bras.Size = UDim2.fromOffset(96, 96)
	bras.BackgroundTransparency = 1
	bras.Image = ICONE_FORCE
	bras.ZIndex = 32
	bras.Parent = e
	local plus = texteGain(texte, VERT, 64, e)
	plus.AnchorPoint = Vector2.new(0, 0.5)
	plus.Position = UDim2.new(0.5, 20, 0.5, 4)
	plus.ZIndex = 32
	e.Parent = gui

	tween(taille, 0.35, Enum.EasingStyle.Back, { Scale = echelle })
	tween(rayons, 1.2, Enum.EasingStyle.Linear, { Rotation = 60 })
	tween(anneau, 0.5, Enum.EasingStyle.Quad, { Size = UDim2.fromOffset(230, 230) })
	tween(trait, 0.5, Enum.EasingStyle.Quad, { Transparency = 1 })
	Interface.rebond(bras, 1.4)

	task.delay(0.7, function()
		effacer(rayons, 0.3)
		effacer(plus, 0.3)
		tween(plus, 0.3, Enum.EasingStyle.Quad, { TextTransparency = 1 })
		-- Le bras vole jusqu'au compteur de force du HUD (en bas à gauche), qui rebondit à son arrivée
		local hud = player:FindFirstChildOfClass("PlayerGui"):FindFirstChild("HudPrincipal")
		local cible = hud and hud:FindFirstChild("Valeurs") and hud.Valeurs:FindFirstChild("Puissance")
		local icone = cible and cible:FindFirstChild("Icone") :: GuiObject?
		if not (icone and hud.Enabled) then
			effacer(bras, 0.3)
			task.wait(0.31)
			e:Destroy()
			return
		end
		local volant = bras:Clone()
		local depart = bras.AbsolutePosition + bras.AbsoluteSize / 2 - gui.AbsolutePosition
		volant.Size = UDim2.fromOffset(bras.AbsoluteSize.X, bras.AbsoluteSize.Y)
		volant.Position = UDim2.fromOffset(depart.X, depart.Y)
		volant.Parent = gui
		bras.Visible = false
		local arrivee = icone.AbsolutePosition + icone.AbsoluteSize / 2 - gui.AbsolutePosition
		tween(
			volant,
			0.45,
			Enum.EasingStyle.Quad,
			{ Size = UDim2.fromOffset(icone.AbsoluteSize.X, icone.AbsoluteSize.Y) }
		)
		local vol = TweenService:Create(
			volant,
			TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Position = UDim2.fromOffset(arrivee.X, arrivee.Y), Rotation = -20 }
		)
		vol:Play()
		vol.Completed:Wait()
		volant:Destroy()
		e:Destroy()
		Interface.rebond(icone, 1.5)
		Interface.rebond(cible:FindFirstChild("Valeur") :: GuiObject, 1.3)
	end)
end

-- Animation de fin de niveau : éclat blanc sur la barre, rebond, texte « Niveau N ! » doré qui s'envole au-dessus
-- du bouton Arreter en s'effaçant (rangé dans le groupe, pour passer devant le bouton)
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
	for i, ligne in { { "NIVEAU " .. Nombres.abreger(niveau) .. " !", OR, 26 } } do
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
	local echelleGroupe = groupe:WaitForChild("Echelle") :: UIScale
	Interface.suivreEchelle(echelleGroupe)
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

	local visible = false -- en squat

	-- Gains au-dessus de la tête. Le service publie NiveauSquat avant Sueur : à l'arrivée de la sueur, la sueur gagnée
	-- est la nouvelle sueur, plus ce qu'ont coûté les niveaux passés, moins l'ancienne
	local niveauAvant = player:GetAttribute("NiveauSquat") or 1
	local sueurAvant = player:GetAttribute("Sueur") or 0
	player:GetAttributeChangedSignal("Sueur"):Connect(function()
		local niveau = player:GetAttribute("NiveauSquat") or 1
		local sueur = player:GetAttribute("Sueur") or 0
		local niveaux = niveau - niveauAvant
		if visible and niveaux >= 0 and niveaux <= 200 then
			local gain = sueur - sueurAvant
			for n = niveauAvant, niveau - 1 do
				gain += SquatConfig.sueurNiveau(n)
			end
			local k = echelleGroupe.Scale
			-- un niveau gagné : l'explosion de la force seule (la goutte la cacherait)
			if niveaux > 0 then
				gainForce(gui, k, string.format(Textes.SQUAT_GAIN_PUISSANCE, Nombres.abreger(niveaux)))
			elseif gain > 0 then
				gainSueur(gui, k, string.format(Textes.SQUAT_GAIN_SUEUR, Nombres.abreger(gain)))
			end
		end
		niveauAvant, sueurAvant = niveau, sueur
	end)

	-- Montrée en glissant du bas pendant les squats, à la place du sac à dos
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
