-- Écran de la révélation de la capture (T-404, 2026-12-05, P2) : construit le ScreenGui EcranRevelation dans
-- StarterGui. À lancer dans Studio par le MCP (execute_luau, mode Edit) ; remplace l'écran s'il existe.
-- D'après la planche Claude Design « Révélation de la capture » : carte en bas au centre (rareté, nom, mutation,
-- taille, revenu, « Nouveau ! »), grand titre en haut (nom de la mutation), bannière d'annonce, bords assombris
-- (grande ampleur) et bouton « Passer » à droite de la carte. Couleurs et police du HUD. Contrôleur Revelation.
local StarterGui = game:GetService("StarterGui")

local FOND = Color3.fromHex("2C2F36")
local BORD = Color3.fromHex("111111")
local BORD_CLAIR = Color3.fromHex("4A4F59")
local BLANC = Color3.new(1, 1, 1)
local OR = Color3.fromHex("FFC83D")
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

local function coins(parent: Instance, rayon: number?)
	nouveau("UICorner", { CornerRadius = if rayon then UDim.new(0, rayon) else UDim.new(1, 0) }, parent)
end

local function contour(parent: Instance, couleur: Color3, epaisseur: number)
	nouveau("UIStroke", {
		Color = couleur,
		Thickness = epaisseur,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

local function texte(nom: string, taille: number, props: { [string]: any }, parent: Instance, trait: number?)
	local t = nouveau("TextLabel", {
		Name = nom,
		BackgroundTransparency = 1,
		FontFace = POLICE,
		TextColor3 = BLANC,
		TextSize = taille,
		Text = "",
	}, parent)
	for k, v in props do
		t[k] = v
	end
	if trait and trait > 0 then
		nouveau("UIStroke", { Name = "Trait", Color = BORD, Thickness = trait }, t)
	end
	return t
end

-- Pastille : cadre arrondi à contour noir, avec un texte centré « Texte »
local function pastille(nom: string, couleur: Color3, taille: number, props: { [string]: any }, parent: Instance)
	local p = nouveau("Frame", {
		Name = nom,
		BackgroundColor3 = couleur,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, taille + 8),
	}, parent)
	for k, v in props do
		p[k] = v
	end
	coins(p, 8)
	contour(p, BORD, 2)
	nouveau("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9) }, p)
	texte("Texte", taille, {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromScale(0, 1),
		TextColor3 = BORD,
		Text = nom,
	}, p)
	return p
end

local ancien = StarterGui:FindFirstChild("EcranRevelation")
if ancien then
	ancien:Destroy()
end
local gui = nouveau("ScreenGui", {
	Name = "EcranRevelation",
	Enabled = false,
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 6,
}, StarterGui)

-- Bords assombris (grande ampleur) : quatre dégradés noirs, montrés par GroupTransparency
local assombri = nouveau("CanvasGroup", {
	Name = "Assombri",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	GroupTransparency = 1,
	ZIndex = 0,
}, gui)
local bords = {
	{ "Haut", UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.45), 90 },
	{ "Bas", UDim2.fromScale(0, 0.55), UDim2.fromScale(1, 0.45), -90 },
	{ "Gauche", UDim2.fromScale(0, 0), UDim2.fromScale(0.4, 1), 0 },
	{ "Droite", UDim2.fromScale(0.6, 0), UDim2.fromScale(0.4, 1), 180 },
}
for _, b in bords do
	local f = nouveau("Frame", {
		Name = b[1],
		Position = b[2],
		Size = b[3],
		BackgroundColor3 = Color3.fromHex("0A081E"),
		BorderSizePixel = 0,
	}, assombri)
	nouveau("UIGradient", {
		Rotation = b[4],
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, f)
end

-- Grand titre en haut : nom de la mutation ou de la taille (moyenne et grande ampleur)
local titre = texte("Titre", 96, {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.3),
	Size = UDim2.fromScale(0.9, 0.16),
	TextScaled = true,
	TextColor3 = Color3.fromHex("DFF6FF"),
	Visible = false,
	ZIndex = 3,
	Text = "CRISTAL",
}, gui)
nouveau("UIStroke", { Name = "Trait", Color = Color3.fromHex("0B4A7A"), Thickness = 5 }, titre)
nouveau("UITextSizeConstraint", { MaxTextSize = 110 }, titre)
nouveau("UIScale", { Name = "Echelle" }, titre)

-- Bannière d'annonce en haut (grande ampleur ; plus tard envoyée à tout le serveur, T-304)
local annonce = nouveau("Frame", {
	Name = "Annonce",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 56),
	Size = UDim2.fromOffset(0, 46),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = BLANC,
	Visible = false,
	ZIndex = 3,
}, gui)
coins(annonce, 12)
contour(annonce, BORD, 3.5)
nouveau("UIPadding", { PaddingLeft = UDim.new(0, 24), PaddingRight = UDim.new(0, 24) }, annonce)
nouveau("UIGradient", {
	Name = "Degrade",
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("3FE0FF")),
		ColorSequenceKeypoint.new(0.5, Color3.fromHex("9B5CFF")),
		ColorSequenceKeypoint.new(1, Color3.fromHex("FF4F8B")),
	}),
}, annonce)
texte("Texte", 26, {
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.fromScale(0, 1),
	ZIndex = 4,
	Text = "Loucas a attrapé un Cerf Galaxie Titan !",
}, annonce, 2)

-- Groupe du bas : carte et bouton Passer (en points mis à l'échelle par Echelle)
local groupe = nouveau("Frame", {
	Name = "Groupe",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -14),
	Size = UDim2.fromOffset(290, 118),
	BackgroundTransparency = 1,
	ZIndex = 2,
}, gui)
nouveau("UIScale", { Name = "Echelle" }, groupe)

local carte = nouveau("Frame", {
	Name = "Carte",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = FOND,
	ZIndex = 2,
}, groupe)
coins(carte, 14)
contour(carte, BORD, 3)
local lisere = nouveau("Frame", {
	Name = "Lisere",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, -6, 1, -6),
	BackgroundTransparency = 1,
	ZIndex = 2,
}, carte)
coins(lisere, 11)
contour(lisere, BORD_CLAIR, 2)
nouveau("UIScale", { Name = "Pop" }, carte)

local contenu = nouveau("Frame", {
	Name = "Contenu",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 3,
}, carte)
nouveau("UIListLayout", {
	FillDirection = Enum.FillDirection.Vertical,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 2),
}, contenu)

local rarete = pastille("Rarete", Color3.fromHex("9AA4B2"), 13, { LayoutOrder = 1, ZIndex = 3 }, contenu)
coins(rarete)
rarete.Texte.Text = "Commun"

texte("Nom", 30, {
	Size = UDim2.new(1, -20, 0, 32),
	TextScaled = true,
	LayoutOrder = 2,
	ZIndex = 3,
	Text = "Cochon",
}, contenu, 2)

local badges = nouveau("Frame", {
	Name = "Badges",
	Size = UDim2.new(1, 0, 0, 20),
	BackgroundTransparency = 1,
	LayoutOrder = 3,
	ZIndex = 3,
}, contenu)
nouveau("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 6),
}, badges)
local mutation = pastille("Mutation", OR, 12, { LayoutOrder = 1, ZIndex = 3 }, badges)
mutation.Texte.Text = "Doré ×1,5"
local taille = pastille("Taille", BORD_CLAIR, 12, { LayoutOrder = 2, ZIndex = 3 }, badges)
taille.Texte.Text = "Grand ×1,5"
taille.Texte.TextColor3 = BLANC

texte("Revenu", 20, {
	Size = UDim2.new(1, 0, 0, 24),
	TextColor3 = VERT,
	LayoutOrder = 4,
	ZIndex = 3,
	Text = "$1,5/s",
}, contenu, 1.5)

-- « Nouveau ! » penché, en haut à droite de la carte
local nouveauBadge = pastille("Nouveau", OR, 15, {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(1, -6, 0, 0),
	Rotation = 10,
	ZIndex = 5,
}, carte)
nouveauBadge.Texte.Text = "Nouveau !"
nouveauBadge.Texte.ZIndex = 5

-- Bouton « Passer » à droite de la carte (seulement pour un animal déjà dans l'index)
local passer = nouveau("TextButton", {
	Name = "Passer",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(1, 12, 1, 0),
	Size = UDim2.fromOffset(92, 38),
	BackgroundColor3 = Color3.fromHex("FF5A9E"),
	AutoButtonColor = false,
	FontFace = POLICE,
	Text = "",
	Visible = false,
	ZIndex = 3,
}, groupe)
coins(passer, 10)
contour(passer, BORD, 3)
nouveau("UIGradient", {
	Rotation = 90,
	Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(205, 205, 205)),
}, passer)
texte("Texte", 18, { Size = UDim2.fromScale(1, 1), Text = "Passer ›", ZIndex = 4 }, passer, 2)

return "EcranRevelation construit"
