-- PoseCharge : le mouvement du joueur pendant la charge du saut et à la réception, posé par le code sur les
-- articulations R15, avec une aura dorée (Highlight) qui pulse pendant la charge. Chaque joueur le pose chez lui : sur
-- son propre personnage (contrôleur Saut) et sur ceux des autres pendant leur charge (attribut EnSaut posé par le
-- serveur), donc la charge est vue de tous. Remplace l'animation « jauge » générée, dont les jambes rentraient dans
-- le buste.
--
-- Les articulations sont des AnimationConstraint (avatars actuels : on pose leur Transform) ou des Motor6D (anciens
-- rigs : on décale leur C0). L'Animator réécrit les Transform à chaque image, juste avant la physique : la pose est
-- donc réappliquée à PreSimulation, après lui.
--
-- Le mouvement est une suite de poses clés, comme un saut en longueur sans élan : les bras partent en avant sur la
-- pointe des pieds, le joueur plonge en flexion en jetant les bras loin derrière lui, relance les bras une fois, puis
-- s'enfonce au maximum (pendant le ralenti), tête levée vers le couloir. Le bassin descend de ce qu'il faut pour que
-- les pieds restent au sol (calculé d'après la longueur des jambes), et les pieds restent à plat.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local SautConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Saut"))

local player = Players.LocalPlayer

local OR = Color3.fromRGB(255, 205, 80)

-- Une pose : angles en degrés. X positif amène vers l'avant un membre qui pend (jambe, bras) et penche en arrière un
-- membre qui monte (bassin, buste, tête) ; Z écarte un membre vers l'extérieur (même valeur des deux côtés).
-- bassin : bascule de tout le corps ; buste : taille ; tete : cou ; talon : négatif = sur la pointe des pieds.
type Pose = {
	bassin: number,
	buste: number,
	tete: number,
	hanche: number,
	ecartJambe: number,
	genou: number,
	talon: number,
	epaule: number,
	ecartBras: number,
	coude: number,
	poignet: number,
}
type Cle = { a: number, pose: Pose }

local REPOS: Pose = {
	bassin = 0,
	buste = 0,
	tete = 0,
	hanche = 0,
	ecartJambe = 0,
	genou = 0,
	talon = 0,
	epaule = 0,
	ecartBras = 0,
	coude = 0,
	poignet = 0,
}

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

local origines = setmetatable({}, { __mode = "k" }) -- [Motor6D] = C0 d'origine
local posees = setmetatable({}, { __mode = "k" }) -- [AnimationConstraint] = true tant qu'on la pose
local actifs: { [Model]: { pose: Pose, t: number } } = {} -- personnages posés, et leur pose de cette image
local auras = setmetatable({}, { __mode = "k" }) -- [Model] = Highlight
local jambes = setmetatable({}, { __mode = "k" }) -- [Model] = { cuisse, tibia, pied } en studs

local function lisse(a: number): number
	a = math.clamp(a, 0, 1)
	return a * a * (3 - 2 * a)
end

-- Pose entre les deux clés qui entourent a, en passant de l'une à l'autre en douceur
local function interpoler(cles: { Cle }, a: number): Pose
	a = math.clamp(a, 0, 1)
	for i = 1, #cles - 1 do
		local c0, c1 = cles[i], cles[i + 1]
		if a <= c1.a then
			local w = lisse((a - c0.a) / math.max(c1.a - c0.a, 1e-3))
			local p = {}
			for cle, v in c0.pose do
				p[cle] = v + ((c1.pose :: any)[cle] - v) * w
			end
			return p :: any
		end
	end
	return cles[#cles].pose
end

local function longueur(partie: Instance?, a: string, b: string, defaut: number): number
	local pa = partie and partie:FindFirstChild(a)
	local pb = partie and partie:FindFirstChild(b)
	if pa and pb and pa:IsA("Attachment") and pb:IsA("Attachment") then
		return (pa.Position - pb.Position).Magnitude
	end
	return defaut
end

-- Longueurs de la cuisse, du tibia et de la cheville au bout du pied, d'après les attaches du rig
local function mesurerJambes(char: Model)
	if jambes[char] then
		return jambes[char]
	end
	local m = {
		cuisse = longueur(char:FindFirstChild("LeftUpperLeg"), "LeftHipRigAttachment", "LeftKneeRigAttachment", 1.2),
		tibia = longueur(char:FindFirstChild("LeftLowerLeg"), "LeftKneeRigAttachment", "LeftAnkleRigAttachment", 1.2),
		pied = 0.5,
	}
	jambes[char] = m
	return m
end

local function placer(char: Model, partie: string, nom: string, decalage: CFrame)
	local p = char:FindFirstChild(partie)
	local m = p and p:FindFirstChild(nom)
	if not m then
		return
	end
	if m:IsA("AnimationConstraint") then
		posees[m] = true
		m.Transform = decalage
	elseif m:IsA("Motor6D") then
		origines[m] = origines[m] or m.C0
		m.C0 = origines[m] * decalage
	end
end

local function angles(x: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), 0, math.rad(z))
end

local function appliquer(char: Model, pose: Pose, tremblement: number)
	local j = mesurerJambes(char)
	local t = tremblement
	-- Angle de la cuisse et du tibia par rapport à la verticale ; le bassin descend de ce que les jambes raccourcissent,
	-- et remonte quand le joueur se met sur la pointe des pieds
	local cuisse = math.rad(pose.bassin + pose.hanche)
	local tibia = math.rad(pose.bassin + pose.hanche + pose.genou)
	local ecart = math.cos(math.rad(pose.ecartJambe))
	local hauteur = (j.cuisse * math.cos(cuisse) + j.tibia * math.cos(tibia)) * ecart
	local descente = (j.cuisse + j.tibia) - hauteur - j.pied * math.sin(math.rad(-pose.talon))
	-- La cheville garde le pied à plat (moins le talon levé)
	local cheville = -(pose.bassin + pose.hanche + pose.genou) + pose.talon

	placer(char, "LowerTorso", "Root", CFrame.new(0, -descente, 0) * angles(pose.bassin + t, t * 0.4))
	placer(char, "UpperTorso", "Waist", angles(pose.buste + t, t * 0.4))
	placer(char, "Head", "Neck", angles(pose.tete, 0))
	for _, cote in { "Left", "Right" } do
		local s = if cote == "Left" then -1 else 1 -- Z positif vers la droite : l'écart change de signe à gauche
		placer(char, cote .. "UpperLeg", cote .. "Hip", angles(pose.hanche, s * pose.ecartJambe))
		placer(char, cote .. "LowerLeg", cote .. "Knee", angles(pose.genou, 0))
		placer(char, cote .. "Foot", cote .. "Ankle", angles(cheville, -s * pose.ecartJambe))
		placer(char, cote .. "UpperArm", cote .. "Shoulder", angles(pose.epaule, s * pose.ecartBras))
		placer(char, cote .. "LowerArm", cote .. "Elbow", angles(pose.coude, 0))
		placer(char, cote .. "Hand", cote .. "Wrist", angles(pose.poignet, 0))
	end
end

-- Pose la charge au point a (0 à 1) ; tremblement en degrés, ajouté au bassin et au buste. À appeler à chaque image.
-- horloge : temps qui fait respirer le joueur et pulser l'aura (ralenti pendant le ralenti) ; os.clock() sinon.
function PoseCharge.poser(char: Model, a: number, tremblement: number?, horloge: number?)
	local h = horloge or os.clock()
	local pose = interpoler(CHARGE, a)
	pose.buste += math.sin(h * 3) * 1.5 * lisse(a / 0.42) -- respiration, une fois en flexion
	actifs[char] = { pose = pose, t = tremblement or 0 }
	appliquer(char, pose, tremblement or 0)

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
	local pose = interpoler(RECEPTION, r)
	actifs[char] = { pose = pose, t = 0 }
	appliquer(char, pose, 0)
end

-- Remet les articulations ; avec eclat, l'aura jette un dernier éclair avant de s'éteindre (décollage)
function PoseCharge.remettre(char: Model, eclat: boolean?)
	actifs[char] = nil
	for _, d in char:GetDescendants() do
		if d:IsA("Motor6D") and origines[d] then
			d.C0 = origines[d]
			origines[d] = nil
		elseif d:IsA("AnimationConstraint") and posees[d] then
			d.Transform = CFrame.identity
			posees[d] = nil
		end
	end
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
	RunService.PreSimulation:Connect(function()
		for char, e in actifs do
			if char.Parent then
				appliquer(char, e.pose, e.t)
			else
				actifs[char] = nil
			end
		end
	end)
	Players.PlayerAdded:Connect(suivre)
	for _, autre in Players:GetPlayers() do
		if autre ~= player then
			suivre(autre)
		end
	end
end

return PoseCharge
