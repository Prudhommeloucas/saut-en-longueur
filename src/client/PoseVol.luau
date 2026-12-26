-- PoseVol : le corps du joueur en vol, au passage des anneaux et à l'atterrissage (H-045), posé par le code (moteur
-- Posture) chez le joueur qui saute. Les autres voient l'animation de vol et les rotations du personnage.
--
-- En vol, la pose vient de ce qui se passe : montée rapide, poing en avant ; au sommet, au ralenti, il plane bras
-- ouverts ; en descente, il pique bras en arrière. Il plonge mains jointes dans chaque anneau, et l'anneau traversé
-- déclenche une figure (roue, salto, double roue, salto arrière ; double salto si tous sont traversés), qui finit en
-- étoile. Un anneau raté le déséquilibre.
-- Avant le sol, il lance les jambes devant lui, comme en saut en longueur.
-- Atterrissage : écrasé sur ses appuis, un genou et un poing au sol, il relève la tête, se redresse et lève le poing.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Posture = require(script.Parent:WaitForChild("Posture"))
local SautConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Saut"))

type Pose = Posture.Pose

local lisse = Posture.lisse

-- Complète une pose par les valeurs de repos
local function pose(p: { [string]: number }): Pose
	local r = table.clone(Posture.REPOS) :: any
	for cle, v in p do
		r[cle] = v
	end
	return r
end

-- Montée : un poing en avant, une jambe pliée
local ELAN = pose({
	libre = 1,
	bassin = -60,
	buste = 10,
	tete = 44,
	hanche = 6,
	biaisHanche = 14,
	ecartJambe = 5,
	genou = -34,
	biaisGenou = -28,
	talon = -50,
	epaule = 82,
	biaisEpaule = 94,
	ecartBras = 12,
	coude = 14,
	biaisCoude = -12,
	torsionBuste = 14,
})
-- Sommet : il plane, bras et jambes ouverts
local PLANE = pose({
	libre = 1,
	bassin = -58,
	buste = 16,
	tete = 38,
	hanche = -8,
	ecartJambe = 20,
	genou = -34,
	talon = -45,
	epaule = 6,
	ecartBras = 102,
	coude = 16,
})
-- Descente : il pique, bras en arrière
local PIQUE = pose({
	libre = 1,
	bassin = -74,
	buste = 4,
	tete = 44,
	ecartJambe = 5,
	genou = -10,
	talon = -55,
	epaule = -30,
	ecartBras = 32,
	coude = 6,
})
-- Plongeon dans l'anneau, mains jointes
local PLONGEON = pose({
	libre = 1,
	bassin = -76,
	buste = 6,
	tete = 18,
	ecartJambe = 1,
	genou = -4,
	talon = -60,
	epaule = 174,
	ecartBras = -7,
})
-- Groupé, pour les saltos
local GROUPE = pose({
	libre = 1,
	bassin = -8,
	buste = -34,
	tete = -22,
	hanche = 122,
	ecartJambe = 7,
	genou = -132,
	talon = -30,
	epaule = 72,
	ecartBras = 6,
	coude = 62,
})
-- Cambré, pour le salto arrière
local CAMBRE = pose({
	libre = 1,
	bassin = 8,
	buste = 30,
	tete = 26,
	hanche = -26,
	ecartJambe = 14,
	genou = -40,
	talon = -50,
	epaule = 150,
	ecartBras = 34,
	coude = 8,
})
-- Roue : bras et jambes en croix, pour que le tour se voie de derrière
local ROUE = pose({
	libre = 1,
	bassin = -14,
	buste = 8,
	tete = 14,
	hanche = -4,
	ecartJambe = 44,
	genou = -4,
	talon = -40,
	epaule = 4,
	ecartBras = 128,
})
-- Fin de figure : grand ouvert
local ETOILE = pose({
	libre = 1,
	bassin = -22,
	buste = 18,
	tete = 20,
	hanche = -8,
	ecartJambe = 36,
	genou = -6,
	talon = -45,
	epaule = 10,
	ecartBras = 136,
})
-- Anneau raté : il bat des bras (mouvement ajouté dans maj)
local DESEQUILIBRE = pose({
	libre = 1,
	bassin = 4,
	buste = -12,
	tete = 14,
	hanche = 26,
	biaisHanche = 30,
	ecartJambe = 14,
	genou = -50,
	talon = -20,
	epaule = 90,
	ecartBras = 42,
	coude = 20,
})
-- Avant le sol : jambes lancées devant, bras qui suivent
local RAMENE = pose({
	ancre = 1,
	bassin = -4,
	buste = -26,
	tete = 24,
	hanche = 84,
	ecartJambe = 9,
	genou = -34,
	talon = 6,
	epaule = 104,
	ecartBras = 22,
	coude = 8,
})

-- Figures : tours sur l'axe du vol (roulis : la roue) et vers l'avant (salto ; négatif : en arrière), et la pose tenue
local FIGURES = {
	{ roulis = 1, salto = 0, pose = ROUE },
	{ roulis = 0, salto = 1, pose = GROUPE },
	{ roulis = 2, salto = 0, pose = ROUE },
	{ roulis = 0, salto = -1, pose = CAMBRE },
}
local FIGURE_TOUS = { roulis = 1, salto = 2, pose = GROUPE } -- tous les anneaux traversés

-- Atterrissage, en secondes après l'impact
local ATTERRISSAGE = {
	{ a = 0, pose = RAMENE },
	{ -- les jambes encaissent
		a = 0.09,
		pose = pose({
			ancre = 1,
			bassin = -18,
			buste = -24,
			tete = 8,
			hanche = 92,
			ecartJambe = 12,
			genou = -120,
			epaule = 14,
			ecartBras = 48,
			coude = 20,
		}),
	},
	{ -- un genou et un poing au sol, l'autre bras jeté en arrière, tête baissée
		a = 0.22,
		pose = pose({
			ancre = 1,
			bassin = -24,
			buste = -44,
			tete = -6,
			hanche = 42,
			biaisHanche = 65,
			ecartJambe = 9,
			genou = -70,
			biaisGenou = -20,
			talon = -32,
			biaisTalon = 32,
			epaule = 6,
			biaisEpaule = 70,
			ecartBras = 32,
			biaisEcartBras = -24,
			coude = 10,
			biaisCoude = -8,
			torsionBuste = 16,
		}),
	},
	{ -- il tient, puis relève la tête
		a = 0.42,
		pose = pose({
			ancre = 1,
			bassin = -24,
			buste = -42,
			tete = -2,
			hanche = 42,
			biaisHanche = 65,
			ecartJambe = 9,
			genou = -70,
			biaisGenou = -20,
			talon = -32,
			biaisTalon = 32,
			epaule = 6,
			biaisEpaule = 70,
			ecartBras = 32,
			biaisEcartBras = -24,
			coude = 10,
			biaisCoude = -8,
			torsionBuste = 16,
		}),
	},
	{
		a = 0.62,
		pose = pose({
			ancre = 1,
			bassin = -24,
			buste = -34,
			tete = 46,
			hanche = 42,
			biaisHanche = 65,
			ecartJambe = 9,
			genou = -70,
			biaisGenou = -20,
			talon = -32,
			biaisTalon = 32,
			epaule = 4,
			biaisEpaule = 64,
			ecartBras = 32,
			biaisEcartBras = -24,
			coude = 10,
			biaisCoude = -8,
			torsionBuste = 14,
		}),
	},
	{ -- il pousse sur les jambes, le poing part d'en bas
		a = 0.86,
		pose = pose({
			ancre = 1,
			bassin = -10,
			buste = -8,
			tete = 14,
			hanche = 28,
			biaisHanche = 10,
			ecartJambe = 10,
			genou = -36,
			epaule = -4,
			biaisEpaule = -24,
			ecartBras = 16,
			coude = 80,
			torsionBuste = -12,
		}),
	},
	{ -- poing levé
		a = 1.06,
		pose = pose({
			ancre = 1,
			bassin = 2,
			buste = 10,
			tete = 16,
			hanche = 2,
			ecartJambe = 11,
			genou = -4,
			epaule = 78,
			biaisEpaule = 98,
			ecartBras = 14,
			biaisEcartBras = -12,
			coude = 50,
			biaisCoude = -46,
			torsionBuste = 10,
		}),
	},
	{
		a = 1.3,
		pose = pose({
			ancre = 1,
			bassin = 1,
			buste = 6,
			tete = 10,
			hanche = 1,
			ecartJambe = 11,
			genou = -2,
			epaule = 74,
			biaisEpaule = 98,
			ecartBras = 14,
			biaisEcartBras = -12,
			coude = 54,
			biaisCoude = -46,
			torsionBuste = 7,
		}),
	},
}

local PoseVol = {}

export type Vol = {
	vitesse: number, -- vitesse relative du trajet (0,4 au sommet à 1,6)
	monte: boolean,
	virage: number, -- studs/s vers la droite
	restant: number, -- s avant le sol
	anneau: number, -- s avant le prochain anneau
}

local courante: Pose? = nil
local horloge = 0
local figure: { roulis: number, salto: number, pose: Pose }? = nil
local tFigure = 0
local tRate = math.huge
local rubans: { Trail } = {}
local objets: { Instance } = {} -- rubans et leurs attaches, à détruire à la fin

-- Deux filets blancs aux mains, allumés pendant les figures : ils dessinent la rotation
local function poserRubans(char: Model)
	for _, nom in { "LeftHand", "RightHand" } do
		local main = char:FindFirstChild(nom)
		if main then
			local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
			a0.Position, a1.Position = Vector3.new(0, -0.1, 0), Vector3.new(0, 0.1, 0)
			local t = Instance.new("Trail")
			t.Attachment0, t.Attachment1 = a0, a1
			t.FaceCamera = true
			t.Lifetime = 0.22
			t.MinLength = 0.05
			t.MaxLength = 4 -- moins que la distance de la caméra : devant elle, le filet faisait une large bande
			t.LightInfluence = 0
			t.Color = ColorSequence.new(Color3.new(1, 1, 1))
			t.Transparency = NumberSequence.new(0.55, 1)
			t.WidthScale = NumberSequence.new(1, 0.1)
			t.Enabled = false
			a0.Parent, a1.Parent, t.Parent = main, main, main
			table.insert(rubans, t)
			for _, o in { a0, a1, t } :: { Instance } do
				table.insert(objets, o)
			end
		end
	end
end

local function allumer(actif: boolean)
	for _, t in rubans do
		t.Enabled = actif
	end
end

-- Début du vol : le corps part de la pose où il est
function PoseVol.commencer(char: Model)
	PoseVol.arreter()
	courante = Posture.actuelle(char)
	horloge = 0
	poserRubans(char)
end

-- Anneau traversé, « serie » de suite ; tous : c'était le dernier et aucun n'a été raté
function PoseVol.anneau(serie: number, tous: boolean)
	figure = if tous then FIGURE_TOUS else FIGURES[(serie - 1) % #FIGURES + 1]
	tFigure = 0
	tRate = math.huge
	allumer(true)
end

function PoseVol.rater()
	tRate = 0
end

local function viser(vol: Vol): (Pose, number)
	local f = figure
	if f then
		if tFigure < SautConfig.FIGURE_DUREE * 0.68 then
			return f.pose, 26
		elseif
			tFigure < SautConfig.FIGURE_DUREE + SautConfig.FIGURE_ETOILE
			and vol.restant > SautConfig.RAMENE_DUREE * 0.6 -- près du sol, il prépare la réception
		then
			allumer(false)
			return ETOILE, 16
		end
		figure = nil
		allumer(false)
	end
	if vol.restant < SautConfig.RAMENE_DUREE then
		return RAMENE, 9
	elseif vol.anneau < SautConfig.PLONGEON_AVANCE then
		return PLONGEON, 13
	elseif tRate < SautConfig.DESEQUILIBRE_DUREE then
		return DESEQUILIBRE, 14
	end
	local plane = 1 - lisse((vol.vitesse - 0.6) / 0.6)
	return Posture.melanger(if vol.monte then ELAN else PIQUE, PLANE, plane), 7
end

-- Pose le vol à cette image. Renvoie la rotation à donner au personnage en plus de sa direction (figures).
function PoseVol.maj(char: Model, dt: number, vol: Vol): CFrame
	horloge += dt
	tFigure += dt
	tRate += dt
	local cible, vivacite = viser(vol)
	local p = Posture.melanger(courante or cible, cible, 1 - math.exp(-dt * vivacite))
	courante = p

	-- Par-dessus : le vent dans les membres, et le corps qui se tord vers le côté où il va
	local vent = math.clamp(vol.vitesse, 0.4, 1.6) * (if figure then 0 else 1)
	local q = table.clone(p)
	q.biaisHanche = (p.biaisHanche or 0) + 3.5 * vent * math.sin(horloge * 13)
	q.epaule = p.epaule + 2 * vent * math.sin(horloge * 21)
	q.ecartBras = p.ecartBras + 1.6 * vent * math.sin(horloge * 27)
	local virage = math.clamp(vol.virage, -30, 30)
	q.torsionBuste = (p.torsionBuste or 0) - virage * 0.7
	q.biaisEcartBras = (p.biaisEcartBras or 0) + virage * 0.8
	if tRate < SautConfig.DESEQUILIBRE_DUREE then
		local force = math.sin(math.pi * tRate / SautConfig.DESEQUILIBRE_DUREE)
		q.biaisEpaule = (p.biaisEpaule or 0) + 85 * force * math.sin(tRate * 24)
	end
	Posture.poser(char, q)

	local f = figure
	if not f then
		return CFrame.identity
	end
	-- Rotation lancée d'un coup par la rafale, qui finit en douceur
	local a = 1 - (1 - math.clamp(tFigure / SautConfig.FIGURE_DUREE, 0, 1)) ^ 2.2
	return CFrame.Angles(0, 0, -2 * math.pi * f.roulis * a) * CFrame.Angles(-2 * math.pi * f.salto * a, 0, 0)
end

-- Pose l'atterrissage, t secondes après l'impact
function PoseVol.atterrir(char: Model, t: number)
	local fin = ATTERRISSAGE[#ATTERRISSAGE].a
	for i = 1, #ATTERRISSAGE - 1 do
		local a, b = ATTERRISSAGE[i], ATTERRISSAGE[i + 1]
		if t <= b.a then
			Posture.poser(char, Posture.melanger(a.pose, b.pose, lisse((t - a.a) / (b.a - a.a))))
			return
		end
	end
	if t > fin then
		Posture.poser(char, ATTERRISSAGE[#ATTERRISSAGE].pose)
	end
end

-- Fin du vol : plus de figure ni de filets (la pose, elle, est rendue par Posture.remettre)
function PoseVol.arreter()
	figure = nil
	tRate = math.huge
	courante = nil
	for _, o in objets do
		o:Destroy()
	end
	table.clear(objets)
	table.clear(rubans)
end

return PoseVol
