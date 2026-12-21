-- Guide (T-801) : premières minutes guidées d'un joueur neuf. Voir Conception/Premières minutes.md et Config/Guide.
--   - Le profil garde l'étape (guide : 0 pas commencé, 1 à 9 en cours, Guide.FIN fini). Un profil qui a déjà joué
--     (captures, animaux ou squats) passe à la fin au chargement : les anciens joueurs ne voient rien.
--   - Toutes les Guide.INTERVALLE secondes, le serveur regarde ce que le joueur a fait (profil et attributs posés par
--     les autres services) et passe les étapes faites, plusieurs d'un coup si le joueur a pris de l'avance.
--   - Il pose sur le joueur EtapeGuide (l'étape en cours, Guide.FIN au moment où le guide se termine, absent sinon)
--     et GuidePret (vrai quand la consigne de l'étape est à montrer : de quoi payer l'achat demandé, sur la machine…).
--   - Chaque étape franchie est envoyée à l'entonnoir d'AnalyticsService (« entonnoir des premières minutes »).
--   - Rappels (Config/Guide.RAPPELS) : une fois chacun par profil (rappels), attribut RappelGuide (clé) et RappelDetail
--     (nom de la mutation) posés pendant la durée du rappel.
--   - Aucune étape ne donne rien : rien à tricher.
local AnalyticsService = game:GetService("AnalyticsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"):WaitForChild("Guide"))
local SquatConfig = require(Shared:WaitForChild("Config"):WaitForChild("Squat"))
local ChaussuresConfig = require(Shared:WaitForChild("Config"):WaitForChild("Chaussures"))
local EnclosConfig = require(Shared:WaitForChild("Config"):WaitForChild("Enclos"))
local MutationsConfig = require(Shared:WaitForChild("Config"):WaitForChild("Mutations"))
local Donnees = require(script.Parent.Donnees)

local Guide = {}

local surMachineDepuis: { [Player]: number } = {} -- os.clock() de la montée sur la machine pendant l'étape 6

local function argent(player: Player): number
	local ls = player:FindFirstChild("leaderstats")
	local v = ls and ls:FindFirstChild("Argent") :: NumberValue?
	return if v then v.Value else 0
end

local function nombre(player: Player, attribut: string): number
	local v = player:GetAttribute(attribut)
	return if type(v) == "number" then v else 0
end

local function paires(d: any): number
	local n = 0
	for _ in d.chaussures.possede do
		n += 1
	end
	return n
end

-- Le profil montre que le joueur a déjà joué avant le guide
local function dejaJoue(d: any): boolean
	return (d.captures or 0) > 0 or #d.animaux > 0 or d.squat.niveau > 1 or d.squat.cage > 1 or paires(d) > 1
end

-- L'étape e est-elle faite ?
local function faite(player: Player, d: any, e: number): boolean
	local enSaut = player:GetAttribute("EnSaut") == true
	local captures = d.captures or 0
	if e == 1 then
		return enSaut or captures >= 1
	elseif e == 2 then
		return captures >= 1 and not enSaut
	elseif e == 3 then
		return nombre(player, "AnimauxEnclos") >= 1
	elseif e == 4 then
		return captures >= 2 and not enSaut
	elseif e == 5 then
		return player:GetAttribute("SurMachine") == true or d.squat.cage > 1
	elseif e == 6 then
		-- Une pastille touchée, ou le joueur est descendu, ou il est resté assez longtemps : on n'insiste pas
		if d.squat.cage > 1 or nombre(player, "SeriePastille") >= 1 then
			return true
		end
		if player:GetAttribute("SurMachine") ~= true then
			return true
		end
		local depuis = surMachineDepuis[player]
		if not depuis then
			surMachineDepuis[player] = os.clock()
			return false
		end
		return os.clock() - depuis >= Config.PASTILLE_MAX
	elseif e == 7 then
		return d.squat.cage > 1
	elseif e == 8 then
		return paires(d) > 1
	elseif e == 9 then
		return nombre(player, "NiveauEnclos") > 1
	end
	return true
end

-- La consigne de l'étape e est-elle à montrer maintenant ?
local function prete(player: Player, d: any, e: number): boolean
	if e == 7 then
		return argent(player) >= SquatConfig.prixCage(d.squat.cage + 1)
	elseif e == 8 then
		local suivante = ChaussuresConfig.PAIRES[paires(d) + 1]
		return suivante ~= nil and argent(player) >= suivante.prix
	elseif e == 9 then
		local niveau = EnclosConfig.NIVEAUX[nombre(player, "NiveauEnclos") + 1]
		return niveau ~= nil and argent(player) >= niveau.prix
	end
	return true
end

local function entonnoir(player: Player, e: number)
	local etape = Config.ETAPES[e]
	pcall(function()
		AnalyticsService:LogOnboardingFunnelStepEvent(player, e, etape.cle)
	end)
end

-- Le rappel cle est-il à montrer maintenant ? (renvoie aussi le détail du texte : nom de la mutation)
local function rappelDu(player: Player, d: any, cle: string): (boolean, string?)
	if cle == "MUTE" then
		for _, a in d.animaux do
			if a.mutation then
				for _, m in MutationsConfig.LISTE do
					if m.id == a.mutation then
						return true, m.nom
					end
				end
				return true, a.mutation
			end
		end
	elseif cle == "PLEIN" then
		local places = nombre(player, "PlacesEnclos")
		if places <= 0 or nombre(player, "AnimauxEnclos") < places then
			return false
		end
		for _, a in d.animaux do
			if not a.dansEnclos then
				return true
			end
		end
	end
	return false
end

local ORDRE_RAPPELS = { "MUTE", "PLEIN" }

-- Un rappel à la fois, une seule fois par profil, jamais pendant un saut ni sa révélation
local function rappels(player: Player, d: any)
	if d.guide < Config.RAPPELS_DES or player:GetAttribute("RappelGuide") ~= nil then
		return
	end
	if player:GetAttribute("EnSaut") == true then
		return
	end
	for _, cle in ORDRE_RAPPELS do
		if not d.rappels[cle] then
			local montrer, detail = rappelDu(player, d, cle)
			if montrer then
				d.rappels[cle] = true
				player:SetAttribute("RappelDetail", detail)
				player:SetAttribute("RappelGuide", cle)
				task.delay(Config.RAPPELS[cle].duree, function()
					if player.Parent and player:GetAttribute("RappelGuide") == cle then
						player:SetAttribute("RappelGuide", nil)
						player:SetAttribute("RappelDetail", nil)
					end
				end)
				return
			end
		end
	end
end

local function suivre(player: Player)
	local d = Donnees.donnees(player)
	if not d then
		return
	end
	rappels(player, d)
	if d.guide >= Config.FIN then
		return
	end
	local avant = d.guide
	while d.guide < Config.FIN and faite(player, d, d.guide) do
		entonnoir(player, d.guide)
		d.guide += 1
		surMachineDepuis[player] = nil
	end
	if d.guide ~= avant then
		player:SetAttribute("EtapeGuide", d.guide)
		if d.guide >= Config.FIN then
			player:SetAttribute("GuidePret", nil)
			-- La fin est montrée par le client (« Bravo ») ; l'attribut s'efface ensuite
			task.delay(Config.BRAVO_DUREE + 1, function()
				if player.Parent then
					player:SetAttribute("EtapeGuide", nil)
				end
			end)
			return
		end
	end
	local pret = prete(player, d, d.guide)
	if player:GetAttribute("GuidePret") ~= pret then
		player:SetAttribute("GuidePret", pret)
	end
end

function Guide.demarrer()
	Donnees.auChargement(function(player)
		local d = Donnees.donnees(player)
		if not d then
			return
		end
		if d.guide == 0 then
			d.guide = if dejaJoue(d) then Config.FIN else 1
			if d.guide >= Config.FIN then
				-- ancien joueur : pas de rappel non plus (il connaît déjà les mutations et le marchand)
				for cle in Config.RAPPELS do
					d.rappels[cle] = true
				end
			end
		end
		if d.guide < Config.FIN then
			player:SetAttribute("EtapeGuide", d.guide)
			suivre(player)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(Config.INTERVALLE)
			for _, player in Players:GetPlayers() do
				if Donnees.estCharge(player) then
					suivre(player)
				end
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		surMachineDepuis[player] = nil
	end)
end

return Guide
