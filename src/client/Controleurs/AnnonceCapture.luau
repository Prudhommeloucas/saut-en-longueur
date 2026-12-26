-- AnnonceCapture : bandeau en haut de l'écran quand un joueur du serveur attrape un animal assez rare (secret, Titan… :
-- Config/Annonce, envoyé par le service Capture), avec l'animal en vignette et une fanfare courte (Config/Sons.Annonce).
-- Effets visuels.md (« Animal secret ou Titan : annonce à tout le serveur »), Sons et musique.md (`annonce_serveur`).
-- Pendant un saut et sa révélation, le contrôleur Saut masque cet écran : l'annonce attend qu'il soit rendu, et repasse si un
-- saut la coupe trop tôt (H-034). Les annonces se suivent, une à la fois.
-- Style de la maquette « 13 · Annonce » de la planche Jackpot (T-502) : bandeau bleu nuit au contour aux couleurs de la
-- rareté qui tourne, reflet qui balaie, vignette dans une case violette lumineuse, « ANNONCE DU SERVEUR » en or,
-- animal en majuscules à sa couleur, étoile qui scintille en haut à droite.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Remotes = require(Shared:WaitForChild("Remotes"))
local AnnonceConfig = require(Config:WaitForChild("Annonce"))
local Sons = require(Config:WaitForChild("Sons"))
local Textes = require(Config:WaitForChild("Textes"))
local Index = require(Config:WaitForChild("Index"))
local RevConfig = require(Config:WaitForChild("Revelation"))
local Habillage = require(Shared:WaitForChild("Util"):WaitForChild("HabillageAnimal"))
local Traduction = require(Shared:WaitForChild("Util"):WaitForChild("Traduction"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local Style = require(script.Parent.Parent:WaitForChild("Style"))

local player = Players.LocalPlayer

local OR = Style.OR
local HAUT_VISIBLE = UDim2.new(0.5, 0, 0, 12)
local HAUT_CACHE = UDim2.new(0.5, 0, 0, -110)

local Controleur = {}

type Annonce = { nom: string, espece: string, mutation: string?, taille: string? }

local file: { Annonce } = {}
local enCours = false
local ecran: ScreenGui
local son: Sound

-- Couleur en texte RichText, éclaircie si elle est trop sombre pour se lire sur le fond du bandeau
local function hex(c: Color3): string
	local lum = 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
	if lum < 0.55 then
		c = c:Lerp(Color3.new(1, 1, 1), (0.55 - lum) / 0.55 * 0.7)
	end
	return c:ToHex()
end

-- Couleur de la rareté d'une espèce ; pour le secret, les couleurs de son effet
local function couleursRarete(modele: Model): { Color3 }
	local rarete = modele:GetAttribute("Rarete")
	if rarete == "Secret" then
		local t = {}
		for _, h in RevConfig.COULEURS_SECRET do
			table.insert(t, Color3.fromHex(h))
		end
		return t
	end
	local r = type(rarete) == "string" and RevConfig.RARETES[rarete] or RevConfig.RARETES.Commun
	return { Color3.fromHex(Index.RARETES[r.indice].couleur) }
end

local function nouveau(classe: string, props: { [string]: any }, parent: Instance?): any
	local o = Instance.new(classe)
	for k, v in props do
		(o :: any)[k] = v
	end
	o.Parent = parent
	return o
end

-- Montre l'annonce ; rend faux si un saut l'a masquée avant qu'on ait eu le temps de la lire
local function montrer(a: Annonce): boolean
	local source = ReplicatedStorage:FindFirstChild("Assets")
	source = source and source:FindFirstChild("Animaux")
	local modeleEspece = source and source:FindFirstChild(a.espece) :: Model?
	if not modeleEspece then
		return true -- espèce inconnue : rien à montrer, on passe à la suivante
	end
	local couleurs = couleursRarete(modeleEspece)
	local mut = Habillage.mutation(a.mutation)
	local tailleInfo = Habillage.taille(a.taille)
	local nomComplet = Traduction.nomAnimal(
		Habillage.nom(modeleEspece),
		if mut then mut.nom else nil,
		if tailleInfo.id ~= "Normale" then tailleInfo.nom else nil
	)
	local couleurNom = if mut then Habillage.couleurMutation(mut.id) else couleurs[#couleurs]

	local bandeau = nouveau("Frame", {
		Name = "Bandeau",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = HAUT_CACHE,
		Size = UDim2.fromOffset(0, 76),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Style.BLANC,
		ClipsDescendants = true,
	}, ecran)
	nouveau("Folder", { Name = "Reflet" }, bandeau) -- Lumiere n'y touche pas
	nouveau("Folder", { Name = "Teinte" }, bandeau)
	Style.coins(bandeau, 16)
	Style.degrade(bandeau, { Style.NUIT_HAUT, Style.NUIT_BAS })
	local contour = Style.contour(bandeau, Color3.fromHex("3FE0FF"), 4)
	local degrade
	if #couleurs > 1 then
		local points = {}
		for i, c in couleurs do
			table.insert(points, ColorSequenceKeypoint.new((i - 1) / (#couleurs - 1), c))
		end
		degrade = nouveau("UIGradient", { Color = ColorSequence.new(points) }, contour)
	else
		-- une seule couleur : contour à sa couleur, avec un éclat blanc qui tourne
		degrade = nouveau("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, couleurs[1]),
				ColorSequenceKeypoint.new(0.45, couleurs[1]),
				ColorSequenceKeypoint.new(0.5, Style.BLANC),
				ColorSequenceKeypoint.new(0.55, couleurs[1]),
				ColorSequenceKeypoint.new(1, couleurs[1]),
			}),
		}, contour)
	end
	local echelle = nouveau("UIScale", { Name = "Echelle" }, bandeau)
	Interface.suivreEchelle(echelle)
	Style.balayer(bandeau)

	local contenu = nouveau("Frame", {
		Name = "Contenu",
		Size = UDim2.fromOffset(0, 76),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, bandeau)
	nouveau("UIPadding", {
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 34),
	}, contenu)
	nouveau("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 12),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, contenu)

	-- Vignette : l'animal, habillé de sa mutation, dans une case violette lumineuse
	local caseVue = nouveau("Frame", {
		Name = "Case",
		LayoutOrder = 1,
		Size = UDim2.fromOffset(58, 58),
		BackgroundColor3 = Style.BLANC,
		ZIndex = 2,
	}, contenu)
	Style.coins(caseVue, 12)
	Style.contour(caseVue, Style.ENCRE, 2)
	nouveau("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("C9A6FF")),
			ColorSequenceKeypoint.new(0.45, Color3.fromHex("9B5CFF")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("1B1B2F")),
		}),
	}, caseVue)
	local vue = nouveau("ViewportFrame", {
		Name = "Vue",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(200, 200, 200),
		LightColor = Color3.new(1, 1, 1),
		ZIndex = 3,
	}, caseVue)
	local modele = Habillage.creer(a.espece, a.mutation, nil)
	if modele then
		Interface.vue(vue, modele, 0.75)
	end

	local colonne = nouveau("Frame", {
		Name = "Colonne",
		LayoutOrder = 2,
		Size = UDim2.fromOffset(0, 58),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, contenu)
	nouveau("UIListLayout", {
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 2),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, colonne)
	Style.texte("Titre", OR, 12, {
		LayoutOrder = 1,
		Size = UDim2.fromOffset(0, 14),
		AutomaticSize = Enum.AutomaticSize.X,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "ANNONCE DU SERVEUR",
	}, colonne)
	local texte = nouveau("TextLabel", {
		Name = "Texte",
		LayoutOrder = 2,
		Size = UDim2.fromOffset(0, 28),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		FontFace = Style.POLICE_TEXTE,
		TextSize = 18,
		TextColor3 = Style.BLANC,
		TextXAlignment = Enum.TextXAlignment.Left,
		RichText = true,
		ZIndex = 3,
		Text = string.format(
			Textes.ANNONCE_CAPTURE,
			string.format("<b>%s</b>", a.nom),
			string.format(
				'<font family="rbxasset://fonts/families/GothamSSm.json" weight="heavy" size="21" color="#%s"><i>%s</i></font>',
				hex(couleurNom),
				Style.majuscules(nomComplet)
			)
		),
	}, colonne)
	nouveau("UIStroke", { Thickness = 2, Color = Style.ENCRE }, texte)

	-- Étoile qui scintille en haut à droite
	local etoile = nouveau("Frame", {
		Name = "Etoile",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -16, 0, 16),
		Size = UDim2.fromOffset(12, 12),
		Rotation = 45,
		BackgroundColor3 = Color3.fromHex("FFF3B0"),
		ZIndex = 3,
	}, bandeau)
	Style.coins(etoile, 2)
	nouveau("UIStroke", { Color = OR, Thickness = 1.5 }, etoile)
	local scintille = nouveau("UIScale", { Name = "Scintille" }, etoile)
	TweenService
		:Create(
			scintille,
			TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ Scale = 0.5 }
		)
		:Play()

	-- Entrée, attente, sortie ; le contour du secret tourne pendant ce temps
	son.TimePosition = 0
	son:Play()
	TweenService
		:Create(bandeau, TweenInfo.new(AnnonceConfig.ENTREE, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = HAUT_VISIBLE,
		})
		:Play()
	local debut = os.clock()
	while os.clock() - debut < AnnonceConfig.DUREE - AnnonceConfig.ENTREE do
		if not ecran.Enabled then
			son:Stop()
			bandeau:Destroy()
			return os.clock() - debut >= AnnonceConfig.DUREE_LUE
		end
		degrade.Rotation = (os.clock() - debut) * 240 % 360
		task.wait()
	end
	local sortie = TweenService:Create(
		bandeau,
		TweenInfo.new(AnnonceConfig.ENTREE, Enum.EasingStyle.Back, Enum.EasingDirection.In),
		{ Position = HAUT_CACHE }
	)
	sortie:Play()
	sortie.Completed:Wait()
	bandeau:Destroy()
	return true
end

-- Attend que l'écran soit visible depuis APRES_SAUT secondes de suite
local function attendreEcran()
	local depuis = os.clock()
	while os.clock() - depuis < AnnonceConfig.APRES_SAUT do
		task.wait(0.1)
		if not ecran.Enabled then
			depuis = os.clock()
		end
	end
end

local function suivante()
	if enCours then
		return
	end
	enCours = true
	while #file > 0 do
		attendreEcran()
		local a = table.remove(file, 1) :: Annonce
		local ok, vue = pcall(montrer, a)
		if not ok then
			warn("[AnnonceCapture] " .. tostring(vue))
		elseif not vue then
			table.insert(file, 1, a)
		end
	end
	enCours = false
end

local function ajouter(a: Annonce)
	table.insert(file, a)
	while #file > AnnonceConfig.FILE_MAX do
		table.remove(file, 1)
	end
	task.spawn(suivante)
end

function Controleur.demarrer()
	ecran = nouveau("ScreenGui", {
		Name = "AnnonceCapture",
		ResetOnSpawn = false,
		DisplayOrder = 7, -- au-dessus de la révélation (6)
		IgnoreGuiInset = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, player:WaitForChild("PlayerGui"))
	local groupe = SoundService:FindFirstChild("Effets")
	son = nouveau("Sound", {
		Name = "Annonce",
		SoundId = Sons.Annonce,
		Volume = AnnonceConfig.SON_VOLUME,
		PlaybackSpeed = AnnonceConfig.SON_VITESSE,
		SoundGroup = if groupe and groupe:IsA("SoundGroup") then groupe else nil,
	}, ecran)

	Remotes.AnnonceCapture.OnClientEvent:Connect(
		function(_userId: unknown, nom: unknown, espece: unknown, mutation: unknown, taille: unknown)
			if type(nom) ~= "string" or type(espece) ~= "string" then
				return
			end
			ajouter({
				nom = nom,
				espece = espece,
				mutation = if type(mutation) == "string" then mutation else nil,
				taille = if type(taille) == "string" then taille else nil,
			})
		end
	)
end

return Controleur
