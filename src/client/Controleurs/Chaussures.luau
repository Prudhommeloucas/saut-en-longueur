-- Chaussures (T-306, partie chaussures ; écran refait en style Jackpot à T-502, D-57) : côté joueur.
--   - Les stands de chaussures des autres enclos sont retirés de la vue (D-22) : le joueur ne voit que le sien.
--   - Marcher sur l'anneau de son stand ouvre l'écran « EcranChaussures » ; en sortir le ferme. La croix le ferme
--     aussi, et il ne se rouvre qu'après être sorti de l'anneau.
--   - L'écran (Style.fenetre, bandeau bleu) montre une zone à la fois : ses trois paires (Config/Chaussures) sur un
--     fond de la couleur de la zone (Config/Index). On change de zone par les onglets numérotés du haut, les deux
--     grosses flèches, ou LB/RB (Q/E au clavier). Il s'ouvre sur la zone de la prochaine paire à acheter.
--     Carte : modèle qui tourne, nom, rareté, bonus de mutation et de taille (D-41), et un bouton : prix (acheter),
--     « PORTER », « PORTÉE » ou « VERROUILLÉ ».
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"):WaitForChild("Chaussures"))
local IndexConfig = require(Shared:WaitForChild("Config"):WaitForChild("Index"))
local Textes = require(Shared:WaitForChild("Config"):WaitForChild("Textes"))
local Sons = require(Shared:WaitForChild("Config"):WaitForChild("Sons"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local Style = require(script.Parent.Parent:WaitForChild("Style"))

local joueur = Players.LocalPlayer
local modeles = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Chaussures")

local nouveau, coins, contour, texte = Style.nouveau, Style.coins, Style.contour, Style.texte
local BLANC = Style.BLANC
local PAR_GROUPE = 3
local NB_ZONES = math.ceil(#Config.PAIRES / PAR_GROUPE)
local TAILLE = Vector2.new(820, 370)
local BOUTONS = { acheter = "vert", porter = "bleu", portee = "gris", verrou = "gris" } -- couleur du bouton (Style)

local Controleur = {}

local etat = { possede = { [Config.DEPART] = true } :: { [string]: boolean }, porte = Config.DEPART }
local ecran: ScreenGui
local lblPieces: TextLabel
type Carte = {
	cadre: Frame,
	vue: ViewportFrame,
	modele: Model?,
	bouton: ImageButton,
	degrade: UIGradient,
	libelle: TextLabel,
	bord: UIStroke,
	couleur: Color3,
	page: number,
}
local cartes: { [string]: Carte } = {}
local pages: { Frame } = {} -- une page par zone
local onglets: { ImageButton } = {}
local barreOnglets: ScrollingFrame
local flecheG: ImageButton
local flecheD: ImageButton
local page = 1 -- zone affichée

---------------------------------------------------------------- Stands visibles du seul propriétaire

local stands: { [Instance]: Instance } = {} -- [stand] = son parent dans la map
local cache = Instance.new("Folder")
cache.Name = "StandsChaussuresCaches"

local function majStands()
	local mien = joueur:GetAttribute("Enclos")
	for stand, parent in stands do
		local visible = mien ~= nil and stand:GetAttribute("Enclos") == mien
		stand.Parent = if visible then parent else cache
	end
end

local function suivreStand(stand: Instance)
	if stands[stand] or not stand:IsDescendantOf(workspace) then
		return
	end
	stands[stand] = stand.Parent :: Instance
	majStands()
end

-- Anneau de son propre stand (nil si le joueur n'a pas d'enclos ou si le stand n'est pas chargé)
local function maZone(): BasePart?
	local mien = joueur:GetAttribute("Enclos")
	for stand in stands do
		if mien ~= nil and stand:GetAttribute("Enclos") == mien and stand:IsDescendantOf(workspace) then
			local z = stand:FindFirstChild("ZoneInteraction", true)
			return if z and z:IsA("BasePart") then z else nil
		end
	end
	return nil
end

---------------------------------------------------------------- Écran

local function majCarte(id: string)
	local carte = cartes[id]
	local numero = Config.NUMERO[id]
	local paire = Config.PAIRES[numero]
	local precedente = Config.PAIRES[numero - 1]
	local verrou = Config.DANS_L_ORDRE and precedente ~= nil and not etat.possede[precedente.id]
	local style, libelle
	if etat.porte == id then
		style, libelle = "portee", Textes.CHAUSSURES_PORTEE
	elseif etat.possede[id] then
		style, libelle = "porter", Textes.CHAUSSURES_PORTER
	elseif verrou then
		style, libelle = "verrou", Textes.CHAUSSURES_VERROU
	elseif paire.prix == 0 then
		style, libelle = "acheter", Textes.CHAUSSURES_GRATUIT
	else
		style, libelle = "acheter", string.format(Textes.CHAUSSURES_PIECES, Nombres.abreger(paire.prix))
	end
	carte.libelle.Text = libelle
	local c = Style.COULEURS[BOUTONS[style]]
	carte.degrade.Color = ColorSequence.new(c[1], c[2])
	-- paire portée : contour doré ; sinon celui de sa rareté
	carte.bord.Color = if style == "portee" then Style.OR else carte.couleur
	carte.bord.Thickness = if style == "portee" then 4 else 3
	-- Paire verrouillée : modèle en silhouette noire sur le halo de sa rareté
	carte.vue.ImageColor3 = if verrou then Color3.new() else BLANC
	carte.vue.ImageTransparency = if verrou then 0.25 else 0
end

local function majCartes()
	for id in cartes do
		majCarte(id)
	end
end

local function nouvelleCarte(rangee: Frame, paire: Config.Paire, numero: number, g: number)
	local couleur = Color3.fromHex(Config.COULEURS_RARETE[paire.rarete] or "#9AA4B2")
	local cadre = nouveau("Frame", {
		Name = paire.id,
		LayoutOrder = numero,
		Size = UDim2.fromOffset(196, 212),
		ZIndex = 2,
	}, rangee)
	coins(cadre, 12)
	local bord = contour(cadre, couleur, 3)
	Style.degrade(cadre, { Style.NUIT_HAUT, Style.NUIT_BAS })
	nouveau("Frame", { Name = "Reflet", BackgroundTransparency = 1, Size = UDim2.new() }, cadre)

	-- halo de la rareté derrière le modèle
	local halo = nouveau("Frame", {
		Name = "Halo",
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.fromOffset(180, 88),
		BackgroundColor3 = couleur,
		ZIndex = 2,
	}, cadre)
	coins(halo, 10)
	nouveau("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.45),
			NumberSequenceKeypoint.new(0.6, 0.85),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Rotation = 90,
	}, halo)
	local vue = nouveau("ViewportFrame", {
		Name = "Modele",
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.fromOffset(180, 88),
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(170, 170, 170),
		LightColor = BLANC,
		LightDirection = Vector3.new(-0.4, -1, -0.6),
		ZIndex = 3,
	}, cadre)
	local source = modeles:FindFirstChild(paire.id)
	local modele = if source and source:IsA("Model") then source:Clone() else nil
	if modele then
		Interface.vue(vue, modele, 0.95)
	end

	texte("Nom", BLANC, 16, {
		Position = UDim2.fromOffset(6, 98),
		Size = UDim2.fromOffset(184, 20),
		TextScaled = true,
		Text = Style.majuscules(paire.nom),
	}, cadre)
	-- pastille de la rareté
	local rar = nouveau("TextLabel", {
		Name = "Rarete",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromOffset(98, 121),
		Size = UDim2.fromOffset(0, 16),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = couleur,
		FontFace = Style.POLICE,
		TextColor3 = Style.ENCRE,
		TextSize = 11,
		Text = Style.majuscules(paire.rarete),
		ZIndex = 3,
	}, cadre)
	coins(rar, 6)
	nouveau("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) }, rar)
	-- Bonus de la paire sur les chances de mutation et de taille (D-41)
	local bonus = Config.bonus(numero)
	local lblBonus = texte("Bonus", Style.GRIS_TEXTE, 12, {
		Position = UDim2.fromOffset(6, 140),
		Size = UDim2.fromOffset(184, 16),
		FontFace = Style.POLICE_TEXTE,
		Text = if bonus <= 1
			then Textes.CHAUSSURES_SANS_BONUS
			else string.format(Textes.CHAUSSURES_BONUS, (string.gsub(string.format("%.2f", bonus), "%.", ","))),
	}, cadre)
	lblBonus.UIStroke.Enabled = false

	local b, degrade, libelle = Style.bouton("Bouton", "vert", {
		Position = UDim2.fromOffset(10, 164),
		Size = UDim2.fromOffset(176, 38),
		ZIndex = 3,
	}, 20, cadre)
	libelle.ZIndex = 4
	b.Activated:Connect(function()
		if etat.porte == paire.id then
			return
		elseif etat.possede[paire.id] then
			Remotes.PorterChaussures:FireServer(paire.id)
		else
			Remotes.AcheterChaussures:FireServer(paire.id)
		end
	end)

	cartes[paire.id] = {
		cadre = cadre,
		vue = vue,
		modele = modele,
		bouton = b,
		degrade = degrade,
		libelle = libelle,
		bord = bord,
		couleur = couleur,
		page = g,
	}
end

-- Page d'une zone : ses trois paires sur un fond de la couleur de la zone
local function nouvellePage(zoneVue: Frame, g: number): Frame
	local zone = IndexConfig.ZONES[g]
	local couleur = if zone then Color3.fromHex(zone.couleur) else Style.NUIT_CLAIR
	local fond = nouveau("Frame", {
		Name = "Zone" .. g,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ZIndex = 2,
	}, zoneVue)
	coins(fond, 14)
	contour(fond, Style.ENCRE, 2.5)
	Style.degrade(fond, { couleur:Lerp(BLANC, 0.15), couleur:Lerp(Color3.new(), 0.35) })
	Style.reflet(fond, 0.25, 0.3)
	texte("Titre", BLANC, 18, {
		Position = UDim2.fromOffset(12, 4),
		Size = UDim2.new(1, -24, 0, 24),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = Style.majuscules(string.format(Textes.CHAUSSURES_GROUPE, g, if zone then zone.nom else "")),
	}, fond)
	local rangee = nouveau("Frame", {
		Name = "Rangee",
		Position = UDim2.fromOffset(0, 32),
		Size = UDim2.new(1, 0, 1, -38),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, fond)
	nouveau("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 14),
	}, rangee)
	pages[g] = fond
	return rangee
end

local function majOnglets()
	for g, o in onglets do
		local actif = g == page
		local trait = o:FindFirstChildOfClass("UIStroke") :: UIStroke
		trait.Color = if actif then Style.OR else Style.ENCRE
		trait.Thickness = if actif then 3 else 2
		o.Size = if actif then UDim2.fromOffset(38, 32) else UDim2.fromOffset(32, 28)
	end
	-- garder l'onglet actif à l'écran
	local o = onglets[page]
	if o and barreOnglets then
		local x = o.AbsolutePosition.X - barreOnglets.AbsolutePosition.X + barreOnglets.CanvasPosition.X
		local largeur = barreOnglets.AbsoluteSize.X
		local cible = math.clamp(x - largeur / 2, 0, math.max(barreOnglets.AbsoluteCanvasSize.X - largeur, 0))
		barreOnglets.CanvasPosition = Vector2.new(cible, 0)
	end
	flecheG.Visible = page > 1
	flecheD.Visible = page < NB_ZONES
end

-- Montre la zone g ; sens : -1 ou 1 pour glisser depuis le côté, 0 sans animation
local function allerA(g: number, sens: number)
	g = math.clamp(g, 1, NB_ZONES)
	if pages[page] then
		pages[page].Visible = false
	end
	page = g
	local p = pages[g]
	p.Visible = true
	if sens ~= 0 then
		p.Position = UDim2.fromOffset(60 * sens, 0)
		TweenService:Create(p, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(0, 0),
		}):Play()
	else
		p.Position = UDim2.fromOffset(0, 0)
	end
	majOnglets()
end

-- Zone de la prochaine paire à acheter (ou de la paire portée si tout est acheté)
local function pageUtile(): number
	for numero, paire in Config.PAIRES do
		if not etat.possede[paire.id] then
			return (numero - 1) // PAR_GROUPE + 1
		end
	end
	local n = Config.NUMERO[etat.porte] or 1
	return (n - 1) // PAR_GROUPE + 1
end

local function fleche(nom: string, texteFleche: string, x: number, ancre: number, parent: Instance): ImageButton
	local b = Style.bouton(nom, "or_", {
		AnchorPoint = Vector2.new(ancre, 0.5),
		Position = UDim2.fromScale(x, 0.5),
		Size = UDim2.fromOffset(46, 46),
		ZIndex = 4,
	}, 26, parent)
	local coin = b:FindFirstChildOfClass("UICorner") :: UICorner
	coin.CornerRadius = UDim.new(0, 23)
	local reflet = b:FindFirstChild("Reflet") :: Frame
	local coinReflet = reflet:FindFirstChildOfClass("UICorner") :: UICorner
	coinReflet.CornerRadius = UDim.new(0, 20)
	b.Texte.Text = texteFleche
	b.Texte.ZIndex = 5
	return b
end

local function construire()
	ecran = nouveau("ScreenGui", {
		Name = "EcranChaussures",
		ResetOnSpawn = false,
		Enabled = false,
		DisplayOrder = 5,
		IgnoreGuiInset = true, -- centrée sur tout l'écran : elle tient en hauteur sur un écran large
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local f = Style.fenetre(ecran, TAILLE, "bleu", Textes.CHAUSSURES_TITRE)
	Interface.suivreEchelle(f.echelle)
	lblPieces = texte("Pieces", Style.ARGENT, 22, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -56, 0, 10),
		Size = UDim2.new(0.5, -56, 1, -10),
		TextXAlignment = Enum.TextXAlignment.Right,
	}, f.bandeau)

	-- Onglets des zones
	barreOnglets = nouveau("ScrollingFrame", {
		Name = "Onglets",
		Position = UDim2.fromOffset(14, 6),
		Size = UDim2.new(1, -28, 0, 38),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.X,
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		CanvasSize = UDim2.new(),
		ZIndex = 2,
	}, f.corps)
	nouveau("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 5),
	}, barreOnglets)
	nouveau("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3) }, barreOnglets)

	-- Zone affichée, entre les deux flèches
	local zoneVue = nouveau("Frame", {
		Name = "Page",
		Position = UDim2.fromOffset(70, 48),
		Size = UDim2.new(1, -140, 1, -58),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, f.corps)
	flecheG = fleche("Precedente", "<", 0, 0, f.corps)
	flecheG.Position = UDim2.fromOffset(14, 48 + (TAILLE.Y - 53 - 58) / 2)
	flecheD = fleche("Suivante", ">", 1, 1, f.corps)
	flecheD.Position = UDim2.new(1, -14, 0, 48 + (TAILLE.Y - 53 - 58) / 2)
	flecheG.Activated:Connect(function()
		allerA(page - 1, -1)
	end)
	flecheD.Activated:Connect(function()
		allerA(page + 1, 1)
	end)

	local rangee: Frame
	for numero, paire in Config.PAIRES do
		local g = (numero - 1) // PAR_GROUPE + 1
		if (numero - 1) % PAR_GROUPE == 0 then
			rangee = nouvellePage(zoneVue, g)
			local zone = IndexConfig.ZONES[g]
			local o = nouveau("ImageButton", {
				Name = "Onglet" .. g,
				LayoutOrder = g,
				Size = UDim2.fromOffset(32, 28),
				AutoButtonColor = false,
				ZIndex = 3,
			}, barreOnglets)
			coins(o, 9)
			contour(o, Style.ENCRE, 2)
			local c = if zone then Color3.fromHex(zone.couleur) else Style.NUIT_CLAIR
			Style.degrade(o, { c:Lerp(BLANC, 0.2), c:Lerp(Color3.new(), 0.3) })
			Style.reflet(o, 0.45, 0.45)
			texte("Texte", BLANC, 15, { Size = UDim2.fromScale(1, 1), Text = tostring(g), ZIndex = 4 }, o)
			o.Activated:Connect(function()
				if g ~= page then
					allerA(g, if g > page then 1 else -1)
				end
			end)
			onglets[g] = o
		end
		nouvelleCarte(rangee, paire, numero, g)
	end
	ecran.Parent = joueur:WaitForChild("PlayerGui")
	return f.fermer
end

-- Manette et clavier : LB/RB ou Q/E changent de zone, écran ouvert seulement
local ACTION_ZONES = "ChaussuresZones"
local function changerZone(_, etatEntree: Enum.UserInputState, entree: InputObject)
	if etatEntree ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end
	local sens = if entree.KeyCode == Enum.KeyCode.ButtonL1 or entree.KeyCode == Enum.KeyCode.Q then -1 else 1
	if page + sens >= 1 and page + sens <= NB_ZONES then
		allerA(page + sens, sens)
	end
	return Enum.ContextActionResult.Sink
end

local function majPieces()
	local ls = joueur:FindFirstChild("leaderstats")
	local pieces = ls and ls:FindFirstChild("Argent") :: NumberValue?
	lblPieces.Text = string.format(Textes.CHAUSSURES_PIECES, Nombres.abreger(if pieces then pieces.Value else 0))
end

---------------------------------------------------------------- Ouverture sur l'anneau

local ouvertParAnneau = false -- l'écran a été ouvert en marchant sur l'anneau
local fermeSurAnneau = false -- fermé par la croix sans quitter l'anneau : ne pas le rouvrir

local function ouvrir()
	majPieces()
	majCartes()
	Remotes.DemanderChaussures:FireServer()
	allerA(pageUtile(), 0)
	local premiere = Config.PAIRES[(page - 1) * PAR_GROUPE + 1]
	Interface.ouvrir(ecran, premiere and cartes[premiere.id] and cartes[premiere.id].bouton)
end

local function surAnneau(): boolean
	local zone = maZone()
	local char = joueur.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not (zone and hrp) then
		return false
	end
	local rayon = math.max(zone.Size.X, zone.Size.Y, zone.Size.Z) / 2
	local ecart = hrp.Position - zone.Position
	return Vector3.new(ecart.X, 0, ecart.Z).Magnitude <= rayon + 0.5 and math.abs(ecart.Y) < 6
end

function Controleur.demarrer()
	local fermer = construire()
	allerA(1, 0)
	-- LB/RB et Q/E liés seulement pendant que l'écran est affiché
	ecran:GetPropertyChangedSignal("Enabled"):Connect(function()
		if ecran.Enabled then
			ContextActionService:BindAction(
				ACTION_ZONES,
				changerZone,
				false,
				Enum.KeyCode.ButtonL1,
				Enum.KeyCode.ButtonR1,
				Enum.KeyCode.Q,
				Enum.KeyCode.E
			)
		else
			ContextActionService:UnbindAction(ACTION_ZONES)
		end
	end)
	fermer.Activated:Connect(function()
		Interface.fermer(ecran)
		fermeSurAnneau = ouvertParAnneau
		ouvertParAnneau = false
	end)

	-- Stands : visibles du seul propriétaire
	cache.Parent = ReplicatedStorage
	CollectionService:GetInstanceAddedSignal("StandChaussures"):Connect(suivreStand)
	for _, stand in CollectionService:GetTagged("StandChaussures") do
		suivreStand(stand)
	end
	joueur:GetAttributeChangedSignal("Enclos"):Connect(majStands)

	-- État envoyé par le serveur ; un son quand une nouvelle paire arrive
	local son = Instance.new("Sound")
	son.Name = "SonAchatChaussures"
	son.SoundId = Sons.Pieces
	son.Volume = 0.8
	son.Parent = SoundService
	Remotes.ChaussuresEtat.OnClientEvent:Connect(function(nouvel)
		if type(nouvel) ~= "table" then
			return
		end
		local avant = etat.possede
		etat = { possede = nouvel.possede or {}, porte = nouvel.porte or Config.DEPART }
		for id in etat.possede do
			if not avant[id] then
				son:Play()
				break
			end
		end
		majCartes()
	end)

	-- Pièces affichées dans le bandeau
	task.spawn(function()
		local ls = joueur:WaitForChild("leaderstats", 60)
		local pieces = ls and ls:WaitForChild("Argent", 60)
		if pieces then
			pieces.Changed:Connect(function()
				if ecran.Enabled then
					majPieces()
				end
			end)
		end
	end)

	-- Modèles qui tournent sur les cartes, écran ouvert seulement
	RunService.RenderStepped:Connect(function()
		if not ecran.Enabled then
			return
		end
		local angle = os.clock() * 0.9
		for _, carte in cartes do
			if carte.modele and carte.page == page then
				carte.modele:PivotTo(CFrame.Angles(0, angle, 0))
			end
		end
	end)

	-- Anneau du stand : entrer ouvre, sortir ferme
	task.spawn(function()
		while true do
			task.wait(0.15)
			local dedans = surAnneau()
			if dedans and not ecran.Enabled and not fermeSurAnneau then
				ouvertParAnneau = true
				ouvrir()
			elseif not dedans then
				fermeSurAnneau = false
				if ouvertParAnneau then
					ouvertParAnneau = false
					Interface.fermer(ecran)
				end
			end
		end
	end)
end

return Controleur
