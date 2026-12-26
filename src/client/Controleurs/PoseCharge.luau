-- PoseCharge : le mouvement du joueur pendant la charge du saut, au décollage et à la réception, posé par le code
-- (moteur Posture). Chaque joueur le pose chez lui : sur son propre personnage (contrôleur Saut) et, pour la charge, sur
-- ceux des autres (attribut EnSaut posé par le serveur), donc la charge est vue de tous.
--
-- Charge (H-044), une suite de poses clés : un petit rebond pour prendre l'élan, un bond bras levés, puis le joueur
-- s'écrase en flexion profonde (le sol casse, EffetsSaut), tient la tension bras tendus derrière lui, et part.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Posture = require(script.Parent.Parent:WaitForChild("Posture"))

local SautConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Saut"))

local player = Players.LocalPlayer

type Pose = Posture.Pose
type Cle = Posture.Cle

local REPOS = Posture.REPOS

local TOTAL = SautConfig.dureeCharge()
local FIN_LANCEMENT = 0.9 -- s (temps ralenti) couvertes par LANCEMENT
local BOND_HAUTEUR = 1.9 -- studs

-- Charge : a de 0 (clic) à 1 (décollage)
local CHARGE: { Cle } = {
	{ a = 0, pose = REPOS },
	{ -- les bras montent, sur la pointe des pieds
		a = 0.25 / TOTAL,
		pose = {
			bassin = 0,
			buste = 6,
			tete = 6,
			hanche = -4,
			ecartJambe = 4,
			genou = -4,
			talon = -20,
			epaule = 120,
			ecartBras = 12,
			coude = 15,
			poignet = 0,
			ancre = 1,
		},
	},
	{ -- premier rebond : il plie, bras derrière
		a = 0.56 / TOTAL,
		pose = {
			bassin = -18,
			buste = -10,
			tete = 24,
			hanche = 68,
			ecartJambe = 9,
			genou = -92,
			talon = 0,
			epaule = -62,
			ecartBras = 14,
			coude = 18,
			poignet = 0,
			ancre = 1,
		},
	},
	{ -- il se détend et quitte le sol
		a = SautConfig.BOND / TOTAL,
		pose = {
			bassin = 2,
			buste = 8,
			tete = 10,
			hanche = 4,
			ecartJambe = 4,
			genou = -10,
			talon = -42,
			epaule = 150,
			ecartBras = 16,
			coude = 12,
			poignet = 0,
			ancre = 1,
		},
	},
	{ -- en l'air, bras levés, genoux ramenés
		a = 1.06 / TOTAL,
		pose = {
			bassin = -6,
			buste = -6,
			tete = 14,
			hanche = 72,
			ecartJambe = 12,
			genou = -92,
			talon = -14,
			epaule = 165,
			ecartBras = 26,
			coude = 20,
			poignet = 0,
			ancre = 1,
		},
	},
	{ -- il retombe : le sol casse
		a = SautConfig.ECRASEMENT / TOTAL,
		pose = {
			bassin = -14,
			buste = -10,
			tete = 24,
			hanche = 62,
			ecartJambe = 18,
			genou = -82,
			talon = 0,
			epaule = 40,
			ecartBras = 40,
			coude = 20,
			poignet = 0,
			ancre = 1,
		},
	},
	{ -- écrasé en flexion profonde
		a = (SautConfig.ECRASEMENT + 0.13) / TOTAL,
		pose = {
			bassin = -30,
			buste = -18,
			tete = 44,
			hanche = 108,
			ecartJambe = 22,
			genou = -142,
			talon = 0,
			epaule = -72,
			ecartBras = 46,
			coude = 14,
			poignet = 0,
			ancre = 1,
		},
	},
	{ -- tension, bras tendus derrière
		a = 1.6 / TOTAL,
		pose = {
			bassin = -28,
			buste = -16,
			tete = 42,
			hanche = 106,
			ecartJambe = 21,
			genou = -138,
			talon = 0,
			epaule = -92,
			ecartBras = 30,
			coude = 10,
			poignet = 0,
			ancre = 1,
		},
	},
	{ -- au bout du ressort, juste avant le décollage
		a = 1,
		pose = {
			bassin = -32,
			buste = -18,
			tete = 48,
			hanche = 112,
			ecartJambe = 22,
			genou = -146,
			talon = 0,
			epaule = -112,
			ecartBras = 24,
			coude = 4,
			poignet = 0,
			ancre = 1,
		},
	},
}

-- Décollage : a de 0 à 1, en part de FIN_LANCEMENT
local LANCEMENT: { Cle } = {
	{ a = 0, pose = CHARGE[#CHARGE].pose },
	{ -- détendu d'un coup, bras vers le ciel
		a = 0.07 / FIN_LANCEMENT,
		pose = {
			bassin = 4,
			buste = 10,
			tete = 16,
			hanche = -8,
			ecartJambe = 3,
			genou = -4,
			talon = -50,
			epaule = 172,
			ecartBras = 7,
			coude = 4,
			poignet = 0,
			ancre = 0,
		},
	},
	{ -- cambré, porté par l'élan
		a = 0.3 / FIN_LANCEMENT,
		pose = {
			bassin = -4,
			buste = 16,
			tete = 18,
			hanche = -2,
			ecartJambe = 6,
			genou = -34,
			talon = -52,
			epaule = 150,
			ecartBras = 24,
			coude = 10,
			poignet = 0,
			ancre = 0,
		},
	},
	{ -- les bras s'ouvrent, jambes derrière
		a = 1,
		pose = {
			bassin = -22,
			buste = 12,
			tete = 18,
			hanche = -18,
			ecartJambe = 9,
			genou = -34,
			talon = -50,
			epaule = 115,
			ecartBras = 50,
			coude = 20,
			poignet = 0,
			ancre = 0,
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

local lisse = Posture.lisse

-- Pose la charge, t secondes après le clic ; sol : hauteur du sol sous les pieds, qui s'enfonce (chez le joueur qui
-- saute). À appeler à chaque image.
function PoseCharge.poser(char: Model, t: number, sol: number?)
	local pose = Posture.interpoler(CHARGE, t / TOTAL)
	local b = math.clamp((t - SautConfig.BOND) / (SautConfig.ECRASEMENT - SautConfig.BOND), 0, 1)
	pose.haut = (sol or 0) + BOND_HAUTEUR * 4 * b * (1 - b)
	local tension = lisse((t - SautConfig.ECRASEMENT - 0.1) / (TOTAL - SautConfig.ECRASEMENT - 0.1))
	Posture.poser(char, pose, math.sin(t * 57) * 1.6 * tension)
end

-- Pose le décollage, q secondes (temps ralenti) après le départ ; sol : hauteur des pieds au départ ; poids de 1 à 0
-- pour laisser la place à l'animation de vol
function PoseCharge.lancement(char: Model, q: number, sol: number, poids: number)
	local pose = Posture.interpoler(LANCEMENT, q / FIN_LANCEMENT)
	pose.haut = sol * math.exp(-9 * q)
	Posture.poser(char, pose, 0, poids)
end

-- Pose la réception au point r (0 : impact, 1 : debout). À appeler à chaque image, puis remettre.
function PoseCharge.reception(char: Model, r: number)
	Posture.poser(char, Posture.interpoler(RECEPTION, r))
end

-- Remet les articulations à l'animation
function PoseCharge.remettre(char: Model)
	Posture.remettre(char)
end

-- La charge d'un autre joueur, vue chez soi : de son lancer (EnSaut) au décollage
local function suivre(autre: Player)
	autre:GetAttributeChangedSignal("EnSaut"):Connect(function()
		local char = autre.Character
		if autre:GetAttribute("EnSaut") ~= true or not char then
			return
		end
		local debut = os.clock()
		local connexion
		connexion = RunService.RenderStepped:Connect(function()
			local t = os.clock() - debut
			if t >= TOTAL or not char.Parent then
				connexion:Disconnect()
				PoseCharge.remettre(char)
				return
			end
			PoseCharge.poser(char, t)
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
