-- Promenade des animaux dans l'enclos (T-408) : chaque animal posé par le serveur (dossier « Animaux » de chaque
-- enclos, tag « Enclos ») bouge chez chaque joueur, côté client seulement. Le serveur ne déplace jamais un animal
-- après l'avoir posé : sa place sauvegardée reste le point de départ.
--   - Pause (respiration, coup d'œil de côté, parfois un cri), puis petit trajet en bonds vers un point libre du
--     sol de l'enclos (penché en avant, dandinement), parfois deux bonds de joie sur place avec un tour complet.
--   - Les animaux peuvent se traverser (les géants des dernières zones se chevauchent forcément). Un animal plus
--     grand que l'enclos se promène quand même, au milieu du sol.
--   - Gestuelle (GestesAnimaux, H-017) : pattes qui marchent en diagonale, tête qui regarde autour, renifle le sol ou
--     suit le joueur proche, queue qui ondule, ailes, oreilles, yeux, trompe… et un petit geste pendant certaines
--     pauses (s'ébrouer, s'étirer, gratter le sol, ouvrir les ailes, remuer la queue).
--   - Tailles Géant et plus : poussière et onde (Assets.Effets.Tailles) à chaque retombée.
--   - Arrivée (fin de T-408) : l'animal qu'on vient de poser (attribut Arrivee du serveur) tombe du ciel avec son ombre,
--     s'écrase dans la poussière en criant, puis fait son saut de joie.
--   - Rien ne bouge loin de la caméra (Config/Promenade.DISTANCE) ni hors de l'écran de ce joueur (MARGE_ECRAN, H-025 ;
--     il bouge toujours chez ceux qui le regardent). Les Parts sont déplacées en bloc (BulkMoveTo),
--     d'après leur place relative au pivot posé par le serveur.
--   - Enclos pleins (H-030) : déplacer les Parts est ce qui coûte. Un membre n'est donc déplacé que si son mouvement se
--     voit à l'écran (SEUIL_PIXELS), et chaque image y passe au plus BUDGET_MS : les animaux proches et ceux qui
--     attendent depuis longtemps d'abord, les autres aux images suivantes. Quand il y a trop d'animaux à l'écran, moins
--     marchent en même temps (PART_MARCHE) et les autres prolongent leur pause : ceux qui marchent restent fluides.
--   - Le serveur refait la liste de l'enclos à chaque pose, retrait ou vente : un animal qui revient à la même place
--     sauvegardée dans les MEMOIRE secondes reprend où il se promenait. `PromenadeAnimaux.position` donne la place
--     actuelle d'un animal d'après celle du serveur (effet de vente).
-- Réglages : Config/Promenade.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"):WaitForChild("Promenade"))
local Map = require(Shared:WaitForChild("Util"):WaitForChild("Map"))
local Cri = require(Shared:WaitForChild("Util"):WaitForChild("Cri"))
local Effets = require(Shared:WaitForChild("Util"):WaitForChild("Effets"))
local Gestes = require(script.Parent.Parent:WaitForChild("GestesAnimaux"))

local PromenadeAnimaux = {}

type Etat = "pause" | "marche" | "joie" | "chute"

-- Parts d'un même membre (ou du corps), déplacées ensemble
type Groupe = {
	noeud: Gestes.Noeud?,
	parts: { BasePart },
	offsets: { CFrame },
	centre: Vector3, -- milieu des Parts, dans le repère du modèle
	rayon: number,
	fait: boolean, -- déjà placé : les trois valeurs suivantes sont celles du dernier déplacement
	point: Vector3,
	devant: Vector3,
	haut: Vector3,
}

type Animal = {
	modele: Model,
	enclos: Model,
	origine: CFrame, -- pivot posé par le serveur
	cle: string,
	offsets: { [BasePart]: CFrame }, -- place de chaque Part par rapport à l'origine
	parts: { BasePart },
	groupes: { Groupe }, -- les mêmes Parts, par membre
	rig: Gestes.Rig?, -- articulations (GestesAnimaux), refaites avec la liste des Parts
	teteYaw: number,
	tetePitch: number,
	teteRoulis: number,
	teteYawCible: number,
	tetePitchCible: number,
	teteRoulisCible: number,
	yawAvant: number, -- lacet à l'image d'avant
	virage: number, -- vitesse de rotation lissée (radians/s) : la queue traîne derrière
	gesteA: number?, -- moment du geste de pause (s'ébrouer, s'étirer…)
	teteProchain: number, -- moment du prochain coup de tête (temps de l'état pause)
	sale: boolean, -- liste des Parts à refaire
	y: number, -- hauteur du sol (pivot)
	pos: Vector3, -- position au sol
	yaw: number,
	yawCible: number,
	rayon: number,
	hauteur: number,
	racine: number, -- racine de l'échelle du modèle
	etat: Etat,
	temps: number, -- temps passé dans l'état
	duree: number, -- durée de la pause ou de la joie
	coupOeil: number?, -- moment du coup d'œil pendant la pause
	cible: Vector3?,
	arret: boolean, -- trajet fini : finir le bond en cours sans avancer
	bond: number, -- phase des bonds (un entier par bond)
	elan: number, -- 0 à l'arrêt, 1 en pleine marche (penché, dandinement)
	yawJoie: number,
	phase: number, -- décalage de la respiration
	effets: { ParticleEmitter },
	impair: boolean,
	attente: number, -- temps non joué (mises à jour une image sur deux)
	chuteH: number, -- hauteur de départ de la chute (arrivée dans l'enclos)
	ombre: BasePart?, -- ombre au sol pendant la chute
	connexions: { RBXScriptConnection },
}

type Souvenir = { origine: Vector3, pos: Vector3, yaw: number, quand: number }

local animaux: { [Model]: Animal } = {}
local memoire: { [string]: Souvenir } = {}
local dernierCri: { [Model]: number } = {}

-- Déplacements de l'image en cours, envoyés en un seul bloc
local lotParts: { BasePart } = {}
local lotCFrames: { CFrame } = {}

-- Parts des animaux qui marchent ou bondissent à cette image, et le plus qu'il peut y en avoir (PART_MARCHE du budget) :
-- au-delà, les autres prolongent leur pause, pour que ceux qui marchent restent fluides
local chargeMarche, chargeMax = 0, math.huge

-- Parts qu'un animal en marche déplace par image, en moyenne : la moitié s'il n'est mis à jour qu'une image sur deux
local function chargeDe(a: Animal, oeil: Vector3): number
	return if (a.pos - oeil).Magnitude <= Config.DISTANCE_PROCHE then #a.parts else #a.parts / 2
end

local function hasard(a: number, b: number): number
	return a + math.random() * (b - a)
end

local function cleDe(enclos: Model, modele: Model, origine: CFrame): string
	local p = origine.Position
	return string.format(
		"%s|%s|%d|%d",
		tostring(enclos:GetAttribute("Numero")),
		tostring(modele:GetAttribute("Espece") or modele.Name),
		math.round(p.X * 10),
		math.round(p.Z * 10)
	)
end

-- Angle de lacet pour regarder dans la direction d (l'animal regarde vers -Z)
local function yawVers(d: Vector3): number
	return math.atan2(-d.X, -d.Z)
end

local function ecartAngle(a: number, b: number): number
	return (b - a + math.pi) % (2 * math.pi) - math.pi
end

---------------------------------------------------------------- Inscription

local function ajouterPart(a: Animal, p: Instance)
	if p:IsA("BasePart") and not a.offsets[p] then
		a.offsets[p] = a.origine:ToObjectSpace(p.CFrame)
		a.sale = true
	end
end

local function refaireListe(a: Animal)
	table.clear(a.parts)
	for p in a.offsets do
		if p.Parent then
			table.insert(a.parts, p)
		else
			a.offsets[p] = nil
		end
	end
	a.rig =
		Gestes.reconnaitre(a.parts, a.offsets, a.hauteur, tostring(a.modele:GetAttribute("Espece") or a.modele.Name))
	a.groupes = {}
	local parNoeud: { [any]: Groupe } = {}
	for i, p in a.parts do
		local n = a.rig.membre[i]
		local g = parNoeud[n or "corps"]
		if not g then
			g = {
				noeud = n,
				parts = {},
				offsets = {},
				centre = Vector3.zero,
				rayon = 0,
				fait = false,
				point = Vector3.zero,
				devant = Vector3.zero,
				haut = Vector3.zero,
			}
			parNoeud[n or "corps"] = g
			table.insert(a.groupes, g)
		end
		table.insert(g.parts, p)
		table.insert(g.offsets, a.offsets[p])
	end
	for _, g in a.groupes do
		local somme = Vector3.zero
		for _, o in g.offsets do
			somme += o.Position
		end
		g.centre = somme / #g.offsets
		for i, o in g.offsets do
			g.rayon = math.max(g.rayon, (o.Position - g.centre).Magnitude + g.parts[i].Size.Magnitude / 2)
		end
	end
	a.sale = false
end

local function oublier(modele: Model)
	local a = animaux[modele]
	if not a then
		return
	end
	animaux[modele] = nil
	for _, c in a.connexions do
		c:Disconnect()
	end
	if a.ombre then
		a.ombre:Destroy()
		a.ombre = nil
	end
	memoire[a.cle] = { origine = a.origine.Position, pos = a.pos, yaw = a.yaw, quand = os.clock() }
end

local function inscrire(enclos: Model, modele: Instance)
	if not modele:IsA("Model") or animaux[modele] then
		return
	end
	local m = modele :: Model
	local origine = m:GetPivot()
	local _, taille = m:GetBoundingBox()
	local a: Animal = {
		modele = m,
		enclos = enclos,
		origine = origine,
		cle = cleDe(enclos, m, origine),
		offsets = {},
		parts = {},
		groupes = {},
		rig = nil,
		teteYaw = 0,
		tetePitch = 0,
		teteRoulis = 0,
		teteYawCible = 0,
		tetePitchCible = 0,
		teteRoulisCible = 0,
		yawAvant = 0,
		virage = 0,
		gesteA = nil,
		teteProchain = 0,
		sale = true,
		y = origine.Position.Y,
		pos = origine.Position,
		yaw = yawVers(origine.LookVector),
		yawCible = 0,
		rayon = math.max(taille.X, taille.Z) * 0.5 * 0.8,
		hauteur = taille.Y,
		racine = math.sqrt(math.max(0.1, m:GetScale())),
		etat = "pause",
		temps = 0,
		duree = hasard(0, Config.PAUSE_MAX), -- départs décalés
		coupOeil = nil,
		cible = nil,
		arret = false,
		bond = 0,
		elan = 0,
		yawJoie = 0,
		phase = math.random() * math.pi * 2,
		effets = {},
		impair = math.random() < 0.5,
		attente = 0,
		connexions = {},
		chuteH = 0,
		ombre = nil,
	}
	a.yawCible = a.yaw
	for _, d in m:GetDescendants() do
		ajouterPart(a, d)
		if d:IsA("ParticleEmitter") and (d.Name == "Poussiere" or d.Name == "Onde") then
			table.insert(a.effets, d)
		end
	end
	a.yawAvant = a.yaw
	-- Reprendre la promenade d'avant si le serveur vient de reposer cet animal à la même place
	local s = memoire[a.cle]
	if s and os.clock() - s.quand < Config.MEMOIRE then
		a.pos = Vector3.new(s.pos.X, a.y, s.pos.Z)
		a.yaw = s.yaw
		a.yawCible = s.yaw
		memoire[a.cle] = nil
	else
		-- Arrivée : l'animal qu'on vient de poser (attribut Arrivee du serveur) tombe du ciel, si on le voit
		local arrivee = m:GetAttribute("Arrivee")
		local camera = workspace.CurrentCamera
		if
			type(arrivee) == "number"
			and workspace:GetServerTimeNow() - arrivee < Config.ARRIVEE_FENETRE
			and camera
			and (camera.CFrame.Position - a.pos).Magnitude <= Config.DISTANCE
		then
			a.etat = "chute"
			a.temps = 0
			a.chuteH = Config.CHUTE_HAUTEUR * a.racine
			a.yawJoie = a.yaw
			local ombre = Instance.new("Part")
			ombre.Name = "OmbreChute"
			ombre.Shape = Enum.PartType.Cylinder
			ombre.Anchored = true
			ombre.CanCollide = false
			ombre.CanQuery = false
			ombre.CanTouch = false
			ombre.CastShadow = false
			ombre.Material = Enum.Material.SmoothPlastic
			ombre.Color = Color3.new(0, 0, 0)
			ombre.Transparency = 1
			ombre.Size = Vector3.new(0.05, 0.1, 0.1)
			ombre.CFrame = CFrame.new(a.pos.X, a.y + 0.06, a.pos.Z) * CFrame.Angles(0, 0, math.pi / 2)
			ombre.Parent = workspace
			a.ombre = ombre
			-- en l'air dès la première image (les places relatives des Parts sont déjà prises)
			m:PivotTo(origine + Vector3.yAxis * a.chuteH)
		end
	end
	table.insert(
		a.connexions,
		m.DescendantAdded:Connect(function(d)
			ajouterPart(a, d)
		end)
	)
	table.insert(
		a.connexions,
		m.DescendantRemoving:Connect(function(d)
			if d:IsA("BasePart") and a.offsets[d] then
				a.offsets[d] = nil
				a.sale = true
			end
		end)
	)
	table.insert(
		a.connexions,
		m.AncestryChanged:Connect(function()
			if not m:IsDescendantOf(workspace) then
				oublier(m)
			end
		end)
	)
	animaux[m] = a
end

local function suivreDossier(enclos: Model, dossier: Instance)
	if dossier.Name ~= "Animaux" or not dossier:IsA("Folder") then
		return
	end
	dossier.ChildAdded:Connect(function(m)
		-- Laisser au modèle le temps d'arriver en entier (ses Parts suivent dans la même image)
		task.defer(inscrire, enclos, m)
	end)
	for _, m in dossier:GetChildren() do
		inscrire(enclos, m)
	end
end

local function suivreEnclos(objet: Instance)
	if not objet:IsA("Model") then
		return
	end
	local enclos = objet :: Model
	enclos.ChildAdded:Connect(function(enfant)
		suivreDossier(enclos, enfant)
	end)
	for _, enfant in enclos:GetChildren() do
		suivreDossier(enclos, enfant)
	end
end

---------------------------------------------------------------- Comportement

-- Point du sol de l'enclos à distance de trajet (les animaux peuvent se traverser). Un animal plus grand que
-- l'enclos se promène dans le milieu du sol.
local function choisirCible(a: Animal): Vector3?
	local sol = a.enclos:FindFirstChild("Sol")
	if not (sol and sol:IsA("BasePart")) then
		return nil
	end
	local mx = math.max(sol.Size.X / 2 - a.rayon - Config.MARGE_BORD, sol.Size.X * Config.MILIEU)
	local mz = math.max(sol.Size.Z / 2 - a.rayon - Config.MARGE_BORD, sol.Size.Z * Config.MILIEU)
	local l = sol.CFrame:PointToObjectSpace(a.pos)
	for _ = 1, 10 do
		local angle = math.random() * math.pi * 2
		local dist = hasard(Config.TRAJET_MIN, Config.TRAJET_MAX) * a.racine
		local x = math.clamp(l.X + math.cos(angle) * dist, -mx, mx)
		local z = math.clamp(l.Z + math.sin(angle) * dist, -mz, mz)
		local w = sol.CFrame:PointToWorldSpace(Vector3.new(x, 0, z))
		local p = Vector3.new(w.X, a.y, w.Z)
		if (p - a.pos).Magnitude >= Config.TRAJET_MIN * 0.5 then
			return p
		end
	end
	return nil
end

local function retomber(a: Animal, fort: boolean)
	for _, e in a.effets do
		local n = e:GetAttribute("Nombre")
		if type(n) == "number" and n > 0 then
			e:Emit(if fort then n else math.max(1, math.ceil(n / 2)))
		end
	end
end

local function crier(a: Animal, oeil: Vector3)
	local t = os.clock()
	if (a.pos - oeil).Magnitude <= Config.CRI_DISTANCE and t - (dernierCri[a.enclos] or 0) >= Config.CRI_INTERVALLE then
		dernierCri[a.enclos] = t
		Cri.jouer(tostring(a.modele:GetAttribute("Espece") or a.modele.Name), a.modele)
		if a.rig then
			Gestes.crier(a.rig)
		end
	end
end

local function commencerPause(a: Animal, oeil: Vector3)
	a.etat = "pause"
	a.temps = 0
	a.duree = hasard(Config.PAUSE_MIN, Config.PAUSE_MAX)
	a.coupOeil = if math.random() < Config.CHANCE_COUP_OEIL then hasard(0.25, 0.7) * a.duree else nil
	a.gesteA = if math.random() < Config.CHANCE_GESTE then hasard(0.15, 0.5) * a.duree else nil
	a.cible = nil
	a.yawCible = a.yaw
	if math.random() < Config.CHANCE_CRI then
		crier(a, oeil)
	end
end

local function finPause(a: Animal, oeil: Vector3)
	local charge = chargeDe(a, oeil)
	if chargeMarche > 0 and chargeMarche + charge > chargeMax then
		a.duree = a.temps + hasard(Config.PAUSE_PLUS_MIN, Config.PAUSE_PLUS_MAX)
		return
	end
	chargeMarche += charge
	if math.random() < Config.CHANCE_JOIE then
		a.etat = "joie"
		a.temps = 0
		a.duree = Config.JOIE_BOND_DUREE * a.racine * 2
		a.yawJoie = a.yaw
		crier(a, oeil)
		return
	end
	local cible = choisirCible(a)
	if cible then
		a.etat = "marche"
		a.temps = 0
		a.cible = cible
		a.arret = false
		a.bond = 0
	else
		commencerPause(a, oeil)
	end
end

local function tourner(a: Animal, vitesse: number, dt: number)
	local ecart = ecartAngle(a.yaw, a.yawCible)
	local pas = math.rad(vitesse) * dt
	a.yaw += math.clamp(ecart, -pas, pas)
end

-- Fait avancer l'animal de dt ; rend sa hauteur au-dessus du sol et son inclinaison (tangage, roulis, en radians)
local function avancer(a: Animal, dt: number, oeil: Vector3): (number, number, number)
	a.temps += dt
	local h, tangage, roulis = 0, 0, 0
	local respiration = math.rad(Config.RESPIRATION)
		* math.sin(os.clock() * 2 * math.pi / Config.RESPIRATION_DUREE + a.phase)
	local penche = math.rad(-Config.PENCHE)
	if a.etat == "pause" then
		a.elan = math.max(0, a.elan - dt * 5)
		if a.coupOeil and a.temps >= a.coupOeil then
			a.coupOeil = nil
			a.yawCible = a.yaw + math.rad(hasard(-Config.COUP_OEIL, Config.COUP_OEIL))
		end
		if a.gesteA and a.temps >= a.gesteA and a.rig then
			-- la pause dure au moins le temps du geste
			a.gesteA = nil
			a.duree = math.max(a.duree, a.temps + Gestes.geste(a.rig) + 0.3)
		end
		tourner(a, Config.ROTATION * 0.5, dt)
		-- Passage en douceur de la pose de marche (penché) à la respiration
		tangage = respiration * (1 - a.elan) + penche * a.elan
		if a.temps >= a.duree then
			finPause(a, oeil)
		end
	elseif a.etat == "marche" then
		a.elan = math.min(1, a.elan + dt * 5)
		local vitesseBonds = Config.BONDS_PAR_SECONDE / a.racine
		local avant = a.bond
		a.bond += dt * vitesseBonds
		local cible = a.cible
		if not a.arret and cible then
			local d = cible - a.pos
			local reste = Vector3.new(d.X, 0, d.Z).Magnitude
			if reste < 0.3 then
				a.arret = true
			else
				a.yawCible = yawVers(d)
				tourner(a, Config.ROTATION, dt)
				-- Avance d'autant plus qu'il regarde vers sa cible (il tourne d'abord sur place)
				local face = math.max(0, math.cos(ecartAngle(a.yaw, a.yawCible)))
				local pas = math.min(reste, Config.VITESSE * a.racine * face * dt)
				a.pos += Vector3.new(d.X, 0, d.Z).Unit * pas
			end
		end
		local frac = a.bond % 1
		local hauteur = math.min(a.hauteur * Config.BOND_HAUTEUR, Config.BOND_HAUTEUR_MAX * a.racine)
		h = hauteur * math.sin(math.pi * frac)
		-- Nez levé en montant, baissé en retombant ; même valeur au début et à la fin d'un bond (pas de saccade)
		local marche = penche * (1 - 0.6 * math.sin(2 * math.pi * frac))
		tangage = respiration * (1 - a.elan) + marche * a.elan
		local cote = if math.floor(a.bond) % 2 == 0 then 1 else -1
		roulis = math.rad(Config.DANDINE) * math.sin(math.pi * frac) * cote * a.elan
		if math.floor(a.bond) > math.floor(avant) then
			retomber(a, false)
			if a.arret then
				commencerPause(a, oeil)
				h = 0
			end
		end
	elseif a.etat == "chute" then
		-- Chute du ciel à l'arrivée dans l'enclos : accélère, tourne d'un demi-tour, nez baissé ; son ombre grandit et
		-- fonce au sol. À l'impact : poussière, cri, puis le saut de joie (deux bonds, un tour).
		local h0 = math.max(a.chuteH, 0.01)
		h = math.max(0, h0 - 0.5 * Config.CHUTE_GRAVITE * a.temps * a.temps)
		local u = 1 - h / h0 -- 0 en haut, 1 au sol
		a.yaw = a.yawJoie + math.rad(Config.CHUTE_TOUR) * (1 - (1 - u) ^ 2)
		tangage = math.rad(-Config.CHUTE_PENCHE) * (1 - u)
		local ombre = a.ombre
		if ombre then
			local d = a.rayon * 2 * (0.3 + 0.8 * u)
			ombre.Size = Vector3.new(0.05, d, d)
			ombre.Transparency = 1 - (1 - Config.OMBRE_TRANSPARENCE) * u
		end
		if h <= 0 then
			if ombre then
				ombre:Destroy()
				a.ombre = nil
			end
			retomber(a, true)
			Effets.jouerIci("Sable", Vector3.new(a.pos.X, a.y, a.pos.Z), a.racine)
			dernierCri[a.enclos] = 0 -- l'arrivée crie toujours
			crier(a, oeil)
			a.etat = "joie"
			a.temps = 0
			a.duree = Config.JOIE_BOND_DUREE * a.racine * 2
			a.yawJoie = a.yaw
			a.yawCible = a.yaw
		end
	elseif a.etat == "joie" then
		local duree = a.duree / 2
		local k = math.min(a.temps / duree, 2)
		local avant = (a.temps - dt) / duree
		local frac = k % 1
		if k >= 2 then
			frac = 0
		end
		local haut = math.min(a.hauteur * Config.JOIE_HAUTEUR, Config.JOIE_HAUTEUR_MAX * a.racine)
		h = haut * math.sin(math.pi * frac)
		if k >= 1 then
			-- Second bond : un tour complet, qui ralentit à la fin
			local t = math.min(k - 1, 1)
			a.yaw = a.yawJoie + 2 * math.pi * (1 - (1 - t) ^ 3)
		end
		tangage = respiration + math.rad(8) * math.sin(math.pi * frac)
		if math.floor(k) > math.floor(math.max(avant, 0)) then
			retomber(a, true)
		end
		if a.temps >= a.duree then
			a.yaw = a.yawJoie
			commencerPause(a, oeil)
			h = 0
		end
	end
	return h, tangage, roulis
end

-- Coup de tête pendant la pause : regarder le joueur proche, renifler le sol ou regarder autour
local function nouveauRegard(a: Animal, oeil: Vector3)
	local d = oeil - a.pos
	a.teteRoulisCible = 0
	if d.Magnitude <= Config.REGARD_DISTANCE * a.racine and math.random() < Config.CHANCE_REGARD then
		a.teteYawCible =
			math.clamp(ecartAngle(a.yaw, yawVers(d)), -math.rad(Config.TETE_TOURNE), math.rad(Config.TETE_TOURNE))
		a.tetePitchCible = math.rad(8)
		if math.random() < 0.5 then
			a.teteRoulisCible = math.rad(if math.random() < 0.5 then Config.TETE_PENCHE else -Config.TETE_PENCHE)
		end
	elseif math.random() < Config.CHANCE_RENIFLE then
		a.teteYawCible = math.rad(hasard(-15, 15))
		a.tetePitchCible = -math.rad(Config.TETE_RENIFLE)
	else
		a.teteYawCible = math.rad(hasard(-Config.TETE_TOURNE, Config.TETE_TOURNE))
		a.tetePitchCible = math.rad(hasard(-8, 10))
	end
	a.teteProchain = a.temps + hasard(Config.TETE_INTERVALLE_MIN, Config.TETE_INTERVALLE_MAX)
end

-- Ajoute au lot de l'image les membres dont le mouvement dépasse `seuil` studs
local function placer(a: Animal, h: number, tangage: number, roulis: number, dt: number, oeil: Vector3, seuil: number)
	if a.sale or not a.rig then
		refaireListe(a)
	end
	local rig = a.rig :: Gestes.Rig
	-- Étirement (0 à 1) : saut de joie et chute, pattes avant tendues devant, arrière derrière, ailes qui battent
	local etire = 0
	if a.etat == "joie" then
		etire = math.sin(math.pi * ((a.temps / (a.duree / 2)) % 1))
	elseif a.etat == "chute" then
		etire = 1
	end
	if a.etat == "pause" then
		if a.temps >= a.teteProchain then
			nouveauRegard(a, oeil)
		end
	else
		a.teteYawCible, a.tetePitchCible = 0, if a.etat == "chute" then math.rad(15) else 0
		a.teteRoulisCible = 0
		a.teteProchain = 0
	end
	local k = math.min(1, dt * Config.TETE_VITESSE)
	a.teteYaw += (a.teteYawCible - a.teteYaw) * k
	a.tetePitch += (a.tetePitchCible - a.tetePitch) * k
	a.teteRoulis += (a.teteRoulisCible - a.teteRoulis) * k
	a.virage += (ecartAngle(a.yawAvant, a.yaw) / math.max(dt, 1e-3) - a.virage) * k
	a.yawAvant = a.yaw
	local plusTangage, plusRoulis = Gestes.bouger(rig, {
		dt = dt,
		pause = a.etat == "pause",
		elan = a.elan,
		bond = a.bond,
		etire = etire,
		virage = a.virage,
		teteYaw = a.teteYaw,
		tetePitch = a.tetePitch,
		teteRoulis = a.teteRoulis,
	})
	local pose = CFrame.new(a.pos.X, a.y + h, a.pos.Z)
		* CFrame.Angles(0, a.yaw, 0)
		* CFrame.Angles(tangage + plusTangage, 0, roulis + plusRoulis)
	for _, n in rig.noeuds do
		n.monde = pose * n.cf
	end
	for _, g in a.groupes do
		local cf = if g.noeud then g.noeud.monde else pose
		local point, devant, haut = cf * g.centre, cf.LookVector, cf.UpVector
		local ecart = (point - g.point).Magnitude
			+ g.rayon * ((devant - g.devant).Magnitude + (haut - g.haut).Magnitude)
		if not g.fait or ecart > seuil then
			g.fait, g.point, g.devant, g.haut = true, point, devant, haut
			for i, p in g.parts do
				table.insert(lotParts, p)
				table.insert(lotCFrames, cf * g.offsets[i])
			end
		end
	end
end

---------------------------------------------------------------- Accès

-- Place actuelle (côté client) de l'animal que le serveur a posé à `pivot`, encore en promenade ou retiré depuis
-- peu ; nil si aucun ne correspond
function PromenadeAnimaux.position(pivot: CFrame): CFrame?
	local p = pivot.Position
	for _, a in animaux do
		if (a.origine.Position - p).Magnitude < 0.05 then
			return CFrame.new(a.pos) * CFrame.Angles(0, a.yaw, 0)
		end
	end
	for _, s in memoire do
		if (s.origine - p).Magnitude < 0.05 then
			return CFrame.new(s.pos.X, p.Y, s.pos.Z) * CFrame.Angles(0, s.yaw, 0)
		end
	end
	return nil
end

function PromenadeAnimaux.demarrer()
	Map.surChaque("Enclos", suivreEnclos)

	local distance2 = Config.DISTANCE * Config.DISTANCE
	local proche2 = Config.DISTANCE_PROCHE * Config.DISTANCE_PROCHE
	local cri2 = Config.CRI_DISTANCE * Config.CRI_DISTANCE
	local image = false
	local cout = Config.COUT_DEPART -- millisecondes par Part déplacée, mesurées sur cet appareil
	local file: { Animal } = {}
	local priorite: { [Animal]: number } = {}
	local function dabord(a: Animal, b: Animal): boolean
		return priorite[a] > priorite[b]
	end
	RunService.RenderStepped:Connect(function(dt)
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		dt = math.min(dt, 0.1)
		image = not image
		local vue = camera.CFrame
		local oeil = vue.Position
		-- Champ de la caméra (H-025) : demi-angles vertical et horizontal, et ce qu'une marge y pèse
		local tanV = math.tan(math.rad(camera.FieldOfView) / 2)
		local ecran = camera.ViewportSize
		local tanH = tanV * ecran.X / math.max(1, ecran.Y)
		local penteH, penteV = math.sqrt(1 + tanH * tanH), math.sqrt(1 + tanV * tanV)
		local pixel = 2 * tanV / math.max(1, ecran.Y) -- studs par pixel, à 1 stud de distance
		table.clear(file)
		table.clear(priorite)
		local place = math.max(Config.PIECES_MIN, Config.BUDGET_MS / cout) -- Parts à déplacer au plus à cette image
		chargeMarche, chargeMax = 0, place * Config.PART_MARCHE
		for _, a in animaux do
			local d = a.pos - oeil
			local d2 = d:Dot(d)
			local visible = d2 <= cri2
			if not visible and d2 <= distance2 then
				-- boule qui contient l'animal et ses ombres, comparée aux bords de l'écran
				local l = vue:PointToObjectSpace(a.pos + Vector3.new(0, a.hauteur / 2, 0))
				local r = math.max(a.rayon / 0.8, a.hauteur) + Config.MARGE_ECRAN
				local devant = -l.Z
				visible = devant > -r
					and math.abs(l.X) - devant * tanH <= r * penteH
					and math.abs(l.Y) - devant * tanV <= r * penteV
			end
			if visible and d2 <= distance2 then
				a.attente += dt
				if a.etat ~= "pause" then
					chargeMarche += chargeDe(a, oeil)
				end
				if d2 <= proche2 or a.impair == image then
					table.insert(file, a)
					-- une arrivée (chute) d'abord, puis ceux qui marchent, puis les pauses ; dans chaque groupe, le plus
					-- proche et celui qui attend depuis longtemps
					priorite[a] = a.attente / math.max(math.sqrt(d2), 20)
						+ (if a.etat == "chute" then 2 elseif a.etat ~= "pause" then 1 else 0)
				end
			end
		end
		if #file == 0 then
			return
		end
		table.sort(file, dabord)
		local debut = os.clock()
		table.clear(lotParts)
		table.clear(lotCFrames)
		for _, a in file do
			if #lotParts >= place or (os.clock() - debut) * 1000 > Config.BUDGET_MS then
				break
			end
			local pas = math.min(a.attente, 0.2)
			a.attente = 0
			local h, tangage, roulis = avancer(a, pas, oeil)
			local distance = math.max(1, (a.pos - oeil).Magnitude - a.rayon)
			placer(a, h, tangage, roulis, pas, oeil, distance * pixel * Config.SEUIL_PIXELS)
		end
		if #lotParts > 0 then
			workspace:BulkMoveTo(lotParts, lotCFrames, Enum.BulkMoveMode.FireCFrameChanged)
			if #lotParts >= 100 then
				cout += ((os.clock() - debut) * 1000 / #lotParts - cout) * 0.1
			end
		end
	end)

	-- Souvenirs trop vieux
	task.spawn(function()
		while true do
			task.wait(5)
			local t = os.clock()
			for cle, s in memoire do
				if t - s.quand > Config.MEMOIRE then
					memoire[cle] = nil
				end
			end
		end
	end)
end

return PromenadeAnimaux
