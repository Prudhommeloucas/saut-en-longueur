-- Écran des animaux (2026-12-03, P1) : construit le ScreenGui EcranAnimaux dans StarterGui.
-- À lancer dans Studio par le MCP (execute_luau, mode Edit) ; remplace l'écran s'il existe.
-- Disposition d'après inspiration/Capture d'écran 2026-12-03 173926.png : panneau ancré à droite, bandeau coloré
-- avec compteur et croix, liste à défiler (enclos puis sac à dos), gros bouton orange en bas. Cadre et polices du
-- HUD principal (hud_principal.luau). Les cartes sont clonées par le contrôleur EcranAnimaux depuis ModeleCarte ;
-- leur ViewportFrame « Vignette.Vue » reste vide tant que les modèles des animaux ne sont pas finis.
local StarterGui = game:GetService("StarterGui")

local ICONE_ANIMAUX = "rbxassetid://74024445208670"
local FOND = Color3.fromHex("2C2F36")
local FOND_CARTE = Color3.fromHex("1E2026")
local BORD = Color3.fromHex("111111")
local BORD_CLAIR = Color3.fromHex("4A4F59")
local BLANC = Color3.new(1, 1, 1)
local BANDEAU = Color3.fromHex("D63AD9")
local VERT = Color3.fromHex("7CFC5A")
local POLICE = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Bold)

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

local function contour(parent: Instance, couleur: Color3, epaisseur: number)
	nouveau("UIStroke", {
		Color = couleur,
		Thickness = epaisseur,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

local function texte(nom: string, couleur: Color3, taille: number, props: { [string]: any }, parent: Instance)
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

-- Bouton plein à contour noir, texte à contour sombre
local function bouton(nom: string, couleur: Color3, props: { [string]: any }, libelle: string, taille: number, parent)
	local b = nouveau("ImageButton", { Name = nom, BackgroundColor3 = couleur }, parent)
	for k, v in props do
		b[k] = v
	end
	coins(b, 8)
	contour(b, BORD, 2.5)
	texte("Texte", BLANC, taille, { Size = UDim2.fromScale(1, 1), Text = libelle }, b)
	return b
end

local ancien = StarterGui:FindFirstChild("EcranAnimaux")
if ancien then
	ancien:Destroy()
end
local gui = nouveau("ScreenGui", {
	Name = "EcranAnimaux",
	Enabled = false,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 2,
}, StarterGui)

local groupe = nouveau("Frame", {
	Name = "Groupe",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -8, 0.5, 0),
	Size = UDim2.fromOffset(300, 320), -- tient dans 390 de haut, barre de Roblox comprise
	BackgroundTransparency = 1,
}, gui)
nouveau("UIScale", { Name = "Echelle" }, groupe)

local cadre = nouveau("Frame", {
	Name = "Cadre",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = FOND,
	Active = true,
}, groupe)
coins(cadre, 16)
contour(cadre, BORD, 3)

-- Bandeau du titre : coins arrondis en haut seulement (un rectangle recouvre ceux du bas)
local bandeau = nouveau("Frame", {
	Name = "Bandeau",
	Size = UDim2.new(1, 0, 0, 46),
	BackgroundColor3 = BANDEAU,
}, cadre)
coins(bandeau, 16)
nouveau("Frame", {
	Name = "Bas",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.fromScale(0, 1),
	Size = UDim2.new(1, 0, 0, 16),
	BackgroundColor3 = BANDEAU,
	BorderSizePixel = 0,
}, bandeau)
texte("Titre", BLANC, 26, {
	Position = UDim2.fromOffset(12, 0),
	Size = UDim2.new(0, 130, 1, 0),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Animaux",
	ZIndex = 2,
}, bandeau)

-- Compteur de l'enclos : pastille verte, icône Animaux du HUD
local compteur = nouveau("Frame", {
	Name = "Compteur",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -46, 0.5, 0),
	Size = UDim2.fromOffset(92, 30),
	BackgroundColor3 = Color3.fromHex("3DCB6C"),
	ZIndex = 2,
}, bandeau)
coins(compteur, 9)
contour(compteur, BORD, 2.5)
nouveau("ImageLabel", {
	Name = "Icone",
	Position = UDim2.fromOffset(2, -2),
	Size = UDim2.fromOffset(32, 32),
	BackgroundTransparency = 1,
	Image = ICONE_ANIMAUX,
	ZIndex = 3,
}, compteur)
texte("Valeur", BLANC, 20, {
	Position = UDim2.fromOffset(34, 0),
	Size = UDim2.new(1, -38, 1, 0),
	Text = "0/3",
	ZIndex = 3,
}, compteur)

bouton("Fermer", Color3.fromHex("E5484D"), {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -8, 0.5, 0),
	Size = UDim2.fromOffset(30, 30),
	ZIndex = 3,
}, "X", 20, bandeau)

-- Liste à défiler : titres de section et cartes, rangés par LayoutOrder (le contrôleur les numérote)
local liste = nouveau("ScrollingFrame", {
	Name = "Liste",
	Position = UDim2.fromOffset(8, 52),
	Size = UDim2.new(1, -12, 1, -116),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 6,
	ScrollBarImageColor3 = BORD_CLAIR,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
}, cadre)
nouveau("UIListLayout", {
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 6),
	HorizontalAlignment = Enum.HorizontalAlignment.Left,
}, liste)
nouveau("UIPadding", {
	PaddingTop = UDim.new(0, 4),
	PaddingBottom = UDim.new(0, 6),
	PaddingLeft = UDim.new(0, 3),
	PaddingRight = UDim.new(0, 12),
}, liste)
local function titreSection(nom: string, ordre: number, libelle: string)
	texte(nom, BLANC, 18, {
		LayoutOrder = ordre,
		Size = UDim2.new(1, 0, 0, 26),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = libelle,
	}, liste)
end
titreSection("TitreEnclos", 1, "Dans ton enclos 0/3")
titreSection("TitreSac", 1000, "Sac à dos 0")
local vide = texte("Vide", BORD_CLAIR, 16, {
	LayoutOrder = 5000,
	Size = UDim2.new(1, 0, 0, 40),
	TextWrapped = true,
	Text = "Saute et attrape des animaux !",
}, liste)
vide.UIStroke.Enabled = false

-- Modèle de carte (caché) : vignette vide, mutation, nom, revenu, deux boutons
local carte = nouveau("Frame", {
	Name = "ModeleCarte",
	Visible = false,
	Size = UDim2.new(1, 0, 0, 84),
	BackgroundColor3 = FOND_CARTE,
}, cadre)
coins(carte, 12)
contour(carte, BLANC, 2.5)
-- Vignette : fond coloré (rareté) et vue du modèle par-dessus, transparente
local vignette = nouveau("Frame", {
	Name = "Vignette",
	Position = UDim2.fromOffset(8, 8),
	Size = UDim2.fromOffset(68, 68),
	BackgroundColor3 = Color3.fromHex("FF6FA8"),
}, carte)
coins(vignette, 10)
contour(vignette, BORD, 2)
nouveau("ViewportFrame", {
	Name = "Vue",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Ambient = Color3.fromRGB(200, 200, 200),
	LightDirection = Vector3.new(-1, -1, -1),
}, vignette)
texte("Mutation", Color3.fromHex("7CE0FF"), 13, {
	Position = UDim2.fromOffset(84, 8),
	Size = UDim2.new(1, -184, 0, 16),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "CRISTAL",
}, carte)
texte("Nom", Color3.fromHex("FF6FA8"), 20, {
	Position = UDim2.fromOffset(84, 24),
	Size = UDim2.new(1, -184, 0, 24),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	Text = "Animal",
}, carte)
texte("Revenu", VERT, 17, {
	Position = UDim2.fromOffset(84, 50),
	Size = UDim2.new(1, -184, 0, 22),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "$1/s",
}, carte)
bouton("Ranger", Color3.fromHex("1E90FF"), {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -8, 0, 10),
	Size = UDim2.fromOffset(88, 28),
}, "RETIRER", 14, carte)
bouton("Vendre", Color3.fromHex("E5484D"), {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -8, 0, 46),
	Size = UDim2.fromOffset(88, 28),
}, "VENDRE", 16, carte)

-- Gros bouton du bas
local meilleurs = bouton("PoserMeilleurs", BLANC, { -- blanc : la couleur vient du dégradé
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -10),
	Size = UDim2.new(1, -20, 0, 46),
}, "POSER LES MEILLEURS", 22, cadre)
nouveau("UIGradient", {
	Rotation = 90,
	Color = ColorSequence.new(Color3.fromHex("FFC83D"), Color3.fromHex("FF8A1A")),
}, meilleurs)

return "EcranAnimaux construit"
