-- PanneauAchat : petits panneaux posés par-dessus la Boutique (H-003), construits par le code.
--   chances  : chances de chaque mutation et de chaque taille, sans et avec l'achat, puis le bouton d'achat (règle des
--              tirages payants de Roblox : les chances se voient avant de payer)
--   joueurs  : choix du joueur du serveur à qui offrir un cadeau
--   message  : une phrase (cadeau refusé…)
-- Un seul panneau à la fois ; le voile derrière bloque les cartes de la Boutique.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local Mutations = require(Config:WaitForChild("Mutations"))
local Produits = require(Config:WaitForChild("Produits"))
local Tailles = require(Config:WaitForChild("Tailles"))
local Textes = require(Config:WaitForChild("Textes"))
local Style = require(script.Parent:WaitForChild("Style"))

local PanneauAchat = {}

local LARGEUR_COLONNE = 210
local HAUTEUR_LIGNE = 18
local DORE = Color3.fromHex("FFE14D")

local parent: GuiObject
local voile: Frame? = nil
local selection: GuiObject? = nil -- manette : bouton sélectionné avant l'ouverture du panneau

function PanneauAchat.demarrer(groupe: GuiObject)
	parent = groupe
end

function PanneauAchat.ouvert(): boolean
	return voile ~= nil
end

function PanneauAchat.fermer()
	if voile then
		if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(voile) then
			GuiService.SelectedObject = if selection and selection:IsDescendantOf(game) then selection else nil
		end
		voile:Destroy()
		voile = nil
	end
end

local function choisirManette(bouton: GuiObject)
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = bouton
	end
end

-- Voile et fenêtre vide avec son titre et sa croix
local function ouvrir(taille: Vector2, titre: string): Frame
	PanneauAchat.fermer()
	selection = GuiService.SelectedObject
	local v = Style.nouveau("Frame", {
		Name = "Voile",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.45,
		Active = true, -- les clics ne passent pas aux cartes derrière
		ZIndex = 20,
	}, parent)
	Style.coins(v, 16)
	voile = v
	local f = Style.nouveau("Frame", {
		Name = "Panneau",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(taille.X, taille.Y),
		Active = true,
		SelectionGroup = true, -- manette : la sélection reste dans le panneau
		SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
		SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
		SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
		SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
	}, v)
	Style.coins(f, 14)
	Style.contour(f, Style.OR, 2.5)
	Style.degrade(f, { Style.NUIT_HAUT, Style.NUIT_BAS })
	Style.texte("Titre", Style.BLANC, 20, {
		Position = UDim2.fromOffset(14, 6),
		Size = UDim2.new(1, -66, 0, 32),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = titre,
	}, f)
	local croix = Style.fermer(f)
	croix.Position = UDim2.new(1, -8, 0, 23)
	croix.Activated:Connect(PanneauAchat.fermer)
	return f
end

-- Une colonne du panneau des chances : en-tête, une ligne par entrée, puis la ligne « rien »
local function colonne(
	f: Frame,
	x: number,
	titre: string,
	entete: string,
	liste: any,
	rien: string,
	avant: number,
	apres: number
)
	local a, rienA = Produits.chances(liste, avant)
	local b, rienB = Produits.chances(liste, apres)
	local c = Style.nouveau("Frame", {
		Name = titre,
		Position = UDim2.fromOffset(x, 62),
		Size = UDim2.fromOffset(LARGEUR_COLONNE, (#liste + 2) * HAUTEUR_LIGNE),
		BackgroundTransparency = 1,
	}, f)
	local function ligne(i: number, nom: string, valeur: string, couleurNom: Color3, couleurValeur: Color3)
		local y = UDim2.fromOffset(0, i * HAUTEUR_LIGNE)
		Style.texte("Nom", couleurNom, 13, {
			Position = y,
			Size = UDim2.new(0.42, 0, 0, HAUTEUR_LIGNE),
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = nom,
		}, c)
		Style.texte("Valeur", couleurValeur, 13, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, i * HAUTEUR_LIGNE),
			Size = UDim2.new(0.58, 0, 0, HAUTEUR_LIGNE),
			TextXAlignment = Enum.TextXAlignment.Right,
			Text = valeur,
		}, c)
	end
	ligne(0, titre, entete, Style.GRIS_TEXTE, Style.GRIS_TEXTE)
	local function valeur(x1: number, x2: number): string
		return string.format(Textes.CHANCES_LIGNE, Produits.pourcent(x1), Produits.pourcent(x2))
	end
	for i, e in liste do
		ligne(i, e.nom, valeur(a[i], b[i]), Style.BLANC, DORE)
	end
	ligne(#liste + 1, rien, valeur(rienA, rienB), Style.BLANC, DORE)
end

-- Chances avec les bonus `avant` et `apres` (Produits.bonus), puis bouton d'achat « prix » qui appelle `acheter`
function PanneauAchat.chances(
	titre: string,
	info: string,
	multiplicateur: number,
	avant: number,
	apres: number,
	prix: string,
	acheter: () -> ()
)
	local lignes = math.max(#Mutations.LISTE, #Tailles.LISTE) + 2
	local bas = 62 + lignes * HAUTEUR_LIGNE
	local f = ouvrir(Vector2.new(2 * LARGEUR_COLONNE + 56, bas + 52), titre)
	Style.texte("Info", Style.GRIS_TEXTE, 13, {
		Position = UDim2.fromOffset(14, 38),
		Size = UDim2.new(1, -28, 0, 20),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = info,
	}, f)
	local entete = string.format(Textes.CHANCES_ENTETE, multiplicateur)
	colonne(f, 16, Textes.CHANCES_MUTATION, entete, Mutations.LISTE, Textes.CHANCES_AUCUNE, avant, apres)
	colonne(f, LARGEUR_COLONNE + 40, Textes.CHANCES_TAILLE, entete, Tailles.LISTE, Tailles.NORMALE.nom, avant, apres)
	local bouton, _, libelle = Style.bouton("Acheter", "vert", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -8),
		Size = UDim2.fromOffset(200, 36),
	}, 20, f)
	libelle.Text = prix
	bouton.Activated:Connect(function()
		PanneauAchat.fermer()
		acheter()
	end)
	choisirManette(bouton)
end

-- Une phrase, fermée par la croix
function PanneauAchat.message(titre: string, phrase: string)
	local f = ouvrir(Vector2.new(360, 130), titre)
	Style.texte("Phrase", Style.BLANC, 16, {
		Position = UDim2.fromOffset(16, 44),
		Size = UDim2.new(1, -32, 1, -56),
		TextWrapped = true,
		Text = phrase,
	}, f)
	choisirManette(f:FindFirstChild("Fermer") :: GuiObject)
end

-- Choix d'un autre joueur du serveur ; la liste suit les arrivées et les départs
function PanneauAchat.joueurs(choisir: (Player) -> ())
	local moi = Players.LocalPlayer
	local f = ouvrir(Vector2.new(360, 270), Textes.CADEAU_CHOISIR)
	local liste = Style.nouveau("ScrollingFrame", {
		Name = "Liste",
		Position = UDim2.fromOffset(12, 46),
		Size = UDim2.new(1, -24, 1, -56),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 5,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
	}, f)
	Style.nouveau("UIListLayout", {
		Padding = UDim.new(0, 8),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
	}, liste)
	Style.nouveau("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }, liste)
	local vide = Style.texte("Vide", Style.GRIS_TEXTE, 15, {
		Position = UDim2.fromOffset(20, 60),
		Size = UDim2.new(1, -40, 0, 80),
		TextWrapped = true,
		Text = Textes.CADEAU_PERSONNE,
	}, f)

	local function remplir()
		for _, o in liste:GetChildren() do
			if o:IsA("GuiButton") then
				o:Destroy()
			end
		end
		local premier: GuiObject? = nil
		for _, p in Players:GetPlayers() do
			if p ~= moi then
				local b, _, libelle = Style.bouton("Joueur", "bleu", { Size = UDim2.new(1, -24, 0, 44) }, 18, liste)
				libelle.AutoLocalize = false -- un pseudo ne se traduit pas
				libelle.Text = p.DisplayName
				libelle.Position = UDim2.fromOffset(44, 0)
				libelle.Size = UDim2.new(1, -48, 1, 0)
				local photo = Style.nouveau("ImageLabel", {
					Name = "Photo",
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 6, 0.5, 0),
					Size = UDim2.fromOffset(34, 34),
					BackgroundColor3 = Style.NUIT_CLAIR,
					Image = `rbxthumb://type=AvatarHeadShot&id={p.UserId}&w=48&h=48`,
					ZIndex = 4,
				}, b)
				Style.coins(photo, 17)
				b.Activated:Connect(function()
					PanneauAchat.fermer()
					choisir(p)
				end)
				premier = premier or b
			end
		end
		vide.Visible = premier == nil
		choisirManette(premier or f:FindFirstChild("Fermer") :: GuiObject)
	end
	remplir()
	local arrivee = Players.PlayerAdded:Connect(remplir)
	local depart = Players.PlayerRemoving:Connect(function()
		task.defer(function()
			if f.Parent then
				remplir()
			end
		end)
	end)
	f.Destroying:Connect(function()
		arrivee:Disconnect()
		depart:Disconnect()
	end)
end

return PanneauAchat
