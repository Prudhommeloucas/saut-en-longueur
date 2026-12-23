-- Chaussures (T-306, partie chaussures ; style Jackpot à T-502, D-57 ; une seule rangée à H-029) : côté joueur.
--   - Les stands de chaussures des autres enclos sont retirés de la vue (D-22) : le joueur ne voit que le sien.
--   - Marcher sur l'anneau de son stand ouvre l'écran « EcranChaussures » ; en sortir le ferme. La croix le ferme
--     aussi, et il ne se rouvre qu'après être sorti de l'anneau.
--   - L'écran (Style.fenetre, bandeau bleu) montre toutes les paires (Config/Chaussures) à la suite, dans une seule
--     rangée qui défile (doigt, molette, barre du bas, manette). Il s'ouvre sur la prochaine paire à acheter, au
--     centre ; après un achat, la rangée avance d'elle-même jusqu'à la suivante. LB/RB (Q/E) sautent d'un monde.
--     Carte : modèle qui tourne devant l'illustration de son monde (Config/Chaussures.VIGNETTES), nom, rareté, bonus
--     de mutation et de taille (D-41), et un bouton : prix (acheter), « PORTER », « PORTÉE » ou « VERROUILLÉ ».
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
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
local PAR_ZONE = 3 -- paires par monde
local TAILLE = Vector2.new(820, 370)
-- Rangée (en points de conception) : cartes de même largeur et de même écart, nom du monde au-dessus de sa première
local LARGEUR_CARTE, ECART, MARGE, HAUT_CARTES = 150, 12, 6, 26
local PAS = LARGEUR_CARTE + ECART
local LARGEUR_RANGEE = 2 * MARGE + #Config.PAIRES * PAS - ECART
local LARGEUR_VUE = TAILLE.X - 28
local HAUTEUR_IMAGE = 112
local BOUTONS = { acheter = "vert", porter = "bleu", portee = "gris", verrou = "gris" } -- couleur du bouton (Style)

local Controleur = {}

local etat = { possede = { [Config.DEPART] = true } :: { [string]: boolean }, porte = Config.DEPART }
local ecran: ScreenGui
local lblPieces: TextLabel
type Carte = {
	cadre: Frame,
	vue: ViewportFrame,
	modele: Model?,
	camera: Camera?,
	centre: Vector3?,
	recul: Vector3?,
	bouton: ImageButton,
	degrade: UIGradient,
	libelle: TextLabel,
	bord: UIStroke,
	couleur: Color3,
	x: number, -- bord gauche dans la rangée, en points de conception
	luisance: Frame,
	fond: ImageLabel,
}
local cartes: { [string]: Carte } = {}
local liste: ScrollingFrame
local numeroVise = 1 -- paire que la rangée garde au centre pendant l'ouverture de l'écran
local ouvertureFin = 0 -- os.clock() de la fin de cette ouverture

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

---------------------------------------------------------------- Écran (maquette « 8 · Chaussures » de la planche)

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
	carte.libelle.Text = Style.majuscules(libelle)
	carte.degrade.Color = Style.sequence(Style.COULEURS[BOUTONS[style]])
	-- bouton d'achat qui luit ; paire portée cernée de blanc ; paire verrouillée : bord bleu sombre
	carte.luisance.Visible = style == "acheter"
	carte.bord.Color = if style == "portee"
		then BLANC
		elseif style == "verrou" then Color3.fromHex("3A4F86")
		else carte.couleur
	-- Paire verrouillée : modèle en silhouette noire, illustration du monde assombrie
	carte.vue.ImageColor3 = if verrou then Color3.new() else BLANC
	carte.fond.ImageColor3 = if verrou then Color3.fromHex("7C86A6") else BLANC
end

local function majCartes()
	for id in cartes do
		majCarte(id)
	end
end

-- Carte d'une paire : bleu nuit cerclé de la couleur de la rareté, illustration du monde derrière le modèle qui
-- flotte, nom, pastille de rareté, bonus, bouton en bas
local function nouvelleCarte(paire: Config.Paire, numero: number)
	local couleur = Color3.fromHex(Config.COULEURS_RARETE[paire.rarete] or "#9AA4B2")
	local g = (numero - 1) // PAR_ZONE + 1
	local zone = IndexConfig.ZONES[g]
	local couleurZone = if zone then Color3.fromHex(zone.couleur) else Style.NUIT_CLAIR
	local x = MARGE + (numero - 1) * PAS
	if (numero - 1) % PAR_ZONE == 0 and zone then
		local nom = nouveau("TextLabel", {
			Name = "Monde" .. g,
			Position = UDim2.fromOffset(x, 2),
			Size = UDim2.fromOffset(0, 18),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = couleurZone:Lerp(BLANC, 0.25),
			FontFace = Style.POLICE,
			TextColor3 = Style.ENCRE,
			TextSize = 12,
			Text = Style.majuscules(zone.nom),
			ZIndex = 3,
		}, liste)
		coins(nom, 8)
		nouveau("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, nom)
	end
	local cadre = nouveau("Frame", {
		Name = paire.id,
		Position = UDim2.fromOffset(x, HAUT_CARTES),
		Size = UDim2.new(0, LARGEUR_CARTE, 1, -(HAUT_CARTES + 16)),
		ZIndex = 3,
	}, liste)
	coins(cadre, 12)
	local bord = contour(cadre, couleur, 3)
	Style.degrade(cadre, { Style.NUIT_HAUT, Style.NUIT_BAS })
	nouveau("Frame", { Name = "Reflet", BackgroundTransparency = 1, Size = UDim2.new() }, cadre) -- pas de voile

	local fond = nouveau("ImageLabel", {
		Name = "Fond",
		Position = UDim2.fromOffset(6, 6),
		Size = UDim2.new(1, -12, 0, HAUTEUR_IMAGE),
		BackgroundColor3 = couleurZone,
		Image = Config.VIGNETTES[g] or "",
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 3,
	}, cadre)
	coins(fond, 9)
	local vue = nouveau("ViewportFrame", {
		Name = "Modele",
		Position = UDim2.fromOffset(6, 8),
		Size = UDim2.new(1, -12, 0, HAUTEUR_IMAGE - 4),
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(170, 170, 170),
		LightColor = BLANC,
		LightDirection = Vector3.new(-0.4, -1, -0.6),
		ZIndex = 4,
	}, cadre)
	local source = modeles:FindFirstChild(paire.id)
	local modele = if source and source:IsA("Model") then source:Clone() else nil
	-- La caméra tourne autour du modèle immobile : bouger la caméra d'un ViewportFrame est bien plus fluide
	-- que bouger ses pièces (le moteur ne refait pas le rendu des pièces déplacées à chaque image)
	local camera, centre, recul
	if modele then
		camera = Interface.vue(vue, modele, 0.95)
		centre = modele:GetBoundingBox().Position
		recul = camera.CFrame.Position - centre
	end

	texte("Nom", BLANC, 15, {
		Position = UDim2.fromOffset(6, HAUTEUR_IMAGE + 10),
		Size = UDim2.new(1, -12, 0, 32),
		TextScaled = true,
		TextWrapped = true,
		Text = Style.majuscules(paire.nom),
	}, cadre)
	local rar = nouveau("TextLabel", {
		Name = "Rarete",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, HAUTEUR_IMAGE + 45),
		Size = UDim2.fromOffset(0, 14),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = couleur,
		FontFace = Style.POLICE,
		TextColor3 = Style.ENCRE,
		TextSize = 10,
		Text = Style.majuscules(paire.rarete),
		ZIndex = 4,
	}, cadre)
	coins(rar, 6)
	nouveau("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, rar)
	-- Bonus de la paire sur les chances de mutation et de taille (D-41)
	local bonus = Config.bonus(numero)
	local lblBonus = texte("Bonus", Style.GRIS_TEXTE, 10, {
		Position = UDim2.fromOffset(6, HAUTEUR_IMAGE + 62),
		Size = UDim2.new(1, -12, 0, 14),
		FontFace = Style.POLICE_TEXTE,
		Text = if bonus <= 1
			then Textes.CHAUSSURES_SANS_BONUS
			else string.format(Textes.CHAUSSURES_BONUS, (string.gsub(string.format("%.2f", bonus), "%.", ","))),
		ZIndex = 4,
	}, cadre)
	lblBonus.UIStroke.Enabled = false

	local b, degrade, libelle = Style.bouton("Bouton", "vert", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -8),
		Size = UDim2.new(1, -16, 0, 38),
		ZIndex = 5,
	}, 16, cadre)
	libelle.ZIndex = 6
	local luisance = Style.luire(b)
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
		camera = camera,
		centre = centre,
		recul = recul,
		bouton = b,
		degrade = degrade,
		libelle = libelle,
		bord = bord,
		couleur = couleur,
		x = x,
		luisance = luisance,
		fond = fond,
	}
end

-- Pixels de l'écran par point de conception, dans la rangée (CanvasPosition se compte en pixels)
local function echelleRangee(): number
	return math.max(liste.AbsoluteCanvasSize.X / LARGEUR_RANGEE, 0.01)
end

-- Seules les cartes à l'écran (et une ou deux de chaque côté, pour la manette) sont affichées : 60 modèles 3D d'un
-- coup seraient trop lourds sur téléphone
local function majVisibles()
	local gauche = liste.CanvasPosition.X / echelleRangee()
	for _, carte in cartes do
		carte.cadre.Visible = carte.x + LARGEUR_CARTE > gauche - 1.5 * PAS
			and carte.x < gauche + LARGEUR_VUE + 1.5 * PAS
	end
end

-- Met la paire au centre de la rangée
local function allerA(numero: number, anime: boolean)
	numeroVise = math.clamp(numero, 1, #Config.PAIRES)
	local x = MARGE + (numeroVise - 1) * PAS + (LARGEUR_CARTE - LARGEUR_VUE) / 2
	local cible = Vector2.new(math.clamp(x, 0, LARGEUR_RANGEE - LARGEUR_VUE) * echelleRangee(), 0)
	if anime then
		TweenService:Create(liste, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			CanvasPosition = cible,
		}):Play()
	else
		liste.CanvasPosition = cible
	end
end

-- Manette : la sélection suit la rangée
local function selectionner(numero: number)
	if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(ecran) then
		local carte = cartes[Config.PAIRES[numero].id]
		carte.cadre.Visible = true
		GuiService.SelectedObject = carte.bouton
	end
end

-- Prochaine paire à acheter (ou paire portée si tout est acheté)
local function numeroUtile(): number
	for numero, paire in Config.PAIRES do
		if not etat.possede[paire.id] then
			return numero
		end
	end
	return Config.NUMERO[etat.porte] or 1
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
	lblPieces = texte("Pieces", Style.ARGENT, 20, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -54, 0, 10),
		Size = UDim2.new(0.5, -54, 1, -10),
		TextXAlignment = Enum.TextXAlignment.Right,
	}, f.bandeau)

	-- Largeur de la rangée fixée ici : AutomaticCanvasSize se trompe sous un UIScale
	liste = nouveau("ScrollingFrame", {
		Name = "Liste",
		Position = UDim2.fromOffset(14, 8),
		Size = UDim2.new(1, -28, 1, -16),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = Style.OR,
		ScrollingDirection = Enum.ScrollingDirection.X,
		CanvasSize = UDim2.fromOffset(LARGEUR_RANGEE, 0),
		ZIndex = 2,
	}, f.corps)
	for numero, paire in Config.PAIRES do
		nouvelleCarte(paire, numero)
	end
	ecran.Parent = joueur:WaitForChild("PlayerGui")
	return f.fermer
end

-- Manette et clavier : LB/RB ou Q/E sautent d'un monde, écran ouvert seulement
local ACTION_ZONES = "ChaussuresZones"
local function changerZone(_, etatEntree: Enum.UserInputState, entree: InputObject)
	if etatEntree ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end
	local sens = if entree.KeyCode == Enum.KeyCode.ButtonL1 or entree.KeyCode == Enum.KeyCode.Q then -1 else 1
	local milieu = liste.CanvasPosition.X / echelleRangee() + LARGEUR_VUE / 2
	local zone = math.floor((milieu - MARGE) / (PAS * PAR_ZONE)) + 1 + sens
	local numero = math.clamp((zone - 1) * PAR_ZONE + 2, 1, #Config.PAIRES) -- paire du milieu du monde
	allerA(numero, true)
	selectionner(numero)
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
	local numero = numeroUtile()
	ouvertureFin = os.clock() + 0.5 -- la fenêtre grandit en s'ouvrant : la rangée est recentrée à chaque image
	allerA(numero, false)
	majVisibles()
	Interface.ouvrir(ecran, cartes[Config.PAIRES[numero].id].bouton)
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
	-- illustrations des mondes chargées d'avance : sinon la rangée montre des fonds unis en défilant
	task.spawn(function()
		local fonds = {}
		for _, carte in cartes do
			table.insert(fonds, carte.fond)
		end
		ContentProvider:PreloadAsync(fonds)
	end)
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
	local function quitter()
		Interface.fermer(ecran)
		fermeSurAnneau = ouvertParAnneau
		ouvertParAnneau = false
	end
	fermer.Activated:Connect(quitter)
	Interface.surRetour(ecran, quitter)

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
		local nouvelle = false
		for id in etat.possede do
			nouvelle = nouvelle or not avant[id]
		end
		majCartes()
		if nouvelle then
			son:Play()
			-- la rangée avance jusqu'à la paire suivante : on achète à la suite sans bouger le doigt
			if ecran.Enabled then
				local numero = numeroUtile()
				allerA(numero, os.clock() >= ouvertureFin)
				selectionner(numero)
			end
		end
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
		local t = os.clock()
		if t < ouvertureFin then
			allerA(numeroVise, false)
		end
		majVisibles()
		local angle = t * 0.9
		local flotte = -2 + 2 * math.cos(t * math.pi) -- 4 points en 2 s, comme la planche
		for _, carte in cartes do
			if carte.cadre.Visible then
				if carte.camera then
					local centre = carte.centre :: Vector3
					carte.camera.CFrame =
						CFrame.lookAt(centre + CFrame.Angles(0, -angle, 0) * (carte.recul :: Vector3), centre)
				end
				carte.vue.Position = UDim2.fromOffset(6, 8 + flotte)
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
