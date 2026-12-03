-- Écran de l'index (2026-12-03, P1) : construit le ScreenGui EcranIndex dans StarterGui.
-- À lancer dans Studio par le MCP (execute_luau, mode Edit) ; remplace l'écran s'il existe.
-- Disposition d'après inspiration/Capture d'écran 2026-12-01 172935.png : fenêtre centrée, bandeau et croix,
-- onglets Zones et Limités, liste à défiler d'une ligne par zone (case du biome et pourcentage, grille de huit
-- animaux, barre de progression), détail de l'animal choisi et récompense de la zone à droite, total débloqué en bas.
-- Cadre et polices du HUD principal. Les lignes sont clonées par le contrôleur EcranIndex depuis ModeleZone ; les
-- vues des animaux et l'image du biome restent vides tant que les modèles ne sont pas finis.
local StarterGui = game:GetService("StarterGui")

local ICONES = {
	Zones = "rbxassetid://73758565785171",
	Limites = "rbxassetid://130735086234543",
	Coffre = "rbxassetid://129483331568809",
	Index = "rbxassetid://91365432894043",
}
local FOND = Color3.fromHex("2C2F36")
local FOND_SOMBRE = Color3.fromHex("1E2026")
local BORD = Color3.fromHex("111111")
local BORD_CLAIR = Color3.fromHex("4A4F59")
local BLANC = Color3.new(1, 1, 1)
local BANDEAU = Color3.fromHex("9B3BE0")
local ONGLET_ACTIF = Color3.fromHex("D63AD9")
local ONGLET = Color3.fromHex("3A3F4A")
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

local function boite(classe: string, nom: string, couleur: Color3, props: { [string]: any }, parent: Instance)
	local b = nouveau(classe, { Name = nom, BackgroundColor3 = couleur }, parent)
	for k, v in props do
		b[k] = v
	end
	coins(b, UDim.new(0, 10))
	contour(b, BORD, 2.5)
	return b
end

local function icone(nom: string, image: string, props: { [string]: any }, parent: Instance)
	local i = nouveau("ImageLabel", { Name = nom, BackgroundTransparency = 1, Image = image }, parent)
	for k, v in props do
		i[k] = v
	end
	return i
end

local ancien = StarterGui:FindFirstChild("EcranIndex")
if ancien then
	ancien:Destroy()
end
local gui = nouveau("ScreenGui", {
	Name = "EcranIndex",
	Enabled = false,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 2,
}, StarterGui)

local groupe = nouveau("Frame", {
	Name = "Groupe",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(560, 336),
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

-- Bandeau du titre
local bandeau = nouveau("Frame", { Name = "Bandeau", Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = BANDEAU }, cadre)
coins(bandeau, UDim.new(0, 16))
nouveau("Frame", {
	Name = "Bas",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.fromScale(0, 1),
	Size = UDim2.new(1, 0, 0, 16),
	BackgroundColor3 = BANDEAU,
	BorderSizePixel = 0,
}, bandeau)
texte("Titre", BLANC, 26, {
	Position = UDim2.fromOffset(14, 0),
	Size = UDim2.new(0, 300, 1, 0),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Index",
	ZIndex = 2,
}, bandeau)
local fermer = boite("ImageButton", "Fermer", Color3.fromHex("E5484D"), {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -8, 0.5, 0),
	Size = UDim2.fromOffset(30, 30),
	ZIndex = 3,
}, bandeau)
texte("Texte", BLANC, 20, { Size = UDim2.fromScale(1, 1), Text = "X", ZIndex = 3 }, fermer)

-- Onglets
local function onglet(nom: string, x: number, couleur: Color3, image: string, libelle: string)
	local o = boite("ImageButton", nom, couleur, {
		Position = UDim2.fromOffset(x, 50),
		Size = UDim2.fromOffset(128, 32),
	}, cadre)
	icone("Icone", image, { Position = UDim2.fromOffset(-6, -6), Size = UDim2.fromOffset(40, 40), ZIndex = 2 }, o)
	texte("Texte", BLANC, 19, { Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -38, 1, 0), Text = libelle }, o)
end
onglet("OngletZones", 12, ONGLET_ACTIF, ICONES.Zones, "Zones")
onglet("OngletLimites", 148, ONGLET, ICONES.Limites, "Limités")

-- Page des zones : liste à défiler, une ligne par zone
local pageZones = boite("Frame", "PageZones", FOND_SOMBRE, {
	Position = UDim2.fromOffset(10, 88),
	Size = UDim2.fromOffset(382, 196),
}, cadre)
local liste = nouveau("ScrollingFrame", {
	Name = "Liste",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 6,
	ScrollBarImageColor3 = BORD_CLAIR,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
}, pageZones)
nouveau("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) }, liste)
nouveau("UIPadding", {
	PaddingTop = UDim.new(0, 8),
	PaddingBottom = UDim.new(0, 8),
	PaddingLeft = UDim.new(0, 8),
	PaddingRight = UDim.new(0, 12),
}, liste)

-- Page des limités : vide pour l'instant
local pageLimites = boite("Frame", "PageLimites", FOND_SOMBRE, {
	Position = UDim2.fromOffset(10, 88),
	Size = UDim2.fromOffset(382, 196),
	Visible = false,
}, cadre)
local vide = texte("Vide", GRIS, 17, {
	Position = UDim2.fromOffset(20, 0),
	Size = UDim2.new(1, -40, 1, 0),
	TextWrapped = true,
	Text = "Les animaux limités arriveront avec les événements.",
}, pageLimites)
vide.UIStroke.Enabled = false

-- Total débloqué, en bas
local debloque = boite("Frame", "Debloque", FOND_SOMBRE, {
	Position = UDim2.fromOffset(10, 292),
	Size = UDim2.fromOffset(382, 34),
}, cadre)
icone(
	"Icone",
	ICONES.Index,
	{ Position = UDim2.fromOffset(-4, -8), Size = UDim2.fromOffset(46, 46), ZIndex = 2 },
	debloque
)
texte("Texte", BLANC, 20, { Size = UDim2.fromScale(1, 1), Text = "Débloqué : 0/80" }, debloque)

-- Détail de l'animal choisi
local detail = boite("Frame", "Detail", FOND_SOMBRE, {
	Position = UDim2.fromOffset(400, 88),
	Size = UDim2.fromOffset(150, 120),
}, cadre)
local vignette = boite("Frame", "Vignette", GRIS, {
	Position = UDim2.fromOffset(8, 8),
	Size = UDim2.new(1, -16, 0, 66),
}, detail)
nouveau("ViewportFrame", { Name = "Vue", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, vignette)
texte("Nom", BLANC, 17, { Position = UDim2.fromOffset(4, 77), Size = UDim2.new(1, -8, 0, 20), Text = "???" }, detail)
texte(
	"Rarete",
	GRIS,
	14,
	{ Position = UDim2.fromOffset(4, 97), Size = UDim2.new(1, -8, 0, 18), Text = "Commun" },
	detail
)

-- Récompense de la zone
local recompense = boite("Frame", "Recompense", FOND_SOMBRE, {
	Position = UDim2.fromOffset(400, 214),
	Size = UDim2.fromOffset(150, 72),
}, cadre)
icone("Icone", ICONES.Coffre, { Position = UDim2.fromOffset(2, 12), Size = UDim2.fromOffset(46, 46) }, recompense)
texte("Nom", BLANC, 13, {
	Position = UDim2.fromOffset(50, 6),
	Size = UDim2.new(1, -54, 0, 18),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	Text = "Traînée Plaine",
}, recompense)
texte("Bonus", VERT, 12, {
	Position = UDim2.fromOffset(50, 24),
	Size = UDim2.new(1, -54, 0, 44),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	TextWrapped = true,
	Text = "Coffre et +2 % d'argent et de sueur",
}, recompense)
local recuperer = boite("ImageButton", "Recuperer", Color3.fromHex("6B7280"), {
	Position = UDim2.fromOffset(400, 292),
	Size = UDim2.fromOffset(150, 34),
}, cadre)
texte("Texte", BLANC, 17, { Size = UDim2.fromScale(1, 1), Text = "VERROUILLÉ" }, recuperer)

-- Modèle d'une ligne de zone (caché) : case du biome, grille de huit cases, barre de progression
local ligne = nouveau("Frame", {
	Name = "ModeleZone",
	Visible = false,
	Size = UDim2.new(1, 0, 0, 150),
	BackgroundTransparency = 1,
}, cadre)
local biome = nouveau("Frame", {
	Name = "Biome",
	Size = UDim2.fromOffset(70, 150),
	BackgroundColor3 = Color3.fromHex("1FD40C"),
}, ligne)
coins(biome, UDim.new(0, 10))
contour(biome, BLANC, 2.5)
texte("Nom", BLANC, 15, {
	Position = UDim2.fromOffset(2, 6),
	Size = UDim2.new(1, -4, 0, 20),
	TextScaled = true,
	Text = "Plaine",
}, biome)
nouveau("ImageLabel", {
	Name = "Image",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(60, 60),
	BackgroundTransparency = 1,
}, biome)
texte("Pourcent", BLANC, 16, {
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 2, 1, -6),
	Size = UDim2.new(1, -4, 0, 20),
	Text = "(0%)",
}, biome)

local grille = nouveau("Frame", {
	Name = "Grille",
	Position = UDim2.fromOffset(78, 0),
	Size = UDim2.fromOffset(279, 129),
	BackgroundTransparency = 1,
}, ligne)
nouveau("UIGridLayout", {
	CellSize = UDim2.fromOffset(66, 62),
	CellPadding = UDim2.fromOffset(5, 5),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, grille)
for rang = 1, 8 do
	local case = nouveau("ImageButton", {
		Name = "Case" .. rang,
		LayoutOrder = rang,
		BackgroundColor3 = GRIS,
	}, grille)
	coins(case, UDim.new(0, 8))
	contour(case, BORD, 2)
	texte("Nom", BLANC, 13, {
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.new(1, -4, 0, 16),
		TextScaled = true,
		Text = "???",
	}, case)
	nouveau("ViewportFrame", {
		Name = "Vue",
		Position = UDim2.fromOffset(8, 18),
		Size = UDim2.new(1, -16, 0, 28),
		BackgroundTransparency = 1,
	}, case)
	texte("Rarete", BLANC, 11, {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 2, 1, -2),
		Size = UDim2.new(1, -4, 0, 14),
		TextScaled = true,
		Text = "Commun",
	}, case)
end

local barre = nouveau("Frame", {
	Name = "Barre",
	Position = UDim2.fromOffset(78, 134),
	Size = UDim2.fromOffset(255, 16),
	BackgroundColor3 = FOND,
	ClipsDescendants = false,
}, ligne)
coins(barre, UDim.new(1, 0))
contour(barre, BORD, 2)
local rempli = nouveau("Frame", {
	Name = "Rempli",
	Size = UDim2.fromScale(0, 1),
	BackgroundColor3 = BLANC,
}, barre)
coins(rempli, UDim.new(1, 0))
nouveau("UIGradient", {
	Color = ColorSequence.new(Color3.fromHex("E6FF3C"), Color3.fromHex("5BE37D")),
}, rempli)
texte("Texte", BLANC, 12, { Size = UDim2.fromScale(1, 1), Text = "0/8", ZIndex = 2 }, barre)
icone("Icone", ICONES.Coffre, {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(1, 2, 0.5, 0),
	Size = UDim2.fromOffset(24, 24),
}, barre)

return "EcranIndex construit"
