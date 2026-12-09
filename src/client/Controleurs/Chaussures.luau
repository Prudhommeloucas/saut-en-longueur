-- Chaussures (T-306, partie chaussures) : côté joueur.
--   - Les stands de chaussures des autres enclos sont retirés de la vue (D-22) : le joueur ne voit que le sien.
--   - Marcher sur l'anneau de son stand ouvre l'écran « EcranChaussures » ; en sortir le ferme. La croix le ferme
--     aussi, et il ne se rouvre qu'après être sorti de l'anneau.
--   - L'écran, construit par le code dans le style des autres fenêtres (EcranVente : fond sombre, bandeau coloré,
--     croix rouge), est une rangée qui défile vers la droite de groupes de trois paires (Config/Chaussures, une zone par groupe), chaque
--     groupe sur un fond de la couleur de sa zone (Config/Index). Carte : modèle qui tourne, nom, rareté, bonus de
--     mutation et de taille (D-41), et un bouton : prix (acheter), « PORTER », « PORTÉE » ou « VERROUILLÉ ».
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"):WaitForChild("Chaussures"))
local IndexConfig = require(Shared:WaitForChild("Config"):WaitForChild("Index"))
local Textes = require(Shared:WaitForChild("Config"):WaitForChild("Textes"))
local Sons = require(Shared:WaitForChild("Config"):WaitForChild("Sons"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))

local joueur = Players.LocalPlayer
local modeles = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Chaussures")

local POLICE = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Bold)
local BLANC = Color3.new(1, 1, 1)
local FOND = Color3.fromHex("2C2F36")
local FOND_SOMBRE = Color3.fromHex("1E2026")
local FOND_VUE = Color3.fromHex("3A3F4A")
local BORD = Color3.fromHex("111111")
local BORD_CLAIR = Color3.fromHex("4A4F59")
local GRIS = Color3.fromHex("9AA4B2")
local VERT = Color3.fromHex("7CFC5A")
local BLEU = Color3.fromHex("3AA9EE")
local PAR_GROUPE = 3
local BOUTONS = { -- dégradé du bouton, du haut vers le bas
	acheter = { "7CFC5A", "2DB84A" },
	porter = { "5AB8FF", "2F7FE0" },
	portee = { "B0B6BE", "6B7280" },
	verrou = { "6B7078", "3A3D44" },
}

local Controleur = {}

local etat = { possede = { [Config.DEPART] = true } :: { [string]: boolean }, porte = Config.DEPART }
local ecran: ScreenGui
local lblPieces: TextLabel
type Carte = {
	cadre: Frame,
	vue: ViewportFrame,
	modele: Model?,
	bouton: ImageButton,
	degrade: UIGradient,
	libelle: TextLabel,
	bord: UIStroke,
	couleur: Color3,
}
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

local function nouveau(classe: string, props: { [string]: any }, parent: Instance?): any
	local o = Instance.new(classe)
	for k, v in props do
		o[k] = v
	end
	o.Parent = parent
	return o
end

local function coins(parent: Instance, rayon: number)
	nouveau("UICorner", { CornerRadius = UDim.new(0, rayon) }, parent)
end

local function contour(parent: Instance, couleur: Color3, epaisseur: number): UIStroke
	return nouveau("UIStroke", {
		Color = couleur,
		Thickness = epaisseur,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

-- Texte en lettres épaisses à contour sombre, comme les autres écrans
local function texte(
	nom: string,
	couleur: Color3,
	taille: number,
	props: { [string]: any },
	parent: Instance
): TextLabel
	local t = nouveau("TextLabel", {
		Name = nom,
		BackgroundTransparency = 1,
		FontFace = POLICE,
		TextColor3 = couleur,
		TextSize = taille,
		Text = "",
	}, parent)
	for k, v in props do
		t[k] = v
	end
	nouveau("UIStroke", { Color = BORD, Thickness = 2 }, t)
	return t
end

-- Bouton arrondi en dégradé, avec son libellé « Texte »
local function bouton(nom: string, couleurs: { string }, props: { [string]: any }, taille: number, parent: Instance)
	local b = nouveau("ImageButton", { Name = nom, BackgroundColor3 = BLANC, AutoButtonColor = false }, parent)
	for k, v in props do
		b[k] = v
	end
	coins(b, 9)
	contour(b, BORD, 2.5)
	local degrade = nouveau("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.fromHex(couleurs[1]), Color3.fromHex(couleurs[2])),
	}, b)
	local libelle = texte("Texte", BLANC, taille, { Size = UDim2.fromScale(1, 1), TextScaled = true }, b)
	nouveau("UITextSizeConstraint", { MaxTextSize = taille }, libelle)
	nouveau("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, libelle)
	return b, degrade, libelle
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
	carte.libelle.Text = libelle
	local c = BOUTONS[style]
	carte.degrade.Color = ColorSequence.new(Color3.fromHex(c[1]), Color3.fromHex(c[2]))
	-- paire portée : contour blanc ; sinon celui de sa rareté
	carte.bord.Color = if style == "portee" then BLANC else carte.couleur
	-- Paire verrouillée : modèle en silhouette sombre
	carte.vue.ImageColor3 = if verrou then Color3.fromRGB(35, 35, 45) else BLANC
end

local function majCartes()
	for id in cartes do
		majCarte(id)
	end
end

local function nouvelleCarte(rangee: Frame, paire: Config.Paire, numero: number)
	local couleur = Color3.fromHex(Config.COULEURS_RARETE[paire.rarete] or "#9AA4B2")
	local cadre = nouveau("Frame", {
		Name = paire.id,
		LayoutOrder = numero,
		Size = UDim2.fromOffset(138, 166),
		BackgroundColor3 = FOND_SOMBRE,
	}, rangee)
	coins(cadre, 10)
	local bord = contour(cadre, couleur, 2.5)

	local vue = nouveau("ViewportFrame", {
		Name = "Modele",
		Position = UDim2.fromOffset(6, 6),
		Size = UDim2.fromOffset(126, 70),
		BackgroundColor3 = FOND_VUE,
		Ambient = Color3.fromRGB(170, 170, 170),
		LightColor = BLANC,
		LightDirection = Vector3.new(-0.4, -1, -0.6),
	}, cadre)
	coins(vue, 8)
	local source = modeles:FindFirstChild(paire.id)
	local modele = if source and source:IsA("Model") then source:Clone() else nil
	if modele then
		Interface.vue(vue, modele, 0.95)
	end

	texte("Nom", BLANC, 15, {
		Position = UDim2.fromOffset(4, 78),
		Size = UDim2.fromOffset(130, 20),
		TextScaled = true,
		Text = paire.nom,
	}, cadre)
	texte("Rarete", couleur, 13, {
		Position = UDim2.fromOffset(4, 98),
		Size = UDim2.fromOffset(130, 16),
		Text = paire.rarete,
	}, cadre)
	-- Bonus de la paire sur les chances de mutation et de taille (D-41)
	local bonus = Config.bonus(numero)
	local lblBonus = texte("Bonus", GRIS, 12, {
		Position = UDim2.fromOffset(4, 114),
		Size = UDim2.fromOffset(130, 14),
		Text = if bonus <= 1
			then Textes.CHAUSSURES_SANS_BONUS
			else string.format(Textes.CHAUSSURES_BONUS, (string.gsub(string.format("%.2f", bonus), "%.", ","))),
	}, cadre)
	lblBonus.UIStroke.Enabled = false

	local b, degrade, libelle = bouton("Bouton", BOUTONS.acheter, {
		Position = UDim2.fromOffset(8, 130),
		Size = UDim2.fromOffset(122, 30),
	}, 18, cadre)
	b.Activated:Connect(function()
		if etat.porte == paire.id then
			return
		elseif etat.possede[paire.id] then
			Remotes.PorterChaussures:FireServer(paire.id)
		else
			Remotes.AcheterChaussures:FireServer(paire.id)
		end
	end)

	cartes[paire.id] = {
		cadre = cadre,
		vue = vue,
		modele = modele,
		bouton = b,
		degrade = degrade,
		libelle = libelle,
		bord = bord,
		couleur = couleur,
	}
end

-- Groupe de trois paires (une zone) sur un fond de la couleur de la zone
local function nouveauGroupe(liste: ScrollingFrame, g: number): Frame
	local zone = IndexConfig.ZONES[g]
	local fond = nouveau("Frame", {
		Name = "Groupe" .. g,
		LayoutOrder = g,
		Size = UDim2.fromOffset(442, 206),
		BackgroundColor3 = if zone then Color3.fromHex(zone.couleur) else BORD_CLAIR,
	}, liste)
	coins(fond, 12)
	contour(fond, BORD, 2.5)
	texte("Titre", BLANC, 16, {
		Position = UDim2.fromOffset(10, 3),
		Size = UDim2.new(1, -20, 0, 22),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = string.format(Textes.CHAUSSURES_GROUPE, g, if zone then zone.nom else ""),
	}, fond)
	local rangee = nouveau("Frame", {
		Name = "Rangee",
		Position = UDim2.fromOffset(0, 28),
		Size = UDim2.new(1, 0, 0, 166),
		BackgroundTransparency = 1,
	}, fond)
	nouveau("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
	}, rangee)
	return rangee
end

local function construire()
	ecran = nouveau("ScreenGui", {
		Name = "EcranChaussures",
		ResetOnSpawn = false,
		Enabled = false,
		DisplayOrder = 5,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local groupe = nouveau("Frame", {
		Name = "Groupe",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(640, 286),
		BackgroundTransparency = 1,
	}, ecran)
	Interface.suivreEchelle(nouveau("UIScale", { Name = "Echelle" }, groupe))

	local cadre = nouveau("Frame", {
		Name = "Cadre",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = FOND,
		Active = true,
	}, groupe)
	coins(cadre, 16)
	contour(cadre, BORD, 3)

	-- Bandeau bleu : coins arrondis en haut seulement
	local bandeau =
		nouveau("Frame", { Name = "Bandeau", Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = BLEU }, cadre)
	coins(bandeau, 16)
	nouveau("Frame", {
		Name = "Bas",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundColor3 = BLEU,
		BorderSizePixel = 0,
	}, bandeau)
	texte("Titre", BLANC, 26, {
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(0.5, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = Textes.CHAUSSURES_TITRE,
		ZIndex = 2,
	}, bandeau)
	lblPieces = texte("Pieces", VERT, 22, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -50, 0, 0),
		Size = UDim2.new(0.5, -50, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 2,
	}, bandeau)
	local fermer = bouton("Fermer", { "FF6B6B", "C9252B" }, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(32, 32),
		ZIndex = 3,
	}, 20, bandeau)
	fermer.Texte.Text = "X"
	fermer.Texte.ZIndex = 3

	local liste = nouveau("ScrollingFrame", {
		Name = "Liste",
		Position = UDim2.fromOffset(10, 52),
		Size = UDim2.new(1, -20, 1, -58),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = BORD_CLAIR,
		ScrollingDirection = Enum.ScrollingDirection.X,
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		CanvasSize = UDim2.new(),
	}, cadre)
	nouveau("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
	}, liste)
	nouveau("UIPadding", {
		PaddingTop = UDim.new(0, 3),
		PaddingBottom = UDim.new(0, 10),
		PaddingLeft = UDim.new(0, 3),
		PaddingRight = UDim.new(0, 3),
	}, liste)

	local rangee: Frame
	for numero, paire in Config.PAIRES do
		if (numero - 1) % PAR_GROUPE == 0 then
			rangee = nouveauGroupe(liste, (numero - 1) // PAR_GROUPE + 1)
		end
		nouvelleCarte(rangee, paire, numero)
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
