-- PanneauPuissance : réglage de la puissance du saut (HUD.md). L'écran est construit dans StarterGui
-- (assets/plans/panneau_puissance.luau). S'ouvre et se ferme par le bouton Regler du HUD, se ferme par la croix et
-- quand le HUD est caché (mode saut). Curseur du minimum au maximum, bouton MAX, sous-zone d'atterrissage en direct ;
-- la valeur part au serveur (ChoisirPuissance) au lâcher. C'est le seul réglage qui change la distance ([[Saut]]).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local SautConfig = require(Config:WaitForChild("Saut"))
local Squat = require(Config:WaitForChild("Squat"))
local Textes = require(Config:WaitForChild("Textes"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Map = require(Shared:WaitForChild("Util"):WaitForChild("Map"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))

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
	lblValeur.Text = string.format(Textes.PUISSANCE_REGLAGE, Nombres.abreger(v), Nombres.abreger(max))
	local _, sz = Map.atterrissage(Squat.distance(v))
	lblArrivee.Text = if sz
		then string.format(
			Textes.PUISSANCE_ATTERRISSAGE,
			sz:GetAttribute("Zone") or 0,
			sz:GetAttribute("SousZone") or 0
		)
		else Textes.PUISSANCE_ATTERRISSAGE_INCONNU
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
	Interface.suivreEchelle(groupe:WaitForChild("Echelle") :: UIScale)
	local cadre = groupe:WaitForChild("Cadre")
	lblValeur = cadre:WaitForChild("Valeur") :: TextLabel
	lblArrivee = cadre:WaitForChild("Arrivee") :: TextLabel
	barre = cadre:WaitForChild("Barre") :: Frame
	curseur = barre:WaitForChild("Curseur") :: Frame

	local hud = Interface.ecran("HudPrincipal")
	local boutonRegler = hud:WaitForChild("Valeurs"):WaitForChild("Puissance"):WaitForChild("Regler") :: GuiButton
	boutonRegler.Activated:Connect(function()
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
	end);
	(cadre:WaitForChild("Fermer") :: GuiButton).Activated:Connect(fermer);
	(cadre:WaitForChild("Max") :: GuiButton).Activated:Connect(function()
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
