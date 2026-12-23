-- Style : briques du style Jackpot des écrans (D-57, HUD.md). Fenêtre bleu nuit cerclée d'or, bandeau coloré à
-- studs, boutons « bonbon » en dégradé avec un reflet blanc en haut, lettres épaisses en italique à contour sombre.
-- Les écrans construits par le code s'en servent ; ceux de StarterGui en reprennent les couleurs.
-- Chaque objet reçoit son propre « Reflet » : Lumiere n'en ajoute donc pas un second.
local Style = {}

Style.POLICE = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
Style.POLICE_TEXTE = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)

local function hex(h: string): Color3
	return Color3.fromHex(h)
end

Style.BLANC = Color3.new(1, 1, 1)
Style.ENCRE = hex("07122B") -- contours et ombres
Style.NUIT_HAUT = hex("1F3A80") -- fenêtre, en haut
Style.NUIT_BAS = hex("14275A") -- fenêtre, en bas
Style.NUIT_CLAIR = hex("24418F")
Style.OR = hex("FFC21A")
Style.ARGENT = hex("5EF08E") -- chiffres d'argent
Style.GRIS_TEXTE = hex("C9D3EA")

-- Dégradés « bonbon » de la planche Jackpot : clair en haut, franc à 55 %, foncé en bas
Style.COULEURS = {
	vert = { hex("6BE89A"), hex("1FB65A"), hex("128A42") },
	or_ = { hex("FFE58A"), hex("FFC21A"), hex("E59A00") },
	bleu = { hex("6AA8FF"), hex("2E7CF6"), hex("1A55C2") },
	rose = { hex("FF8FA2"), hex("FF3B5C"), hex("D61F44") },
	violet = { hex("C08BFF"), hex("8B4DF0"), hex("6427C9") },
	orange = { hex("FFB36B"), hex("FF8A1F"), hex("E0650A") },
	gris = { hex("B8C0D0"), hex("8590A6"), hex("667086") },
	blanc = { hex("FFFFFF"), hex("EEF1F8"), hex("DDE3F0") },
}

-- Suite de couleurs d'un dégradé : deux teintes (haut, bas) ou trois (haut, 55 %, bas)
function Style.sequence(couleurs: { Color3 }): ColorSequence
	if #couleurs >= 3 then
		return ColorSequence.new({
			ColorSequenceKeypoint.new(0, couleurs[1]),
			ColorSequenceKeypoint.new(0.55, couleurs[2]),
			ColorSequenceKeypoint.new(1, couleurs[3]),
		})
	end
	return ColorSequence.new(couleurs[1], couleurs[2])
end

-- Majuscules, lettres accentuées comprises (string.upper ne les change pas)
local ACCENTS = {
	["à"] = "À",
	["â"] = "Â",
	["ä"] = "Ä",
	["ç"] = "Ç",
	["é"] = "É",
	["è"] = "È",
	["ê"] = "Ê",
	["ë"] = "Ë",
	["î"] = "Î",
	["ï"] = "Ï",
	["ô"] = "Ô",
	["ö"] = "Ö",
	["ù"] = "Ù",
	["û"] = "Û",
	["ü"] = "Ü",
	["œ"] = "Œ",
}
function Style.majuscules(texte: string): string
	local s = string.upper(texte)
	for petit, grand in ACCENTS do
		s = string.gsub(s, petit, grand)
	end
	return s
end

-- Couleur éclaircie juste assez pour se lire sur les fonds bleu nuit (« Galaxie », violet sombre) : plus vive
-- d'abord (même teinte), puis mêlée de blanc si cela ne suffit pas ; une couleur déjà claire ne change pas
local CLARTE_MIN = 0.52
local function clarte(c: Color3): number
	return 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
end
function Style.lisible(couleur: Color3): Color3
	local avant = clarte(couleur)
	if avant >= CLARTE_MIN or avant <= 0 then
		return couleur
	end
	local k = math.min(CLARTE_MIN / avant, 1 / math.max(couleur.R, couleur.G, couleur.B))
	local vive = Color3.new(couleur.R * k, couleur.G * k, couleur.B * k)
	local manque = CLARTE_MIN - clarte(vive)
	return if manque > 0 then vive:Lerp(Style.BLANC, manque / (1 - clarte(vive))) else vive
end

function Style.nouveau(classe: string, props: { [string]: any }, parent: Instance?): any
	local o = Instance.new(classe)
	for k, v in props do
		o[k] = v
	end
	o.Parent = parent
	return o
end
local nouveau = Style.nouveau

function Style.coins(parent: Instance, rayon: number)
	nouveau("UICorner", { CornerRadius = UDim.new(0, rayon) }, parent)
end

function Style.contour(parent: Instance, couleur: Color3, epaisseur: number): UIStroke
	return nouveau("UIStroke", {
		Color = couleur,
		Thickness = epaisseur,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

function Style.degrade(o: GuiObject, couleurs: { Color3 }): UIGradient
	o.BackgroundColor3 = Style.BLANC
	local g = o:FindFirstChildOfClass("UIGradient")
	if not g then
		g = nouveau("UIGradient", { Rotation = 90 }, o)
	end
	g.Color = Style.sequence(couleurs);
	(g :: UIGradient).Rotation = 90
	return g :: UIGradient
end

-- Reflet blanc sur le haut de l'objet (hauteur : part de l'objet)
function Style.reflet(o: GuiObject, force: number?, hauteur: number?): Frame
	local f = nouveau("Frame", {
		Name = "Reflet",
		Position = UDim2.fromOffset(3, 2),
		Size = UDim2.new(1, -6, hauteur or 0.45, 0),
		BackgroundColor3 = Style.BLANC,
		BorderSizePixel = 0,
		ZIndex = o.ZIndex,
		Active = false,
	}, o)
	local coin = o:FindFirstChildOfClass("UICorner")
	Style.coins(f, if coin then math.max(coin.CornerRadius.Offset - 2, 0) else 6)
	nouveau("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1 - (force or 0.55)),
			NumberSequenceKeypoint.new(1, 0.95),
		}),
	}, f)
	return f
end

-- Rangée de studs en haut d'un bandeau ou d'un gros bouton (rappel de la map)
function Style.studs(o: GuiObject, nombre: number, taille: number?): Frame
	local t = taille or 7
	local rangee = nouveau("Frame", {
		Name = "Studs",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 3),
		Size = UDim2.new(1, -12, 0, t),
		BackgroundTransparency = 1,
		ZIndex = o.ZIndex,
	}, o)
	nouveau("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, t),
	}, rangee)
	for i = 1, nombre do
		local s = nouveau("Frame", {
			Name = "Stud",
			LayoutOrder = i,
			Size = UDim2.fromOffset(t, t),
			BackgroundColor3 = Style.BLANC,
			BackgroundTransparency = 0.5,
			ZIndex = o.ZIndex,
		}, rangee)
		Style.coins(s, t)
	end
	return rangee
end

-- Texte en lettres épaisses à contour sombre
function Style.texte(
	nom: string,
	couleur: Color3,
	taille: number,
	props: { [string]: any },
	parent: Instance
): TextLabel
	local t = nouveau("TextLabel", {
		Name = nom,
		BackgroundTransparency = 1,
		FontFace = Style.POLICE,
		TextColor3 = couleur,
		TextSize = taille,
		Text = "",
		ZIndex = 3,
	}, parent)
	for k, v in props do
		t[k] = v
	end
	nouveau("UIStroke", { Color = Style.ENCRE, Thickness = math.max(1.5, taille / 10) }, t)
	return t
end

-- Bouton « bonbon » : dégradé, contour sombre, reflet, libellé « Texte »
function Style.bouton(
	nom: string,
	couleur: string,
	props: { [string]: any },
	taille: number,
	parent: Instance
): (ImageButton, UIGradient, TextLabel)
	local b = nouveau("ImageButton", { Name = nom, AutoButtonColor = false, ZIndex = 2 }, parent)
	for k, v in props do
		b[k] = v
	end
	Style.coins(b, 10)
	Style.contour(b, Style.ENCRE, 2.5)
	local g = Style.degrade(b, Style.COULEURS[couleur])
	Style.reflet(b, 0.55, 0.45)
	local libelle = Style.texte("Texte", Style.BLANC, taille, { Size = UDim2.fromScale(1, 1), TextScaled = true }, b)
	nouveau("UITextSizeConstraint", { MaxTextSize = taille }, libelle)
	nouveau("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, libelle)
	return b, g, libelle
end

-- Croix de fermeture : carré blanc, croix rose-rouge
function Style.fermer(parent: Instance): ImageButton
	local b = nouveau("ImageButton", {
		Name = "Fermer",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 4),
		Size = UDim2.fromOffset(34, 34),
		AutoButtonColor = false,
		ZIndex = 4,
	}, parent)
	Style.coins(b, 10)
	Style.contour(b, Style.ENCRE, 2.5)
	Style.degrade(b, Style.COULEURS.blanc)
	Style.texte("Texte", hex("D61F44"), 22, { Size = UDim2.fromScale(1, 1), Text = "X", ZIndex = 5 }, b).UIStroke.Enabled =
		false
	return b
end

-- Lueur qui pulse autour d'un bouton (« luit » de la planche : halo vert de 18 px, cycle de 1,6 s). Un cadre
-- « Luisance » derrière l'objet, à sa place, dont le contour s'épaissit et s'éclaire ; il suit sa visibilité.
local luisances: { [UIStroke]: boolean } = {}
local boucleLueur = false
function Style.luire(o: GuiObject, couleur: Color3?)
	local f = nouveau("Frame", {
		Name = "Luisance",
		AnchorPoint = o.AnchorPoint,
		Position = o.Position,
		Size = o.Size,
		BackgroundTransparency = 1,
		ZIndex = math.max(o.ZIndex - 1, 1),
		Visible = o.Visible,
	}, o.Parent)
	local coin = o:FindFirstChildOfClass("UICorner")
	if coin then
		coin:Clone().Parent = f
	end
	local trait = nouveau("UIStroke", {
		Color = couleur or Style.ARGENT,
		Thickness = 2,
		Transparency = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, f)
	o:GetPropertyChangedSignal("Visible"):Connect(function()
		f.Visible = o.Visible
	end)
	luisances[trait] = true
	trait.Destroying:Connect(function()
		luisances[trait] = nil
	end)
	if not boucleLueur then
		boucleLueur = true
		game:GetService("RunService").RenderStepped:Connect(function()
			local k = 0.5 - 0.5 * math.cos(os.clock() * math.pi * 2 / 1.6)
			for t in luisances do
				t.Thickness = 2 + 7 * k
				t.Transparency = 1 - 0.75 * k
			end
		end)
	end
	return f
end

-- Reflet blanc en biais qui traverse l'objet (« shine » de la planche : un passage toutes les 2,8 s)
function Style.balayer(o: GuiObject): Frame
	local f = nouveau("Frame", {
		Name = "Balayage", -- nom ignoré par Lumiere
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Style.BLANC,
		BorderSizePixel = 0,
		ZIndex = o.ZIndex,
	}, o)
	local coin = o:FindFirstChildOfClass("UICorner")
	if coin then
		coin:Clone().Parent = f
	end
	local g = nouveau("UIGradient", {
		Rotation = 20,
		Offset = Vector2.new(-1, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.42, 1),
			NumberSequenceKeypoint.new(0.5, 0.3),
			NumberSequenceKeypoint.new(0.58, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, f)
	local TweenService = game:GetService("TweenService")
	task.spawn(function()
		while f.Parent do
			task.wait(1.54)
			g.Offset = Vector2.new(-1, 0)
			local t =
				TweenService:Create(g, TweenInfo.new(1.26, Enum.EasingStyle.Sine), { Offset = Vector2.new(1.1, 0) })
			t:Play()
			t.Completed:Wait()
		end
	end)
	return f
end

-- Chevron (flèche) en deux barres : sens -1 vers la gauche, 1 vers la droite
function Style.chevron(parent: GuiObject, sens: number, couleur: Color3): Frame
	local c = nouveau("Frame", {
		Name = "Chevron",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, sens * 2, 0.5, 0),
		Size = UDim2.fromOffset(12, 18),
		BackgroundTransparency = 1,
		ZIndex = parent.ZIndex + 2,
	}, parent)
	for _, haut in { true, false } do
		local b = nouveau("Frame", {
			Name = "Barre",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, if haut then 0.28 else 0.72),
			Size = UDim2.fromOffset(4, 12),
			Rotation = (if haut then -45 else 45) * sens,
			BackgroundColor3 = couleur,
			BorderSizePixel = 0,
			ZIndex = parent.ZIndex + 2,
		}, c)
		Style.coins(b, 2)
	end
	return c
end

export type Fenetre = {
	groupe: Frame,
	fenetre: Frame,
	bandeau: Frame,
	titre: TextLabel,
	corps: Frame,
	fermer: ImageButton,
	echelle: UIScale,
}

-- Fenêtre centrée : bleu nuit, contour sombre, liseré d'or, bandeau de la couleur donnée à studs et titre
function Style.fenetre(ecran: ScreenGui, taille: Vector2, couleur: string, titre: string): Fenetre
	local groupe = nouveau("Frame", {
		Name = "Groupe",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(taille.X, taille.Y),
		BackgroundTransparency = 1,
	}, ecran)
	local echelle = nouveau("UIScale", { Name = "Echelle" }, groupe)

	local fenetre = nouveau("Frame", {
		Name = "FenetreJackpot",
		Size = UDim2.fromScale(1, 1),
		Active = true,
		ClipsDescendants = false,
	}, groupe)
	Style.coins(fenetre, 18)
	Style.contour(fenetre, Style.ENCRE, 3)
	Style.degrade(fenetre, { Style.NUIT_HAUT, Style.NUIT_BAS })
	nouveau("Frame", { Name = "Reflet", BackgroundTransparency = 1, Size = UDim2.new() }, fenetre) -- pas de voile de Lumiere
	local lisere = nouveau("Frame", {
		Name = "Lisere",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -4, 1, -4),
		BackgroundTransparency = 1,
		ZIndex = 6,
	}, fenetre)
	Style.coins(lisere, 16)
	nouveau("UIStroke", { Color = Style.OR, Thickness = 2 }, lisere)

	local bandeau = nouveau("Frame", { Name = "Bandeau", Size = UDim2.new(1, 0, 0, 50), ZIndex = 2 }, fenetre)
	Style.coins(bandeau, 18)
	Style.degrade(bandeau, Style.COULEURS[couleur])
	-- bas du bandeau droit, avec un trait sombre dessous
	local bas = nouveau("Frame", {
		Name = "Bas",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 18),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, bandeau)
	local c = Style.COULEURS[couleur]
	Style.degrade(bas, { c[2], c[#c] })
	nouveau("Frame", {
		Name = "Trait",
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 3),
		BackgroundColor3 = Style.ENCRE,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, bandeau)
	Style.reflet(bandeau, 0.5, 0.4).Position = UDim2.fromOffset(3, 12)
	Style.studs(bandeau, math.floor((taille.X - 12) / 14))
	local lblTitre = Style.texte("Titre", Style.BLANC, 26, {
		Position = UDim2.fromOffset(16, 10),
		Size = UDim2.new(0.5, 0, 1, -10),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = Style.majuscules(titre),
	}, bandeau)
	local fermer = Style.fermer(bandeau)

	local corps = nouveau("Frame", {
		Name = "Corps",
		Position = UDim2.fromOffset(0, 53),
		Size = UDim2.new(1, 0, 1, -53),
		BackgroundTransparency = 1,
	}, fenetre)
	return {
		groupe = groupe,
		fenetre = fenetre,
		bandeau = bandeau,
		titre = lblTitre,
		corps = corps,
		fermer = fermer,
		echelle = echelle,
	}
end

return Style
