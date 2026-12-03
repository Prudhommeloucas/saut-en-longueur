-- Audio : sons joués par l'interface du joueur.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Sons = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Sons"))

local Audio = {}

local sonPieces: Sound
local sonsUi: { [string]: Sound } = {}
local VOLUMES_UI = { Survol = 0.25, Clic = 0.5, Ouvrir = 0.4, Fermer = 0.4 }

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

function Audio.demarrer()
	for nom, volume in VOLUMES_UI do
		local s = Instance.new("Sound")
		s.Name = "SonUi" .. nom
		s.SoundId = Sons["Ui" .. nom]
		s.Volume = volume
		s.Parent = SoundService
		sonsUi[nom] = s
	end

	sonPieces = Instance.new("Sound")
	sonPieces.Name = "SonPieces"
	sonPieces.SoundId = Sons.Pieces
	sonPieces.Volume = 0.7
	sonPieces.Parent = SoundService
end

return Audio
