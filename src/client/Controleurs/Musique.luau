-- Musique : boucle du spawn, jouée tant que le joueur n'est pas au-dessus du couloir (spawn, enclos, stands),
-- coupée en fondu dans le couloir où l'ambiance du biome prend le relais (Ambiance.biome()). Rangée dans le
-- groupe Musique de SoundService, que la révélation baisse pour les grands animaux. Réglages dans Config/Musique.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Musique"))
local Ambiance = require(script.Parent:WaitForChild("Ambiance"))

local Musique = {}

local joueur = Players.LocalPlayer
local son: Sound
local fondu: Tween?
local active = false

local function jouer(oui: boolean)
	if oui == active then
		return
	end
	active = oui
	if fondu then
		fondu:Cancel()
	end
	if oui and not son.IsPlaying then
		son.Volume = 0
		son:Resume() -- démarre au début la première fois, puis reprend où elle s'était mise en pause
	end
	local t = TweenService:Create(son, TweenInfo.new(Config.FONDU, Enum.EasingStyle.Sine), {
		Volume = if oui then Config.VOLUME else 0,
	})
	fondu = t
	t.Completed:Connect(function(etat)
		-- En pause plutôt qu'arrêtée : au retour, la musique reprend où elle en était
		if etat == Enum.PlaybackState.Completed and not oui then
			son:Pause()
		end
	end)
	t:Play()
end

function Musique.demarrer()
	local groupe = SoundService:FindFirstChild("Musique")
	if not (groupe and groupe:IsA("SoundGroup")) then
		groupe = Instance.new("SoundGroup")
		groupe.Name = "Musique"
		groupe.Volume = Config.VOLUME_GROUPE
		groupe.Parent = SoundService
	end

	son = Instance.new("Sound")
	son.Name = "MusiqueSpawn"
	son.SoundId = Config.SPAWN
	son.Looped = true
	son.Volume = 0
	son.SoundGroup = groupe :: SoundGroup
	son.Parent = groupe

	task.spawn(function()
		while true do
			-- Sans personnage (chargement, réapparition) : hors du couloir, la musique continue
			jouer(joueur.Character == nil or Ambiance.biome() == nil)
			task.wait(Config.INTERVALLE)
		end
	end)
end

return Musique
