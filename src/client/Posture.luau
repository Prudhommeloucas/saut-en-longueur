-- Posture : pose un personnage R15 par le code, d'après des poses clés (angles en degrés), pour les mouvements qui ne
-- sont pas des animations : charge du saut (PoseCharge), vol et réception (PoseVol), squats (PoseSquat).
--
-- Les articulations sont des AnimationConstraint (avatars actuels : on pose leur Transform) ou des Motor6D (anciens
-- rigs : on décale leur C0). L'Animator réécrit les Transform à chaque image, juste avant la physique : la pose est
-- donc réappliquée à PreSimulation, après lui. Ce qui est posé ainsi n'est vu que du client qui le pose : pour que
-- tous le voient, chaque client le pose chez lui.
--
-- Le bassin descend de ce qu'il faut pour que les pieds restent au sol (calculé d'après la longueur des jambes), et
-- les chevilles gardent les pieds à plat.
local RunService = game:GetService("RunService")

-- Une pose. X positif amène vers l'avant un membre qui pend (jambe, bras) et penche en arrière un membre qui monte
-- (bassin, buste, tête) ; « ecart » écarte un membre vers l'extérieur (même valeur des deux côtés).
-- bassin : bascule de tout le corps (négatif : penché en avant) ; buste : taille ; tete : cou ;
-- talon : négatif = sur la pointe des pieds ; torsionBras : rotation du bras sur lui-même, après l'écart, pour que le
-- coude plie le bras vers le haut (bras qui tiennent une barre sur les épaules) ; facultative, 0 par défaut ;
-- haut : studs dont tout le corps monte (bond, sol qui s'enfonce) ; ancre : 1 pour reculer le bassin de ce qu'il faut
-- pour que les pieds ne glissent pas vers l'avant en flexion ; facultatives, 0 par défaut ;
-- libre : 1 quand le corps est en l'air (il ne descend plus pour poser les pieds, qui suivent les jambes) ;
-- torsionBuste : rotation du buste (positif : épaule droite vers l'avant) ;
-- biais… : ajouté au côté droit et retiré au côté gauche, pour une pose qui n'est pas symétrique ; facultatives, 0.
export type Pose = {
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
	torsionBras: number?,
	haut: number?,
	ancre: number?,
	libre: number?,
	torsionBuste: number?,
	biaisHanche: number?,
	biaisGenou: number?,
	biaisTalon: number?,
	biaisEpaule: number?,
	biaisEcartBras: number?,
	biaisCoude: number?,
}
export type Cle = { a: number, pose: Pose }

local Posture = {}

Posture.REPOS = {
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
	torsionBras = 0,
	haut = 0,
	ancre = 0,
	libre = 0,
	torsionBuste = 0,
	biaisHanche = 0,
	biaisGenou = 0,
	biaisTalon = 0,
	biaisEpaule = 0,
	biaisEcartBras = 0,
	biaisCoude = 0,
} :: Pose

local origines = setmetatable({}, { __mode = "k" }) -- [Motor6D] = C0 d'origine
local posees = setmetatable({}, { __mode = "k" }) -- [AnimationConstraint] = true tant qu'on la pose
local actifs: { [Model]: { pose: Pose, t: number } } = {} -- personnages posés, et leur pose de cette image
local jambes = setmetatable({}, { __mode = "k" }) -- [Model] = { cuisse, tibia, pied } en studs
local boucle: RBXScriptConnection? = nil

function Posture.lisse(a: number): number
	a = math.clamp(a, 0, 1)
	return a * a * (3 - 2 * a)
end

-- Pose entre les deux clés qui entourent a, en passant de l'une à l'autre en douceur
function Posture.interpoler(cles: { Cle }, a: number): Pose
	a = math.clamp(a, 0, 1)
	for i = 1, #cles - 1 do
		local c0, c1 = cles[i], cles[i + 1]
		if a <= c1.a then
			return Posture.melanger(c0.pose, c1.pose, Posture.lisse((a - c0.a) / math.max(c1.a - c0.a, 1e-3)))
		end
	end
	return table.clone(cles[#cles].pose)
end

-- Pose à mi-chemin : 0 donne p0, 1 donne p1 (une valeur absente compte pour 0)
function Posture.melanger(p0: Pose, p1: Pose, w: number): Pose
	local p = {}
	for cle in Posture.REPOS :: any do
		local v0 = (p0 :: any)[cle] or 0
		p[cle] = v0 + (((p1 :: any)[cle] or 0) - v0) * w
	end
	return p :: any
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

-- Hanche et genou d'un côté (1 : droite, -1 : gauche)
local function jambe(pose: Pose, cote: number): (number, number, number)
	return pose.hanche + cote * (pose.biaisHanche or 0),
		pose.genou + cote * (pose.biaisGenou or 0),
		pose.talon + cote * (pose.biaisTalon or 0)
end

-- Descente du bassin (studs) pour que l'appui le plus bas (pied, ou genou posé) touche le sol dans cette pose
function Posture.descente(char: Model, pose: Pose): number
	local j = mesurerJambes(char)
	local bas = -math.huge
	for _, cote in { -1, 1 } do
		local hanche, genou, talon = jambe(pose, cote)
		local cuisse = math.rad(pose.bassin + hanche)
		local tibia = math.rad(pose.bassin + hanche + genou)
		local auGenou = j.cuisse * math.cos(cuisse)
		local auPied = auGenou + j.tibia * math.cos(tibia) + j.pied * math.sin(math.rad(-talon))
		bas = math.max(bas, auGenou, auPied)
	end
	return (j.cuisse + j.tibia) - bas * math.cos(math.rad(pose.ecartJambe))
end

-- Studs dont les pieds partent vers l'avant dans cette pose (moyenne des deux)
local function avancee(char: Model, pose: Pose): number
	local j = mesurerJambes(char)
	local total = 0
	for _, cote in { -1, 1 } do
		local hanche, genou = jambe(pose, cote)
		local cuisse = math.rad(pose.bassin + hanche)
		total += j.cuisse * math.sin(cuisse) + j.tibia * math.sin(cuisse + math.rad(genou))
	end
	return total / 2
end

local function appliquer(char: Model, pose: Pose, t: number)
	local torsion = pose.torsionBras or 0
	local libre = pose.libre or 0
	placer(
		char,
		"LowerTorso",
		"Root",
		CFrame.new(
			0,
			(pose.haut or 0) - (1 - libre) * Posture.descente(char, pose),
			(pose.ancre or 0) * avancee(char, pose)
		) * angles(pose.bassin + t, t * 0.4)
	)
	placer(
		char,
		"UpperTorso",
		"Waist",
		CFrame.Angles(0, math.rad(pose.torsionBuste or 0), 0) * angles(pose.buste + t, t * 0.4)
	)
	placer(char, "Head", "Neck", angles(pose.tete, 0))
	for _, cote in { "Left", "Right" } do
		local s = if cote == "Left" then -1 else 1 -- Z positif vers la droite : l'écart change de signe à gauche
		local hanche, genou, talon = jambe(pose, s)
		-- La cheville garde le pied à plat (moins le talon levé) ; en l'air, il suit la jambe
		local cheville = -(pose.bassin + hanche + genou) * (1 - libre) + talon
		placer(char, cote .. "UpperLeg", cote .. "Hip", angles(hanche, s * pose.ecartJambe))
		placer(char, cote .. "LowerLeg", cote .. "Knee", angles(genou, 0))
		placer(char, cote .. "Foot", cote .. "Ankle", angles(cheville, -s * pose.ecartJambe * (1 - libre)))
		placer(
			char,
			cote .. "UpperArm",
			cote .. "Shoulder",
			angles(pose.epaule + s * (pose.biaisEpaule or 0), s * (pose.ecartBras + s * (pose.biaisEcartBras or 0)))
				* CFrame.Angles(0, math.rad(s * torsion), 0)
		)
		placer(char, cote .. "LowerArm", cote .. "Elbow", angles(pose.coude + s * (pose.biaisCoude or 0), 0))
		placer(char, cote .. "Hand", cote .. "Wrist", angles(pose.poignet, 0))
	end
end

-- Pose le personnage ; tremblement en degrés, ajouté au bassin et au buste. À appeler à chaque image tant que dure
-- le mouvement : la pose est tenue (réappliquée après l'Animator) jusqu'à la suivante ou jusqu'à remettre.
function Posture.poser(char: Model, pose: Pose, tremblement: number?)
	actifs[char] = { pose = pose, t = tremblement or 0 }
	appliquer(char, pose, tremblement or 0)
	if not boucle then
		boucle = RunService.PreSimulation:Connect(function()
			for c, e in actifs do
				if c.Parent then
					appliquer(c, e.pose, e.t)
				else
					actifs[c] = nil
				end
			end
		end)
	end
end

-- Pose tenue en ce moment (nil si le personnage est à ses animations)
function Posture.actuelle(char: Model): Pose?
	return if actifs[char] then actifs[char].pose else nil
end

function Posture.pose(char: Model): boolean
	return actifs[char] ~= nil
end

-- Rend les articulations à l'Animator
function Posture.remettre(char: Model)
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
end

return Posture
