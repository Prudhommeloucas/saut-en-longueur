-- Écran de l'index (2026-12-03, P1 ; refait à T-502 le 2026-12-16, P3) : construit le ScreenGui EcranIndex dans
-- StarterGui, à l'identique de la maquette « 9 · Index » de la planche Jackpot (D-57, HUD.md ; mesures en points d'un
-- téléphone en paysage, 844 × 390) : fenêtre centrée de 800 × 370, bandeau violet avec les onglets Zones et Limités et
-- la croix ; à gauche une carte par zone (case du biome : ciel, sol en damier, nom et pourcentage ; grille de huit
-- animaux ; barre de progression, compte et coffre) ; à droite un panneau sombre de 210 (animal choisi, rareté,
-- récompense de la zone, gros bouton « RÉCUPÉRER ») ; total débloqué en bas.
-- À lancer dans Studio par le MCP (execute_luau, mode Edit) ; remplace l'écran s'il existe. Se sert du module Style
-- du client (StarterPlayerScripts.Client.Style).
-- Noms lus par le contrôleur EcranIndex : Groupe.Echelle, Groupe.FenetreJackpot (Bandeau.Fermer, OngletZones,
-- OngletLimites, PageZones.Liste, PageLimites, Debloque.Texte, Detail avec Vignette.Vue, Nom et Rarete, Recompense
-- avec Nom et Bonus, Recuperer, ModeleZone). Ligne : Biome (Sol, Image, Ombre, Nom, Pourcent), Grille.Case1…8 (Degrade, Vue, Nom,
-- Rarete), Barre (Rempli, Texte), Coffre.
local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")
local Style = require(StarterPlayer.StarterPlayerScripts.Client.Style)

local nouveau, coins, contour, texte = Style.nouveau, Style.coins, Style.contour, Style.texte
local BLANC, ENCRE = Style.BLANC, Style.ENCRE
local ICONES = {
	Zones = "rbxassetid://73758565785171",
	Limites = "rbxassetid://130735086234543",
	Coffre = "rbxassetid://129483331568809",
}
local TAILLE = Vector2.new(800, 370)
local PANNEAU = 210 -- largeur du panneau de droite
local HAUT = 53 + 10 -- haut du contenu, sous le bandeau
local BAS = 26 -- place du total débloqué
local CASE_VIDE = Color3.fromHex("0B1638")

-- Lumiere n'ajoute ni reflet ni voile à un objet qui a déjà ces enfants
local function habille(o: Instance)
	nouveau("Folder", { Name = "Reflet" }, o)
	nouveau("Folder", { Name = "Teinte" }, o)
end

local ancien = StarterGui:FindFirstChild("EcranIndex")
if ancien then
	ancien:Destroy()
end
local gui = nouveau("ScreenGui", {
	Name = "EcranIndex",
	Enabled = false,
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 2,
}, StarterGui)

-- Voile : l'écran s'assombrit vers les bords derrière la fenêtre
local voile = nouveau("Frame", {
	Name = "Voile",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = ENCRE,
	BackgroundTransparency = 0.45,
	BorderSizePixel = 0,
	ZIndex = 0,
}, gui)
voile.Active = false

local f = Style.fenetre(gui, TAILLE, "violet", "Index")
local cadre = f.fenetre
nouveau("Folder", { Name = "Teinte" }, cadre)
nouveau("Folder", { Name = "Bord" }, cadre)
f.titre.Size = UDim2.new(0, 100, 1, -10)

-- Onglets dans le bandeau : actif en bleu cerclé d'or, l'autre bleu nuit (le contrôleur les colore)
local function onglet(nom: string, x: number, image: string, libelle: string)
	local o = nouveau("ImageButton", {
		Name = nom,
		Position = UDim2.fromOffset(x, 16),
		Size = UDim2.fromOffset(0, 28),
		AutomaticSize = Enum.AutomaticSize.X,
		AutoButtonColor = false,
		ZIndex = 5,
	}, cadre)
	coins(o, 9)
	contour(o, ENCRE, 2)
	Style.degrade(o, Style.COULEURS.bleu)
	habille(o)
	-- icône et libellé dans « Contenu » (la liste n'y range pas le liseré)
	local contenu = nouveau("Frame", {
		Name = "Contenu",
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 6,
	}, o)
	nouveau("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 10) }, contenu)
	nouveau("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
	}, contenu)
	nouveau("ImageLabel", {
		Name = "Icone",
		LayoutOrder = 1,
		Size = UDim2.fromOffset(22, 22),
		BackgroundTransparency = 1,
		Image = image,
		ZIndex = 6,
	}, contenu)
	nouveau("TextLabel", {
		Name = "Texte",
		LayoutOrder = 2,
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		FontFace = Style.POLICE,
		TextColor3 = BLANC,
		TextSize = 12,
		Text = Style.majuscules(libelle),
		ZIndex = 6,
	}, contenu)
	-- liseré doré intérieur de l'onglet actif
	local lisere = nouveau("Frame", {
		Name = "Lisere",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -4, 1, -4),
		BackgroundTransparency = 1,
		ZIndex = 6,
	}, o)
	coins(lisere, 7)
	nouveau("UIStroke", { Color = Style.OR, Thickness = 2 }, lisere)
	return o
end
onglet("OngletZones", 140, ICONES.Zones, "Zones")
onglet("OngletLimites", 230, ICONES.Limites, "Limités")

-- Page des zones : liste à défiler, une carte par zone
local largeurPage = TAILLE.X - 12 - 12 - PANNEAU - 12
local pageZones = nouveau("Frame", {
	Name = "PageZones",
	Position = UDim2.fromOffset(12, HAUT),
	Size = UDim2.new(0, largeurPage, 1, -(HAUT + BAS)),
	BackgroundTransparency = 1,
	ZIndex = 2,
}, cadre)
local liste = nouveau("ScrollingFrame", {
	Name = "Liste",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromHex("3A4F86"),
	ScrollingDirection = Enum.ScrollingDirection.Y,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
	ZIndex = 2,
}, pageZones)
nouveau("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, liste)
nouveau("UIPadding", {
	PaddingTop = UDim.new(0, 2),
	PaddingBottom = UDim.new(0, 4),
	PaddingLeft = UDim.new(0, 2),
	PaddingRight = UDim.new(0, 8),
}, liste)

-- Page des limités : vide pour l'instant
local pageLimites = nouveau("Frame", {
	Name = "PageLimites",
	Position = UDim2.fromOffset(12, HAUT),
	Size = UDim2.new(0, largeurPage, 1, -(HAUT + BAS)),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 2,
}, cadre)
local vide = texte("Vide", Style.GRIS_TEXTE, 14, {
	Position = UDim2.fromOffset(20, 0),
	Size = UDim2.new(1, -40, 1, 0),
	TextWrapped = true,
	FontFace = Style.POLICE_TEXTE,
	Text = "Les animaux limités arriveront avec les événements.",
}, pageLimites)
vide.UIStroke.Enabled = false

-- Total débloqué, centré en bas (chiffres en or, posés par le contrôleur en texte riche)
local debloque = nouveau("Frame", {
	Name = "Debloque",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -8),
	Size = UDim2.fromOffset(300, 16),
	BackgroundTransparency = 1,
}, cadre)
texte("Texte", Style.GRIS_TEXTE, 12, {
	Size = UDim2.fromScale(1, 1),
	RichText = true,
	Text = "Débloqué : 0/80",
}, debloque).UIStroke.Enabled =
	false

-- Panneau de droite : fond sombre, animal choisi puis récompense de la zone
local xPanneau = TAILLE.X - 12 - PANNEAU
local panneau = nouveau("Frame", {
	Name = "Panneau",
	Position = UDim2.fromOffset(xPanneau, HAUT),
	Size = UDim2.new(0, PANNEAU, 1, -(HAUT + BAS)),
	BackgroundColor3 = ENCRE,
	BackgroundTransparency = 0.55,
	ZIndex = 2,
}, cadre)
coins(panneau, 12)
local interieur = PANNEAU - 20

local detail = nouveau("Frame", {
	Name = "Detail",
	Position = UDim2.fromOffset(xPanneau + 10, HAUT + 10),
	Size = UDim2.fromOffset(interieur, 140),
	BackgroundTransparency = 1,
	ZIndex = 3,
}, cadre)
local halo = nouveau("Frame", {
	Name = "Halo",
	Size = UDim2.new(1, 0, 0, 96),
	BackgroundTransparency = 1,
	ZIndex = 3,
}, detail)
coins(halo, 12)
nouveau("UIStroke", { Color = Color3.fromHex("FFB020"), Thickness = 8, Transparency = 0.6 }, halo)
local vignette = nouveau("Frame", {
	Name = "Vignette",
	Size = UDim2.new(1, 0, 0, 96),
	BackgroundColor3 = BLANC,
	ZIndex = 4,
}, detail)
coins(vignette, 10)
contour(vignette, BLANC, 3)
habille(vignette)
nouveau(
	"UIGradient",
	{ Name = "Degrade", Rotation = 90, Color = ColorSequence.new(BLANC, Color3.fromHex("FFB020")) },
	vignette
)
nouveau("ViewportFrame", {
	Name = "Vue",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Ambient = Color3.fromRGB(200, 200, 200),
	LightDirection = Vector3.new(-1, -1, -1),
	ZIndex = 5,
}, vignette)
texte("Nom", BLANC, 16, {
	Position = UDim2.fromOffset(0, 104),
	Size = UDim2.new(1, 0, 0, 18),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	Text = "???",
	ZIndex = 4,
}, detail).UIStroke.Enabled =
	false
local rarete = nouveau("TextLabel", {
	Name = "Rarete",
	Position = UDim2.fromOffset(0, 126),
	Size = UDim2.fromOffset(0, 14),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = Color3.fromHex("FFB020"),
	FontFace = Style.POLICE,
	TextColor3 = ENCRE,
	TextSize = 10,
	Text = "LÉGENDAIRE",
	ZIndex = 4,
}, detail)
coins(rarete, 6)
habille(rarete)
nouveau("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, rarete)

-- Pointillés au-dessus de la récompense
local yRecompense = 370 - BAS - 10 - 34 - 6 - 44
local pointilles = nouveau("Frame", {
	Name = "Pointilles",
	Position = UDim2.fromOffset(xPanneau + 10, yRecompense - 8),
	Size = UDim2.fromOffset(interieur, 2),
	BackgroundTransparency = 1,
	ZIndex = 3,
}, cadre)
for i = 0, math.floor(interieur / 10) - 1 do
	nouveau("Frame", {
		Name = "Trait",
		Position = UDim2.fromOffset(i * 10, 0),
		Size = UDim2.fromOffset(6, 2),
		BackgroundColor3 = Color3.fromHex("3A4F86"),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, pointilles)
end

local recompense = nouveau("Frame", {
	Name = "Recompense",
	Position = UDim2.fromOffset(xPanneau + 10, yRecompense),
	Size = UDim2.fromOffset(interieur, 44),
	BackgroundTransparency = 1,
	ZIndex = 3,
}, cadre)
texte("Nom", Style.OR, 11, {
	Size = UDim2.new(1, 0, 0, 14),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Récompense",
	ZIndex = 4,
}, recompense).UIStroke.Enabled =
	false
texte("Bonus", Style.ARGENT, 11, {
	Position = UDim2.fromOffset(0, 16),
	Size = UDim2.new(1, 0, 0, 28),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	TextWrapped = true,
	FontFace = Style.POLICE_TEXTE,
	Text = "",
	ZIndex = 4,
}, recompense).UIStroke.Enabled =
	false

local recuperer, _, libelle = Style.bouton("Recuperer", "vert", {
	Position = UDim2.fromOffset(xPanneau + 10, 370 - BAS - 10 - 34),
	Size = UDim2.fromOffset(interieur, 34),
	ZIndex = 4,
}, 15, cadre)
libelle.Text = "VERROUILLÉ"
libelle.ZIndex = 6
recuperer:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 12)
recuperer:FindFirstChildOfClass("UIStroke").Thickness = 3

-- Modèle d'une carte de zone (caché)
local ligne = nouveau("Frame", {
	Name = "ModeleZone",
	Visible = false,
	Size = UDim2.new(1, 0, 0, 78),
	BackgroundColor3 = BLANC,
	BackgroundTransparency = 0.94,
	ZIndex = 3,
}, cadre)
coins(ligne, 12)
contour(ligne, ENCRE, 2)
habille(ligne)

-- Case du biome : ciel en dégradé, sol en damier de la couleur de la zone, nom et pourcentage
local biome = nouveau("Frame", {
	Name = "Biome",
	Position = UDim2.fromOffset(6, 6),
	Size = UDim2.new(0, 92, 1, -12),
	BackgroundColor3 = BLANC,
	ClipsDescendants = true,
	ZIndex = 3,
}, ligne)
coins(biome, 9)
contour(biome, ENCRE, 2)
habille(biome)
nouveau("UIGradient", {
	Rotation = 90,
	Color = ColorSequence.new(Color3.fromHex("7CC4F0"), Color3.fromHex("BDE6FF")),
}, biome)
local sol = nouveau("Frame", {
	Name = "Sol",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.fromScale(0, 1),
	Size = UDim2.fromScale(1, 0.45),
	BackgroundColor3 = Color3.fromHex("3FB56A"),
	BorderSizePixel = 0,
	ZIndex = 3,
}, biome)
for colonne = 0, 7 do
	for rangee = 0, 2 do
		if (colonne + rangee) % 2 == 0 then
			nouveau("Frame", {
				Name = "Carreau",
				Position = UDim2.new(colonne / 8, 0, rangee / 3, 0),
				Size = UDim2.new(1 / 8, 0, 1 / 3, 0),
				BackgroundColor3 = Color3.fromHex("6BD38A"),
				BorderSizePixel = 0,
				ZIndex = 3,
			}, sol)
		end
	end
end
-- Illustration du monde (posée par EcranIndex, liste VIGNETTES) par-dessus le ciel et le damier,
-- qui restent si elle manque ; ombre en bas pour lire le nom et le pourcentage
nouveau("ImageLabel", {
	Name = "Image",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ScaleType = Enum.ScaleType.Crop,
	Image = "",
	ZIndex = 4,
}, biome)
local ombre = nouveau("Frame", {
	Name = "Ombre",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.fromScale(0, 1),
	Size = UDim2.fromScale(1, 0.55),
	BackgroundColor3 = Color3.fromHex("07122B"),
	BorderSizePixel = 0,
	ZIndex = 5,
}, biome)
nouveau("UIGradient", {
	Rotation = 90,
	Transparency = NumberSequence.new(1, 0.25),
}, ombre)
texte("Nom", BLANC, 13, {
	Position = UDim2.fromOffset(6, 0),
	Size = UDim2.new(1, -10, 1, -18),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Bottom,
	TextScaled = true,
	Text = "Zone",
	ZIndex = 6,
}, biome)
nouveau("UITextSizeConstraint", { MaxTextSize = 13 }, biome.Nom)
texte("Pourcent", Style.OR, 11, {
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 6, 1, -3),
	Size = UDim2.new(1, -10, 0, 14),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "0 %",
	ZIndex = 6,
}, biome)

-- Grille de huit animaux (34 de haut, 4 d'écart)
local grille = nouveau("Frame", {
	Name = "Grille",
	Position = UDim2.fromOffset(106, 6),
	Size = UDim2.new(1, -112, 0, 34),
	BackgroundTransparency = 1,
	ZIndex = 3,
}, ligne)
nouveau("UIGridLayout", {
	CellSize = UDim2.new(1 / 8, -4, 1, 0),
	CellPadding = UDim2.fromOffset(4, 0),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, grille)
for rang = 1, 8 do
	local case = nouveau("ImageButton", {
		Name = "Case" .. rang,
		LayoutOrder = rang,
		BackgroundColor3 = CASE_VIDE,
		AutoButtonColor = false,
		ZIndex = 4,
	}, grille)
	coins(case, 7)
	contour(case, Color3.fromHex("2A3A6A"), 2)
	habille(case)
	nouveau("UIGradient", {
		Name = "Degrade", -- blanc → rareté quand l'animal est trouvé (activé par le contrôleur)
		Rotation = 90,
		Enabled = false,
		Color = ColorSequence.new(BLANC, Color3.fromHex("9AA4B2")),
	}, case)
	nouveau("ViewportFrame", {
		Name = "Vue",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(200, 200, 200),
		LightDirection = Vector3.new(-1, -1, -1),
		Visible = false,
		ZIndex = 5,
	}, case)
	texte("Nom", Style.GRIS_TEXTE, 10, {
		Size = UDim2.fromScale(1, 1),
		Text = "???",
		ZIndex = 5,
	}, case).UIStroke.Enabled =
		false
	nouveau("TextLabel", { Name = "Rarete", Visible = false, BackgroundTransparency = 1, Text = "" }, case)
end

-- Barre de progression, compte et coffre
local barre = nouveau("Frame", {
	Name = "Barre",
	Position = UDim2.fromOffset(106, 52),
	Size = UDim2.new(1, -112 - 34 - 34, 0, 14),
	BackgroundColor3 = CASE_VIDE,
	ZIndex = 3,
}, ligne)
coins(barre, 7)
contour(barre, ENCRE, 2)
habille(barre)
local rempli = nouveau("Frame", {
	Name = "Rempli",
	Size = UDim2.fromScale(0, 1),
	BackgroundColor3 = BLANC,
	BorderSizePixel = 0,
	ZIndex = 4,
}, barre)
coins(rempli, 5)
habille(rempli)
nouveau("UIGradient", {
	Rotation = 90,
	Color = ColorSequence.new(Color3.fromHex("6BE89A"), Color3.fromHex("1FB65A")),
}, rempli)
local brillant = nouveau("Frame", {
	Name = "Brillant",
	Position = UDim2.new(0, 3, 0, 2),
	Size = UDim2.new(1, -6, 0.4, 0),
	BackgroundColor3 = BLANC,
	BackgroundTransparency = 0.6,
	BorderSizePixel = 0,
	ZIndex = 5,
}, rempli)
coins(brillant, 4)
-- compte « 5/8 » à droite de la barre (lu par le contrôleur sous Barre.Texte)
local compte = texte("Texte", BLANC, 11, {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(1, 6, 0.5, 0),
	Size = UDim2.fromOffset(28, 14),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "0/8",
	ZIndex = 5,
}, barre)
compte.UIStroke.Enabled = false
nouveau("ImageLabel", {
	Name = "Coffre",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -6, 0, 59),
	Size = UDim2.fromOffset(29, 29),
	BackgroundTransparency = 1,
	Image = ICONES.Coffre,
	ZIndex = 4,
}, ligne)

return "EcranIndex construit (maquette 9 de la planche Jackpot)"
