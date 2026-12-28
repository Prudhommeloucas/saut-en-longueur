--!nocheck
-- Faux Roblox pour les tests du serveur (H-037) : charge le vrai code de src/ et le fait tourner hors de Studio.
--   - Temps simulé : task, os.time et os.clock avancent tout seuls ; dix minutes de jeu durent moins d'une seconde.
--   - Nuage (Monde.nuage) : DataStore, passes et reçus de Roblox, partagés par plusieurs serveurs, avec pannes voulues.
--   - Serveur (nuage:serveur) : un serveur de jeu entier, démarré par src/server/init.server.luau.
--   - Mémoire : chaque table gardée en haut d'un fichier de src/server est suivie (serveur:traces).
-- Signaux comme dans la place (mesuré le 2026-12-25) : différés, dernière connexion appelée d'abord. Monde.signaux =
-- "immediat" essaie l'autre sens : le code ne doit dépendre d'aucun des deux.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local Monde = { signaux = "differe" }

---------------------------------------------------------------- Temps simulé

local EPOQUE = 1_800_000_000 -- os.time() au début d'un test
local maintenant = 0
local rang = 0
local tas = {} -- tas binaire trié par (heure, rang)
local courant = nil -- serveur dont le code tourne

local function avant(a, b)
	return a.t < b.t or (a.t == b.t and a.rang < b.rang)
end

local function planifier(t, serveur, fn)
	rang += 1
	local e = { t = t, rang = rang, serveur = serveur, fn = fn }
	local i = #tas + 1
	tas[i] = e
	while i > 1 and avant(e, tas[i // 2]) do
		tas[i], tas[i // 2] = tas[i // 2], e
		i //= 2
	end
	return e
end

local function prochain()
	local tete, n = tas[1], #tas
	local e = tas[n]
	tas[n] = nil
	n -= 1
	if n > 0 then
		local i = 1
		while true do
			local f = 2 * i
			if f > n then
				break
			end
			if f < n and avant(tas[f + 1], tas[f]) then
				f += 1
			end
			if not avant(tas[f], e) then
				break
			end
			tas[i] = tas[f]
			i = f
		end
		tas[i] = e
	end
	return tete
end

local function reprendre(serveur, fil, ...)
	if serveur and serveur.mort then
		return
	end
	local precedent = courant
	courant = serveur
	local ok, err = coroutine.resume(fil, ...)
	courant = precedent
	if not ok then
		local message = tostring(err)
		if serveur then
			table.insert(serveur.erreurs, message)
		else
			error(message, 0)
		end
	end
end

local function lancer(serveur, f, ...)
	local fil = if type(f) == "thread" then f else coroutine.create(f)
	reprendre(serveur, fil, ...)
	return fil
end

local function attendre(n)
	local fil, serveur, debut = coroutine.running(), courant, maintenant
	planifier(maintenant + math.max(n or 0, 1 / 60), serveur, function()
		reprendre(serveur, fil, maintenant - debut)
	end)
	return coroutine.yield()
end

Monde.attendre = attendre

function Monde.heure(): number
	return EPOQUE + math.floor(maintenant)
end

-- Remet le temps à zéro et déroule fn jusqu'au bout ; l'erreur de fn remonte à l'appelant
function Monde.derouler(fn)
	table.clear(tas)
	maintenant, courant = 0, nil
	local fini, ok, err = false, false, nil
	lancer(nil, function()
		ok, err = xpcall(fn, function(e)
			return tostring(e)
		end)
		fini = true
	end)
	while not fini do
		local e = #tas > 0 and prochain()
		if not e then
			return false, "test bloqué : plus rien n'est prévu et le test attend encore"
		end
		maintenant = e.t
		if not (e.annule or (e.serveur and e.serveur.mort)) then
			e.fn()
		end
	end
	return ok, err
end

---------------------------------------------------------------- Signaux et instances

local Signal = {}
Signal.__index = Signal

local function signal()
	return setmetatable({ liens = {} }, Signal)
end

function Signal:Connect(fn)
	local lien = { fn = fn, Connected = true, serveur = courant }
	function lien.Disconnect()
		lien.Connected = false
		local i = table.find(self.liens, lien)
		if i then
			table.remove(self.liens, i)
		end
	end
	table.insert(self.liens, lien)
	return lien
end

function Signal:tirer(...)
	local n = #self.liens
	local differe = Monde.signaux == "differe"
	local liens = table.clone(self.liens)
	for k = 1, n do
		local lien = liens[if differe then n + 1 - k else k]
		if differe then
			local args = table.pack(...)
			planifier(maintenant, lien.serveur, function()
				if lien.Connected then
					lancer(lien.serveur, lien.fn, table.unpack(args, 1, args.n))
				end
			end)
		elseif lien.Connected then
			lancer(lien.serveur, lien.fn, ...)
		end
	end
end

local PARENTES = { -- classe → classes dont elle hérite (celles que le code demande avec IsA)
	Part = { BasePart = true, PVInstance = true },
	Model = { PVInstance = true },
	NumberValue = { ValueBase = true },
	IntValue = { ValueBase = true },
}
local SIGNAUX = {
	Changed = true,
	AttributeChanged = true,
	PlayerAdded = true,
	PlayerRemoving = true,
	CharacterAdded = true,
	OnServerEvent = true,
	PromptGamePassPurchaseFinished = true,
}

local Methodes = {}
local donnees = setmetatable({}, { __mode = "k" }) -- état interne de chaque instance

local function estInstance(x)
	return type(x) == "table" and donnees[x] ~= nil
end

local MetaInstance = {
	__index = function(self, cle)
		local d = donnees[self]
		if Methodes[cle] then
			return Methodes[cle]
		end
		if d.props[cle] ~= nil then
			return d.props[cle]
		end
		if SIGNAUX[cle] then
			d.props[cle] = signal()
			return d.props[cle]
		end
		if cle == "Parent" then
			return d.parent
		elseif cle == "Position" then
			return d.props.CFrame and d.props.CFrame.Position
		end
		return self:FindFirstChild(cle)
	end,
	__newindex = function(self, cle, valeur)
		local d = donnees[self]
		if cle == "Parent" then
			if d.detruit and valeur ~= nil then
				error("The Parent property of " .. d.props.Name .. " is locked", 2)
			end
			if d.parent then
				local freres = donnees[d.parent].enfants
				table.remove(freres, table.find(freres, self))
			end
			d.parent = valeur
			if valeur then
				table.insert(donnees[valeur].enfants, self)
			end
			return
		end
		if d.props.ClassName == "IntValue" and cle == "Value" then
			assert(type(valeur) == "number" and valeur == valeur and math.abs(valeur) < 2 ^ 63, "IntValue hors limites")
		elseif d.props.ClassName == "NumberValue" and cle == "Value" then
			assert(type(valeur) == "number", "Unable to assign property Value. number expected, got " .. type(valeur))
		end
		local ancien = d.props[cle]
		d.props[cle] = valeur
		if cle == "Value" and ancien ~= valeur and d.props.Changed then
			d.props.Changed:tirer(valeur)
		end
	end,
	__tostring = function(self)
		return donnees[self].props.Name
	end,
}

local function instance(classe, nom, parent)
	local i = {}
	donnees[i] = { props = { ClassName = classe, Name = nom or classe }, enfants = {}, attributs = {} }
	setmetatable(i, MetaInstance)
	local p = donnees[i].props
	if classe == "Part" then
		p.CFrame, p.Size = CFrame.new(), Vector3.new(4, 1, 2)
	elseif PARENTES[classe] and PARENTES[classe].ValueBase then
		p.Value = 0
	end
	if parent then
		i.Parent = parent
	end
	return i
end

function Methodes:FindFirstChild(nom, profond)
	for _, e in donnees[self].enfants do
		if donnees[e].props.Name == nom then
			return e
		end
	end
	if profond then
		for _, e in donnees[self].enfants do
			local t = e:FindFirstChild(nom, true)
			if t then
				return t
			end
		end
	end
	return nil
end

function Methodes:WaitForChild(nom)
	local e = self:FindFirstChild(nom)
	return e or error(`WaitForChild : « {nom} » absent de {self}`, 2)
end

function Methodes:FindFirstChildOfClass(classe)
	for _, e in donnees[self].enfants do
		if donnees[e].props.ClassName == classe then
			return e
		end
	end
	return nil
end

function Methodes:GetChildren()
	return table.clone(donnees[self].enfants)
end

function Methodes:GetDescendants()
	local liste = {}
	local function voir(i)
		for _, e in donnees[i].enfants do
			table.insert(liste, e)
			voir(e)
		end
	end
	voir(self)
	return liste
end

function Methodes:FindFirstAncestor(nom)
	local p = self.Parent
	while p do
		if p.Name == nom then
			return p
		end
		p = p.Parent
	end
	return nil
end

function Methodes:IsDescendantOf(ancetre)
	local p = self.Parent
	while p do
		if p == ancetre then
			return true
		end
		p = p.Parent
	end
	return false
end

function Methodes:IsA(classe)
	local c = donnees[self].props.ClassName
	return c == classe or classe == "Instance" or (PARENTES[c] ~= nil and PARENTES[c][classe] == true)
end

function Methodes:GetFullName()
	return donnees[self].props.Name
end

function Methodes:GetAttribute(nom)
	return donnees[self].attributs[nom]
end

function Methodes:SetAttribute(nom, valeur)
	local d = donnees[self]
	assert(type(valeur) ~= "table", "attribut d'un type interdit : " .. nom)
	if d.attributs[nom] == valeur then
		return
	end
	d.attributs[nom] = valeur
	if d.surAttribut and d.surAttribut[nom] then
		d.surAttribut[nom]:tirer()
	end
	if d.props.AttributeChanged then
		d.props.AttributeChanged:tirer(nom)
	end
end

function Methodes:GetAttributeChangedSignal(nom)
	local d = donnees[self]
	d.surAttribut = d.surAttribut or {}
	d.surAttribut[nom] = d.surAttribut[nom] or signal()
	return d.surAttribut[nom]
end

function Methodes:Destroy()
	self.Parent = nil
	donnees[self].detruit = true
	for _, e in self:GetChildren() do
		e:Destroy()
	end
end

function Methodes:Clone()
	local copies = {}
	local function copier(i)
		local d = donnees[i]
		local c = instance(d.props.ClassName, d.props.Name)
		copies[i] = c
		for k, v in d.props do
			if not SIGNAUX[k] then
				donnees[c].props[k] = v
			end
		end
		donnees[c].attributs = table.clone(d.attributs)
		for _, e in d.enfants do
			copier(e).Parent = c
		end
		return c
	end
	local racine = copier(self)
	for _, c in copies do
		for k, v in donnees[c].props do
			if copies[v] then
				donnees[c].props[k] = copies[v]
			end
		end
	end
	return racine
end

function Methodes:GetBoundingBox()
	local min, max = nil, nil
	for _, p in self:GetDescendants() do
		if p:IsA("BasePart") then
			local a, b = p.Position - p.Size / 2, p.Position + p.Size / 2
			min, max = if min then min:Min(a) else a, if max then max:Max(b) else b
		end
	end
	if not min then
		return CFrame.new(), Vector3.zero
	end
	return CFrame.new((min + max) / 2), max - min
end

function Methodes:GetExtentsSize()
	local _, taille = self:GetBoundingBox()
	return taille
end

function Methodes:GetPivot()
	local p = donnees[self].props
	return if p.PrimaryPart then p.PrimaryPart.CFrame else p.pivot or CFrame.new()
end

function Methodes:PivotTo(cf)
	assert(cf.Position == cf.Position, "PivotTo : position NaN")
	local ecart = cf * self:GetPivot():Inverse()
	for _, p in self:GetDescendants() do
		if p:IsA("BasePart") then
			p.CFrame = ecart * p.CFrame
		end
	end
	donnees[self].props.pivot = cf
end

function Methodes:GetScale()
	return donnees[self].props.echelle or 1
end

function Methodes:ScaleTo(e)
	donnees[self].props.echelle = e
end

function Methodes:Play() end

---------------------------------------------------------------- Nuage : ce que Roblox garde entre les serveurs

-- Copie d'une valeur comme la rendrait un DataStore ; erreur pour ce qu'il refuserait ou abîmerait
local function stockable(v, chemin)
	local t = type(v)
	if t == "number" then
		assert(v == v and math.abs(v) ~= math.huge, `DataStore : nombre non fini dans {chemin}`)
		return v
	elseif t == "string" or t == "boolean" then
		return v
	elseif t ~= "table" then
		error(`DataStore : {typeof(v)} interdit dans {chemin}`)
	end
	local copie, n, textes = {}, 0, 0
	for k, x in v do
		n += 1
		if type(k) == "string" then
			textes += 1
		elseif type(k) ~= "number" then
			error(`DataStore : clé interdite dans {chemin}`)
		end
		copie[k] = stockable(x, `{chemin}.{k}`)
	end
	assert(textes == n or (textes == 0 and #v == n), `DataStore : liste à trous ou table mélangée dans {chemin}`)
	return copie
end

Monde.copie = function(v)
	return stockable(v, "copie")
end

local Nuage = {}
Nuage.__index = Nuage

function Monde.nuage()
	return setmetatable({
		magasins = {}, -- [nom][cle] = valeur
		ecritures = {}, -- [nom .. "/" .. cle] = nombre d'écritures
		passes = {}, -- [userId] = { [idPasse] = true }
		delaiPasse = {}, -- [idPasse] = secondes avant la réponse de Roblox
		recus = {}, -- reçus à confirmer
		restreints = {}, -- [userId] = true : tirages payants interdits dans son pays
		panne = nil, -- fonction (nom, cle, numero d'appel) → "avant" (rien d'écrit), "apres" (écrit, erreur quand même)
		latence = 0.1,
		appels = 0,
		serveurs = {},
	}, Nuage)
end

function Nuage:lire(nom, cle)
	return self.magasins[nom] and self.magasins[nom][cle]
end

function Nuage:ecrire(nom, cle, valeur)
	self.magasins[nom] = self.magasins[nom] or {}
	self.magasins[nom][cle] = valeur
end

local LIMITE_VALEUR = 4_194_304 -- octets par clé (limite de Roblox)

local function magasin(nuage, nom, ordonne)
	local m = {}
	function m:UpdateAsync(cle, transformer)
		assert(type(cle) == "string" and #cle <= 50, "clé de DataStore invalide")
		nuage.appels += 1
		local panne = nuage.panne and nuage.panne(nom, cle, nuage.appels)
		attendre(nuage.latence)
		if panne == "avant" then
			error("panne simulée du DataStore")
		end
		local actuel = nuage:lire(nom, cle)
		local infos = {
			GetMetadata = function()
				return {}
			end,
		}
		local function appeler()
			local fil = coroutine.create(transformer)
			local r = table.pack(coroutine.resume(fil, if actuel ~= nil then stockable(actuel, cle) else nil, infos))
			assert(r[1], r[2])
			assert(coroutine.status(fil) == "dead", "la transformation d'UpdateAsync ne doit pas attendre")
			return r[2], r[3]
		end
		appeler() -- Roblox peut rappeler la transformation : un premier appel pour rien
		local nouveau, ids = appeler()
		if nouveau == nil then
			return nil
		end
		if ordonne then
			assert(type(nouveau) == "number" and nouveau % 1 == 0 and math.abs(nouveau) < 2 ^ 63, "entier attendu")
		else
			assert(type(ids) == "table" and #ids == 1, "UserId non associé à la clé (effacement RGPD)")
		end
		nouveau = stockable(nouveau, cle)
		if type(nouveau) == "table" then
			assert(#serde.encode("json", nouveau) <= LIMITE_VALEUR, "valeur au-delà de 4 Mo")
		end
		nuage:ecrire(nom, cle, nouveau)
		nuage.ecritures[nom .. "/" .. cle] = (nuage.ecritures[nom .. "/" .. cle] or 0) + 1
		if panne == "apres" then
			error("panne simulée du DataStore (déjà écrit)")
		end
		return stockable(nouveau, cle)
	end
	function m:GetSortedAsync(_, taille)
		attendre(nuage.latence)
		local liste = {}
		for cle, v in nuage.magasins[nom] or {} do
			table.insert(liste, { key = cle, value = v })
		end
		table.sort(liste, function(a, b)
			return a.value > b.value
		end)
		return {
			GetCurrentPage = function()
				return table.move(liste, 1, math.min(taille, #liste), 1, {})
			end,
		}
	end
	return m
end

---------------------------------------------------------------- Map et modèles

local function piece(nom, parent, position, taille)
	local p = instance("Part", nom, parent)
	p.CFrame, p.Size = CFrame.new(position), taille
	return p
end

local function modele(nom, parent, nomPiece)
	local m = instance("Model", nom, parent)
	m.PrimaryPart = piece(nomPiece, m, Vector3.zero, Vector3.new(6, 1, 6))
	return m
end

local function construireMap(s)
	local function etiqueter(i, tag)
		s.etiquettes[tag] = s.etiquettes[tag] or {}
		table.insert(s.etiquettes[tag], i)
		return i
	end
	local w = s.workspace
	local assets = instance("Folder", "Assets", s.services.ReplicatedStorage)
	for _, nom in { "Animaux", "Chaussures", "Charges", "Effets" } do
		instance("Folder", nom, assets)
	end
	for zone = 1, 20 do
		for r = 0, 8 do -- rang 0 : secret
			local m = modele(`Z{zone}R{r}`, assets.Animaux, "Corps")
			m:SetAttribute("Zone", zone)
			m:SetAttribute("Rang", r)
		end
		-- zones paires sans biome : le service Saut doit s'en passer
		local dossier = instance("Folder", "Zone" .. zone, w)
		if zone % 2 == 1 then
			dossier:SetAttribute("Biome", "Banquise")
		end
		for sous = 1, 3 do
			local k = 3 * (zone - 1) + sous - 1
			local sz = etiqueter(
				piece("SousZone", dossier, Vector3.new(40 + 60 * k, 0, 0), Vector3.new(60, 1, 80)),
				"SousZone"
			)
			sz:SetAttribute("Zone", zone)
			sz:SetAttribute("SousZone", sous)
		end
	end
	for k = 1, 3 do
		modele("Charge" .. k, assets.Charges, "Axe")
	end
	etiqueter(piece("AireSaut", w, Vector3.zero, Vector3.new(20, 1, 20)), "AireSaut")
	etiqueter(piece("RetourSpawn", w, Vector3.new(-30, 0, 0), Vector3.new(4, 1, 4)), "RetourSpawn")

	local machines = instance("Folder", "MachinesSquat", s.services.ServerStorage)
	for _, nom in s:config("Squat").MACHINES do
		local m = modele(nom, machines, "Socle")
		modele("Barre", m, "Axe")
	end
	for n = 1, 5 do
		local z = 200 * n
		local e = etiqueter(instance("Model", "Enclos" .. n, w), "Enclos")
		e:SetAttribute("Numero", n)
		piece("Sol", e, Vector3.new(-100, 0, z), Vector3.new(60, 1, 40))
		piece("Panneau", e, Vector3.new(-60, 5, z), Vector3.one)
		local poste = etiqueter(instance("Model", "PosteSquat", e), "PosteSquat")
		poste:SetAttribute("Enclos", n)
		piece("Emprise", poste, Vector3.new(-50, 0, z), Vector3.new(6, 1, 6))
		local stand = etiqueter(instance("Model", "Stand", w), "StandChaussures")
		stand:SetAttribute("Enclos", n)
		piece("ZoneInteraction", stand, Vector3.new(-50, 0, z + 60), Vector3.new(8, 1, 8))
	end
end

---------------------------------------------------------------- Serveur

local compile = {} -- [chemin] = bytecode (le même code sert à tous les tests)
local dossiers = {} -- [chemin] = contenu

-- Tables gardées en haut des fichiers du serveur : c'est là qu'un joueur parti peut rester en mémoire
local function suivre(source)
	return (
		source
			:gsub("\r\n", "\n")
			:gsub("\n(local (%w+)[^\n]-) = {}([^\n]*)", "\n%1 = __suivre(%2__, {})%3")
			:gsub("__suivre%((%w-)__,", '__suivre("%1",')
	)
end

-- Lu une fois, avant la simulation : les fonctions de fichiers de Lune mettent le fil en attente
local function lireSources(chemin)
	dossiers[chemin] = fs.readDir(chemin)
	for _, f in dossiers[chemin] do
		local c = chemin .. "/" .. f
		if fs.isDir(c) then
			lireSources(c)
		else
			local source = fs.readFile(c)
			compile[c] = luau.compile(if c:match("^src/server/") then suivre("\n" .. source) else source)
		end
	end
end
lireSources("src/server")
lireSources("src/shared")

local Serveur = {}
Serveur.__index = Serveur

local Aleatoire = {}
Aleatoire.__index = Aleatoire
function Aleatoire:NextNumber(a, b)
	return (a or 0) + math.random() * ((b or 1) - (a or 0))
end

local function arborescence(chemin, nom, parent)
	local dossier = dossiers[chemin]
	local i = instance(if dossier then "Folder" else "ModuleScript", nom, parent)
	donnees[i].chemin = chemin
	if dossier then
		for _, f in dossier do
			local base = f:match("^(.+)%.luau$")
			if dossiers[chemin .. "/" .. f] then
				arborescence(chemin .. "/" .. f, f, i)
			elseif base and not base:match("^init") then
				arborescence(chemin .. "/" .. f, base, i)
			end
		end
	end
	return i
end

-- Démarre un serveur de jeu. options.avantDemarrage(serveur) : appelée avant le code du jeu (joueur déjà là, module
-- modifié). options.nom : JobId.
function Nuage:serveur(options)
	options = options or {}
	local s = setmetatable({
		nuage = self,
		erreurs = {}, -- erreurs de script : le lanceur fait échouer le test s'il en reste
		avertissements = {},
		messages = {}, -- événements envoyés aux joueurs : { nom, joueur (nil : tous), args }
		expulses = {}, -- [userId] = raison
		suivies = {},
		etiquettes = {}, -- [tag] = objets de la map
		modules = {},
		fermetures = {},
		environnements = {},
		mort = false,
	}, Serveur)
	table.insert(self.serveurs, s)
	s.JobId = options.nom or ("serveur" .. #self.serveurs)

	local services = {}
	s.services = services
	for _, nom in { "ReplicatedStorage", "ServerStorage", "ServerScriptService", "Workspace", "Players" } do
		services[nom] = instance(nom, nom)
	end
	s.workspace = services.Workspace
	donnees[s.workspace].props.GetServerTimeNow = function()
		return EPOQUE + maintenant
	end
	local shared = arborescence("src/shared", "Shared", services.ReplicatedStorage)
	local server = arborescence("src/server", "Server", services.ServerScriptService)
	s.shared, s.server = shared, server

	local joueurs = donnees[services.Players]
	joueurs.props.GetPlayers = function()
		return services.Players:GetChildren()
	end
	joueurs.props.GetPlayerByUserId = function(_, id)
		for _, p in joueurs.enfants do
			if p.UserId == id then
				return p
			end
		end
		return nil
	end
	services.RunService = {
		IsStudio = function()
			return options.studio == true
		end,
		IsServer = function()
			return true
		end,
	}
	services.HttpService = {
		GenerateGUID = function()
			rang += 1
			return "guid-" .. rang
		end,
	}
	services.DataStoreService = {
		GetDataStore = function(_, nom)
			return magasin(self, nom, false)
		end,
		GetOrderedDataStore = function(_, nom)
			return magasin(self, nom, true)
		end,
	}
	services.CollectionService = {
		GetTagged = function(_, tag)
			return table.clone(s.etiquettes[tag] or {})
		end,
	}
	services.Debris = {
		AddItem = function(_, i, duree)
			planifier(maintenant + duree, s, function()
				i:Destroy()
			end)
		end,
	}
	services.PolicyService = {
		GetPolicyInfoForPlayerAsync = function(_, p)
			attendre(0.2)
			return { ArePaidRandomItemsRestricted = self.restreints[p.UserId] == true }
		end,
	}
	services.AnalyticsService = { LogOnboardingFunnelStepEvent = function() end }
	services.UserService = {
		GetUserInfosByUserIdsAsync = function(_, ids)
			attendre(0.2)
			local liste = {}
			for _, id in ids do
				table.insert(liste, { Id = id, DisplayName = "Joueur" .. id })
			end
			return liste
		end,
	}
	local marche = instance("MarketplaceService", "MarketplaceService")
	services.MarketplaceService = marche
	donnees[marche].props.UserOwnsGamePassAsync = function(_, userId, id)
		attendre(self.delaiPasse[id] or 0.2)
		if self.passesEnPanne then
			error("panne simulée de MarketplaceService")
		end
		return self.passes[userId] ~= nil and self.passes[userId][id] == true
	end
	donnees[marche].props.GetProductInfoAsync = function()
		attendre(0.2)
		return { PriceInRobux = 100 }
	end

	s.game = {
		JobId = s.JobId,
		GetService = function(_, nom)
			return services[nom] or error("service absent du faux Roblox : " .. nom)
		end,
		BindToClose = function(_, fn)
			table.insert(s.fermetures, fn)
		end,
	}
	s:config("Squat") -- vérifie que les modules se chargent avant de construire la map
	construireMap(s)
	-- Habillage et clôtures ne sont que du décor
	s:remplacer(shared.Util.HabillageAnimal, {
		creer = function(espece)
			local source = services.ReplicatedStorage.Assets.Animaux:FindFirstChild(espece)
			return source and source:Clone()
		end,
	})
	s:remplacer(server.Clotures, { construire = function() end })
	if options.avantDemarrage then
		options.avantDemarrage(s)
	end
	lancer(s, function()
		s:executer("src/server/init.server.luau", server)
	end)
	return s
end

function Serveur:executer(chemin, script)
	local ref = self
	local environnement = {
		game = self.game,
		workspace = self.workspace,
		script = script,
		require = function(m)
			return ref:require(m)
		end,
		__suivre = function(nom, t)
			table.insert(ref.suivies, { nom = `{script.Name}.{nom}`, table = t })
			return t
		end,
		Instance = { new = instance },
		Random = {
			new = function()
				return setmetatable({}, Aleatoire)
			end,
		},
		typeof = function(x)
			return if estInstance(x) then "Instance" else typeof(x)
		end,
		print = function() end,
		warn = function(...)
			local t = table.pack(...)
			for i = 1, t.n do
				t[i] = tostring(t[i])
			end
			table.insert(ref.avertissements, table.concat(t, " "))
		end,
		os = {
			time = function()
				return math.floor(EPOQUE + maintenant)
			end,
			clock = function()
				return 1000 + maintenant -- jamais 0 : un vrai serveur tourne depuis un moment
			end,
		},
		task = {
			wait = attendre,
			spawn = function(f, ...)
				return lancer(courant, f, ...)
			end,
			delay = function(n, f, ...)
				local args, serveur = table.pack(...), courant
				planifier(maintenant + n, serveur, function()
					lancer(serveur, f, table.unpack(args, 1, args.n))
				end)
			end,
		},
	}
	for nom, valeur in roblox do
		environnement[nom] = environnement[nom] or valeur
	end
	return luau.load(compile[chemin], { debugName = chemin, environment = environnement })()
end

function Serveur:require(module)
	if self.modules[module] == nil then
		self.modules[module] = self:executer(donnees[module].chemin, module)
	end
	return self.modules[module]
end

function Serveur:remplacer(module, valeur)
	self.modules[module] = valeur
end

function Serveur:config(nom)
	return self:require(self.shared.Config[nom])
end

function Serveur:service(nom)
	return self:require(self.server.Services[nom])
end

-- Joueurs ---------------------------------------------------------------------

function Serveur:arriver(userId)
	local s = self
	local p = instance("Player", "Joueur" .. userId)
	local d = donnees[p].props
	d.UserId, d.DisplayName = userId, "Joueur" .. userId
	d.Kick = function(_, raison)
		s.expulses[userId] = raison or ""
		planifier(maintenant, s, function()
			s:partir(p)
		end)
	end
	d.RequestStreamAroundAsync = function()
		attendre(0.05)
	end
	local perso = instance("Model", p.Name, s.workspace)
	perso.PrimaryPart = piece("HumanoidRootPart", perso, Vector3.new(-30, 3, 0), Vector3.new(2, 2, 1))
	instance("Humanoid", "Humanoid", perso).Health = 100
	d.Character = perso
	p.Parent = s.services.Players
	s.services.Players.PlayerAdded:tirer(p)
	return p
end

function Serveur:partir(p)
	if p.Parent == nil then
		return
	end
	self.services.Players.PlayerRemoving:tirer(p)
	p.Parent = nil
	if p.Character then
		p.Character:Destroy()
		p.Character = nil
	end
end

-- Arrivée, et attente du profil
function Serveur:jouer(userId)
	local p = self:arriver(userId)
	local fin = maintenant + 60
	while not self:service("Donnees").estCharge(p) and p.Parent and maintenant < fin do
		attendre(0.1)
	end
	attendre(1) -- passes, politique du pays
	return p
end

function Serveur:donnees(p)
	return self:service("Donnees").donnees(p)
end

function Serveur:argent(p)
	return p.leaderstats.Argent
end

-- Événement envoyé par le client du joueur
function Serveur:envoyer(p, nom, ...)
	self.services.ReplicatedStorage.Remotes[nom].OnServerEvent:tirer(p, ...)
end

function Methodes:FireClient(p, ...)
	assert(estInstance(p), "FireClient sans joueur")
	table.insert(courant.messages, { nom = self.Name, joueur = p, args = table.pack(...) })
end

function Methodes:FireAllClients(...)
	table.insert(courant.messages, { nom = self.Name, args = table.pack(...) })
end

-- Dernier message `nom` envoyé à ce joueur (ou à tous)
function Serveur:dernier(p, nom)
	for i = #self.messages, 1, -1 do
		local m = self.messages[i]
		if m.nom == nom and (m.joueur == p or m.joueur == nil) then
			return m.args
		end
	end
	return nil
end

function Serveur:placer(p, position)
	p.Character:PivotTo(CFrame.new(position))
end

function Serveur:surMachine(p)
	self:placer(p, Vector3.new(-50, 3, 200 * p:GetAttribute("Enclos")))
end

function Serveur:auStand(p)
	self:placer(p, Vector3.new(-50, 3, 200 * p:GetAttribute("Enclos") + 60))
end

-- Un saut complet depuis l'aire ; le joueur finit au spawn
function Serveur:sauter(p)
	self:placer(p, Vector3.new(0, 3, 0))
	self:envoyer(p, "LancerSaut")
	attendre(12)
	if p.Parent then
		self:placer(p, Vector3.new(-30, 3, 0))
	end
end

-- Donne un animal au joueur, sans passer par un saut
function Serveur:donner(p, espece, dansEnclos)
	local service = self:service("Enclos")
	local serveur = self
	lancer(self, function()
		service.ajouter(p, { espece = espece })
	end)
	if dansEnclos then
		local n = #serveur:donnees(p).animaux
		attendre(0.3)
		serveur:envoyer(p, "RangerAnimal", n, espece, nil, nil, true)
		attendre(0.1)
	end
end

-- Lance une fonction du jeu et attend sa réponse
function Serveur:appeler(fn, ...)
	local r, args = nil, table.pack(...)
	lancer(self, function()
		r = table.pack(fn(table.unpack(args, 1, args.n)))
	end)
	local fin = maintenant + 120
	while not r and maintenant < fin and not self.mort do
		attendre(0.05)
	end
	assert(r or self.mort, "fonction du jeu sans réponse après 120 s")
	if r then
		return table.unpack(r, 1, r.n)
	end
	return nil
end

-- Achats ------------------------------------------------------------------------

-- Présente un reçu au serveur ; confirmé, il quitte la liste du nuage
function Serveur:presenter(recu)
	local decision = self:appeler(self.services.MarketplaceService.ProcessReceipt, recu.infos)
	if tostring(decision):match("PurchaseGranted") then
		local i = table.find(self.nuage.recus, recu)
		if i then
			table.remove(self.nuage.recus, i)
		end
		recu.confirme = true
	end
	return recu.confirme == true
end

function Serveur:acheter(p, cle)
	local produit = self:config("Produits").LISTE[cle]
	rang += 1
	local recu = {
		userId = p.UserId,
		infos = {
			PlayerId = p.UserId,
			ProductId = produit.id,
			PurchaseId = "achat-" .. rang,
			CurrencySpent = produit.prix,
			CurrencyType = roblox.Enum.CurrencyType.Robux,
		},
	}
	table.insert(self.nuage.recus, recu)
	return self:presenter(recu), recu
end

-- Roblox représente les reçus en attente quand le joueur revient
function Serveur:representer(p)
	for _, recu in table.clone(self.nuage.recus) do
		if recu.userId == p.UserId then
			self:presenter(recu)
		end
	end
end

-- Fin du serveur ------------------------------------------------------------------

-- Arrêt normal : Roblox attend les fonctions BindToClose, 30 s au plus. Renvoie vrai si elles ont fini à temps.
function Serveur:eteindre()
	local restantes = #self.fermetures
	for _, fn in self.fermetures do
		lancer(self, function()
			fn()
			restantes -= 1
		end)
	end
	local limite = maintenant + 30
	while restantes > 0 and maintenant < limite do
		attendre(0.05)
	end
	self.mort = true
	return restantes == 0
end

-- Plantage : plus rien ne s'exécute, rien n'est sauvegardé
function Serveur:planter()
	self.mort = true
end

-- Mémoire --------------------------------------------------------------------------

-- Tables du serveur qui gardent encore cet objet (clé, valeur, ou valeur d'une fiche)
function Serveur:traces(objet)
	local noms = {}
	for _, t in self.suivies do
		local function voir(x, profondeur)
			if x == objet then
				return true
			elseif type(x) ~= "table" or estInstance(x) or profondeur == 0 then
				return false
			end
			for k, v in x do
				if voir(k, profondeur - 1) or voir(v, profondeur - 1) then
					return true
				end
			end
			return false
		end
		if voir(t.table, 4) then
			table.insert(noms, t.nom)
		end
	end
	return noms
end

-- Fils d'exécution en attente (une boucle oubliée après un départ en laisse un de plus)
function Serveur:filsEnAttente()
	local n = 0
	for _, e in tas do
		if e.serveur == self then
			n += 1
		end
	end
	return n
end

return Monde
