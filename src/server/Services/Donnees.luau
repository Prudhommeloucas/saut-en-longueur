-- Données des joueurs : chargement, sauvegarde, migrations (Réalisation/Sauvegarde.md).
-- Repris du DataService du jeu terminé (testé en ligne le 2026-10-13) à T-301.
-- Verrou de session dans la valeur : _verrou = { serveur = JobId, session, heure }, lu et écrit dans le même UpdateAsync.
-- Chargement : reprend un verrou expiré ou posé par ce serveur (session précédente terminée, cf. file par joueur).
-- Sauvegarde et libération : n'écrivent que si _verrou.session est celui de la session ;
-- l'autosauvegarde rafraîchit _verrou.heure, la sauvegarde finale le retire.
-- Les autres services lisent et modifient les leaderstats et les attributs ; ce service les recopie dans le profil.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local DonneesConfig = require(Config:WaitForChild("Donnees"))
local Textes = require(Config:WaitForChild("Textes"))

type Chargement = "ok" | "verrouille" | "illisible" | "erreur"
type Sauvegarde = "ok" | "perdue" | "erreur"

local Donnees = {}

-- Migrations numérotées : MIGRATIONS[n] fait passer les données de la version n à n + 1.
local MIGRATIONS: { [number]: (data: any) -> () } = {}

-- v1 → v2 (T-309, 2026-12-10) : retrait de l'ancien jeu (stade et compagnons, D-31) : stats, équipement,
-- compagnons, gemmes, œufs ouverts, et pages d'œufs et chance aux œufs de l'index (seules les pages « zone:N » restent).
MIGRATIONS[1] = function(data)
	data.stats = nil
	data.equipement = nil
	data.compagnons = nil
	data.gemmes = nil
	data.oeufsOuverts = nil
	local index = data.index
	if type(index) == "table" then
		index.chance = nil
		if type(index.pages) == "table" then
			for cle in index.pages do
				if type(cle) ~= "string" or not cle:match("^zone:%d+$") then
					index.pages[cle] = nil
				end
			end
		end
	end
end

-- Espèces remplacées : les animaux déjà attrapés et les cases de l'index passent au nouveau nom (noms[ancien] = nouveau)
local function renommerEspeces(data: any, noms: { [string]: string })
	if type(data.animaux) == "table" then
		for _, a in data.animaux do
			if type(a) == "table" and noms[a.espece] then
				a.espece = noms[a.espece]
			end
		end
	end
	local trouves = type(data.index) == "table" and data.index.trouves
	if type(trouves) == "table" then
		for ancien, nouveau in noms do
			local a, n = trouves[ancien], trouves[nouveau]
			if type(a) == "table" and type(n) == "table" then
				-- les deux noms déjà trouvés : garder toutes les variantes
				for variante, v in a do
					n[variante] = v
				end
			elseif a then
				trouves[nouveau] = n or a
			end
			trouves[ancien] = nil
		end
	end
end

-- v2 → v3 (T-410, 2026-12-12) : deux créatures de la zone 11 remplacées (D-53)
MIGRATIONS[2] = function(data)
	renommerEspeces(data, { Griffon = "DragonCerfVolant", BaleineDesNuages = "ColosseDeNuage" })
end

-- v3 → v4 (T-410, 2026-12-17) : onze créatures des zones 12 à 20 remplacées (D-55)
MIGRATIONS[3] = function(data)
	renommerEspeces(data, {
		DragonChocolat = "DragonReglisse",
		HippoGlace = "GolemPieceMontee",
		PanthereAmethyste = "LionPrisme",
		MammouthDeCristal = "HydreDeCristal",
		LionDeLOrage = "KirinDOrage",
		BisonTonnerre = "ManticoreDOrage",
		RenardTroisQueues = "RenardNeufQueues",
		ElephantDeGuerre = "MammouthCitadelle",
		OrqueDeNeptune = "HippocampeDeNeptune",
		GuepardSupernova = "CapricorneStellaire",
		NarvalCosmique = "DragonGalaxie",
	})
end

local magasin: DataStore? = nil
local profils: { [Player]: any } = {} -- [player] = profil chargé (la table sauvegardée)
local sessions: { [Player]: string } = {} -- verrou posé par le chargement de ce joueur (absent en fictif)
local lectureSeule: { [Player]: boolean } = {} -- profil plus récent que le code (retour en arrière) : jamais écrit
-- File par joueur : une seule opération DataStore à la fois pour un UserId sur ce serveur (chargement,
-- sauvegarde, libération). Un retour sur ce serveur attend la fin de la session précédente ; l'arrêt du
-- serveur attend que toutes les files soient vides.
local files: { [number]: { thread } } = {}
local fermeture = false -- arrêt du serveur en cours : un chargement qui aboutit libère le verrou
local auChargement = {} -- fonctions appelées quand un joueur est chargé
local auDepart = {} -- fonctions appelées à la fin de sa session, profil encore lisible
local horloges: { [Player]: number } = {} -- os.clock() du dernier ajout au temps de jeu (H-026)

local function fictif(): boolean
	return RunService:IsStudio() and DonneesConfig.MODE_STUDIO == "fictif"
end

local function copie(valeur: any): any
	if type(valeur) ~= "table" then
		return valeur
	end
	local t = {}
	for k, v in valeur do
		t[k] = copie(v)
	end
	return t
end

-- Ajoute les clés manquantes, récursivement, sans écraser l'existant.
local function completer(cible: any, modele: any)
	for cle, defaut in modele do
		local actuel = cible[cle]
		if actuel == nil then
			cible[cle] = copie(defaut)
		elseif type(actuel) == "table" and type(defaut) == "table" then
			completer(actuel, defaut)
		end
	end
end

-- Première clé du profil qui n'a pas le type attendu par le modèle, ou nil si tout est bon
local function cleAbimee(profil: any, modele: any): string?
	for nom, defaut in modele do
		if type(profil[nom]) ~= type(defaut) then
			return nom
		end
		local dedans = if type(defaut) == "table" then cleAbimee(profil[nom], defaut) else nil
		if dedans then
			return nom .. "." .. dedans
		end
	end
	return nil
end

local function cle(userId: number): string
	return DonneesConfig.PREFIXE_CLE .. userId
end

local function patienter(tentative: number)
	task.wait(DonneesConfig.ATTENTE_BASE * 2 ^ (tentative - 1) + math.random() * DonneesConfig.ALEA)
end

local function leMagasin(): DataStore?
	if magasin then
		return magasin
	end
	local ok, resultat = pcall(function()
		return DataStoreService:GetDataStore(DonneesConfig.MAGASIN)
	end)
	if ok then
		magasin = resultat
	else
		warn(`[Donnees] GetDataStore a échoué : {resultat}`)
	end
	return magasin
end

local function entrer(userId: number)
	local file = files[userId]
	if file then
		table.insert(file, coroutine.running())
		coroutine.yield()
	else
		files[userId] = {}
	end
end

local function sortir(userId: number)
	local file = files[userId]
	if file and #file > 0 then
		task.spawn(table.remove(file, 1) :: thread)
	else
		files[userId] = nil
	end
end

-- Verrou d'un autre serveur encore valide. Un verrou de ce serveur vient d'une session terminée (le chargement
-- passe après elle dans la file du joueur) : il est repris. En Studio, JobId vaut "" à chaque Play.
local function verrouAutre(verrou: any, maintenant: number): boolean
	return type(verrou) == "table"
		and verrou.serveur ~= game.JobId
		and type(verrou.heure) == "number"
		and maintenant - verrou.heure < DonneesConfig.EXPIRATION_VERROU
end

local function possedeVerrou(valeur: any, session: string): boolean
	return type(valeur) == "table" and type(valeur._verrou) == "table" and valeur._verrou.session == session
end

-- Une tentative : lit la valeur et pose le verrou dans la même transformation.
-- La transformation ne touche que _verrou ; le reste est renvoyé tel quel (même un profil plus récent).
local function chargerUneFois(userId: number, session: string): (Chargement, any, boolean)
	local ds = leMagasin()
	if not ds then
		return "erreur", nil, false
	end
	local issue: Chargement = "erreur"
	local neuf = false
	local ok, resultat = pcall(function()
		return ds:UpdateAsync(cle(userId), function(actuel: any, infos: DataStoreKeyInfo?): ...any
			-- Peut être appelée plusieurs fois : tout est recalculé à chaque appel.
			local maintenant = os.time()
			neuf = actuel == nil
			if neuf then
				actuel = copie(DonneesConfig.MODELE)
				actuel.creeLe = maintenant
			elseif type(actuel) ~= "table" then
				issue = "illisible"
				return nil
			elseif verrouAutre(actuel._verrou, maintenant) then
				issue = "verrouille"
				return nil
			end
			actuel._verrou = { serveur = game.JobId, session = session, heure = maintenant }
			issue = "ok"
			-- UserId associé (effacement RGPD) ; les métadonnées non renvoyées seraient effacées.
			return actuel, { userId }, if infos then infos:GetMetadata() else nil
		end)
	end)
	if not ok then
		warn(`[Donnees] UpdateAsync (chargement) a échoué pour {cle(userId)} : {resultat}`)
		return "erreur", nil, false
	end
	if issue ~= "ok" then
		return issue, nil, false
	end
	return "ok", resultat, neuf
end

-- Retire _verrou seulement s'il appartient à cette session.
local function libererVerrou(userId: number, session: string): boolean
	local ds = leMagasin()
	if not ds then
		return false
	end
	for tentative = 1, DonneesConfig.TENTATIVES do
		local ok, err = pcall(function()
			ds:UpdateAsync(cle(userId), function(actuel: any, infos: DataStoreKeyInfo?): ...any
				if not possedeVerrou(actuel, session) then
					return nil
				end
				actuel._verrou = nil
				return actuel, { userId }, if infos then infos:GetMetadata() else nil
			end)
		end)
		if ok then
			return true
		end
		warn(`[Donnees] libération du verrou {cle(userId)}, tentative {tentative}/{DonneesConfig.TENTATIVES} : {err}`)
		if tentative < DonneesConfig.TENTATIVES then
			patienter(tentative)
		end
	end
	return false
end

-- Hors transformation, sur une copie : migrations, puis clés manquantes. nil si le profil est inutilisable.
local function preparer(player: Player, brut: any): any
	local data = copie(brut)
	data._verrou = nil
	local version = data.version
	if type(version) ~= "number" then
		warn(`[Donnees] {cle(player.UserId)} : version invalide ({version})`)
		return nil
	end
	if version > DonneesConfig.VERSION then
		warn(
			`[Donnees] {cle(player.UserId)} : profil v{version} plus récent que le code (v{DonneesConfig.VERSION}), lecture seule`
		)
		lectureSeule[player] = true
	else
		while data.version < DonneesConfig.VERSION do
			local migrer = MIGRATIONS[data.version]
			if not migrer then
				warn(`[Donnees] {cle(player.UserId)} : aucune migration depuis v{data.version}`)
				return nil
			end
			local ok, err = pcall(migrer, data)
			if not ok then
				warn(`[Donnees] {cle(player.UserId)} : migration v{data.version} a échoué : {err}`)
				return nil
			end
			data.version += 1
		end
	end
	completer(data, DonneesConfig.MODELE)
	-- Un type faux ferait planter les services en pleine partie : mieux vaut renvoyer le joueur, profil intact
	local abimee = cleAbimee(data, DonneesConfig.MODELE)
	if abimee then
		warn(`[Donnees] {cle(player.UserId)} : profil abîmé, type inattendu pour « {abimee} »`)
		return nil
	end
	return data
end

-- Appelée dans la file du joueur. Pose sessions[player] en mode réel.
local function charger(player: Player): any
	if fictif() then
		local data = copie(DonneesConfig.MODELE)
		data.creeLe = os.time()
		return data
	end
	local userId = player.UserId
	local session = HttpService:GenerateGUID(false)
	sessions[player] = session
	-- Une erreur peut cacher une écriture réussie : le verrou de cette session a pu être posé.
	local erreurVue = false
	for tentative = 1, DonneesConfig.TENTATIVES do
		local issue, brut, neuf = chargerUneFois(userId, session)
		if issue == "ok" then
			local data = preparer(player, brut)
			if not data then
				libererVerrou(userId, session)
				return nil
			end
			if neuf then
				print(`[Donnees] {cle(userId)} : nouveau profil`)
			else
				print(`[Donnees] {cle(userId)} : profil chargé (créé le {data.creeLe}, {data.pieces} pièces)`)
			end
			return data
		elseif issue == "illisible" then
			warn(`[Donnees] {cle(userId)} : valeur stockée illisible, chargement abandonné`)
			break
		elseif issue == "erreur" then
			erreurVue = true
		end
		warn(`[Donnees] chargement {cle(userId)}, tentative {tentative}/{DonneesConfig.TENTATIVES} : {issue}`)
		if not player.Parent then
			break
		end
		if tentative < DonneesConfig.TENTATIVES then
			patienter(tentative)
		end
	end
	if erreurVue then
		libererVerrou(userId, session)
	end
	return nil
end

-- Une tentative d'écriture. "perdue" : le verrou n'est plus à cette session, ne rien écrire ni réessayer.
local function sauverUneFois(userId: number, session: string, data: any, finale: boolean): Sauvegarde
	local ds = leMagasin()
	if not ds then
		return "erreur"
	end
	local issue: Sauvegarde = "erreur"
	local ok, err = pcall(function()
		ds:UpdateAsync(cle(userId), function(actuel: any, infos: DataStoreKeyInfo?): ...any
			if not possedeVerrou(actuel, session) then
				issue = "perdue"
				return nil
			end
			data._verrou = if finale then nil else { serveur = game.JobId, session = session, heure = os.time() }
			issue = "ok"
			return data, { userId }, if infos then infos:GetMetadata() else nil
		end)
	end)
	if not ok then
		warn(`[Donnees] UpdateAsync (sauvegarde) a échoué pour {cle(userId)} : {err}`)
		return "erreur"
	end
	return issue
end

local function ecrireAvecReessais(userId: number, session: string, data: any, finale: boolean): Sauvegarde
	for tentative = 1, DonneesConfig.TENTATIVES do
		local issue = sauverUneFois(userId, session, data, finale)
		if issue == "ok" then
			return "ok"
		elseif issue == "perdue" then
			warn(`[Donnees] {cle(userId)} : verrou perdu, sauvegarde annulée`)
			return "perdue"
		end
		warn(`[Donnees] sauvegarde {cle(userId)}, tentative {tentative}/{DonneesConfig.TENTATIVES} : {issue}`)
		if tentative < DonneesConfig.TENTATIVES then
			patienter(tentative)
		end
	end
	return "erreur"
end

-- Ajoute au profil le temps passé en jeu depuis le dernier ajout (H-026)
local function compterTemps(player: Player)
	local data = profils[player]
	local depuis = horloges[player]
	if not (data and depuis) then
		return
	end
	local maintenant = os.clock()
	data.tempsDeJeu = (data.tempsDeJeu or 0) + (maintenant - depuis)
	horloges[player] = maintenant
end

-- Recopie l'état visible du joueur (leaderstats, attributs) dans son profil
local function ecrire(player: Player)
	compterTemps(player)
	local data = profils[player]
	local ls = player:FindFirstChild("leaderstats")
	if not (data and ls) then
		return
	end
	data.pieces = ls["Argent"].Value
	data.record = player:GetAttribute("Record") or data.record
end

-- Renvoie (sauvegardé, verrou perdu). La file du joueur est prise pendant toute l'écriture.
local function sauverProfil(
	player: Player,
	data: any,
	session: string,
	finale: boolean,
	seule: boolean
): (boolean, boolean)
	local userId = player.UserId
	entrer(userId)
	local genre = if finale then "finale" else "auto"
	local sauve, perdue = false, false
	if not finale and profils[player] == nil then
		-- Sauvegarde finale lancée pendant l'attente : ne rien réécrire.
		sauve = false
	elseif seule then
		if finale then
			warn(`[Donnees] {cle(userId)} : lecture seule, profil non sauvegardé, verrou libéré`)
			sauve = libererVerrou(userId, session)
		end
	else
		-- Copie figée : le profil peut changer pendant l'attente d'UpdateAsync.
		local figee = copie(data)
		figee.derniereSauvegarde = os.time()
		local issue = ecrireAvecReessais(userId, session, figee, finale)
		sauve, perdue = issue == "ok", issue == "perdue"
		if sauve then
			data.derniereSauvegarde = figee.derniereSauvegarde
			print(`[Donnees] {cle(userId)} : sauvegarde {genre} OK ({figee.pieces} pièces)`)
		else
			warn(`[Donnees] {cle(userId)} : sauvegarde {genre} échouée`)
		end
	end
	sortir(userId)
	return sauve, perdue
end

local function sauvegarder(player: Player, finale: boolean): (boolean, boolean)
	local data = profils[player]
	if not data then
		-- Pas chargé, ou sauvegarde finale déjà lancée.
		return false, false
	end
	ecrire(player)
	-- Lus avant toute attente : la sauvegarde finale peut terminer la session pendant l'attente de la file.
	local seule = lectureSeule[player] == true
	local session = sessions[player]
	if finale then
		for _, fn in auDepart do
			task.spawn(fn, player)
		end
		-- Avant toute attente : plus aucune modification du profil ni seconde sauvegarde finale.
		profils[player] = nil
		horloges[player] = nil
	end
	local sauve, perdue = fictif(), false -- fictif : rien à écrire
	if session then
		sauve, perdue = sauverProfil(player, data, session, finale, seule)
	end
	if finale then
		sessions[player] = nil
		lectureSeule[player] = nil
	end
	return sauve, perdue
end

local function afficher(player: Player, data)
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	-- NumberValue : un IntValue repasse à 0 au-delà de 9,2 × 10¹⁸, et les revenus montent à 10²² $/s (D-28)
	local pieces = Instance.new("NumberValue")
	pieces.Name = "Argent"
	pieces.Value = data.pieces
	pieces.Parent = ls
	local record = Instance.new("IntValue")
	record.Name = "Record (m)"
	record.Value = math.floor(data.record)
	record.Parent = ls
	ls.Parent = player

	player:SetAttribute("Record", data.record)

	pieces.Changed:Connect(function()
		ecrire(player)
	end)
	player.AttributeChanged:Connect(function()
		ecrire(player)
	end)
end

local function autosauvegarde(player: Player)
	-- Premier délai au hasard : étale les écritures des joueurs arrivés ensemble.
	task.wait(math.random() * DonneesConfig.AUTOSAUVEGARDE)
	while profils[player] do
		local _, perdue = sauvegarder(player, false)
		if perdue then
			-- Session reprise ailleurs : la sauvegarde finale lancée par l'expulsion n'écrira rien.
			player:Kick(Textes.DONNEES_AILLEURS)
			return
		end
		task.wait(DonneesConfig.AUTOSAUVEGARDE)
	end
end

local function arrivee(player: Player)
	local userId = player.UserId
	-- Attend la fin des opérations de la session précédente de ce joueur sur ce serveur.
	entrer(userId)
	local data = if player.Parent and not fermeture then charger(player) else nil
	if not player.Parent or fermeture then
		-- Parti pendant le chargement, ou arrêt du serveur : ne rien sauvegarder, mais rendre le verrou pris.
		local session = sessions[player]
		if data and session then
			libererVerrou(userId, session)
		end
		sessions[player] = nil
		lectureSeule[player] = nil
		sortir(userId)
		return
	end
	if not data then
		-- On ne joue jamais sans ses données : un profil vide écraserait la vraie sauvegarde.
		sessions[player] = nil
		lectureSeule[player] = nil
		sortir(userId)
		player:Kick(Textes.DONNEES_INDISPONIBLES)
		return
	end
	afficher(player, data)
	profils[player] = data
	horloges[player] = os.clock()
	sortir(userId)
	if not fictif() then
		task.spawn(autosauvegarde, player)
	end
	for _, fn in auChargement do
		task.spawn(fn, player)
	end
end

-- Sauvegardes finales en parallèle, puis attente de toutes les opérations en cours (Roblox laisse 30 s).
local function arret()
	if fictif() then
		return
	end
	fermeture = true
	local joueurs = Players:GetPlayers()
	print(`[Donnees] arrêt du serveur : {#joueurs} joueur(s) à sauvegarder`)
	for _, player in joueurs do
		task.spawn(sauvegarder, player, true)
	end
	-- Sauvegardes finales, mais aussi chargements en cours (libération de leur verrou) et autosauvegardes.
	while next(files) do
		task.wait()
	end
	print("[Donnees] arrêt du serveur : sauvegardes terminées")
end

---------------------------------------------------------------- Interface

function Donnees.estCharge(player: Player): boolean
	return profils[player] ~= nil
end

-- Données sauvegardées du joueur (à modifier directement), ou nil s'il n'est pas chargé.
-- Pour ce qui a un attribut ou une leaderstat (pièces, stats…), passer par l'attribut : il est recopié ici.
function Donnees.donnees(player: Player)
	return profils[player]
end

-- Temps passé en jeu par le joueur, en secondes, toutes sessions comprises (H-026) ; 0 s'il n'est pas chargé
function Donnees.tempsDeJeu(player: Player): number
	compterTemps(player)
	local data = profils[player]
	return if data then data.tempsDeJeu or 0 else 0
end

-- Appelle fn(player) pour chaque joueur chargé, déjà présent ou à venir
function Donnees.auChargement(fn: (Player) -> ())
	table.insert(auChargement, fn)
	for player in profils do
		task.spawn(fn, player)
	end
end

-- Appelle fn(player) à la fin de la session de chaque joueur chargé (départ ou arrêt du serveur). Le profil n'est lisible
-- que jusqu'à la première attente de fn. PlayerRemoving ne convient pas : le profil peut y être déjà fermé (ordre des
-- connexions).
function Donnees.auDepart(fn: (Player) -> ())
	table.insert(auDepart, fn)
end

-- Sauvegarde tout de suite (après un achat en Robux, par exemple). Bloque jusqu'à la fin ; vrai si c'est écrit.
function Donnees.sauvegarderAsync(player: Player): boolean
	local sauve, perdue = sauvegarder(player, false)
	if perdue then
		player:Kick(Textes.DONNEES_AILLEURS)
	end
	return sauve
end

function Donnees.demarrer()
	if fictif() then
		warn("[Donnees] Studio en mode fictif : profil neuf à chaque Play, rien n'est sauvegardé")
	else
		print(`[Donnees] magasin "{DonneesConfig.MAGASIN}", serveur "{game.JobId}"`)
	end
	Players.PlayerAdded:Connect(arrivee)
	Players.PlayerRemoving:Connect(function(player)
		-- Sans effet si le joueur n'est pas chargé ou si l'arrêt du serveur a déjà lancé sa sauvegarde finale.
		sauvegarder(player, true)
	end)
	game:BindToClose(arret)
	for _, player in Players:GetPlayers() do
		task.spawn(arrivee, player)
	end
end

return Donnees
