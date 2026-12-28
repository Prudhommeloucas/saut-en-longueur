-- Saut chanceux et chance du serveur (T-702, Config/Produits, Conception/Monétisation.md). Provisoire : construit par
-- le code (ScreenGui SautChanceux), style à reprendre à T-502.
-- Offre « × 10 CHANCE » en haut à droite, pendant la jauge du saut (écran HudSaut) : avec des sauts en réserve
-- (attribut SautsChanceux), elle active ou coupe leur dépense, un par saut (attribut SautChanceuxActif, posé par le
-- serveur). Sans réserve, elle ouvre d'abord le panneau des chances, qui porte le bouton d'achat : un tirage payant
-- montre ses chances avant l'achat (règle de Roblox). Le saut acheté est activé dès qu'il arrive. Le bouton « ? » de
-- l'offre ouvre ou ferme aussi ce panneau. Offre cachée là où les tirages payants sont interdits (attribut
-- TiragesPayantsInterdits).
-- Panneau des chances : chaque mutation et chaque taille, sans et avec le saut chanceux, pour ce joueur (chaussures
-- portées, passe Chance × 2, chance du serveur : Produits.bonus), calculées comme le tirage (Produits.chances).
-- Badge de la chance du serveur en haut au centre tant qu'elle dure : multiplicateur et temps restant.
-- Manette (H-046) : Y fait comme un appui sur l'offre, X ouvre ou ferme les chances, B les ferme ; le bouton d'achat est
-- sélectionné à l'ouverture (A achète au lieu de lancer le saut). Les touches s'affichent sur l'offre.
local GuiService = game:GetService("GuiService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Produits = require(Config:WaitForChild("Produits"))
local Mutations = require(Config:WaitForChild("Mutations"))
local Tailles = require(Config:WaitForChild("Tailles"))
local Textes = require(Config:WaitForChild("Textes"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Sons = require(Config:WaitForChild("Sons"))

local player = Players.LocalPlayer

local POLICE = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Bold)
local VIOLET = Color3.fromHex("944FFF")
local VIOLET_FONCE = Color3.fromHex("4C00D6")
local VERT = Color3.fromHex("2BD94A")
local CONTOUR = Color3.fromHex("1B1B2F")
local FOND = Color3.fromHex("2A2D3A")
local GRIS_CLAIR = Color3.fromHex("B8BCCC")
local JAUNE = Color3.fromHex("FFE14D")

local LARGEUR_COLONNE = 210
local ECART_COLONNES = 16
local HAUTEUR_LIGNE = 18

local SautChanceux = {}

local offre: TextButton
local titre: TextLabel
local sousTitre: TextLabel
local consigne: TextLabel -- ce que fait un appui sur l'offre
local aide: TextButton
local toucheOffre: TextLabel -- « Y », visible à la manette
local panneau: Frame
local acheter: TextButton
local lignes: { { liste: any?, i: number?, valeur: TextLabel } } = {}
local badge: TextLabel
local jauge: ScreenGui?
local hudPrincipal: ScreenGui? -- masqué pendant le saut : le badge se cache avec lui
local panneauOuvert = false
local achatEnCours = false -- achat d'un saut lancé depuis le panneau : l'activer dès qu'il arrive

local function texte(parent: Instance, taille: number): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.FontFace = POLICE
	t.TextSize = taille
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextStrokeTransparency = 0
	t.TextStrokeColor3 = CONTOUR
	t.Parent = parent
	return t
end

local function arrondir(objet: GuiObject, rayon: number)
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0, rayon)
	coin.Parent = objet
	local contour = Instance.new("UIStroke")
	contour.Thickness = 3
	contour.Color = CONTOUR
	contour.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	contour.Parent = objet
end

local function mettreAEchelle(objet: GuiObject)
	local echelle = Instance.new("UIScale")
	echelle.Name = "Echelle"
	echelle.Parent = objet
	Interface.suivreEchelle(echelle)
end

local function reserve(): number
	local n = player:GetAttribute("SautsChanceux")
	return if type(n) == "number" then n else 0
end

local function majChances()
	local sans, avec = Produits.bonus(player, false), Produits.bonus(player, true)
	local cache = {}
	local function calcul(liste: any, bonus: number): ({ number }, number)
		local cle = tostring(liste) .. bonus
		if not cache[cle] then
			local t, rien = Produits.chances(liste, bonus)
			cache[cle] = { t, rien }
		end
		return cache[cle][1], cache[cle][2]
	end
	for _, l in lignes do
		if l.liste then
			local a, rienA = calcul(l.liste, sans)
			local b, rienB = calcul(l.liste, avec)
			local x, y = if l.i then a[l.i] else rienA, if l.i then b[l.i] else rienB
			l.valeur.Text = string.format(Textes.CHANCES_LIGNE, Produits.pourcent(x), Produits.pourcent(y))
		end
	end
	acheter.Visible = reserve() == 0 and Produits.LISTE.SautChanceux.id ~= 0
	acheter.Text = string.format(Textes.SAUT_CHANCEUX_ACHETER, Produits.LISTE.SautChanceux.prix)
end

local function maj()
	local permis = player:GetAttribute("TiragesPayantsInterdits") == false
	offre.Visible = permis and jauge ~= nil and jauge.Enabled
	panneau.Visible = offre.Visible and panneauOuvert
	if panneau.Visible then
		majChances()
	end
	local manette = Interface.manette()
	aide.Text = if manette then Interface.nomTouche(Enum.KeyCode.ButtonX) else "?"
	toucheOffre.Text = Interface.nomTouche(Enum.KeyCode.ButtonY)
	toucheOffre.Visible = manette
	if manette and panneau.Visible and acheter.Visible then
		GuiService.SelectedObject = acheter
	elseif GuiService.SelectedObject == acheter then
		GuiService.SelectedObject = nil
	end
	local actif = player:GetAttribute("SautChanceuxActif") == true
	titre.Text = string.format(Textes.SAUT_CHANCEUX, Produits.SAUT_CHANCEUX)
	if actif then
		sousTitre.Text = Textes.SAUT_CHANCEUX_ACTIF .. " · " .. string.format(Textes.SAUT_CHANCEUX_RESERVE, reserve())
	elseif reserve() > 0 then
		sousTitre.Text = string.format(Textes.SAUT_CHANCEUX_RESERVE, reserve())
	else
		sousTitre.Text = string.format(Textes.BOUTIQUE_PRIX, Produits.LISTE.SautChanceux.prix)
	end
	consigne.Text = if actif
		then Textes.SAUT_CHANCEUX_COUPER
		elseif reserve() > 0 then Textes.SAUT_CHANCEUX_ACTIVER
		else Textes.SAUT_CHANCEUX_VOIR
	offre.BackgroundColor3 = if actif then VERT else VIOLET
end

local function duree(s: number): string
	s = math.max(math.floor(s), 0)
	return string.format("%d:%02d", s // 60, s % 60)
end

-- Carillon de la chance du serveur : quand elle commence ou monte, et plus grave quand elle finit (pas au premier
-- passage : une chance déjà en cours à l'arrivée du joueur ne sonne pas)
local chanceAvant: number? = nil
local function carillon(m: number)
	if chanceAvant and m ~= chanceAvant then
		if m > chanceAvant then
			Audio.jouer("ChanceServeur", Sons.CHANCE_VITESSE_DEBUT)
		elseif m <= 1 then
			Audio.jouer("ChanceServeur", Sons.CHANCE_VITESSE_FIN)
		end
	end
	chanceAvant = m
end

local function majBadge()
	local m = Produits.chanceServeur()
	carillon(m)
	local fin = Workspace:GetAttribute("ChanceServeurFin")
	local enSaut = hudPrincipal ~= nil and not hudPrincipal.Enabled
	badge.Visible = m > 1 and type(fin) == "number" and not enSaut
	if badge.Visible then
		badge.Text = string.format(Textes.CHANCE_SERVEUR, m)
			.. "  "
			.. duree((fin :: number) - Workspace:GetServerTimeNow())
	end
end

-- Une ligne d'une colonne du panneau : nom à gauche, « sans → avec » à droite (liste nil : titre de la colonne)
local function ligne(colonne: Frame, nom: string, liste: any?, i: number?, ordre: number)
	local cadre = Instance.new("Frame")
	cadre.BackgroundTransparency = 1
	cadre.Size = UDim2.new(1, 0, 0, HAUTEUR_LIGNE)
	cadre.LayoutOrder = ordre
	cadre.Parent = colonne
	local gauche = texte(cadre, if liste then 15 else 16)
	gauche.Name = "Nom"
	gauche.Size = UDim2.fromScale(0.5, 1)
	gauche.TextXAlignment = Enum.TextXAlignment.Left
	gauche.Text = nom
	gauche.TextColor3 = if liste then Color3.new(1, 1, 1) else GRIS_CLAIR
	local droite = texte(cadre, 15)
	droite.Name = "Valeur"
	droite.Position = UDim2.fromScale(0.4, 0)
	droite.Size = UDim2.fromScale(0.6, 1)
	droite.TextXAlignment = Enum.TextXAlignment.Right
	droite.TextColor3 = if liste then Color3.fromHex("FFE14D") else GRIS_CLAIR
	if not liste then
		droite.Text = string.format(Textes.CHANCES_ENTETE, Produits.SAUT_CHANCEUX)
	end
	table.insert(lignes, { liste = liste, i = i, valeur = droite })
end

local function liste(parent: Instance, ecart: number, sens: Enum.FillDirection)
	local l = Instance.new("UIListLayout")
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.FillDirection = sens
	l.Padding = UDim.new(0, ecart)
	l.HorizontalAlignment = Enum.HorizontalAlignment.Center
	l.Parent = parent
end

-- Une colonne : titre, une ligne par entrée de `entrees`, puis la ligne « rien » (`nomRien`)
local function colonne(parent: Instance, ordre: number, titreColonne: string, entrees: any, nomRien: string)
	local c = Instance.new("Frame")
	c.BackgroundTransparency = 1
	c.Size = UDim2.fromOffset(LARGEUR_COLONNE, 0)
	c.AutomaticSize = Enum.AutomaticSize.Y
	c.LayoutOrder = ordre
	c.Parent = parent
	liste(c, 1, Enum.FillDirection.Vertical)
	ligne(c, titreColonne, nil, nil, 0)
	for i, e in entrees do
		ligne(c, e.nom, entrees, i, i)
	end
	ligne(c, nomRien, entrees, nil, #entrees + 1)
end

-- Panneau des chances, sous l'offre : mutations et tailles côte à côte, puis le bouton d'achat
local function construirePanneau(ecran: ScreenGui)
	panneau = Instance.new("Frame")
	panneau.Name = "Chances"
	panneau.AnchorPoint = Vector2.new(1, 0)
	panneau.Position = UDim2.new(1, -12, 0, 102)
	panneau.Size = UDim2.fromOffset(0, 0)
	panneau.AutomaticSize = Enum.AutomaticSize.XY
	panneau.BackgroundColor3 = FOND
	panneau.Visible = false
	panneau.Parent = ecran
	mettreAEchelle(panneau)
	arrondir(panneau, 12)
	local marge = Instance.new("UIPadding")
	marge.PaddingTop = UDim.new(0, 6)
	marge.PaddingBottom = UDim.new(0, 10)
	marge.PaddingLeft = UDim.new(0, 12)
	marge.PaddingRight = UDim.new(0, 12)
	marge.Parent = panneau
	liste(panneau, 4, Enum.FillDirection.Vertical)

	local entete = texte(panneau, 20)
	entete.Size = UDim2.fromOffset(2 * LARGEUR_COLONNE + ECART_COLONNES, 24)
	entete.Text = Textes.CHANCES_TITRE
	entete.LayoutOrder = 0
	local colonnes = Instance.new("Frame")
	colonnes.BackgroundTransparency = 1
	colonnes.AutomaticSize = Enum.AutomaticSize.XY
	colonnes.LayoutOrder = 1
	colonnes.Parent = panneau
	liste(colonnes, ECART_COLONNES, Enum.FillDirection.Horizontal)
	colonne(colonnes, 1, Textes.CHANCES_MUTATION, Mutations.LISTE, Textes.CHANCES_AUCUNE)
	colonne(colonnes, 2, Textes.CHANCES_TAILLE, Tailles.LISTE, Tailles.NORMALE.nom)

	acheter = Instance.new("TextButton")
	acheter.Name = "Acheter"
	acheter.Size = UDim2.fromOffset(220, 36)
	acheter.LayoutOrder = 2
	acheter.AutoButtonColor = false
	acheter.BackgroundColor3 = VERT
	acheter.FontFace = POLICE
	acheter.TextSize = 20
	acheter.TextColor3 = Color3.new(1, 1, 1)
	acheter.TextStrokeTransparency = 0
	acheter.TextStrokeColor3 = CONTOUR
	acheter.Parent = panneau
	arrondir(acheter, 10)
end

local function construire()
	local ecran = Instance.new("ScreenGui")
	ecran.Name = "SautChanceux"
	ecran.ResetOnSpawn = false
	ecran.DisplayOrder = 6
	ecran.Parent = player:WaitForChild("PlayerGui")

	offre = Instance.new("TextButton")
	offre.Name = "Offre"
	offre.AnchorPoint = Vector2.new(1, 0)
	offre.Position = UDim2.new(1, -12, 0, 12)
	offre.Size = UDim2.fromOffset(190, 76)
	offre.AutoButtonColor = false
	offre.Text = ""
	offre.Visible = false
	offre.Parent = ecran
	mettreAEchelle(offre)
	arrondir(offre, 14)
	local degrade = Instance.new("UIGradient")
	degrade.Color = ColorSequence.new(Color3.new(1, 1, 1), VIOLET_FONCE:Lerp(Color3.new(1, 1, 1), 0.3))
	degrade.Rotation = 90
	degrade.Parent = offre
	titre = texte(offre, 28)
	titre.Size = UDim2.fromScale(1, 0.45)
	sousTitre = texte(offre, 18)
	sousTitre.Position = UDim2.fromScale(0, 0.42)
	sousTitre.Size = UDim2.fromScale(1, 0.26)
	consigne = texte(offre, 16)
	consigne.Name = "Consigne"
	consigne.Position = UDim2.fromScale(0, 0.68)
	consigne.Size = UDim2.fromScale(1, 0.26)
	consigne.TextColor3 = JAUNE

	-- « ? » : chances, au coin gauche de l'offre
	aide = Instance.new("TextButton")
	aide.Name = "Aide"
	aide.AnchorPoint = Vector2.new(0.5, 0.5)
	aide.Position = UDim2.fromOffset(0, 0)
	aide.Size = UDim2.fromOffset(28, 28)
	aide.BackgroundColor3 = FOND
	aide.FontFace = POLICE
	aide.TextSize = 18
	aide.TextColor3 = Color3.new(1, 1, 1)
	aide.Text = "?"
	aide.ZIndex = 2
	aide.Parent = offre
	local rond = Instance.new("UICorner")
	rond.CornerRadius = UDim.new(1, 0)
	rond.Parent = aide
	local bord = Instance.new("UIStroke")
	bord.Thickness = 2
	bord.Color = CONTOUR
	bord.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	bord.Parent = aide

	toucheOffre = texte(offre, 18)
	toucheOffre.Name = "Touche"
	toucheOffre.AutoLocalize = false
	toucheOffre.AnchorPoint = Vector2.new(0.5, 0.5)
	toucheOffre.Position = UDim2.fromScale(0, 1)
	toucheOffre.Size = UDim2.fromOffset(28, 28)
	toucheOffre.BackgroundTransparency = 0
	toucheOffre.BackgroundColor3 = FOND
	toucheOffre.Text = "Y"
	toucheOffre.ZIndex = 2
	toucheOffre.Visible = false
	arrondir(toucheOffre, 14)

	construirePanneau(ecran)

	badge = texte(ecran, 22)
	badge.Name = "ChanceServeur"
	badge.AnchorPoint = Vector2.new(0.5, 0)
	badge.Position = UDim2.new(0.5, 0, 0, 8)
	badge.Size = UDim2.fromOffset(320, 30)
	badge.TextColor3 = JAUNE
	badge.Visible = false
	Interface.auBord(badge) -- sort de l'écran quand une fenêtre est ouverte (il couvrait le bandeau de la Boutique)
end

function SautChanceux.demarrer()
	construire()
	task.spawn(function()
		local hud = player:WaitForChild("PlayerGui"):WaitForChild("HudSaut") :: ScreenGui
		jauge = hud
		hud:GetPropertyChangedSignal("Enabled"):Connect(function()
			if not hud.Enabled then
				panneauOuvert = false
			end
			maj()
		end)
		maj()
	end)

	task.spawn(function()
		local hud = Interface.ecran("HudPrincipal")
		hudPrincipal = hud
		hud:GetPropertyChangedSignal("Enabled"):Connect(majBadge)
		majBadge()
	end)

	local function choisirOffre()
		Interface.rebond(offre, 1.08)
		if reserve() > 0 then
			Remotes.ActiverSautChanceux:FireServer(player:GetAttribute("SautChanceuxActif") ~= true)
		else
			-- pas de réserve : les chances d'abord, l'achat se fait depuis le panneau
			panneauOuvert = true
			maj()
		end
	end
	local function voirChances()
		panneauOuvert = not panneauOuvert
		maj()
	end
	offre.Activated:Connect(choisirOffre)
	aide.Activated:Connect(voirChances)
	-- manette : le jeu ne donne aucune sélection pendant la jauge (A lance le saut), chaque action a sa touche
	UserInputService.InputBegan:Connect(function(input, traite)
		if not offre.Visible or traite then
			return
		end
		if input.KeyCode == Enum.KeyCode.ButtonY then
			choisirOffre()
		elseif input.KeyCode == Enum.KeyCode.ButtonX or (input.KeyCode == Enum.KeyCode.ButtonB and panneauOuvert) then
			voirChances()
		end
	end)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(maj)
	acheter.Activated:Connect(function()
		if Produits.LISTE.SautChanceux.id ~= 0 then
			Interface.rebond(acheter, 1.06)
			achatEnCours = true
			MarketplaceService:PromptProductPurchase(player, Produits.LISTE.SautChanceux.id)
		end
	end)
	MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId: number, _id: number, achete: boolean)
		if userId == player.UserId and not achete then
			achatEnCours = false
		end
	end)
	player:GetAttributeChangedSignal("SautsChanceux"):Connect(function()
		if achatEnCours and reserve() > 0 then
			achatEnCours = false
			Remotes.ActiverSautChanceux:FireServer(true)
		end
		maj()
	end)
	for _, attribut in { "SautChanceuxActif", "TiragesPayantsInterdits", "Chaussures", "PasseChance" } do
		player:GetAttributeChangedSignal(attribut):Connect(maj)
	end

	task.spawn(function()
		while true do
			majBadge()
			if panneau.Visible then
				majChances() -- la chance du serveur peut finir pendant que le panneau est ouvert
			end
			task.wait(1)
		end
	end)
end

return SautChanceux
