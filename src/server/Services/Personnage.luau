-- Personnage : réglage à l'apparition, paire portée d'Assets.Chaussures aux deux pieds (T-306) et traînées,
-- allumées par le service Saut pendant le vol.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local EffetsConfig = require(Config:WaitForChild("Effets"))
local PersonnageConfig = require(Config:WaitForChild("Personnage"))
local Effets = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Util"):WaitForChild("Effets"))
local Donnees = require(script.Parent.Donnees)

local dossierChaussures = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Chaussures")

local Personnage = {}

local allumees = {} -- [player] = dernier état connu, pour n'activer les traînées qu'au changement

-- Traînée lumineuse derrière une semelle (éteinte par défaut), de `largeur` studs
local function ajouterTrainee(semelle: BasePart, largeur: number)
	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(-largeur / 2, 0, 0)
	a0.Parent = semelle
	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(largeur / 2, 0, 0)
	a1.Parent = semelle
	local t = Instance.new("Trail")
	t.Name = "Trainee"
	t.Enabled = false
	t.Attachment0 = a0
	t.Attachment1 = a1
	t.Lifetime = 0.5
	t.LightEmission = 1
	t.Color = ColorSequence.new(Color3.fromRGB(255, 190, 60), Color3.fromRGB(255, 90, 20))
	t.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
	t.Parent = semelle
end

local function activerTrainees(char: Model, actif: boolean)
	local obj = char:FindFirstChild("ObjetsSaut")
	if not obj then
		return
	end
	for _, d in obj:GetDescendants() do
		if d:IsA("Trail") then
			d.Enabled = actif
		end
	end
end

-- Allume ou éteint les traînées (seulement au changement)
function Personnage.majTrainees(player: Player, char: Model, actives: boolean)
	if allumees[player] ~= actives then
		allumees[player] = actives
		activerTrainees(char, actives)
	end
end

-- Copie prête à porter d'une paire d'Assets.Chaussures : pièces libres, sans masse ni collision, soudées à la Poignee
local function copieModele(id: string): Model?
	local modele = dossierChaussures:FindFirstChild(id)
	if not (modele and modele:IsA("Model") and modele.PrimaryPart) then
		warn("Modèle d'équipement introuvable :", id)
		return nil
	end
	local m = modele:Clone()
	local poignee = m.PrimaryPart :: BasePart
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = false
			d.CanCollide = false
			d.CanTouch = false
			d.CanQuery = false
			d.Massless = true
			if d ~= poignee then
				local w = Instance.new("WeldConstraint")
				w.Part0 = poignee
				w.Part1 = d
				w.Parent = d
			end
		end
	end
	return m
end

-- Pose une copie : sa Poignee à `cf`, soudée à `cible`
local function poser(m: Model, cible: BasePart, cf: CFrame, parent: Instance)
	m:PivotTo(cf)
	local w = Instance.new("WeldConstraint")
	w.Part0 = cible
	w.Part1 = m.PrimaryPart
	w.Parent = m.PrimaryPart
	m.Parent = parent
end

-- Porte les objets du joueur (attribut « Chaussures » : paire d'Assets.Chaussures, service Chaussures)
function Personnage.equiperVisuels(player: Player)
	local char = player.Character
	if not char then
		return
	end
	local ancien = char:FindFirstChild("ObjetsSaut")
	if ancien then
		ancien:Destroy()
	end
	local dossier = Instance.new("Model")
	dossier.Name = "ObjetsSaut"
	dossier.Parent = char

	-- Traînée du corps (T-111) : dans ObjetsSaut, elle s'allume et s'éteint avec les autres traînées
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hrp and hrp:IsA("BasePart") then
		local trainee = Effets.trainee("Trainee", hrp, EffetsConfig.TRAINEE_HAUTEUR, dossier)
		if trainee then
			trainee.Color = EffetsConfig.TRAINEE_NORMALE
		end
	end

	local chaussures = player:GetAttribute("Chaussures")
	if chaussures then
		for _, nom in { "LeftFoot", "RightFoot", "Left Leg", "Right Leg" } do
			local pied = char:FindFirstChild(nom)
			if pied and pied:IsA("BasePart") then
				local m = copieModele(chaussures)
				if m then
					-- La Poignee est au centre du dessus de la semelle : sous le pied, pointe vers l'avant (-Z)
					poser(m, pied, pied.CFrame * CFrame.new(0, -pied.Size.Y / 2, 0), dossier)
					ajouterTrainee(m.PrimaryPart, 1.2)
				end
			end
		end
	end
	allumees[player] = false -- traînées neuves, éteintes
end

local function surPersonnage(player: Player, char: Model)
	local hum = char:WaitForChild("Humanoid", 10)
	if not hum then
		return
	end
	hum.UseJumpPower = true
	hum.WalkSpeed = PersonnageConfig.VITESSE_MARCHE
	char:WaitForChild("HumanoidRootPart", 10)
	task.wait(0.5) -- laisse le temps aux membres d'arriver
	while not Donnees.estCharge(player) and player.Parent do
		task.wait(0.1)
	end
	if player.Character == char then
		Personnage.equiperVisuels(player)
	end
end

local function surJoueur(player: Player)
	player.CharacterAdded:Connect(function(char)
		surPersonnage(player, char)
	end)
	if player.Character then
		task.spawn(surPersonnage, player, player.Character)
	end
end

function Personnage.demarrer()
	Players.PlayerAdded:Connect(surJoueur)
	for _, p in Players:GetPlayers() do
		task.spawn(surJoueur, p)
	end
	Players.PlayerRemoving:Connect(function(player)
		allumees[player] = nil
	end)
end

return Personnage
