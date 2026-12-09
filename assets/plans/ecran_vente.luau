-- Écran de vente (2026-12-03, P1) : construit le ScreenGui EcranVente dans StarterGui.
-- À lancer dans Studio par le MCP (execute_luau, mode Edit) ; remplace l'écran s'il existe.
-- Disposition d'après inspiration/Capture d'écran 2026-12-01 172837.png : fenêtre centrée, bandeau rouge et croix,
-- encadré « VALEUR DU SAC À DOS » avec le bouton vert « Vendre tout (n) », liste à défiler des animaux : ceux de
-- l'enclos (TitreEnclos, 2026-12-09) puis ceux du sac (TitreSac). Lancer ensuite cadenas_cartes.luau.
-- Cadre et polices du HUD principal. Les cartes sont clonées par le contrôleur EcranVente depuis ModeleCarte ;
-- leur vue « Vignette.Vue » reste vide tant que les modèles des animaux ne sont pas finis.
local StarterGui = game:GetService("StarterGui")

local ICONE_ARGENT = "rbxassetid://136840655316678"
local FOND = Color3.fromHex("2C2F36")
local FOND_SOMBRE = Color3.fromHex("1E2026")
local BORD = Color3.fromHex("111111")
local BORD_CLAIR = Color3.fromHex("4A4F59")
local BLANC = Color3.new(1, 1, 1)
local GRIS = Color3.fromHex("9AA4B2")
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

local function bouton(
	nom: string,
	couleurs: { string },
	props: { [string]: any },
	libelle: string,
	taille: number,
	parent
)
	local b = nouveau("ImageButton", { Name = nom, BackgroundColor3 = BLANC }, parent)
	for k, v in props do
		b[k] = v
	end
	coins(b, 9)
	contour(b, BORD, 2.5)
	nouveau("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.fromHex(couleurs[1]), Color3.fromHex(couleurs[2])),
	}, b)
	texte("Texte", BLANC, taille, { Size = UDim2.fromScale(1, 1), Text = libelle }, b)
	return b
end

local ancien = StarterGui:FindFirstChild("EcranVente")
if ancien then
	ancien:Destroy()
end
local gui = nouveau("ScreenGui", {
	Name = "EcranVente",
	Enabled = false,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 2,
}, StarterGui)

local groupe = nouveau("Frame", {
	Name = "Groupe",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(470, 336),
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

-- Bandeau rouge : coins arrondis en haut seulement
local bandeau = nouveau("Frame", {
	Name = "Bandeau",
	Size = UDim2.new(1, 0, 0, 44),
	BackgroundColor3 = Color3.fromHex("E5383E"),
}, cadre)
coins(bandeau, 16)
nouveau("Frame", {
	Name = "Bas",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.fromScale(0, 1),
	Size = UDim2.new(1, 0, 0, 16),
	BackgroundColor3 = Color3.fromHex("E5383E"),
	BorderSizePixel = 0,
}, bandeau)
texte("Titre", BLANC, 26, {
	Position = UDim2.fromOffset(14, 0),
	Size = UDim2.new(1, -60, 1, 0),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Vendre des animaux",
	ZIndex = 2,
}, bandeau)
local fermer = bouton("Fermer", { "FF6B6B", "C9252B" }, {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -8, 0.5, 0),
	Size = UDim2.fromOffset(32, 32),
	ZIndex = 3,
}, "X", 20, bandeau)
fermer.Texte.ZIndex = 3

-- Valeur du sac à dos et « Vendre tout »
local valeur = nouveau("Frame", {
	Name = "Valeur",
	Position = UDim2.fromOffset(10, 52),
	Size = UDim2.new(1, -20, 0, 62),
	BackgroundColor3 = FOND_SOMBRE,
}, cadre)
coins(valeur, 12)
contour(valeur, BORD, 2.5)
local titreValeur = texte("Titre", GRIS, 14, {
	Position = UDim2.fromOffset(12, 6),
	Size = UDim2.fromOffset(200, 18),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "VALEUR DU SAC À DOS",
}, valeur)
titreValeur.UIStroke.Enabled = false
nouveau("ImageLabel", {
	Name = "Icone",
	Position = UDim2.fromOffset(8, 24),
	Size = UDim2.fromOffset(34, 34),
	BackgroundTransparency = 1,
	Image = ICONE_ARGENT,
}, valeur)
texte("Montant", VERT, 26, {
	Position = UDim2.fromOffset(44, 26),
	Size = UDim2.fromOffset(170, 30),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "$0",
}, valeur)
bouton("VendreTout", { "7CFC5A", "2DB84A" }, {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -10, 0.5, 0),
	Size = UDim2.fromOffset(196, 44),
}, "Vendre tout (0)", 22, valeur)

-- Liste à défiler : titre du sac, cartes clonées, message quand le sac est vide
local liste = nouveau("ScrollingFrame", {
	Name = "Liste",
	Position = UDim2.fromOffset(10, 122),
	Size = UDim2.new(1, -14, 1, -130),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 6,
	ScrollBarImageColor3 = BORD_CLAIR,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
}, cadre)
nouveau("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, liste)
nouveau("UIPadding", {
	PaddingTop = UDim.new(0, 2),
	PaddingBottom = UDim.new(0, 6),
	PaddingLeft = UDim.new(0, 3),
	PaddingRight = UDim.new(0, 12),
}, liste)
texte("TitreEnclos", BLANC, 18, {
	LayoutOrder = 0,
	Size = UDim2.new(1, 0, 0, 24),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Dans ton enclos 0/6",
}, liste)
texte("TitreSac", BLANC, 18, {
	LayoutOrder = 1000,
	Size = UDim2.new(1, 0, 0, 24),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Sac à dos 0",
}, liste)
local vide = texte("Vide", GRIS, 16, {
	LayoutOrder = 5000,
	Size = UDim2.new(1, 0, 0, 40),
	TextWrapped = true,
	Text = "Tu n'as aucun animal. Saute et attrapes-en !",
}, liste)
vide.UIStroke.Enabled = false

-- Modèle de carte (caché) : vignette vide, mutation, nom, taille, revenu ; prix et bouton à droite
local carte = nouveau("Frame", {
	Name = "ModeleCarte",
	Visible = false,
	Size = UDim2.new(1, 0, 0, 88),
	BackgroundColor3 = FOND_SOMBRE,
}, cadre)
coins(carte, 12)
contour(carte, BORD, 2.5)
local vignette = nouveau("Frame", {
	Name = "Vignette",
	Position = UDim2.fromOffset(8, 8),
	Size = UDim2.fromOffset(72, 72),
	BackgroundColor3 = Color3.fromHex("FF6FA8"),
}, carte)
coins(vignette, 10)
contour(vignette, BORD, 2)
nouveau("ViewportFrame", { Name = "Vue", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, vignette)
local function ligne(nom: string, couleur: Color3, taille: number, y: number, h: number, libelle: string)
	texte(nom, couleur, taille, {
		Position = UDim2.fromOffset(88, y),
		Size = UDim2.new(1, -230, 0, h),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = libelle,
	}, carte)
end
ligne("Mutation", Color3.fromHex("7CE0FF"), 13, 6, 16, "CRISTAL")
ligne("Nom", Color3.fromHex("FF6FA8"), 20, 21, 24, "Animal")
ligne("Taille", BLANC, 13, 45, 16, "GRAND")
ligne("Revenu", VERT, 16, 62, 20, "$1/s")
texte("Prix", VERT, 22, {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -10, 0, 8),
	Size = UDim2.fromOffset(126, 28),
	Text = "$20",
}, carte)
bouton("Vendre", { "FF5A5F", "C9252B" }, {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -10, 0, 40),
	Size = UDim2.fromOffset(126, 38),
}, "VENDRE", 22, carte)

return "EcranVente construit"
