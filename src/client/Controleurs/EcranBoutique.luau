-- EcranBoutique : boutique en Robux (HUD.md, Monétisation.md). L'écran est construit dans StarterGui
-- (assets/plans/ecran_boutique.luau) ; ce contrôleur y clone une section par famille de lots puis les passes, d'après
-- Config/Boutique. S'ouvre et se ferme par le bouton Boutique du HUD, se ferme par la croix et en mode saut.
-- Achats (H-003) : un clic ouvre la fenêtre d'achat de Roblox, le service Achats livre. Un tirage payant (sauts
-- chanceux, chance du serveur) montre d'abord ses chances (PanneauAchat), et sa section est cachée là où les tirages
-- payants sont interdits (attribut TiragesPayantsInterdits) ; de même pour le passe Chance × 2. Prix lus sur Roblox à la première ouverture.
-- « CADEAU ! » : choisir un joueur, puis un lot ; le serveur note le destinataire (ChoisirCadeau, CadeauChoisi) avant
-- la fenêtre d'achat. Pendant ce choix, seuls les lots qui s'offrent restent, avec leur valeur pour le destinataire.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local BoutiqueConfig = require(Config:WaitForChild("Boutique"))
local Passes = require(Config:WaitForChild("Passes"))
local Produits = require(Config:WaitForChild("Produits"))
local Squat = require(Config:WaitForChild("Squat"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Textes = require(Config:WaitForChild("Textes"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local PanneauAchat = require(script.Parent.Parent:WaitForChild("PanneauAchat"))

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
local ATTENTE_CADEAU = 5 -- s : sans réponse du serveur au choix du cadeau, on peut recliquer
local GRIS = { "8590A6", "667086" } -- bouton d'un passe déjà possédé

local valeurs: { { texte: TextLabel, produit: Produits.Produit } } = {} -- textes de valeur, recalculés à l'ouverture
local sections: { { genre: string?, objets: { GuiObject } } } = {} -- genre nil : les passes
local prix: { [string]: { texte: TextLabel, id: number, genre: Enum.InfoType, robux: number } } = {} -- par clé
local carteChance: GuiObject -- passe Chance × 2 : augmente les chances d'un tirage, mêmes règles qu'un tirage payant
local prixLus = false
local cible: Player? = nil -- joueur à qui offrir (mode cadeau)
local demande: { cle: string, heure: number }? = nil -- cadeau demandé au serveur, réponse attendue
local cadeauOuvert: number? = nil -- numéro du produit dont la fenêtre d'achat est ouverte pour un cadeau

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

local function titre(texte: string): Frame
	local s = ajouter("ModeleSection")
	s.Pastille.Titre.Text = texte
	s.Parent = liste
	return s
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

-- Valeur d'un lot pour le joueur qui le recevra, calculée comme le serveur le livre (Config/Produits)
local function valeurLot(p: Produits.Produit): string
	local pour = cible or joueur
	if p.genre == "argent" then
		local revenu = pour:GetAttribute("RevenuParSeconde") or 0
		local montant = Produits.argent(p.secondes or 0, revenu, pour:GetAttribute("Chaussures"))
		return string.format(Textes.BOUTIQUE_VALEUR_ARGENT, Nombres.abreger(montant))
	elseif p.genre == "sueur" then
		local sueur = Produits.sueur(p.secondes or 0, pour:GetAttribute("NiveauCage") or 1)
		local niveaux = Produits.niveauxGagnes(pour:GetAttribute("NiveauSquat") or 1, sueur)
		return string.format(Textes.BOUTIQUE_VALEUR_PUISSANCE, Nombres.abreger(niveaux * Squat.PUISSANCE_PAR_NIVEAU))
	elseif p.genre == "serveur" then
		return string.format(Textes.BOUTIQUE_VALEUR_SERVEUR, p.multiplicateur or 1, Produits.CHANCE_SERVEUR_DUREE // 60)
	end
	return string.format(Textes.BOUTIQUE_VALEUR_SAUTS, Nombres.abreger(p.sauts or 0))
end

local function majValeurs()
	for _, v in valeurs do
		v.texte.Text = valeurLot(v.produit)
	end
end

-- Sections proposées : pas de tirage payant là où ils sont interdits (à l'acheteur ou au destinataire), et seulement
-- ce qui s'offre pendant le choix d'un cadeau
local function majSections()
	local interdits = joueur:GetAttribute("TiragesPayantsInterdits") ~= false
		or (cible ~= nil and cible:GetAttribute("TiragesPayantsInterdits") ~= false)
	carteChance.Visible = not interdits or Passes.possede(joueur, "Chance")
	for _, s in sections do
		local visible = if s.genre
			then not (Produits.TIRAGE[s.genre] and interdits) and (cible == nil or Produits.OFFRABLE[s.genre] == true)
			else cible == nil
		for _, o in s.objets do
			o.Visible = visible
		end
	end
end

local function textePrix(cle: string): string
	return string.format(Textes.BOUTIQUE_PRIX, prix[cle].robux)
end

-- Prix réels, demandés à Roblox une fois ; en cas d'échec, le prix de la configuration reste affiché
local function lirePrix()
	if prixLus then
		return
	end
	prixLus = true
	for cle, p in prix do
		task.spawn(function()
			local ok, infos = pcall(function()
				return MarketplaceService:GetProductInfoAsync(p.id, p.genre)
			end)
			local robux = ok and type(infos) == "table" and tonumber(infos.PriceInRobux)
			if robux then
				p.robux = robux
				if not (Passes.LISTE[cle] and Passes.possede(joueur, cle)) then
					p.texte.Text = textePrix(cle)
				end
			elseif not ok then
				warn(`[EcranBoutique] prix de {cle} introuvable : {infos}`)
			end
		end)
	end
end

-- Ouvre la fenêtre d'achat de Roblox ; pour un cadeau, après l'accord du serveur sur le destinataire
local function lancerAchat(cle: string)
	if cible then
		if demande and os.clock() - demande.heure < ATTENTE_CADEAU then
			return
		end
		demande = { cle = cle, heure = os.clock() }
		Remotes.ChoisirCadeau:FireServer(cible.UserId, cle)
	else
		MarketplaceService:PromptProductPurchase(joueur, Produits.LISTE[cle].id)
	end
end

local function acheterLot(cle: string)
	local p = Produits.LISTE[cle]
	if not Produits.TIRAGE[p.genre] then
		lancerAchat(cle)
		return
	end
	local pour = cible or joueur
	local serveur = p.genre == "serveur"
	local multiplicateur = if serveur then p.multiplicateur or 1 else Produits.SAUT_CHANCEUX
	PanneauAchat.chances(
		p.nom,
		if serveur
			then string.format(Textes.CHANCES_INFO_SERVEUR, Produits.CHANCE_SERVEUR_DUREE // 60)
			else Textes.CHANCES_INFO_SAUT,
		multiplicateur,
		Produits.bonus(pour, false),
		if serveur then Produits.bonusServeur(pour, multiplicateur) else Produits.bonus(pour, true),
		textePrix(cle),
		function()
			lancerAchat(cle)
		end
	)
end

local MARGES_ACHETER = { 6, 8, 6, 8 } -- zone de clic autour du prix (Interface.auDoigt)
local function construire()
	for _, section in BoutiqueConfig.LOTS do
		local t = titre(section.titre)
		local g = grille(124, 156)
		table.insert(sections, { genre = section.genre, objets = { t, g } })
		for i, l in section.lots do
			local p = Produits.LISTE[l.produit]
			local c = ajouter("ModeleLot")
			degrade(c, section.couleurs)
			local niveau = NIVEAUX_TAS[math.max(#NIVEAUX_TAS - #section.lots + i, 1)]
			poserTas(c, BoutiqueConfig.ICONES[section.icone], niveau)
			table.insert(valeurs, { texte = c.Quantite.Texte, produit = p })
			prix[l.produit] = { texte = c.Acheter.Texte, id = p.id, genre = Enum.InfoType.Product, robux = p.prix }
			c.Acheter.Texte.Text = textePrix(l.produit)
			Interface.auDoigt(c.Acheter, MARGES_ACHETER, function()
				acheterLot(l.produit)
			end)
			c.Etiquette.Visible = l.etiquette ~= nil
			if l.etiquette then
				c.Etiquette.Texte.Text = l.etiquette
				c.Etiquette.BackgroundColor3 = COULEURS_ETIQUETTE[l.etiquette] or c.Etiquette.BackgroundColor3
			end
			c.Parent = g
		end
	end
	local t = titre(Textes.BOUTIQUE_PASSES)
	local g = grille(256, 122)
	table.insert(sections, { objets = { t, g } })
	for _, p in BoutiqueConfig.PASSES do
		local c = ajouter("ModelePasse")
		degrade(c, p.couleurs)
		c.Nom.Text = p.nom
		c.Description.Text = p.description
		c.Rond.Icone.Image = BoutiqueConfig.ICONES[p.icone]
		local id = Passes.LISTE[p.cle].id
		prix[p.cle] = { texte = c.Acheter.Texte, id = id, genre = Enum.InfoType.GamePass, robux = p.prix }
		local couleurs = (c.Acheter:FindFirstChildOfClass("UIGradient") :: UIGradient).Color
		local function majPasse()
			local acquis = Passes.possede(joueur, p.cle)
			c.Acheter.Texte.Text = if acquis then Textes.BOUTIQUE_ACQUIS else textePrix(p.cle)
			if acquis then
				degrade(c.Acheter, GRIS)
			else
				(c.Acheter:FindFirstChildOfClass("UIGradient") :: UIGradient).Color = couleurs
			end
		end
		majPasse()
		joueur:GetAttributeChangedSignal(Passes.attribut(p.cle)):Connect(majPasse)
		Interface.auDoigt(c.Acheter, MARGES_ACHETER, function()
			if Passes.possede(joueur, p.cle) then
				return
			end
			local function acheter()
				MarketplaceService:PromptGamePassPurchase(joueur, id)
			end
			if p.cle == "Chance" then
				local bonus = Produits.bonus(joueur, false)
				local x = Passes.CHANCE
				PanneauAchat.chances(p.nom, p.description, x, bonus, bonus * x, textePrix(p.cle), acheter)
			else
				acheter()
			end
		end)
		if p.cle == "Chance" then
			carteChance = c
		end
		c.Parent = g
	end
end

-- Entre dans le mode cadeau pour `pour`, ou en sort (nil)
local titreBoutique: string
local texteCadeau: string
local function offrirA(pour: Player?)
	cible = pour
	demande = nil
	local bandeau = cadre.Bandeau
	bandeau.Titre.Text = if pour then string.format(Textes.BOUTIQUE_POUR, pour.DisplayName) else titreBoutique
	bandeau.Cadeau.Texte.Text = if pour then Textes.BOUTIQUE_ANNULER else texteCadeau
	liste.CanvasPosition = Vector2.zero
	majSections()
	majValeurs()
end

local function brancherCadeau()
	local bandeau = cadre.Bandeau
	titreBoutique, texteCadeau = bandeau.Titre.Text, bandeau.Cadeau.Texte.Text
	bandeau.Titre.TextTruncate = Enum.TextTruncate.AtEnd -- pseudo long
	bandeau.Cadeau.Activated:Connect(function()
		if cible then
			offrirA(nil)
		else
			PanneauAchat.joueurs(offrirA)
		end
	end)
	Players.PlayerRemoving:Connect(function(p)
		if p == cible then
			PanneauAchat.fermer()
			offrirA(nil)
		end
	end)
	Remotes.CadeauChoisi.OnClientEvent:Connect(function(accepte: boolean, raison: string)
		local d = demande
		demande = nil
		if not (d and cible) then
			-- boutique fermée ou cadeau annulé entre-temps : que le serveur oublie aussi le destinataire
			if accepte then
				Remotes.ChoisirCadeau:FireServer()
			end
		elseif accepte then
			cadeauOuvert = Produits.LISTE[d.cle].id
			MarketplaceService:PromptProductPurchase(joueur, cadeauOuvert :: number)
		else
			PanneauAchat.message(Textes.CADEAU_TITRE, raison)
		end
	end)
	MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId: number, id: number, achete: boolean)
		if userId ~= joueur.UserId or id ~= cadeauOuvert then
			return
		end
		cadeauOuvert = nil
		if achete then
			offrirA(nil)
		else
			Remotes.ChoisirCadeau:FireServer() -- renonce : un achat suivant sera pour soi
		end
	end)
end

local function fermer()
	PanneauAchat.fermer()
	if cible then
		offrirA(nil)
	end
	Interface.fermer(gui)
end

function EcranBoutique.demarrer()
	gui = Interface.ecran("EcranBoutique")
	local groupe = gui:WaitForChild("Groupe")
	Interface.suivreEchelle(groupe:WaitForChild("Echelle") :: UIScale)
	cadre = groupe:WaitForChild("Cadre") :: Frame
	liste = cadre:WaitForChild("Liste") :: ScrollingFrame
	cadre:WaitForChild("ModelePasse")
	PanneauAchat.demarrer(groupe :: GuiObject)
	construire()
	majValeurs()
	majSections()
	joueur:GetAttributeChangedSignal("TiragesPayantsInterdits"):Connect(majSections)
	brancherCadeau()

	local hud = Interface.ecran("HudPrincipal")
	local bouton = hud:WaitForChild("Gauche"):WaitForChild("Boutique") :: GuiButton
	local function basculer()
		if gui.Enabled then
			fermer()
		else
			liste.CanvasPosition = Vector2.zero
			majValeurs()
			lirePrix()
			Interface.ouvrir(gui, nil, bouton)
		end
	end
	bouton.Activated:Connect(basculer)
	Interface.raccourci(bouton, Enum.KeyCode.DPadUp, basculer, UDim2.fromScale(1, 0), UDim2.fromOffset(28, 28))
	hud:GetPropertyChangedSignal("Enabled"):Connect(function()
		if not hud.Enabled then
			fermer()
		end
	end)
	Interface.auDoigt(cadre.Bandeau.Fermer, { 6, 8, 10, 8 }, fermer)
	-- B ferme d'abord le petit panneau posé sur la Boutique, puis la Boutique
	Interface.surRetour(gui, function()
		if PanneauAchat.ouvert() then
			PanneauAchat.fermer()
		else
			fermer()
		end
	end)
end

return EcranBoutique
