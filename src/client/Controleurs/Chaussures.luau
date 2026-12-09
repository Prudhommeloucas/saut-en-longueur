-- Chaussures (T-306, partie chaussures) : côté joueur.
--   - Les stands de chaussures des autres enclos sont retirés de la vue (D-22) : le joueur ne voit que le sien.
--   - Marcher sur l'anneau de son stand ouvre l'écran « EcranChaussures » ; en sortir le ferme. La croix le ferme
--     aussi, et il ne se rouvre qu'après être sorti de l'anneau.
--   - L'écran est une rangée de cartes qui défile, une par paire (Config/Chaussures) : modèle qui tourne, nom,
--     rareté, bonus de mutation et de taille (D-41), et un bouton : prix (acheter), « PORTER », « PORTÉE » ou « VERROUILLÉ ».
--     Écran provisoire construit par le code (T-307) : le style des écrans reste à faire (T-501).
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"):WaitForChild("Chaussures"))
local Textes = require(Shared:WaitForChild("Config"):WaitForChild("Textes"))
local Sons = require(Shared:WaitForChild("Config"):WaitForChild("Sons"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))

local joueur = Players.LocalPlayer
local modeles = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Chaussures")

local POLICE = Enum.Font.FredokaOne
local BLANC = Color3.new(1, 1, 1)
local SOMBRE = Color3.fromHex("#1C2A4A")
local CREME = Color3.fromHex("#FFF6E0")
local BLEU = Color3.fromHex("#3AA9EE")
local ROUGE = Color3.fromHex("#F0233A")
local OR = Color3.fromHex("#FFE14D")
local BOUTONS = { -- fond, bord
	acheter = { Color3.fromHex("#3DD63D"), Color3.fromHex("#17721A") },
	porter = { Color3.fromHex("#2F8CFF"), Color3.fromHex("#14468C") },
	portee = { Color3.fromHex("#9AA0A6"), Color3.fromHex("#4A4F55") },
	verrou = { Color3.fromHex("#6B7078"), Color3.fromHex("#33363B") },
}

local Controleur = {}

local etat = { possede = { [Config.DEPART] = true } :: { [string]: boolean }, porte = Config.DEPART }
local ecran: ScreenGui
local lblPieces: TextLabel
type Carte = { cadre: Frame, vue: ViewportFrame, modele: Model?, bouton: TextButton, bord: UIStroke }
local cartes: { [string]: Carte } = {}

---------------------------------------------------------------- Stands visibles du seul propriétaire

local stands: { [Instance]: Instance } = {} -- [stand] = son parent dans la map
local cache = Instance.new("Folder")
cache.Name = "StandsChaussuresCaches"

local function majStands()
	local mien = joueur:GetAttribute("Enclos")
	for stand, parent in stands do
		local visible = mien ~= nil and stand:GetAttribute("Enclos") == mien
		stand.Parent = if visible then parent else cache
	end
end

local function suivreStand(stand: Instance)
	if stands[stand] or not stand:IsDescendantOf(workspace) then
		return
	end
	stands[stand] = stand.Parent :: Instance
	majStands()
end

-- Anneau de son propre stand (nil si le joueur n'a pas d'enclos ou si le stand n'est pas chargé)
local function maZone(): BasePart?
	local mien = joueur:GetAttribute("Enclos")
	for stand in stands do
		if mien ~= nil and stand:GetAttribute("Enclos") == mien and stand:IsDescendantOf(workspace) then
			local z = stand:FindFirstChild("ZoneInteraction", true)
			return if z and z:IsA("BasePart") then z else nil
		end
	end
	return nil
end

---------------------------------------------------------------- Écran

local function texte(parent: Instance, nom: string, pos: UDim2, taille: UDim2, couleur: Color3): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = nom
	t.BackgroundTransparency = 1
	t.Position = pos
	t.Size = taille
	t.Font = POLICE
	t.TextScaled = true
	t.TextColor3 = couleur
	t.TextStrokeColor3 = SOMBRE
	t.TextStrokeTransparency = 0
	t.Text = ""
	t.Parent = parent
	return t
end

local function coins(parent: Instance, rayon: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, rayon)
	c.Parent = parent
end

local function contour(parent: Instance, couleur: Color3, epaisseur: number): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = couleur
	s.Thickness = epaisseur
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function majCarte(id: string)
	local carte = cartes[id]
	local numero = Config.NUMERO[id]
	local paire = Config.PAIRES[numero]
	local precedente = Config.PAIRES[numero - 1]
	local verrou = Config.DANS_L_ORDRE and precedente ~= nil and not etat.possede[precedente.id]
	local style, libelle
	if etat.porte == id then
		style, libelle = "portee", Textes.CHAUSSURES_PORTEE
	elseif etat.possede[id] then
		style, libelle = "porter", Textes.CHAUSSURES_PORTER
	elseif verrou then
		style, libelle = "verrou", Textes.CHAUSSURES_VERROU
	elseif paire.prix == 0 then
		style, libelle = "acheter", Textes.CHAUSSURES_GRATUIT
	else
		style, libelle = "acheter", string.format(Textes.CHAUSSURES_PIECES, Nombres.abreger(paire.prix))
	end
	carte.bouton.Text = libelle
	carte.bouton.BackgroundColor3 = BOUTONS[style][1]
	carte.bouton.TextStrokeColor3 = BOUTONS[style][2]
	carte.bord.Color = BOUTONS[style][2]
	carte.bouton.AutoButtonColor = style == "acheter" or style == "porter"
	-- Paire verrouillée : modèle en silhouette sombre
	carte.vue.ImageColor3 = if verrou then Color3.fromRGB(35, 35, 45) else BLANC
end

local function majCartes()
	for id in cartes do
		majCarte(id)
	end
end

local function nouvelleCarte(liste: ScrollingFrame, paire: Config.Paire, numero: number)
	local couleur = Color3.fromHex(Config.COULEURS_RARETE[paire.rarete] or "#9AA4B2")
	local cadre = Instance.new("Frame")
	cadre.Name = paire.id
	cadre.LayoutOrder = numero
	cadre.Size = UDim2.fromOffset(140, 198)
	cadre.BackgroundColor3 = BLANC
	coins(cadre, 12)
	contour(cadre, couleur, 3)

	local vue = Instance.new("ViewportFrame")
	vue.Name = "Modele"
	vue.Position = UDim2.fromOffset(8, 8)
	vue.Size = UDim2.fromOffset(124, 92)
	vue.BackgroundColor3 = Color3.fromHex("#E6F4FF")
	vue.Ambient = Color3.fromRGB(170, 170, 170)
	vue.LightColor = BLANC
	vue.LightDirection = Vector3.new(-0.4, -1, -0.6)
	coins(vue, 10)
	vue.Parent = cadre
	local source = modeles:FindFirstChild(paire.id)
	local modele = if source and source:IsA("Model") then source:Clone() else nil
	if modele then
		Interface.vue(vue, modele, 0.95)
	end

	local nom = texte(cadre, "Nom", UDim2.fromOffset(6, 102), UDim2.fromOffset(128, 22), SOMBRE)
	nom.TextStrokeTransparency = 1 -- sombre sur fond blanc, sans contour
	nom.Text = paire.nom
	texte(cadre, "Rarete", UDim2.fromOffset(6, 124), UDim2.fromOffset(128, 16), couleur).Text = paire.rarete
	-- Bonus de la paire sur les chances de mutation et de taille (D-41)
	local bonus = Config.bonus(numero)
	local lblBonus = texte(cadre, "Bonus", UDim2.fromOffset(6, 140), UDim2.fromOffset(128, 14), SOMBRE)
	lblBonus.TextStrokeTransparency = 1
	lblBonus.Text = if bonus <= 1
		then Textes.CHAUSSURES_SANS_BONUS
		else string.format(Textes.CHAUSSURES_BONUS, (string.gsub(string.format("%.2f", bonus), "%.", ",")))

	local bouton = Instance.new("TextButton")
	bouton.Name = "Bouton"
	bouton.Position = UDim2.fromOffset(8, 158)
	bouton.Size = UDim2.fromOffset(124, 32)
	bouton.Font = POLICE
	bouton.TextScaled = true
	bouton.TextColor3 = BLANC
	bouton.TextStrokeTransparency = 0
	coins(bouton, 10)
	local bord = contour(bouton, SOMBRE, 3)
	local marge = Instance.new("UIPadding")
	marge.PaddingTop = UDim.new(0, 5)
	marge.PaddingBottom = UDim.new(0, 5)
	marge.PaddingLeft = UDim.new(0, 6)
	marge.PaddingRight = UDim.new(0, 6)
	marge.Parent = bouton
	bouton.Parent = cadre
	bouton.Activated:Connect(function()
		if etat.porte == paire.id then
			return
		elseif etat.possede[paire.id] then
			Remotes.PorterChaussures:FireServer(paire.id)
		else
			Remotes.AcheterChaussures:FireServer(paire.id)
		end
	end)

	cadre.Parent = liste
	cartes[paire.id] = { cadre = cadre, vue = vue, modele = modele, bouton = bouton, bord = bord }
end

local function construire()
	ecran = Instance.new("ScreenGui")
	ecran.Name = "EcranChaussures"
	ecran.ResetOnSpawn = false
	ecran.Enabled = false
	ecran.DisplayOrder = 5
	ecran.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	-- Racine à la taille de conception (844 × 390), mise à l'échelle de l'écran
	local racine = Instance.new("Frame")
	racine.Name = "Racine"
	racine.AnchorPoint = Vector2.new(0.5, 0.5)
	racine.Position = UDim2.fromScale(0.5, 0.5)
	racine.Size = UDim2.fromOffset(844, 390)
	racine.BackgroundTransparency = 1
	racine.Parent = ecran
	local echelle = Instance.new("UIScale")
	echelle.Name = "Echelle"
	echelle.Parent = racine
	Interface.suivreEchelle(echelle)

	local fenetre = Instance.new("Frame")
	fenetre.Name = "Fenetre"
	fenetre.AnchorPoint = Vector2.new(0.5, 0.5)
	fenetre.Position = UDim2.fromScale(0.5, 0.52)
	fenetre.Size = UDim2.fromOffset(640, 272)
	fenetre.BackgroundColor3 = CREME
	coins(fenetre, 16)
	contour(fenetre, SOMBRE, 4)
	fenetre.Parent = racine

	local bandeau = Instance.new("Frame")
	bandeau.Name = "Bandeau"
	bandeau.Size = UDim2.fromOffset(640, 46)
	bandeau.BackgroundColor3 = BLEU
	coins(bandeau, 16)
	bandeau.Parent = fenetre
	texte(bandeau, "Titre", UDim2.fromOffset(18, 6), UDim2.fromOffset(300, 34), BLANC).Text = Textes.CHAUSSURES_TITRE
	lblPieces = texte(bandeau, "Pieces", UDim2.fromOffset(330, 10), UDim2.fromOffset(250, 26), OR)
	lblPieces.TextXAlignment = Enum.TextXAlignment.Right
	local titre = bandeau:FindFirstChild("Titre") :: TextLabel
	titre.TextXAlignment = Enum.TextXAlignment.Left

	local fermer = Instance.new("TextButton")
	fermer.Name = "Fermer"
	fermer.AnchorPoint = Vector2.new(0.5, 0.5)
	fermer.Position = UDim2.new(1, -4, 0, 4)
	fermer.Size = UDim2.fromOffset(40, 40)
	fermer.BackgroundColor3 = ROUGE
	fermer.Font = POLICE
	fermer.Text = "X"
	fermer.TextScaled = true
	fermer.TextColor3 = BLANC
	fermer.TextStrokeTransparency = 0
	fermer.ZIndex = 3
	coins(fermer, 20)
	contour(fermer, SOMBRE, 3)
	fermer.Parent = fenetre

	local liste = Instance.new("ScrollingFrame")
	liste.Name = "Liste"
	liste.Position = UDim2.fromOffset(12, 56)
	liste.Size = UDim2.fromOffset(616, 210)
	liste.BackgroundTransparency = 1
	liste.BorderSizePixel = 0
	liste.ScrollingDirection = Enum.ScrollingDirection.X
	liste.AutomaticCanvasSize = Enum.AutomaticSize.X
	liste.CanvasSize = UDim2.new()
	liste.ScrollBarThickness = 6
	liste.ScrollBarImageColor3 = SOMBRE
	liste.Parent = fenetre
	local disposition = Instance.new("UIListLayout")
	disposition.FillDirection = Enum.FillDirection.Horizontal
	disposition.SortOrder = Enum.SortOrder.LayoutOrder
	disposition.Padding = UDim.new(0, 12)
	disposition.Parent = liste
	local marge = Instance.new("UIPadding")
	marge.PaddingLeft = UDim.new(0, 4)
	marge.PaddingTop = UDim.new(0, 2)
	marge.Parent = liste

	for numero, paire in Config.PAIRES do
		nouvelleCarte(liste, paire, numero)
	end
	ecran.Parent = joueur:WaitForChild("PlayerGui")
	return fermer
end

local function majPieces()
	local ls = joueur:FindFirstChild("leaderstats")
	local pieces = ls and ls:FindFirstChild("Argent") :: NumberValue?
	lblPieces.Text = string.format(Textes.CHAUSSURES_PIECES, Nombres.abreger(if pieces then pieces.Value else 0))
end

---------------------------------------------------------------- Ouverture sur l'anneau

local ouvertParAnneau = false -- l'écran a été ouvert en marchant sur l'anneau
local fermeSurAnneau = false -- fermé par la croix sans quitter l'anneau : ne pas le rouvrir

local function ouvrir()
	majPieces()
	majCartes()
	Remotes.DemanderChaussures:FireServer()
	Interface.ouvrir(ecran)
end

local function surAnneau(): boolean
	local zone = maZone()
	local char = joueur.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not (zone and hrp) then
		return false
	end
	local rayon = math.max(zone.Size.X, zone.Size.Y, zone.Size.Z) / 2
	local ecart = hrp.Position - zone.Position
	return Vector3.new(ecart.X, 0, ecart.Z).Magnitude <= rayon + 0.5 and math.abs(ecart.Y) < 6
end

function Controleur.demarrer()
	local fermer = construire()
	fermer.Activated:Connect(function()
		Interface.fermer(ecran)
		fermeSurAnneau = ouvertParAnneau
		ouvertParAnneau = false
	end)

	-- Stands : visibles du seul propriétaire
	cache.Parent = ReplicatedStorage
	CollectionService:GetInstanceAddedSignal("StandChaussures"):Connect(suivreStand)
	for _, stand in CollectionService:GetTagged("StandChaussures") do
		suivreStand(stand)
	end
	joueur:GetAttributeChangedSignal("Enclos"):Connect(majStands)

	-- État envoyé par le serveur ; un son quand une nouvelle paire arrive
	local son = Instance.new("Sound")
	son.Name = "SonAchatChaussures"
	son.SoundId = Sons.Pieces
	son.Volume = 0.8
	son.Parent = SoundService
	Remotes.ChaussuresEtat.OnClientEvent:Connect(function(nouvel)
		if type(nouvel) ~= "table" then
			return
		end
		local avant = etat.possede
		etat = { possede = nouvel.possede or {}, porte = nouvel.porte or Config.DEPART }
		for id in etat.possede do
			if not avant[id] then
				son:Play()
				break
			end
		end
		majCartes()
	end)

	-- Pièces affichées dans le bandeau
	task.spawn(function()
		local ls = joueur:WaitForChild("leaderstats", 60)
		local pieces = ls and ls:WaitForChild("Argent", 60)
		if pieces then
			pieces.Changed:Connect(function()
				if ecran.Enabled then
					majPieces()
				end
			end)
		end
	end)

	-- Modèles qui tournent sur les cartes, écran ouvert seulement
	RunService.RenderStepped:Connect(function()
		if not ecran.Enabled then
			return
		end
		local angle = os.clock() * 0.9
		for _, carte in cartes do
			if carte.modele then
				carte.modele:PivotTo(CFrame.Angles(0, angle, 0))
			end
		end
	end)

	-- Anneau du stand : entrer ouvre, sortir ferme
	task.spawn(function()
		while true do
			task.wait(0.15)
			local dedans = surAnneau()
			if dedans and not ecran.Enabled and not fermeSurAnneau then
				ouvertParAnneau = true
				ouvrir()
			elseif not dedans then
				fermeSurAnneau = false
				if ouvertParAnneau then
					ouvertParAnneau = false
					Interface.fermer(ecran)
				end
			end
		end
	end)
end

return Controleur
