-- EcranBoutique : boutique en Robux (HUD.md, Monétisation.md). L'écran est construit dans StarterGui
-- (assets/plans/ecran_boutique.luau) ; ce contrôleur y clone une section par famille de lots puis les passes, d'après
-- Config/Boutique. S'ouvre et se ferme par le bouton Boutique du HUD, se ferme par la croix et en mode saut.
-- shortcut: les boutons d'achat et « CADEAU ! » n'envoient rien et les prix viennent de Config/Boutique ; à brancher
-- avec les passes et produits (T-701, T-702 : MarketplaceService, prix lus sur Roblox).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local BoutiqueConfig = require(Config:WaitForChild("Boutique"))
local ChaussuresConfig = require(Config:WaitForChild("Chaussures"))
local Squat = require(Config:WaitForChild("Squat"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Textes = require(Config:WaitForChild("Textes"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))

-- Couleur de l'étiquette d'un lot, selon son texte
local COULEURS_ETIQUETTE = {
	Populaire = Color3.fromHex("1E90FF"),
	["Meilleur prix"] = Color3.fromHex("D63AD9"),
}

-- Graduation des lots (disposition d'après la capture 173103 de inspiration/, avec nos icônes) : dans chaque carte, un
-- tas de petites icônes en fond, qui grossit avec l'offre, et quelques grandes icônes au premier plan. Du plus petit
-- au plus gros ; une section de k lots prend les k derniers niveaux. Chaque composition est ensuite mise à l'échelle
-- pour remplir le même cadre (TAS_CADRE) : toutes prennent la même place, seule la quantité d'icônes change.
-- tas : demi-largeur et hauteur du dôme, nombre et taille de ses icônes ; devant : position (0 à 1 dans la largeur,
-- hauteur du centre depuis le bas de la zone), taille, rotation de chaque grande icône
local NIVEAUX_TAS = {
	{
		tas = { rayonX = 34, rayonY = 44, nombre = 12, taille = 20 },
		devant = { { 0.34, 24, 42, -12 }, { 0.66, 26, 44, 10 } },
	},
	{
		tas = { rayonX = 44, rayonY = 52, nombre = 24, taille = 20 },
		devant = { { 0.27, 22, 36, -14 }, { 0.5, 26, 40, 2 }, { 0.73, 22, 36, 13 } },
	},
	{
		tas = { rayonX = 52, rayonY = 60, nombre = 38, taille = 21 },
		devant = { { 0.2, 20, 32, -16 }, { 0.4, 24, 36, -5 }, { 0.6, 24, 36, 6 }, { 0.8, 20, 32, 15 } },
	},
	{
		tas = { rayonX = 58, rayonY = 64, nombre = 56, taille = 21 },
		devant = {
			{ 0.15, 18, 30, -16 },
			{ 0.33, 22, 34, -7 },
			{ 0.67, 22, 34, 8 },
			{ 0.85, 18, 30, 16 },
			{ 0.5, 28, 38, 0 },
		},
	},
}
local TAS_LARGEUR, TAS_HAUTEUR, TAS_BAS = 116, 84, 90 -- zone du tas dans la carte (bas à 90 points du haut)
local TAS_CADRE = Vector2.new(94, 66) -- place que prend chaque composition, la même pour tous les lots
local TAS_MARGE_BAS = 5 -- remonte la composition au milieu de la place libre, entre l'étiquette et la valeur
local TAS_SOCLE = 14 -- le dôme commence un peu au-dessus du bas, derrière les grandes icônes
local TAS_OMBRE = 0.72 -- base du dôme assombrie à 72 %, sommet à sa couleur : lumière venue du haut

local EcranBoutique = {}

local joueur = Players.LocalPlayer
local valeurs: { { texte: TextLabel, section: any, lot: any } } = {} -- textes de valeur, recalculés à l'ouverture

local gui: ScreenGui
local cadre: Frame
local liste: ScrollingFrame
local ordre = 0

local function degrade(objet: GuiObject, couleurs: { string })
	(objet:FindFirstChildOfClass("UIGradient") :: UIGradient).Color =
		ColorSequence.new(Color3.fromHex(couleurs[1]), Color3.fromHex(couleurs[2]))
end

local function ajouter(modele: string): any
	ordre += 1
	local o = cadre[modele]:Clone()
	o.Name = string.sub(modele, 7) -- « ModeleLot » → « Lot »
	o.LayoutOrder = ordre
	o.Visible = true
	return o
end

local function titre(texte: string)
	local s = ajouter("ModeleSection")
	s.Pastille.Titre.Text = texte
	s.Parent = liste
end

local function grille(largeur: number, hauteur: number): Frame
	local g = ajouter("ModeleGrille")
	g.UIGridLayout.CellSize = UDim2.fromOffset(largeur, hauteur)
	g.Parent = liste
	return g
end

local function piece(zone: Frame, image: string, x: number, y: number, taille: number, rotation: number, z: number)
	local p = Instance.new("ImageLabel")
	p.Name = "Piece"
	p.AnchorPoint = Vector2.new(0.5, 0.5)
	p.Position = UDim2.fromOffset(x, y)
	p.Size = UDim2.fromOffset(taille, taille)
	p.Rotation = rotation
	p.BackgroundTransparency = 1
	p.Image = image
	p.ZIndex = z
	p.Parent = zone
	return p
end

-- Suite de Halton : points répartis sans régularité visible, toujours les mêmes d'une ouverture à l'autre
local function halton(i: number, base: number): number
	local f, r = 1, 0
	while i > 0 do
		f /= base
		r += f * (i % base)
		i = i // base
	end
	return r
end

-- Remplace l'icône d'un lot par sa composition : dôme de petites icônes en vrac (celles du bas devant celles du haut,
-- plus sombres vers la base), puis les grandes icônes au premier plan
local function poserTas(carte: Frame, image: string, niveau: { [string]: any })
	local icone = carte:FindFirstChild("Icone") :: ImageLabel
	icone.Image = image
	icone.Visible = false
	local zone = Instance.new("Frame")
	zone.Name = "Tas"
	zone.AnchorPoint = Vector2.new(0.5, 1)
	zone.Position = UDim2.new(0.5, 0, 0, TAS_BAS)
	zone.Size = UDim2.fromOffset(TAS_LARGEUR, TAS_HAUTEUR)
	zone.BackgroundTransparency = 1
	zone.ZIndex = icone.ZIndex

	-- 1. la composition à sa taille naturelle : dôme en fond (du haut vers le bas, pour que le bas passe devant),
	-- puis les grandes icônes au premier plan
	local t = niveau.tas
	local base = TAS_HAUTEUR - TAS_SOCLE
	local points = {}
	local i = 0
	while #points < t.nombre and i < 1000 do
		i += 1
		local u, v = halton(i, 2) * 2 - 1, halton(i, 3)
		if u * u + v * v <= 1 then -- dans le dôme, rétréci d'une demi-icône pour que le contour reste rond
			local x = TAS_LARGEUR / 2 + u * (t.rayonX - t.taille * 0.35)
			local y = base - t.taille * 0.4 - v * (t.rayonY - t.taille * 0.6)
			table.insert(points, { x = x, y = y, hauteur = v, n = i })
		end
	end
	table.sort(points, function(a, b)
		return a.y < b.y
	end)
	local pieces = {}
	for _, p in points do
		local lumiere = TAS_OMBRE + (1 - TAS_OMBRE) * p.hauteur
		table.insert(pieces, {
			x = p.x,
			y = p.y,
			taille = t.taille * (0.9 + (p.n * 7 % 5) * 0.05),
			rotation = (p.n * 53) % 61 - 30,
			z = 1,
			couleur = Color3.new(lumiere, lumiere, lumiere),
		})
	end
	for _, d in niveau.devant do
		table.insert(pieces, { x = TAS_LARGEUR * d[1], y = TAS_HAUTEUR - d[2], taille = d[3], rotation = d[4], z = 2 })
	end

	-- 2. mise à l'échelle : chaque composition remplit le même cadre, centrée et posée sur le bas de la zone
	local gauche, droite, haut, bas = math.huge, -math.huge, math.huge, -math.huge
	for _, p in pieces do
		gauche = math.min(gauche, p.x - p.taille / 2)
		droite = math.max(droite, p.x + p.taille / 2)
		haut = math.min(haut, p.y - p.taille / 2)
		bas = math.max(bas, p.y + p.taille / 2)
	end
	local echelle = math.min(TAS_CADRE.X / (droite - gauche), TAS_CADRE.Y / (bas - haut))
	local milieu = (gauche + droite) / 2
	for _, p in pieces do
		local x = TAS_LARGEUR / 2 + (p.x - milieu) * echelle
		local y = TAS_HAUTEUR - TAS_MARGE_BAS - (bas - p.y) * echelle
		local o = piece(zone, image, x, y, p.taille * echelle, p.rotation, zone.ZIndex + p.z)
		if p.couleur then
			o.ImageColor3 = p.couleur
		end
	end
	zone.Parent = carte
end

-- Prix de la prochaine paire de chaussures (la dernière si le joueur les a toutes)
local function prixProchainePaire(): number
	local portee = joueur:GetAttribute("Chaussures") or ChaussuresConfig.DEPART
	local paires = ChaussuresConfig.PAIRES
	for i, p in paires do
		if p.id == portee then
			return paires[math.min(i + 1, #paires)].prix
		end
	end
	return paires[math.min(2, #paires)].prix
end

-- Niveaux de squat gagnés avec `sueur` en partant du niveau n (sueur par niveau en suite géométrique)
local function niveauxGagnes(n: number, sueur: number): number
	local r = Squat.CROISSANCE_NIVEAU
	return math.floor(math.log(1 + sueur * (r - 1) / Squat.sueurNiveau(n)) / math.log(r))
end

-- Valeur d'un lot pour ce joueur (Config/Boutique). Les attributs RevenuParSeconde, NiveauSquat et NiveauCage
-- manquent tant que l'enclos et le squat ne les posent pas : on compte alors 0 revenu, le niveau 1 et la cage 1.
local function valeurLot(section: any, lot: any): string
	if section.valeur == "Argent" then
		local revenu = joueur:GetAttribute("RevenuParSeconde") or 0
		local minimum = prixProchainePaire() * lot.secondes / BoutiqueConfig.SECONDES_MINIMUM_CHAUSSURES
		return string.format(Textes.BOUTIQUE_VALEUR_ARGENT, Nombres.abreger(math.max(revenu * lot.secondes, minimum)))
	elseif section.valeur == "Puissance" then
		-- rythme d'un joueur qui touche les pastilles : boost pendant BOOST_DUREE sur chaque intervalle moyen
		local intervalle = (Squat.PASTILLE_MIN + Squat.PASTILLE_MAX) / 2
		local rythme = 1 + (Squat.BOOST_VITESSE - 1) * math.min(Squat.BOOST_DUREE / intervalle, 1)
		local cage = joueur:GetAttribute("NiveauCage") or 1
		local sueur = lot.secondes / Squat.INTERVALLE * rythme * Squat.sueurRepetition(cage)
		local niveaux = niveauxGagnes(joueur:GetAttribute("NiveauSquat") or 1, sueur)
		return string.format(Textes.BOUTIQUE_VALEUR_PUISSANCE, Nombres.abreger(niveaux * Squat.PUISSANCE_PAR_NIVEAU))
	end
	return string.format(Textes.BOUTIQUE_VALEUR_SAUTS, Nombres.abreger(lot.sauts))
end

local function majValeurs()
	for _, v in valeurs do
		v.texte.Text = valeurLot(v.section, v.lot)
	end
end

local function construire()
	for _, section in BoutiqueConfig.LOTS do
		titre(section.titre)
		local g = grille(124, 156)
		for i, l in section.lots do
			local c = ajouter("ModeleLot")
			degrade(c, section.couleurs)
			local niveau = NIVEAUX_TAS[math.max(#NIVEAUX_TAS - #section.lots + i, 1)]
			poserTas(c, BoutiqueConfig.ICONES[section.icone], niveau)
			table.insert(valeurs, { texte = c.Quantite.Texte, section = section, lot = l })
			c.Acheter.Texte.Text = string.format(Textes.BOUTIQUE_PRIX, l.prix)
			c.Etiquette.Visible = l.etiquette ~= nil
			if l.etiquette then
				c.Etiquette.Texte.Text = l.etiquette
				c.Etiquette.BackgroundColor3 = COULEURS_ETIQUETTE[l.etiquette] or c.Etiquette.BackgroundColor3
			end
			c.Parent = g
		end
	end
	titre(Textes.BOUTIQUE_PASSES)
	local g = grille(256, 122)
	for _, p in BoutiqueConfig.PASSES do
		local c = ajouter("ModelePasse")
		degrade(c, p.couleurs)
		c.Nom.Text = p.nom
		c.Description.Text = p.description
		c.Rond.Icone.Image = BoutiqueConfig.ICONES[p.icone]
		c.Acheter.Texte.Text = string.format(Textes.BOUTIQUE_PRIX, p.prix)
		c.Parent = g
	end
end

local function fermer()
	Interface.fermer(gui)
end

function EcranBoutique.demarrer()
	gui = Interface.ecran("EcranBoutique")
	local groupe = gui:WaitForChild("Groupe")
	Interface.suivreEchelle(groupe:WaitForChild("Echelle") :: UIScale)
	cadre = groupe:WaitForChild("Cadre") :: Frame
	liste = cadre:WaitForChild("Liste") :: ScrollingFrame
	cadre:WaitForChild("ModelePasse")
	construire()
	majValeurs()

	local hud = Interface.ecran("HudPrincipal")
	local bouton = hud:WaitForChild("Gauche"):WaitForChild("Boutique") :: GuiButton
	bouton.Activated:Connect(function()
		if gui.Enabled then
			fermer()
		else
			liste.CanvasPosition = Vector2.zero
			majValeurs()
			Interface.ouvrir(gui, nil, bouton)
		end
	end)
	hud:GetPropertyChangedSignal("Enabled"):Connect(function()
		if not hud.Enabled then
			fermer()
		end
	end)
	cadre.Bandeau.Fermer.Activated:Connect(fermer)
end

return EcranBoutique
