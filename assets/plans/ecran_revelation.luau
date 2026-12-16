-- Écran de la révélation de la capture, style de la maquette « 12 · Révélation » de la planche Jackpot (T-502,
-- 2026-12-16, P3 ; d'abord P2, T-404, 2026-12-05). Construit le ScreenGui EcranRevelation dans StarterGui ;
-- remplace l'écran s'il existe. À lancer dans Studio par le MCP (execute_luau, mode Edit) : se sert du module Style.
-- Mêmes noms qu'avant (le contrôleur Revelation, cinématique 3D, les remplit) : grand titre en haut (compteur
-- « 1 sur N » puis nom de la mutation, police Jackpot au contour épais), bannière d'annonce, bords assombris,
-- carte en bas au centre (bleu nuit, liseré et lueur de la rareté, pastille de rareté, nom, mutation et taille,
-- revenu vert, « NOUVEAU ! » rose penché qui bat) et bouton gris « PASSER » à droite de la carte.
local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")

local Style = require(StarterPlayer.StarterPlayerScripts.Client.Style)
local nouveau, coins, contour, texte = Style.nouveau, Style.coins, Style.contour, Style.texte
local BLANC, ENCRE = Style.BLANC, Style.ENCRE
local ROSE = Color3.fromHex("FF4F8B")

local function habille(o: Instance)
	nouveau("Folder", { Name = "Reflet" }, o)
	nouveau("Folder", { Name = "Teinte" }, o)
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
for _, b in
	{
		{ "Haut", UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.45), 90 },
		{ "Bas", UDim2.fromScale(0, 0.55), UDim2.fromScale(1, 0.45), -90 },
		{ "Gauche", UDim2.fromScale(0, 0), UDim2.fromScale(0.4, 1), 0 },
		{ "Droite", UDim2.fromScale(0.6, 0), UDim2.fromScale(0.4, 1), 180 },
	}
do
	local f = nouveau("Frame", {
		Name = b[1],
		Position = b[2],
		Size = b[3],
		BackgroundColor3 = Color3.fromHex("07122B"),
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

-- Grand titre en haut : compteur puis nom de la mutation (le contrôleur le colore)
local titre = nouveau("TextLabel", {
	Name = "Titre",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.3),
	Size = UDim2.fromScale(0.9, 0.16),
	BackgroundTransparency = 1,
	FontFace = Style.POLICE,
	TextScaled = true,
	TextColor3 = Color3.fromHex("FF9A4D"),
	Visible = false,
	ZIndex = 3,
	Text = "FLAMME !",
}, gui)
nouveau("UIStroke", { Name = "Trait", Color = ENCRE, Thickness = 5, LineJoinMode = Enum.LineJoinMode.Round }, titre)
nouveau("UITextSizeConstraint", { MaxTextSize = 110 }, titre)
nouveau("UIScale", { Name = "Echelle" }, titre)

-- Bannière d'annonce en haut (grande ampleur)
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
coins(annonce, 14)
contour(annonce, ENCRE, 3)
habille(annonce)
nouveau("UIPadding", { PaddingLeft = UDim.new(0, 24), PaddingRight = UDim.new(0, 24) }, annonce)
nouveau("UIGradient", {
	Name = "Degrade",
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("3FE0FF")),
		ColorSequenceKeypoint.new(0.5, Color3.fromHex("9B5CFF")),
		ColorSequenceKeypoint.new(1, ROSE),
	}),
}, annonce)
texte("Texte", BLANC, 24, {
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.fromScale(0, 1),
	ZIndex = 4,
	Text = "Loucas a attrapé un Cerf Galaxie Titan !",
}, annonce)

-- Groupe du bas : carte et bouton Passer (en points mis à l'échelle par Echelle)
local groupe = nouveau("Frame", {
	Name = "Groupe",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -14),
	Size = UDim2.fromOffset(330, 124),
	BackgroundTransparency = 1,
	ZIndex = 2,
}, gui)
nouveau("UIScale", { Name = "Echelle" }, groupe)

local carte = nouveau("Frame", {
	Name = "Carte",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = BLANC,
	Visible = false,
	ZIndex = 2,
}, groupe)
coins(carte, 16)
contour(carte, ENCRE, 3)
habille(carte)
Style.degrade(carte, { Style.NUIT_HAUT, Style.NUIT_BAS })
-- liseré et lueur de la rareté
local lisere = nouveau("Frame", {
	Name = "Lisere",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, -6, 1, -6),
	BackgroundTransparency = 1,
	ZIndex = 2,
}, carte)
coins(lisere, 13)
nouveau("UIStroke", { Color = ROSE, Thickness = 3 }, lisere)
local lueur = nouveau("Frame", {
	Name = "Lueur",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, 14, 1, 14),
	BackgroundTransparency = 1,
	ZIndex = 1,
}, carte)
coins(lueur, 22)
nouveau("UIStroke", { Color = ROSE, Thickness = 8, Transparency = 0.6 }, lueur)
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
	Padding = UDim.new(0, 3),
}, contenu)

-- Pastille : cadre arrondi à contour sombre, avec un texte centré « Texte »
local function pastille(nom: string, couleur: Color3, taille: number, props: { [string]: any }, parent: Instance)
	local p = nouveau("Frame", {
		Name = nom,
		BackgroundColor3 = couleur,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, taille + 6),
	}, parent)
	for k, v in props do
		p[k] = v
	end
	coins(p, 8)
	contour(p, ENCRE, 2)
	habille(p)
	nouveau("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, p)
	local t = texte("Texte", ENCRE, taille, {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromScale(0, 1),
		Text = nom,
		ZIndex = (props.ZIndex or 3) + 1,
	}, p)
	t.UIStroke.Enabled = false
	return p
end
pastille("Rarete", ROSE, 11, { LayoutOrder = 1, ZIndex = 3 }, contenu).Texte.Text = "MYTHIQUE"
texte("Nom", BLANC, 28, {
	Size = UDim2.new(1, -20, 0, 30),
	TextScaled = true,
	LayoutOrder = 2,
	ZIndex = 3,
	Text = "PHÉNIX",
}, contenu)
local badges = nouveau("Frame", {
	Name = "Badges",
	Size = UDim2.new(1, 0, 0, 16),
	BackgroundTransparency = 1,
	LayoutOrder = 3,
	ZIndex = 3,
}, contenu)
nouveau("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 8),
}, badges)
-- Mutation et taille : texte coloré sans fond (le contrôleur peut colorer le fond s'il le veut)
for i, b in { { "Mutation", "FF9A4D", "FLAMME × 5" }, { "Taille", "7CE0FF", "ÉNORME × 2,5" } } do
	local p = pastille(b[1], ENCRE, 12, { LayoutOrder = i, ZIndex = 3, BackgroundTransparency = 1 }, badges)
	p.UIStroke.Enabled = false
	p.Texte.TextColor3 = Color3.fromHex(b[2])
	p.Texte.Text = b[3]
end
texte("Revenu", Style.ARGENT, 20, {
	Size = UDim2.new(1, 0, 0, 22),
	LayoutOrder = 4,
	ZIndex = 3,
	Text = "$9,1 K/s",
}, contenu)

-- « NOUVEAU ! » rose penché en haut à droite de la carte (bat : UIScale « Battement »)
local nouveauBadge = pastille("Nouveau", ROSE, 13, {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(1, -4, 0, 0),
	Rotation = 12,
	ZIndex = 5,
}, carte)
nouveauBadge.Texte.Text = "NOUVEAU !"
nouveauBadge.Texte.TextColor3 = BLANC
nouveauBadge.Texte.UIStroke.Enabled = true
Style.degrade(nouveauBadge, Style.COULEURS.rose)
nouveauBadge.BackgroundColor3 = BLANC
nouveau("UIScale", { Name = "Battement" }, nouveauBadge)

-- Bouton gris « PASSER » à droite de la carte (seulement pour un animal déjà dans l'index)
local passer, _, libelle = Style.bouton("Passer", "gris", {
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(1, 12, 1, -6),
	Size = UDim2.fromOffset(96, 36),
	Visible = false,
	ZIndex = 3,
}, 16, groupe)
libelle.Text = "PASSER"
libelle.ZIndex = 5

return "EcranRevelation construit (maquette 12 de la planche Jackpot)"
