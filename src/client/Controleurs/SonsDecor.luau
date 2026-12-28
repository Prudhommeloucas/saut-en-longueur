-- Sons du décor (H-057) : eau des cascades et de la fontaine, lave, feu, vent, entendus de près seulement, et départs
-- des surprises (fusée, baleine, poissons). Côté joueur. Réglages et sons dans Config/SonsDecor.
-- Les modèles sont reconnus à leur nom dans la map ; seules les boucles les plus proches de la caméra existent.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("SonsDecor"))
local DecorAnime = require(script.Parent.DecorAnime)

local SonsDecor = {}

local suivis: { [Model]: Config.Boucle } = {} -- modèles sonores présents chez le joueur
local actifs: { [Model]: Sound } = {}
local groupe: SoundGroup

local function creer(objet: Model, id: string, volume: number, vitesse: number?, pres: number, portee: number): Sound?
	local support = objet.PrimaryPart or objet:FindFirstChildWhichIsA("BasePart", true)
	if not support then
		return nil -- pièces pas encore chargées (streaming)
	end
	local s = Instance.new("Sound")
	s.Name = "SonDecor"
	s.SoundId = id
	s.Volume = volume
	s.PlaybackSpeed = vitesse or 1
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMinDistance = pres
	s.RollOffMaxDistance = portee
	s.SoundGroup = groupe
	s.Parent = support
	return s
end

local function suivre(objet: Instance)
	local reglage = Config.BOUCLES[objet.Name]
	if reglage and objet:IsA("Model") then
		suivis[objet] = reglage
	end
end

local function oublier(objet: Instance)
	if suivis[objet :: Model] then
		suivis[objet :: Model] = nil
		local s = actifs[objet :: Model]
		actifs[objet :: Model] = nil
		if s then
			s:Destroy()
		end
	end
end

-- Garde les MAX boucles les plus proches de la caméra
local function actualiser()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local oeil = camera.CFrame.Position
	local proches: { { objet: Model, distance: number } } = {}
	for objet, reglage in suivis do
		local d = (objet:GetPivot().Position - oeil).Magnitude
		if d < reglage.portee then
			table.insert(proches, { objet = objet, distance = d })
		end
	end
	table.sort(proches, function(a, b)
		return a.distance < b.distance
	end)
	local gardes: { [Model]: boolean } = {}
	for i = 1, math.min(Config.MAX, #proches) do
		local objet = proches[i].objet
		gardes[objet] = true
		local actuel = actifs[objet]
		if not actuel or not actuel.Parent then
			local r = suivis[objet]
			local s = creer(objet, r.id, 0, r.vitesse, r.pres, r.portee)
			if s then
				s.Looped = true
				-- départ au hasard : deux cascades voisines ne jouent pas la même chose en même temps
				s.TimePosition = math.random() * 5
				s:Play()
				TweenService:Create(s, TweenInfo.new(0.6), { Volume = r.volume }):Play()
				actifs[objet] = s
			end
		end
	end
	for objet, s in actifs do
		if not gardes[objet] then
			actifs[objet] = nil
			TweenService:Create(s, TweenInfo.new(0.6), { Volume = 0 }):Play()
			Debris:AddItem(s, 0.7)
		end
	end
end

local function depart(objet: Instance)
	local r = Config.DEPARTS[objet.Name]
	local camera = workspace.CurrentCamera
	if not r or not camera or not objet:IsA("Model") then
		return
	end
	if (objet:GetPivot().Position - camera.CFrame.Position).Magnitude > r.portee then
		return
	end
	local s = creer(objet, r.id, r.volume, r.vitesse, r.pres, r.portee)
	if s then
		s:Play()
		task.delay(r.duree, function()
			TweenService:Create(s, TweenInfo.new(0.5), { Volume = 0 }):Play()
		end)
		Debris:AddItem(s, r.duree + 0.6)
	end
end

function SonsDecor.demarrer()
	groupe = Instance.new("SoundGroup")
	groupe.Name = "Decor"
	groupe.Volume = Config.VOLUME_GROUPE
	groupe.Parent = SoundService

	DecorAnime.auDepart(depart)
	task.spawn(function()
		local map = workspace:WaitForChild("Map")
		-- Ces deux signaux suivent aussi le streaming
		map.DescendantAdded:Connect(suivre)
		map.DescendantRemoving:Connect(oublier)
		for _, objet in map:GetDescendants() do
			suivre(objet)
		end
		while true do
			actualiser()
			task.wait(Config.INTERVALLE)
		end
	end)
end

return SonsDecor
