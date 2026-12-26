-- EffetsSaut : le sol qui se brise à la flexion et catapulte le joueur (H-044), chez le seul joueur qui saute (le
-- contrôleur Saut le pilote). Pas d'aura ni de lueurs : c'est le sol du jeu qui fait le spectacle.
--   1. Rebond : les dalles s'enfoncent un peu, premières fissures.
--   2. Écrasement (Config/Saut.ECRASEMENT) : les dalles du centre cassent en morceaux et se creusent, celles d'autour se
--      relèvent, roches et couronne de poussière ; des morceaux tombent de la falaise, devant l'aire.
--   3. Tension : le cratère s'enfonce encore et tremble, la poussière est aspirée vers lui.
--   4. Départ : le centre remonte d'un coup, une vague de dalles part en cercle, les roches jaillissent, filets d'air.
--
-- Le vrai sol n'est jamais modifié pour les autres : installer() le rend invisible ici seulement et met à sa place des
-- copies percées d'un trou, rempli de dalles mobiles identiques (mêmes couleurs, même damier). ranger() rend tout.
--
-- Tout est une fonction du temps t (secondes depuis le clic ; après le décollage, ralenti par
-- Config/Saut.tempsLancement) : la même image pour le même t, donc le ralenti ne demande rien de plus.
-- Repère : origine aux pieds du joueur, −Z vers le couloir, X à droite.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local SautConfig = require(Config:WaitForChild("Saut"))
local CameraConfig = require(Config:WaitForChild("Camera"))

local AVANT = Vector3.xAxis -- le couloir part vers +X
local DECOLLAGE = SautConfig.dureeCharge()
local ECRASEMENT = SautConfig.ECRASEMENT
local FIN_EFFETS = 1.6 -- s après le décollage (temps ralenti) où tout est retombé

local DALLE = 2 -- studs ; une case du damier en fait 4
local COLONNES = 7 -- dalles de chaque côté du joueur
local ARRIERE = 15 -- studs percés derrière le joueur ; devant, jusqu'au bord de l'aire
local RAYON_CASSE = 5.4 -- les dalles plus proches cassent en morceaux d'un stud
local FOND = -3.4 -- fond du trou, sous les dalles
local EPAISSEUR = 1.6

local BLANC = Color3.new(1, 1, 1)
local POUSSIERE = Color3.fromRGB(236, 220, 188)
local TERRE = { Color3.fromRGB(138, 90, 44), Color3.fromRGB(116, 72, 31), Color3.fromRGB(154, 106, 54) }
local FISSURE = Color3.fromRGB(42, 24, 8)
local FUMEE = "rbxasset://textures/particles/smoke_main.dds"

-- Direction (dans le repère) où la caméra se tient pendant l'écrasement et la tension : rien de gros par là
local ANGLE_CAMERA = math.atan2(-6.4, 3.2)

local EffetsSaut = {}

type Dalle = { x: number, z: number, r: number, s: number, m: number, casse: boolean, tombe: boolean }
type Morceau = {
	x: number,
	z: number,
	r: number,
	s: number,
	m: number,
	rx: number,
	ry: number,
	rz: number,
	tombe: boolean,
	terre: boolean,
}

local dossier: Folder? = nil -- pièces, gardées d'un saut à l'autre
local repere = CFrame.identity
local installe = false
local dalles: { Dalle } = {}
local morceaux: { Morceau } = {}
local partsDalles: { BasePart } = {}
local partsMorceaux: { BasePart } = {} -- dessus puis terre de chaque morceau
local roches: { BasePart } = {}
local numeros: { number } = {} -- numéro de chaque roche : son angle et son hasard
local fissures: { BasePart } = {}
local filets: { BasePart } = {}
local aspirations: { { a0: Attachment, a1: Attachment, trail: Trail } } = {}
local couronne: { { angle: number, emetteur: ParticleEmitter } } = {}
local colonne: ParticleEmitter
local caches: { { objet: any, avant: number | boolean } } = {}
local copies: { Instance } = {}
local etape = 0 -- 0 repos, 1 écrasé, 2 décollé, 3 fini

local function pente(a: number, b: number, x: number): number
	x = math.clamp((x - a) / (b - a), 0, 1)
	return x * x * (3 - 2 * x)
end

local function cloche(x: number): number
	return math.exp(-x * x)
end

local function melange(a: number, b: number, k: number): number
	return a + (b - a) * k
end

-- Hasard toujours pareil pour un même numéro
local function alea(n: number): number
	local x = math.sin(n * 127.1 + 11.7) * 43758.5453
	return x - math.floor(x)
end

-- 1 vers la caméra, 0 ailleurs (largeur en radians)
local function versCamera(angle: number, largeur: number): number
	local d = (angle - ANGLE_CAMERA + math.pi) % (2 * math.pi) - math.pi
	return cloche(d / largeur)
end

-- Hauteur du sol à r studs du joueur ; s : hasard du morceau ; m : part du bourrelet gardée (peu devant la caméra)
local function hauteur(r: number, s: number, t: number, m: number): number
	local k = pente(ECRASEMENT - 0.02, ECRASEMENT + 0.07, t)
	local bord = k * (0.55 + s * 0.8) * cloche((r - 6.2) / 1.8) * m
	local rugueux = k * (s - 0.5) * 0.4 * cloche(r / 5) * pente(1.2, 3, r)
	if t < DECOLLAGE then
		local rebond = -1.1 * (pente(0.25, 0.55, t) - pente(0.6, 0.85, t)) * cloche(r / 4)
		local creux = k * (1.75 + 0.55 * pente(ECRASEMENT + 0.1, DECOLLAGE, t)) * cloche(r / 3.7)
		return rebond + bord + rugueux - creux
	end
	local q = t - DECOLLAGE
	return bord
		+ rugueux
		- 2.3 * math.exp(-5 * q) * math.cos(17 * q) * cloche(r / 3.7)
		- 0.7 * pente(0, 0.25, q) * cloche(r / 3)
		+ 2.7 * math.exp(-r / 14) * cloche((r - 4 - 20 * q) / 2.2) * pente(0, 0.06, q)
end

-- Hauteur du sol sous les pieds du joueur
function EffetsSaut.sousLesPieds(t: number): number
	return if installe then hauteur(0, 0, t, 1) else 0
end

-- Construction (une fois) ------------------------------------------------------------------------------------------

local function piece(nom: string, taille: Vector3, couleur: Color3, ombre: boolean): Part
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = ombre
	p.Material = Enum.Material.Plastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = taille
	p.Color = couleur
	return p
end

local function fumee(parent: Instance): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Texture = FUMEE
	e.Rate = 0
	e.LightEmission = 0
	e.LightInfluence = 0.6
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-60, 60)
	e.EmissionDirection = Enum.NormalId.Front
	e.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(0.35, 0.4),
		NumberSequenceKeypoint.new(1, 1),
	})
	e.Parent = parent
	return e
end

local function construire(profondeurAvant: number): Folder
	local d = Instance.new("Folder")
	d.Name = "EffetsSaut"
	local tactile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

	local rangees = math.floor((profondeurAvant + ARRIERE) / DALLE)
	for i = -COLONNES, COLONNES - 1 do
		for j = 0, rangees - 1 do
			local x, z = (i + 0.5) * DALLE, -profondeurAvant + (j + 0.5) * DALLE
			local r = math.sqrt(x * x + z * z)
			local n = #dalles + 1
			local m = 1 - 0.8 * versCamera(math.atan2(z, x), 0.75)
			local casse = r < RAYON_CASSE
			local tombe = j == 0 and r < 8 and alea(n + 20) > 0.45
			table.insert(dalles, { x = x, z = z, r = r, s = alea(n), m = m, casse = casse, tombe = tombe })
			local p = piece("Dalle", Vector3.new(DALLE, EPAISSEUR, DALLE), BLANC, true)
			p.Parent = d
			table.insert(partsDalles, p)
			if casse then
				for _, dx in { -0.5, 0.5 } do
					for _, dz in { -0.5, 0.5 } do
						local k = #morceaux + 900
						local mx, mz = x + dx, z + dz
						table.insert(morceaux, {
							x = mx,
							z = mz,
							r = math.sqrt(mx * mx + mz * mz),
							s = alea(k),
							m = m,
							rx = alea(k + 300) - 0.5,
							ry = alea(k + 50) - 0.5,
							rz = alea(k + 600) - 0.5,
							tombe = j == 0 and dz < 0 and alea(k + 80) > 0.4,
							terre = not tactile,
						})
						local epais = if tactile then 1 else 0.36
						local dessus = piece("Morceau", Vector3.new(0.88, epais, 0.88), BLANC, true)
						dessus.Parent = d
						table.insert(partsMorceaux, dessus)
						local terre = piece("Terre", Vector3.new(0.8, 1.3, 0.8), TERRE[k % 3 + 1], false)
						terre.Parent = if tactile then nil else d
						table.insert(partsMorceaux, terre)
					end
				end
			end
		end
	end

	for i = 1, if tactile then 14 else 26 do
		local cote = 0.28 + alea(i + 40) * 0.75
		local angle = i * 2.4 + 0.3
		if versCamera(angle, 0.7) > 0.25 then
			continue -- entre la caméra et le joueur, elle passerait devant son visage
		end
		local p = piece("Roche", Vector3.new(cote, cote * 0.8, cote), TERRE[i % 3 + 1], true)
		p.Parent = d
		table.insert(roches, p)
		table.insert(numeros, i)
	end
	for _ = 1, 9 * 4 do
		local p = piece("Fissure", Vector3.new(0.2, 0.06, 0.2), FISSURE, false)
		p.Parent = d
		table.insert(fissures, p)
	end
	-- Filets d'air : fuseaux blancs, fins aux deux bouts
	for _ = 1, 9 do
		local p = piece("FiletAir", Vector3.new(0.2, 9, 0.2), BLANC, false)
		p.Material = Enum.Material.SmoothPlastic
		p.Transparency = 1
		local forme = Instance.new("SpecialMesh")
		forme.MeshType = Enum.MeshType.Sphere
		forme.Parent = p
		p.Parent = d
		table.insert(filets, p)
	end

	local support = piece("Support", Vector3.one * 0.2, BLANC, false)
	support.Transparency = 1
	support.Parent = d
	for i = 1, 12 do
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Parent, a1.Parent = support, support
		local trail = Instance.new("Trail")
		trail.Attachment0, trail.Attachment1 = a0, a1
		trail.FaceCamera = true
		trail.Lifetime = 0.13
		trail.MinLength = 0.05
		trail.LightInfluence = 0
		trail.Color = ColorSequence.new(BLANC)
		trail.Transparency = NumberSequence.new(0.1, 0.5)
		trail.WidthScale = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.4, 1),
			NumberSequenceKeypoint.new(1, 0),
		})
		trail.Enabled = false
		trail.Parent = support
		aspirations[i] = { a0 = a0, a1 = a1, trail = trail }
	end
	for i = 1, 16 do
		local angle = i / 16 * 2 * math.pi
		local dir = Vector3.new(math.cos(angle), 0.16, math.sin(angle))
		local a = Instance.new("Attachment")
		a.CFrame = CFrame.lookAlong(dir * 2.6 + Vector3.yAxis * 0.3, dir)
		a.Parent = support
		local e = fumee(a)
		e.Lifetime = NumberRange.new(0.45, 0.9)
		e.Speed = NumberRange.new(14, 27)
		e.SpreadAngle = Vector2.new(10, 6)
		e.Drag = 5
		e.Acceleration = Vector3.new(0, 3, 0)
		couronne[i] = { angle = angle, emetteur = e }
	end
	local bas = Instance.new("Attachment")
	bas.CFrame = CFrame.lookAlong(Vector3.zero, Vector3.yAxis, Vector3.zAxis)
	bas.Parent = support
	colonne = fumee(bas)
	colonne.Color = ColorSequence.new(BLANC)
	colonne.Lifetime = NumberRange.new(0.35, 0.75)
	colonne.Speed = NumberRange.new(12, 46)
	colonne.SpreadAngle = Vector2.new(9, 9)
	colonne.Drag = 3
	colonne.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 3.2) })
	return d
end

-- Pose -------------------------------------------------------------------------------------------------------------

local CACHE = CFrame.new(0, FOND - 2.5, 4) -- dans la masse du sol, sous le trou

local function poserDalles(t: number)
	local brise = t >= ECRASEMENT
	local chute = math.max(t - ECRASEMENT - 0.05, 0)
	local parts, places = {}, {}
	local n = 0
	for i, d in dalles do
		local cf
		if brise and d.casse then
			cf = CACHE
		else
			local h = hauteur(d.r, d.s, t, d.m)
			local g = (hauteur(d.r + 0.4, d.s, t, d.m) - hauteur(math.max(d.r - 0.4, 0), d.s, t, d.m)) / 0.8
			local axe = Vector3.new(d.z, 0, -d.x).Unit
			cf = CFrame.new(d.x, h, d.z) * CFrame.fromAxisAngle(axe, math.clamp(-g * 0.95, -0.75, 0.75))
			if brise and d.tombe then -- décrochée du bord de la falaise
				cf = CFrame.new(0, -26 * chute * chute, -3 * chute)
					* cf
					* CFrame.Angles(-1.6 * chute * (0.5 + d.s), 0, (d.s - 0.7) * chute)
			end
			cf *= CFrame.new(0, -EPAISSEUR / 2, 0)
		end
		n += 1
		parts[n], places[n] = partsDalles[i], repere * cf
	end
	local ouvert = pente(ECRASEMENT, ECRASEMENT + 0.1, t)
	local tremble = if t < DECOLLAGE then pente(1.45, DECOLLAGE, t) * 0.05 else 0
	for i, c in morceaux do
		local dessus, terre = CACHE, CACHE
		if brise then
			local h = hauteur(c.r, c.s, t, c.m) + tremble * math.sin(t * 70 + i)
			local g = (hauteur(c.r + 0.3, c.s, t, c.m) - hauteur(math.max(c.r - 0.3, 0), c.s, t, c.m)) / 0.6
			local w = ouvert * pente(0.6, 2.4, c.r) * (1 - pente(4.4, 5.8, c.r) * 0.5) * 0.55
			local axe = Vector3.new(c.z, 0, -c.x).Unit
			local cf = CFrame.new(c.x + c.rx * 0.35 * w, h, c.z + c.rz * 0.35 * w)
				* CFrame.fromAxisAngle(axe, math.clamp(-g, -0.8, 0.8))
				* CFrame.Angles(c.rx * w * 1.1, c.ry * w * 0.9, c.rz * w * 1.1)
			if c.tombe then
				cf = CFrame.new(0, -(20 + 14 * c.s) * chute * chute, -(2 + 5 * c.s) * chute)
					* cf
					* CFrame.Angles(-5 * chute * c.s, 0, 4 * chute * c.rx)
			end
			local epais = partsMorceaux[i * 2 - 1].Size.Y
			dessus = cf * CFrame.new(0, -epais / 2, 0)
			terre = cf * CFrame.new(0, -0.99, 0)
		end
		n += 1
		parts[n], places[n] = partsMorceaux[i * 2 - 1], repere * dessus
		if c.terre then
			n += 1
			parts[n], places[n] = partsMorceaux[i * 2], repere * terre
		end
	end

	-- Roches : arrachées à l'écrasement, elles retombent autour ; au décollage, elles jaillissent
	for rang, p in roches do
		local i = numeros[rang]
		local cf = CACHE
		if brise then
			local s, angle = alea(i + 40), i * 2.4 + 0.3
			local r0 = 4.6 + alea(i) * 3.6
			local cosA, sinA = math.cos(angle), math.sin(angle)
			local h = t - ECRASEMENT
			if t < DECOLLAGE then
				local y = math.max(0.3 + s * 0.3 + hauteur(r0, s, t, 1) * 0.6, 0.2 + (8 + s * 7) * h - 24 * h * h)
				local r = r0 * melange(0.62, 1, pente(0, 0.35, h))
				local tour = if y > 1.4 then h * 8 else 0
				cf = CFrame.new(cosA * r, y, sinA * r) * CFrame.Angles(i + tour, i * 2, i)
			else
				local q = t - DECOLLAGE
				local r = r0 + (5 + s * 13) * q
				local haute = i % 3 == 0
				local elan = if haute then 44 + s * 22 else 16 + alea(i + 7) * 16
				local y = 0.8 + elan * q - (if haute then 32 else 26) * q * q
				local z = sinA * r - (if haute then 14 * q else 0)
				if z > -4 then
					y = math.max(y, 0.3) -- devant, elles tombent de la falaise
				end
				cf = CFrame.new(cosA * r, y, z) * CFrame.Angles(i + q * 8, i * 2 + q * 5, i)
			end
		end
		n += 1
		parts[n], places[n] = p, repere * cf
	end
	workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
end

-- Fissures : amorcées autour des pieds par le rebond, puis longues autour du cratère
local function poserFissures(t: number)
	local avant = t < ECRASEMENT
	local ouverture = if avant then pente(0.4, 0.6, t) else 0.3 + 0.7 * pente(ECRASEMENT, ECRASEMENT + 0.16, t)
	local n = 0
	for i = 1, 9 do
		local angle = i / 9 * 2 * math.pi + alea(i) * 0.35
		local r = if avant then 1.2 else 5.6
		local pas = (if avant then 3.2 else 4 + alea(i + 3) * 4) / 4
		for j = 0, 3 do
			n += 1
			local p = fissures[n]
			local e = math.clamp(ouverture * 4 - j, 0, 1)
			local angle2 = angle + (alea(i * 7 + j) - 0.5) * 0.34
			local r2 = r + pas * e
			local a = Vector3.new(math.cos(angle) * r, 0, math.sin(angle) * r)
			local b = Vector3.new(math.cos(angle2) * r2, 0, math.sin(angle2) * r2)
			local milieu = (a + b) / 2
			-- pas au-delà du bord de la falaise
			if e <= 0 or math.min(a.Z, b.Z) < -4.8 or t >= DECOLLAGE then
				p.CFrame = repere * CACHE
			else
				p.Size = Vector3.new((if avant then 0.2 else 0.32) * (1 - j * 0.22), 0.06, (b - a).Magnitude + 0.12)
				local h = Vector3.yAxis * (hauteur((r + r2) / 2, 0, t, 0.6) + 0.07)
				p.CFrame = repere * CFrame.lookAt(milieu + h, b + h)
			end
			angle, r = angle2, r2
		end
	end
end

local function poserAir(t: number)
	-- Poussière aspirée vers le cratère pendant la tension, en traits fins au ras du sol
	for i, a in aspirations do
		local k = (t - ECRASEMENT - 0.2 - alea(i) * 0.26) / 0.24
		local actif = k > 0 and k < 1 and t < DECOLLAGE
		if actif then
			local angle = i * 2.4 + k * 0.5
			local r = melange(11, 2, k * k)
			local p = Vector3.new(
				math.cos(angle) * r,
				0.6 + hauteur(r, 0, t, 0.3) + 0.4 * math.sin(math.pi * k),
				math.sin(angle) * r
			)
			a.a0.Position = p + Vector3.yAxis * 0.12
			a.a1.Position = p - Vector3.yAxis * 0.12
		end
		a.trail.Enabled = actif
	end
	-- Filets d'air qui filent vers le haut au décollage
	local k = (t - DECOLLAGE) / 0.5
	for i, p in filets do
		local angle = i / 9 * 2 * math.pi
		if k >= 0 and k < 1 and versCamera(angle, 0.9) < 0.3 then
			local r = 1.9 + k * 1.5
			local y = 4.5 + k * 24
			p.CFrame = repere
				* CFrame.new(math.cos(angle) * r, y, math.sin(angle) * r - k * 8)
				* CFrame.Angles(-0.2, 0, 0)
			p.Transparency = 0.15 + 0.85 * k * k
		elseif p.Transparency < 1 then
			p.Transparency = 1
		end
	end
end

local function poussiere(teinte: Color3, nombre: number, taille: number, cacherCamera: boolean)
	for _, c in couronne do
		local e = c.emetteur
		e.Color = ColorSequence.new(teinte)
		e.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, taille * 0.4),
			NumberSequenceKeypoint.new(0.3, taille),
			NumberSequenceKeypoint.new(1, taille * 1.5),
		})
		if not (cacherCamera and versCamera(c.angle, 0.85) > 0.35) then
			e:Emit(nombre)
		end
	end
end

-- Avance les effets au temps t (à chaque image)
function EffetsSaut.maj(t: number)
	if not installe or etape == 3 then
		return
	end
	if etape == 0 and t >= ECRASEMENT then
		etape = 1
		poussiere(POUSSIERE, 3, 1.7, true)
	end
	if etape == 1 and t >= DECOLLAGE then
		etape = 2
		poussiere(BLANC, 3, 2, false)
		colonne:Emit(18)
	end
	poserDalles(t)
	poserFissures(t)
	poserAir(t)
	if t > DECOLLAGE + FIN_EFFETS then
		etape = 3
	end
end

-- Vitesse du temps des particules (ralenti du décollage)
function EffetsSaut.vitesse(v: number)
	for _, c in couronne do
		c.emetteur.TimeScale = v
	end
	if colonne then
		colonne.TimeScale = v
	end
end

-- Sol percé ---------------------------------------------------------------------------------------------------------

local function cacher(objet: any, propriete: string, valeur: any)
	table.insert(caches, { objet = objet, propriete = propriete, avant = objet[propriete] } :: any)
	objet[propriete] = valeur
end

-- Copie d'un sol réduite à ce rectangle (x0 à x1, z0 à z1) et à cette hauteur, damier aligné sur l'original : ses
-- textures partent du coin +X +Z de la Part
local function copier(sol: BasePart, x0: number, x1: number, z0: number, z1: number, haut: number, parent: Instance)
	if x1 - x0 < 0.05 or z1 - z0 < 0.05 then
		return
	end
	local bas = sol.Position.Y - sol.Size.Y / 2
	local c = sol:Clone()
	for _, tag in c:GetTags() do
		c:RemoveTag(tag)
	end
	c.CanCollide, c.CanQuery, c.CanTouch = false, false, false
	c.Size = Vector3.new(x1 - x0, haut - bas, z1 - z0)
	c.CFrame = CFrame.new((x0 + x1) / 2, (haut + bas) / 2, (z0 + z1) / 2)
	local dx = sol.Position.X + sol.Size.X / 2 - x1
	local dz = sol.Position.Z + sol.Size.Z / 2 - z1
	for _, tx in c:GetChildren() do
		if tx:IsA("Texture") then
			tx.OffsetStudsU += dx % tx.StudsPerTileU
			tx.OffsetStudsV += dz % tx.StudsPerTileV
		end
	end
	c.Parent = parent
	table.insert(copies, c)
end

-- Couleur du sol en ce point : damier ou couleur de la Part ; et sa texture de studs
local function couleurEn(sol: BasePart, x: number, z: number): Color3
	local damier = sol:FindFirstChild("Damier")
	if damier and damier:IsA("Texture") then
		local case = damier.StudsPerTileU / 2
		local i = math.floor((sol.Position.X + sol.Size.X / 2 - x) / case)
		local j = math.floor((sol.Position.Z + sol.Size.Z / 2 - z) / case)
		if (i + j) % 2 == 0 then
			return damier.Color3
		end
	end
	return sol.Color
end

local function habiller(p: BasePart, sols: { BasePart }, x: number, z: number)
	for _, sol in sols do
		if math.abs(x - sol.Position.X) <= sol.Size.X / 2 and math.abs(z - sol.Position.Z) <= sol.Size.Z / 2 then
			p.Color = couleurEn(sol, x, z)
			local studs = sol:FindFirstChild("Studs")
			if studs and not p:FindFirstChild("Studs") then
				local s = studs:Clone()
				s.Parent = p
			end
			return
		end
	end
end

-- Prépare le sol autour du joueur, qui se tient au milieu de l'aire de saut. Sans effet si le sol n'est pas celui
-- attendu (Parts droites) : le saut se joue alors sans sol brisé.
function EffetsSaut.installer(pieds: Vector3, aire: BasePart)
	EffetsSaut.ranger()
	local avant = aire.Position.X + aire.Size.X / 2 - pieds.X
	local x0, x1 = pieds.X - ARRIERE, pieds.X + avant
	local z0, z1 = pieds.Z - COLONNES * DALLE, pieds.Z + COLONNES * DALLE

	-- Parts du sol qui touchent le trou : larges, visibles, dessus au niveau des pieds (ou juste sous l'aire)
	local params = OverlapParams.new()
	params.MaxParts = 200
	local boite = workspace:GetPartBoundsInBox(
		CFrame.new((x0 + x1) / 2, pieds.Y - 1.5, (z0 + z1) / 2),
		Vector3.new(x1 - x0 - 0.2, 2.8, z1 - z0 - 0.2),
		params
	)
	local sols, dessus = {}, {}
	for _, p in boite do
		if p:IsA("Part") and p.Anchored and p.Transparency < 1 and p.Size.X >= 8 and p.Size.Z >= 8 then
			local haut = p.Position.Y + p.Size.Y / 2
			if math.abs(haut - pieds.Y) < 1.6 then
				if p.CFrame.RightVector:Dot(Vector3.xAxis) < 0.9999 or p.CFrame.UpVector.Y < 0.9999 then
					return
				end
				table.insert(sols, p)
				if math.abs(haut - pieds.Y) < 0.3 then
					table.insert(dessus, p)
				end
			end
		end
	end
	if #dessus == 0 then
		return
	end

	repere = CFrame.lookAlong(pieds, AVANT)
	local d = dossier
	if not d then
		d = construire(avant)
		dossier = d
	end
	-- Avant de cacher le vrai sol : les dalles en copient les textures
	for i, info in dalles do
		local w = repere * Vector3.new(info.x, 0, info.z)
		habiller(partsDalles[i], dessus, w.X, w.Z)
	end
	for i, info in morceaux do
		local w = repere * Vector3.new(info.x, 0, info.z)
		habiller(partsMorceaux[i * 2 - 1], dessus, w.X, w.Z)
	end
	local fond = pieds.Y + FOND
	for _, sol in sols do
		local sx0, sx1 = sol.Position.X - sol.Size.X / 2, sol.Position.X + sol.Size.X / 2
		local sz0, sz1 = sol.Position.Z - sol.Size.Z / 2, sol.Position.Z + sol.Size.Z / 2
		local haut, bas = sol.Position.Y + sol.Size.Y / 2, sol.Position.Y - sol.Size.Y / 2
		local tx0, tx1, tz0, tz1 = math.max(sx0, x0), math.min(sx1, x1), math.max(sz0, z0), math.min(sz1, z1)
		copier(sol, sx0, tx0, sz0, sz1, haut, d)
		copier(sol, tx1, sx1, sz0, sz1, haut, d)
		copier(sol, tx0, tx1, sz0, tz0, haut, d)
		copier(sol, tx0, tx1, tz1, sz1, haut, d)
		if bas < fond - 0.1 then
			copier(sol, tx0, tx1, tz0, tz1, fond, d)
		end
		cacher(sol, "Transparency", 1)
		for _, tx in sol:GetChildren() do
			if tx:IsA("Texture") then
				cacher(tx, "Transparency", 1)
			end
		end
	end
	-- Fond de terre, et lèvre de terre sous les dalles du bord de la falaise
	local terre = piece("Fond", Vector3.new(x1 - x0, 0.1, z1 - z0), TERRE[2], false)
	terre.CFrame = CFrame.new((x0 + x1) / 2, fond, (z0 + z1) / 2)
	terre.Parent = d
	table.insert(copies, terre)
	local levre = piece("Levre", Vector3.new(0.6, -FOND - EPAISSEUR, z1 - z0), TERRE[1], false)
	levre.CFrame = CFrame.new(x1 - 0.31, fond + levre.Size.Y / 2, (z0 + z1) / 2)
	levre.Parent = d
	table.insert(copies, levre)
	-- La bande blanche de la ligne de départ, entre la caméra et le décor, voilerait toute la scène
	local spawnMap = aire.Parent
	local ligne = spawnMap and spawnMap:FindFirstChild("LigneDepart")
	if ligne then
		for _, g in ligne:GetDescendants() do
			if g:IsA("SurfaceGui") or g:IsA("Light") then
				cacher(g, "Enabled", false)
			end
		end
	end

	local support = d:FindFirstChild("Support") :: BasePart
	support.CFrame = repere
	installe = true
	etape = 0
	EffetsSaut.vitesse(1)
	poserDalles(0)
	poserFissures(0)
	poserAir(0)
	d.Parent = workspace
end

-- Construit et habille les pièces d'avance, pendant que le jeu se charge : l'entrée sur l'aire ne saccade pas
function EffetsSaut.preparer(aire: BasePart)
	if not dossier then
		EffetsSaut.installer(aire.Position + Vector3.yAxis * (aire.Size.Y / 2), aire)
		EffetsSaut.ranger() -- dans la même image : rien ne se voit
	end
end

-- Rend le vrai sol et retire tout
function EffetsSaut.ranger()
	for i = #caches, 1, -1 do
		local c = caches[i] :: any
		c.objet[c.propriete] = c.avant
	end
	table.clear(caches)
	for _, c in copies do
		c:Destroy()
	end
	table.clear(copies)
	if dossier then
		dossier.Parent = nil
	end
	installe = false
end

-- Caméra -----------------------------------------------------------------------------------------------------------

-- Plan de la charge et du décollage, d'un seul tenant : passe en douceur par les points de Config/Camera.SAUT_RAIL.
-- Renvoie position, point regardé, part du déplacement du joueur suivie par l'une et l'autre, champ et roulis (degrés).
function EffetsSaut.rail(t: number): (Vector3, Vector3, number, number, number, number)
	local cles = CameraConfig.SAUT_RAIL
	local i = 1
	while i < #cles - 1 and t > cles[i + 1][1] do
		i += 1
	end
	local a, b = cles[i], cles[i + 1]
	local z, n = cles[i - 1], cles[i + 2]
	local h = b[1] - a[1]
	local u = math.clamp((t - a[1]) / h, 0, 1)
	local u2, u3 = u * u, u * u * u
	local v = {}
	for k = 2, 11 do
		-- pente en chaque point, bornée pour ne jamais dépasser les points (interpolation cubique monotone)
		local moyenne = (b[k] - a[k]) / h
		local function borner(p: number): number
			return if p * moyenne <= 0 then 0 else math.sign(moyenne) * math.min(math.abs(p), 3 * math.abs(moyenne))
		end
		local m0 = if z then borner((b[k] - z[k]) / (b[1] - z[1])) else 0
		local m1 = if n then borner((n[k] - a[k]) / (n[1] - a[1])) else 0
		v[k] = (2 * u3 - 3 * u2 + 1) * a[k] + (u3 - 2 * u2 + u) * h * m0 + (3 * u2 - 2 * u3) * b[k] + (u3 - u2) * h * m1
	end
	return Vector3.new(v[2], v[3], v[4]), Vector3.new(v[5], v[6], v[7]), v[8], v[9], v[10], v[11]
end

return EffetsSaut
