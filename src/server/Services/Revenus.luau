-- Revenus (T-305) : les animaux posés dans l'enclos rapportent. Voir Conception/Enclos.md.
--   - En jeu : toutes les Enclos.REVENUS_INTERVALLE secondes, le joueur reçoit son revenu par seconde (attribut
--     « RevenuParSeconde », posé par le service Enclos) × le temps écoulé. Les centimes sont gardés d'un versement
--     au suivant : un revenu de 0,4 $/s rapporte bien 2 $ en 5 s.
--   - Hors ligne : au chargement, absence = maintenant − derniereSauvegarde du profil (sauvegarde finale au départ,
--     ou dernière autosauvegarde après une panne). Le joueur reçoit le revenu des animaux de son enclos × l'absence,
--     plafonnée à Animaux.HORS_LIGNE_MAX (HORS_LIGNE_PASSE avec le passe « Repos prolongé », à brancher à T-701).
--     Les pièces sont versées tout de suite par le serveur ; « RevenusHorsLigne » prévient le joueur (écran
--     EcranHorsLigne, contrôleur HorsLigne).
-- Bonus des pages d'index récupérées (attribut BonusIndex, service Index) : × (1 + bonus) sur les deux.
-- Pas encore : passe « Pièces × 2 » (T-701).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local EnclosConfig = require(Config:WaitForChild("Enclos"))
local AnimauxConfig = require(Config:WaitForChild("Animaux"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Capture = require(script.Parent.Capture)
local Donnees = require(script.Parent.Donnees)

local Revenus = {}

local restes: { [Player]: number } = {} -- fraction de pièce pas encore versée

local function argent(player: Player): NumberValue?
	local ls = player:FindFirstChild("leaderstats")
	local v = ls and ls:FindFirstChild("Argent")
	return if v and v:IsA("NumberValue") then v else nil
end

-- Ajoute `montant` pièces (fractionnaire) au joueur ; la partie décimale attend le versement suivant
local function verser(player: Player, montant: number)
	local pieces = argent(player)
	if not pieces or montant ~= montant or montant <= 0 then
		return
	end
	local bonus = player:GetAttribute("BonusIndex")
	local total = (restes[player] or 0) + montant * (1 + (if type(bonus) == "number" then bonus else 0))
	local entier = math.floor(total)
	restes[player] = total - entier
	if entier > 0 then
		pieces.Value += entier
	end
end

-- Revenu par seconde des animaux posés dans l'enclos, d'après le profil (même calcul que le service Enclos)
function Revenus.parSeconde(player: Player): number
	local data = Donnees.donnees(player)
	local total = 0
	if data then
		for _, a in data.animaux do
			if a.dansEnclos then
				total += Capture.revenu(a)
			end
		end
	end
	return total
end

-- Absence maximale payée hors ligne, en secondes
function Revenus.plafondHorsLigne(_player: Player): number
	-- T-701 : AnimauxConfig.HORS_LIGNE_PASSE si le joueur a le passe « Repos prolongé »
	return AnimauxConfig.HORS_LIGNE_MAX
end

local function horsLigne(player: Player)
	local data = Donnees.donnees(player)
	local depart = data and data.derniereSauvegarde
	if type(depart) ~= "number" or depart <= 0 then
		return -- profil neuf, ou jamais sauvegardé
	end
	local absence = os.time() - depart
	if absence < EnclosConfig.HORS_LIGNE_MIN then
		return
	end
	local plafond = Revenus.plafondHorsLigne(player)
	local bonus = player:GetAttribute("BonusIndex")
	local montant = math.floor(
		Revenus.parSeconde(player) * math.min(absence, plafond) * (1 + (if type(bonus) == "number" then bonus else 0))
	)
	local pieces = argent(player)
	if montant <= 0 or not pieces then
		return
	end
	pieces.Value += montant
	print(`[Revenus] {player.Name} : {montant} pièces pour {absence} s d'absence (plafond {plafond} s)`)
	Remotes.RevenusHorsLigne:FireClient(player, montant, absence, plafond)
end

function Revenus.demarrer()
	Donnees.auChargement(horsLigne)
	Players.PlayerRemoving:Connect(function(player)
		restes[player] = nil
	end)
	task.spawn(function()
		while true do
			local ecoule = task.wait(EnclosConfig.REVENUS_INTERVALLE)
			for _, player in Players:GetPlayers() do
				local r = player:GetAttribute("RevenuParSeconde")
				if type(r) == "number" and r > 0 and Donnees.estCharge(player) then
					verser(player, r * ecoule)
				end
			end
		end
	end)
end

return Revenus
