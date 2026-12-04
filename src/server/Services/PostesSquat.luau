-- PostesSquat : pose une machine à squat au poste de squat de chaque enclos (Model tagué « PosteSquat » dans la map),
-- avec autour un cercle de tirets blancs au sol (comme l'anneau des cabanes, sans disque dedans). La machine est une
-- copie d'une machine de ServerStorage.MachinesSquat, posée au centre de la Part « Emprise » du poste (invisible, au
-- sol), tournée comme elle : le joueur regarde où regarde l'emprise (vers le couloir), barre parallèle à l'entrée de
-- l'enclos. Le contrôleur client PoseSquat y fait faire les squats.
--
-- La machine suit la cage du propriétaire de l'enclos : celle dont l'attribut Style est la matière de son niveau de
-- cage (attribut NiveauCage du joueur, Squat.CAGES), sinon « Simple ». Sans propriétaire, ou tant que NiveauCage
-- n'existe pas (T-302), c'est « Simple ». Elle est reposée quand l'enclos change de propriétaire ou la cage de niveau.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local SquatConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Squat"))

local PostesSquat = {}

local PROVISOIRES = { Base = true, Poteau = true, Barre = true } -- anciennes pièces provisoires, si elles restent
local PAR_DEFAUT = "Simple"

-- Cercle de tirets autour de la machine : à MARGE_CERCLE studs de son coin le plus éloigné, tirets de la taille de
-- ceux des cabanes (TIRET de long pour PAS_TIRETS de cercle)
local MARGE_CERCLE = 0.6
local TIRET = Vector3.new(0.95, 0.15, 0.45)
local PAS_TIRETS = 1.75

type Poste = { modele: Model, enclos: Model?, sol: CFrame, nom: string? }
local postes: { Poste } = {}
local suivis: { [Player]: RBXScriptConnection } = {}

local function proprietaire(p: Poste): Player?
	local id = p.enclos and p.enclos:GetAttribute("Proprietaire")
	return if type(id) == "number" then Players:GetPlayerByUserId(id) else nil
end

-- Nom de la machine pour ce poste, d'après la cage de son propriétaire
local function machineVoulue(p: Poste): string
	local modeles = ServerStorage:FindFirstChild("MachinesSquat")
	local joueur = proprietaire(p)
	local niveau = joueur and joueur:GetAttribute("NiveauCage")
	local cage = type(niveau) == "number" and SquatConfig.CAGES[math.clamp(math.floor(niveau), 1, #SquatConfig.CAGES)]
	if modeles and cage then
		for _, m in modeles:GetChildren() do
			if m:IsA("Model") and m:GetAttribute("Style") == cage.matiere then
				return m.Name
			end
		end
	end
	return PAR_DEFAUT
end

-- Cercle de tirets blancs lumineux au sol, tout autour de la machine
local function cercle(p: Poste, machine: Model)
	local ancien = p.modele:FindFirstChild("Anneau")
	if ancien then
		ancien:Destroy()
	end
	local _, taille = machine:GetBoundingBox()
	local rayon = math.sqrt((taille.X / 2) ^ 2 + (taille.Z / 2) ^ 2) + MARGE_CERCLE
	local n = math.max(12, math.floor(2 * math.pi * rayon / PAS_TIRETS + 0.5))
	local a = Instance.new("Model")
	a.Name = "Anneau"
	for k = 0, n - 1 do
		local ang = (k + 0.5) * 2 * math.pi / n
		local t = Instance.new("Part")
		t.Name = "Tiret"
		t.Anchored = true
		t.CanCollide = false
		t.CanQuery = false
		t.CanTouch = false
		t.CastShadow = false
		t.Material = Enum.Material.Neon
		t.Color = Color3.new(1, 1, 1)
		t.Size = TIRET
		t.CFrame = p.sol
			* CFrame.new(rayon * math.sin(ang), TIRET.Y / 2 + 0.01, rayon * math.cos(ang))
			* CFrame.Angles(0, ang, 0)
		t.Parent = a
	end
	a.Parent = p.modele
end

local function poser(p: Poste)
	local nom = machineVoulue(p)
	if p.nom == nom then
		return
	end
	local modeles = ServerStorage:FindFirstChild("MachinesSquat")
	local source = modeles and modeles:FindFirstChild(nom)
	if not (source and source:IsA("Model")) then
		warn("[PostesSquat] machine introuvable : ServerStorage.MachinesSquat." .. nom)
		return
	end
	local ancienne = p.modele:FindFirstChild("Machine")
	if ancienne then
		ancienne:Destroy()
	end
	local m = source:Clone()
	m.Name = "Machine"
	m:SetAttribute("Machine", nom)
	-- Pivot de la machine : au sol, au centre, tourné vers −Z (là où regarde le joueur) : ici vers l'enclos
	-- (pivot de la machine : au sol, au centre, tourné vers −Z, là où regarde le joueur)
	m:PivotTo(p.sol)
	m.Parent = p.modele
	p.nom = nom
	cercle(p, m)
end

local function preparer(modele: Instance)
	if not modele:IsA("Model") then
		return
	end
	-- Sol du poste et sens du joueur : l'Emprise (au sol, LookVector = là où il regarde). Sans emprise (ancienne
	-- place), le bas du poste, dos à l'enclos.
	local emprise = modele:FindFirstChild("Emprise")
	local enclos = modele.Parent
	local sol: CFrame
	if emprise and emprise:IsA("BasePart") then
		local bas = emprise.Position - Vector3.new(0, emprise.Size.Y / 2, 0)
		local avant = emprise.CFrame.LookVector * Vector3.new(1, 0, 1)
		sol = CFrame.lookAt(bas, bas + avant)
	else
		local centre, taille = modele:GetBoundingBox()
		local bas = centre.Position - Vector3.new(0, taille.Y / 2, 0)
		local solEnclos = enclos and enclos:FindFirstChild("Sol")
		local avant = if solEnclos and solEnclos:IsA("BasePart")
			then (bas - solEnclos.Position) * Vector3.new(1, 0, 1)
			else Vector3.new(1, 0, 0)
		sol = CFrame.lookAt(bas, bas + avant)
	end
	for _, k in modele:GetChildren() do
		if PROVISOIRES[k.Name] and k:IsA("BasePart") then
			k:Destroy()
		end
	end
	local p: Poste = {
		modele = modele,
		enclos = if enclos and enclos:IsA("Model") then enclos else nil,
		sol = sol,
	}
	table.insert(postes, p)
	poser(p)
	if p.enclos then
		p.enclos:GetAttributeChangedSignal("Proprietaire"):Connect(function()
			poser(p)
		end)
	end
end

local function reposerTous()
	for _, p in postes do
		poser(p)
	end
end

function PostesSquat.demarrer()
	for _, modele in CollectionService:GetTagged("PosteSquat") do
		preparer(modele)
	end
	Players.PlayerAdded:Connect(function(joueur)
		suivis[joueur] = joueur:GetAttributeChangedSignal("NiveauCage"):Connect(reposerTous)
	end)
	Players.PlayerRemoving:Connect(function(joueur)
		if suivis[joueur] then
			suivis[joueur]:Disconnect()
			suivis[joueur] = nil
		end
	end)
end

return PostesSquat
