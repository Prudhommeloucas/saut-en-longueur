-- Lumiere : effets de lumière et fondus de couleur très légers ajoutés aux menus, à l'exécution (HUD.md).
-- Rien n'est construit dans StarterGui : tout est ajouté côté client aux écrans de la liste ECRANS, y compris aux
-- cartes clonées plus tard (elles héritent des effets de leur modèle). Chaque écran a une couleur d'accent, celle
-- de son bandeau, qui teinte légèrement le fond gris.
--   Fenêtre (Cadre ou Fenetre) : lueur colorée qui respire autour, voile de l'accent en haut, d'une teinte voisine en
--   bas, fond qui fraîchit vers le bas.
--   Bandeau : reflet en haut, éclat de lumière qui le traverse de temps en temps, titre légèrement teinté.
--   Fonds sombres (cartes, pastilles, cases, boutons du HUD) : voile à peine teinté, reflet discret en haut.
--   Fonds colorés (boutons, lots, étiquettes) : reflet brillant en haut, éclat au survol (pas dans le HUD).
--   HUD : seul le bouton Boutique a un éclat, qui repasse régulièrement.
--   Boutique : projecteur qui tourne derrière l'icône de chaque lot et de chaque passe.
local TweenService = game:GetService("TweenService")

local Lumiere = {}

local DEFAUT = Color3.fromHex("6A8CFF") -- accent des écrans sans bandeau
-- Écrans embellis ; accent : celui donné ici, sinon la couleur du bandeau
local ECRANS = {
	HudPrincipal = true,
	BarreSacADos = true,
	PanneauPuissance = true,
	EcranAnimaux = true,
	EcranIndex = true,
	EcranBoutique = true,
	EcranVente = true,
	EcranChaussures = true,
}
local ACCENTS_ECRANS = {
	PanneauPuissance = Color3.fromHex("FF6A5A"),
}
-- Les boutons du HUD prennent l'accent de la fenêtre qu'ils ouvrent
local ACCENTS_BOUTONS = {
	Index = Color3.fromHex("9B3BE0"),
	Boutique = Color3.fromHex("FF8A1A"),
	Animaux = Color3.fromHex("D63AD9"),
}
-- Écrans du HUD : pas d'éclat au survol, seulement l'éclat régulier des boutons de ECLATS_HUD
local HUD = { HudPrincipal = true, BarreSacADos = true }
local ECLATS_HUD = { Boutique = true }
-- Cartes de la boutique avec un projecteur derrière l'objet nommé (modèles et clones)
local PROJECTEURS = { ModeleLot = "Icone", Lot = "Icone", ModelePasse = "Rond", Passe = "Rond" }
local FENETRES = { Cadre = true, Fenetre = true }
local IGNORES = { Trait = true, TraitGauche = true, TraitDroit = true, Curseur = true, Bas = true }
local AJOUTS = {
	Reflet = true,
	Balayage = true,
	Rayon = true,
	Teinte = true,
	Lueur = true,
	Couche = true,
	Bord = true,
	Projecteur = true,
	Faisceau = true,
}

local BLANC = Color3.new(1, 1, 1)
local FROID = Color3.new(0.8, 0.83, 0.95) -- bas des fonds sombres

local LUEUR_TAILLE, LUEUR_COUCHES = 26, 8
local INCLINAISON = 20 -- degrés du rayon de l'éclat
local PROJECTEUR_TOUR, PROJECTEUR_FAISCEAUX = 9, 4 -- secondes par tour, barres (deux faisceaux chacune)

local survolsBranches = setmetatable({}, { __mode = "k" })
local tournent = setmetatable({}, { __mode = "k" })
local jetons = setmetatable({}, { __mode = "k" })
local boucles = setmetatable({}, { __mode = "k" })

local function nouveau(classe: string, props: { [string]: any }, parent: Instance?): any
	local o = Instance.new(classe)
	for k, v in props do
		o[k] = v
	end
	o.Parent = parent
	return o
end

local function transparence(points: { { number } }): NumberSequence
	local t = {}
	for _, p in points do
		table.insert(t, NumberSequenceKeypoint.new(p[1], p[2]))
	end
	return NumberSequence.new(t)
end

-- Teinte voisine de l'accent (un peu plus loin sur le cercle des couleurs)
local function voisine(c: Color3): Color3
	local h, s, v = c:ToHSV()
	return Color3.fromHSV((h - 0.09) % 1, s, v)
end

local function rayonDe(o: GuiObject): UDim
	local c = o:FindFirstChildOfClass("UICorner")
	return if c then c.CornerRadius else UDim.new(0, 0)
end

-- ZIndex des calques posés sur le fond de l'objet. Un enfant dont le ZIndex est plus bas que celui de son parent est
-- dessiné sous le fond du parent : les calques prennent le ZIndex de l'objet, et son contenu est décalé au-dessus
-- (de la même valeur pour tout le contenu et ses descendants, l'ordre entre eux ne change pas).
local function zDessous(o: GuiObject): number
	local z = o.ZIndex
	local min = math.huge
	for _, e in o:GetChildren() do
		if e:IsA("GuiObject") and not AJOUTS[e.Name] then
			min = math.min(min, e.ZIndex)
		end
	end
	if min <= z then
		-- chaque enfant monte avec tous ses descendants : un descendant resté plus bas passerait sous le fond
		local d = z + 1 - min
		for _, e in o:GetChildren() do
			if e:IsA("GuiObject") and not AJOUTS[e.Name] then
				e.ZIndex += d
				for _, sous in e:GetDescendants() do
					if sous:IsA("GuiObject") then
						sous.ZIndex += d
					end
				end
			end
		end
	end
	return z
end

local function couleurDe(o: GuiObject): Color3
	local g = o:FindFirstChildOfClass("UIGradient")
	if g and o.BackgroundColor3 == BLANC then
		local k = g.Color.Keypoints
		return k[#k].Value
	end
	return o.BackgroundColor3
end

-- Reflet : lumière blanche venue d'en haut, sur la moitié supérieure
local function reflet(o: GuiObject, force: number, z: number)
	if o:FindFirstChild("Reflet") then
		return
	end
	local f = nouveau("Frame", {
		Name = "Reflet",
		Size = UDim2.fromScale(1, 0.55),
		BackgroundColor3 = BLANC,
		BorderSizePixel = 0,
		ZIndex = z,
	}, o)
	nouveau("UICorner", { CornerRadius = rayonDe(o) }, f)
	nouveau("UIGradient", { Rotation = 90, Transparency = transparence({ { 0, 1 - force }, { 1, 1 } }) }, f)
end

-- Éclat : rayon de lumière incliné qui traverse l'objet de gauche à droite. Il est rogné par un CanvasGroup aux
-- coins de l'objet (ClipsDescendants ne suit pas les coins arrondis ni les objets tournés), caché entre deux passages.
-- Le rayon est fait de deux bandes pleines aux bords nets, une large et une fine : un dégradé sur un petit cadre ou en
-- bande étroite s'efface presque entièrement à l'affichage.
local function balayage(o: GuiObject, largeur: number, force: number, z: number): Frame
	local f = o:FindFirstChild("Balayage")
	if not f then
		f = nouveau("CanvasGroup", {
			Name = "Balayage",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = z,
		}, o)
		nouveau("UICorner", { CornerRadius = rayonDe(o) }, f)
		local rayon = nouveau("Frame", {
			Name = "Rayon",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(-1, 0.5),
			Size = UDim2.fromScale(largeur, 1),
			BackgroundTransparency = 1,
		}, f)
		for _, bande in { { 0.36, 0.62, 1 - force }, { 0.9, 0.16, 1 - force * 0.75 } } do
			nouveau("Frame", {
				Name = "Couche",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(bande[1], 0.5),
				Size = UDim2.fromScale(bande[2], 3),
				Rotation = INCLINAISON, -- chaque bande tourne : un parent tourné ne fait pas tourner ses enfants
				BackgroundColor3 = BLANC,
				BackgroundTransparency = bande[3],
				BorderSizePixel = 0,
			}, rayon)
		end
	end
	return (f :: CanvasGroup):FindFirstChild("Rayon") :: Frame
end

local function eclat(rayon: Frame, duree: number)
	local groupe = rayon.Parent :: CanvasGroup
	local taille = groupe.AbsoluteSize
	if taille.X <= 0 then
		return
	end
	-- au départ et à l'arrivée, le rayon incliné est tout entier hors de l'objet
	local marge = rayon.Size.X.Scale + taille.Y * math.tan(math.rad(INCLINAISON)) / taille.X
	local jeton = {}
	jetons[rayon] = jeton
	rayon.Position = UDim2.fromScale(-marge, 0.5)
	groupe.Visible = true
	local t = TweenService:Create(rayon, TweenInfo.new(duree, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
		Position = UDim2.fromScale(1 + marge, 0.5),
	})
	t.Completed:Connect(function()
		if jetons[rayon] == jeton then
			groupe.Visible = false
		end
	end)
	t:Play()
end

-- Éclat qui repasse régulièrement tant que l'écran est affiché
local function eclatRegulier(rayon: Frame, ecran: ScreenGui, pause: number)
	if boucles[rayon] then
		return
	end
	boucles[rayon] = true
	task.spawn(function()
		task.wait(math.random() * pause)
		while rayon.Parent do
			if ecran.Enabled then
				eclat(rayon, 0.9)
			end
			task.wait(pause + math.random())
		end
	end)
end

local function eclatAuSurvol(b: GuiButton, rayon: Frame)
	if survolsBranches[b] then
		return
	end
	survolsBranches[b] = true
	b.MouseEnter:Connect(function()
		eclat(rayon, 0.45)
	end)
end

-- Projecteur : faisceaux de lumière qui tournent derrière l'objet nommé de la carte. Chaque barre passe par le
-- centre (deux faisceaux) et s'efface vers ses bouts ; toutes tournent autour du même centre.
local function projecteur(carte: GuiObject, nomCible: string, z: number)
	local cible = carte:FindFirstChild(nomCible)
	if not (cible and cible:IsA("GuiObject")) then
		return
	end
	local p = carte:FindFirstChild("Projecteur")
	if not p then
		local a, t = cible.AnchorPoint, cible.Size
		local cote = math.max(t.X.Offset, t.Y.Offset) * 1.45
		p = nouveau("Frame", {
			Name = "Projecteur",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = cible.Position + UDim2.new(
				t.X.Scale * (0.5 - a.X),
				t.X.Offset * (0.5 - a.X),
				t.Y.Scale * (0.5 - a.Y),
				t.Y.Offset * (0.5 - a.Y)
			),
			Size = UDim2.fromOffset(cote, cote),
			BackgroundTransparency = 1,
			ZIndex = z,
		}, carte)
		-- cœur lumineux
		local coeur = nouveau("Frame", {
			Name = "Faisceau",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.62, 0.62),
			BackgroundColor3 = BLANC,
			BackgroundTransparency = 0.72,
			ZIndex = z,
		}, p)
		nouveau("UICorner", { CornerRadius = UDim.new(1, 0) }, coeur)
		for i = 1, PROJECTEUR_FAISCEAUX do
			local f = nouveau("Frame", {
				Name = "Faisceau",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, if i % 2 == 0 then 0.14 else 0.2),
				Rotation = 180 / PROJECTEUR_FAISCEAUX * (i - 1),
				BackgroundColor3 = BLANC,
				BackgroundTransparency = 0.35,
				BorderSizePixel = 0,
				ZIndex = z,
			}, p)
			nouveau("UIGradient", { Transparency = transparence({ { 0, 1 }, { 0.5, 0 }, { 1, 1 } }) }, f)
		end
	end
	-- les modèles cachés ne tournent pas ; les clones démarrent ici
	if string.sub(carte.Name, 1, 6) == "Modele" then
		return
	end
	for _, f in p:GetChildren() do
		if f:IsA("Frame") and f:FindFirstChildOfClass("UIGradient") and not tournent[f] then
			tournent[f] = true
			TweenService
				:Create(f, TweenInfo.new(PROJECTEUR_TOUR, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), {
					Rotation = f.Rotation + 360,
				})
				:Play()
		end
	end
end

-- Voile : fondu de l'accent vers sa teinte voisine, posé sur le fond (opacités en haut, au milieu, en bas)
local function voile(o: GuiObject, accent: Color3, haut: number, milieu: number, bas: number, z: number)
	if o:FindFirstChild("Teinte") then
		return
	end
	local t = nouveau("Frame", {
		Name = "Teinte",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = BLANC,
		BorderSizePixel = 0,
		ZIndex = z,
	}, o)
	nouveau("UICorner", { CornerRadius = rayonDe(o) }, t)
	nouveau("UIGradient", {
		Rotation = 100,
		Color = ColorSequence.new(accent, voisine(accent)),
		Transparency = transparence({
			{ 0, 1 - haut },
			{ 0.35, 1 - milieu },
			{ 0.65, 1 - milieu },
			{ 1, 1 - bas },
		}),
	}, t)
end

-- Fenêtre : lueur autour (sœur de la fenêtre, dessous), voile coloré dedans
local function fenetre(o: Frame, accent: Color3)
	local sombre = select(3, o.BackgroundColor3:ToHSV()) < 0.4
	if sombre and not o:FindFirstChildOfClass("UIGradient") then
		nouveau("UIGradient", { Rotation = 90, Color = ColorSequence.new(BLANC, FROID) }, o)
	end
	local force = if sombre then 1 else 0.5
	voile(o, accent, 0.3 * force, 0.07 * force, 0.22 * force, zDessous(o))
	-- liseré de lumière à l'intérieur du contour, plus vif en haut
	if not o:FindFirstChild("Bord") then
		local b = nouveau("Frame", {
			Name = "Bord",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -4, 1, -4),
			BackgroundTransparency = 1,
			ZIndex = 100,
		}, o)
		nouveau("UICorner", { CornerRadius = UDim.new(0, math.max(rayonDe(o).Offset - 2, 0)) }, b)
		local trait = nouveau("UIStroke", { Color = BLANC:Lerp(accent, 0.35), Thickness = 1.5 }, b)
		nouveau("UIGradient", {
			Rotation = 90,
			Transparency = transparence({ { 0, 0.25 }, { 0.5, 0.85 }, { 1, 0.6 } }),
		}, trait)
	end
	local parent = o.Parent
	if parent and not parent:FindFirstChild("Lueur") then
		local s = LUEUR_TAILLE
		local a = o.AnchorPoint
		local lueur = nouveau("CanvasGroup", {
			Name = "Lueur",
			AnchorPoint = a,
			Position = o.Position + UDim2.fromOffset(s * (2 * a.X - 1), s * (2 * a.Y - 1)),
			Size = o.Size + UDim2.fromOffset(2 * s, 2 * s),
			BackgroundTransparency = 1,
			ZIndex = o.ZIndex - 1,
			GroupTransparency = 0,
		}, parent)
		local rayon = rayonDe(o).Offset
		for i = 1, LUEUR_COUCHES do
			local d = s * i / LUEUR_COUCHES
			local c = nouveau("Frame", {
				Name = "Couche",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, 2 * (d - s), 1, 2 * (d - s)),
				BackgroundColor3 = accent:Lerp(BLANC, 0.2),
				BackgroundTransparency = 0.8,
				BorderSizePixel = 0,
			}, lueur)
			nouveau("UICorner", { CornerRadius = UDim.new(0, rayon + d) }, c)
		end
		-- la lueur respire
		TweenService:Create(lueur, TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
			GroupTransparency = 0.45,
		}):Play()
	end
end

local function bandeau(o: Frame, ecran: ScreenGui, accent: Color3)
	local z = zDessous(o)
	reflet(o, 0.32, z)
	eclatRegulier(balayage(o, 0.1, 0.65, z), ecran, 4)
	local titre = o:FindFirstChild("Titre")
	if titre and titre:IsA("TextLabel") and not titre:FindFirstChildOfClass("UIGradient") then
		nouveau("UIGradient", { Rotation = 90, Color = ColorSequence.new(BLANC, BLANC:Lerp(accent, 0.3)) }, titre)
	end
end

-- Embellit un objet de l'écran selon sa forme et sa couleur
local function embellir(o: Instance, ecran: ScreenGui, accent: Color3)
	if not (o:IsA("Frame") or o:IsA("GuiButton")) or AJOUTS[o.Name] or IGNORES[o.Name] then
		return
	end
	local parent = o.Parent
	if parent and AJOUTS[parent.Name] then
		return
	end
	if o:IsA("ScrollingFrame") or o.BackgroundTransparency > 0.3 or not o:FindFirstChildOfClass("UICorner") then
		return
	end
	if
		FENETRES[o.Name] and o:FindFirstChild("Bandeau") or (o.Name == "Cadre" and parent and parent.Name == "Groupe")
	then
		fenetre(o :: Frame, accent)
		return
	end
	if o.Name == "Bandeau" then
		bandeau(o :: Frame, ecran, accent)
		return
	end
	if o:IsA("ImageButton") and o.Image ~= "" then
		return
	end
	local couleur = couleurDe(o)
	local _, s, v = couleur:ToHSV()
	local z = zDessous(o)
	if v < 0.4 and s < 0.35 then
		-- fond sombre : dégradé à peine teinté de l'accent (le sien pour un bouton du HUD)
		local a = ACCENTS_BOUTONS[o.Name] or accent
		if not o:FindFirstChildOfClass("UIGradient") then
			nouveau("UIGradient", { Rotation = 90, Color = ColorSequence.new(BLANC:Lerp(a, 0.45), FROID) }, o)
		end
		voile(o, a, 0.16, 0.05, 0.1, z)
		reflet(o, 0.12, z)
		if HUD[ecran.Name] and ECLATS_HUD[o.Name] then
			eclatRegulier(balayage(o, 0.3, 0.45, z), ecran, 5)
		end
	elseif v > 0.9 and s < 0.15 then
		return -- fond blanc ou crème : rien à éclairer
	else
		reflet(o, 0.3, z)
		if o:IsA("GuiButton") and not HUD[ecran.Name] then
			eclatAuSurvol(o, balayage(o, 0.3, 0.65, z))
		end
		if ecran.Name == "EcranBoutique" and PROJECTEURS[o.Name] then
			projecteur(o, PROJECTEURS[o.Name], z)
		end
	end
end

local function accentDe(ecran: ScreenGui): Color3
	local a = ACCENTS_ECRANS[ecran.Name]
	if a then
		return a
	end
	local b = ecran:FindFirstChild("Bandeau", true)
	return if b and b:IsA("GuiObject") then couleurDe(b) else DEFAUT
end

local function suivre(ecran: Instance)
	if not ecran:IsA("ScreenGui") or not ECRANS[ecran.Name] then
		return
	end
	local accent = accentDe(ecran)
	for _, d in ecran:GetDescendants() do
		embellir(d, ecran, accent)
	end
	-- cartes clonées plus tard : leurs effets viennent du modèle, il reste à brancher l'éclat au survol
	ecran.DescendantAdded:Connect(function(d)
		task.defer(embellir, d, ecran, accent)
	end)
end

function Lumiere.demarrer(playerGui: Instance)
	for _, e in playerGui:GetChildren() do
		suivre(e)
	end
	playerGui.ChildAdded:Connect(suivre)
end

return Lumiere
