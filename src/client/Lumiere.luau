-- Lumiere : effets de lumière et fondus de couleur très légers ajoutés aux menus, à l'exécution (HUD.md).
-- Rien n'est construit dans StarterGui : tout est ajouté côté client aux écrans de la liste ECRANS, y compris aux
-- cartes clonées plus tard (elles héritent des effets de leur modèle). Chaque écran a une couleur d'accent, celle
-- de son bandeau, qui teinte légèrement le fond gris.
--   Fenêtre (Cadre ou Fenetre) : lueur colorée qui respire autour, voile de l'accent en haut, d'une teinte voisine en
--   bas, fond qui fraîchit vers le bas.
--   Bandeau : reflet en haut, éclat de lumière qui le traverse de temps en temps, titre légèrement teinté.
--   Fonds sombres (cartes, pastilles, cases, boutons du HUD) : voile à peine teinté, reflet discret en haut.
--   Fonds colorés (boutons, lots, étiquettes) : reflet brillant en haut, éclat au survol.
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
local FENETRES = { Cadre = true, Fenetre = true }
local IGNORES = { Trait = true, TraitGauche = true, TraitDroit = true, Curseur = true, Bas = true }
local AJOUTS = { Reflet = true, Balayage = true, Rayon = true, Teinte = true, Lueur = true, Couche = true, Bord = true }

local BLANC = Color3.new(1, 1, 1)
local FROID = Color3.new(0.8, 0.83, 0.95) -- bas des fonds sombres

local LUEUR_TAILLE, LUEUR_COUCHES = 26, 8

local survolsBranches = setmetatable({}, { __mode = "k" })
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
-- (de la même valeur pour tous, l'ordre entre eux ne change pas).
local function zDessous(o: GuiObject): number
	local z = o.ZIndex
	local min = math.huge
	for _, e in o:GetChildren() do
		if e:IsA("GuiObject") and not AJOUTS[e.Name] then
			min = math.min(min, e.ZIndex)
		end
	end
	if min <= z then
		for _, e in o:GetChildren() do
			if e:IsA("GuiObject") and not AJOUTS[e.Name] then
				e.ZIndex += z + 1 - min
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

-- Éclat : rayon de lumière qui traverse l'objet de gauche à droite, rogné par un cadre qui coupe ce qui dépasse.
-- Le rayon est fait de trois bandes blanches superposées, de plus en plus étroites (opacité au centre : force) : un
-- dégradé sur un petit cadre ou en bande étroite s'efface presque entièrement à l'affichage.
local function balayage(o: GuiObject, largeur: number, force: number, z: number): Frame
	local f = o:FindFirstChild("Balayage")
	if not f then
		f = nouveau("Frame", {
			Name = "Balayage",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			ZIndex = z,
		}, o)
		local rayon = nouveau("Frame", {
			Name = "Rayon",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(-largeur, 0.5),
			Size = UDim2.fromScale(largeur, 1),
			BackgroundTransparency = 1,
			ZIndex = z,
		}, f)
		local t = (1 - force) ^ (1 / 3)
		for _, l in { 1, 0.6, 0.25 } do
			nouveau("Frame", {
				Name = "Couche",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(l, 1),
				BackgroundColor3 = BLANC,
				BackgroundTransparency = t,
				BorderSizePixel = 0,
				ZIndex = z,
			}, rayon)
		end
	end
	return (f :: Frame):FindFirstChild("Rayon") :: Frame
end

local function eclat(rayon: Frame, duree: number)
	local l = rayon.Size.X.Scale
	rayon.Position = UDim2.fromScale(-l, 0.5)
	TweenService:Create(rayon, TweenInfo.new(duree, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
		Position = UDim2.fromScale(1 + l, 0.5),
	}):Play()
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
				eclat(rayon, 1)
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
		eclat(rayon, 0.5)
	end)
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
	eclatRegulier(balayage(o, 0.12, 0.6, z), ecran, 4)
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
		if ACCENTS_BOUTONS[o.Name] then
			eclatRegulier(balayage(o, 0.4, 0.3, z), ecran, 7)
		end
	elseif v > 0.9 and s < 0.15 then
		return -- fond blanc ou crème : rien à éclairer
	else
		reflet(o, 0.3, z)
		if o:IsA("GuiButton") then
			eclatAuSurvol(o, balayage(o, 0.35, 0.55, z))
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
