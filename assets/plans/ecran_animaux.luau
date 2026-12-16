-- Écran des animaux (2026-12-03, P1 ; refait à T-502 le 2026-12-16, P3) : construit le ScreenGui EcranAnimaux dans
-- StarterGui, à l'identique de la maquette « 6 · Animaux » de la planche Jackpot (D-57, HUD.md ; mesures en points
-- d'un téléphone en paysage, 844 × 390) : fenêtre de 400 de large ancrée à droite (12 du bord, 10 en haut et en bas),
-- voile sombre côté droit, bandeau vert avec le compteur blanc et la croix, liste à défiler (enclos puis sac à dos),
-- gros bouton orange en bas.
-- À lancer dans Studio par le MCP (execute_luau, mode Edit) ; remplace l'écran s'il existe. Se sert du module Style
-- du client (StarterPlayerScripts.Client.Style). Le cadenas des cartes est construit ici : ne plus lancer
-- cadenas_cartes.luau sur cet écran.
-- Noms lus par le contrôleur EcranAnimaux : Groupe.Echelle, Groupe.FenetreJackpot (Bandeau.Compteur.Valeur,
-- Bandeau.Fermer, Liste avec TitreEnclos, TitreSac et Vide, ModeleCarte, PoserMeilleurs). Carte : Teinte (dégradé
-- de la rareté), Halo, Vignette (Degrade, Vue, Cadenas avec Anse et Corps), Mutation, Nom, Revenu, Ranger, Vendre.
local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")
local Style = require(StarterPlayer.StarterPlayerScripts.Client.Style)

local nouveau, coins, contour, texte = Style.nouveau, Style.coins, Style.contour, Style.texte
local BLANC, ENCRE = Style.BLANC, Style.ENCRE
local ICONE_ANIMAUX = "rbxassetid://74024445208670"
local TAILLE = Vector2.new(400, 370)

-- Lumiere n'ajoute ni reflet ni voile à un objet qui a déjà ces enfants
local function habille(o: Instance)
	nouveau("Folder", { Name = "Reflet" }, o)
	nouveau("Folder", { Name = "Teinte" }, o)
end

local ancien = StarterGui:FindFirstChild("EcranAnimaux")
if ancien then
	ancien:Destroy()
end
local gui = nouveau("ScreenGui", {
	Name = "EcranAnimaux",
	Enabled = false,
	ResetOnSpawn = false,
	IgnoreGuiInset = true, -- la fenêtre tient sur toute la hauteur, comme sur la planche
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 2,
}, StarterGui)

-- Voile : le côté droit de l'écran s'assombrit derrière la fenêtre
local voile = nouveau("Frame", {
	Name = "Voile",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = ENCRE,
	BorderSizePixel = 0,
	ZIndex = 0,
}, gui)
nouveau("UIGradient", {
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 1),
		NumberSequenceKeypoint.new(1, 0.45),
	}),
}, voile)

local f = Style.fenetre(gui, TAILLE, "vert", "Animaux")
f.groupe.AnchorPoint = Vector2.new(1, 0.5)
f.groupe.Position = UDim2.new(1, -12, 0.5, 0)
local cadre = f.fenetre
nouveau("Folder", { Name = "Teinte" }, cadre)
nouveau("Folder", { Name = "Bord" }, cadre)
f.titre.Size = UDim2.new(0, 150, 1, -10)

-- Compteur de l'enclos : pastille blanche, icône Animaux, chiffres sombres
local compteur = nouveau("Frame", {
	Name = "Compteur",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -54, 0.5, 4),
	Size = UDim2.fromOffset(0, 24),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = BLANC,
	ZIndex = 4,
}, f.bandeau)
coins(compteur, 9)
contour(compteur, ENCRE, 2)
habille(compteur)
nouveau("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 8) }, compteur)
nouveau("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 4),
}, compteur)
nouveau("ImageLabel", {
	Name = "Icone",
	LayoutOrder = 1,
	Size = UDim2.fromOffset(20, 20),
	BackgroundTransparency = 1,
	Image = ICONE_ANIMAUX,
	ZIndex = 5,
}, compteur)
nouveau("TextLabel", {
	Name = "Valeur",
	LayoutOrder = 2,
	Size = UDim2.fromOffset(0, 20),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundTransparency = 1,
	FontFace = Style.POLICE,
	TextColor3 = ENCRE,
	TextSize = 14,
	Text = "0/3",
	ZIndex = 5,
}, compteur)

-- Liste à défiler : titres de section et cartes, rangés par LayoutOrder (le contrôleur les numérote)
local liste = nouveau("ScrollingFrame", {
	Name = "Liste",
	Position = UDim2.fromOffset(14, 53 + 10),
	Size = UDim2.new(1, -24, 1, -(53 + 10 + 64)),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromHex("3A4F86"),
	ScrollingDirection = Enum.ScrollingDirection.Y,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
	ZIndex = 2,
}, cadre)
nouveau("UIListLayout", {
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 7),
	HorizontalAlignment = Enum.HorizontalAlignment.Left,
}, liste)
nouveau("UIPadding", {
	PaddingTop = UDim.new(0, 7),
	PaddingBottom = UDim.new(0, 8),
	PaddingLeft = UDim.new(0, 7),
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
titreSection("TitreEnclos", 1, "Dans ton enclos 0/3")
titreSection("TitreSac", 1000, "Sac à dos 0")
local vide = texte("Vide", Style.GRIS_TEXTE, 13, {
	LayoutOrder = 5000,
	Size = UDim2.new(1, 0, 0, 40),
	TextWrapped = true,
	FontFace = Style.POLICE_TEXTE,
	Text = "Saute et attrape des animaux !",
}, liste)
vide.UIStroke.Enabled = false

-- Modèle de carte (caché) : fond teinté de la rareté à gauche, vignette de 50 avec cadenas, mutation, nom, revenu,
-- deux boutons à droite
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
	Name = "Teinte", -- couleur de la rareté posée par le contrôleur
	Color = ColorSequence.new(Color3.fromHex("9AA4B2"), BLANC),
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.74),
		NumberSequenceKeypoint.new(0.45, 0.94),
		NumberSequenceKeypoint.new(1, 0.94),
	}),
}, carte)
-- Halo de la rareté autour de la vignette
local halo = nouveau("Frame", {
	Name = "Halo",
	Position = UDim2.fromOffset(8, 8),
	Size = UDim2.fromOffset(50, 50),
	BackgroundTransparency = 1,
	ZIndex = 3,
}, carte)
coins(halo, 12)
nouveau("UIStroke", { Color = Color3.fromHex("9AA4B2"), Thickness = 6, Transparency = 0.6 }, halo)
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
nouveau("UIGradient", {
	Name = "Degrade",
	Rotation = 90,
	Color = ColorSequence.new(BLANC, Color3.fromHex("9AA4B2")),
}, vignette)
nouveau("ViewportFrame", {
	Name = "Vue",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Ambient = Color3.fromRGB(200, 200, 200),
	LightDirection = Vector3.new(-1, -1, -1),
	ZIndex = 5,
}, vignette)
-- Cadenas rond (20) en haut à gauche de la vignette : or fermé si l'animal est gardé, gris ouvert sinon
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
		Size = UDim2.new(1, -68 - 146, 0, taille + 3),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = police,
		ZIndex = 4,
	}, carte)
	t.UIStroke.Enabled = false
	return t
end
ligne("Mutation", Style.GRIS_TEXTE, 10, 9, Style.POLICE).Text = "CRISTAL"
ligne("Nom", BLANC, 15, 22, Style.POLICE).Text = "Animal"
ligne("Revenu", Style.ARGENT, 11, 42, Style.POLICE_TEXTE).Text = "$1/s"

local function petitBouton(nom: string, couleur: string, x: number, libelle: string)
	local b, _, t = Style.bouton(nom, couleur, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, x, 0.5, 0),
		Size = UDim2.fromOffset(64, 26),
		ZIndex = 4,
	}, 12, carte)
	t.ZIndex = 6
	t.Text = libelle
	b:FindFirstChildOfClass("UIStroke").Thickness = 2
	return b
end
petitBouton("Ranger", "bleu", -8 - 64 - 5, "RETIRER")
petitBouton("Vendre", "rose", -8, "VENDRE")

-- Gros bouton orange du bas (contour de 3, arrondi de 12) : le contrôleur le fait luire et le balaie
local meilleurs, _, libelle = Style.bouton("PoserMeilleurs", "orange", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -14),
	Size = UDim2.new(1, -28, 0, 40),
	ZIndex = 4,
}, 17, cadre)
libelle.Text = "POSER LES MEILLEURS"
libelle.ZIndex = 6
meilleurs:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 12)
meilleurs:FindFirstChildOfClass("UIStroke").Thickness = 3

return "EcranAnimaux construit (maquette 6 de la planche Jackpot)"
