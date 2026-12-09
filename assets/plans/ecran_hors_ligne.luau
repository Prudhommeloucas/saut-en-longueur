-- Écran du retour (T-305, 2026-12-09, P1) : construit le ScreenGui EcranHorsLigne dans StarterGui.
-- À lancer dans Studio par le MCP (execute_luau, mode Edit) ; remplace l'écran s'il existe.
-- Fenêtre centrée dans le style de l'écran de vente (cadre sombre, contour noir, polices du HUD) : bandeau bleu
-- « Bon retour ! » et croix, durée de l'absence, « Tes animaux ont rapporté », montant vert avec l'icône d'argent,
-- plafond en petit (caché si l'absence n'a pas été coupée), bouton vert « SUPER ! ». Rempli par le contrôleur HorsLigne.
local StarterGui = game:GetService("StarterGui")

local ICONE_ARGENT = "rbxassetid://136840655316678"
local FOND = Color3.fromHex("2C2F36")
local FOND_SOMBRE = Color3.fromHex("1E2026")
local BORD = Color3.fromHex("111111")
local BLANC = Color3.new(1, 1, 1)
local GRIS = Color3.fromHex("9AA4B2")
local VERT = Color3.fromHex("7CFC5A")
local BLEU = Color3.fromHex("2F8CFF")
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

local ancien = StarterGui:FindFirstChild("EcranHorsLigne")
if ancien then
	ancien:Destroy()
end
local gui = nouveau("ScreenGui", {
	Name = "EcranHorsLigne",
	Enabled = false,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 3,
}, StarterGui)

local groupe = nouveau("Frame", {
	Name = "Groupe",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(360, 262),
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

-- Bandeau bleu : coins arrondis en haut seulement
local bandeau = nouveau("Frame", {
	Name = "Bandeau",
	Size = UDim2.new(1, 0, 0, 44),
	BackgroundColor3 = BLEU,
}, cadre)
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
	Size = UDim2.new(1, -60, 1, 0),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Bon retour !",
	ZIndex = 2,
}, bandeau)
local fermer = bouton("Fermer", { "FF6B6B", "C9252B" }, {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -8, 0.5, 0),
	Size = UDim2.fromOffset(32, 32),
	ZIndex = 3,
}, "X", 20, bandeau)
fermer.Texte.ZIndex = 3

local absence = texte("Absence", GRIS, 16, {
	Position = UDim2.fromOffset(0, 52),
	Size = UDim2.new(1, 0, 0, 20),
	Text = "Tu étais absent 2 h 00",
}, cadre)
absence.UIStroke.Enabled = false

-- Encadré du gain
local gain = nouveau("Frame", {
	Name = "Gain",
	Position = UDim2.fromOffset(14, 78),
	Size = UDim2.new(1, -28, 0, 96),
	BackgroundColor3 = FOND_SOMBRE,
}, cadre)
coins(gain, 12)
contour(gain, BORD, 2.5)
texte("Titre", BLANC, 20, {
	Position = UDim2.fromOffset(0, 8),
	Size = UDim2.new(1, 0, 0, 24),
	Text = "Tes animaux ont rapporté",
}, gain)
-- Icône et montant centrés ensemble
local ligne = nouveau("Frame", {
	Name = "Ligne",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 36),
	Size = UDim2.fromOffset(0, 48),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundTransparency = 1,
}, gain)
nouveau("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 6),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, ligne)
nouveau("ImageLabel", {
	Name = "Icone",
	LayoutOrder = 1,
	Size = UDim2.fromOffset(42, 42),
	BackgroundTransparency = 1,
	Image = ICONE_ARGENT,
}, ligne)
texte("Montant", VERT, 40, {
	LayoutOrder = 2,
	Size = UDim2.fromOffset(0, 48),
	AutomaticSize = Enum.AutomaticSize.X,
	Text = "+$0",
}, ligne)

local plafond = texte("Plafond", GRIS, 14, {
	Position = UDim2.fromOffset(0, 180),
	Size = UDim2.new(1, 0, 0, 18),
	Text = "Gains limités à 2 h d'absence",
}, cadre)
plafond.UIStroke.Enabled = false

bouton("Recuperer", { "7CFC5A", "2DB84A" }, {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -12),
	Size = UDim2.fromOffset(196, 46),
}, "SUPER !", 24, cadre)

print("[Plan] EcranHorsLigne construit")
