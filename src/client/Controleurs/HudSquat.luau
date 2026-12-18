-- HudSquat : barre de progression du squat (HUD.md), construite dans StarterGui par assets/plans/hud_squat.luau.
-- Visible tant que le joueur est à sa machine (PoseSquat), à la place de la barre du sac à dos. Lit les attributs
-- NiveauSquat et Sueur posés par le service Squats : « Niveau N » à gauche, « sueur / sueur du niveau » à droite,
-- remplissage qui glisse à chaque répétition. Fin de niveau : la barre se remplit, s'illumine et rebondit, puis le
-- remplissage repart de zéro. Le bouton « ARRÊTER » fait descendre de la machine.
-- Gains (demande de Mathieu, 2026-12-18) : goutte et sueur gagnée à chaque répétition, partis de la tête ; à chaque
-- niveau (1 niveau = 1 de force), grand titre animé « NIVEAU UP! » et « +N FORCE » en haut de l'écran.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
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
local POLICE = Style.POLICE

local function tween(objet: Instance, duree: number, style: Enum.EasingStyle, props): Tween
	local t = TweenService:Create(objet, TweenInfo.new(duree, style, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

-- Gains à l'écran, partis du joueur (dans l'écran HudSquat, au-dessus de tout) :
-- - à chaque répétition, une pastille « goutte + 563 T » qui jaillit de la tête, monte en biais et s'efface ;
-- - à chaque niveau, le grand titre « NIVEAU UP! » et « +N FORCE » en haut de l'écran (plus bas).
local ICONE_SUEUR = "rbxassetid://90601489338445" -- hud_sueur (goutte 3D, P2, T-503)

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
		elseif d:IsA("Frame") and d.BackgroundTransparency < 1 then
			tween(d, duree, Enum.EasingStyle.Quad, { BackgroundTransparency = 1 })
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

-- Titre « NIVEAU UP! » d'un niveau gagné (maquette « Gains · 13 » de la planche Jackpot, demande de Mathieu le
-- 2026-12-18) : lettres Luckiest Guy dorées en dégradé, cerclées de brun avec un relief dessous, qui tombent une à une
-- et rebondissent ; « +N FORCE » éclate dessous et le compteur de force du HUD rebondit ; un reflet blanc balaie
-- chaque lettre, des étincelles scintillent autour, des rayons dorés tournent derrière ; puis tout grossit et s'efface.
local ICONE_ETINCELLE = "rbxassetid://139520800215419" -- hud_etincelle (P3, 2026-12-18)
local POLICE_TITRE = Font.fromEnum(Enum.Font.LuckiestGuy)
local BRUN = Color3.fromRGB(58, 21, 0)
local DEGRADE_OR = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 247, 184)),
	ColorSequenceKeypoint.new(0.3, Color3.fromRGB(255, 226, 74)),
	ColorSequenceKeypoint.new(0.52, Color3.fromRGB(255, 194, 26)),
	ColorSequenceKeypoint.new(0.76, Color3.fromRGB(255, 154, 18)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(240, 106, 0)),
})
local BANDE_REFLET = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.4, 1),
	NumberSequenceKeypoint.new(0.5, 0.05),
	NumberSequenceKeypoint.new(0.6, 1),
	NumberSequenceKeypoint.new(1, 1),
})
-- Étincelles autour du titre : x, y dans le cadre de 700 × 230, taille, délai
local ETINCELLES = {
	{ 100, 40, 44, 0.35 },
	{ 140, 105, 24, 0.8 },
	{ 590, 40, 28, 0.55 },
	{ 605, 125, 46, 1.1 },
	{ 635, 185, 24, 1.4 },
	{ 105, 180, 26, 1.25 },
}
local ECHELLE_TITRE = 0.85 -- le titre reste au-dessus de la tête du joueur
local titreEnCours: Frame? = nil

local function texteTitre(nom: string, texte: string, taille: number, z: number, parent: Instance): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = nom
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.FontFace = POLICE_TITRE
	t.Text = texte
	t.TextSize = taille
	t.TextColor3 = Color3.new(1, 1, 1)
	t.ZIndex = z
	t.Parent = parent
	return t
end

-- Une lettre : relief brun décalé vers le bas, corps doré cerclé de brun, reflet blanc par-dessus (bande hors champ)
local function lettre(texte: string, taille: number, x: number, parent: Instance): (Frame, UIGradient)
	local largeur = TextService:GetTextSize(texte, taille, Enum.Font.LuckiestGuy, Vector2.new(1000, 1000)).X
	local l = Instance.new("Frame")
	l.Name = "Lettre"
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Size = UDim2.fromOffset(largeur, taille)
	l.Position = UDim2.fromOffset(x + largeur / 2, taille / 2)
	l.BackgroundTransparency = 1
	local epaisseur = math.max(3, taille * 0.085)
	local relief = texteTitre("Relief", texte, taille, 31, l)
	relief.Position = UDim2.fromOffset(0, taille * 0.1)
	relief.TextColor3 = BRUN
	local contourRelief = Instance.new("UIStroke")
	contourRelief.Color = BRUN
	contourRelief.Thickness = epaisseur
	contourRelief.Parent = relief
	local corps = texteTitre("Corps", texte, taille, 32, l)
	local degrade = Instance.new("UIGradient")
	degrade.Color = DEGRADE_OR
	degrade.Rotation = 90
	degrade.Parent = corps
	local contour = Instance.new("UIStroke")
	contour.Color = BRUN
	contour.Thickness = epaisseur
	contour.Parent = corps
	local reflet = texteTitre("Reflet", texte, taille, 33, l)
	local bande = Instance.new("UIGradient")
	bande.Transparency = BANDE_REFLET
	bande.Rotation = 20
	bande.Offset = Vector2.new(-1, 0)
	bande.Parent = reflet
	l.Parent = parent
	return l, bande
end

-- Une ligne de lettres centrée en haut à `y` dans `parent`
local function ligne(texte: string, taille: number, y: number, parent: Instance): (Frame, { Frame }, { UIGradient })
	local f = Instance.new("Frame")
	f.Name = "Ligne"
	f.AnchorPoint = Vector2.new(0.5, 0)
	f.Position = UDim2.new(0.5, 0, 0, y)
	f.BackgroundTransparency = 1
	f.Parent = parent
	local lettres, reflets = {}, {}
	local x = 0
	for debut, fin in utf8.graphemes(texte) do
		local c = string.sub(texte, debut, fin)
		if c == " " then
			x += taille * 0.22
		else
			local l, bande = lettre(c, taille, x, f)
			table.insert(lettres, l)
			table.insert(reflets, bande)
			x += l.Size.X.Offset + 1
		end
	end
	f.Size = UDim2.fromOffset(x, taille)
	return f, lettres, reflets
end

local function etincelle(parent: Instance, x: number, y: number, taille: number, delai: number)
	local e = Instance.new("ImageLabel")
	e.Name = "Etincelle"
	e.AnchorPoint = Vector2.new(0.5, 0.5)
	e.Position = UDim2.fromOffset(x, y)
	e.Size = UDim2.fromOffset(0, 0)
	e.BackgroundTransparency = 1
	e.Image = ICONE_ETINCELLE
	e.ZIndex = 34
	e.Parent = parent
	task.delay(delai, function()
		for _ = 1, 2 do
			if not e.Parent then
				return
			end
			e.Rotation = 0
			tween(e, 0.25, Enum.EasingStyle.Back, { Size = UDim2.fromOffset(taille, taille) })
			tween(e, 0.7, Enum.EasingStyle.Linear, { Rotation = 90 })
			task.wait(0.4)
			tween(e, 0.3, Enum.EasingStyle.Quad, { Size = UDim2.fromOffset(0, 0) })
			task.wait(0.35)
		end
	end)
end

local function niveauUp(gui: ScreenGui, echelle: number, texte: string)
	if titreEnCours then
		titreEnCours:Destroy()
	end
	local e = Instance.new("Frame")
	e.Name = "NiveauUp"
	e.AnchorPoint = Vector2.new(0.5, 0.5)
	e.Size = UDim2.fromOffset(700, 230)
	e.Position = UDim2.fromScale(0.5, 0.24) -- sous le compteur du haut, au-dessus de la tête (et de la pastille x2)
	e.BackgroundTransparency = 1
	e.ZIndex = 30
	local taille = Instance.new("UIScale")
	taille.Scale = echelle * ECHELLE_TITRE
	taille.Parent = e
	titreEnCours = e

	-- Rayons dorés doux qui tournent derrière le titre
	local rayons = Instance.new("Frame")
	rayons.Name = "Rayons"
	rayons.AnchorPoint = Vector2.new(0.5, 0.5)
	rayons.Position = UDim2.fromOffset(350, 105)
	rayons.Size = UDim2.fromOffset(380, 380)
	rayons.BackgroundTransparency = 1
	rayons.ZIndex = 30
	rayons.Parent = e
	for k = 0, 5 do
		local r = Instance.new("Frame")
		r.AnchorPoint = Vector2.new(0.5, 0.5)
		r.Position = UDim2.fromScale(0.5, 0.5)
		r.Size = UDim2.new(0, 34, 1, 0)
		r.Rotation = k * 30
		r.BackgroundColor3 = Color3.fromRGB(255, 226, 120)
		r.BorderSizePixel = 0
		r.ZIndex = 30
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.55),
			NumberSequenceKeypoint.new(1, 1),
		})
		g.Parent = r
		r.Parent = rayons
	end
	local echelleRayons = Instance.new("UIScale")
	echelleRayons.Scale = 0.3
	echelleRayons.Parent = rayons

	local _, lettres, reflets = ligne(Textes.SQUAT_NIVEAU_UP, 76, 18, e)
	local ligneForce, _, refletsForce = ligne(texte, 54, 122, e)
	for _, bande in refletsForce do
		table.insert(reflets, bande)
	end
	e.Parent = gui

	tween(echelleRayons, 0.5, Enum.EasingStyle.Back, { Scale = 1 })
	tween(rayons, 3, Enum.EasingStyle.Linear, { Rotation = 90 })

	-- Les lettres tombent une à une et rebondissent
	for i, l in lettres do
		local fin = l.Position
		l.Position = fin - UDim2.fromOffset(0, 150)
		l.Rotation = -14
		l.Visible = false
		local s = Instance.new("UIScale")
		s.Scale = 0.3
		s.Parent = l
		task.delay((i - 1) * 0.06, function()
			l.Visible = true
			tween(l, 0.4, Enum.EasingStyle.Back, { Position = fin, Rotation = 0 })
			tween(s, 0.4, Enum.EasingStyle.Back, { Scale = 1 })
		end)
	end

	-- « +N FORCE » éclate dessous, et le compteur de force du HUD rebondit
	local echelleForce = Instance.new("UIScale")
	echelleForce.Scale = 0.2
	echelleForce.Parent = ligneForce
	ligneForce.Visible = false
	task.delay(0.75, function()
		ligneForce.Visible = true
		tween(echelleForce, 0.35, Enum.EasingStyle.Back, { Scale = 1 })
		local hud = player:FindFirstChildOfClass("PlayerGui"):FindFirstChild("HudPrincipal")
		local compteur = hud and hud:FindFirstChild("Valeurs") and hud.Valeurs:FindFirstChild("Puissance")
		if compteur then
			for _, nom in { "Icone", "Valeur" } do
				local o = compteur:FindFirstChild(nom)
				if o and o:IsA("GuiObject") then
					Interface.rebond(o, 1.4)
				end
			end
		end
	end)

	-- Reflet blanc qui balaie chaque lettre, de gauche à droite
	for i, bande in reflets do
		task.delay(1 + (i - 1) * 0.05, function()
			tween(bande, 0.45, Enum.EasingStyle.Linear, { Offset = Vector2.new(1, 0) })
		end)
	end

	for _, p in ETINCELLES do
		etincelle(e, p[1], p[2], p[3], p[4])
	end

	task.delay(2.6, function()
		if titreEnCours ~= e then
			return
		end
		effacer(e, 0.35)
		tween(taille, 0.35, Enum.EasingStyle.Quad, { Scale = echelle * ECHELLE_TITRE * 1.15 })
		task.wait(0.36)
		e:Destroy()
		if titreEnCours == e then
			titreEnCours = nil
		end
	end)
end

-- Animation de fin de niveau : éclat blanc sur la barre et rebond (le grand titre « NIVEAU UP! » dit le reste)
local function finDeNiveau(barre: Frame, lblNiveau: TextLabel)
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
					finDeNiveau(barre, lblNiveau)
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
			-- un niveau gagné : le titre « NIVEAU UP! » seul (la goutte s'y mêlerait)
			if niveaux > 0 then
				niveauUp(gui, k, string.format(Textes.SQUAT_GAIN_PUISSANCE, Nombres.abreger(niveaux)))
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
