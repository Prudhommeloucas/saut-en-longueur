-- HudPrincipal : écran de jeu permanent (HUD.md). Les écrans HudPrincipal et BarreSacADos sont construits dans
-- StarterGui (assets/plans/hud_principal.luau) ; ce contrôleur met à jour la puissance et l'argent, et cache le HUD
-- pendant le mode saut. Regler, Index, Boutique et Animaux ouvrent chacun un écran, géré par son propre contrôleur
-- (PanneauPuissance, EcranIndex, EcranBoutique, EcranAnimaux).
-- Animations du style Jackpot (T-502, HUD.md) : icônes des boutons de menu qui flottent, reflet qui balaie la
-- Boutique, « +$ » qui s'envolent de l'argent quand il monte, pastille rouge qui bat sur Animaux tant que des
-- animaux nouveaux n'ont pas été vus (remise à zéro à l'ouverture de l'écran Animaux).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SautConfig = require(Shared:WaitForChild("Config"):WaitForChild("Saut"))
local Squat = require(Shared:WaitForChild("Config"):WaitForChild("Squat"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Remotes = require(Shared:WaitForChild("Remotes"))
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

-- Icônes des boutons de menu qui flottent doucement, chacune à son rythme
local function flotter(boutons: { GuiObject })
	local icones = {}
	for i, b in boutons do
		local icone = b:FindFirstChild("Icone")
		if icone and icone:IsA("GuiObject") then
			table.insert(icones, { icone = icone, place = icone.Position, phase = i * 1.7 })
		end
	end
	RunService.RenderStepped:Connect(function()
		local t = os.clock()
		for _, e in icones do
			e.icone.Position = e.place + UDim2.fromOffset(0, 2.5 * math.sin(t * 2.2 + e.phase))
		end
	end)
end

-- Reflet blanc en biais qui traverse le bouton toutes les quelques secondes
local function balayer(b: GuiObject, periode: number)
	local f = Instance.new("Frame")
	f.Name = "Balayage" -- nom ignoré par Lumiere
	f.Size = UDim2.fromScale(1, 1)
	f.BackgroundColor3 = Color3.new(1, 1, 1)
	f.BorderSizePixel = 0
	f.ZIndex = 3
	local coin = b:FindFirstChildOfClass("UICorner")
	if coin then
		coin:Clone().Parent = f
	end
	local g = Instance.new("UIGradient")
	g.Rotation = 20
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.4, 1),
		NumberSequenceKeypoint.new(0.5, 0.35),
		NumberSequenceKeypoint.new(0.6, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	g.Offset = Vector2.new(-1, 0)
	g.Parent = f
	f.Parent = b
	task.spawn(function()
		while f.Parent do
			g.Offset = Vector2.new(-1, 0)
			tween(g, 0.9, { Offset = Vector2.new(1, 0) }, Enum.EasingStyle.Sine).Completed:Wait()
			task.wait(periode)
		end
	end)
end

-- « +$ » vert qui s'envole au-dessus de l'argent
local function envol(hud: ScreenGui, depuis: GuiObject, gain: number, echelle: number)
	local t = Instance.new("TextLabel")
	t.Name = "Envol"
	t.BackgroundTransparency = 1
	t.AnchorPoint = Vector2.new(0, 1)
	t.AutomaticSize = Enum.AutomaticSize.XY
	t.Size = UDim2.new()
	t.FontFace = POLICE
	t.TextColor3 = ARGENT
	t.TextSize = 24 * echelle
	t.Text = "+$" .. Nombres.abreger(gain)
	t.ZIndex = 10
	local trait = Instance.new("UIStroke")
	trait.Color = ENCRE
	trait.Thickness = 2.5 * echelle
	trait.Parent = t
	local x = depuis.AbsolutePosition.X + math.random(-6, 18) * echelle
	local y = depuis.AbsolutePosition.Y - 4 * echelle
	t.Position = UDim2.fromOffset(x, y)
	t.Parent = hud
	tween(t, 1.1, { Position = UDim2.fromOffset(x + 10 * echelle, y - 70 * echelle) })
	task.delay(0.5, function()
		tween(t, 0.6, { TextTransparency = 1 })
		tween(trait, 0.6, { Transparency = 1 })
	end)
	task.delay(1.2, t.Destroy, t)
end

-- Pastille rouge en haut à droite d'un bouton : nombre de nouveautés, qui bat
local function pastille(b: GuiObject): (number) -> ()
	local p = Instance.new("Frame")
	p.Name = "Pastille"
	p.AnchorPoint = Vector2.new(0.5, 0.5)
	p.Position = UDim2.new(1, -10, 0, 8) -- reste dans l'écran : le bouton est collé au bord droit
	p.Size = UDim2.fromOffset(26, 26)
	p.BackgroundColor3 = ROUGE
	p.ZIndex = 6
	p.Visible = false
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(1, 0)
	coin.Parent = p
	local trait = Instance.new("UIStroke")
	trait.Color = ENCRE
	trait.Thickness = 2.5
	trait.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	trait.Parent = p
	local reflet = Instance.new("Folder")
	reflet.Name = "Reflet" -- Lumiere n'en ajoute pas
	reflet.Parent = p
	local battement = Instance.new("UIScale")
	battement.Name = "Battement"
	battement.Parent = p
	local t = Instance.new("TextLabel")
	t.Name = "Texte"
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.FontFace = POLICE
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextSize = 15
	t.ZIndex = 7
	t.Parent = p
	local ombre = Instance.new("UIStroke")
	ombre.Color = ENCRE
	ombre.Thickness = 1.5
	ombre.Parent = t
	p.Parent = b
	RunService.RenderStepped:Connect(function()
		if p.Visible then
			battement.Scale = 1 + 0.12 * math.max(0, math.sin(os.clock() * 6))
		end
	end)
	return function(n: number)
		p.Visible = n > 0
		t.Text = if n > 9 then "9+" else tostring(n)
	end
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
	flotter({ gauche:WaitForChild("Index") :: GuiObject, boutique, animaux })
	balayer(boutique, 3)

	-- Animaux nouveaux depuis la dernière ouverture de l'écran Animaux
	local nouveaux, connus = 0, nil :: number?
	local majPastille = pastille(animaux)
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
