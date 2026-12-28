-- Enclos (T-305) : côté joueur.
--   - Panneau en bois devant chaque enclos (« PanneauAgrandir », Part « Planche ») : « animaux > places après
--     amélioration » en blanc, et un bouton vert cliquable avec le prix. Le bouton envoie « AmeliorerEnclos » ; le
--     serveur vérifie le propriétaire et les pièces. Au niveau maximal : « animaux / places » et un bouton gris
--     « MAX ». Rien sur le panneau d'un enclos libre.
--     Un bouton n'est cliquable que si son SurfaceGui est dans le PlayerGui : le panneau est donc construit ici.
--   - Un son quand son enclos monte de niveau.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"):WaitForChild("Enclos"))
local Passes = require(Shared:WaitForChild("Config"):WaitForChild("Passes"))
local Textes = require(Shared:WaitForChild("Config"):WaitForChild("Textes"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Map = require(Shared:WaitForChild("Util"):WaitForChild("Map"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))

local joueur = Players.LocalPlayer

local POLICE = Enum.Font.FredokaOne
local BLANC = Color3.new(1, 1, 1)
local VERT = Color3.fromHex("#3DD63D")
local VERT_FONCE = Color3.fromHex("#17721A")
local GRIS = Color3.fromHex("#9AA0A6")
local GRIS_FONCE = Color3.fromHex("#4A4F55")
local BRUN = Color3.fromHex("#4A2C10")

local PORTEE_MANETTE = 16 -- studs où la touche Y agit sur le panneau

local Controleur = {}

-- Face de la Part la plus tournée vers cette direction
local function faceVers(part: BasePart, direction: Vector3): Enum.NormalId
	local meilleure, score = Enum.NormalId.Front, -math.huge
	for _, face in Enum.NormalId:GetEnumItems() do
		local s = part.CFrame:VectorToWorldSpace(Vector3.FromNormalId(face)):Dot(direction)
		if s > score then
			meilleure, score = face, s
		end
	end
	return meilleure
end

local function panneau(modele: Instance)
	local pa = modele:WaitForChild("PanneauAgrandir", 30)
	local planche = pa and pa:WaitForChild("Planche", 30)
	local sol = modele:WaitForChild("Sol", 30)
	if not (planche and planche:IsA("BasePart") and sol and sol:IsA("BasePart")) then
		return
	end

	local gui = Instance.new("SurfaceGui")
	gui.Name = "PanneauEnclos" .. tostring(modele:GetAttribute("Numero"))
	gui.ResetOnSpawn = false
	gui.Adornee = planche
	gui.Face = faceVers(planche, sol.CFrame.RightVector) -- vers l'entrée de l'enclos
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 50
	gui.LightInfluence = 0
	gui.MaxDistance = 150

	local places = Instance.new("TextLabel")
	places.Name = "Places"
	places.BackgroundTransparency = 1
	places.AnchorPoint = Vector2.new(0.5, 0)
	places.Position = UDim2.fromScale(0.5, 0.05)
	places.Size = UDim2.fromScale(0.92, 0.42)
	places.Font = POLICE
	places.TextScaled = true
	places.TextColor3 = BLANC
	places.TextStrokeColor3 = BRUN
	places.TextStrokeTransparency = 0
	places.Parent = gui

	local bouton = Instance.new("TextButton")
	bouton.Name = "Ameliorer"
	bouton.AnchorPoint = Vector2.new(0.5, 0)
	bouton.Position = UDim2.fromScale(0.5, 0.52)
	bouton.Size = UDim2.fromScale(0.84, 0.4)
	bouton.BackgroundColor3 = VERT
	bouton.AutoButtonColor = true
	bouton.Font = POLICE
	bouton.TextScaled = true
	bouton.TextColor3 = BLANC
	bouton.TextStrokeTransparency = 0
	bouton.Parent = gui
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0.3, 0)
	coin.Parent = bouton
	local bord = Instance.new("UIStroke")
	bord.Thickness = 3
	bord.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	bord.Parent = bouton
	local marge = Instance.new("UIPadding")
	marge.PaddingTop = UDim.new(0.14, 0)
	marge.PaddingBottom = UDim.new(0.14, 0)
	marge.PaddingLeft = UDim.new(0.06, 0)
	marge.PaddingRight = UDim.new(0.06, 0)
	marge.Parent = bouton

	local proprietaire: Player? = nil
	local suivi: RBXScriptConnection? = nil

	local function afficher()
		local id = modele:GetAttribute("Proprietaire")
		local niveau = modele:GetAttribute("Niveau")
		local actuel = type(niveau) == "number" and Config.NIVEAUX[niveau]
		gui.Enabled = id ~= nil and actuel ~= nil
		if not (id and actuel) then
			return
		end
		local animaux = proprietaire and proprietaire:GetAttribute("AnimauxEnclos") or 0
		local suivant = Config.NIVEAUX[niveau + 1]
		local enPlus = if proprietaire and Passes.possede(proprietaire, "GrandEnclos") then Passes.PLACES_EN_PLUS else 0
		if suivant then
			places.Text = string.format(Textes.ENCLOS_PLACES, animaux, suivant.places + enPlus)
			bouton.Text = string.format(Textes.ENCLOS_PRIX, Nombres.abreger(suivant.prix))
			bouton.BackgroundColor3 = VERT
			bouton.TextStrokeColor3 = VERT_FONCE
			bord.Color = VERT_FONCE
		else
			places.Text = string.format(Textes.ENCLOS_PLACES_MAX, animaux, actuel.places + enPlus)
			bouton.Text = Textes.ENCLOS_BOUTON_MAX
			bouton.BackgroundColor3 = GRIS
			bouton.TextStrokeColor3 = GRIS_FONCE
			bord.Color = GRIS_FONCE
		end
	end

	-- Suit le nombre d'animaux et le passe Grand enclos du propriétaire actuel
	local function suivreProprietaire()
		if suivi then
			suivi:Disconnect()
			suivi = nil
		end
		local id = modele:GetAttribute("Proprietaire")
		proprietaire = if type(id) == "number" then Players:GetPlayerByUserId(id) else nil
		if proprietaire then
			suivi = proprietaire.AttributeChanged:Connect(function(nom)
				if nom == "AnimauxEnclos" or nom == Passes.attribut("GrandEnclos") then
					afficher()
				end
			end)
		end
		afficher()
	end

	local function ameliorer()
		local suivant = Config.NIVEAUX[(modele:GetAttribute("Niveau") or 0) + 1]
		if suivant and modele:GetAttribute("Proprietaire") == joueur.UserId then
			Remotes.AmeliorerEnclos:FireServer()
		end
	end
	bouton.Activated:Connect(ameliorer)
	-- Manette : Y achète, à côté du panneau (H-049)
	Interface.raccourci(
		bouton,
		Enum.KeyCode.ButtonY,
		ameliorer,
		UDim2.fromScale(0, 0.5),
		UDim2.fromScale(0.3, 1.2),
		function(): number?
			if modele:GetAttribute("Proprietaire") ~= joueur.UserId then
				return nil
			end
			local d = joueur:DistanceFromCharacter(planche.Position)
			return if d > 0 and d <= PORTEE_MANETTE then d else nil
		end
	)
	modele:GetAttributeChangedSignal("Proprietaire"):Connect(suivreProprietaire)
	modele:GetAttributeChangedSignal("Niveau"):Connect(afficher)
	Players.PlayerAdded:Connect(suivreProprietaire) -- propriétaire arrivé après l'attribut
	gui.Parent = joueur:WaitForChild("PlayerGui")
	suivreProprietaire()
end

function Controleur.demarrer()
	Map.surChaque("Enclos", panneau)

	local niveau = joueur:GetAttribute("NiveauEnclos")
	joueur:GetAttributeChangedSignal("NiveauEnclos"):Connect(function()
		local nouveau = joueur:GetAttribute("NiveauEnclos")
		if type(niveau) == "number" and type(nouveau) == "number" and nouveau > niveau then
			Audio.jouer("Amelioration")
		end
		niveau = nouveau
	end)
end

return Controleur
