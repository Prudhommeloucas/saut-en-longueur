-- PastilleSquat (T-302) : petit jeu de réflexe pendant les squats (Entraînement.md). Le service Squats annonce une
-- pastille (événement PastilleSquat) ; elle apparaît au-dessus de la barre du squat, à une place tirée au hasard,
-- avec un anneau qui se resserre pendant sa durée. La toucher (clic, doigt, bouton X de la manette) l'envoie au
-- serveur (ToucherPastille) : son SquatBonus, éclat, « VITESSE x2 ! » ; à SERIE_FEU de suite, « EN FEU ! ».
-- Ratée, elle se ternit et rétrécit. À droite de la barre, un badge montre le boost en cours (attribut VitesseSquat)
-- et la série (attribut SeriePastille). Construit son ScreenGui PastilleSquat lui-même.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SquatConfig = require(Shared:WaitForChild("Config"):WaitForChild("Squat"))
local Textes = require(Shared:WaitForChild("Config"):WaitForChild("Textes"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Style = require(script.Parent.Parent:WaitForChild("Style"))

local player = Players.LocalPlayer

-- Style de la maquette « 4 · Squat » de la planche Jackpot (T-502) : police et contours Jackpot, badge rond de la
-- série (« SÉRIE N » orange au-dessus, temps restant en or dessous)
local POLICE = Style.POLICE
local BORD = Style.ENCRE
local BLANC = Color3.new(1, 1, 1)
local BLEU = { Color3.fromHex("7CEBFF"), Color3.fromHex("27B4FF"), Color3.fromHex("1677F0") } -- comme la barre
local FEU = { Color3.fromHex("FFE066"), Color3.fromHex("FF8A1F"), Color3.fromHex("E8341C") }
local TAILLE = 78 -- diamètre de la pastille (écran de conception 844 × 390)
local ZONE_X, ZONE_Y = { 0.3, 0.7 }, { 0.28, 0.62 } -- où elle peut apparaître (part de l'écran)

local function tween(objet: Instance, duree: number, style: Enum.EasingStyle, props, sens: Enum.EasingDirection?): Tween
	local t = TweenService:Create(objet, TweenInfo.new(duree, style, sens or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local function nouveau(classe: string, props, parent: Instance?): any
	local o = Instance.new(classe)
	for k, v in props do
		o[k] = v
	end
	o.Parent = parent
	return o
end

local function degrade(couleurs: { Color3 }, parent: Instance): UIGradient
	return nouveau("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, couleurs[1]),
			ColorSequenceKeypoint.new(0.5, couleurs[2]),
			ColorSequenceKeypoint.new(1, couleurs[3]),
		}),
		Rotation = 90,
	}, parent)
end

local function texte(nom: string, taille: number, props, parent: Instance): TextLabel
	local t = nouveau("TextLabel", {
		Name = nom,
		BackgroundTransparency = 1,
		FontFace = POLICE,
		TextColor3 = BLANC,
		TextSize = taille,
	}, parent)
	for k, v in props do
		t[k] = v
	end
	nouveau("UIStroke", { Color = BORD, Thickness = 2.5 }, t)
	return t
end

-- Texte qui jaillit à une position de l'écran, monte et s'efface
local function envol(parent: Instance, position: UDim2, message: string, couleur: Color3, taille: number)
	local t = texte("Envol", taille, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position,
		Size = UDim2.fromOffset(260, 40),
		Text = message,
		TextColor3 = couleur,
		ZIndex = 8,
	}, parent)
	local echelle = nouveau("UIScale", { Scale = 0.3 }, t)
	tween(echelle, 0.3, Enum.EasingStyle.Back, { Scale = 1 })
	tween(t, 1.1, Enum.EasingStyle.Quad, { Position = position - UDim2.fromOffset(0, 70) })
	task.delay(0.6, function()
		tween(t:FindFirstChildOfClass("UIStroke") :: UIStroke, 0.5, Enum.EasingStyle.Quad, { Transparency = 1 })
		tween(t, 0.5, Enum.EasingStyle.Quad, { TextTransparency = 1 }).Completed:Once(function()
			t:Destroy()
		end)
	end)
end

local PastilleSquat = {}

function PastilleSquat.demarrer()
	local gui = nouveau("ScreenGui", {
		Name = "PastilleSquat",
		ResetOnSpawn = false,
		DisplayOrder = 5,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, player:WaitForChild("PlayerGui"))

	-- Badge du boost, à droite de la barre du squat (même groupe que HudSquat : 440 × 32 en bas au centre)
	local groupe = nouveau("Frame", {
		Name = "Groupe",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -14),
		Size = UDim2.fromOffset(440, 32),
		BackgroundTransparency = 1,
	}, gui)
	Interface.suivreEchelle(nouveau("UIScale", { Name = "Echelle" }, groupe))
	local badge = nouveau("Frame", {
		Name = "Boost",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(1, 16, 1, -10),
		Size = UDim2.fromOffset(62, 62),
		BackgroundColor3 = BLANC,
		Visible = false,
	}, groupe)
	nouveau("UICorner", { CornerRadius = UDim.new(1, 0) }, badge)
	nouveau("UIStroke", { Color = BORD, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, badge)
	local lisereBadge = nouveau("Frame", {
		Name = "Lisere",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -4, 1, -4),
		BackgroundTransparency = 1,
	}, badge)
	nouveau("UICorner", { CornerRadius = UDim.new(1, 0) }, lisereBadge)
	nouveau("UIStroke", { Color = Style.OR, Thickness = 2 }, lisereBadge)
	local degradeBadge = degrade(BLEU, badge)
	local lblBoost = texte("Texte", 20, { Size = UDim2.fromScale(1, 1), Text = "x2" }, badge)
	local piste = nouveau("Frame", {
		Name = "Temps",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, 5),
		Size = UDim2.new(1, 0, 0, 8),
		BackgroundColor3 = BORD,
		BorderSizePixel = 0,
	}, badge)
	nouveau("UICorner", { CornerRadius = UDim.new(1, 0) }, piste)
	local reste = nouveau("Frame", {
		Name = "Reste",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Style.OR,
		BorderSizePixel = 0,
	}, piste)
	nouveau("UICorner", { CornerRadius = UDim.new(1, 0) }, reste)
	local lblSerie = texte("Serie", 13, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, -2),
		Size = UDim2.new(1, 40, 0, 16),
		Text = "",
	}, badge)

	local tempsBoost: Tween? = nil
	local function majBadge()
		local vitesse = player:GetAttribute("VitesseSquat")
		local serie = player:GetAttribute("SeriePastille") or 0
		local enFeu = serie >= SquatConfig.SERIE_FEU
		if type(vitesse) ~= "number" or vitesse <= 1 then
			badge.Visible = false
			return
		end
		local etaitVisible = badge.Visible
		badge.Visible = true
		degradeBadge:Destroy()
		degradeBadge = degrade(if enFeu then FEU else BLEU, badge)
		lblBoost.Text = string.format(Textes.PASTILLE_BADGE, (string.gsub(tostring(vitesse), "%.", ",")))
		lblSerie.Text = if enFeu
			then Textes.PASTILLE_FEU
			else Style.majuscules(string.format(Textes.PASTILLE_SERIE, serie))
		lblSerie.TextColor3 = if enFeu then FEU[2] else Color3.fromHex("FF8A1F")
		-- Le boost repart de zéro à chaque pastille touchée : la jauge de temps se remplit et se vide en BOOST_DUREE
		if tempsBoost then
			tempsBoost:Cancel()
		end
		reste.Size = UDim2.fromScale(1, 1)
		tempsBoost = tween(reste, SquatConfig.BOOST_DUREE, Enum.EasingStyle.Linear, { Size = UDim2.fromScale(0, 1) })
		if not etaitVisible then
			badge.Position = UDim2.new(1, 40, 0.5, 0)
			tween(badge, 0.25, Enum.EasingStyle.Back, { Position = UDim2.new(1, 10, 0.5, 0) })
		end
		Interface.rebond(badge, 1.15)
	end
	player:GetAttributeChangedSignal("VitesseSquat"):Connect(majBadge)
	player:GetAttributeChangedSignal("SeriePastille"):Connect(function()
		if badge.Visible then
			local serie = player:GetAttribute("SeriePastille") or 0
			if serie == 0 then
				lblSerie.Text = ""
			end
		end
	end)

	-- Support de la pastille, déplacé à chaque apparition et mis à l'échelle de l'écran
	local support = nouveau("Frame", {
		Name = "Pastille",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(TAILLE, TAILLE),
		BackgroundTransparency = 1,
	}, gui)
	Interface.suivreEchelle(nouveau("UIScale", { Name = "Echelle" }, support))

	-- Pastille affichée : une seule à la fois
	local actuelle: { id: number, bouton: TextButton, touchee: boolean }? = nil

	local function retirer(p, touchee: boolean)
		if actuelle == p then
			actuelle = nil
		end
		local b = p.bouton
		b.Active = false
		b.AutoButtonColor = false
		local echelle = b:FindFirstChild("Pop") :: UIScale
		if touchee then
			-- Éclat : elle gonfle et s'efface, des gouttes partent en couronne
			tween(echelle, 0.25, Enum.EasingStyle.Quad, { Scale = 1.6 })
			for i = 1, 8 do
				local a = (i / 8) * math.pi * 2
				local goutte = nouveau("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(12, 12),
					BackgroundColor3 = BLANC,
					ZIndex = 6,
				}, b)
				nouveau("UICorner", { CornerRadius = UDim.new(1, 0) }, goutte)
				nouveau("UIStroke", { Color = BORD, Thickness = 1.5 }, goutte)
				tween(goutte, 0.4, Enum.EasingStyle.Quad, {
					Position = UDim2.new(0.5, math.cos(a) * 70, 0.5, math.sin(a) * 70),
					Size = UDim2.fromOffset(4, 4),
					BackgroundTransparency = 1,
				})
			end
		else
			-- Ratée : elle se ternit et rétrécit
			b.BackgroundColor3 = Color3.fromHex("8A8F99")
			tween(echelle, 0.3, Enum.EasingStyle.Back, { Scale = 0 }, Enum.EasingDirection.In)
		end
		for _, d in b:GetDescendants() do
			if d:IsA("UIStroke") then
				tween(d, 0.3, Enum.EasingStyle.Quad, { Transparency = 1 })
			elseif d:IsA("TextLabel") then
				tween(d, 0.3, Enum.EasingStyle.Quad, { TextTransparency = 1 })
			end
		end
		tween(b, 0.3, Enum.EasingStyle.Quad, { BackgroundTransparency = 1 })
		task.delay(0.5, function()
			b:Destroy()
		end)
	end

	local function toucher()
		local p = actuelle
		if not p or p.touchee then
			return
		end
		p.touchee = true
		Remotes.ToucherPastille:FireServer(p.id)
		Audio.jouer("SquatBonus")
		local serie = (player:GetAttribute("SeriePastille") or 0) + 1
		local enFeu = serie >= SquatConfig.SERIE_FEU
		local position = support.Position
		local vitesse = if enFeu then SquatConfig.BOOST_FEU else SquatConfig.BOOST_VITESSE
		envol(
			gui,
			position - UDim2.fromOffset(0, 50),
			string.format(Textes.PASTILLE_BOOST, (string.gsub(tostring(vitesse), "%.", ","))),
			if enFeu then FEU[2] else BLEU[1],
			26
		)
		if serie == SquatConfig.SERIE_FEU then
			envol(gui, UDim2.fromScale(0.5, 0.22), Textes.PASTILLE_FEU, FEU[2], 40)
		end
		retirer(p, true)
	end

	local function montrer(id: number, duree: number)
		if actuelle then
			retirer(actuelle, false)
		end
		local serie = player:GetAttribute("SeriePastille") or 0
		local feu = serie + 1 >= SquatConfig.SERIE_FEU -- la toucher donnera (ou garde) le boost en feu
		-- Support à la place tirée ; la pastille et son anneau dedans
		support.Position = UDim2.fromScale(
			ZONE_X[1] + math.random() * (ZONE_X[2] - ZONE_X[1]),
			ZONE_Y[1] + math.random() * (ZONE_Y[2] - ZONE_Y[1])
		)
		local b = nouveau("TextButton", {
			Name = "Bouton",
			AnchorPoint = Vector2.new(0.5, 0.5), -- la pastille grandit et éclate depuis son centre
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = BLANC,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 4,
		}, support)
		nouveau("UICorner", { CornerRadius = UDim.new(1, 0) }, b)
		nouveau("UIStroke", { Color = BORD, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
		degrade(if feu then FEU else BLEU, b)
		local pop = nouveau("UIScale", { Name = "Pop", Scale = 0 }, b)
		-- Liseré blanc intérieur et reflet, comme les boutons du HUD
		local lisere = nouveau("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -10, 1, -10),
			BackgroundTransparency = 1,
			ZIndex = 5,
		}, b)
		nouveau("UICorner", { CornerRadius = UDim.new(1, 0) }, lisere)
		nouveau("UIStroke", { Color = BLANC, Thickness = 2, Transparency = 0.3 }, lisere)
		texte("Texte", 30, {
			Size = UDim2.fromScale(1, 1),
			Text = if feu then "🔥" else "x2",
			ZIndex = 6,
		}, b)
		-- Anneau qui se resserre sur la pastille pendant sa durée
		local anneau = nouveau("Frame", {
			Name = "Anneau",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(2, 2),
			BackgroundTransparency = 1,
			ZIndex = 3,
		}, b)
		nouveau("UICorner", { CornerRadius = UDim.new(1, 0) }, anneau)
		nouveau("UIStroke", { Color = BLANC, Thickness = 4, Transparency = 0.15 }, anneau)
		tween(anneau, duree, Enum.EasingStyle.Linear, { Size = UDim2.fromScale(1.05, 1.05) })

		local p = { id = id, bouton = b, touchee = false }
		actuelle = p
		tween(pop, 0.3, Enum.EasingStyle.Back, { Scale = 1 })
		-- Pulsation légère pour attirer l'œil
		task.delay(0.3, function()
			if actuelle == p then
				TweenService:Create(
					pop,
					TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
					{ Scale = 1.08 }
				):Play()
			end
		end)
		b.Activated:Connect(toucher)
		task.delay(duree, function()
			if actuelle == p then
				retirer(p, false)
			end
		end)
	end

	Remotes.PastilleSquat.OnClientEvent:Connect(function(id: number?, duree: number?)
		if id == nil then
			if actuelle then
				retirer(actuelle, false)
			end
			return
		end
		montrer(id, duree or SquatConfig.PASTILLE_DUREE)
	end)

	-- Manette : le bouton X touche la pastille affichée (A fait sauter, donc descendre de la machine)
	UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.ButtonX then
			toucher()
		end
	end)
end

return PastilleSquat
