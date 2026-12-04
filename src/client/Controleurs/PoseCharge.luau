-- PoseCharge : le mouvement du joueur pendant la charge du saut et à la réception, posé par le code (moteur
-- Posture), avec une aura dorée (Highlight) qui pulse pendant la charge. Chaque joueur le pose chez lui : sur son
-- propre personnage (contrôleur Saut) et sur ceux des autres pendant leur charge (attribut EnSaut posé par le
-- serveur), donc la charge est vue de tous. Remplace l'animation « jauge » générée, dont les jambes rentraient dans
-- le buste.
--
-- Le mouvement est une suite de poses clés, comme un saut en longueur sans élan : les bras partent en avant sur la
-- pointe des pieds, le joueur plonge en flexion en jetant les bras loin derrière lui, relance les bras une fois, puis
-- s'enfonce au maximum (pendant le ralenti), tête levée vers le couloir.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Posture = require(script.Parent.Parent:WaitForChild("Posture"))

local SautConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Saut"))

local player = Players.LocalPlayer

local OR = Color3.fromRGB(255, 205, 80)

type Pose = Posture.Pose
type Cle = Posture.Cle

local REPOS = Posture.REPOS

-- Charge : a de 0 (clic) à 1 (décollage) ; le ralenti commence à SautConfig.RALENTI_DEBUT (0,82)
local CHARGE: { Cle } = {
	{ a = 0, pose = REPOS },
	{ -- les bras partent en avant et en haut, le joueur se hausse sur la pointe des pieds
		a = 0.16,
		pose = {
			bassin = 0,
			buste = 6,
			tete = 4,
			hanche = -4,
			ecartJambe = 4,
			genou = -4,
			talon = -22,
			epaule = 115,
			ecartBras = 8,
			coude = 15,
			poignet = 0,
		},
	},
	{ -- il plonge en flexion et jette les bras loin derrière lui
		a = 0.42,
		pose = {
			bassin = -16,
			buste = -10,
			tete = 24,
			hanche = 78,
			ecartJambe = 8,
			genou = -100,
			talon = 0,
			epaule = -62,
			ecartBras = 10,
			coude = 20,
			poignet = -10,
		},
	},
	{ -- il relance les bras une fois en remontant un peu
		a = 0.6,
		pose = {
			bassin = -13,
			buste = -8,
			tete = 20,
			hanche = 70,
			ecartJambe = 8,
			genou = -90,
			talon = 0,
			epaule = -18,
			ecartBras = 8,
			coude = 35,
			poignet = 0,
		},
	},
	{ -- il redescend, bras derrière, au début du ralenti
		a = 0.82,
		pose = {
			bassin = -20,
			buste = -12,
			tete = 30,
			hanche = 88,
			ecartJambe = 9,
			genou = -114,
			talon = 0,
			epaule = -80,
			ecartBras = 14,
			coude = 15,
			poignet = -15,
		},
	},
	{ -- au bout du ressort, juste avant le décollage
		a = 1,
		pose = {
			bassin = -22,
			buste = -12,
			tete = 34,
			hanche = 94,
			ecartJambe = 10,
			genou = -124,
			talon = 0,
			epaule = -92,
			ecartBras = 16,
			coude = 10,
			poignet = -20,
		},
	},
}

-- Réception : r de 0 (impact) à 1 (debout) ; genoux pliés qui amortissent, bras en avant pour l'équilibre
local RECEPTION: { Cle } = {
	{
		a = 0,
		pose = {
			bassin = -18,
			buste = -16,
			tete = 28,
			hanche = 96,
			ecartJambe = 10,
			genou = -128,
			talon = 0,
			epaule = 40,
			ecartBras = 28,
			coude = 25,
			poignet = 0,
		},
	},
	{
		a = 0.3,
		pose = {
			bassin = -20,
			buste = -18,
			tete = 26,
			hanche = 100,
			ecartJambe = 10,
			genou = -134,
			talon = 0,
			epaule = 30,
			ecartBras = 30,
			coude = 30,
			poignet = 0,
		},
	},
	{ a = 1, pose = REPOS },
}

local PoseCharge = {}

local auras = setmetatable({}, { __mode = "k" }) -- [Model] = Highlight
local lisse = Posture.lisse

-- Pose la charge au point a (0 à 1) ; tremblement en degrés, ajouté au bassin et au buste. À appeler à chaque image.
-- horloge : temps qui fait respirer le joueur et pulser l'aura (ralenti pendant le ralenti) ; os.clock() sinon.
function PoseCharge.poser(char: Model, a: number, tremblement: number?, horloge: number?)
	local h = horloge or os.clock()
	local pose = Posture.interpoler(CHARGE, a)
	pose.buste += math.sin(h * 3) * 1.5 * lisse(a / 0.42) -- respiration, une fois en flexion
	Posture.poser(char, pose, tremblement)

	-- Aura dorée qui pulse de plus en plus vite et fort
	local aura = auras[char]
	if not (aura and aura.Parent) then
		local hl = Instance.new("Highlight")
		hl.Name = "AuraCharge"
		hl.FillColor = OR
		hl.OutlineColor = Color3.new(1, 1, 1)
		hl.DepthMode = Enum.HighlightDepthMode.Occluded
		hl.FillTransparency = 1
		hl.OutlineTransparency = 1
		hl.Parent = char
		auras[char] = hl
		aura = hl
	end
	local pulse = 0.5 + 0.5 * math.sin(h * (6 + 18 * a))
	local force = lisse(a / 0.7)
	-- remplissage léger (sinon, avec le flou lumineux, le personnage devient blanc), contour franc
	aura.FillTransparency = 1 - force * (0.06 + 0.12 * pulse)
	aura.OutlineTransparency = 1 - force * (0.55 + 0.45 * pulse)
end

-- Pose la réception au point r (0 : impact, 1 : debout). À appeler à chaque image, puis remettre.
function PoseCharge.reception(char: Model, r: number)
	Posture.poser(char, Posture.interpoler(RECEPTION, r))
end

-- Remet les articulations ; avec eclat, l'aura jette un dernier éclair avant de s'éteindre (décollage)
function PoseCharge.remettre(char: Model, eclat: boolean?)
	Posture.remettre(char)
	local aura = auras[char]
	auras[char] = nil
	if aura then
		if eclat then
			aura.FillTransparency = 0.45
			aura.OutlineTransparency = 0
			TweenService:Create(aura, TweenInfo.new(0.5), { FillTransparency = 1, OutlineTransparency = 1 }):Play()
			task.delay(0.55, function()
				aura:Destroy()
			end)
		else
			aura:Destroy()
		end
	end
end

-- La charge d'un autre joueur, vue chez soi : de son lancer (EnSaut) au décollage
local function suivre(autre: Player)
	autre:GetAttributeChangedSignal("EnSaut"):Connect(function()
		local char = autre.Character
		if autre:GetAttribute("EnSaut") ~= true or not char then
			return
		end
		local debut = os.clock()
		local horloge = 0
		local connexion
		connexion = RunService.RenderStepped:Connect(function(dt)
			local t = os.clock() - debut
			if t >= SautConfig.dureeCharge() or not char.Parent then
				connexion:Disconnect()
				PoseCharge.remettre(char, char.Parent ~= nil)
				return
			end
			local a, vitesse = SautConfig.progresCharge(t)
			horloge += dt * vitesse
			local force = math.clamp((a - 0.3) / 0.7, 0, 1)
			PoseCharge.poser(char, a, math.sin(horloge * 55) * 2.5 * force, horloge)
		end)
	end)
end

function PoseCharge.demarrer()
	Players.PlayerAdded:Connect(suivre)
	for _, autre in Players:GetPlayers() do
		if autre ~= player then
			suivre(autre)
		end
	end
end

return PoseCharge
