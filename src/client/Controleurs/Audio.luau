-- Audio : sons joués par l'interface du joueur, et sons du squat (T-406).
-- Les sons du squat suivent les attributs que le service Squats publie sur le joueur, sans toucher à son code :
-- Sueur qui monte (même niveau) = une répétition ; NiveauSquat qui monte = un niveau gagné ; NiveauCage qui monte =
-- une cage achetée. La première valeur reçue (chargement du profil) ne joue rien.
-- Aussi : souffle du retour au spawn (téléportation du personnage) ; Audio.jouer("SquatBonus") pour la pastille.
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Sons = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Sons"))
local Map = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Util"):WaitForChild("Map"))

local player = Players.LocalPlayer

local Audio = {}

local sonPieces: Sound
local sonsUi: { [string]: Sound } = {}
local VOLUMES_UI = { Survol = 0.25, Clic = 0.5, Ouvrir = 0.4, Fermer = 0.4 }
local sonsJeu: { [string]: Sound } = {}

function Audio.pieces()
	if sonPieces then
		sonPieces:Play()
	end
end

-- Son d'interface : « Survol », « Clic », « Ouvrir » ou « Fermer »
function Audio.ui(nom: string)
	local s = sonsUi[nom]
	if s then
		s:Play()
	end
end

-- Son de jeu de Config/Sons (« SquatRep », « Niveau », « AchatCage »…), à la hauteur donnée
function Audio.jouer(nom: string, vitesse: number?)
	local s = sonsJeu[nom]
	if s then
		s.PlaybackSpeed = vitesse or 1
		s.TimePosition = 0
		s:Play()
	end
end

-- Suit un attribut numérique du joueur : appelle quand(avant, apres) à chaque changement, sauf la première valeur
local function suivre(attribut: string, quand: (number, number) -> ())
	local avant = player:GetAttribute(attribut)
	player:GetAttributeChangedSignal(attribut):Connect(function()
		local apres = player:GetAttribute(attribut)
		if typeof(avant) == "number" and typeof(apres) == "number" then
			quand(avant, apres)
		end
		avant = apres
	end)
end

local function brancherSquat()
	-- Le service publie NiveauSquat avant Sueur : à l'arrivée de la sueur, niveauChange dit si ce squat a fait
	-- gagner un niveau (alors seul le son du niveau est joué)
	local niveauChange = false
	player:GetAttributeChangedSignal("NiveauSquat"):Connect(function()
		niveauChange = true
	end)
	suivre("NiveauSquat", function(avant, apres)
		if apres > avant then
			Audio.jouer("Niveau")
		end
	end)
	local sueurAvant = player:GetAttribute("Sueur")
	player:GetAttributeChangedSignal("Sueur"):Connect(function()
		local apres = player:GetAttribute("Sueur")
		local gagne = niveauChange
		niveauChange = false
		if typeof(sueurAvant) == "number" and typeof(apres) == "number" and apres > sueurAvant and not gagne then
			local ecart = Sons.SQUAT_VITESSE_MAX - Sons.SQUAT_VITESSE_MIN
			Audio.jouer("SquatRep", Sons.SQUAT_VITESSE_MIN + math.random() * ecart)
		end
		sueurAvant = apres
	end)
	suivre("NiveauCage", function(avant, apres)
		if apres > avant then
			Audio.jouer("AchatCage")
		end
	end)
end

-- Retour au spawn (retour_spawn) : le contrôleur Saut téléporte le personnage sous le fondu noir ; un saut de
-- position de plus de RETOUR_SEUIL studs d'une image à l'autre joue le souffle, sans toucher au code du saut.
-- Un nouveau personnage (réapparition) repart de zéro et ne joue rien.
local function brancherRetour()
	local derniere: Vector3? = nil
	player.CharacterAdded:Connect(function()
		derniere = nil
	end)
	RunService.Heartbeat:Connect(function()
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not hrp then
			derniere = nil
			return
		end
		local p = hrp.Position
		if derniere and (p - derniere).Magnitude > Sons.RETOUR_SEUIL then
			-- Seulement si le personnage arrive au point de retour (un vol très rapide ne compte pas)
			local retour = Map.pointRetour()
			if retour and (p - retour).Magnitude < Sons.RETOUR_RAYON then
				Audio.jouer("RetourSpawn")
			end
		end
		derniere = p
	end)
end

function Audio.demarrer()
	local aCharger = {}
	for nom, volume in VOLUMES_UI do
		local s = Instance.new("Sound")
		s.Name = "SonUi" .. nom
		s.SoundId = Sons["Ui" .. nom]
		s.Volume = volume
		s.Parent = SoundService
		sonsUi[nom] = s
		table.insert(aCharger, s)
	end

	sonPieces = Instance.new("Sound")
	sonPieces.Name = "SonPieces"
	sonPieces.SoundId = Sons.Pieces
	sonPieces.Volume = 0.7
	sonPieces.Parent = SoundService

	for _, nom in { "SquatRep", "Niveau", "AchatCage", "SquatBonus", "RetourSpawn" } do
		local s = Instance.new("Sound")
		s.Name = "Son" .. nom
		s.SoundId = Sons[nom]
		s.Volume = Sons.VOLUMES[nom]
		s.Parent = SoundService
		sonsJeu[nom] = s
		table.insert(aCharger, s)
	end
	brancherSquat()
	brancherRetour()

	-- Préchargés à l'arrivée du joueur (Sons et musique.md, Règles)
	task.spawn(function()
		ContentProvider:PreloadAsync(aCharger)
	end)
end

return Audio
