-- Classements (T-504, D-33 ; H-026) : quatre classements mondiaux, record, revenu par seconde, temps de jeu et Robux
-- dépensés, affichés sur les panneaux du spawn (Workspace.Classements, modèles tagués « Classement », attribut
-- Type = "Record", "Revenu", "Temps" ou "Robux" ; panneaux construits par assets/plans/classements.luau).
--   - Écriture : toutes les ECRITURE secondes et au départ du joueur, son score s'il a monté depuis la dernière
--     écriture (attribut Record en mètres, attribut RevenuParSeconde du service Enclos, tempsDeJeu et robuxDepenses
--     du profil).
--   - Stockage : OrderedDataStore n'accepte que des entiers. Record : Nombres.cleDistance (centimètres, puis un
--     logarithme). Revenu : Nombres.cleGrand (logarithme × PRECISION_REVENU), pour les revenus jusqu'à 10^30.
--     Temps : secondes entières. Robux : tels quels.
--   - Lecture : toutes les LECTURE secondes, les dix premiers de chaque classement, écrits dans le SurfaceGui
--     « Tableau » de l'écran du panneau (rang, tête de l'avatar, nom affiché, valeur).
-- En Studio, les magasins ont le suffixe SUFFIXE_STUDIO (Config/Classements).
local DataStoreService = game:GetService("DataStoreService")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserService = game:GetService("UserService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"):WaitForChild("Classements"))
local Textes = require(Shared:WaitForChild("Config"):WaitForChild("Textes"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Donnees = require(script.Parent.Donnees)

local Classements = {}

type Type = "Record" | "Revenu" | "Temps" | "Robux"
local TYPES: { Type } = { "Record", "Revenu", "Temps", "Robux" }

local magasins: { [string]: OrderedDataStore } = {}
local ecrits: { [Player]: { [string]: number } } = {} -- dernière clé écrite par joueur et par classement
local ecrituresEnCours = 0 -- l'arrêt du serveur attend qu'il n'y en ait plus
local noms: { [number]: string } = {} -- nom affiché par UserId (cache)

local function magasin(t: Type): OrderedDataStore?
	if magasins[t] then
		return magasins[t]
	end
	local nom = Config.MAGASINS[t] .. (if RunService:IsStudio() then Config.SUFFIXE_STUDIO else "")
	local ok, resultat = pcall(function()
		return DataStoreService:GetOrderedDataStore(nom)
	end)
	if not ok then
		warn(`[Classements] GetOrderedDataStore {nom} a échoué : {resultat}`)
		return nil
	end
	magasins[t] = resultat
	return resultat
end

-- Clé entière du score actuel d'un joueur
local function cle(player: Player, t: Type): number
	if t == "Record" then
		local r = player:GetAttribute("Record")
		return Nombres.cleDistance(if type(r) == "number" then r else 0)
	elseif t == "Temps" then
		return math.floor(Donnees.tempsDeJeu(player))
	elseif t == "Robux" then
		local d = Donnees.donnees(player)
		return math.floor(if d and type(d.robuxDepenses) == "number" then d.robuxDepenses else 0)
	end
	local r = player:GetAttribute("RevenuParSeconde")
	return Nombres.cleGrand(if type(r) == "number" then r else 0, Config.PRECISION_REVENU)
end

-- Durée de jeu : « 45 min », « 2 h 05 », « 3 h », « 1 j 4 h » (comme l'écran du retour)
local function duree(secondes: number): string
	local minutes = math.floor(secondes / 60)
	local heures = math.floor(minutes / 60)
	if heures >= 24 then
		return string.format(Textes.DUREE_J, heures // 24, heures % 24)
	elseif heures >= 1 then
		local reste = minutes % 60
		return if reste == 0
			then string.format(Textes.DUREE_H_PILE, heures)
			else string.format(Textes.DUREE_H, heures, reste)
	end
	return string.format(Textes.DUREE_MIN, math.max(1, minutes))
end

-- Texte de la valeur affichée d'après une clé
local function valeur(t: Type, c: number): string
	if t == "Record" then
		return Nombres.distance(Nombres.depuisCleDistance(c))
	elseif t == "Temps" then
		return duree(c)
	elseif t == "Robux" then
		return string.format(Textes.CLASSEMENT_ROBUX, Nombres.abreger(c))
	end
	return string.format(Textes.ANIMAUX_REVENU, Nombres.abreger(Nombres.depuisCleGrand(c, Config.PRECISION_REVENU), 1))
end

-- Écrit les scores de `player` qui ont monté depuis la dernière écriture
local function ecrire(player: Player)
	if not Donnees.estCharge(player) then
		return
	end
	local deja = ecrits[player] or {}
	ecrits[player] = deja
	-- Toutes les clés avant la première attente : au départ du joueur, son profil n'est plus lisible ensuite
	local cles = {}
	for _, t in TYPES do
		cles[t] = cle(player, t)
	end
	ecrituresEnCours += 1
	for _, t in TYPES do
		local c = cles[t]
		local m = magasin(t)
		if m and c > 0 and c > (deja[t] or 0) then
			local ok, err = pcall(function()
				-- UpdateAsync : ne descend jamais un score plus haut écrit par un autre serveur
				m:UpdateAsync(tostring(player.UserId), function(ancien)
					if type(ancien) == "number" and ancien >= c then
						return nil
					end
					return c
				end)
			end)
			if ok then
				deja[t] = c
			else
				warn(`[Classements] écriture {t} de {player.Name} : {err}`)
			end
		end
	end
	ecrituresEnCours -= 1
end

-- Noms affichés des UserId qui manquent au cache (un seul appel pour la liste)
local function chargerNoms(ids: { number })
	local manquants = {}
	for _, id in ids do
		if not noms[id] then
			local p = Players:GetPlayerByUserId(id)
			if p then
				noms[id] = p.DisplayName
			else
				table.insert(manquants, id)
			end
		end
	end
	if #manquants == 0 then
		return
	end
	local ok, infos = pcall(function()
		return UserService:GetUserInfosByUserIdsAsync(manquants)
	end)
	if ok and type(infos) == "table" then
		for _, info in infos do
			noms[info.Id] = info.DisplayName
		end
	end
end

local function panneaux(t: Type): { Model }
	local liste = {}
	for _, m in CollectionService:GetTagged("Classement") do
		if m:IsA("Model") and m:GetAttribute("Type") == t then
			table.insert(liste, m)
		end
	end
	return liste
end

-- Écrit les dix premiers dans les panneaux du classement
local function afficher(t: Type, premiers: { { key: string, value: number } })
	local ids = {}
	for _, e in premiers do
		table.insert(ids, tonumber(e.key) :: number)
	end
	chargerNoms(ids)
	for _, m in panneaux(t) do
		local ecran = m:FindFirstChild("Ecran")
		local tableau = ecran and ecran:FindFirstChild("Tableau")
		if not tableau then
			continue
		end
		for i = 1, Config.TAILLE do
			local ligne = tableau:FindFirstChild("Ligne" .. i) :: Frame?
			if not ligne then
				continue
			end
			local e = premiers[i]
			ligne.Visible = e ~= nil
			if e then
				local id = tonumber(e.key) :: number
				local nom = ligne:FindFirstChild("Nom") :: TextLabel?
				local val = ligne:FindFirstChild("Valeur") :: TextLabel?
				local avatar = ligne:FindFirstChild("Avatar") :: ImageLabel?
				if nom then
					nom.Text = noms[id] or ("#" .. e.key)
				end
				if val then
					val.Text = valeur(t, e.value)
				end
				if avatar then
					avatar.Image = `rbxthumb://type=AvatarHeadShot&id={id}&w=150&h=150`
				end
			end
		end
		local vide = tableau:FindFirstChild("Vide") :: TextLabel?
		if vide then
			vide.Visible = #premiers == 0
		end
	end
end

local function lire()
	for _, t in TYPES do
		local m = magasin(t)
		if not m then
			continue
		end
		local ok, resultat = pcall(function()
			return m:GetSortedAsync(false, Config.TAILLE):GetCurrentPage()
		end)
		if ok then
			afficher(t, resultat)
		else
			warn(`[Classements] lecture {t} : {resultat}`)
		end
	end
end

function Classements.demarrer()
	Donnees.auDepart(function(player)
		ecrire(player)
		ecrits[player] = nil
	end)
	game:BindToClose(function()
		for _, player in Players:GetPlayers() do
			task.spawn(ecrire, player)
		end
		while ecrituresEnCours > 0 do
			task.wait()
		end
	end)
	-- Écritures : premier passage peu après l'arrivée (profil chargé), puis toutes les ECRITURE secondes
	Donnees.auChargement(function(player)
		task.delay(Config.PREMIERE_ECRITURE, function()
			ecrire(player)
			lire() -- le joueur se voit tout de suite s'il entre dans les dix premiers
		end)
	end)
	task.spawn(function()
		while true do
			task.wait(Config.ECRITURE)
			for _, player in Players:GetPlayers() do
				task.spawn(ecrire, player)
			end
		end
	end)
	-- Lectures : tout de suite (panneaux vides sinon), puis toutes les LECTURE secondes
	task.spawn(function()
		while true do
			lire()
			task.wait(Config.LECTURE)
		end
	end)
end

return Classements
