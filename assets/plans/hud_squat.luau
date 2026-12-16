-- Barre de progression du squat, style de la maquette « 4 · Squat » de la planche Jackpot (T-502, 2026-12-16, P3 ;
-- d'abord P1, T-302, 2026-12-04). Construit le ScreenGui HudSquat dans StarterGui ; remplace l'écran s'il existe.
-- À lancer dans Studio par le MCP (execute_luau, mode Edit) : se sert du module Style du client.
-- Longue pilule bleu nuit en bas au centre, contour sombre et liseré doré, remplissage bleu avec reflet, « NIVEAU N »
-- à gauche, « sueur / sueur du niveau » à droite ; bouton rose « ARRÊTER » au-dessus. Mêmes noms qu'avant :
-- affichée pendant les squats, à la place de la barre du sac à dos (contrôleur HudSquat).
local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")

local Style = require(StarterPlayer.StarterPlayerScripts.Client.Style)
local nouveau, texte = Style.nouveau, Style.texte
local BLANC, ENCRE = Style.BLANC, Style.ENCRE

local function pilule(parent: Instance)
	nouveau("UICorner", { CornerRadius = UDim.new(1, 0) }, parent)
end

local function habille(o: Instance)
	nouveau("Folder", { Name = "Reflet" }, o)
	nouveau("Folder", { Name = "Teinte" }, o)
end

local ancien = StarterGui:FindFirstChild("HudSquat")
if ancien then
	ancien:Destroy()
end
local gui = nouveau("ScreenGui", {
	Name = "HudSquat",
	Enabled = false,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 1,
}, StarterGui)

-- Groupe en bas au centre, à la place de la barre du sac à dos (en points mis à l'échelle par Echelle)
local groupe = nouveau("Frame", {
	Name = "Groupe",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -14),
	Size = UDim2.fromOffset(440, 32),
	BackgroundTransparency = 1,
}, gui)
nouveau("UIScale", { Name = "Echelle" }, groupe)

local barre = nouveau("Frame", {
	Name = "Barre",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromHex("0B1638"),
	ZIndex = 1,
}, groupe)
pilule(barre)
nouveau("UIStroke", { Color = ENCRE, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, barre)
habille(barre)
local lisere = nouveau("Frame", {
	Name = "Lisere",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, -4, 1, -4),
	BackgroundTransparency = 1,
	ZIndex = 4,
}, barre)
pilule(lisere)
nouveau("UIStroke", { Color = Style.OR, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, lisere)

-- Piste du remplissage ; le remplissage en prend la part Sueur / sueur du niveau (Size.X)
local piste = nouveau("Frame", {
	Name = "Piste",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, -6, 1, -6),
	BackgroundTransparency = 1,
	ZIndex = 2,
}, barre)
local rempli = nouveau("Frame", {
	Name = "Remplissage",
	Size = UDim2.fromScale(0.65, 1),
	BackgroundColor3 = BLANC,
	BorderSizePixel = 0,
	ZIndex = 2,
}, piste)
pilule(rempli)
habille(rempli)
nouveau("UIGradient", {
	Rotation = 90,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("7CD8FF")),
		ColorSequenceKeypoint.new(0.6, Color3.fromHex("2E7CF6")),
		ColorSequenceKeypoint.new(1, Color3.fromHex("1A55C2")),
	}),
}, rempli)
local brillance = nouveau("Frame", {
	Name = "Brillance",
	Position = UDim2.fromOffset(3, 2),
	Size = UDim2.new(1, -6, 0.4, 0),
	BackgroundColor3 = BLANC,
	BackgroundTransparency = 0.6,
	BorderSizePixel = 0,
	ZIndex = 3,
}, rempli)
pilule(brillance)

texte("Niveau", BLANC, 16, {
	Position = UDim2.fromOffset(14, 0),
	Size = UDim2.new(0.6, 0, 1, 0),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "NIVEAU 1",
	ZIndex = 5,
}, barre)
texte("Sueur", BLANC, 15, {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -14, 0, 0),
	Size = UDim2.new(0.4, 0, 1, 0),
	TextXAlignment = Enum.TextXAlignment.Right,
	Text = "0 / 6",
	ZIndex = 5,
}, barre)

-- Bouton rose « ARRÊTER » au-dessus de la barre, au centre
local arreter, _, libelle = Style.bouton("Arreter", "rose", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 0, -10),
	Size = UDim2.fromOffset(150, 40),
	ZIndex = 5,
}, 20, groupe)
libelle.Text = "ARRÊTER"
libelle.ZIndex = 7
arreter:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 12)
arreter:FindFirstChildOfClass("UIStroke").Thickness = 3

return "HudSquat construit (maquette 4 de la planche Jackpot)"
