-- Promenade des animaux dans l'enclos (T-408) : chaque animal posé par le serveur (dossier « Animaux » de chaque
-- enclos, tag « Enclos ») bouge chez chaque joueur, côté client seulement. Le serveur ne déplace jamais un animal
-- après l'avoir posé : sa place sauvegardée reste le point de départ.
--   - Pause (respiration, coup d'œil de côté, parfois un cri), puis petit trajet en bonds vers un point libre du
--     sol de l'enclos (penché en avant, dandinement), parfois deux bonds de joie sur place avec un tour complet.
--   - Les animaux peuvent se traverser (les géants des dernières zones se chevauchent forcément). Un animal plus
--     grand que l'enclos se promène quand même, au milieu du sol.
--   - Gestuelle : les membres sont reconnus par leur nom (Patte…, Queue…, Aile…) et par leur place autour de la
--     Tete, puis tournés autour de leur attache : pattes qui marchent en diagonale, tête qui regarde autour, renifle
--     le sol ou suit le joueur proche, queue qui remue, ailes qui battent pendant la joie et la chute.
--   - Tailles Géant et plus : poussière et onde (Assets.Effets.Tailles) à chaque retombée.
--   - Arrivée (fin de T-408) : l'animal qu'on vient de poser (attribut Arrivee du serveur) tombe du ciel avec son ombre,
--     s'écrase dans la poussière en criant, puis fait son saut de joie.
--   - Rien ne bouge loin de la caméra (Config/Promenade.DISTANCE). Les Parts sont déplacées en bloc (BulkMoveTo),
--     d'après leur place relative au pivot posé par le serveur.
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

local PromenadeAnimaux = {}

type Etat = "pause" | "marche" | "joie" | "chute"

type Animal = {
	modele: Model,
	enclos: Model,
	origine: CFrame, -- pivot posé par le serveur
	cle: string,
	offsets: { [BasePart]: CFrame }, -- place de chaque Part par rapport à l'origine
	parts: { BasePart },
	cframes: { CFrame },
	gestes: { Geste },
	membre: { Geste | false }, -- membre de chaque Part (même ordre que parts), false = corps
	teteYaw: number,
	tetePitch: number,
	teteYawCible: number,
	tetePitchCible: number,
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

type Geste = {
	sorte: "patte" | "tete" | "queue" | "aile",
	pivot: Vector3, -- attache du membre, dans le repère de l'origine
	signe: number, -- pattes : +1 / -1 selon la diagonale ; ailes : côté (-1 gauche, +1 droite)
	avant: boolean, -- patte avant
	boite: Boite, -- boîte du membre, dans le repère de l'origine
	cf: CFrame, -- mouvement du membre à cette image
}

type Souvenir = { origine: Vector3, pos: Vector3, yaw: number, quand: number }

local animaux: { [Model]: Animal } = {}
local memoire: { [string]: Souvenir } = {}
local dernierCri: { [Model]: number } = {}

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

-- Mots des noms de pièces (premier mot du nom : « PatteAvG2 » -> « Patte »)
local function ensemble(mots: string): { [string]: boolean }
	local t = {}
	for m in mots:gmatch("%a+") do
		t[m] = true
	end
	return t
end
local MEMBRES = ensemble(
	"Patte Pied Sabot Cuisse Main Serre Serres Griffe Griffes Ongle Jambe Bras Botte Chaussette Fer Genou Tibia Orteil Coussinet Hanche Palme Ergot Culotte Manchon Bas"
)
-- membres avant quand le nom ne dit pas Av / Ar (les autres sont des pattes arrière)
local BRAS = ensemble("Main Bras")
local AILES = ensemble("Aile Remige Remiges Plume Nageoire Membrane Elytre")
local QUEUES = ensemble("Queue Caudale")
local TETE = ensemble(
	"Tete Museau Bec Nez Oeil Reflet Oreille Corne Bouche Machoire Machoires Groin Trompe Bois Andouiller Antenne Barbe Joue Joues Moustache Langue Dents Dent Croc Defense Narine Naseau Naseaux Sourcil Sourcils Iris Larme Front Visage Crane Menton Levre Bajoue Bajoues Cil Ossicone Huppe Aigrette Chanfrein Toupet Favori"
)
-- Pièces du tronc qui touchent la tête, une patte ou la queue mais ne bougent pas avec elles
local TRONC = ensemble(
	"Corps Cou Ventre Poitrine Poitrail Criniere Collier Collerette Echarpe Foulard Bandana Epaules Garrot Croupe"
)

type Boite = { lo: Vector3, hi: Vector3 }

-- Boîte de la Part dans le repère de l'origine
local function boiteDe(cf: CFrame, s: Vector3): Boite
	local x, y, z = cf.XVector, cf.YVector, cf.ZVector
	local e = Vector3.new(
		math.abs(x.X) * s.X + math.abs(y.X) * s.Y + math.abs(z.X) * s.Z,
		math.abs(x.Y) * s.X + math.abs(y.Y) * s.Y + math.abs(z.Y) * s.Z,
		math.abs(x.Z) * s.X + math.abs(y.Z) * s.Y + math.abs(z.Z) * s.Z
	) / 2
	return { lo = cf.Position - e, hi = cf.Position + e }
end

local function unir(b: Boite?, c: Boite): Boite
	return if b then { lo = b.lo:Min(c.lo), hi = b.hi:Max(c.hi) } else c
end

local function dedans(p: Vector3, b: Boite, moins: Vector3, plus: Vector3): boolean
	local lo, hi = b.lo - moins, b.hi + plus
	return p.X >= lo.X and p.X <= hi.X and p.Y >= lo.Y and p.Y <= hi.Y and p.Z >= lo.Z and p.Z <= hi.Z
end

-- Range chaque Part dans un membre (ou le corps) et calcule l'attache de chaque membre. L'animal regarde vers -Z ;
-- côté +1 = gauche (-X), -1 = droite.
local function reconnaitre(a: Animal)
	local parts, offsets = a.parts, a.offsets
	local corps = Vector3.zero
	local tete: Boite? = nil
	local mots: { string } = {}
	local boites: { Boite } = {}
	for i, p in parts do
		local nom = p.Name:gsub("_[XZR]$", ""):gsub("%d+$", "")
		mots[i] = nom
		boites[i] = boiteDe(offsets[p], p.Size)
		if nom == "Corps" then
			corps = offsets[p].Position
		elseif nom == "Tete" then
			tete = unir(tete, boites[i])
		end
	end
	local membre: { [number]: Geste } = {}
	local groupes: { [string]: Geste } = {}
	local function ranger(i: number, cle: string, sorte: any, signe: number, avant: boolean)
		local g = groupes[cle]
		if g then
			g.boite = unir(g.boite, boites[i])
		else
			g = {
				sorte = sorte,
				signe = signe,
				avant = avant,
				boite = boites[i],
				pivot = Vector3.zero,
				cf = CFrame.identity,
			}
			groupes[cle] = g
		end
		membre[i] = g
	end
	-- 1. D'après le nom : pattes Av / Ar, bras, queue, ailes. Les pattes au nom sans Av / Ar (« PatteG »,
	-- « GenouD ») sont mises de côté.
	local ambigus: { [number]: number } = {}
	for i, p in parts do
		local mot = mots[i]:match("^%u%l*") or ""
		local reste = mots[i]:sub(#mot + 1)
		local cote = if offsets[p].Position.X < corps.X then 1 else -1
		if MEMBRES[mot] then
			local pos = reste:match("^A[vr]")
			local lettre = reste:sub(if pos then 3 else 1):gsub("^Pied", ""):match("^[GD]")
			if lettre then
				cote = if lettre == "G" then 1 else -1
			end
			if pos then
				ranger(i, pos .. cote, "patte", if pos == "Av" then cote else -cote, pos == "Av")
			elseif BRAS[mot] then
				ranger(i, "Br" .. cote, "patte", cote, true)
			else
				ambigus[i] = cote
			end
		elseif QUEUES[mot] then
			ranger(i, "queue", "queue", 0, false)
		elseif AILES[mot] and reste:find("[GD]") and not reste:find("^Tete") then
			ranger(i, "aile" .. cote, "aile", -cote, false)
		end
	end
	-- 2. Tête : la Tete, les pièces de tête autour d'elle (par le nom) et les petites pièces collées à elle
	if tete then
		local t = tete.hi - tete.lo
		local tMax = math.max(t.X, t.Y, t.Z)
		for i, p in parts do
			local mot = mots[i]:match("^%u%l*") or ""
			if not membre[i] and not ambigus[i] and not TRONC[mot] then
				local c = offsets[p].Position
				local s = p.Size
				if
					(TETE[mot] and dedans(c, tete, t * 1.5, t * 1.5))
					or (
						math.max(s.X, s.Y, s.Z) <= tMax * 1.5
						and dedans(
							c,
							tete,
							Vector3.new(t.X * 0.5, t.Y * 0.3, t.Z),
							Vector3.new(t.X * 0.5, t.Y * 0.8, t.Z * 0.3)
						)
					)
				then
					ranger(i, "tete", "tete", 0, false)
				end
			end
		end
	end
	-- 3. Les petites pièces qui sont dans une patte ou la queue la suivent (rayures, pompons, genouillères)
	for i, p in parts do
		if not membre[i] and not TRONC[mots[i]:match("^%u%l*") or ""] then
			local c = offsets[p].Position
			local t = boites[i].hi - boites[i].lo
			for _, g in groupes do
				local gt = g.boite.hi - g.boite.lo
				if
					(g.sorte == "patte" or g.sorte == "queue")
					and math.max(t.X, t.Y, t.Z) <= math.max(gt.X, gt.Y, gt.Z)
					and dedans(c, g.boite, gt * 0.15, gt * 0.15)
				then
					membre[i] = g
					ambigus[i] = nil
					break
				end
			end
		end
	end
	-- 4. Pattes au nom ambigu : jointes à la patte Av / Ar du même côté qu'elles chevauchent d'avant en arrière
	-- (cuisse, hanche) ; les autres forment, de chaque côté, une patte par bloc continu d'avant en arrière. D'une
	-- patte à la suivante, le pas s'inverse : marche en diagonale à quatre pattes, en trépied à six.
	for i, cote in ambigus do
		local b = boites[i]
		local meilleur, recouvre = nil, 0
		for _, pos in { "Av", "Ar" } do
			local g = groupes[pos .. cote]
			local r = if g then math.min(b.hi.Z, g.boite.hi.Z) - math.max(b.lo.Z, g.boite.lo.Z) else 0
			if g and r > recouvre then
				meilleur, recouvre = g, r
			end
		end
		if meilleur then
			membre[i] = meilleur
			meilleur.boite = unir(meilleur.boite, b)
			ambigus[i] = nil
		end
	end
	for _, cote in { 1, -1 } do
		local liste = {}
		for i, c in ambigus do
			if c == cote then
				table.insert(liste, i)
			end
		end
		table.sort(liste, function(x, y)
			return boites[x].lo.Z < boites[y].lo.Z
		end)
		local k, fin = 0, -math.huge
		for _, i in liste do
			if boites[i].lo.Z > fin then
				k += 1
			end
			fin = math.max(fin, boites[i].hi.Z)
			ranger(i, "?" .. cote .. "_" .. k, "patte", cote * (-1) ^ k, false)
		end
	end
	-- 5. Attaches : haut de chaque patte ; pour la tête, la queue et les ailes, le point de leur boîte le plus proche
	-- du centre du Corps
	table.clear(a.gestes)
	for cle, g in groupes do
		local b = if g.sorte == "tete" then tete :: Boite else g.boite
		if g.sorte == "patte" then
			g.pivot = Vector3.new((b.lo.X + b.hi.X) / 2, b.hi.Y, (b.lo.Z + b.hi.Z) / 2)
			if cle:sub(1, 1) == "?" then
				g.avant = g.pivot.Z < corps.Z
			end
		else
			g.pivot = corps:Max(b.lo):Min(b.hi)
		end
		table.insert(a.gestes, g)
	end
	for i in parts do
		a.membre[i] = membre[i] or false
	end
end

local function refaireListe(a: Animal)
	table.clear(a.parts)
	table.clear(a.cframes)
	table.clear(a.membre)
	for p in a.offsets do
		if p.Parent then
			table.insert(a.parts, p)
		else
			a.offsets[p] = nil
		end
	end
	reconnaitre(a)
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
		cframes = {},
		gestes = {},
		membre = {},
		teteYaw = 0,
		tetePitch = 0,
		teteYawCible = 0,
		tetePitchCible = 0,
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
	end
end

local function commencerPause(a: Animal, oeil: Vector3)
	a.etat = "pause"
	a.temps = 0
	a.duree = hasard(Config.PAUSE_MIN, Config.PAUSE_MAX)
	a.coupOeil = if math.random() < Config.CHANCE_COUP_OEIL then hasard(0.25, 0.7) * a.duree else nil
	a.cible = nil
	a.yawCible = a.yaw
	if math.random() < Config.CHANCE_CRI then
		crier(a, oeil)
	end
end

local function finPause(a: Animal, oeil: Vector3)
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
	if d.Magnitude <= Config.REGARD_DISTANCE * a.racine and math.random() < Config.CHANCE_REGARD then
		a.teteYawCible =
			math.clamp(ecartAngle(a.yaw, yawVers(d)), -math.rad(Config.TETE_TOURNE), math.rad(Config.TETE_TOURNE))
		a.tetePitchCible = math.rad(8)
	elseif math.random() < Config.CHANCE_RENIFLE then
		a.teteYawCible = math.rad(hasard(-15, 15))
		a.tetePitchCible = -math.rad(Config.TETE_RENIFLE)
	else
		a.teteYawCible = math.rad(hasard(-Config.TETE_TOURNE, Config.TETE_TOURNE))
		a.tetePitchCible = math.rad(hasard(-8, 10))
	end
	a.teteProchain = a.temps + hasard(Config.TETE_INTERVALLE_MIN, Config.TETE_INTERVALLE_MAX)
end

-- Mouvement de chaque membre à cette image (dans le repère de l'origine)
local function bouger(a: Animal, dt: number, oeil: Vector3)
	if #a.gestes == 0 then
		return
	end
	local t = os.clock()
	-- Étirement (0 à 1) : saut de joie et chute, pattes avant tendues devant, arrière derrière, ailes qui battent
	local etire = 0
	if a.etat == "joie" then
		etire = math.sin(math.pi * ((a.temps / (a.duree / 2)) % 1))
	elseif a.etat == "chute" then
		etire = 1
	end
	local frac = a.bond % 1
	-- Tête
	if a.etat == "pause" then
		if a.temps >= a.teteProchain then
			nouveauRegard(a, oeil)
		end
	else
		a.teteYawCible, a.tetePitchCible = 0, if a.etat == "chute" then math.rad(15) else 0
		a.teteProchain = 0
	end
	local k = math.min(1, dt * Config.TETE_VITESSE)
	a.teteYaw += (a.teteYawCible - a.teteYaw) * k
	a.tetePitch += (a.tetePitchCible - a.tetePitch) * k
	local hoche = math.rad(Config.TETE_HOCHE) * math.sin(2 * math.pi * frac) * a.elan
	-- Queue : remue plus vite en marchant et dans la joie
	local vite = (1 + a.elan + 2 * etire) / a.racine
	local queue = math.rad(Config.QUEUE * (1 + etire))
		* math.sin(t * 2 * math.pi * Config.QUEUE_VITESSE * vite + a.phase)
	-- Ailes : battent pendant la joie et la chute, frémissent à chaque bond de la marche
	local aile = math.rad(Config.AILES)
		* (
			etire * (0.5 + 0.5 * math.sin(t * 2 * math.pi * Config.AILES_VITESSE / a.racine))
			+ 0.25 * a.elan * math.sin(math.pi * frac)
		)
	local pas = math.rad(Config.PATTES) * a.elan * math.sin(math.pi * a.bond)
	local etirePattes = math.rad(Config.PATTES_ETIRE) * etire
	for _, g in a.gestes do
		local rot
		if g.sorte == "patte" then
			rot = CFrame.Angles(g.signe * pas + (if g.avant then etirePattes else -etirePattes), 0, 0)
		elseif g.sorte == "tete" then
			rot = CFrame.Angles(0, a.teteYaw, 0) * CFrame.Angles(a.tetePitch + hoche, 0, 0)
		elseif g.sorte == "queue" then
			rot = CFrame.Angles(0, queue, 0)
		else
			rot = CFrame.Angles(0, 0, g.signe * aile)
		end
		g.cf = CFrame.new(g.pivot) * rot * CFrame.new(-g.pivot)
	end
end

local function placer(a: Animal, h: number, tangage: number, roulis: number, dt: number, oeil: Vector3)
	if a.sale then
		refaireListe(a)
	end
	bouger(a, dt, oeil)
	local pose = CFrame.new(a.pos.X, a.y + h, a.pos.Z) * CFrame.Angles(0, a.yaw, 0) * CFrame.Angles(tangage, 0, roulis)
	local cframes, membre = a.cframes, a.membre
	for i, p in a.parts do
		local g = membre[i]
		cframes[i] = if g then pose * g.cf * a.offsets[p] else pose * a.offsets[p]
	end
	workspace:BulkMoveTo(a.parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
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
	local image = false
	RunService.RenderStepped:Connect(function(dt)
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		dt = math.min(dt, 0.1)
		image = not image
		local oeil = camera.CFrame.Position
		for _, a in animaux do
			local d = a.pos - oeil
			local d2 = d:Dot(d)
			if d2 <= distance2 then
				a.attente += dt
				if d2 <= proche2 or a.impair == image then
					local pas = math.min(a.attente, 0.2)
					a.attente = 0
					local h, tangage, roulis = avancer(a, pas, oeil)
					placer(a, h, tangage, roulis, pas, oeil)
				end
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
