-- CageSquat (T-302) : panneau flottant au-dessus de SA machine à squat (Entraînement.md, « La cage à squat ») :
-- charge du niveau suivant, sueur par squat qu'il donne, bouton vert avec le prix (gris s'il manque de l'argent,
-- « MAX » au dernier niveau, « Descends ! » tant que le joueur est sur la machine : la reposer sous lui coupe
-- son mouvement, H-028). Le bouton envoie « AmeliorerCage » ; le serveur vérifie l'argent, monte NiveauCage et
-- le service PostesSquat repose la machine (Squat.machine). Un bouton de BillboardGui n'est cliquable que dans le
-- PlayerGui : le panneau est construit ici, posé sur l'« Emprise » du poste de son enclos.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Squat = require(Shared:WaitForChild("Config"):WaitForChild("Squat"))
local Textes = require(Shared:WaitForChild("Config"):WaitForChild("Textes"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Map = require(Shared:WaitForChild("Util"):WaitForChild("Map"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))

local player = Players.LocalPlayer

local POLICE = Enum.Font.FredokaOne
local VERT = Color3.fromHex("#3DD63D")
local GRIS = Color3.fromHex("#9AA0A6")
local BLEU = Color3.fromHex("#7FD3FF")

local PORTEE_MANETTE = 16 -- studs où la touche Y agit sur le panneau

local CageSquat = {}

local function texte(parent: Instance, nom: string, y: number, h: number, couleur: Color3): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = nom
	t.BackgroundTransparency = 1
	t.Position = UDim2.fromScale(0, y)
	t.Size = UDim2.fromScale(1, h)
	t.Font = POLICE
	t.TextScaled = true
	t.TextColor3 = couleur
	t.TextStrokeTransparency = 0
	t.Parent = parent
	return t
end

function CageSquat.demarrer()
	local gui = Instance.new("BillboardGui")
	gui.Name = "PanneauCage"
	gui.ResetOnSpawn = false
	gui.Size = UDim2.fromScale(9, 4.5)
	gui.LightInfluence = 0
	gui.MaxDistance = 120
	gui.Active = true
	gui.Enabled = false
	local titre = texte(gui, "Titre", 0, 0.3, Color3.new(1, 1, 1))
	local sueur = texte(gui, "Sueur", 0.3, 0.24, BLEU)
	local bouton = Instance.new("TextButton")
	bouton.Name = "Acheter"
	bouton.AnchorPoint = Vector2.new(0.5, 0)
	bouton.Position = UDim2.fromScale(0.5, 0.58)
	bouton.Size = UDim2.fromScale(0.6, 0.38)
	bouton.Font = POLICE
	bouton.TextScaled = true
	bouton.TextColor3 = Color3.new(1, 1, 1)
	bouton.TextStrokeTransparency = 0
	bouton.Parent = gui
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0.3, 0)
	coin.Parent = bouton
	local bord = Instance.new("UIStroke")
	bord.Thickness = 3
	bord.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	bord.Parent = bouton
	gui.Parent = player:WaitForChild("PlayerGui")

	local argent: NumberValue? = nil

	local function afficher()
		local cage = player:GetAttribute("NiveauCage")
		local poste: Instance? = nil
		for _, p in CollectionService:GetTagged("PosteSquat") do
			if p:GetAttribute("Enclos") == player:GetAttribute("Enclos") then
				poste = p
			end
		end
		local emprise = poste and poste:FindFirstChild("Emprise")
		local machine = poste and poste:FindFirstChild("Machine")
		gui.Enabled = type(cage) == "number" and emprise ~= nil
		if not (type(cage) == "number" and emprise and emprise:IsA("BasePart")) then
			return
		end
		gui.Adornee = emprise
		local haut = 10
		if machine and machine:IsA("Model") then
			local cf, taille = machine:GetBoundingBox()
			haut = cf.Position.Y + taille.Y / 2 - emprise.Position.Y + 3
		end
		gui.StudsOffsetWorldSpace = Vector3.new(0, haut, 0)
		local suivante = Squat.CAGES[cage + 1]
		if suivante then
			local prix = Squat.prixCage(cage + 1)
			titre.Text = string.format(Textes.CAGE_TITRE, suivante.nom)
			sueur.Text = string.format(Textes.CAGE_SUEUR, Nombres.abreger(Squat.sueurRepetition(cage + 1)))
			local assez = argent ~= nil and argent.Value >= prix
			local dessus = player:GetAttribute("SurMachine") == true
			bouton.Text = if assez and dessus
				then Textes.CAGE_DESCENDRE
				else string.format(Textes.CAGE_PRIX, Nombres.abreger(prix))
			bouton.BackgroundColor3 = if assez and not dessus then VERT else GRIS
		else
			titre.Text = string.format(Textes.CAGE_TITRE, Squat.CAGES[#Squat.CAGES].nom)
			sueur.Text = string.format(Textes.CAGE_SUEUR, Nombres.abreger(Squat.sueurRepetition(cage)))
			bouton.Text = Textes.CAGE_MAX
			bouton.BackgroundColor3 = GRIS
		end
		bord.Color = bouton.BackgroundColor3:Lerp(Color3.new(0, 0, 0), 0.6)
	end

	local function ameliorer()
		if player:GetAttribute("SurMachine") ~= true then
			Remotes.AmeliorerCage:FireServer()
		end
	end
	bouton.Activated:Connect(ameliorer)
	-- Manette : Y achète, à côté du panneau (H-049)
	Interface.raccourci(
		bouton,
		Enum.KeyCode.ButtonY,
		ameliorer,
		UDim2.fromScale(0, 0.5),
		UDim2.fromScale(0.35, 1),
		function(): number?
			local emprise = gui.Adornee
			if not (gui.Enabled and emprise and emprise:IsA("BasePart")) then
				return nil
			end
			local d = player:DistanceFromCharacter(emprise.Position)
			return if d > 0 and d <= PORTEE_MANETTE then d else nil
		end
	)
	player:GetAttributeChangedSignal("SurMachine"):Connect(afficher)
	player:GetAttributeChangedSignal("NiveauCage"):Connect(afficher)
	player:GetAttributeChangedSignal("Enclos"):Connect(afficher)
	-- La machine est reposée par le serveur à chaque niveau de cage : sa hauteur change
	Map.surChaque("PosteSquat", function(p)
		p.ChildAdded:Connect(afficher)
		afficher()
	end)
	task.spawn(function()
		argent = player:WaitForChild("leaderstats"):WaitForChild("Argent") :: NumberValue
		argent.Changed:Connect(afficher)
		afficher()
	end)
	afficher()
end

return CageSquat
