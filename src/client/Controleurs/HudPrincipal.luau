-- HudPrincipal : écran de jeu permanent (HUD.md). Les écrans HudPrincipal et BarreSacADos sont construits dans
-- StarterGui (assets/plans/hud_principal.luau) ; ce contrôleur met à jour la puissance et l'argent, et cache le HUD
-- pendant le mode saut. Regler, Index, Boutique et Animaux ouvrent chacun un écran, géré par son propre contrôleur
-- (PanneauPuissance, EcranIndex, EcranBoutique, EcranAnimaux).
-- Animations de la maquette « 1 · HUD principal » (planche Jackpot, T-502, HUD.md) : les boutons de menu restent
-- immobiles (ils ne flottent plus, demande de Mathieu le 2026-12-18), rayons dorés qui tournent derrière la Boutique (un tour en 9 s), reflet qui la
-- balaie (toutes les 2,8 s), étincelle qui scintille, pastille rouge qui bat sur Animaux (animaux nouveaux depuis
-- la dernière ouverture de l'écran Animaux), « +$ » qui montent de l'argent, revenu par seconde sous l'argent.
-- Sur écran tactile (H-028), tout passe en haut et en plus petit, hors des pouces (rangerTactile) : Index et Boutique
-- côte à côte en haut à gauche, la puissance et l'argent dessous, Animaux en haut à droite (« Auto » dessous : SautAuto).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SautConfig = require(Shared:WaitForChild("Config"):WaitForChild("Saut"))
local Squat = require(Shared:WaitForChild("Config"):WaitForChild("Squat"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Textes = require(Shared:WaitForChild("Config"):WaitForChild("Textes"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))

local player = Players.LocalPlayer

local HudPrincipal = {}

local ecrans: { ScreenGui } = {}

local ARGENT = Color3.fromHex("5EF08E")
local ENCRE = Color3.fromHex("07122B")
local ROUGE = Color3.fromHex("FF3B5C")
local POLICE = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Italic)

local function tween(o: Instance, duree: number, props: { [string]: any }, style: Enum.EasingStyle?)
	local t =
		TweenService:Create(o, TweenInfo.new(duree, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

-- Reflet blanc en biais qui traverse le fond du bouton toutes les 2,8 s
local function balayer(fond: GuiObject)
	local f = Instance.new("Frame")
	f.Name = "Balayage" -- nom ignoré par Lumiere
	f.Size = UDim2.fromScale(1, 1)
	f.BackgroundColor3 = Color3.new(1, 1, 1)
	f.BorderSizePixel = 0
	f.ZIndex = fond.ZIndex
	local coin = fond:FindFirstChildOfClass("UICorner")
	if coin then
		coin:Clone().Parent = f
	end
	local g = Instance.new("UIGradient")
	g.Rotation = 20
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.42, 1),
		NumberSequenceKeypoint.new(0.5, 0.25),
		NumberSequenceKeypoint.new(0.58, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	g.Offset = Vector2.new(-1, 0)
	g.Parent = f
	f.Parent = fond
	task.spawn(function()
		while f.Parent do
			task.wait(1.54)
			g.Offset = Vector2.new(-1, 0)
			tween(g, 1.26, { Offset = Vector2.new(1.1, 0) }, Enum.EasingStyle.Sine).Completed:Wait()
		end
	end)
end

-- Rayons qui tournent (un tour en 9 s) et étincelle qui scintille (1,6 s). Ils suivent la Boutique quand elle glisse
-- au bord à l'ouverture d'un menu (H-055 : sinon la lueur restait seule à l'écran, sans le bouton)
local function rayonsEtEtincelle(gauche: Instance, boutique: GuiObject)
	local rayons = gauche:FindFirstChild("Rayons")
	local etincelle = gauche:FindFirstChild("Etincelle")
	local reference = boutique.Position
	local suiveurs = {}
	for _, o in { rayons, etincelle } do
		if o and o:IsA("GuiObject") then
			table.insert(suiveurs, { objet = o, place = o.Position })
		end
	end
	local barres = {}
	if rayons then
		for _, r in rayons:GetChildren() do
			if r:IsA("GuiObject") then
				table.insert(barres, { objet = r, angle = r.Rotation })
			end
		end
	end
	local scintille = etincelle and etincelle:FindFirstChild("Scintille") :: UIScale?
	local branches = {}
	if etincelle then
		for _, b in etincelle:GetChildren() do
			if b:IsA("GuiObject") then
				table.insert(branches, b)
			end
		end
	end
	RunService.RenderStepped:Connect(function()
		local ecart = boutique.Position - reference
		for _, s in suiveurs do
			s.objet.Position = s.place + ecart
		end
		local t = os.clock()
		for _, b in barres do
			b.objet.Rotation = b.angle + t * 40
		end
		local k = 0.5 - 0.5 * math.cos(t * math.pi * 2 / 1.6) -- 0 → 1 → 0
		if scintille then
			scintille.Scale = 0.6 + 0.4 * k
		end
		for _, b in branches do
			b.BackgroundTransparency = 0.8 - 0.8 * k
		end
	end)
end

-- « +$ » vert qui monte au-dessus de l'argent (de 10 sous le départ à 40 au-dessus, en 1,8 s)
local function envol(hud: ScreenGui, depuis: GuiObject, gain: number, echelle: number)
	local t = Instance.new("TextLabel")
	t.Name = "Envol"
	t.BackgroundTransparency = 1
	t.AnchorPoint = Vector2.new(0, 1)
	t.AutomaticSize = Enum.AutomaticSize.XY
	t.Size = UDim2.new()
	t.FontFace = POLICE
	t.TextColor3 = ARGENT
	t.TextSize = 20 * echelle
	t.Text = "+$" .. Nombres.abreger(gain)
	t.TextTransparency = 1
	t.ZIndex = 10
	local trait = Instance.new("UIStroke")
	trait.Color = ENCRE
	trait.Thickness = 1.6 * echelle
	trait.Transparency = 1
	trait.Parent = t
	-- à droite du montant, comme sur la planche (il ne passe pas sur la puissance)
	local x = depuis.AbsolutePosition.X + depuis.AbsoluteSize.X + (24 + math.random(-6, 6)) * echelle
	local y = depuis.AbsolutePosition.Y
	t.Position = UDim2.fromOffset(x, y + 10 * echelle)
	t.Parent = hud
	tween(t, 1.8, { Position = UDim2.fromOffset(x, y - 40 * echelle) }, Enum.EasingStyle.Quad)
	tween(t, 0.36, { TextTransparency = 0 })
	tween(trait, 0.36, { Transparency = 0 })
	task.delay(0.36, function()
		tween(t, 1.44, { TextTransparency = 1 }, Enum.EasingStyle.Linear)
		tween(trait, 1.44, { Transparency = 1 }, Enum.EasingStyle.Linear)
	end)
	task.delay(1.85, t.Destroy, t)
end

-- Pastille rouge en haut à gauche du bouton (24 de haut, 9 hors du bouton) : nombre de nouveautés, qui bat
local function pastille(b: GuiObject): (number) -> ()
	local p = Instance.new("Frame")
	p.Name = "Pastille"
	p.Position = UDim2.fromOffset(-9, -9)
	p.Size = UDim2.fromOffset(24, 24)
	p.AutomaticSize = Enum.AutomaticSize.X
	p.BackgroundColor3 = Color3.new(1, 1, 1)
	p.ZIndex = 6
	p.Visible = false
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0, 12)
	coin.Parent = p
	local trait = Instance.new("UIStroke")
	trait.Color = ENCRE
	trait.Thickness = 2
	trait.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	trait.Parent = p
	local degrade = Instance.new("UIGradient")
	degrade.Rotation = 60
	degrade.Color = ColorSequence.new(Color3.fromHex("FF8FA2"), ROUGE)
	degrade.Parent = p
	local reflet = Instance.new("Folder")
	reflet.Name = "Reflet" -- Lumiere n'en ajoute pas
	reflet.Parent = p
	local battement = Instance.new("UIScale")
	battement.Name = "Battement"
	battement.Parent = p
	local t = Instance.new("TextLabel")
	t.Name = "Texte"
	t.BackgroundTransparency = 1
	t.AutomaticSize = Enum.AutomaticSize.X
	t.Size = UDim2.new(0, 24, 1, 0)
	t.FontFace = POLICE
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextSize = 13
	t.ZIndex = 7
	t.Parent = p
	local ombre = Instance.new("UIStroke")
	ombre.Color = ENCRE
	ombre.Thickness = 1.2
	ombre.Parent = t
	p.Parent = b
	RunService.RenderStepped:Connect(function()
		if p.Visible then
			battement.Scale = 1.075 - 0.075 * math.cos(os.clock() * math.pi * 2)
		end
	end)
	return function(n: number)
		p.Visible = n > 0
		t.Text = if n > 9 then "9+" else tostring(n)
	end
end

-- Place des éléments sur écran tactile (les places du plan restent celles du PC)
local TACTILE_MENU, TACTILE_ANIMAUX, TACTILE_VALEURS = 0.65, 0.75, 0.85 -- taille par rapport au PC
local function rangerTactile(hud: ScreenGui)
	local gauche, droite = hud:WaitForChild("Gauche") :: Frame, hud:WaitForChild("Droite") :: Frame
	local valeurs = hud:WaitForChild("Valeurs") :: Frame
	gauche.AnchorPoint = Vector2.zero
	gauche.Position = UDim2.fromOffset(16, 6)
	gauche.Size = UDim2.fromOffset(184, 80)
	-- la Boutique passe de sous l'Index à sa droite, avec ses rayons et son étincelle (décalage et non position : son
	-- ancre a pu être recentrée par Interface.animerBouton)
	local decalage = UDim2.fromOffset(104, -110)
	for _, nom in { "Boutique", "Rayons", "Etincelle" } do
		local o = gauche:FindFirstChild(nom) :: GuiObject?
		if o then
			o.Position += decalage
		end
	end
	droite.AnchorPoint = Vector2.new(1, 0)
	droite.Position = UDim2.new(1, -16, 0, 6)
	valeurs.AnchorPoint = Vector2.zero
	local echelle = gauche:WaitForChild("Echelle") :: UIScale
	Interface.suivreEchelle(echelle, TACTILE_MENU)
	Interface.suivreEchelle(droite:WaitForChild("Echelle") :: UIScale, TACTILE_ANIMAUX)
	Interface.suivreEchelle(valeurs:WaitForChild("Echelle") :: UIScale, TACTILE_VALEURS)
	local function placer()
		Interface.deplacer(valeurs, UDim2.fromOffset(14, 6 + 100 * echelle.Scale)) -- sous les noms des boutons
	end
	echelle:GetPropertyChangedSignal("Scale"):Connect(placer)
	placer()
end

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

	if Interface.tactile() then
		rangerTactile(hud)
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
	local boutique = gauche:WaitForChild("Boutique") :: GuiObject
	local animaux = hud:WaitForChild("Droite"):WaitForChild("Animaux") :: GuiObject
	balayer(boutique:WaitForChild("Fond") :: GuiObject)
	rayonsEtEtincelle(gauche, boutique)
	local majPastille = pastille(animaux)

	-- Animaux nouveaux depuis la dernière ouverture de l'écran Animaux
	local nouveaux, connus = 0, nil :: number?
	Remotes.AnimauxEtat.OnClientEvent:Connect(function(liste)
		if type(liste) ~= "table" then
			return
		end
		local n = #liste
		if connus and n > connus then
			nouveaux += n - connus
			majPastille(nouveaux)
		end
		connus = n
	end)
	task.spawn(function()
		local ecranAnimaux = player:WaitForChild("PlayerGui"):WaitForChild("EcranAnimaux") :: ScreenGui
		ecranAnimaux:GetPropertyChangedSignal("Enabled"):Connect(function()
			if ecranAnimaux.Enabled then
				nouveaux = 0
				majPastille(0)
			end
		end)
	end)

	local lblPuissance = valeurs:WaitForChild("Puissance"):WaitForChild("Valeur") :: TextLabel
	local lblArgent = valeurs:WaitForChild("Argent"):WaitForChild("Valeur") :: TextLabel
	local lblRevenu = valeurs:WaitForChild("Revenu"):WaitForChild("Etiquette"):WaitForChild("Valeur") :: TextLabel

	-- Revenu par seconde de l'enclos (attribut posé par le service Enclos)
	local function majRevenu()
		local r = player:GetAttribute("RevenuParSeconde")
		lblRevenu.Text = "+"
			.. string.format(Textes.ANIMAUX_REVENU, Nombres.abreger(if type(r) == "number" then r else 0))
	end
	player:GetAttributeChangedSignal("RevenuParSeconde"):Connect(majRevenu)
	majRevenu()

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
		local echelle = valeurs:FindFirstChild("Echelle") :: UIScale?
		local avant = argent.Value
		local dernier = 0
		argent.Changed:Connect(function()
			majArgent()
			Interface.rebond(lblArgent, 1.3)
			-- un « +$ » au plus tous les quarts de seconde, pour le gain cumulé
			local gain = argent.Value - avant
			if gain > 0 and os.clock() - dernier >= 0.25 then
				dernier = os.clock()
				avant = argent.Value
				envol(hud, lblArgent, gain, if echelle then echelle.Scale else 1)
			elseif gain < 0 then
				avant = argent.Value
			end
		end)
		majArgent()
	end)
end

return HudPrincipal
