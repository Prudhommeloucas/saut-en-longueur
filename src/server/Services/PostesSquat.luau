-- PostesSquat : pose une machine à squat au poste de squat de chaque enclos (Model tagué « PosteSquat » dans la map).
-- Au lancement, les pièces provisoires du poste (Base, Poteau, Barre) sont retirées et remplacées par une copie d'une
-- machine de ServerStorage.MachinesSquat, posée au sol au centre du poste, barre parallèle à l'entrée de l'enclos,
-- le joueur tourné vers ses animaux. Le contrôleur client PoseSquat y fait faire les squats.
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

local PROVISOIRES = { Base = true, Poteau = true, Barre = true } -- pièces du poste provisoire de la map
local PAR_DEFAUT = "Simple"

type Poste = { modele: Model, enclos: Model?, sol: CFrame, avant: Vector3, nom: string? }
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
	m:PivotTo(CFrame.lookAt(p.sol.Position, p.sol.Position + p.avant))
	m.Parent = p.modele
	p.nom = nom
end

local function preparer(modele: Instance)
	if not modele:IsA("Model") then
		return
	end
	-- Sol du poste : le dessous de sa Base provisoire, sinon le bas de son emprise
	local base = modele:FindFirstChild("Base")
	local centre, taille = modele:GetBoundingBox()
	local sol = if base and base:IsA("BasePart")
		then base.CFrame * CFrame.new(0, -base.Size.Y / 2, 0)
		else centre * CFrame.new(0, -taille.Y / 2, 0)
	-- Le joueur regarde vers l'enclos : vers le centre de son Sol, à plat
	local enclos = modele.Parent
	local solEnclos = enclos and enclos:FindFirstChild("Sol")
	local avant = Vector3.new(-1, 0, 0)
	if solEnclos and solEnclos:IsA("BasePart") then
		local d = (solEnclos.Position - sol.Position) * Vector3.new(1, 0, 1)
		-- seulement l'axe principal, pour rester parallèle à l'entrée de l'enclos
		avant = if math.abs(d.X) >= math.abs(d.Z)
			then Vector3.new(math.sign(d.X), 0, 0)
			else Vector3.new(0, 0, math.sign(d.Z))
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
		avant = avant,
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
