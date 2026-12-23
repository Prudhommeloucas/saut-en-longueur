-- PanneauPuissance : réglage de la puissance du saut (HUD.md). L'écran est construit dans StarterGui
-- (assets/plans/panneau_puissance.luau). S'ouvre et se ferme par le bouton Regler du HUD, se ferme par la croix et
-- quand le HUD est caché (mode saut). Curseur du minimum au maximum, bouton MAX, sous-zone d'atterrissage en direct ;
-- la valeur part au serveur (ChoisirPuissance) au lâcher. C'est le seul réglage qui change la distance ([[Saut]]).
-- Style de la maquette « 5 · Puissance » de la planche Jackpot (T-502) : valeur en rose et maximum en blanc, curseur
-- blanc lumineux, pastille de la sous-zone d'atterrissage (« DÉSERT 2 »).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local SautConfig = require(Config:WaitForChild("Saut"))
local Squat = require(Config:WaitForChild("Squat"))
local IndexConfig = require(Config:WaitForChild("Index"))
local Textes = require(Config:WaitForChild("Textes"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Map = require(Shared:WaitForChild("Util"):WaitForChild("Map"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local Style = require(script.Parent.Parent:WaitForChild("Style"))

local player = Players.LocalPlayer
local MIN = Squat.PUISSANCE_DEPART

local Panneau = {}

local gui: ScreenGui
local lblValeur: TextLabel, lblArrivee: TextLabel
local barre: Frame, curseur: Frame
local valeur = MIN
local glisse = false

local function maximum(): number
	local max = player:GetAttribute("PuissanceMax")
	return math.max(MIN, if type(max) == "number" then max else MIN)
end

local function afficher(v: number)
	valeur = v
	local max = maximum()
	curseur.Position = UDim2.fromScale(if max > MIN then (v - MIN) / (max - MIN) else 1, 0.5)
	-- « 40 / 59 » : la valeur en rose, « / 59 » plus petit et en blanc
	local texte = string.format(Textes.PUISSANCE_REGLAGE, Nombres.abreger(v), Nombres.abreger(max))
	local coupe = string.find(texte, "/", 1, true)
	lblValeur.Text = if coupe
		then string.sub(texte, 1, coupe - 1) .. '<font size="20" color="#FFFFFF">' .. string.sub(texte, coupe) .. "</font>"
		else texte
	-- pastille : nom de la zone et numéro de la sous-zone (« DÉSERT 2 »)
	local _, sz = Map.atterrissage(Squat.distance(v))
	local z = sz and sz:GetAttribute("Zone")
	local zone = type(z) == "number" and IndexConfig.ZONES[z]
	lblArrivee.Text = if sz and zone
		then string.format("%s %d", Style.majuscules(zone.nom), sz:GetAttribute("SousZone") or 0)
		elseif sz then string.format("%d-%d", z or 0, sz:GetAttribute("SousZone") or 0)
		else "?"
end

local function majDepuisServeur()
	if not glisse then
		afficher(SautConfig.puissanceUtilisee(player:GetAttribute("PuissanceChoisie"), maximum(), MIN))
	end
end

local function regler(x: number)
	local part = math.clamp((x - barre.AbsolutePosition.X) / math.max(1, barre.AbsoluteSize.X), 0, 1)
	afficher(math.floor(MIN + part * (maximum() - MIN) + 0.5))
end

local function estAppui(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function fermer()
	glisse = false
	Interface.fermer(gui)
end

function Panneau.demarrer()
	gui = Interface.ecran("PanneauPuissance")
	local groupe = gui:WaitForChild("Groupe")
	local echelle = groupe:WaitForChild("Echelle") :: UIScale
	Interface.suivreEchelle(echelle)
	if Interface.tactile() then
		-- sur écran tactile les valeurs du HUD sont en haut à gauche (H-028) : le panneau s'ouvre à leur droite
		groupe.AnchorPoint = Vector2.zero
		local function placer()
			groupe.Position = UDim2.fromOffset(14 + 200 * echelle.Scale, 6)
		end
		placer()
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(placer)
	end
	local cadre = groupe:WaitForChild("FenetreJackpot")
	lblValeur = cadre:WaitForChild("Valeur") :: TextLabel
	lblArrivee = cadre:WaitForChild("Arrivee"):WaitForChild("Contenu"):WaitForChild("Zone") :: TextLabel
	barre = cadre:WaitForChild("Barre") :: Frame
	curseur = barre:WaitForChild("Curseur") :: Frame

	local hud = Interface.ecran("HudPrincipal")
	local boutonRegler = hud:WaitForChild("Valeurs"):WaitForChild("Puissance"):WaitForChild("Regler") :: GuiButton
	Interface.auDoigt(boutonRegler, { 10, 10, 14, 10 }, function()
		if gui.Enabled then
			fermer()
		else
			majDepuisServeur()
			Interface.ouvrir(gui, nil, boutonRegler)
		end
	end)
	hud:GetPropertyChangedSignal("Enabled"):Connect(function()
		if not hud.Enabled then
			fermer()
		end
	end)
	Interface.auDoigt(cadre:WaitForChild("Bandeau"):WaitForChild("Fermer") :: GuiButton, { 10, 8, 10, 8 }, fermer)
	Interface.auDoigt(cadre:WaitForChild("Max") :: GuiButton, { 10, 8, 10, 8 }, function()
		afficher(maximum())
		Remotes.ChoisirPuissance:FireServer(maximum())
	end)

	barre.InputBegan:Connect(function(input)
		if estAppui(input) then
			glisse = true
			Interface.rebond(curseur, 1.35)
			regler(input.Position.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if
			glisse
			and (
				input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			regler(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if glisse and estAppui(input) then
			glisse = false
			Remotes.ChoisirPuissance:FireServer(valeur)
		end
	end)

	player:GetAttributeChangedSignal("PuissanceMax"):Connect(majDepuisServeur)
	player:GetAttributeChangedSignal("PuissanceChoisie"):Connect(majDepuisServeur)
	majDepuisServeur()
end

return Panneau
