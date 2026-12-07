-- Ambiance : boucle du biome de la zone au-dessus de laquelle se trouve le joueur (à pied, en vol, à l'atterrissage),
-- avec un fondu d'un biome à l'autre. La zone se lit sur les Parts taguées SousZone, le biome sur l'attribut Biome
-- de leur dossier ZoneN (Contrats.md). Réglages et sons dans Config/Ambiance.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Ambiance"))

local Ambiance = {}

local joueur = Players.LocalPlayer
local groupe: SoundGroup
local couches: { [string]: { { son: Sound, volume: number } } } = {}
local biomeActuel: string? = nil
local fondus: { [Sound]: Tween } = {}

-- Biome d'une Part SousZone : attribut Biome du premier ancêtre qui le porte
local function biomeDe(part: Instance): string?
	local parent = part.Parent
	while parent and parent ~= workspace do
		local biome = parent:GetAttribute("Biome")
		if typeof(biome) == "string" then
			return biome
		end
		parent = parent.Parent
	end
	return nil
end

-- Biome sous la position, vue de dessus (la hauteur ne compte pas : le joueur vole au-dessus)
local function biomeSous(position: Vector3): string?
	for _, part in CollectionService:GetTagged("SousZone") do
		if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
			local relatif = part.CFrame:PointToObjectSpace(position)
			if math.abs(relatif.X) <= part.Size.X / 2 and math.abs(relatif.Z) <= part.Size.Z / 2 then
				return biomeDe(part)
			end
		end
	end
	return nil
end

local function fondu(son: Sound, volume: number)
	local ancien = fondus[son]
	if ancien then
		ancien:Cancel()
	end
	if volume > 0 and not son.IsPlaying then
		son.Volume = 0
		son:Play()
	end
	local t = TweenService:Create(son, TweenInfo.new(Config.FONDU, Enum.EasingStyle.Sine), { Volume = volume })
	fondus[son] = t
	t.Completed:Connect(function(etat)
		if etat == Enum.PlaybackState.Completed and volume == 0 then
			son:Stop()
		end
		if fondus[son] == t then
			fondus[son] = nil
		end
	end)
	t:Play()
end

-- Sons d'un biome, créés à la première visite
local function couchesDe(biome: string)
	local liste = couches[biome]
	if liste then
		return liste
	end
	local reglage = Config.BIOMES[biome]
	if not reglage then
		return nil
	end
	liste = {}
	for i, couche in reglage do
		local son = Instance.new("Sound")
		son.Name = "Ambiance" .. biome .. i
		son.SoundId = couche.son
		son.Looped = true
		son.Volume = 0
		son.SoundGroup = groupe
		son.Parent = groupe
		table.insert(liste, { son = son, volume = couche.volume })
	end
	couches[biome] = liste
	return liste
end

local function changer(biome: string?)
	if biome == biomeActuel then
		return
	end
	if biomeActuel and couches[biomeActuel] then
		for _, couche in couches[biomeActuel] do
			fondu(couche.son, 0)
		end
	end
	biomeActuel = biome
	local liste = biome and couchesDe(biome)
	if liste then
		for _, couche in liste do
			fondu(couche.son, couche.volume)
		end
	end
end

-- Biome de la zone du couloir au-dessus de laquelle est le joueur, ou nil hors du couloir (lu par Musique)
function Ambiance.biome(): string?
	return biomeActuel
end

function Ambiance.demarrer()
	local existant = SoundService:FindFirstChild("Ambiance")
	if existant and existant:IsA("SoundGroup") then
		groupe = existant
	else
		groupe = Instance.new("SoundGroup")
		groupe.Name = "Ambiance"
		groupe.Volume = Config.VOLUME_GROUPE
		groupe.Parent = SoundService
	end

	task.spawn(function()
		while true do
			local personnage = joueur.Character
			local racine = personnage and personnage:FindFirstChild("HumanoidRootPart")
			changer(if racine and racine:IsA("BasePart") then biomeSous(racine.Position) else nil)
			task.wait(Config.INTERVALLE)
		end
	end)
end

return Ambiance
