-- HUD principal (2026-12-03, P1) : construit les ScreenGui HudPrincipal et BarreSacADos dans StarterGui.
-- À lancer dans Studio par le MCP (execute_luau, mode Edit) ; remplace les deux écrans s'ils existent.
-- Disposition d'après la capture inspiration/Capture d'écran 2026-12-01 172346.png, sans la ligne des places de
-- l'enclos ; icônes à nous (registre des images). Tailles en points d'un téléphone en paysage (844 × 390) :
-- le contrôleur HudPrincipal met chaque UIScale « Echelle » à la taille de l'écran (Interface.suivreEchelle).
local StarterGui = game:GetService("StarterGui")

local ICONES = {
	Index = "rbxassetid://91365432894043",
	Boutique = "rbxassetid://108481953996603",
	Animaux = "rbxassetid://74024445208670",
	Puissance = "rbxassetid://126766074706453",
	Regler = "rbxassetid://127376961814172",
	Argent = "rbxassetid://136840655316678",
}

local FOND = Color3.fromHex("2C2F36")
local BORD = Color3.fromHex("111111")
local BORD_CLAIR = Color3.fromHex("4A4F59")
local BLANC = Color3.new(1, 1, 1)
local OR = Color3.fromHex("FFC83D")
local ROUGE = Color3.fromHex("FF5A5F")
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

-- Texte épais à contour sombre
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
	nouveau("UIStroke", { Color = BORD, Thickness = 2.5 }, t)
	return t
end

-- Cadre du HUD : carré sombre, contour noir épais, liseré gris à l'intérieur
local function cadre(classe: string, nom: string, taille: number, rayon: number, parent: Instance)
	local c = nouveau(classe, {
		Name = nom,
		Size = UDim2.fromOffset(taille, taille),
		BackgroundColor3 = FOND,
		AutoButtonColor = if classe == "Frame" then nil else true,
	}, parent)
	coins(c, rayon)
	contour(c, BORD, 3)
	local lisere = nouveau("Frame", {
		Name = "Lisere",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -5, 1, -5),
		BackgroundTransparency = 1,
	}, c)
	coins(lisere, rayon - 2)
	contour(lisere, BORD_CLAIR, 2)
	return c
end

local function ecran(nom: string): ScreenGui
	local ancien = StarterGui:FindFirstChild(nom)
	if ancien then
		ancien:Destroy()
	end
	return nouveau("ScreenGui", {
		Name = nom,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = false,
	}, StarterGui)
end

-- Groupe ancré à un bord, avec son UIScale « Echelle »
local function groupe(nom: string, ancre: Vector2, position: UDim2, taille: Vector2, parent: Instance)
	local g = nouveau("Frame", {
		Name = nom,
		AnchorPoint = ancre,
		Position = position,
		Size = UDim2.fromOffset(taille.X, taille.Y),
		BackgroundTransparency = 1,
	}, parent)
	nouveau("UIScale", { Name = "Echelle" }, g)
	return g
end

-- Grand bouton de menu : icône au centre, nom qui déborde sur le bas
local function boutonMenu(nom: string, libelle: string, couleur: Color3, y: number, parent: Instance)
	local b = cadre("ImageButton", nom, 76, 16, parent)
	b.Position = UDim2.fromOffset(0, y)
	nouveau("ImageLabel", {
		Name = "Icone",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.44),
		Size = UDim2.fromScale(0.78, 0.78),
		BackgroundTransparency = 1,
		Image = ICONES[nom],
	}, b)
	texte("Libelle", couleur, 22, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, 9),
		Size = UDim2.new(1, 30, 0, 24),
		Text = libelle,
	}, b)
	return b
end

-- Ligne de valeur en bas à gauche : icône puis gros nombre coloré
local function ligne(nom: string, couleur: Color3, ordre: number, parent: Instance)
	local l = nouveau("Frame", {
		Name = nom,
		LayoutOrder = ordre,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 36),
		BackgroundTransparency = 1,
	}, parent)
	nouveau("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
	}, l)
	nouveau("ImageLabel", {
		Name = "Icone",
		LayoutOrder = 1,
		Size = UDim2.fromOffset(36, 36),
		BackgroundTransparency = 1,
		Image = ICONES[nom],
	}, l)
	texte("Valeur", couleur, 30, {
		LayoutOrder = 2,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 34),
		Text = "0",
	}, l)
	return l
end

-- ---------- HudPrincipal ----------
local hud = ecran("HudPrincipal")

local gauche = groupe("Gauche", Vector2.new(0, 0.5), UDim2.new(0, 10, 0.45, 0), Vector2.new(76, 186), hud)
boutonMenu("Index", "Index", BLANC, 0, gauche)
boutonMenu("Boutique", "Boutique", OR, 104, gauche)

local droite = groupe("Droite", Vector2.new(1, 0.5), UDim2.new(1, -10, 0.5, 0), Vector2.new(76, 86), hud)
boutonMenu("Animaux", "Animaux", OR, 0, droite)

local valeurs = groupe("Valeurs", Vector2.new(0, 1), UDim2.new(0, 10, 1, -6), Vector2.new(200, 80), hud)
nouveau("UIListLayout", {
	VerticalAlignment = Enum.VerticalAlignment.Bottom,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 4),
}, valeurs)
local puissance = ligne("Puissance", ROUGE, 1, valeurs)
ligne("Argent", VERT, 2, valeurs)

-- Petit bouton rouge du réglage de la puissance
local regler = nouveau("ImageButton", {
	Name = "Regler",
	LayoutOrder = 3,
	Size = UDim2.fromOffset(30, 30),
	BackgroundColor3 = Color3.fromHex("E5484D"),
}, puissance)
coins(regler, 8)
contour(regler, BORD, 2.5)
nouveau("ImageLabel", {
	Name = "Icone",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.8, 0.8),
	BackgroundTransparency = 1,
	Image = ICONES.Regler,
}, regler)

-- ---------- BarreSacADos : dix cases vides (contenu à T-305) ----------
local sac = ecran("BarreSacADos")
local barre = groupe("Barre", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -6), Vector2.new(456, 42), sac)
nouveau("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 4),
}, barre)
for i = 1, 10 do
	local case = cadre("ImageButton", "Case" .. i, 42, 9, barre)
	case.LayoutOrder = i
	texte("Touche", BLANC, 13, {
		Position = UDim2.fromOffset(3, 26),
		Size = UDim2.fromOffset(12, 14),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = tostring(i % 10),
	}, case)
end

return "HudPrincipal et BarreSacADos construits"
