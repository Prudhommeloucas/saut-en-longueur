-- HUD principal (2026-12-03, P1 ; style Jackpot à T-502, 2026-12-16, P3, D-57) : construit les ScreenGui
-- HudPrincipal et BarreSacADos dans StarterGui.
-- À lancer dans Studio par le MCP (execute_luau, mode Edit) ; remplace les deux écrans s'ils existent.
-- Disposition d'après la capture inspiration/Capture d'écran 2026-12-01 172346.png, sans la ligne des places de
-- l'enclos ; icônes à nous (registre des images). Tailles en points d'un téléphone en paysage (844 × 390) :
-- le contrôleur HudPrincipal met chaque UIScale « Echelle » à la taille de l'écran (Interface.suivreEchelle).
-- Style Jackpot (HUD.md) : boutons « bonbon » en dégradé à studs et reflet, lettres épaisses en italique et en
-- capitales à contour sombre, valeurs dans des pastilles bleu nuit. Mêmes couleurs que src/client/Style.luau.
-- Les noms lus par le code ne changent pas : Gauche.Index, Gauche.Boutique, Droite.Animaux,
-- Valeurs.Puissance (Icone, Valeur, Regler), Valeurs.Argent (Icone, Valeur), Barre.Case1… (Touche ; le premier
-- UIStroke de chaque case est le bord que SacADos colore).
-- Chaque objet porte son propre « Reflet » : Lumiere n'en ajoute pas un second.
local StarterGui = game:GetService("StarterGui")

local ICONES = {
	Index = "rbxassetid://91365432894043",
	Boutique = "rbxassetid://108481953996603",
	Animaux = "rbxassetid://74024445208670",
	Puissance = "rbxassetid://126766074706453",
	Regler = "rbxassetid://104715961788510", -- hud_reglages (3D, T-503)
	Argent = "rbxassetid://136840655316678",
}

local function hex(h: string): Color3
	return Color3.fromHex(h)
end

local BLANC = Color3.new(1, 1, 1)
local ENCRE = hex("07122B")
local NUIT_HAUT = hex("1F3A80")
local NUIT_BAS = hex("14275A")
local NUIT_CLAIR = hex("3A5BB0")
local OR = hex("FFC21A")
local ARGENT = hex("5EF08E")
local POLICE = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Italic)

-- Dégradés « bonbon » : clair en haut, foncé en bas
local COULEURS = {
	violet = { hex("C08BFF"), hex("8B4DF0") },
	orange = { hex("FFD45C"), hex("FF8A1F") },
	vert = { hex("5EF08E"), hex("1FB65A") },
	rose = { hex("FF7A93"), hex("FF3B5C") },
}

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

local function degrade(o: GuiObject, haut: Color3, bas: Color3)
	o.BackgroundColor3 = BLANC
	nouveau("UIGradient", { Rotation = 90, Color = ColorSequence.new(haut, bas) }, o)
end

-- Reflet blanc sur le haut de l'objet
local function reflet(o: GuiObject, force: number, hauteur: number, rayon: number)
	local f = nouveau("Frame", {
		Name = "Reflet",
		Position = UDim2.fromOffset(3, 2),
		Size = UDim2.new(1, -6, hauteur, 0),
		BackgroundColor3 = BLANC,
		BorderSizePixel = 0,
		ZIndex = o.ZIndex,
	}, o)
	coins(f, rayon)
	nouveau("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1 - force),
			NumberSequenceKeypoint.new(1, 0.95),
		}),
	}, f)
end

-- Bord bas plus foncé : donne l'épaisseur du bonbon
local function bas(o: GuiObject, couleur: Color3, hauteur: number, rayon: number)
	local b = nouveau("Frame", {
		Name = "Bas",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, hauteur),
		BackgroundColor3 = couleur,
		BorderSizePixel = 0,
		ZIndex = o.ZIndex,
	}, o)
	coins(b, rayon)
end

-- Rangée de studs en haut d'un bouton (rappel de la map)
local function studs(o: GuiObject, nombre: number, taille: number)
	local rangee = nouveau("Frame", {
		Name = "Studs",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 4),
		Size = UDim2.new(1, -12, 0, taille),
		BackgroundTransparency = 1,
		ZIndex = o.ZIndex,
	}, o)
	nouveau("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, taille),
	}, rangee)
	for i = 1, nombre do
		local s = nouveau("Frame", {
			Name = "Stud",
			LayoutOrder = i,
			Size = UDim2.fromOffset(taille, taille),
			BackgroundColor3 = BLANC,
			BackgroundTransparency = 0.45,
			ZIndex = o.ZIndex,
		}, rangee)
		coins(s, taille)
	end
end

-- Texte épais en italique à contour sombre
local function texte(nom: string, couleur: Color3, taille: number, props: { [string]: any }, parent: Instance)
	local t = nouveau("TextLabel", {
		Name = nom,
		BackgroundTransparency = 1,
		FontFace = POLICE,
		TextColor3 = couleur,
		TextSize = taille,
		Text = "",
		ZIndex = 3,
	}, parent)
	for k, v in props do
		t[k] = v
	end
	nouveau("UIStroke", { Color = ENCRE, Thickness = math.max(2, taille / 9) }, t)
	return t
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

-- Grand bouton de menu : bonbon coloré à studs, icône au centre, nom en capitales qui déborde sur le bas
local function boutonMenu(nom: string, libelle: string, couleur: string, y: number, parent: Instance)
	local c = COULEURS[couleur]
	local b = nouveau("ImageButton", {
		Name = nom,
		Position = UDim2.fromOffset(0, y),
		Size = UDim2.fromOffset(76, 76),
		AutoButtonColor = false,
		ZIndex = 2,
	}, parent)
	coins(b, 18)
	contour(b, ENCRE, 3)
	degrade(b, c[1], c[2])
	bas(b, c[2]:Lerp(ENCRE, 0.35), 8, 18)
	reflet(b, 0.6, 0.45, 15)
	studs(b, 4, 6)
	nouveau("ImageLabel", {
		Name = "Icone",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.48),
		Size = UDim2.fromScale(0.74, 0.74),
		BackgroundTransparency = 1,
		Image = ICONES[nom],
		ZIndex = 3,
	}, b)
	texte("Libelle", BLANC, 17, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, 11),
		Size = UDim2.new(1, 36, 0, 22),
		Text = libelle,
		ZIndex = 4,
	}, b)
	return b
end

-- Ligne de valeur en bas à gauche : pastille bleu nuit, icône qui déborde à gauche, gros nombre coloré
local function ligne(nom: string, couleur: Color3, ordre: number, parent: Instance)
	local l = nouveau("Frame", {
		Name = nom,
		LayoutOrder = ordre,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 34),
		ZIndex = 2,
	}, parent)
	coins(l, 17)
	contour(l, ENCRE, 3)
	-- reflet dans le dégradé : un cadre « Reflet » serait rangé par l'UIListLayout comme un élément de la ligne
	l.BackgroundColor3 = BLANC
	nouveau("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, NUIT_CLAIR),
			ColorSequenceKeypoint.new(0.45, NUIT_HAUT),
			ColorSequenceKeypoint.new(1, NUIT_BAS),
		}),
	}, l)
	nouveau("Folder", { Name = "Reflet" }, l) -- Lumiere n'ajoute pas le sien
	nouveau("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
	}, l)
	nouveau("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 10) }, l)
	nouveau("ImageLabel", {
		Name = "Icone",
		LayoutOrder = 1,
		Size = UDim2.fromOffset(40, 40),
		BackgroundTransparency = 1,
		Image = ICONES[nom],
		ZIndex = 3,
	}, l)
	texte("Valeur", couleur, 26, {
		LayoutOrder = 2,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 30),
		Text = "0",
	}, l)
	return l
end

-- ---------- HudPrincipal ----------
local hud = ecran("HudPrincipal")

local gauche = groupe("Gauche", Vector2.new(0, 0.5), UDim2.new(0, 12, 0.45, 0), Vector2.new(76, 190), hud)
boutonMenu("Index", "INDEX", "violet", 0, gauche)
boutonMenu("Boutique", "BOUTIQUE", "orange", 108, gauche)

local droite = groupe("Droite", Vector2.new(1, 0.5), UDim2.new(1, -12, 0.5, 0), Vector2.new(76, 88), hud)
boutonMenu("Animaux", "ANIMAUX", "vert", 0, droite)

local valeurs = groupe("Valeurs", Vector2.new(0, 1), UDim2.new(0, 12, 1, -8), Vector2.new(220, 80), hud)
nouveau("UIListLayout", {
	VerticalAlignment = Enum.VerticalAlignment.Bottom,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 6),
}, valeurs)
local puissance = ligne("Puissance", OR, 1, valeurs)
ligne("Argent", ARGENT, 2, valeurs)

-- Petit bouton rond rose du réglage de la puissance, dans la pastille de la puissance
local regler = nouveau("ImageButton", {
	Name = "Regler",
	LayoutOrder = 3,
	Size = UDim2.fromOffset(28, 28),
	AutoButtonColor = false,
	ZIndex = 3,
}, puissance)
coins(regler, 14)
contour(regler, ENCRE, 2.5)
degrade(regler, COULEURS.rose[1], COULEURS.rose[2])
reflet(regler, 0.55, 0.45, 12)
nouveau("ImageLabel", {
	Name = "Icone",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.85, 0.85),
	BackgroundTransparency = 1,
	Image = ICONES.Regler,
	ZIndex = 4,
}, regler)

-- ---------- BarreSacADos : dix cases bleu nuit cerclées d'un liseré clair (contenu posé par SacADos) ----------
local sac = ecran("BarreSacADos")
local barre = groupe("Barre", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -8), Vector2.new(470, 43), sac)
nouveau("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 4),
}, barre)
for i = 1, 10 do
	local case = nouveau("ImageButton", {
		Name = "Case" .. i,
		LayoutOrder = i,
		Size = UDim2.fromOffset(43, 43),
		AutoButtonColor = false,
		ZIndex = 1,
	}, barre)
	coins(case, 10)
	contour(case, ENCRE, 3) -- bord coloré par SacADos (animal tenu)
	degrade(case, NUIT_HAUT, NUIT_BAS)
	reflet(case, 0.3, 0.45, 8)
	local lisere = nouveau("Frame", {
		Name = "Lisere",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -5, 1, -5),
		BackgroundTransparency = 1,
		ZIndex = 1,
	}, case)
	coins(lisere, 8)
	contour(lisere, NUIT_CLAIR, 1.5)
	texte("Touche", BLANC, 12, {
		Position = UDim2.fromOffset(4, 27),
		Size = UDim2.fromOffset(12, 13),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = tostring(i % 10),
	}, case)
end

return "HudPrincipal et BarreSacADos construits (style Jackpot)"
