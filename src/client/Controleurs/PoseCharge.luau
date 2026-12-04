-- PoseCharge : la pose de puissance de la charge du saut, posée par le code sur les articulations R15, avec une
-- aura dorée (Highlight) qui pulse. Chaque joueur la pose chez lui : sur son propre personnage (contrôleur Saut,
-- dès le clic) et sur ceux des autres pendant leur charge (attribut EnSaut posé par le serveur), donc elle est vue
-- de tous. Remplace l'animation « jauge » générée, dont les jambes rentraient dans le buste.
--
-- Les articulations sont des AnimationConstraint (avatars actuels : on pose leur Transform) ou des Motor6D (anciens
-- rigs : on décale leur C0). L'Animator réécrit les Transform à chaque image, juste avant la physique : la pose est
-- donc réappliquée à PreSimulation, après lui.
--
-- Deux temps : la posture (jambes écartées, genoux pliés, buste penché, poings serrés aux hanches), puis le cri
-- (buste qui se redresse, tête levée, bras écartés, plus bas encore), avec un tremblement qui grandit.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local SautConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Saut"))

local player = Players.LocalPlayer

local OR = Color3.fromRGB(255, 205, 80)

-- Angles (degrés, X puis Z) ajoutés au C0 de chaque articulation : posture, puis cri. X positif amène un membre
-- qui pend vers l'avant (et penche en arrière un membre qui monte : buste, tête) ; Z écarte vers la droite.
-- Les pieds restent à plat : cheville = genou + hanche, au signe près.
local ARTICULATIONS = {
	{ "LowerTorso", "Root", { -6, 0 }, { 4, 0 } },
	{ "LeftUpperLeg", "LeftHip", { 62, -16 }, { 72, -20 } },
	{ "RightUpperLeg", "RightHip", { 62, 16 }, { 72, 20 } },
	{ "LeftLowerLeg", "LeftKnee", { -96, 0 }, { -112, 0 } },
	{ "RightLowerLeg", "RightKnee", { -96, 0 }, { -112, 0 } },
	{ "LeftFoot", "LeftAnkle", { 34, 10 }, { 40, 12 } },
	{ "RightFoot", "RightAnkle", { 34, -10 }, { 40, -12 } },
	{ "UpperTorso", "Waist", { -16, 0 }, { 12, 0 } },
	{ "Head", "Neck", { -12, 0 }, { 24, 0 } },
	{ "LeftUpperArm", "LeftShoulder", { -28, -14 }, { -12, -52 } },
	{ "RightUpperArm", "RightShoulder", { -28, 14 }, { -12, 52 } },
	{ "LeftLowerArm", "LeftElbow", { 100, 0 }, { 50, 0 } },
	{ "RightLowerArm", "RightElbow", { 100, 0 }, { 50, 0 } },
	{ "LeftHand", "LeftWrist", { 10, 0 }, { -20, 0 } },
	{ "RightHand", "RightWrist", { 10, 0 }, { -20, 0 } },
}
-- Descente du bassin (studs) pour que les pieds restent au sol, posture puis cri
local DESCENTE = { 0.85, 1.1 }
-- Parts de la charge : la posture se prend jusqu'à POSTURE, le cri entre CRI_DEBUT et CRI_FIN
local POSTURE = 0.38
local CRI_DEBUT = 0.58
local CRI_FIN = 0.88

local PoseCharge = {}

local origines = setmetatable({}, { __mode = "k" }) -- [Motor6D] = C0 d'origine
local posees = setmetatable({}, { __mode = "k" }) -- [AnimationConstraint] = true tant qu'on la pose
local actifs: { [Model]: { a: number, t: number } } = {} -- personnages en charge, et leur point de pose
local auras = setmetatable({}, { __mode = "k" }) -- [Model] = Highlight

local function lisse(a: number): number
	a = math.clamp(a, 0, 1)
	return a * a * (3 - 2 * a)
end

local function articulation(char: Model, partie: string, nom: string): Instance?
	local p = char:FindFirstChild(partie)
	local m = p and p:FindFirstChild(nom)
	return if m and (m:IsA("AnimationConstraint") or m:IsA("Motor6D")) then m else nil
end

local function placer(m: Instance, decalage: CFrame)
	if m:IsA("AnimationConstraint") then
		posees[m] = true
		m.Transform = decalage
	elseif m:IsA("Motor6D") then
		origines[m] = origines[m] or m.C0
		m.C0 = origines[m] * decalage
	end
end

local function appliquer(char: Model, a: number, t: number)
	local posture = lisse(a / POSTURE)
	local cri = lisse((a - CRI_DEBUT) / (CRI_FIN - CRI_DEBUT))
	for _, j in ARTICULATIONS do
		local m = articulation(char, j[1], j[2])
		if m then
			local p, c = j[3], j[4]
			local x = p[1] * posture + (c[1] - p[1]) * cri
			local z = p[2] * posture + (c[2] - p[2]) * cri
			if j[2] == "Waist" or j[2] == "Root" then
				x += t
				z += t * 0.4
			end
			local decalage = CFrame.identity
			if j[2] == "Root" then
				decalage = CFrame.new(0, -(DESCENTE[1] * posture + (DESCENTE[2] - DESCENTE[1]) * cri), 0)
			end
			placer(m, decalage * CFrame.Angles(math.rad(x), 0, math.rad(z)))
		end
	end
end

-- Pose la charge au point a (0 à 1) ; tremblement en degrés, ajouté au buste et au bassin. À appeler à chaque image.
-- horloge : temps qui fait pulser l'aura (ralenti pendant le ralenti) ; os.clock() sinon.
function PoseCharge.poser(char: Model, a: number, tremblement: number?, horloge: number?)
	actifs[char] = { a = a, t = tremblement or 0 }
	appliquer(char, a, tremblement or 0)

	-- Aura dorée qui pulse de plus en plus vite et fort
	local aura = auras[char]
	if not (aura and aura.Parent) then
		local h = Instance.new("Highlight")
		h.Name = "AuraCharge"
		h.FillColor = OR
		h.OutlineColor = Color3.new(1, 1, 1)
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.FillTransparency = 1
		h.OutlineTransparency = 1
		h.Parent = char
		auras[char] = h
		aura = h
	end
	local pulse = 0.5 + 0.5 * math.sin((horloge or os.clock()) * (6 + 18 * a))
	local force = lisse(a / 0.7)
	-- remplissage léger (sinon, avec le flou lumineux, le personnage devient blanc), contour franc
	aura.FillTransparency = 1 - force * (0.06 + 0.12 * pulse)
	aura.OutlineTransparency = 1 - force * (0.55 + 0.45 * pulse)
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
				appliquer(char, e.a, e.t)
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
