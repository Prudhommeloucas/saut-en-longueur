-- Barre de progression du squat (T-302, 2026-12-04, P1) : construit le ScreenGui HudSquat dans StarterGui.
-- À lancer dans Studio par le MCP (execute_luau, mode Edit) ; remplace l'écran s'il existe.
-- Forme d'après la capture 172813 : longue pilule en bas au centre, contour noir épais, remplissage bleu, « Niveau N »
-- à gauche sur le remplissage, « sueur / sueur du niveau » à droite. Couleurs et police du HUD (hud_principal.luau,
-- panneau_puissance.luau). Affichée pendant les squats, à la place de la barre du sac à dos (contrôleur HudSquat).
local StarterGui = game:GetService("StarterGui")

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

local function pilule(parent: Instance)
	nouveau("UICorner", { CornerRadius = UDim.new(1, 0) }, parent)
end

local function texte(nom: string, taille: number, props: { [string]: any }, parent: Instance)
	local t = nouveau("TextLabel", {
		Name = nom,
		BackgroundTransparency = 1,
		FontFace = POLICE,
		TextColor3 = BLANC,
		TextSize = taille,
		ZIndex = 4,
		Text = "",
	}, parent)
	for k, v in props do
		t[k] = v
	end
	nouveau("UIStroke", { Color = BORD, Thickness = 2.5 }, t)
	return t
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
	Position = UDim2.new(0.5, 0, 1, -8),
	Size = UDim2.fromOffset(430, 38),
	BackgroundTransparency = 1,
}, gui)
nouveau("UIScale", { Name = "Echelle" }, groupe)

local barre = nouveau("Frame", {
	Name = "Barre",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = FOND,
	ZIndex = 1,
}, groupe)
pilule(barre)
nouveau("UIStroke", { Color = BORD, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, barre)
local lisere = nouveau("Frame", {
	Name = "Lisere",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, -5, 1, -5),
	BackgroundTransparency = 1,
	ZIndex = 1,
}, barre)
pilule(lisere)
nouveau("UIStroke", { Color = BORD_CLAIR, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, lisere)

-- Piste du remplissage, en retrait du bord ; le remplissage en prend la part Sueur / sueur du niveau (Size.X)
local piste = nouveau("Frame", {
	Name = "Piste",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, -10, 1, -10),
	BackgroundTransparency = 1,
	ZIndex = 2,
}, barre)
local rempli = nouveau("Frame", {
	Name = "Remplissage",
	Size = UDim2.fromScale(0.6, 1),
	BackgroundColor3 = BLANC,
	BorderSizePixel = 0,
	ZIndex = 2,
}, piste)
pilule(rempli)
nouveau("UIStroke", { Color = Color3.fromHex("0B4FA8"), Thickness = 1.5 }, rempli)
nouveau("UIGradient", {
	Rotation = 90,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("7CEBFF")),
		ColorSequenceKeypoint.new(0.5, Color3.fromHex("27B4FF")),
		ColorSequenceKeypoint.new(1, Color3.fromHex("1677F0")),
	}),
}, rempli)
-- Reflet en haut du remplissage
local brillance = nouveau("Frame", {
	Name = "Brillance",
	Position = UDim2.new(0, 6, 0, 3),
	Size = UDim2.new(1, -12, 0.3, 0),
	BackgroundColor3 = BLANC,
	BackgroundTransparency = 0.6,
	BorderSizePixel = 0,
	ZIndex = 3,
}, rempli)
pilule(brillance)

texte("Niveau", 22, {
	Position = UDim2.fromOffset(16, 0),
	Size = UDim2.new(0.6, 0, 1, 0),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Niveau 1",
}, barre)
texte("Sueur", 20, {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -16, 0, 0),
	Size = UDim2.new(0.4, 0, 1, 0),
	TextXAlignment = Enum.TextXAlignment.Right,
	Text = "0 / 6",
}, barre)

-- Bouton « ARRÊTER » au-dessus de la barre, au centre (capture 172813) : rose vif, contour noir, grosses lettres
local arreter = nouveau("ImageButton", {
	Name = "Arreter",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 0, -10),
	Size = UDim2.fromOffset(150, 40),
	BackgroundColor3 = Color3.fromHex("FF2E8A"),
	AutoButtonColor = false,
	ZIndex = 5,
}, groupe)
nouveau("UICorner", { CornerRadius = UDim.new(0, 12) }, arreter)
nouveau("UIStroke", { Color = BORD, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, arreter)
nouveau("UIGradient", {
	Rotation = 90,
	Color = ColorSequence.new(Color3.fromHex("FFFFFF"), Color3.fromHex("D9D9D9")),
}, arreter)
texte("Texte", 26, { Size = UDim2.fromScale(1, 1), ZIndex = 6, Text = "ARRÊTER" }, arreter)

return "HudSquat construit"
