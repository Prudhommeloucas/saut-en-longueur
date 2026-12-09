-- Cri : joue le cri d'une espèce (Config/Cris, T-405). Sans parent, le cri est joué « à l'oreille » (révélation,
-- capture du joueur) ; avec une Part ou un Model pour parent, il part de l'animal et s'éteint avec la distance
-- (enclos, animaux des autres). Rien n'est joué pour une espèce qui n'a pas encore de cri.
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Cris = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Cris"))

local Cri = {}

local function emplacement(parent: Instance?): Instance
	if parent and parent:IsA("Model") then
		return parent.PrimaryPart or parent:FindFirstChildWhichIsA("BasePart", true) or SoundService
	end
	return parent or SoundService
end

local function lancer(son: string, volume: number, vitesse: number, parent: Instance, duree: number?)
	local s = Instance.new("Sound")
	s.Name = "Cri"
	s.SoundId = son
	s.Volume = volume
	s.PlaybackSpeed = vitesse
	if duree then
		-- Seules les `duree` premières secondes de l'enregistrement sont jouées
		s.PlaybackRegionsEnabled = true
		s.PlaybackRegion = NumberRange.new(0, duree)
	end
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMinDistance = Cris.DISTANCE_MIN
	s.RollOffMaxDistance = Cris.DISTANCE_MAX
	s.Parent = parent
	s:Play()
	s.Ended:Once(function()
		s:Destroy()
	end)
	Debris:AddItem(s, 8)
end

-- Joue le cri de `espece` ; renvoie false si l'espèce n'a pas de cri
function Cri.jouer(espece: string, parent: Instance?): boolean
	local c = Cris.ESPECES[espece]
	if not c then
		return false
	end
	local ou = emplacement(parent)
	local ecart = 1 + (math.random() * 2 - 1) * Cris.VARIATION
	lancer(c.son, c.volume, (c.vitesse or 1) * ecart, ou, c.duree)
	local couche = c.couche
	if couche then
		task.delay(couche.decalage or 0, function()
			lancer(couche.son, couche.volume, (couche.vitesse or 1) * ecart, ou, couche.duree)
		end)
	end
	return true
end

-- Sons des cris à précharger (pour ContentProvider:PreloadAsync)
function Cri.aPrecharger(): { Sound }
	local liste = {}
	for _, c in Cris.ESPECES do
		for _, son in { c.son, c.couche and c.couche.son } do
			if son then
				local s = Instance.new("Sound")
				s.SoundId = son
				table.insert(liste, s)
			end
		end
	end
	return liste
end

return Cri
