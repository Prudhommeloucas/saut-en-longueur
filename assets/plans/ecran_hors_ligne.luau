-- Écran du retour, style de la maquette « 11 · Hors ligne » de la planche Jackpot (T-502, 2026-12-16, P3 ; d'abord
-- P1, T-305, 2026-12-09). Construit le ScreenGui EcranHorsLigne dans StarterGui ; remplace l'écran s'il existe.
-- À lancer dans Studio par le MCP (execute_luau, mode Edit) : se sert du module Style du client.
-- Voile sombre, pluie de pièces d'or (Pluie), rayons dorés qui tournent derrière la fenêtre (Rayons), fenêtre de 360
-- au bandeau bleu « BON RETOUR ! » : durée de l'absence (la durée en blanc), encadré « TES ANIMAUX ONT RAPPORTÉ »
-- avec l'icône d'argent et le montant vert qui bat, plafond en or (caché si l'absence n'a pas été coupée), gros
-- bouton vert « SUPER ! » qui luit. Rempli et animé par le contrôleur HorsLigne.
local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")

local Style = require(StarterPlayer.StarterPlayerScripts.Client.Style)
local nouveau, coins, contour, texte = Style.nouveau, Style.coins, Style.contour, Style.texte
local BLANC, ENCRE = Style.BLANC, Style.ENCRE

local ICONE_ARGENT = "rbxassetid://136840655316678"
local TAILLE = Vector2.new(360, 272)
local PIECES = 8 -- pièces qui tombent en même temps
local RAYONS = 7 -- barres de lumière (deux rayons chacune)

local function habille(o: Instance)
	nouveau("Folder", { Name = "Reflet" }, o)
	nouveau("Folder", { Name = "Teinte" }, o)
end

local ancien = StarterGui:FindFirstChild("EcranHorsLigne")
if ancien then
	ancien:Destroy()
end
local gui = nouveau("ScreenGui", {
	Name = "EcranHorsLigne",
	Enabled = false,
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 3,
}, StarterGui)

local voile = nouveau("Frame", {
	Name = "Voile",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = ENCRE,
	BackgroundTransparency = 0.45,
	BorderSizePixel = 0,
	ZIndex = 0,
}, gui)
voile.Active = false

-- Pluie de pièces : posées en haut, le contrôleur les fait tomber en tournant
local pluie = nouveau("Frame", {
	Name = "Pluie",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 0,
}, gui)
for i = 1, PIECES do
	local p = nouveau("Frame", {
		Name = "Piece",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new((i - 0.5) / PIECES, 0, 0, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = BLANC,
		ZIndex = 0,
	}, pluie)
	coins(p, 14)
	contour(p, ENCRE, 2)
	habille(p)
	nouveau("UIGradient", {
		Rotation = 50,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("FFF3B0")),
			ColorSequenceKeypoint.new(0.55, Color3.fromHex("FFC21A")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("E59A00")),
		}),
	}, p)
end

local f = Style.fenetre(gui, TAILLE, "bleu", "Bon retour !")
local cadre = f.fenetre
nouveau("Folder", { Name = "Teinte" }, cadre)
nouveau("Folder", { Name = "Bord" }, cadre)
f.titre.Size = UDim2.new(1, -80, 1, -10)

-- Rayons dorés derrière la fenêtre : un CanvasGroup qui tourne (le contrôleur le fait tourner)
local rayons = nouveau("CanvasGroup", {
	Name = "Rayons",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(560, 560),
	BackgroundTransparency = 1,
	ZIndex = 0,
}, f.groupe)
cadre.ZIndex = 1
for i = 0, RAYONS - 1 do
	local r = nouveau("Frame", {
		Name = "Rayon",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 0, 0, 34),
		Rotation = i * 180 / RAYONS,
		BackgroundColor3 = Color3.fromHex("FFE27A"),
		BorderSizePixel = 0,
	}, rayons)
	nouveau("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.22, 0.85),
			NumberSequenceKeypoint.new(0.5, 0.35),
			NumberSequenceKeypoint.new(0.78, 0.85),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, r)
end

-- Corps : absence, encadré du gain, bouton
local y = 53 + 14
local absence = texte("Absence", Style.GRIS_TEXTE, 14, {
	Position = UDim2.fromOffset(0, y),
	Size = UDim2.new(1, 0, 0, 18),
	FontFace = Style.POLICE_TEXTE,
	RichText = true,
	Text = 'Tu étais absent <font color="#FFFFFF">2 h 05</font>',
	ZIndex = 3,
}, cadre)
absence.UIStroke.Enabled = false

y += 18 + 10
local gain = nouveau("Frame", {
	Name = "Gain",
	Position = UDim2.fromOffset(16, y),
	Size = UDim2.new(1, -32, 0, 105),
	BackgroundColor3 = ENCRE,
	BackgroundTransparency = 0.45,
	ZIndex = 2,
}, cadre)
coins(gain, 12)
habille(gain)
texte("Titre", Style.GRIS_TEXTE, 11, {
	Position = UDim2.fromOffset(0, 10),
	Size = UDim2.new(1, 0, 0, 14),
	Text = "TES ANIMAUX ONT RAPPORTÉ",
	ZIndex = 3,
}, gain).UIStroke.Enabled =
	false
-- Icône et montant centrés ensemble ; le montant bat (UIScale « Battement » sur son cadre)
local ligne = nouveau("Frame", {
	Name = "Ligne",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 28),
	Size = UDim2.fromOffset(0, 49),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundTransparency = 1,
	ZIndex = 3,
}, gain)
nouveau("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, ligne)
nouveau("ImageLabel", {
	Name = "Icone",
	LayoutOrder = 1,
	Size = UDim2.fromOffset(49, 49),
	BackgroundTransparency = 1,
	Image = ICONE_ARGENT,
	ZIndex = 3,
}, ligne)
local bat = nouveau("Frame", {
	Name = "Bat",
	LayoutOrder = 2,
	Size = UDim2.fromOffset(0, 49),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundTransparency = 1,
	ZIndex = 3,
}, ligne)
nouveau("UIScale", { Name = "Battement" }, bat)
texte("Montant", Style.ARGENT, 38, {
	Size = UDim2.fromOffset(0, 49),
	AutomaticSize = Enum.AutomaticSize.X,
	Text = "+$0",
	ZIndex = 3,
}, bat)
texte("Plafond", Style.OR, 11, {
	Position = UDim2.fromOffset(0, 81),
	Size = UDim2.new(1, 0, 0, 14),
	FontFace = Style.POLICE_TEXTE,
	Text = "Gains limités à 2 h d'absence",
	ZIndex = 3,
}, gain).UIStroke.Enabled =
	false

y += 105 + 10
local recuperer, _, libelle = Style.bouton("Recuperer", "vert", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, y),
	Size = UDim2.new(0.7, 0, 0, 46),
	ZIndex = 3,
}, 20, cadre)
libelle.Text = "SUPER !"
libelle.ZIndex = 5
recuperer:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 12)
recuperer:FindFirstChildOfClass("UIStroke").Thickness = 3

return "EcranHorsLigne construit (maquette 11 de la planche Jackpot)"
