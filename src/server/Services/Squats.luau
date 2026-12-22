-- Squats (T-302) : le joueur debout sur le socle de la machine de SON enclos (poste tagué
-- « PosteSquat », attribut Enclos = celui du joueur) fait une répétition toutes les Squat.INTERVALLE secondes. Chaque
-- répétition donne Squat.sueurRepetition(cage) de sueur ; la barre pleine fait monter le niveau de squat, que le
-- service Saut traduit en puissance. Les machines des autres enclos ne donnent rien.
-- Attributs posés : NiveauSquat, Sueur, NiveauCage (sauvegardés dans le profil, squat = { niveau, sueur, cage }).
-- Achat de la cage (événement AmeliorerCage, panneau du contrôleur CageSquat) : niveau suivant contre Squat.prixCage ;
-- le service PostesSquat repose alors la machine (Squat.machine).
-- Pastille (petit jeu de réflexe) : tant que le joueur est sur sa machine, le serveur en annonce une toutes les
-- Squat.PASTILLE_MIN à PASTILLE_MAX secondes (événement PastilleSquat), le client la montre PASTILLE_DUREE secondes.
-- Touchée à temps (ToucherPastille) : attribut VitesseSquat = BOOST_VITESSE (BOOST_FEU après SERIE_FEU de suite)
-- pendant BOOST_DUREE secondes, qui accélère les répétitions ; ratée : la série (attribut SeriePastille) repart de 0.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SquatConfig = require(Shared:WaitForChild("Config"):WaitForChild("Squat"))
local Textes = require(Shared:WaitForChild("Config"):WaitForChild("Textes"))
local Passes = require(Shared:WaitForChild("Config"):WaitForChild("Passes"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Effets = require(Shared:WaitForChild("Util"):WaitForChild("Effets"))
local Donnees = require(script.Parent.Donnees)

local Squats = {}

local attente: { [Player]: number } = {} -- secondes passées sur sa machine depuis la dernière répétition
local dernierAchat: { [Player]: number } = {}

type Pastille = { id: number, fin: number?, prochaine: number, serie: number, boostFin: number }
local pastilles: { [Player]: Pastille } = {}
local MARGE_PASTILLE = 0.5 -- secondes de plus acceptées après la fin d'une pastille (délai du réseau)
local aleatoire = Random.new()

-- Le joueur est-il debout sur le socle de la machine de son propre enclos ?
local function surSaMachine(player: Player): boolean
	local enclos = player:GetAttribute("Enclos")
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if enclos == nil or not (hrp and hum and hum.Health > 0) then
		return false
	end
	for _, poste in CollectionService:GetTagged("PosteSquat") do
		local machine = poste:GetAttribute("Enclos") == enclos and poste:FindFirstChild("Machine")
		local socle = machine and machine:IsA("Model") and machine.PrimaryPart
		if socle then
			local l = socle.CFrame:PointToObjectSpace(hrp.Position)
			local s = socle.Size
			return math.abs(l.X) <= s.X / 2 + 1 and math.abs(l.Z) <= s.Z / 2 + 1 and l.Y > 0 and l.Y < 8
		end
	end
	return false
end

local function publier(player: Player, s)
	player:SetAttribute("NiveauSquat", s.niveau)
	player:SetAttribute("Sueur", s.sueur)
	player:SetAttribute("NiveauCage", s.cage)
end

local function repetition(player: Player)
	local data = Donnees.donnees(player)
	local s = data and data.squat
	if not s then
		return
	end
	local bonus = player:GetAttribute("BonusIndex") -- pages d'index récupérées (service Index)
	Squats.ajouterSueur(
		player,
		SquatConfig.sueurRepetition(s.cage)
			* (1 + (if type(bonus) == "number" then bonus else 0))
			* (if Passes.possede(player, "Squats") then Passes.SQUATS else 1)
	)
end

-- Ajoute `sueur` au joueur (répétition, lot de puissance en Robux) ; la barre pleine fait monter le niveau
function Squats.ajouterSueur(player: Player, sueur: number)
	local data = Donnees.donnees(player)
	local s = data and data.squat
	if not s or sueur ~= sueur or sueur <= 0 then
		return
	end
	s.sueur += sueur
	local besoin = SquatConfig.sueurNiveau(s.niveau)
	while s.sueur >= besoin do
		s.sueur -= besoin
		s.niveau += 1
		besoin = SquatConfig.sueurNiveau(s.niveau)
	end
	publier(player, s)
end

local function ameliorerCage(player: Player)
	local data = Donnees.donnees(player)
	local s = data and data.squat
	local maintenant = os.clock()
	-- pas pendant les squats : la machine serait reposée sous le joueur, ce qui coupe son mouvement (H-028)
	if not s or surSaMachine(player) or maintenant - (dernierAchat[player] or 0) < SquatConfig.DELAI_ACHAT_CAGE then
		return
	end
	dernierAchat[player] = maintenant
	local suivante = SquatConfig.CAGES[s.cage + 1]
	if not suivante then
		return
	end
	local ls = player:FindFirstChild("leaderstats")
	local pieces = ls and ls:FindFirstChild("Argent") :: NumberValue?
	local prix = SquatConfig.prixCage(s.cage + 1)
	if not pieces then
		return
	end
	if pieces.Value < prix then
		Remotes.Notif:FireClient(
			player,
			string.format(Textes.OBJET_MANQUE, Nombres.abreger(prix - pieces.Value), suivante.nom),
			"erreur"
		)
		return
	end
	pieces.Value -= prix
	s.cage += 1
	publier(player, s)
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if hrp then
		Effets.jouer("Confettis", hrp.Position + Vector3.new(0, 4, 0))
	end
	Remotes.Notif:FireClient(
		player,
		string.format(Textes.CAGE_AMELIOREE, suivante.nom, Nombres.abreger(SquatConfig.sueurRepetition(s.cage)))
	)
end

local function prochainePastille(): number
	return os.clock() + aleatoire:NextNumber(SquatConfig.PASTILLE_MIN, SquatConfig.PASTILLE_MAX)
end

local function finBoost(player: Player, p: Pastille)
	p.boostFin = 0
	player:SetAttribute("VitesseSquat", nil)
end

-- Annonce, expiration et fin du boost des pastilles du joueur, qui est sur sa machine (appelée à chaque tour)
local function suivrePastille(player: Player)
	local maintenant = os.clock()
	local p = pastilles[player]
	if not p then
		-- Première pastille un peu après la montée sur la machine
		p = { id = 0, fin = nil, prochaine = prochainePastille(), serie = 0, boostFin = 0 }
		pastilles[player] = p
	end
	if p.boostFin > 0 and maintenant >= p.boostFin then
		finBoost(player, p)
	end
	if p.fin and maintenant > p.fin + MARGE_PASTILLE then
		-- Ratée : la série repart de zéro (le boost en cours, lui, va jusqu'au bout)
		p.fin = nil
		p.serie = 0
		player:SetAttribute("SeriePastille", 0)
	end
	if p.fin == nil and maintenant >= p.prochaine then
		p.id += 1
		p.fin = maintenant + SquatConfig.PASTILLE_DUREE
		p.prochaine = prochainePastille()
		Remotes.PastilleSquat:FireClient(player, p.id, SquatConfig.PASTILLE_DUREE)
	end
end

-- Le joueur quitte sa machine : pastille en cours retirée, boost et série effacés
local function oublierPastille(player: Player)
	if pastilles[player] then
		pastilles[player] = nil
		player:SetAttribute("VitesseSquat", nil)
		player:SetAttribute("SeriePastille", nil)
		Remotes.PastilleSquat:FireClient(player, nil)
	end
end

local function toucherPastille(player: Player, id: unknown)
	local p = pastilles[player]
	if not (p and p.fin and id == p.id and os.clock() <= p.fin + MARGE_PASTILLE) then
		return
	end
	p.fin = nil
	p.serie += 1
	p.boostFin = os.clock() + SquatConfig.BOOST_DUREE
	local vitesse = if p.serie >= SquatConfig.SERIE_FEU then SquatConfig.BOOST_FEU else SquatConfig.BOOST_VITESSE
	player:SetAttribute("SeriePastille", p.serie)
	player:SetAttribute("VitesseSquat", vitesse)
end

-- Bouton de test « Force » : refusé hors de Studio, pour qu'il ne serve jamais dans le jeu publié
local function tricheForce(player: Player)
	local data = Donnees.donnees(player)
	local s = data and data.squat
	if not (s and RunService:IsStudio()) then
		return
	end
	s.niveau += SquatConfig.TRICHE_NIVEAUX
	publier(player, s)
end

function Squats.demarrer()
	Remotes.AmeliorerCage.OnServerEvent:Connect(ameliorerCage)
	Remotes.TricheForce.OnServerEvent:Connect(tricheForce)
	Remotes.ToucherPastille.OnServerEvent:Connect(toucherPastille)
	Donnees.auChargement(function(player)
		publier(player, Donnees.donnees(player).squat)
	end)
	task.spawn(function()
		while true do
			local dt = task.wait(0.1)
			for _, player in Players:GetPlayers() do
				local dessus = Donnees.estCharge(player) and surSaMachine(player)
				if (player:GetAttribute("SurMachine") == true) ~= dessus then
					player:SetAttribute("SurMachine", if dessus then true else nil) -- lu par le guide (T-801)
				end
				if dessus then
					suivrePastille(player)
					local vitesse = player:GetAttribute("VitesseSquat")
					local intervalle = SquatConfig.INTERVALLE / (if type(vitesse) == "number" then vitesse else 1)
					attente[player] = (attente[player] or 0) + dt
					if attente[player] >= intervalle then
						attente[player] -= intervalle
						repetition(player)
					end
				else
					attente[player] = nil
					oublierPastille(player)
				end
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		attente[player] = nil
		dernierAchat[player] = nil
		pastilles[player] = nil
	end)
end

return Squats
