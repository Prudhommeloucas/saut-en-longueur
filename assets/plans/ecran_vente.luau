-- Écran de vente, style de la maquette « 7 · Vente » de la planche Jackpot (T-502, 2026-12-16, P3 ; d'abord P1,
-- 2026-12-03). Construit le ScreenGui EcranVente dans StarterGui ; remplace l'écran s'il existe.
-- À lancer dans Studio par le MCP (execute_luau, mode Edit) : se sert du module Style du client.
-- Fenêtre bleu nuit de 500 × 356 au centre, bandeau rose « VENDRE DES ANIMAUX » et croix ; encadré sombre avec la
-- valeur de ce que « Vendre tout » vendrait et le gros bouton vert « VENDRE TOUT (n) » qui luit ; liste à défiler des
-- animaux : ceux de l'enclos (TitreEnclos) puis ceux du sac (TitreSac). Cartes clonées par le contrôleur EcranVente
-- depuis ModeleCarte : teinte de la rareté, vignette en dégradé avec halo et cadenas rond, mutation, nom, revenu ;
-- prix vert et bouton rose « VENDRE » à droite. Le cadenas est construit ici (ne plus lancer cadenas_cartes.luau).
-- La fenêtre garde le nom FenetreJackpot : Lumiere n'y ajoute pas son voile.
local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")

local Style = require(StarterPlayer.StarterPlayerScripts.Client.Style)
local nouveau, coins, contour, texte = Style.nouveau, Style.coins, Style.contour, Style.texte
local BLANC, ENCRE = Style.BLANC, Style.ENCRE

local ICONE_ARGENT = "rbxassetid://136840655316678"
local TAILLE = Vector2.new(500, 356)
local HAUT = 53 + 12 -- haut du corps de la fenêtre
local GRIS_RARETE = Color3.fromHex("9AA4B2")

-- Marque un objet pour que Lumiere ne lui ajoute ni reflet ni voile
local function habille(o: Instance)
	nouveau("Folder", { Name = "Reflet" }, o)
	nouveau("Folder", { Name = "Teinte" }, o)
end

local ancien = StarterGui:FindFirstChild("EcranVente")
if ancien then
	ancien:Destroy()
end
local gui = nouveau("ScreenGui", {
	Name = "EcranVente",
	Enabled = false,
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 2,
}, StarterGui)

-- Voile sombre plus fort sur les bords
local voile = nouveau("Frame", {
	Name = "Voile",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = ENCRE,
	BackgroundTransparency = 0.45,
	BorderSizePixel = 0,
	ZIndex = 0,
}, gui)
voile.Active = false

local f = Style.fenetre(gui, TAILLE, "rose", "Vendre des animaux")
local cadre = f.fenetre
nouveau("Folder", { Name = "Teinte" }, cadre)
nouveau("Folder", { Name = "Bord" }, cadre)
f.titre.Size = UDim2.new(1, -80, 1, -10)

-- Encadré : icône, « Valeur de tes animaux », montant vert ; « VENDRE TOUT (n) » à droite
local valeur = nouveau("Frame", {
	Name = "Valeur",
	Position = UDim2.fromOffset(14, HAUT),
	Size = UDim2.new(1, -28, 0, 60),
	BackgroundColor3 = ENCRE,
	BackgroundTransparency = 0.45,
	ZIndex = 2,
}, cadre)
coins(valeur, 12)
habille(valeur)
nouveau("ImageLabel", {
	Name = "Icone",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 12, 0.5, 0),
	Size = UDim2.fromOffset(44, 44),
	BackgroundTransparency = 1,
	Image = ICONE_ARGENT,
	ZIndex = 3,
}, valeur)
texte("Titre", Style.GRIS_TEXTE, 10, {
	Position = UDim2.fromOffset(66, 11),
	Size = UDim2.fromOffset(170, 13),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Valeur de tes animaux",
	ZIndex = 3,
}, valeur).UIStroke.Enabled =
	false
texte("Montant", Style.ARGENT, 26, {
	Position = UDim2.fromOffset(66, 25),
	Size = UDim2.fromOffset(170, 26),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "$0",
	ZIndex = 3,
}, valeur)
local tout, _, libelleTout = Style.bouton("VendreTout", "vert", {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -12, 0.5, 0),
	Size = UDim2.fromOffset(196, 40),
	ZIndex = 3,
}, 17, valeur)
libelleTout.Text = "VENDRE TOUT (0)"
libelleTout.ZIndex = 5
tout:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 12)
tout:FindFirstChildOfClass("UIStroke").Thickness = 3

-- Liste à défiler : titres, cartes clonées, message quand il n'y a aucun animal
local yListe = HAUT + 60 + 7
local liste = nouveau("ScrollingFrame", {
	Name = "Liste",
	Position = UDim2.fromOffset(14, yListe),
	Size = UDim2.new(1, -20, 1, -(yListe + 10)),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromHex("3A4F86"),
	ScrollingDirection = Enum.ScrollingDirection.Y,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
	ZIndex = 2,
}, cadre)
nouveau("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 7) }, liste)
nouveau("UIPadding", {
	PaddingTop = UDim.new(0, 2),
	PaddingBottom = UDim.new(0, 6),
	PaddingLeft = UDim.new(0, 2),
	PaddingRight = UDim.new(0, 8),
}, liste)
local function titreSection(nom: string, ordre: number, libelle: string)
	texte(nom, Style.GRIS_TEXTE, 12, {
		LayoutOrder = ordre,
		Size = UDim2.new(1, 0, 0, 14),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = libelle,
	}, liste).UIStroke.Enabled =
		false
end
titreSection("TitreEnclos", 0, "Dans ton enclos 0/3")
titreSection("TitreSac", 1000, "Sac à dos 0")
texte("Vide", Style.GRIS_TEXTE, 13, {
	LayoutOrder = 5000,
	Size = UDim2.new(1, 0, 0, 40),
	TextWrapped = true,
	FontFace = Style.POLICE_TEXTE,
	Text = "Tu n'as aucun animal. Saute et attrapes-en !",
}, liste).UIStroke.Enabled =
	false

-- Modèle de carte (caché)
local carte = nouveau("Frame", {
	Name = "ModeleCarte",
	Visible = false,
	Size = UDim2.new(1, 0, 0, 66),
	BackgroundColor3 = BLANC,
	ZIndex = 3,
}, cadre)
coins(carte, 12)
contour(carte, ENCRE, 2)
habille(carte)
nouveau("UIGradient", {
	Name = "Teinte",
	Color = ColorSequence.new(GRIS_RARETE, BLANC),
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.74),
		NumberSequenceKeypoint.new(0.45, 0.94),
		NumberSequenceKeypoint.new(1, 0.94),
	}),
}, carte)
local halo = nouveau("Frame", {
	Name = "Halo",
	Position = UDim2.fromOffset(8, 8),
	Size = UDim2.fromOffset(50, 50),
	BackgroundTransparency = 1,
	ZIndex = 3,
}, carte)
coins(halo, 12)
nouveau("UIStroke", { Color = GRIS_RARETE, Thickness = 6, Transparency = 0.6 }, halo)
local vignette = nouveau("Frame", {
	Name = "Vignette",
	Position = UDim2.fromOffset(8, 8),
	Size = UDim2.fromOffset(50, 50),
	BackgroundColor3 = BLANC,
	ZIndex = 4,
}, carte)
coins(vignette, 10)
contour(vignette, ENCRE, 2)
habille(vignette)
nouveau("UIGradient", { Name = "Degrade", Rotation = 90, Color = ColorSequence.new(BLANC, GRIS_RARETE) }, vignette)
nouveau("ViewportFrame", {
	Name = "Vue",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Ambient = Color3.fromRGB(200, 200, 200),
	LightDirection = Vector3.new(-1, -1, -1),
	ZIndex = 5,
}, vignette)
-- Cadenas rond en haut à gauche de la vignette (le contrôleur EcranAnimaux le colore)
local cadenas = nouveau("ImageButton", {
	Name = "Cadenas",
	Position = UDim2.fromOffset(-6, -6),
	Size = UDim2.fromOffset(20, 20),
	BackgroundColor3 = Color3.fromHex("8590A6"),
	AutoButtonColor = false,
	ZIndex = 7,
}, vignette)
coins(cadenas, 10)
contour(cadenas, ENCRE, 2)
habille(cadenas)
local anse = nouveau("Frame", {
	Name = "Anse",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, 0.56),
	Size = UDim2.fromOffset(7, 7),
	BackgroundTransparency = 1,
	ZIndex = 7,
}, cadenas)
coins(anse, 4)
nouveau("UIStroke", { Color = ENCRE, Thickness = 1.8 }, anse)
local corps = nouveau("Frame", {
	Name = "Corps",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.44),
	Size = UDim2.fromOffset(10, 7),
	BackgroundColor3 = ENCRE,
	ZIndex = 8,
}, cadenas)
coins(corps, 2)
habille(corps)

local function ligne(nom: string, couleur: Color3, taille: number, y: number, police: Font)
	local t = texte(nom, couleur, taille, {
		Position = UDim2.fromOffset(68, y),
		Size = UDim2.new(1, -68 - 100, 0, taille + 3),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = police,
		ZIndex = 4,
	}, carte)
	t.UIStroke.Enabled = false
	return t
end
ligne("Mutation", Style.GRIS_TEXTE, 10, 8, Style.POLICE).Text = "DORÉ"
ligne("Nom", BLANC, 16, 21, Style.POLICE).Text = "Animal"
ligne("Revenu", Style.ARGENT, 11, 42, Style.POLICE_TEXTE).Text = "$1/s"
ligne("Taille", BLANC, 10, 0, Style.POLICE).Visible = false -- gardée pour le contrôleur, absente de la maquette

-- À droite : prix vert, bouton « VENDRE »
texte("Prix", Style.ARGENT, 16, {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -10, 0, 6),
	Size = UDim2.fromOffset(90, 20),
	TextXAlignment = Enum.TextXAlignment.Right,
	Text = "$20",
	ZIndex = 4,
}, carte)
local vendre, _, libelleVendre = Style.bouton("Vendre", "rose", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -10, 0, 30),
	Size = UDim2.fromOffset(86, 28),
	ZIndex = 4,
}, 14, carte)
libelleVendre.Text = "VENDRE"
libelleVendre.ZIndex = 6
vendre:FindFirstChildOfClass("UIStroke").Thickness = 2

return "EcranVente construit (maquette 7 de la planche Jackpot)"
