-- Squats (T-302, première partie) : le joueur debout sur le socle de la machine de SON enclos (poste tagué
-- « PosteSquat », attribut Enclos = celui du joueur) fait une répétition toutes les Squat.INTERVALLE secondes. Chaque
-- répétition donne Squat.sueurRepetition(cage) de sueur ; la barre pleine fait monter le niveau de squat, que le
-- service Saut traduit en puissance. Les machines des autres enclos ne donnent rien.
-- Attributs posés : NiveauSquat, Sueur, NiveauCage (sauvegardés dans le profil, squat = { niveau, sueur, cage }).
-- Reste à faire (T-302) : pastille et VitesseSquat, achat de la cage, barre de niveau et bouton Arrêter.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SquatConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Squat"))
local Donnees = require(script.Parent.Donnees)

local Squats = {}

local attente: { [Player]: number } = {} -- secondes passées sur sa machine depuis la dernière répétition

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
	s.sueur += SquatConfig.sueurRepetition(s.cage)
	local besoin = SquatConfig.sueurNiveau(s.niveau)
	while s.sueur >= besoin do
		s.sueur -= besoin
		s.niveau += 1
		besoin = SquatConfig.sueurNiveau(s.niveau)
	end
	publier(player, s)
end

function Squats.demarrer()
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
	end)
end

return Squats
