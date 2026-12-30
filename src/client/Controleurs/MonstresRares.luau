-- Monstres légendaires du vol (H-058, idée de Mathieu) : une fois sur 100 000 000 sauts (Config/MonstresRares, tiré
-- par le service Saut et reçu avec SautDepart), un monstre géant en cubes surgit autour du joueur pendant son vol :
--   VerDesSables   : jaillit du couloir, passe en arc par-dessus le joueur, gueule ouverte, et replonge ;
--   TitanDeLave    : se lève derrière le mur, ses yeux s'allument, il suit le joueur du regard puis frappe la corniche ;
--   SerpentCeleste : monte du vide, s'enroule autour du joueur, rugit face à la caméra et file vers les étoiles.
-- Tout est local et suit le joueur (il avance de 300 studs par seconde) : le monstre court avec lui. Scène : bandes
-- noires, nom en très grand, compteur jusqu'à « 1 CHANCE SUR 100 000 000 », plan large (la caméra du vol est reprise
-- par-dessus, puis rendue), secousses, flash, rugissement. Rien n'est touché au contrôleur Saut.
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local MR = require(Config:WaitForChild("MonstresRares"))
local SautConfig = require(Config:WaitForChild("Saut"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Map = require(Shared:WaitForChild("Util"):WaitForChild("Map"))
local Cinema = require(script.Parent:WaitForChild("CinemaSaut"))
local Style = require(script.Parent.Parent:WaitForChild("Style"))

local player = Players.LocalPlayer

local MonstresRares = {}

local HAUT = Vector3.yAxis
local BLANC = Color3.new(1, 1, 1)
local NOIR = Color3.new(0, 0, 0)
local LISSE, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon
local CARRE = "rbxasset://textures/particles/SquareParticle.png"
local FUMEE = "rbxasset://textures/particles/smoke_main.dds"
local ETOILE = "rbxasset://textures/particles/sparkles_main.dds"

local enCours = false

-- Outils -----------------------------------------------------------------------------------------------------------

local function lisse(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- Part de 0 à 1 entre a et b
local function entre(s: number, a: number, b: number): number
	return math.clamp((s - a) / (b - a), 0, 1)
end

local function tween(objet: Instance, duree: number, props, style: Enum.EasingStyle?, sens: Enum.EasingDirection?)
	local t = TweenService:Create(
		objet,
		TweenInfo.new(duree, style or Enum.EasingStyle.Quad, sens or Enum.EasingDirection.Out),
		props
	)
	t:Play()
	return t
end

local function bloc(parent: Instance, taille: Vector3, couleur: Color3, matiere: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Size = taille
	p.Color = couleur
	p.Material = matiere or LISSE
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function emetteur(parent: Instance, props: { [string]: any }): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Rate = 0
	e.LightInfluence = 0
	for k, v in props do
		(e :: any)[k] = v
	end
	e.Parent = parent
	return e
end

local function son(nom: string, volume: number, vitesse: number?)
	local id = MR.SONS[nom]
	if not id then
		return
	end
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = volume
	s.PlaybackSpeed = vitesse or 1
	s.Parent = SoundService
	s:Play()
	Debris:AddItem(s, 10)
end

-- Sol sous un point (le couloir descend par marches) ; ignore le joueur et le monstre
local function solSous(point: Vector3, ignorer: { Instance }): number?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignorer
	params.RespectCanCollide = true
	local r = workspace:Raycast(point + HAUT * 5, -HAUT * 400, params)
	return r and r.Position.Y
end

-- Écran de cinéma -------------------------------------------------------------------------------------------------

type Ecran = { gui: ScreenGui, fin: () -> () }

local function ecran(monstre: string): Ecran
	local infos = MR.MONSTRES[monstre]
	local gui = Instance.new("ScreenGui")
	gui.Name = "MonstreRare"
	gui.IgnoreGuiInset = true
	gui.ScreenInsets = Enum.ScreenInsets.None
	gui.DisplayOrder = 120
	gui.ResetOnSpawn = false
	gui.Parent = player:WaitForChild("PlayerGui")

	-- Bandes noires du cinéma
	local bandes = {}
	for i, ancre in { 0, 1 } do
		local b = Instance.new("Frame")
		b.BackgroundColor3 = NOIR
		b.BorderSizePixel = 0
		b.AnchorPoint = Vector2.new(0, ancre)
		b.Position = UDim2.fromScale(0, ancre)
		b.Size = UDim2.fromScale(1, 0)
		b.Parent = gui
		bandes[i] = b
		tween(b, 0.35, { Size = UDim2.fromScale(1, 0.12) }, Enum.EasingStyle.Quart)
	end

	-- Halo de la couleur du monstre au bord de l'écran
	local halo = Instance.new("Frame")
	halo.Size = UDim2.fromScale(1, 1)
	halo.BackgroundColor3 = infos.couleur
	halo.BackgroundTransparency = 1
	halo.BorderSizePixel = 0
	halo.Parent = gui
	local degrade = Instance.new("UIGradient")
	degrade.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(0.25, 1),
		NumberSequenceKeypoint.new(0.75, 1),
		NumberSequenceKeypoint.new(1, 0.2),
	})
	degrade.Parent = halo
	halo.BackgroundTransparency = 0.2
	tween(halo, 1.2, { BackgroundTransparency = 0.75 })

	local function etiquette(taille: number, y: number, couleur: Color3): TextLabel
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.AnchorPoint = Vector2.new(0.5, 0.5)
		t.Position = UDim2.fromScale(0.5, y)
		t.Size = UDim2.new(1, 0, 0, taille * 1.3)
		t.FontFace = Style.POLICE
		t.TextSize = taille
		t.TextColor3 = couleur
		t.TextTransparency = 1
		t.Parent = gui
		local trait = Instance.new("UIStroke")
		trait.Thickness = math.max(2, taille / 14)
		trait.Color = NOIR
		trait.Transparency = 1
		trait.Parent = t
		return t
	end

	local alerte = etiquette(26, 0.2, Style.OR)
	alerte.Text = "⚠  MONSTRE LÉGENDAIRE  ⚠"
	local nom = etiquette(74, 0.29, BLANC)
	nom.Text = infos.nom
	local echelle = Instance.new("UIScale")
	echelle.Scale = 3
	echelle.Parent = nom
	local couleurNom = Instance.new("UIGradient")
	couleurNom.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, BLANC),
		ColorSequenceKeypoint.new(0.5, infos.couleur),
		ColorSequenceKeypoint.new(1, infos.couleur:Lerp(NOIR, 0.35)),
	})
	couleurNom.Rotation = 90
	couleurNom.Parent = nom
	local chance = etiquette(30, 0.37, BLANC)
	chance.Text = "1 CHANCE SUR 1"

	local vivant = true
	local function montrer(t: TextLabel, duree: number)
		tween(t, duree, { TextTransparency = 0 })
		tween(t:FindFirstChildOfClass("UIStroke") :: UIStroke, duree, { Transparency = 0 })
	end
	task.spawn(function()
		montrer(alerte, 0.15)
		-- l'alerte clignote
		task.spawn(function()
			for i = 1, 10 do
				if not vivant then
					return
				end
				alerte.TextColor3 = if i % 2 == 0 then Style.OR else Color3.fromHex("#FF3B30")
				task.wait(0.12)
			end
		end)
		task.wait(0.15)
		montrer(nom, 0.12)
		tween(echelle, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
		task.wait(0.3)
		montrer(chance, 0.1)
		-- compteur qui s'emballe jusqu'à 100 000 000
		local debut = os.clock()
		while vivant and os.clock() - debut < 0.9 do
			local q = (os.clock() - debut) / 0.9
			local n = math.floor(10 ^ (q * 8))
			local brut = tostring(n)
			chance.Text = "1 CHANCE SUR " .. brut:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
			task.wait()
		end
		if vivant then
			chance.Text = "1 CHANCE SUR 100 000 000"
			chance.TextColor3 = Style.OR
			tween(chance, 0.25, { TextSize = 38 }, Enum.EasingStyle.Back)
		end
		-- puis le titre se range dans la bande noire du haut : il ne cache plus le monstre
		task.wait(0.7)
		if vivant then
			tween(alerte, 0.3, { TextTransparency = 1 })
			tween(alerte:FindFirstChildOfClass("UIStroke") :: UIStroke, 0.3, { Transparency = 1 })
			tween(nom, 0.45, { Position = UDim2.fromScale(0.5, 0.045) }, Enum.EasingStyle.Quart)
			tween(echelle, 0.45, { Scale = 0.5 }, Enum.EasingStyle.Quart)
			tween(chance, 0.45, { Position = UDim2.fromScale(0.5, 0.095), TextSize = 20 }, Enum.EasingStyle.Quart)
		end
	end)

	local function fin()
		vivant = false
		for _, t in { alerte, nom, chance } do
			tween(t, 0.4, { TextTransparency = 1 })
			tween(t:FindFirstChildOfClass("UIStroke") :: UIStroke, 0.4, { Transparency = 1 })
		end
		tween(halo, 0.4, { BackgroundTransparency = 1 })
		for _, b in bandes do
			tween(b, 0.45, { Size = UDim2.fromScale(1, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
		end
		Debris:AddItem(gui, 0.6)
	end
	return { gui = gui, fin = fin }
end

-- Contexte commun d'une scène : le joueur, le centre du couloir, le sol sous le joueur (lissé)
type Scene = {
	dossier: Folder,
	hrp: BasePart,
	zCentre: number,
	sol: number,
	duree: number,
}

-- Un monstre se bâtit pour une scène et renvoie sa mise à jour : maj(s, dt) le place (s de 0 à 1) et renvoie le plan
-- de caméra voulu (position, visée)

-- Ver des sables ---------------------------------------------------------------------------------------------------

local SABLE = Color3.fromHex("#D9A55B")
local SABLE_FONCE = Color3.fromHex("#8C5E2E")
local CHAIR = Color3.fromHex("#B3262E")

local function verDesSables(scene: Scene)
	local d = scene.dossier
	local N = 24
	local segments = {}
	for i = 1, N do
		local t = 23 - 12 * (i - 1) / (N - 1)
		local corps = bloc(d, Vector3.new(t, t, t * 0.9), if i % 2 == 0 then SABLE else SABLE:Lerp(SABLE_FONCE, 0.25))
		local anneau = bloc(d, Vector3.new(t * 1.08, t * 1.08, t * 0.22), SABLE_FONCE)
		local pique = bloc(d, Vector3.new(t * 0.25, t * 0.45, t * 0.25), SABLE_FONCE:Lerp(NOIR, 0.3))
		segments[i] = { corps = corps, anneau = anneau, pique = pique, taille = t }
	end
	-- Gueule : quatre mâchoires autour d'un gosier rouge, des crocs blancs
	local tete = segments[1]
	local gosier = bloc(d, Vector3.new(tete.taille * 0.7, tete.taille * 0.7, 1), CHAIR, NEON)
	local machoires = {}
	for k = 0, 3 do
		local m = bloc(d, Vector3.new(tete.taille * 0.95, 1.6, tete.taille * 0.7), SABLE_FONCE)
		local crocs = {}
		for c = -1, 1 do
			crocs[c + 2] = bloc(d, Vector3.new(1.7, 3.6, 1.7), Color3.fromHex("#FFF6E0"))
		end
		machoires[k + 1] = { m = m, angle = k * math.pi / 2, crocs = crocs }
	end
	-- Gerbes de sable au point d'entrée et de sortie (elles suivent le joueur avec le monstre)
	local entree = bloc(d, Vector3.new(30, 1, 30), BLANC)
	entree.Transparency = 1
	local sortie = entree:Clone()
	sortie.Parent = d
	local sables = {}
	for _, p in { entree, sortie } do
		table.insert(
			sables,
			emetteur(p, {
				Texture = CARRE,
				Color = ColorSequence.new(SABLE, SABLE_FONCE),
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2.2, 1), NumberSequenceKeypoint.new(1, 0) }),
				Lifetime = NumberRange.new(1, 1.8),
				Speed = NumberRange.new(40, 85),
				SpreadAngle = Vector2.new(35, 35),
				Acceleration = Vector3.new(0, -70, 0),
				Rotation = NumberRange.new(0, 360),
				RotSpeed = NumberRange.new(-200, 200),
				LockedToPart = true,
				LightInfluence = 1,
			})
		)
		table.insert(
			sables,
			emetteur(p, {
				Texture = FUMEE,
				Color = ColorSequence.new(SABLE:Lerp(BLANC, 0.3)),
				Transparency = NumberSequence.new(0.2, 1),
				Size = NumberSequence.new(10, 30),
				Lifetime = NumberRange.new(1.2, 2),
				Speed = NumberRange.new(15, 30),
				SpreadAngle = Vector2.new(70, 70),
				Drag = 2,
				LockedToPart = true,
				LightInfluence = 1,
			})
		)
	end

	local ouvert, sorti, replonge = false, false, false
	local apex = 0
	local function chemin(u: number, base: Vector3): Vector3
		local z = scene.zCentre + (-32 + 64 * u)
		local y = scene.sol - 28 + (apex + 28) * math.sin(math.pi * math.clamp(u, -0.2, 1.2))
		return Vector3.new(base.X + 48 + 18 * u, y, z)
	end
	return function(s: number, _dt: number): (Vector3, Vector3)
		local base = scene.hrp.Position
		apex = math.max(base.Y - scene.sol + 38, 50)
		-- jaillit vite, reste au sommet gueule grande ouverte, puis plonge (la queue sort de terre à la fin)
		local uTete = if s < 0.15
			then -0.05 + 0.4 * s / 0.15
			elseif s < 0.55 then 0.35 + 0.25 * (s - 0.15) / 0.4
			else 0.6 + 1.25 * ((s - 0.55) / 0.45) ^ 1.3
		local du = 0.034
		for i, seg in segments do
			local u = uTete - (i - 1) * du
			local p = chemin(u, base)
			local devant = chemin(u + 0.01, base)
			local cf = CFrame.lookAt(p, devant + (devant - p).Unit * 0.001)
			local visible = u > -0.05 and u < 1.05
			local tr = if visible then 0 else 1
			seg.corps.CFrame = cf
			seg.anneau.CFrame = cf * CFrame.new(0, 0, seg.taille * 0.3)
			seg.pique.CFrame = cf * CFrame.new(0, seg.taille * 0.6, 0) * CFrame.Angles(math.rad(-25), 0, 0)
			seg.corps.Transparency, seg.anneau.Transparency, seg.pique.Transparency = tr, tr, tr
		end
		-- gueule : s'ouvre en montant, grande ouverte au sommet
		local ouverture = math.rad(8 + 62 * math.sin(math.pi * entre(s, 0.12, 0.62)))
		local cfTete = tete.corps.CFrame
		local avant = cfTete * CFrame.new(0, 0, -tete.taille * 0.45)
		gosier.CFrame = avant
		gosier.Transparency = tete.corps.Transparency
		for _, m in machoires do
			local pivot = avant * CFrame.Angles(0, 0, m.angle) * CFrame.new(0, tete.taille * 0.42, 0)
			local cf = pivot * CFrame.Angles(ouverture, 0, 0) * CFrame.new(0, 0, -tete.taille * 0.35)
			m.m.CFrame = cf
			m.m.Transparency = tete.corps.Transparency
			for c, croc in m.crocs do
				croc.CFrame = cf * CFrame.new((c - 2) * tete.taille * 0.28, -2.2, -tete.taille * 0.25)
				croc.Transparency = tete.corps.Transparency
			end
		end
		entree.CFrame = CFrame.new(chemin(0, base).X, scene.sol, scene.zCentre - 32)
		sortie.CFrame = CFrame.new(chemin(1, base).X, scene.sol, scene.zCentre + 32)
		-- temps forts
		local sousSol = uTete > 0 and uTete - (N - 1) * du < 0
		sables[1].Rate, sables[2].Rate = if sousSol then 260 else 0, if sousSol then 30 else 0
		local plonge = uTete > 1 and uTete - (N - 1) * du < 1
		sables[3].Rate, sables[4].Rate = if plonge then 260 else 0, if plonge then 30 else 0
		if not sorti and uTete > 0 then
			sorti = true
			son("Raclement", 2, 0.6)
			son("Impact", 2, 0.5)
			Cinema.secousse(1)
			Cinema.flou(14, 0.4)
			Cinema.eclats(Vector3.new(entree.Position.X, scene.sol, entree.Position.Z), 25, 70, { SABLE, SABLE_FONCE })
		end
		if not ouvert and s > 0.25 then
			ouvert = true
			son("Rugissement", 3, 0.7)
			son("Grondement", 2, 0.6)
			Cinema.secousse(0.8)
			Cinema.flash(0.5, 0.4, SABLE)
		end
		if not replonge and uTete > 1 then
			replonge = true
			son("Raclement", 2, 0.5)
			Cinema.secousse(0.7)
		end
		Cinema.secousse(0.02) -- la terre tremble tout du long
		local tetePos = chemin(math.clamp(uTete, 0, 1), base)
		local cam = base + Vector3.new(-36, 6, -10)
		local vise = base:Lerp(tetePos, 0.55) + HAUT * 4
		return cam, vise
	end
end

-- Titan de lave -----------------------------------------------------------------------------------------------------

local BASALTE = Color3.fromHex("#2B2422")
local BASALTE_CLAIR = Color3.fromHex("#4A3B35")
local LAVE = Color3.fromHex("#FF5A1F")
local LAVE_CLAIRE = Color3.fromHex("#FFC21A")

local function titanDeLave(scene: Scene)
	local d = scene.dossier
	-- Corps bâti autour de son bassin (0, 0, 0), face vers -Z
	local membres: { { p: Part, o: CFrame, os: string } } = {}
	local function partie(os: string, taille: Vector3, o: CFrame, couleur: Color3, matiere: Enum.Material?): Part
		local p = bloc(d, taille, couleur, matiere)
		table.insert(membres, { p = p, o = o, os = os })
		return p
	end
	-- jambes et bassin
	for _, x in { -11, 11 } do
		partie("bassin", Vector3.new(15, 44, 15), CFrame.new(x, -26, 0), BASALTE)
		partie("bassin", Vector3.new(3, 30, 1), CFrame.new(x + 2, -24, -7.6), LAVE, NEON)
		partie("bassin", Vector3.new(18, 8, 20), CFrame.new(x, -46, -2), BASALTE_CLAIR)
	end
	partie("bassin", Vector3.new(36, 10, 20), CFrame.new(0, 0, 0), BASALTE_CLAIR)
	-- buste
	local torse = partie("buste", Vector3.new(44, 38, 24), CFrame.new(0, 22, 0), BASALTE)
	partie("buste", Vector3.new(6, 26, 1), CFrame.new(-6, 22, -12.2) * CFrame.Angles(0, 0, 0.35), LAVE, NEON)
	partie("buste", Vector3.new(4, 18, 1), CFrame.new(9, 26, -12.2) * CFrame.Angles(0, 0, -0.5), LAVE, NEON)
	partie(
		"buste",
		Vector3.new(14, 14, 1),
		CFrame.new(0, 26, -12.3) * CFrame.Angles(0, 0, math.rad(45)),
		LAVE_CLAIRE,
		NEON
	)
	for _, x in { -1, 1 } do
		partie("buste", Vector3.new(18, 16, 22), CFrame.new(x * 29, 36, 0), BASALTE_CLAIR)
		partie("buste", Vector3.new(6, 14, 6), CFrame.new(x * 29, 48, 2) * CFrame.Angles(0, 0, x * -0.3), BASALTE)
	end
	-- tête
	partie("tete", Vector3.new(24, 22, 22), CFrame.new(0, 12, 0), BASALTE_CLAIR)
	partie("tete", Vector3.new(26, 6, 10), CFrame.new(0, 3, -7), BASALTE)
	local yeux = {
		partie("tete", Vector3.new(6, 3, 1), CFrame.new(-6, 14, -11.2), LAVE_CLAIRE, NEON),
		partie("tete", Vector3.new(6, 3, 1), CFrame.new(6, 14, -11.2), LAVE_CLAIRE, NEON),
	}
	for _, y in yeux do
		y.Transparency = 1
	end
	partie("tete", Vector3.new(16, 3, 1), CFrame.new(0, 5, -12.2), LAVE, NEON)
	for _, x in { -9, 0, 9 } do
		partie("tete", Vector3.new(5, 12, 5), CFrame.new(x, 27, 0) * CFrame.Angles(0, 0, x * -0.04), BASALTE)
	end
	-- bras : depuis l'épaule
	for _, cote in { "brasG", "brasD" } do
		partie(cote, Vector3.new(13, 30, 13), CFrame.new(0, -17, 0), BASALTE)
		partie(cote, Vector3.new(15, 26, 15), CFrame.new(0, -44, 0), BASALTE_CLAIR)
		partie(cote, Vector3.new(3, 20, 1), CFrame.new(2, -40, -7.8), LAVE, NEON)
		partie(cote, Vector3.new(20, 18, 20), CFrame.new(0, -64, 0), BASALTE)
	end
	-- lave qui coule et fumée
	emetteur(torse, {
		Texture = CARRE,
		Color = ColorSequence.new(LAVE_CLAIRE, LAVE),
		LightEmission = 1,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.6), NumberSequenceKeypoint.new(1, 0) }),
		Lifetime = NumberRange.new(1.5, 2.5),
		Speed = NumberRange.new(5, 15),
		SpreadAngle = Vector2.new(60, 60),
		Acceleration = Vector3.new(0, -60, 0),
		Rate = 70,
		LockedToPart = false,
		Shape = Enum.ParticleEmitterShape.Box,
	})
	emetteur(torse, {
		Texture = FUMEE,
		Color = ColorSequence.new(Color3.fromHex("#3A3030")),
		Transparency = NumberSequence.new(0.3, 1),
		Size = NumberSequence.new(14, 40),
		Lifetime = NumberRange.new(2, 3),
		Speed = NumberRange.new(10, 20),
		EmissionDirection = Enum.NormalId.Top,
		Rate = 12,
		LightInfluence = 1,
	})

	-- Mur de droite devant le joueur : distance au centre du couloir et hauteur (de 50 à 110 studs selon les zones) ;
	-- le titan se tient derrière, buste et tête au-dessus
	local ignorer = { scene.hrp.Parent :: Instance, d }
	local murZ, murHaut = 60, scene.sol + 60
	local prochaineMesure = 0
	local function mesurerMur(x: number)
		for dz = 25, 160, 5 do
			local y = solSous(Vector3.new(x, scene.sol + 400, scene.zCentre + dz), ignorer)
			if y and y > scene.sol + 12 then
				return dz, y
			end
		end
		return nil, nil
	end
	local premierZ, premierHaut = mesurerMur(scene.hrp.Position.X + 38)
	murZ, murHaut = premierZ or murZ, premierHaut or murHaut

	local reveil, frappe, rugi = false, false, false
	return function(s: number, dt: number): (Vector3, Vector3)
		local base = scene.hrp.Position
		if os.clock() > prochaineMesure then
			prochaineMesure = os.clock() + 0.25
			local z, haut = mesurerMur(base.X + 38)
			if z and haut then
				murZ, murHaut = math.max(murZ, z), haut
			end
		end
		-- monte du fond, frappe, redescend
		local monte = lisse(entre(s, 0, 0.28)) - lisse(entre(s, 0.82, 1)) * 1.1
		local yBassin = murHaut + 2 - 170 * (1 - monte)
		local centre = Vector3.new(base.X + 38, yBassin, scene.zCentre + murZ + 24)
		local face = CFrame.lookAt(centre, Vector3.new(centre.X - 10, centre.Y, scene.zCentre))
		local respire = math.sin(s * 14) * 0.03
		local cfBassin = face
		local cfBuste = cfBassin * CFrame.new(0, 5, 0) * CFrame.Angles(respire - 0.25 * lisse(entre(s, 0.6, 0.7)), 0, 0)
		-- la tête suit le joueur
		local cfCou = cfBuste * CFrame.new(0, 41, 0)
		local regard = cfCou:PointToObjectSpace(base)
		local lacet = math.atan2(-regard.X, -regard.Z) * lisse(entre(s, 0.2, 0.35))
		local tangage = math.clamp(math.atan2(regard.Y, -regard.Z), -0.6, 0.6) * lisse(entre(s, 0.2, 0.35))
		local cfTete = cfCou * CFrame.Angles(tangage, lacet, 0)
		-- bras droit : se lève puis s'abat sur la corniche
		local leve = lisse(entre(s, 0.38, 0.6))
		local abat = lisse(entre(s, 0.6, 0.68))
		local angleD = 2.6 * leve - 1.3 * abat
		local angleG = 0.25 * math.sin(s * 9) + 0.3 * leve
		local cfBrasD = cfBuste * CFrame.new(-29, 34, 0) * CFrame.Angles(angleD, 0, -0.12)
		local cfBrasG = cfBuste * CFrame.new(29, 34, 0) * CFrame.Angles(angleG, 0, 0.12)
		local reperes = { bassin = cfBassin, buste = cfBuste, tete = cfTete, brasD = cfBrasD, brasG = cfBrasG }
		for _, m in membres do
			m.p.CFrame = reperes[m.os] * m.o
		end
		local poing = (cfBrasD * CFrame.new(0, -64, 0)).Position
		-- temps forts
		if not reveil and s > 0.05 then
			reveil = true
			son("Grondement", 2.5, 0.5)
			son("Raclement", 2, 0.4)
			Cinema.secousse(0.9)
		end
		if not rugi and s > 0.24 then
			rugi = true
			for _, y in yeux do
				tween(y, 0.25, { Transparency = 0 })
			end
			son("Rugissement", 3, 0.55)
			son("Feu", 1.5, 0.6)
			Cinema.flash(0.45, 0.5, LAVE)
			Cinema.secousse(1)
			Cinema.couleurs(0.1, 0.3, -0.05, 0.3)
		end
		if not frappe and s > 0.68 then
			frappe = true
			son("Impact", 3, 0.45)
			son("Impact", 2, 0.8)
			son("Feu", 2, 0.5)
			Cinema.flash(0.9, 0.6, LAVE_CLAIRE)
			Cinema.flou(18, 0.5)
			Cinema.secousse(1)
			Cinema.onde(poing, 140, 0.9, LAVE, 0.15)
			Cinema.onde(poing, 70, 0.6, LAVE_CLAIRE, 0)
			Cinema.eclats(poing, 30, 90, { LAVE, LAVE_CLAIRE, BASALTE })
			Cinema.poussiere(poing, 30, 60, Color3.fromHex("#5A4A44"))
		end
		Cinema.secousse(0.015 * dt * 60)
		local tetePos = cfTete.Position
		local cam = base + Vector3.new(-30, -4, -34)
		local vise = base:Lerp(tetePos, 0.5)
		return cam, vise
	end
end

-- Serpent céleste ---------------------------------------------------------------------------------------------------

local ECAILLE = Color3.fromHex("#F2C94C")
local ECAILLE_FONCE = Color3.fromHex("#C78A1E")
local NAGEOIRE = Color3.fromHex("#6FE3FF")

-- Courbe de Bézier quadratique
local function bezier(a: Vector3, b: Vector3, c: Vector3, t: number): Vector3
	return a:Lerp(b, t):Lerp(b:Lerp(c, t), t)
end

local function serpentCeleste(scene: Scene)
	local d = scene.dossier
	local N = 34
	local ECART = 3.4
	local segments = {}
	for i = 1, N do
		local t = 7.5 - 4 * (i - 1) / (N - 1)
		local corps = bloc(d, Vector3.new(t, t, ECART * 1.25), if i % 2 == 0 then ECAILLE else ECAILLE_FONCE)
		local ventre = bloc(d, Vector3.new(t * 0.7, 0.6, ECART * 1.1), Color3.fromHex("#FFF3C4"))
		local nageoire = if i % 3 == 0 then bloc(d, Vector3.new(0.6, t * 0.9, t * 0.9), NAGEOIRE, NEON) else nil
		segments[i] = { corps = corps, ventre = ventre, nageoire = nageoire, taille = t }
	end
	local queue = bloc(d, Vector3.new(0.6, 7, 9), NAGEOIRE, NEON)
	-- tête : museau, cornes, moustaches, yeux
	local tete = bloc(d, Vector3.new(10, 8, 12), ECAILLE)
	local museau = bloc(d, Vector3.new(8, 5, 7), ECAILLE_FONCE)
	local machoire = bloc(d, Vector3.new(7.5, 2, 9), ECAILLE_FONCE)
	local details = {}
	for _, x in { -1, 1 } do
		table.insert(details, {
			p = bloc(d, Vector3.new(1.4, 1.4, 10), BLANC),
			o = CFrame.new(x * 3.5, 5.5, 5) * CFrame.Angles(0.5, x * 0.2, 0),
		})
		table.insert(details, { p = bloc(d, Vector3.new(2, 2, 0.6), NAGEOIRE, NEON), o = CFrame.new(x * 3, 1.8, -6.1) })
		table.insert(details, {
			p = bloc(d, Vector3.new(0.5, 0.5, 14), NAGEOIRE, NEON),
			o = CFrame.new(x * 4.5, -1, -10) * CFrame.Angles(0.15, x * -0.5, 0),
		})
	end
	-- poussière d'étoiles derrière lui
	local traine = emetteur(tete, {
		Texture = ETOILE,
		Color = ColorSequence.new(NAGEOIRE, ECAILLE),
		LightEmission = 1,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2.5), NumberSequenceKeypoint.new(1, 0) }),
		Lifetime = NumberRange.new(0.8, 1.4),
		Speed = NumberRange.new(2, 6),
		SpreadAngle = Vector2.new(180, 180),
		Rate = 120,
	})

	-- historique des positions de la tête, par rapport au joueur (le corps suit ce chemin)
	local depart = Vector3.new(60, -90, 0)
	local chemin: { Vector3 } = {}
	for k = 0, 60 do
		table.insert(chemin, 1, depart - HAUT * k * ECART)
	end
	local function teteEn(s: number): Vector3
		if s < 0.25 then
			return bezier(depart, Vector3.new(55, 0, 40), Vector3.new(24, 0, 24), lisse(s / 0.25))
		elseif s < 0.62 then
			local q = (s - 0.25) / 0.37
			local phi = q * 3 * math.pi
			return Vector3.new(24 - 22 * q, 24 * math.sin(phi), 24 * math.cos(phi))
		elseif s < 0.8 then
			local q = lisse((s - 0.62) / 0.18)
			return bezier(Vector3.new(2, 0, -24), Vector3.new(26, 4, -18), Vector3.new(22, 6, 0), q)
		end
		local q = (s - 0.8) / 0.2
		return Vector3.new(22, 6, 0) + Vector3.new(20 * q, 220 * q * q, -15 * q)
	end

	local surgi, rugi, envol = false, false, false
	return function(s: number, _dt: number): (Vector3, Vector3)
		local base = scene.hrp.Position
		local rel = teteEn(s)
		if (rel - chemin[#chemin]).Magnitude > 0.2 then
			table.insert(chemin, rel)
			if #chemin > 400 then
				table.remove(chemin, 1)
			end
		end
		-- orientation de la tête : le long de sa course, sauf face à la caméra quand il rugit
		local camPos = base + Vector3.new(-34, 9, -14)
		local avant = rel - (chemin[#chemin - 1] or rel - Vector3.xAxis)
		local cible = if s > 0.66 and s < 0.82 then camPos else base + rel + avant.Unit * 10
		local cfTete = CFrame.lookAt(base + rel, cible)
		local gueule = math.rad(40) * math.sin(math.pi * entre(s, 0.66, 0.82))
		tete.CFrame = cfTete
		museau.CFrame = cfTete * CFrame.new(0, 0.5, -8.5)
		machoire.CFrame = cfTete * CFrame.new(0, -3, -3) * CFrame.Angles(gueule, 0, 0) * CFrame.new(0, 0, -5)
		for _, dt in details do
			dt.p.CFrame = cfTete * dt.o
		end
		-- corps : chaque segment à k * ECART de la tête, en remontant le chemin
		local k, acc = #chemin, 0
		local precedent = rel
		for i, seg in segments do
			local voulu = i * ECART
			while k > 1 and acc + (chemin[k] - chemin[k - 1]).Magnitude < voulu do
				acc += (chemin[k] - chemin[k - 1]).Magnitude
				k -= 1
			end
			local a, b = chemin[k], chemin[math.max(k - 1, 1)]
			local reste = voulu - acc
			local long = math.max((a - b).Magnitude, 1e-3)
			local p = a:Lerp(b, math.clamp(reste / long, 0, 1))
			local cf = CFrame.lookAt(base + p, base + precedent + (precedent - p) * 0.001)
				* CFrame.Angles(0, 0, math.sin(i * 0.5 + s * 20) * 0.15)
			seg.corps.CFrame = cf
			seg.ventre.CFrame = cf * CFrame.new(0, -seg.taille / 2, 0)
			if seg.nageoire then
				seg.nageoire.CFrame = cf * CFrame.new(0, seg.taille * 0.75, 0)
			end
			precedent = p
			if i == N then
				queue.CFrame = cf * CFrame.new(0, 0, 4)
			end
		end
		-- temps forts
		if not surgi and s > 0.12 then
			surgi = true
			son("Etincelles", 2, 0.7)
			son("Grondement", 2, 0.9)
			Cinema.flash(0.4, 0.5, NAGEOIRE)
			Cinema.secousse(0.6)
		end
		if not rugi and s > 0.68 then
			rugi = true
			son("Rugissement", 3, 1.1)
			son("Etincelles", 1.5, 1)
			Cinema.flash(0.7, 0.5, BLANC)
			Cinema.secousse(1)
			Cinema.flou(12, 0.4)
			Cinema.onde(cfTete.Position, 80, 0.8, NAGEOIRE, 0.2)
			traine:Emit(120)
		end
		if not envol and s > 0.8 then
			envol = true
			son("Impact", 2, 1.3)
			Cinema.onde(cfTete.Position, 60, 0.5, ECAILLE, 0.2)
		end
		local vise = base + Vector3.new(10, 3 + 30 * lisse(entre(s, 0.82, 1)), 0)
		return camPos, vise
	end
end

local MONSTRES: { [string]: (scene: Scene) -> (s: number, dt: number) -> (Vector3, Vector3) } = {
	VerDesSables = verDesSables,
	TitanDeLave = titanDeLave,
	SerpentCeleste = serpentCeleste,
}

-- Scène -------------------------------------------------------------------------------------------------------------

local function jouer(monstre: string, duree: number)
	local construire = MONSTRES[monstre]
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not (construire and char and hrp) or enCours then
		return
	end
	enCours = true
	local dossier = Instance.new("Folder")
	dossier.Name = "MonstreRare"
	dossier.Parent = workspace
	local aire = Map.premier("AireSaut") :: BasePart?
	local scene: Scene = {
		dossier = dossier,
		hrp = hrp,
		zCentre = if aire then aire.Position.Z else hrp.Position.Z,
		sol = solSous(hrp.Position, { char, dossier }) or hrp.Position.Y - 20,
		duree = duree,
	}
	local maj = construire(scene)
	local e = ecran(monstre)
	son("Fanfare", 0.8, 0.85)
	son("Impact", 2.5, 0.4)
	Cinema.flash(1, 0.6, MR.MONSTRES[monstre].couleur)
	Cinema.couleurs(-0.15, 0.3, -0.05, 0.3)
	Cinema.secousse(0.8)

	local cam = workspace.CurrentCamera
	local debut = os.clock()
	local fini = false
	local function arreter()
		if fini then
			return
		end
		fini = true
		RunService:UnbindFromRenderStep("MonstreRare")
		e.fin()
		Cinema.couleurs(0.3, 0.12, 0, 0.6) -- couleurs du vol
		task.delay(0.5, function()
			dossier:Destroy()
			enCours = false
		end)
	end
	-- Passe après la caméra du vol (Camera + 1) : on part de son plan et on va vers le plan large du monstre
	RunService:BindToRenderStep("MonstreRare", Enum.RenderPriority.Camera.Value + 2, function(dt: number)
		local t = os.clock() - debut
		if t >= duree or not hrp.Parent or player.Character ~= char then
			arreter()
			return
		end
		local s = t / duree
		local sol = solSous(hrp.Position, { char, dossier })
		if sol then
			scene.sol += (sol - scene.sol) * math.min(1, dt * 4)
		end
		local pos, vise = maj(s, dt)
		local w = lisse(t / MR.ENTREE_CAMERA) * lisse((duree - t) / MR.ENTREE_CAMERA)
		cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(pos, vise), w) * Cinema.secousseCF():Lerp(CFrame.identity, 1 - w)
		cam.FieldOfView += (MR.CHAMP - cam.FieldOfView) * w
	end)
end

function MonstresRares.demarrer()
	Remotes.SautDepart.OnClientEvent:Connect(
		function(arrivee: unknown, distance: unknown, _anneaux: unknown, _arrivees: unknown, monstre: unknown)
			if typeof(arrivee) ~= "Vector3" or type(distance) ~= "number" then
				return
			end
			if type(monstre) ~= "string" or not MONSTRES[monstre] then
				return
			end
			local duree = math.clamp(SautConfig.dureeVol(distance) - MR.MARGE - MR.DEBUT, MR.DUREE_MIN, MR.DUREE_MAX)
			task.delay(SautConfig.dureeCharge() + MR.DEBUT, function()
				if player:GetAttribute("EnSaut") then
					jouer(monstre, duree)
				end
			end)
		end
	)
end

return MonstresRares
