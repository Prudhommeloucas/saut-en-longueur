-- EcranBoutique : boutique en Robux (HUD.md, Monétisation.md). L'écran est construit dans StarterGui
-- (assets/plans/ecran_boutique.luau) ; ce contrôleur y clone une section par famille de lots puis les passes, d'après
-- Config/Boutique. S'ouvre et se ferme par le bouton Boutique du HUD, se ferme par la croix et en mode saut.
-- shortcut: les boutons d'achat et « CADEAU ! » n'envoient rien et les prix viennent de Config/Boutique ; à brancher
-- avec les passes et produits (T-701, T-702 : MarketplaceService, prix lus sur Roblox).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local BoutiqueConfig = require(Config:WaitForChild("Boutique"))
local Textes = require(Config:WaitForChild("Textes"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))

-- Couleur de l'étiquette d'un lot, selon son texte
local COULEURS_ETIQUETTE = {
	Populaire = Color3.fromHex("1E90FF"),
	["Meilleur prix"] = Color3.fromHex("D63AD9"),
}

-- Graduation des lots : du plus petit au plus gros, une icône, un petit tas, un tas moyen, une montagne (les sections
-- de trois lots commencent au petit tas). Chaque tas : nombre d'icônes par rangée, du bas vers le haut, et leur taille.
local TAS = {
	{ rangees = { 1 }, taille = 72 },
	{ rangees = { 2, 1 }, taille = 50 },
	{ rangees = { 3, 2, 1 }, taille = 40 },
	{ rangees = { 6, 5, 4, 3, 2, 1 }, taille = 24 },
}
local TAS_LARGEUR, TAS_HAUTEUR, TAS_BAS = 116, 84, 90 -- zone du tas dans la carte (bas à 90 points du haut)

local EcranBoutique = {}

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

-- Remplace l'icône d'un lot par un tas d'icônes : rangées qui se chevauchent, celles du haut posées sur celles du
-- bas, chaque icône un peu tournée et de taille un peu différente
local function poserTas(carte: Frame, image: string, niveau: number)
	local icone = carte:FindFirstChild("Icone") :: ImageLabel
	icone.Image = image
	local tas = TAS[niveau]
	if #tas.rangees == 1 then
		return
	end
	icone.Visible = false
	local zone = Instance.new("Frame")
	zone.Name = "Tas"
	zone.AnchorPoint = Vector2.new(0.5, 1)
	zone.Position = UDim2.new(0.5, 0, 0, TAS_BAS)
	zone.Size = UDim2.fromOffset(TAS_LARGEUR, TAS_HAUTEUR)
	zone.BackgroundTransparency = 1
	zone.ZIndex = icone.ZIndex
	local pasX, pasY = tas.taille * 0.72, tas.taille * 0.5
	local n = 0
	for r, nombre in tas.rangees do
		for k = 1, nombre do
			n += 1
			local taille = tas.taille * (1 + ((n * 7) % 5 - 2) * 0.03)
			local x = TAS_LARGEUR / 2 + (k - (nombre + 1) / 2) * pasX
			local y = TAS_HAUTEUR - (r - 1) * pasY - tas.taille / 2
			local piece = Instance.new("ImageLabel")
			piece.Name = "Piece"
			piece.AnchorPoint = Vector2.new(0.5, 0.5)
			piece.Position = UDim2.fromOffset(x, y)
			piece.Size = UDim2.fromOffset(taille, taille)
			piece.Rotation = (n * 37) % 21 - 10
			piece.BackgroundTransparency = 1
			piece.Image = image
			piece.ZIndex = zone.ZIndex + r -- les rangées du haut passent devant celles du bas
			piece.Parent = zone
		end
	end
	zone.Parent = carte
end

local function construire()
	for _, section in BoutiqueConfig.LOTS do
		titre(section.titre)
		local g = grille(124, 156)
		for i, l in section.lots do
			local c = ajouter("ModeleLot")
			degrade(c, section.couleurs)
			poserTas(c, BoutiqueConfig.ICONES[section.icone], math.max(#TAS - #section.lots + i, 1))
			c.Quantite.Texte.Text = l.texte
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

	local hud = Interface.ecran("HudPrincipal")
	local bouton = hud:WaitForChild("Gauche"):WaitForChild("Boutique") :: GuiButton
	bouton.Activated:Connect(function()
		if gui.Enabled then
			fermer()
		else
			liste.CanvasPosition = Vector2.zero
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
