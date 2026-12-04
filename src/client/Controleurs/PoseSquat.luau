-- PoseSquat : le mouvement du joueur à la machine à squat, posé par le code (moteur Posture), avec la barre de la
-- machine sur les épaules. Un joueur qui monte sur le socle d'une machine s'y place, sort la barre du rack et fait
-- des squats en boucle, une répétition par Squat.INTERVALLE (divisé par l'attribut VitesseSquat du joueur, s'il
-- existe : 2 pendant une pastille). Sauter le fait descendre, devant la machine, et la barre retourne au rack.
--
-- Tout se passe chez chaque client : on pose son propre personnage et ceux des autres joueurs arrêtés sur un socle, et
-- on déplace la barre chez soi. Le modèle de la machine n'est jamais modifié pour les autres ; il est lu d'après
-- Contrats (Machines à squat) : un Model dont la PrimaryPart est le socle, pivot au sol, au centre, tourné vers −Z,
-- avec un Model « Barre » (PrimaryPart « Axe »). En attendant T-302 (gains, HUD, bouton Arrêter), c'est aussi ce
-- contrôleur qui fait monter le joueur à la machine.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Posture = require(script.Parent.Parent:WaitForChild("Posture"))
local SquatConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Squat"))

local player = Players.LocalPlayer
local lisse = Posture.lisse

-- Bras qui tiennent la barre : écartés, coudes pliés vers le haut, mains sur la barre derrière la nuque
-- (torsion de 90° : le coude plie le bras dans le plan du dos ; le coude négatif replie l'avant-bras vers le haut,
-- l'avant-bras fait alors un écart de ecartBras − coude, soit presque la verticale)
local BRAS = { epaule = 6, ecartBras = 68, torsionBras = 90, coude = -120, poignet = 0 }

-- Debout sous la barre, pieds un peu plus écartés que les épaules
local HAUT: Posture.Pose = {
	bassin = -3,
	buste = 0,
	tete = 4,
	hanche = 8,
	ecartJambe = 13,
	genou = -10,
	talon = 0,
	epaule = BRAS.epaule,
	ecartBras = BRAS.ecartBras,
	torsionBras = BRAS.torsionBras,
	coude = BRAS.coude,
	poignet = BRAS.poignet,
}
-- En bas : cuisses à l'horizontale, buste penché, regard devant
local BAS: Posture.Pose = {
	bassin = -32,
	buste = -4,
	tete = 30,
	hanche = 102,
	ecartJambe = 16,
	genou = -120,
	talon = 0,
	epaule = BRAS.epaule + 4,
	ecartBras = BRAS.ecartBras,
	torsionBras = BRAS.torsionBras,
	coude = BRAS.coude - 4,
	poignet = BRAS.poignet,
}

-- Une répétition : descente, un temps en bas, poussée (parts de la répétition)
local DESCENTE = 0.46
local TENUE = 0.08
-- Prise et retour de la barre (s)
local PRISE = 0.35
local RETOUR = 0.25
-- Barre posée sur le haut du dos, juste sous la nuque : décalage depuis le centre du haut du torse, en parts de sa
-- taille (Y vers le haut, Z vers l'arrière)
local BARRE_HAUT = 0.44
local BARRE_ARRIERE = 0.62
local RAYON_BARRE = 0.16

type Machine = { modele: Model, socle: BasePart, barre: Model, axe: BasePart, origine: CFrame, axeDansBarre: CFrame }
type Squat = {
	machine: Machine,
	debut: number,
	phase: number,
	fin: number?, -- os.clock() du retour de la barre
}

local machines: { [Model]: Machine } = {}
local enSquat: { [Model]: Squat } = {} -- [personnage]
local quitte: Machine? = nil -- machine que le joueur vient de quitter : pas de retour avant d'en être sorti
local arrets = setmetatable({}, { __mode = "k" }) -- [personnage d'un autre] = os.clock() depuis lequel il est immobile sur un socle

local barres: { [Model]: boolean } = {} -- Models « Barre » vus, résolus en machines quand leurs parts sont là

local function ajouterBarre(barre: Instance)
	if barre:IsA("Model") and barre.Name == "Barre" then
		barres[barre] = true
	end
end

-- La machine d'une barre, quand le socle et l'axe sont arrivés (streaming)
local function resoudre(barre: Model): Machine?
	local modele = barre.Parent
	if not (modele and modele:IsA("Model")) then
		return nil
	end
	if machines[modele] then
		return machines[modele]
	end
	local axe = barre.PrimaryPart
	local socle = modele.PrimaryPart
	if not (axe and socle) then
		return nil
	end
	local origine = barre:GetPivot()
	local m = {
		modele = modele,
		socle = socle,
		barre = barre,
		axe = axe,
		origine = origine,
		axeDansBarre = origine:ToObjectSpace(axe.CFrame),
	}
	machines[modele] = m
	return m
end

-- Machine dont le socle porte ce point (au-dessus du socle, dans son emprise)
local function machineSous(position: Vector3): Machine?
	for barre in barres do
		if not barre.Parent then
			barres[barre] = nil
			continue
		end
		local m = resoudre(barre)
		if m and m.socle.Parent then
			local l = m.socle.CFrame:PointToObjectSpace(position)
			local s = m.socle.Size
			if math.abs(l.X) <= s.X / 2 and math.abs(l.Z) <= s.Z / 2 and l.Y > 0 and l.Y < 8 then
				return m
			end
		end
	end
	return nil
end

-- Place la barre : son axe au point voulu, dans son orientation d'origine
local function placerBarre(m: Machine, point: Vector3)
	local axe = CFrame.new(point) * (m.origine * m.axeDansBarre).Rotation
	m.barre:PivotTo(axe * m.axeDansBarre:Inverse())
end

local function pointEpaules(char: Model): Vector3?
	local torse = char:FindFirstChild("UpperTorso") :: BasePart?
	if not torse then
		return nil
	end
	local s = torse.Size
	return torse.CFrame * Vector3.new(0, s.Y * BARRE_HAUT + RAYON_BARRE * 0.5, s.Z * BARRE_ARRIERE)
end

-- Pose de la répétition au point p (0 à 1)
local function poseRepetition(p: number): Posture.Pose
	local d
	if p < DESCENTE then
		d = lisse(p / DESCENTE)
	elseif p < DESCENTE + TENUE then
		d = 1
	else
		d = 1 - lisse((p - DESCENTE - TENUE) / (1 - DESCENTE - TENUE))
	end
	return Posture.melanger(HAUT, BAS, d)
end

local function commencer(char: Model, m: Machine)
	enSquat[char] = { machine = m, debut = os.clock(), phase = 0 }
	if char == player.Character then
		local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hrp and hum then
			-- Au centre du socle, face à l'avant de la machine (−Z de son pivot)
			local pivot = m.modele:GetPivot()
			local sol = m.socle.Position.Y + m.socle.Size.Y / 2
			local hauteur = hum.HipHeight + hrp.Size.Y / 2
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.Anchored = true
			hrp.CFrame = CFrame.lookAt(
				Vector3.new(pivot.Position.X, sol + hauteur, pivot.Position.Z),
				Vector3.new(pivot.Position.X, sol + hauteur, pivot.Position.Z) + pivot.LookVector
			)
		end
	end
end

local function arreter(char: Model)
	local e = enSquat[char]
	if e and not e.fin then
		e.fin = os.clock()
	end
end

-- Fin du retour de la barre : barre au rack, articulations rendues, joueur descendu devant la machine
local function liberer(char: Model, e: Squat)
	enSquat[char] = nil
	local m = e.machine
	if m.barre.Parent then
		m.barre:PivotTo(m.origine)
	end
	Posture.remettre(char)
	if char == player.Character then
		local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
		if hrp then
			local pivot = m.modele:GetPivot()
			hrp.CFrame = hrp.CFrame + pivot.LookVector * (m.socle.Size.Z / 2 + 2.5)
			hrp.Anchored = false
		end
		quitte = m
	end
end

local function animer(char: Model, e: Squat, dt: number)
	local maintenant = os.clock()
	local joueur = Players:GetPlayerFromCharacter(char)
	local vitesse = if joueur then joueur:GetAttribute("VitesseSquat") or 1 else 1
	local prise = math.clamp((maintenant - e.debut) / PRISE, 0, 1)
	local pose
	if prise < 1 then
		pose = Posture.melanger(Posture.REPOS, HAUT, lisse(prise))
	else
		e.phase = (e.phase + dt * vitesse / SquatConfig.INTERVALLE) % 1
		pose = poseRepetition(e.phase)
	end
	local retour = if e.fin then math.clamp((maintenant - e.fin) / RETOUR, 0, 1) else 0
	if retour > 0 then
		pose = Posture.melanger(pose, Posture.REPOS, lisse(retour))
	end
	Posture.poser(char, pose)

	-- La barre quitte le rack pour les épaules, les suit, puis y retourne
	local epaules = pointEpaules(char)
	if epaules and e.machine.barre.Parent then
		local rack = (e.machine.origine * e.machine.axeDansBarre).Position
		local w = lisse(prise) * (1 - lisse(retour))
		placerBarre(e.machine, rack:Lerp(epaules, w))
	end
	if retour >= 1 then
		liberer(char, e)
	end
end

local function surImage(dt: number)
	-- Son propre personnage : monte à la machine dont il touche le socle
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if char and hrp and not enSquat[char] and not hrp.Anchored then
		local m = machineSous(hrp.Position)
		if m and m ~= quitte then
			commencer(char, m)
		elseif not m then
			quitte = nil
		end
	end

	-- Les autres : posés tant qu'ils se tiennent immobiles sur un socle
	for _, autre in Players:GetPlayers() do
		local c = autre.Character
		local r = c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
		if autre == player or not (c and r) then
			continue
		end
		local m = machineSous(r.Position)
		local immobile = r.AssemblyLinearVelocity.Magnitude < 1
		if m and immobile and not enSquat[c] then
			arrets[c] = arrets[c] or os.clock()
			if os.clock() - arrets[c] > 0.3 then
				arrets[c] = nil
				commencer(c, m)
			end
		else
			arrets[c] = nil
		end
		if enSquat[c] and (not m or not immobile) then
			arreter(c)
		end
	end

	for c, e in enSquat do
		if c.Parent then
			animer(c, e, dt)
		else
			enSquat[c] = nil
			if e.machine.barre.Parent then
				e.machine.barre:PivotTo(e.machine.origine)
			end
		end
	end
end

local PoseSquat = {}

-- Le joueur est-il à une machine à squat ?
function PoseSquat.enSquat(): boolean
	local char = player.Character
	return char ~= nil and enSquat[char] ~= nil
end

-- Fait descendre le joueur de sa machine (bouton Arrêter de T-302)
function PoseSquat.quitter()
	local char = player.Character
	if char then
		arreter(char)
	end
end

function PoseSquat.demarrer()
	task.defer(function()
		for _, d in workspace:GetDescendants() do
			if d.Name == "Barre" then
				ajouterBarre(d)
			end
		end
	end)
	workspace.DescendantAdded:Connect(function(d)
		if d.Name == "Barre" then
			ajouterBarre(d)
		end
	end)
	UserInputService.JumpRequest:Connect(PoseSquat.quitter)
	RunService.RenderStepped:Connect(surImage)
end

return PoseSquat
