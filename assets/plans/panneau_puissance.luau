-- Panneau de réglage de la puissance (2026-12-03, P1) : construit le ScreenGui PanneauPuissance dans StarterGui.
-- À lancer dans Studio par le MCP (execute_luau, mode Edit) ; remplace l'écran s'il existe.
-- Cadre du HUD principal (hud_principal.luau) ; barre reprise de la jauge du mode saut (contrôleur JaugeSaut) :
-- pilule au dégradé rouge → vert, contour noir, traits noirs, curseur blanc. S'ouvre par le bouton Regler du HUD,
-- juste au-dessus des valeurs en bas à gauche. Contrôleur PanneauPuissance.
local StarterGui = game:GetService("StarterGui")

local FOND = Color3.fromHex("2C2F36")
local BORD = Color3.fromHex("111111")
local BORD_CLAIR = Color3.fromHex("4A4F59")
local BLANC = Color3.new(1, 1, 1)
local OR = Color3.fromHex("FFC83D")
local ROUGE = Color3.fromHex("FF5A5F")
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

local function texte(classe: string, nom: string, couleur: Color3, taille: number, props: { [string]: any }, parent)
	local t = nouveau(classe, {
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
	nouveau("UIStroke", { Color = BORD, Thickness = 2.5 }, t)
	return t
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

-- Groupe de hauteur nulle posé comme Valeurs du HUD : le cadre est placé au-dessus, en points mis à l'échelle
local groupe = nouveau("Frame", {
	Name = "Groupe",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 10, 1, -6),
	Size = UDim2.fromOffset(290, 0),
	BackgroundTransparency = 1,
}, gui)
nouveau("UIScale", { Name = "Echelle" }, groupe)

local cadre = nouveau("Frame", {
	Name = "Cadre",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.fromOffset(0, -90),
	Size = UDim2.fromOffset(290, 124),
	BackgroundColor3 = FOND,
	Active = true,
}, groupe)
coins(cadre, UDim.new(0, 14))
contour(cadre, BORD, 3)
local lisere = nouveau("Frame", {
	Name = "Lisere",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, -5, 1, -5),
	BackgroundTransparency = 1,
}, cadre)
coins(lisere, UDim.new(0, 12))
contour(lisere, BORD_CLAIR, 2)

texte("TextLabel", "Titre", BLANC, 20, {
	Position = UDim2.fromOffset(12, 6),
	Size = UDim2.fromOffset(230, 26),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Puissance de saut",
}, cadre)
texte("TextLabel", "Valeur", ROUGE, 24, {
	Position = UDim2.fromOffset(12, 30),
	Size = UDim2.fromOffset(266, 28),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "20 / 20",
}, cadre)

-- Bouton plein à contour noir, texte à contour sombre (deux UIStroke : un par objet)
local function bouton(nom: string, couleur: Color3, props: { [string]: any }, libelle: string, taille: number)
	local b = nouveau("ImageButton", { Name = nom, BackgroundColor3 = couleur }, cadre)
	for k, v in props do
		b[k] = v
	end
	coins(b, UDim.new(0, 8))
	contour(b, BORD, 2.5)
	texte("TextLabel", "Texte", BLANC, taille, { Size = UDim2.fromScale(1, 1), Text = libelle }, b)
	return b
end

-- Croix rouge, à cheval sur le coin comme les fenêtres
bouton("Fermer", Color3.fromHex("E5484D"), {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(1, -6, 0, 6),
	Size = UDim2.fromOffset(30, 30),
	ZIndex = 3,
}, "X", 20)

-- Barre : pilule au dégradé de la jauge, du rouge (minimum) au vert (maximum)
local barre = nouveau("Frame", {
	Name = "Barre",
	Position = UDim2.fromOffset(16, 66),
	Size = UDim2.fromOffset(196, 22),
	BackgroundColor3 = BLANC,
	Active = true,
}, cadre)
coins(barre, UDim.new(1, 0))
contour(barre, BORD, 3)
nouveau("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(235, 60, 60)),
		ColorSequenceKeypoint.new(0.25, Color3.fromRGB(250, 150, 60)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(240, 230, 80)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(90, 230, 90)),
	}),
}, barre)
for i = 1, 4 do
	nouveau("Frame", {
		Name = "Trait",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(i / 5, 0),
		Size = UDim2.new(0, 3, 1, 0),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
	}, barre)
end
local curseur = nouveau("Frame", {
	Name = "Curseur",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(1, 0.5),
	Size = UDim2.fromOffset(14, 34),
	BackgroundColor3 = BLANC,
	ZIndex = 2,
}, barre)
coins(curseur, UDim.new(1, 0))
contour(curseur, BORD, 3)

bouton("Max", Color3.fromHex("3DCB6C"), {
	Position = UDim2.fromOffset(224, 62),
	Size = UDim2.fromOffset(54, 30),
}, "MAX", 18)

texte("TextLabel", "Arrivee", OR, 17, {
	Position = UDim2.fromOffset(12, 94),
	Size = UDim2.fromOffset(266, 24),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Atterrissage : zone 1-1",
}, cadre)

return "PanneauPuissance construit"
