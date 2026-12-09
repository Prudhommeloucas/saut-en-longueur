-- AnneauxSaut : anneaux du vol (D-40), chez le seul joueur qui saute (le contrôleur Saut les place et les traverse).
-- Un anneau est un tourbillon de vent : trois filets d'air en spirale tournent autour du cercle et l'enroulent, en
-- emportant des bouts d'air pâles, des feuilles et des grains de poussière (des cubes, en vraies matières, sans Neon) ;
-- chaque filet laisse une traînée d'air. Le prochain anneau tourne plus vite et plus dense. Traversé : la rafale
-- éclate, tout est soufflé vers l'extérieur et retombe, onde d'air et bouffée de poussière ; raté : le vent tombe et
-- l'anneau se défait. Tout est local et retiré par AnneauxSaut.toutArreter.
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Sons = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Sons"))

local HAUT = Vector3.yAxis
local FILETS = 4 -- spirales d'air autour du cercle
local PAR_FILET = 22 -- morceaux emportés par chaque filet
local TOURS = 3 -- tours que fait un filet autour du tube pendant un tour du cercle

local AIR = { Color3.fromRGB(236, 246, 255), Color3.fromRGB(214, 234, 246), Color3.fromRGB(246, 250, 252) }
local FEUILLES = { Color3.fromRGB(104, 168, 64), Color3.fromRGB(150, 190, 70), Color3.fromRGB(196, 160, 60) }
local POUSSIERE = Color3.fromRGB(205, 186, 150)

local AnneauxSaut = {}

type Morceau = {
	part: BasePart,
	filet: number,
	k: number, -- place le long du filet, 0 à 1
	tube: number, -- écart au cercle (part du rayon du tube)
	tourne: Vector3, -- rotation propre (rad/s)
	air: boolean,
}

export type Anneau = {
	centre: Vector3, -- centre affiché (rejoint doucement la cible donnée à maj)
	rayon: number,
	couleur: Color3,
	angle: number, -- rotation du tourbillon autour de son axe
	enroulement: number, -- rotation des filets autour du tube
	temps: number,
	fini: boolean,
	morceaux: { Morceau },
	parts: { BasePart },
	traines: { ParticleEmitter },
}

local dossier: Folder? = nil

-- Rafale de vent (anneau_passe, T-406), de plus en plus aiguë dans une série ; préchargée au chargement du module
local rafale = Instance.new("Sound")
rafale.Name = "SonAnneauRafale"
rafale.SoundId = Sons.AnneauRafale
rafale.Volume = Sons.VOLUMES.AnneauRafale
rafale.Parent = SoundService
task.spawn(function()
	ContentProvider:PreloadAsync({ rafale })
end)

local function sonRafale(serie: number)
	local s = rafale:Clone()
	s.PlaybackSpeed = math.min(Sons.RAFALE_VITESSE + Sons.RAFALE_VITESSE_PAS * (serie - 1), Sons.RAFALE_VITESSE_MAX)
	s.Parent = SoundService
	s:Play()
	Debris:AddItem(s, 4)
end

local function rangement(): Folder
	if not (dossier and dossier.Parent) then
		local d = Instance.new("Folder")
		d.Name = "AnneauxSaut"
		d.Parent = workspace
		dossier = d
	end
	return dossier :: Folder
end

local function tween(objet: Instance, duree: number, props, style: Enum.EasingStyle?)
	TweenService:Create(objet, TweenInfo.new(duree, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
		:Play()
end

local function piece(taille: Vector3, couleur: Color3, matiere: Enum.Material): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Size = taille
	p.Color = couleur
	p.Material = matiere
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	return p
end

local function aleatoire(min: number, max: number): number
	return min + math.random() * (max - min)
end

-- Bouffée de poussière et d'air à un point (laissée sur place : derrière un joueur rapide, elle fait traînée)
function AnneauxSaut.bouffee(position: Vector3, nombre: number, vitesse: number, taille: number)
	local support = piece(Vector3.one * 0.2, POUSSIERE, Enum.Material.SmoothPlastic)
	support.Transparency = 1
	support.CFrame = CFrame.new(position)
	support.Parent = rangement()
	local e = Instance.new("ParticleEmitter")
	e.Rate = 0
	e.Lifetime = NumberRange.new(0.5, 1)
	e.Speed = NumberRange.new(vitesse * 0.4, vitesse)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Drag = 5
	e.RotSpeed = NumberRange.new(-90, 90)
	e.Rotation = NumberRange.new(0, 360)
	e.LightEmission = 0
	e.Color = ColorSequence.new(AIR[1], POUSSIERE)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, taille * 0.5), NumberSequenceKeypoint.new(1, taille) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 1) })
	e.Parent = support
	e:Emit(nombre)
	Debris:AddItem(support, 1.3)
end

function AnneauxSaut.nouveau(centre: Vector3, rayon: number, couleur: Color3): Anneau
	local d = rangement()
	local echelle = math.clamp(rayon / 5, 0.8, 1.8)
	local morceaux, parts, traines = {}, {}, {}
	for f = 1, FILETS do
		for i = 1, PAR_FILET do
			local genre = if i % 6 == 0 then "feuille" elseif i % 9 == 0 then "poussiere" else "air"
			local p
			if genre == "feuille" then
				p = piece(Vector3.new(0.9, 0.12, 0.6) * echelle, FEUILLES[math.random(#FEUILLES)], Enum.Material.Grass)
			elseif genre == "poussiere" then
				p = piece(Vector3.one * aleatoire(0.25, 0.45) * echelle, POUSSIERE, Enum.Material.Sand)
			else
				-- trait d'air allongé dans le sens du vent (Z : la longueur)
				local s = aleatoire(0.35, 0.6) * echelle
				p = piece(
					Vector3.new(s, s * 0.6, s * aleatoire(3, 5)),
					AIR[math.random(#AIR)],
					Enum.Material.SmoothPlastic
				)
				p.Transparency = 0.4
			end
			p.Parent = d
			table.insert(parts, p)
			table.insert(morceaux, {
				part = p,
				filet = f,
				k = (i - 1) / PAR_FILET + aleatoire(-0.01, 0.01),
				tube = aleatoire(0.7, 1.15),
				tourne = Vector3.new(aleatoire(-6, 6), aleatoire(-6, 6), aleatoire(-6, 6)),
				air = genre == "air",
			})
			-- La tête de chaque filet laisse une traînée d'air qui dessine la spirale
			if i == 1 then
				local e = Instance.new("ParticleEmitter")
				e.Rate = 70
				e.Lifetime = NumberRange.new(0.4, 0.6)
				e.Speed = NumberRange.new(0)
				e.LightEmission = 0
				e.Color = ColorSequence.new(AIR[1])
				e.Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1.4 * echelle),
					NumberSequenceKeypoint.new(1, 0.4 * echelle),
				})
				e.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.35),
					NumberSequenceKeypoint.new(1, 1),
				})
				e.Parent = p
				table.insert(traines, e)
			end
		end
	end
	local anneau: Anneau = {
		centre = centre,
		rayon = rayon,
		couleur = couleur,
		angle = math.random() * math.pi * 2,
		enroulement = 0,
		temps = 0,
		fini = false,
		morceaux = morceaux,
		parts = parts,
		traines = traines,
	}
	AnneauxSaut.maj(anneau, centre, 0, false)
	return anneau
end

-- Position d'un morceau dans le repère de l'anneau (X le long du couloir, cercle dans le plan YZ)
local function local_(a: Anneau, m: Morceau): Vector3
	local phi = 2 * math.pi * m.k + a.angle
	local theta = TOURS * 2 * math.pi * m.k + a.enroulement + (m.filet - 1) * 2 * math.pi / FILETS
	local tube = a.rayon * 0.22 * m.tube
	local r = a.rayon + tube * math.cos(theta)
	return Vector3.new(tube * math.sin(theta), r * math.cos(phi), r * math.sin(phi))
end

-- À chaque image : l'anneau rejoint sa cible (l'arc change quand un anneau est traversé), le tourbillon tourne et
-- s'enroule ; le prochain à traverser tourne plus vite, plus dense
function AnneauxSaut.maj(a: Anneau, cible: Vector3, dt: number, prochain: boolean)
	if a.fini then
		return
	end
	a.centre = a.centre:Lerp(cible, 1 - math.exp(-dt * 8))
	a.temps += dt
	a.angle += dt * (if prochain then 2.4 else 0.9)
	a.enroulement += dt * (if prochain then 9 else 4)
	local cfs = table.create(#a.parts)
	for i, m in a.morceaux do
		local t = a.temps
		local pos = a.centre + local_(a, m)
		if m.air then
			-- trait d'air couché le long de la spirale, comme emporté par le vent
			local k = m.k
			m.k = k + 0.004
			local suite = a.centre + local_(a, m)
			m.k = k
			cfs[i] = CFrame.lookAt(pos, suite)
			m.part.Transparency = if prochain then 0.3 else 0.5
		else
			cfs[i] = CFrame.new(pos) * CFrame.Angles(m.tourne.X * t, m.tourne.Y * t, m.tourne.Z * t)
		end
	end
	workspace:BulkMoveTo(a.parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	for _, e in a.traines do
		e.Rate = if prochain then 90 else 35
	end
end

-- Soufflé : chaque morceau part vers l'extérieur et un peu en avant, en tournant, et retombe (physique locale) en
-- s'effaçant
local function souffler(a: Anneau, force: number, duree: number)
	for _, m in a.morceaux do
		local p = m.part
		local dehors = (p.Position - a.centre)
		dehors = Vector3.new(0, dehors.Y, dehors.Z)
		dehors = if dehors.Magnitude > 0.01 then dehors.Unit else HAUT
		p.Anchored = false
		p.AssemblyLinearVelocity = dehors * force * aleatoire(0.6, 1.2)
			+ Vector3.xAxis * force * aleatoire(0.1, 0.5)
			+ HAUT * force * aleatoire(0, 0.4)
		p.AssemblyAngularVelocity = m.tourne * 2
		tween(p, duree, { Transparency = 1 })
		Debris:AddItem(p, duree + 0.1)
	end
	for _, e in a.traines do
		e.Enabled = false
	end
end

-- Traversé : la rafale éclate (plus fort en série), onde d'air dans le plan de l'anneau, bouffée de poussière
function AnneauxSaut.traverser(a: Anneau, serie: number)
	if a.fini then
		return
	end
	a.fini = true
	sonRafale(serie)
	local force = 1 + 0.2 * math.min(serie - 1, 4)
	souffler(a, a.rayon * 4 * force, 0.9)
	-- Onde d'air : un cercle de bouts d'air qui s'élargit en s'effaçant
	local nb = 18
	for i = 1, nb do
		local phi = 2 * math.pi * i / nb
		local dir = Vector3.new(0, math.cos(phi), math.sin(phi))
		local s = a.rayon * 0.18
		local p = piece(Vector3.new(s * 0.6, s, s * 2.2), AIR[1], Enum.Material.SmoothPlastic)
		p.Transparency = 0.35
		p.CFrame = CFrame.lookAt(a.centre + dir * a.rayon, a.centre + dir * a.rayon * 2)
		p.Parent = rangement()
		local loin = a.centre + dir * a.rayon * 3.2 * force
		tween(p, 0.55, { CFrame = CFrame.lookAt(loin, loin + dir), Size = p.Size * 0.4, Transparency = 1 })
		Debris:AddItem(p, 0.6)
	end
	AnneauxSaut.bouffee(a.centre, math.round(30 * force), a.rayon * 6, a.rayon * 0.5)
end

-- Raté : le vent tombe, l'anneau se défait doucement
function AnneauxSaut.rater(a: Anneau)
	if a.fini then
		return
	end
	a.fini = true
	souffler(a, a.rayon * 0.8, 0.6)
end

function AnneauxSaut.toutArreter()
	if dossier then
		dossier:Destroy()
		dossier = nil
	end
end

return AnneauxSaut
