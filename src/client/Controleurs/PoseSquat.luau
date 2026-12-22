-- PoseSquat : le mouvement du joueur à la machine à squat, posé par le code (moteur Posture), avec la barre de la
-- machine sur les épaules. Un joueur qui monte sur le socle d'une machine s'y place, sort la barre du rack et fait
-- des squats en boucle, une répétition par Squat.INTERVALLE (divisé par l'attribut VitesseSquat du joueur, s'il
-- existe : 2 pendant une pastille). Sauter le fait descendre, devant la machine, et la barre retourne au rack.
--
-- Tout se passe chez chaque client : on pose son propre personnage et ceux des autres joueurs arrêtés sur un socle, et
-- on déplace la barre chez soi. Le modèle de la machine n'est jamais modifié pour les autres ; il est lu d'après
-- Contrats (Machines à squat) : un Model dont la PrimaryPart est le socle, pivot au sol, au centre, tourné vers −Z,
-- avec un Model « Barre » (PrimaryPart « Axe »). C'est aussi ce contrôleur qui fait monter le joueur à la machine.
--
-- Chacun n'utilise que la machine de son enclos (poste « PosteSquat » dont l'attribut Enclos est celui du joueur) : le
-- service Squats ne donne la sueur que là. Pendant les squats, la caméra est fixe devant la machine
-- (Camera.SQUAT_POSITION). Le cercle de tirets au sol ne se voit qu'autour de sa propre machine.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Posture = require(script.Parent.Parent:WaitForChild("Posture"))
local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local SquatConfig = require(Config:WaitForChild("Squat"))
local CameraConfig = require(Config:WaitForChild("Camera"))

local player = Players.LocalPlayer
local lisse = Posture.lisse

-- Bras qui tiennent la barre : coudes vers le bas le long du corps, avant-bras repliés vers le haut et l'arrière
-- jusqu'à la barre, en prise large. Les angles exacts sont calculés pour chaque avatar (brasPour), d'après la
-- longueur de ses bras, pour que ses mains tombent sur la barre ; BRAS sert si le rig n'a pas ses attaches.
type Bras = { epaule: number, ecartBras: number, torsionBras: number, coude: number, poignet: number }
local BRAS: Bras = { epaule = 0, ecartBras = 15, torsionBras = 15, coude = -145, poignet = 0 }

-- Jambes et buste : debout sous la barre, pieds un peu plus écartés que les épaules...
local HAUT: Posture.Pose = {
	bassin = -3,
	buste = 0,
	tete = 4,
	hanche = 8,
	ecartJambe = 13,
	genou = -10,
	talon = 0,
	epaule = 0,
	ecartBras = 0,
	coude = 0,
	poignet = 0,
}
-- ... et en bas : cuisses à l'horizontale, buste penché, regard devant
local BAS: Posture.Pose = {
	bassin = -32,
	buste = -4,
	tete = 30,
	hanche = 102,
	ecartJambe = 16,
	genou = -120,
	talon = 0,
	epaule = 0,
	ecartBras = 0,
	coude = 0,
	poignet = 0,
}

-- Une répétition : descente, un temps en bas, poussée (parts de la répétition)
local DESCENTE = 0.46
local TENUE = 0.08
-- Prise et retour de la barre (s)
local PRISE = 0.35
local RETOUR = 0.25
local PLACE_MIN = 0.3 -- s au centre du socle sans être ancré, le temps que la position parte au serveur
local PLACE_MAX = 2 -- s ; ancré quand même si le serveur ne répond pas
-- Barre posée sur le haut du dos, juste sous la nuque : décalage depuis le centre du haut du torse, en parts de sa
-- taille (Y vers le haut, Z vers l'arrière)
local BARRE_HAUT = 0.44
local BARRE_ARRIERE = 0.62
local RAYON_BARRE = 0.16
-- Prise des mains sur la barre : à cette part de la largeur du torse à l'extérieur de chaque épaule
local PRISE_LARGE = 0.73

local brasCalcules = setmetatable({}, { __mode = "k" }) -- [personnage] = Bras

type Machine = { modele: Model, socle: BasePart, barre: Model, axe: BasePart, origine: CFrame, axeDansBarre: CFrame }
type Squat = {
	machine: Machine,
	debut: number,
	phase: number,
	fin: number?, -- os.clock() du retour de la barre
	barre: number, -- 0 : barre au rack, 1 : barre sur les épaules
	place: CFrame?, -- place du joueur local au centre du socle, tenue sans l'ancrer tant que le serveur ne l'y a pas vu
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

-- Numéro d'enclos du poste qui porte cette machine (nil pour une machine hors d'un poste, comme la vitrine)
local function enclosDe(m: Machine): number?
	local poste = m.modele.Parent
	return poste and poste:GetAttribute("Enclos")
end

-- Machine de l'enclos `enclos` dont le socle porte ce point (au-dessus du socle, dans son emprise)
local function machineSous(position: Vector3, enclos: number?): Machine?
	if enclos == nil then
		return nil
	end
	for barre in barres do
		if not barre.Parent then
			barres[barre] = nil
			continue
		end
		local m = resoudre(barre)
		if m and m.socle.Parent and enclosDe(m) == enclos then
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

-- Axe de la barre posée sur le dos, dans le repère du haut du torse
local function barreDansTorse(torse: BasePart): Vector3
	local s = torse.Size
	return Vector3.new(0, s.Y * BARRE_HAUT + RAYON_BARRE * 0.5, s.Z * BARRE_ARRIERE)
end

local function attache(partie: Instance?, nom: string): CFrame?
	local a = partie and partie:FindFirstChild(nom)
	return if a and a:IsA("Attachment") then a.CFrame else nil
end

-- Angles des bras de cet avatar pour que ses mains tiennent la barre : on cherche, parmi les angles possibles, ceux
-- qui posent le point de prise de la main droite sur l'axe de la barre, en prise large (PRISE_LARGE de la largeur du
-- torse à l'extérieur de l'épaule), coude vers le bas (calcul fait comme Posture pose les articulations ; la main
-- gauche suit par symétrie). Une fois par personnage, à sa première répétition.
local function brasPour(char: Model): Bras
	if brasCalcules[char] then
		return brasCalcules[char]
	end
	local torse = char:FindFirstChild("UpperTorso") :: BasePart?
	local bras, avantBras, main =
		char:FindFirstChild("RightUpperArm"), char:FindFirstChild("RightLowerArm"), char:FindFirstChild("RightHand")
	local a1 = attache(torse, "RightShoulderRigAttachment")
	local b1, b2 = attache(bras, "RightShoulderRigAttachment"), attache(bras, "RightElbowRigAttachment")
	local c1, c2 = attache(avantBras, "RightElbowRigAttachment"), attache(avantBras, "RightWristRigAttachment")
	local d1, d2 = attache(main, "RightWristRigAttachment"), attache(main, "RightGripAttachment")
	if not (torse and a1 and b1 and b2 and c1 and c2 and d1 and d2) then
		return BRAS
	end
	local cible = barreDansTorse(torse) + Vector3.new(a1.Position.X + torse.Size.X * PRISE_LARGE, 0, 0)
	local avant = b1:Inverse() * b2
	local apres = c1:Inverse() * c2 * d1:Inverse() * d2
	local function ecart(t: number, e: number, f: number, c: number): number
		local epaule = CFrame.Angles(math.rad(e), 0, math.rad(f)) * CFrame.Angles(0, math.rad(t), 0)
		return ((a1 * epaule * avant * CFrame.Angles(math.rad(c), 0, 0) * apres).Position - cible).Magnitude
	end
	-- (torsion, épaule, écart, coude) : grille grossière, puis affinage autour du meilleur
	local mieux, m = math.huge, { BRAS.torsionBras, BRAS.epaule, BRAS.ecartBras, BRAS.coude }
	for t = 0, 180, 15 do
		for e = -40, 40, 10 do
			for f = 0, 130, 10 do
				for c = -170, -20, 10 do
					local d = ecart(t, e, f, c)
					if d < mieux then
						mieux, m = d, { t, e, f, c }
					end
				end
			end
		end
	end
	for _, pas in { 3, 1 } do
		local m0 = m
		for t = m0[1] - 2 * pas, m0[1] + 2 * pas, pas do
			for e = m0[2] - 2 * pas, m0[2] + 2 * pas, pas do
				for f = m0[3] - 2 * pas, m0[3] + 2 * pas, pas do
					for c = m0[4] - 2 * pas, m0[4] + 2 * pas, pas do
						local d = ecart(t, e, f, c)
						if d < mieux then
							mieux, m = d, { t, e, f, c }
						end
					end
				end
			end
		end
	end
	local r = { torsionBras = m[1], epaule = m[2], ecartBras = m[3], coude = m[4], poignet = 0 }
	brasCalcules[char] = r
	return r
end

local function avecBras(pose: Posture.Pose, bras: Bras): Posture.Pose
	pose.epaule, pose.ecartBras, pose.torsionBras = bras.epaule, bras.ecartBras, bras.torsionBras
	pose.coude, pose.poignet = bras.coude, bras.poignet
	return pose
end

-- Pose de la répétition au point p (0 à 1)
local function poseRepetition(p: number, bras: Bras): Posture.Pose
	local d
	if p < DESCENTE then
		d = lisse(p / DESCENTE)
	elseif p < DESCENTE + TENUE then
		d = 1
	else
		d = 1 - lisse((p - DESCENTE - TENUE) / (1 - DESCENTE - TENUE))
	end
	return avecBras(Posture.melanger(HAUT, BAS, d), bras)
end

-- Caméra fixe devant la machine, tournée vers le joueur ; rendue au joueur quand il descend
local cameraFixe: Model? = nil -- son personnage, tant que la caméra est fixée sur lui

local function bloquerCamera(char: Model, m: Machine)
	cameraFixe = char
	local camera = workspace.CurrentCamera
	local pivot = m.modele:GetPivot()
	camera.CameraType = Enum.CameraType.Scriptable
	TweenService:Create(camera, TweenInfo.new(CameraConfig.SQUAT_TRANSITION, Enum.EasingStyle.Sine), {
		CFrame = CFrame.lookAt(pivot * CameraConfig.SQUAT_POSITION, pivot * CameraConfig.SQUAT_CIBLE),
	}):Play()
end

local function libererCamera()
	cameraFixe = nil
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Custom
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		camera.CameraSubject = hum
	end
end

local function commencer(char: Model, m: Machine)
	enSquat[char] = { machine = m, debut = os.clock(), phase = 0, barre = 0 }
	if char == player.Character then
		bloquerCamera(char, m)
		local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hrp and hum then
			-- Au centre du socle, face à l'avant de la machine (−Z de son pivot)
			local pivot = m.modele:GetPivot()
			local sol = m.socle.Position.Y + m.socle.Size.Y / 2
			local hauteur = hum.HipHeight + hrp.Size.Y / 2
			local centre = Vector3.new(pivot.Position.X, sol + hauteur, pivot.Position.Z)
			local place = CFrame.lookAt(centre, centre + pivot.LookVector)
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.CFrame = place
			enSquat[char].place = place
		end
	end
end

-- Tient le joueur au centre du socle, puis l'ancre une fois que le serveur l'y a vu (attribut SurMachine). Ancré plus
-- tôt, sa position n'est plus envoyée : le serveur le croit resté au bord, ne compte pas ses squats et le laisse
-- améliorer la cage sous ses pieds (H-028).
local function tenirEnPlace(char: Model, e: Squat)
	local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not (e.place and hrp) then
		return
	end
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.CFrame = e.place
	local duree = os.clock() - e.debut
	if (duree > PLACE_MIN and player:GetAttribute("SurMachine") == true) or duree > PLACE_MAX then
		hrp.Anchored = true
		e.place = nil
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
		libererCamera()
		quitte = m
	end
end

local function animer(char: Model, e: Squat, dt: number)
	local maintenant = os.clock()
	local joueur = Players:GetPlayerFromCharacter(char)
	local vitesse = if joueur then joueur:GetAttribute("VitesseSquat") or 1 else 1
	local prise = math.clamp((maintenant - e.debut) / PRISE, 0, 1)
	local bras = brasPour(char)
	local pose
	if prise < 1 then
		pose = Posture.melanger(Posture.REPOS, avecBras(table.clone(HAUT), bras), lisse(prise))
	else
		e.phase = (e.phase + dt * vitesse / SquatConfig.INTERVALLE) % 1
		pose = poseRepetition(e.phase, bras)
	end
	local retour = if e.fin then math.clamp((maintenant - e.fin) / RETOUR, 0, 1) else 0
	if retour > 0 then
		pose = Posture.melanger(pose, Posture.REPOS, lisse(retour))
	end
	Posture.poser(char, pose)
	e.barre = lisse(prise) * (1 - lisse(retour)) -- la barre quitte le rack pour les épaules, puis y retourne
	if retour >= 1 then
		liberer(char, e)
	end
end

local function surImage(dt: number)
	-- Son propre personnage : monte à la machine dont il touche le socle
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if char and hrp and not enSquat[char] and not hrp.Anchored then
		local m = machineSous(hrp.Position, player:GetAttribute("Enclos"))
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
		local m = machineSous(r.Position, autre:GetAttribute("Enclos"))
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
			tenirEnPlace(c, e)
			animer(c, e, dt)
		else
			enSquat[c] = nil
			if c == cameraFixe then
				libererCamera() -- son personnage retiré (mort) : rendre la caméra, sinon elle resterait fixe
			end
			if e.machine.barre.Parent then
				e.machine.barre:PivotTo(e.machine.origine)
			end
		end
	end
end

-- Après la physique, quand le corps a pris la pose de cette image : la barre se pose sur ses épaules (la placer
-- avant la ferait flotter d'une image en retard sur le dos)
local function placerBarres()
	for char, e in enSquat do
		local torse = char:FindFirstChild("UpperTorso") :: BasePart?
		local m = e.machine
		if torse and m.barre.Parent then
			local rack = (m.origine * m.axeDansBarre).Position
			placerBarre(m, rack:Lerp(torse.CFrame * barreDansTorse(torse), e.barre))
		end
	end
end

-- Tirets du cercle d'un poste : visibles chez le seul propriétaire de l'enclos
local function montrerTiret(tiret: Instance)
	local anneau = tiret.Parent
	local poste = anneau and anneau.Parent
	if tiret:IsA("BasePart") and anneau and anneau.Name == "Anneau" and poste then
		local mien = player:GetAttribute("Enclos")
		tiret.Transparency = if mien ~= nil and poste:GetAttribute("Enclos") == mien then 0 else 1
	end
end

local function majAnneaux()
	for _, d in workspace:GetDescendants() do
		if d.Name == "Tiret" then
			montrerTiret(d)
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
		majAnneaux()
	end)
	workspace.DescendantAdded:Connect(function(d)
		if d.Name == "Barre" then
			ajouterBarre(d)
		elseif d.Name == "Tiret" then
			montrerTiret(d)
		end
	end)
	player:GetAttributeChangedSignal("Enclos"):Connect(majAnneaux)
	UserInputService.JumpRequest:Connect(PoseSquat.quitter)
	RunService.RenderStepped:Connect(surImage)
	RunService.PostSimulation:Connect(placerBarres)
end

return PoseSquat
