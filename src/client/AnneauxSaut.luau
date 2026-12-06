-- AnneauxSaut : anneaux du vol (D-40), chez le seul joueur qui saute (le contrôleur Saut les place et les traverse).
-- Un anneau est un cercle de blocs Neon de deux teintes, dans le plan perpendiculaire au couloir, avec un voile au
-- centre et une lumière ; il tourne sur lui-même, le prochain brille et pulse. Traversé : il éclate (blocs projetés,
-- onde, étincelles, lumière) ; raté : il s'éteint en gris. Tout est local et retiré par AnneauxSaut.toutArreter.
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local BLANC = Color3.new(1, 1, 1)
local GRIS = Color3.fromRGB(120, 120, 130)
local NB_BLOCS = 20

local AnneauxSaut = {}

export type Anneau = {
	centre: Vector3, -- centre affiché (rejoint doucement la cible donnée à maj)
	rayon: number,
	couleur: Color3,
	angle: number,
	pulse: number,
	fini: boolean,
	blocs: { BasePart },
	locaux: { CFrame },
	voile: BasePart,
	lumiere: PointLight,
}

local dossier: Folder? = nil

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
	TweenService:Create(objet, TweenInfo.new(duree, style or Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props)
		:Play()
end

local function piece(taille: Vector3, couleur: Color3): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Size = taille
	p.Color = couleur
	p.Material = Enum.Material.Neon
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	return p
end

-- Gerbe d'étincelles à un point (laissée sur place : derrière un joueur rapide, elle fait traînée)
function AnneauxSaut.etincelles(position: Vector3, couleur: Color3, nombre: number, vitesse: number)
	local support = piece(Vector3.one * 0.2, couleur)
	support.Transparency = 1
	support.CFrame = CFrame.new(position)
	support.Parent = rangement()
	local e = Instance.new("ParticleEmitter")
	e.Rate = 0
	e.Lifetime = NumberRange.new(0.4, 0.9)
	e.Speed = NumberRange.new(vitesse * 0.5, vitesse)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Drag = 4
	e.LightEmission = 1
	e.Color = ColorSequence.new(couleur:Lerp(BLANC, 0.5), couleur)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 0) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
	e.Parent = support
	e:Emit(nombre)
	Debris:AddItem(support, 1.2)
end

function AnneauxSaut.nouveau(centre: Vector3, rayon: number, couleur: Color3): Anneau
	local d = rangement()
	local clair = couleur:Lerp(BLANC, 0.45)
	local longueur = 2 * math.pi * rayon / NB_BLOCS * 1.04
	local epaisseur = math.clamp(rayon * 0.14, 0.6, 1.3)
	local blocs, locaux = {}, {}
	for i = 1, NB_BLOCS do
		local a = (i - 1) / NB_BLOCS * 2 * math.pi
		local radial = Vector3.new(0, math.cos(a), math.sin(a))
		local tangente = Vector3.new(0, -math.sin(a), math.cos(a))
		-- X du bloc le long du cercle, Y vers l'extérieur, Z le long du couloir ; un bloc sur deux plus épais
		local epais = if i % 2 == 0 then 1.25 else 1
		local p = piece(
			Vector3.new(longueur, epaisseur * epais, epaisseur * 1.6 * epais),
			if i % 2 == 0 then clair else couleur
		)
		p.Parent = d
		table.insert(blocs, p)
		table.insert(locaux, CFrame.fromMatrix(radial * rayon, tangente, radial))
	end
	local voile = piece(Vector3.new(0.15, rayon * 1.9, rayon * 1.9), couleur)
	voile.Shape = Enum.PartType.Cylinder -- axe X : le long du couloir
	voile.Transparency = 0.88
	voile.Parent = d
	local lumiere = Instance.new("PointLight")
	lumiere.Color = couleur
	lumiere.Range = math.min(rayon * 2.5, 60)
	lumiere.Brightness = 2
	lumiere.Parent = voile
	local anneau: Anneau = {
		centre = centre,
		rayon = rayon,
		couleur = couleur,
		angle = math.random() * math.pi,
		pulse = 0,
		fini = false,
		blocs = blocs,
		locaux = locaux,
		voile = voile,
		lumiere = lumiere,
	}
	AnneauxSaut.maj(anneau, centre, 0, false)
	return anneau
end

-- À chaque image : l'anneau rejoint sa cible (l'arc change quand un anneau est traversé), tourne, et pulse s'il est
-- le prochain à traverser
function AnneauxSaut.maj(a: Anneau, cible: Vector3, dt: number, prochain: boolean)
	if a.fini then
		return
	end
	a.centre = a.centre:Lerp(cible, 1 - math.exp(-dt * 8))
	a.angle += dt * (if prochain then 1.6 else 0.5)
	a.pulse += dt * (if prochain then 7 else 2)
	local cf = CFrame.new(a.centre) * CFrame.Angles(a.angle, 0, 0)
	local cfs = table.create(NB_BLOCS)
	for i, l in a.locaux do
		cfs[i] = cf * l
	end
	workspace:BulkMoveTo(a.blocs, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	a.voile.CFrame = CFrame.new(a.centre)
	local onde = (math.sin(a.pulse) + 1) / 2
	local transparence = if prochain then 0 else 0.35
	for _, b in a.blocs do
		b.Transparency = transparence
	end
	a.voile.Transparency = if prochain then 0.72 + 0.16 * onde else 0.9
	a.lumiere.Brightness = if prochain then 2 + 3 * onde else 1
end

-- Traversé : les blocs éclatent vers l'extérieur en tournant, le voile s'élargit en onde, gerbe d'étincelles. Plus
-- la série est longue, plus l'éclat est grand.
function AnneauxSaut.traverser(a: Anneau, serie: number)
	if a.fini then
		return
	end
	a.fini = true
	local force = 1 + 0.25 * math.min(serie - 1, 4)
	local centre = CFrame.new(a.centre) * CFrame.Angles(a.angle, 0, 0)
	for i, b in a.blocs do
		local l = a.locaux[i]
		local dehors = l.Position.Unit * a.rayon * (1.6 + math.random() * 0.8) * force
		local cible = centre
			* CFrame.new(l.Position + dehors + Vector3.new((math.random() - 0.5) * 6, 0, 0))
			* l.Rotation
			* CFrame.Angles(math.random() * 4, math.random() * 4, math.random() * 4)
		b.Color = b.Color:Lerp(BLANC, 0.5)
		tween(b, 0.6, { CFrame = cible, Size = b.Size * 0.3, Transparency = 1 })
		Debris:AddItem(b, 0.7)
	end
	a.voile.Color = a.couleur:Lerp(BLANC, 0.6)
	a.voile.Transparency = 0.2
	local r = a.rayon * 2 * 2.8 * force
	tween(a.voile, 0.5, { Size = Vector3.new(0.1, r, r), Transparency = 1 })
	a.lumiere.Brightness = 10
	a.lumiere.Range = math.min(a.rayon * 6, 60)
	tween(a.lumiere, 0.6, { Brightness = 0 })
	Debris:AddItem(a.voile, 0.7)
	-- Deuxième onde, dans la couleur de l'anneau, un peu après
	local onde = piece(Vector3.new(0.1, a.rayon * 2, a.rayon * 2), a.couleur)
	onde.Shape = Enum.PartType.Cylinder
	onde.CFrame = CFrame.new(a.centre)
	onde.Transparency = 0.35
	onde.Parent = rangement()
	task.delay(0.06, function()
		local r2 = a.rayon * 2 * 4 * force
		tween(onde, 0.65, { Size = Vector3.new(0.1, r2, r2), Transparency = 1 })
	end)
	Debris:AddItem(onde, 0.8)
	AnneauxSaut.etincelles(a.centre, a.couleur, math.round(40 * force), 40 * force)
end

-- Raté : l'anneau passe au gris et s'éteint en rapetissant un peu
function AnneauxSaut.rater(a: Anneau)
	if a.fini then
		return
	end
	a.fini = true
	for _, b in a.blocs do
		b.Color = GRIS
		b.Material = Enum.Material.SmoothPlastic
		tween(b, 0.5, { Transparency = 1, Size = b.Size * 0.6 })
		Debris:AddItem(b, 0.6)
	end
	tween(a.voile, 0.3, { Transparency = 1 })
	tween(a.lumiere, 0.3, { Brightness = 0 })
	Debris:AddItem(a.voile, 0.4)
end

function AnneauxSaut.toutArreter()
	if dossier then
		dossier:Destroy()
		dossier = nil
	end
end

return AnneauxSaut
