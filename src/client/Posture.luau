-- Posture : pose un personnage R15 par le code, d'après des poses clés (angles en degrés), pour les mouvements qui ne
-- sont pas des animations : charge et réception du saut (PoseCharge), squats (PoseSquat).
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
-- pour que les pieds ne glissent pas vers l'avant en flexion ; facultatives, 0 par défaut.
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
} :: Pose

local origines = setmetatable({}, { __mode = "k" }) -- [Motor6D] = C0 d'origine
local posees = setmetatable({}, { __mode = "k" }) -- [AnimationConstraint] = true tant qu'on la pose
local actifs: { [Model]: { pose: Pose, t: number, poids: number } } = {} -- personnages posés, et leur pose de cette image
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

local function placer(char: Model, partie: string, nom: string, decalage: CFrame, poids: number)
	local p = char:FindFirstChild(partie)
	local m = p and p:FindFirstChild(nom)
	if not m then
		return
	end
	if m:IsA("AnimationConstraint") then
		posees[m] = true
		m.Transform = if poids < 1 then m.Transform:Lerp(decalage, poids) else decalage
	elseif m:IsA("Motor6D") then
		origines[m] = origines[m] or m.C0
		m.C0 = origines[m] * (if poids < 1 then CFrame.new():Lerp(decalage, poids) else decalage)
	end
end

local function angles(x: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), 0, math.rad(z))
end

-- Descente du bassin (studs) pour que les pieds restent au sol dans cette pose
function Posture.descente(char: Model, pose: Pose): number
	local j = mesurerJambes(char)
	local cuisse = math.rad(pose.bassin + pose.hanche)
	local tibia = math.rad(pose.bassin + pose.hanche + pose.genou)
	local hauteur = (j.cuisse * math.cos(cuisse) + j.tibia * math.cos(tibia)) * math.cos(math.rad(pose.ecartJambe))
	return (j.cuisse + j.tibia) - hauteur - j.pied * math.sin(math.rad(-pose.talon))
end

-- Studs dont les pieds partent vers l'avant dans cette pose
local function avancee(char: Model, pose: Pose): number
	local j = mesurerJambes(char)
	local cuisse = math.rad(pose.bassin + pose.hanche)
	return j.cuisse * math.sin(cuisse) + j.tibia * math.sin(cuisse + math.rad(pose.genou))
end

local function appliquer(char: Model, pose: Pose, t: number, poids: number)
	-- La cheville garde le pied à plat (moins le talon levé)
	local cheville = -(pose.bassin + pose.hanche + pose.genou) + pose.talon
	local torsion = pose.torsionBras or 0
	placer(
		char,
		"LowerTorso",
		"Root",
		CFrame.new(0, (pose.haut or 0) - Posture.descente(char, pose), (pose.ancre or 0) * avancee(char, pose))
			* angles(pose.bassin + t, t * 0.4),
		poids
	)
	placer(char, "UpperTorso", "Waist", angles(pose.buste + t, t * 0.4), poids)
	placer(char, "Head", "Neck", angles(pose.tete, 0), poids)
	for _, cote in { "Left", "Right" } do
		local s = if cote == "Left" then -1 else 1 -- Z positif vers la droite : l'écart change de signe à gauche
		placer(char, cote .. "UpperLeg", cote .. "Hip", angles(pose.hanche, s * pose.ecartJambe), poids)
		placer(char, cote .. "LowerLeg", cote .. "Knee", angles(pose.genou, 0), poids)
		placer(char, cote .. "Foot", cote .. "Ankle", angles(cheville, -s * pose.ecartJambe), poids)
		placer(
			char,
			cote .. "UpperArm",
			cote .. "Shoulder",
			angles(pose.epaule, s * pose.ecartBras) * CFrame.Angles(0, math.rad(s * torsion), 0),
			poids
		)
		placer(char, cote .. "LowerArm", cote .. "Elbow", angles(pose.coude, 0), poids)
		placer(char, cote .. "Hand", cote .. "Wrist", angles(pose.poignet, 0), poids)
	end
end

-- Pose le personnage ; tremblement en degrés, ajouté au bassin et au buste. À appeler à chaque image tant que dure
-- le mouvement : la pose est tenue (réappliquée après l'Animator) jusqu'à la suivante ou jusqu'à remettre.
-- poids (1 par défaut) : part de la pose dans le mélange avec l'animation en cours, pour passer de l'une à l'autre.
function Posture.poser(char: Model, pose: Pose, tremblement: number?, poids: number?)
	local p = poids or 1
	actifs[char] = { pose = pose, t = tremblement or 0, poids = p }
	if p >= 1 then -- sinon, attendre que l'Animator ait écrit sa pose de cette image
		appliquer(char, pose, tremblement or 0, 1)
	end
	if not boucle then
		boucle = RunService.PreSimulation:Connect(function()
			for c, e in actifs do
				if c.Parent then
					appliquer(c, e.pose, e.t, e.poids)
				else
					actifs[c] = nil
				end
			end
		end)
	end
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
