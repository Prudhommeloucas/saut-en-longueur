-- Panneau de réglage de la puissance, style de la maquette « 5 · Puissance » de la planche Jackpot (T-502,
-- 2026-12-16, P3 ; d'abord P1, 2026-12-03). Construit le ScreenGui PanneauPuissance dans StarterGui ; remplace
-- l'écran s'il existe. À lancer dans Studio par le MCP (execute_luau, mode Edit) : se sert du module Style du client.
-- Fenêtre de 330 en bas à gauche, juste au-dessus des valeurs du HUD, bandeau rose « PUISSANCE DE SAUT » et croix ;
-- valeur choisie en rose et maximum en blanc, bouton vert « MAX » ; barre épaisse au dégradé rouge → jaune → vert
-- avec son reflet et un curseur blanc lumineux ; encadré « Atterrissage dans : » et pastille de la sous-zone.
-- S'ouvre par le bouton Regler du HUD. Contrôleur PanneauPuissance.
local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")

local Style = require(StarterPlayer.StarterPlayerScripts.Client.Style)
local nouveau, coins, contour, texte = Style.nouveau, Style.coins, Style.contour, Style.texte
local BLANC, ENCRE = Style.BLANC, Style.ENCRE

local TAILLE = Vector2.new(330, 190)

local function habille(o: Instance)
	nouveau("Folder", { Name = "Reflet" }, o)
	nouveau("Folder", { Name = "Teinte" }, o)
end

local ancien = StarterGui:FindFirstChild("PanneauPuissance")
if ancien then
	ancien:Destroy()
end
local gui = nouveau("ScreenGui", {
	Name = "PanneauPuissance",
	Enabled = false,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 1,
}, StarterGui)

local f = Style.fenetre(gui, TAILLE, "rose", "Puissance de saut")
-- Posée en bas à gauche, au-dessus des valeurs du HUD (en points mis à l'échelle)
f.groupe.AnchorPoint = Vector2.new(0, 1)
f.groupe.Position = UDim2.new(0, 14, 1, -142)
local cadre = f.fenetre
nouveau("Folder", { Name = "Teinte" }, cadre)
nouveau("Folder", { Name = "Bord" }, cadre)
f.titre.TextSize = 20
f.titre.Size = UDim2.new(1, -80, 1, -10)

local y = 53 + 12
-- Valeur choisie (rose) / maximum (blanc), en texte riche
texte("Valeur", Color3.fromHex("FF5A7A"), 30, {
	Position = UDim2.fromOffset(14, y),
	Size = UDim2.new(1, -110, 0, 32),
	TextXAlignment = Enum.TextXAlignment.Left,
	RichText = true,
	Text = '40 <font size="20" color="#FFFFFF">/ 59</font>',
	ZIndex = 3,
}, cadre)
local max, _, libelleMax = Style.bouton("Max", "vert", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -14, 0, y + 2),
	Size = UDim2.fromOffset(64, 28),
	ZIndex = 3,
}, 16, cadre)
libelleMax.Text = "MAX"
libelleMax.ZIndex = 5
max:FindFirstChildOfClass("UIStroke").Thickness = 2

-- Barre : pilule épaisse au dégradé rouge → jaune → vert, reflet en haut, curseur blanc lumineux
y += 32 + 14
local barre = nouveau("Frame", {
	Name = "Barre",
	Position = UDim2.fromOffset(14, y),
	Size = UDim2.new(1, -28, 0, 30),
	BackgroundColor3 = BLANC,
	Active = true,
	ZIndex = 3,
}, cadre)
coins(barre, 15)
contour(barre, ENCRE, 3)
habille(barre)
nouveau("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("FF3B5C")),
		ColorSequenceKeypoint.new(0.5, Color3.fromHex("FFE24A")),
		ColorSequenceKeypoint.new(1, Color3.fromHex("5EF08E")),
	}),
}, barre)
local brillant = nouveau("Frame", {
	Name = "Brillant",
	Position = UDim2.fromOffset(4, 2),
	Size = UDim2.new(1, -8, 0.4, 0),
	BackgroundColor3 = BLANC,
	BackgroundTransparency = 0.55,
	BorderSizePixel = 0,
	ZIndex = 4,
}, barre)
coins(brillant, 10)
local curseur = nouveau("Frame", {
	Name = "Curseur",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.66, 0.5),
	Size = UDim2.fromOffset(22, 42),
	BackgroundColor3 = BLANC,
	ZIndex = 6,
}, barre)
coins(curseur, 9)
contour(curseur, ENCRE, 3)
habille(curseur)
nouveau("UIGradient", { Rotation = 90, Color = ColorSequence.new(BLANC, Color3.fromHex("DDE3F0")) }, curseur)
-- Lueur blanche autour du curseur (box-shadow de la planche)
local lueur = nouveau("Frame", {
	Name = "Lueur",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, 10, 1, 10),
	BackgroundTransparency = 1,
	ZIndex = 5,
}, curseur)
coins(lueur, 13)
nouveau("UIStroke", { Color = BLANC, Thickness = 5, Transparency = 0.55 }, lueur)

-- Encadré : « Atterrissage dans : » et pastille de la sous-zone
y += 30 + 14
local arrivee = nouveau("Frame", {
	Name = "Arrivee",
	Position = UDim2.fromOffset(14, y),
	Size = UDim2.new(1, -28, 0, 32),
	BackgroundColor3 = ENCRE,
	BackgroundTransparency = 0.45,
	ZIndex = 3,
}, cadre)
coins(arrivee, 10)
habille(arrivee)
local contenu = nouveau("Frame", {
	Name = "Contenu",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(0, 22),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundTransparency = 1,
	ZIndex = 3,
}, arrivee)
nouveau("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 8),
}, contenu)
texte("Texte", Style.GRIS_TEXTE, 12, {
	LayoutOrder = 1,
	Size = UDim2.fromOffset(0, 22),
	AutomaticSize = Enum.AutomaticSize.X,
	FontFace = Style.POLICE_TEXTE,
	Text = "Atterrissage dans :",
	ZIndex = 4,
}, contenu).UIStroke.Enabled =
	false
local zone = nouveau("TextLabel", {
	Name = "Zone",
	LayoutOrder = 2,
	Size = UDim2.fromOffset(0, 20),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = ENCRE,
	FontFace = Style.POLICE,
	TextColor3 = Color3.fromHex("2EC4B6"),
	TextSize = 14,
	Text = "DÉSERT 2",
	ZIndex = 4,
}, contenu)
coins(zone, 7)
habille(zone)
nouveau("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, zone)

return "PanneauPuissance construit (maquette 5 de la planche Jackpot)"
