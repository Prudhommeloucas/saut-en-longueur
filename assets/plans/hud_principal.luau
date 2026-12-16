-- HUD principal (2026-12-03, P1 ; refait à T-502 le 2026-12-16, P3) : construit les ScreenGui HudPrincipal et
-- BarreSacADos dans StarterGui, à l'identique de la maquette « 1 · HUD principal » de la planche Jackpot (D-57,
-- HUD.md ; mesures en points d'un téléphone en paysage, 844 × 390).
-- À lancer dans Studio par le MCP (execute_luau, mode Edit) ; remplace les deux écrans s'ils existent.
-- Le contrôleur HudPrincipal met chaque UIScale « Echelle » à la taille de l'écran (Interface.suivreEchelle) et
-- anime le tout (boutons qui flottent, rayons et balayage de la Boutique, étincelle, pastille, « +$ »).
-- Noms lus par le code : Gauche.Index, Gauche.Boutique, Droite.Animaux (chacun : Icone, Libelle, Fond) ;
-- Valeurs.Puissance (Icone, Valeur, Regler), Valeurs.Argent (Icone, Valeur), Valeurs.Revenu.Etiquette.Valeur ;
-- Barre.Case1… (Touche, Lueur ; le premier UIStroke de chaque case est le bord que SacADos colore).
-- Bouton de menu : ImageButton transparent qui porte l'ombre (« Bas »), le fond (« Fond » : dégradé, studs, reflet,
-- liseré doré), l'icône et le nom : le contrôleur fait flotter ces enfants, Interface fait grossir le bouton.
-- Chaque fond porte son propre « Reflet » : Lumiere n'en ajoute pas.
local StarterGui = game:GetService("StarterGui")

local ICONES = {
	Index = "rbxassetid://91365432894043",
	Boutique = "rbxassetid://108481953996603",
	Animaux = "rbxassetid://74024445208670",
	Puissance = "rbxassetid://92615896778042", -- hud_force_v2 (bras en autocollant, 2026-12-16)
	Regler = "rbxassetid://104715961788510", -- hud_reglages (3D, T-503)
	Argent = "rbxassetid://112275876993455", -- hud_argent_v2 (liasse et pièces en autocollant, 2026-12-16)
}

-- Tuiles dessinées (2026-12-16, choisies par Mathieu) : carré coloré, icône et nom dans une seule image ; elles
-- remplacent le fond, l'icône et le nom construits ici (gardés invisibles : le code lit encore ces noms)
local TUILES = {
	Index = "rbxassetid://86111278230018",
	Boutique = "rbxassetid://103333942448786",
	Animaux = "rbxassetid://134920283330597",
}

local function hex(h: string): Color3
	return Color3.fromHex(h)
end

local BLANC = Color3.new(1, 1, 1)
local ENCRE = hex("07122B")
local OR = hex("FFC21A")
local ARGENT = hex("5EF08E")
local POLICE = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Italic)

-- Dégradés à trois teintes de la planche : clair en haut, franc au milieu (55 %), foncé en bas
local COULEURS = {
	bleu = { hex("6AA8FF"), hex("2E7CF6"), hex("1A55C2") },
	or_ = { hex("FFE58A"), hex("FFC21A"), hex("E59A00") },
	vert = { hex("6BE89A"), hex("1FB65A"), hex("128A42") },
	rose = { hex("FF8FA2"), hex("FF3B5C"), hex("D61F44") },
	nuit = { hex("24418F"), hex("1C3577"), hex("14275A") },
	billet = { hex("B8F5C9"), hex("8BF2AB"), hex("5EF08E") },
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

local function degrade(o: GuiObject, c: { Color3 })
	o.BackgroundColor3 = BLANC
	nouveau("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, c[1]),
			ColorSequenceKeypoint.new(0.55, c[2]),
			ColorSequenceKeypoint.new(1, c[3]),
		}),
	}, o)
end

-- Reflet blanc sur le haut (gloss de la planche : 4 px des bords, 42 % de la hauteur, 0,6 → 0,06)
local function reflet(o: GuiObject, haut: number, hauteur: number, rayon: number)
	local f = nouveau("Frame", {
		Name = "Reflet",
		Position = UDim2.fromOffset(4, haut),
		Size = UDim2.new(1, -8, hauteur, 0),
		BackgroundColor3 = BLANC,
		BorderSizePixel = 0,
		ZIndex = o.ZIndex,
	}, o)
	coins(f, rayon)
	nouveau("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.4),
			NumberSequenceKeypoint.new(1, 0.94),
		}),
	}, f)
end

-- Rangée de studs en haut (points blancs cerclés d'ombre, tous les 14 px)
local function studs(o: GuiObject, largeur: number)
	local rangee = nouveau("Frame", {
		Name = "Studs",
		Position = UDim2.fromOffset(8, 3),
		Size = UDim2.new(1, -16, 0, 11),
		BackgroundTransparency = 1,
		ZIndex = o.ZIndex,
	}, o)
	for i = 0, math.floor((largeur - 16) / 14) - 1 do
		local s = nouveau("Frame", {
			Name = "Stud",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(7 + i * 14, 5.5),
			Size = UDim2.fromOffset(7, 7),
			BackgroundColor3 = BLANC,
			BackgroundTransparency = 0.45,
			ZIndex = o.ZIndex,
		}, rangee)
		coins(s, 4)
		nouveau("UIStroke", { Color = Color3.new(), Transparency = 0.75, Thickness = 1 }, s)
	end
end

-- Texte en lettres épaisses, italiques, capitales, contour sombre
local function texte(nom: string, couleur: Color3, taille: number, props: { [string]: any }, parent: Instance)
	local t = nouveau("TextLabel", {
		Name = nom,
		BackgroundTransparency = 1,
		FontFace = POLICE,
		TextColor3 = couleur,
		TextSize = taille,
		Text = "",
		ZIndex = 5,
	}, parent)
	for k, v in props do
		t[k] = v
	end
	nouveau("UIStroke", { Color = ENCRE, Thickness = 1.6 }, t)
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

-- Bouton de menu 80 × 80 : contour sombre de 3, liseré intérieur doré (blanc pour la Boutique), ombre de 4 dessous,
-- studs, reflet, icône de 62 et nom de 15 qui déborde de 11 sous le bouton
local function boutonMenu(nom: string, couleur: string, x: number, y: number, lisere: Color3, parent: Instance)
	local b = nouveau("ImageButton", {
		Name = nom,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(80, 80),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		ZIndex = 2,
	}, parent)
	local bas = nouveau("Frame", {
		Name = "Bas", -- ombre ; nom ignoré par Lumiere
		Position = UDim2.fromOffset(0, 4),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = ENCRE,
		ZIndex = 1,
	}, b)
	coins(bas, 16)
	contour(bas, ENCRE, 3)
	local fond = nouveau("Frame", { Name = "Fond", Size = UDim2.fromScale(1, 1), ZIndex = 2 }, b)
	coins(fond, 16)
	contour(fond, ENCRE, 3)
	degrade(fond, COULEURS[couleur])
	studs(fond, 80)
	reflet(fond, 3, 0.42, 12)
	local l = nouveau("Frame", {
		Name = "Lisere",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -4, 1, -4),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, fond)
	coins(l, 14)
	nouveau("UIStroke", { Color = lisere, Thickness = 2 }, l)
	nouveau("ImageLabel", {
		Name = "Icone",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(62, 62),
		BackgroundTransparency = 1,
		Image = ICONES[nom],
		ZIndex = 4,
	}, b)
	if TUILES[nom] then
		-- la tuile (96 × 96, nom compris) couvre le bouton et son nom déborde dessous comme l'ancien libellé
		bas.Visible = false
		fond.Visible = false
		local icone = b:FindFirstChild("Icone") :: ImageLabel
		icone.Image = TUILES[nom]
		icone.Size = UDim2.fromOffset(96, 96)
		icone.Position = UDim2.new(0.5, 0, 0.5, 7)
	end
	return b, fond
end

local function libelle(b: GuiObject, texteLibelle: string, couleur: Color3)
	texte("Libelle", couleur, 15, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, 11),
		Size = UDim2.new(1, 40, 0, 18),
		Text = texteLibelle,
		Visible = TUILES[b.Name] == nil, -- le nom est dans la tuile
	}, b)
end

-- ---------- HudPrincipal ----------
local hud = ecran("HudPrincipal")

-- Index (haut 62) et Boutique (haut 172) à 16 du bord gauche ; le groupe commence à 62
local gauche = groupe("Gauche", Vector2.new(0, 0.5), UDim2.new(0, 16, 0.5, -38), Vector2.new(80, 190), hud)

-- Rayons dorés qui tournent derrière la Boutique (132 × 132, centrés sur elle) : six barres en croix
local rayons = nouveau("Frame", {
	Name = "Rayons",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromOffset(40, 150),
	Size = UDim2.fromOffset(132, 132),
	BackgroundTransparency = 1,
	ZIndex = 1,
}, gauche)
for i = 0, 5 do
	local r = nouveau("Frame", {
		Name = "Rayon",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0, 20, 1, 0),
		Rotation = i * 30,
		BackgroundColor3 = hex("FFE27A"),
		BorderSizePixel = 0,
		ZIndex = 1,
	}, rayons)
	-- opaques près du bouton, fondus vers le bout (le milieu est caché par la Boutique)
	nouveau("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.06, 0.55),
			NumberSequenceKeypoint.new(0.25, 0.15),
			NumberSequenceKeypoint.new(0.75, 0.15),
			NumberSequenceKeypoint.new(0.94, 0.55),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, r)
end

local index = boutonMenu("Index", "bleu", 0, 0, OR, gauche)
libelle(index, "INDEX", BLANC)
local boutique = boutonMenu("Boutique", "or_", 0, 110, BLANC, gauche)
libelle(boutique, "BOUTIQUE", OR)

-- Étincelle qui scintille à droite de la Boutique (14 × 14)
local etincelle = nouveau("Frame", {
	Name = "Etincelle",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromOffset(101, 105),
	Size = UDim2.fromOffset(14, 14),
	BackgroundTransparency = 1,
	ZIndex = 6,
}, gauche)
nouveau("UIScale", { Name = "Scintille" }, etincelle)
for _, angle in { 0, 90 } do
	local branche = nouveau("Frame", {
		Name = "Branche",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0, 4, 1, 0),
		Rotation = angle,
		BackgroundColor3 = hex("FFF3B0"),
		BorderSizePixel = 0,
		ZIndex = 6,
	}, etincelle)
	nouveau("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, branche)
end

-- Animaux : à 16 du bord droit, haut 140
local droite = groupe("Droite", Vector2.new(1, 0.5), UDim2.new(1, -16, 0.5, -15), Vector2.new(80, 80), hud)
local animaux = boutonMenu("Animaux", "vert", 0, 0, OR, droite)
libelle(animaux, "ANIMAUX", BLANC)

-- Valeurs en bas à gauche (14 du bord, 12 du bas) : puissance en or, argent en vert, revenu par seconde
local valeurs = groupe("Valeurs", Vector2.new(0, 1), UDim2.new(0, 14, 1, -12), Vector2.new(220, 84), hud)
nouveau("UIListLayout", {
	VerticalAlignment = Enum.VerticalAlignment.Bottom,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 3),
}, valeurs)

local function ligne(nom: string, couleur: Color3, taille: number, ordre: number)
	local l = nouveau("Frame", {
		Name = nom,
		LayoutOrder = ordre,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 30),
		BackgroundTransparency = 1,
	}, valeurs)
	nouveau("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
	}, l)
	nouveau("ImageLabel", {
		Name = "Icone",
		LayoutOrder = 1,
		Size = UDim2.fromOffset(30, 30),
		BackgroundTransparency = 1,
		Image = ICONES[nom],
		ZIndex = 3,
	}, l)
	texte("Valeur", couleur, taille, {
		LayoutOrder = 2,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, taille + 2),
		Text = "0",
	}, l)
	return l
end

local puissance = ligne("Puissance", OR, 24, 1)
ligne("Argent", ARGENT, 27, 2)

-- Bouton rose 24 × 24 du réglage de la puissance
local regler = nouveau("ImageButton", {
	Name = "Regler",
	LayoutOrder = 3,
	Size = UDim2.fromOffset(24, 24),
	AutoButtonColor = false,
	ZIndex = 3,
}, puissance)
coins(regler, 7)
contour(regler, ENCRE, 2)
degrade(regler, COULEURS.rose)
reflet(regler, 1, 0.42, 5)
nouveau("ImageLabel", {
	Name = "Icone",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(20, 20),
	BackgroundTransparency = 1,
	Image = ICONES.Regler,
	ZIndex = 4,
}, regler)

-- Revenu par seconde : petite étiquette verte, décalée de 28
local revenu = nouveau("Frame", {
	Name = "Revenu",
	LayoutOrder = 3,
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.fromOffset(0, 18),
	BackgroundTransparency = 1,
}, valeurs)
nouveau("UIPadding", { PaddingLeft = UDim.new(0, 28) }, revenu)
local etiquette = nouveau("Frame", {
	Name = "Etiquette",
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.fromOffset(0, 18),
	ZIndex = 3,
}, revenu)
coins(etiquette, 8)
contour(etiquette, ENCRE, 2)
degrade(etiquette, COULEURS.billet)
nouveau("Folder", { Name = "Reflet" }, etiquette) -- Lumiere n'en ajoute pas
nouveau("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) }, etiquette)
nouveau("TextLabel", {
	Name = "Valeur",
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.fromScale(0, 1),
	BackgroundTransparency = 1,
	FontFace = POLICE,
	TextColor3 = ENCRE,
	TextSize = 12,
	Text = "+$0/s",
	ZIndex = 4,
}, etiquette)

-- ---------- BarreSacADos : dix cases bleu nuit, revenu en vert en haut, touche en or en bas ----------
local sac = ecran("BarreSacADos")
-- entre 190 du bord gauche et 130 du bord droit, centrée : 30 à droite du milieu
local barre = groupe("Barre", Vector2.new(0.5, 1), UDim2.new(0.5, 30, 1, -12), Vector2.new(505, 56), sac)
nouveau("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	VerticalAlignment = Enum.VerticalAlignment.Bottom,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 5),
}, barre)
for i = 1, 10 do
	local case = nouveau("ImageButton", {
		Name = "Case" .. i,
		LayoutOrder = i,
		Size = UDim2.fromOffset(46, 50),
		AutoButtonColor = false,
		ClipsDescendants = true,
		ZIndex = 1,
	}, barre)
	coins(case, 10)
	contour(case, ENCRE, 2) -- bord coloré par SacADos (or quand l'animal est tenu)
	case.BackgroundColor3 = BLANC
	nouveau("UIGradient", { Rotation = 90, Color = ColorSequence.new(hex("24418F"), hex("14275A")) }, case)
	-- lueur intérieure de la couleur de la rareté (posée par SacADos, cachée si la case est vide)
	local lueur = nouveau("Frame", {
		Name = "Lueur",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -6, 1, -6),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 1,
	}, case)
	coins(lueur, 8)
	nouveau("UIStroke", { Color = BLANC, Thickness = 4, Transparency = 0.35 }, lueur)
	reflet(case, 1, 0.4, 8)
	texte("Touche", OR, 11, {
		Position = UDim2.fromOffset(4, 36),
		Size = UDim2.fromOffset(12, 13),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = tostring(i % 10),
	}, case).UIStroke.Thickness =
		1.2
end

return "HudPrincipal et BarreSacADos construits (maquette 1 de la planche Jackpot)"
