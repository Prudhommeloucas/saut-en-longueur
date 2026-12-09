-- Squats (T-302, première partie) : le joueur debout sur le socle de la machine de SON enclos (poste tagué
-- « PosteSquat », attribut Enclos = celui du joueur) fait une répétition toutes les Squat.INTERVALLE secondes. Chaque
-- répétition donne Squat.sueurRepetition(cage) de sueur ; la barre pleine fait monter le niveau de squat, que le
-- service Saut traduit en puissance. Les machines des autres enclos ne donnent rien.
-- Attributs posés : NiveauSquat, Sueur, NiveauCage (sauvegardés dans le profil, squat = { niveau, sueur, cage }).
-- Achat de la cage (événement AmeliorerCage, panneau du contrôleur CageSquat) : niveau suivant contre Squat.prixCage ;
-- le service PostesSquat repose alors la machine (Squat.machine).
-- Reste à faire (T-302) : pastille et VitesseSquat.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SquatConfig = require(Shared:WaitForChild("Config"):WaitForChild("Squat"))
local Textes = require(Shared:WaitForChild("Config"):WaitForChild("Textes"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Effets = require(Shared:WaitForChild("Util"):WaitForChild("Effets"))
local Donnees = require(script.Parent.Donnees)

local Squats = {}

local attente: { [Player]: number } = {} -- secondes passées sur sa machine depuis la dernière répétition
local dernierAchat: { [Player]: number } = {}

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
	s.sueur += SquatConfig.sueurRepetition(s.cage) * (1 + (if type(bonus) == "number" then bonus else 0))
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
	if not s or maintenant - (dernierAchat[player] or 0) < SquatConfig.DELAI_ACHAT_CAGE then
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
			string.format(Textes.OBJET_MANQUE, Nombres.abreger(prix - pieces.Value), suivante.nom)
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
	Donnees.auChargement(function(player)
		publier(player, Donnees.donnees(player).squat)
	end)
	task.spawn(function()
		while true do
			local dt = task.wait(0.1)
			for _, player in Players:GetPlayers() do
				if Donnees.estCharge(player) and surSaMachine(player) then
					attente[player] = (attente[player] or 0) + dt
					if attente[player] >= SquatConfig.INTERVALLE then
						attente[player] -= SquatConfig.INTERVALLE
						repetition(player)
					end
				else
					attente[player] = nil
				end
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		attente[player] = nil
		dernierAchat[player] = nil
	end)
end

return Squats
