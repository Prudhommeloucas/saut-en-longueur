-- Écran de la boutique (2026-12-03, P1) : construit le ScreenGui EcranBoutique dans StarterGui.
-- À lancer dans Studio par le MCP (execute_luau, mode Edit) ; remplace l'écran s'il existe.
-- Disposition d'après inspiration/Capture d'écran 2026-12-01 173010 à 173147 : fenêtre centrée, bandeau orange avec
-- bouton « CADEAU ! » et croix, liste à défiler de sections (titre en pastille entre deux traits, grille de cartes).
-- Cadre et polices du HUD principal. Le contrôleur EcranBoutique clone les modèles cachés (ModeleSection,
-- ModeleGrille, ModeleLot, ModelePasse) d'après Config/Boutique.
local StarterGui = game:GetService("StarterGui")

local ICONE_CADEAU = "rbxassetid://78877944133702"
local FOND = Color3.fromHex("2C2F36")
local BORD = Color3.fromHex("111111")
local BORD_CLAIR = Color3.fromHex("4A4F59")
local BLANC = Color3.new(1, 1, 1)
local POLICE = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Bold)

local function nouveau(classe: string, props: { [string]: any }, parent: Instance?): any
	local o = Instance.new(classe)
	for k, v in props do
		o[k] = v
	end
	o.Parent = parent
	return o
end

local function coins(parent: Instance, rayon: UDim)
	nouveau("UICorner", { CornerRadius = rayon }, parent)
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

local function degrade(parent: Instance, a: string, b: string)
	nouveau("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex(a), Color3.fromHex(b)) }, parent)
end

-- Bouton vert du prix (texte « Texte » rempli par le contrôleur)
local function boutonPrix(props: { [string]: any }, taille: number, parent: Instance)
	local b = nouveau("ImageButton", { Name = "Acheter", BackgroundColor3 = BLANC }, parent)
	for k, v in props do
		b[k] = v
	end
	coins(b, UDim.new(0, 8))
	contour(b, BORD, 2.5)
	degrade(b, "35FC00", "00B826") -- vert saturé (2026-12-04)
	texte("Texte", BLANC, taille, { Size = UDim2.fromScale(1, 1), Text = "R$ 99" }, b)
	return b
end

local ancien = StarterGui:FindFirstChild("EcranBoutique")
if ancien then
	ancien:Destroy()
end
local gui = nouveau("ScreenGui", {
	Name = "EcranBoutique",
	Enabled = false,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 2,
}, StarterGui)

local groupe = nouveau("Frame", {
	Name = "Groupe",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(580, 336),
	BackgroundTransparency = 1,
}, gui)
nouveau("UIScale", { Name = "Echelle" }, groupe)

local cadre = nouveau("Frame", {
	Name = "Cadre",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = FOND,
	Active = true,
}, groupe)
coins(cadre, UDim.new(0, 16))
contour(cadre, BORD, 3)

-- Bandeau orange : coins arrondis en haut seulement
local bandeau = nouveau("Frame", { Name = "Bandeau", Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = BLANC }, cadre)
coins(bandeau, UDim.new(0, 16))
degrade(bandeau, "FFC83D", "FF8A1A")
local bas = nouveau("Frame", {
	Name = "Bas",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.fromScale(0, 1),
	Size = UDim2.new(1, 0, 0, 16),
	BackgroundColor3 = BLANC,
	BorderSizePixel = 0,
}, bandeau)
nouveau("UIGradient", {
	Rotation = 90,
	Color = ColorSequence.new(Color3.fromHex("FFA02C"), Color3.fromHex("FF8A1A")),
}, bas)
texte("Titre", BLANC, 28, {
	Position = UDim2.fromOffset(14, 0),
	Size = UDim2.new(0, 200, 1, 0),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Boutique",
	ZIndex = 2,
}, bandeau)

local cadeau = nouveau("ImageButton", {
	Name = "Cadeau",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -48, 0.5, 0),
	Size = UDim2.fromOffset(124, 32),
	BackgroundColor3 = Color3.fromHex("1E90FF"),
	ZIndex = 3,
}, bandeau)
coins(cadeau, UDim.new(0, 9))
contour(cadeau, BORD, 2.5)
nouveau("ImageLabel", {
	Name = "Icone",
	Position = UDim2.fromOffset(-10, -10),
	Size = UDim2.fromOffset(46, 46),
	BackgroundTransparency = 1,
	Image = ICONE_CADEAU,
	ZIndex = 4,
}, cadeau)
texte("Texte", BLANC, 18, {
	Position = UDim2.fromOffset(34, 0),
	Size = UDim2.new(1, -38, 1, 0),
	Text = "CADEAU !",
	ZIndex = 4,
}, cadeau)

local fermer = nouveau("ImageButton", {
	Name = "Fermer",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -8, 0.5, 0),
	Size = UDim2.fromOffset(32, 32),
	BackgroundColor3 = Color3.fromHex("E5484D"),
	ZIndex = 3,
}, bandeau)
coins(fermer, UDim.new(0, 9))
contour(fermer, BORD, 2.5)
texte("Texte", BLANC, 20, { Size = UDim2.fromScale(1, 1), Text = "X", ZIndex = 3 }, fermer)

-- Liste à défiler : sections rangées par LayoutOrder (le contrôleur les numérote)
local liste = nouveau("ScrollingFrame", {
	Name = "Liste",
	Position = UDim2.fromOffset(6, 50),
	Size = UDim2.new(1, -12, 1, -56),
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
	Padding = UDim.new(0, 8),
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
}, liste)
nouveau("UIPadding", {
	PaddingTop = UDim.new(0, 6),
	PaddingBottom = UDim.new(0, 12),
	PaddingRight = UDim.new(0, 8),
}, liste)

-- Modèle de titre de section : pastille sombre entre deux traits
local section = nouveau("Frame", {
	Name = "ModeleSection",
	Visible = false,
	Size = UDim2.new(1, 0, 0, 34),
	BackgroundTransparency = 1,
}, cadre)
for _, cote in { { "TraitGauche", 0 }, { "TraitDroit", 1 } } do
	nouveau("Frame", {
		Name = cote[1],
		AnchorPoint = Vector2.new(cote[2], 0.5),
		Position = UDim2.fromScale(cote[2], 0.5),
		Size = UDim2.new(0.5, -120, 0, 3),
		BackgroundColor3 = BORD_CLAIR,
		BorderSizePixel = 0,
	}, section)
end
local pastille = nouveau("Frame", {
	Name = "Pastille",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(220, 32),
	BackgroundColor3 = Color3.fromHex("3A3F4A"),
}, section)
coins(pastille, UDim.new(1, 0))
contour(pastille, BORD, 2.5)
texte("Titre", BLANC, 20, { Size = UDim2.fromScale(1, 1), Text = "Section" }, pastille)

-- Modèle de grille : se dimensionne sur ses cartes
local grille = nouveau("Frame", {
	Name = "ModeleGrille",
	Visible = false,
	Size = UDim2.new(1, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
}, cadre)
nouveau("UIGridLayout", {
	CellSize = UDim2.fromOffset(124, 156),
	CellPadding = UDim2.fromOffset(8, 12),
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
}, grille)
nouveau("UIPadding", { PaddingTop = UDim.new(0, 8) }, grille)

-- Modèle de lot : carte au dégradé, étiquette facultative, icône, quantité, prix
local lot = nouveau("Frame", { Name = "ModeleLot", Visible = false, BackgroundColor3 = BLANC }, cadre)
coins(lot, UDim.new(0, 12))
contour(lot, BORD, 2.5)
degrade(lot, "00E339", "00A52E")
local etiquette = nouveau("Frame", {
	Name = "Etiquette",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0),
	Size = UDim2.new(1, -14, 0, 22),
	BackgroundColor3 = Color3.fromHex("1E90FF"),
	ZIndex = 3,
}, lot)
coins(etiquette, UDim.new(1, 0))
contour(etiquette, BORD, 2)
texte("Texte", BLANC, 14, { Size = UDim2.fromScale(1, 1), Text = "Populaire", ZIndex = 3 }, etiquette)
nouveau("ImageLabel", {
	Name = "Icone",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 16),
	Size = UDim2.fromOffset(72, 72),
	BackgroundTransparency = 1,
}, lot)
local quantite = nouveau("Frame", {
	Name = "Quantite",
	Position = UDim2.fromOffset(6, 92),
	Size = UDim2.new(1, -12, 0, 24),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 0.6,
}, lot)
coins(quantite, UDim.new(1, 0))
texte("Texte", BLANC, 13, {
	Size = UDim2.fromScale(1, 1),
	TextScaled = false,
	TextTruncate = Enum.TextTruncate.AtEnd,
	Text = "15 min",
}, quantite)
boutonPrix({ Position = UDim2.fromOffset(6, 120), Size = UDim2.new(1, -12, 0, 30) }, 20, lot)

-- Modèle de passe : carte large, nom, icône dans un rond, description, prix
local passe = nouveau("Frame", { Name = "ModelePasse", Visible = false, BackgroundColor3 = BLANC }, cadre)
coins(passe, UDim.new(0, 12))
contour(passe, BORD, 2.5)
degrade(passe, "4FC3FF", "1E6FE0")
texte("Nom", BLANC, 20, {
	Position = UDim2.fromOffset(10, 4),
	Size = UDim2.new(1, -20, 0, 28),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Passe",
}, passe)
local rond = nouveau("Frame", {
	Name = "Rond",
	Position = UDim2.fromOffset(10, 36),
	Size = UDim2.fromOffset(78, 78),
	BackgroundColor3 = BLANC,
	BackgroundTransparency = 0.6,
}, passe)
coins(rond, UDim.new(1, 0))
nouveau("ImageLabel", {
	Name = "Icone",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.9, 0.9),
	BackgroundTransparency = 1,
}, rond)
texte("Description", BLANC, 15, {
	Position = UDim2.fromOffset(96, 34),
	Size = UDim2.new(1, -104, 0, 44),
	TextWrapped = true,
	Text = "Description",
}, passe)
boutonPrix({
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -10, 1, -8),
	Size = UDim2.new(1, -110, 0, 32),
}, 20, passe)

return "EcranBoutique construit"
