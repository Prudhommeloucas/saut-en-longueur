-- AnnonceCapture : bandeau en haut de l'écran quand un joueur du serveur attrape un animal assez rare (secret, Titan… :
-- Config/Annonce, envoyé par le service Capture), avec l'animal en vignette et une fanfare courte (Config/Sons.Annonce).
-- Effets visuels.md (« Animal secret ou Titan : annonce à tout le serveur »), Sons et musique.md (`annonce_serveur`).
-- Le joueur qui attrape voit sa propre annonce après sa révélation. Les annonces se suivent, une à la fois.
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
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))

local player = Players.LocalPlayer

local POLICE = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Bold)
local FOND = Color3.fromHex("1B1B2F")
local OR = Color3.fromHex("FFD54A")
local HAUT_VISIBLE = UDim2.new(0.5, 0, 0, 10)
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

local function montrer(a: Annonce)
	local source = ReplicatedStorage:FindFirstChild("Assets")
	source = source and source:FindFirstChild("Animaux")
	local modeleEspece = source and source:FindFirstChild(a.espece) :: Model?
	if not modeleEspece then
		return
	end
	local couleurs = couleursRarete(modeleEspece)
	local mut = Habillage.mutation(a.mutation)
	local tailleInfo = Habillage.taille(a.taille)
	local mots = { Habillage.nom(modeleEspece) }
	if mut then
		table.insert(mots, mut.nom)
	end
	if tailleInfo.id ~= "Normale" then
		table.insert(mots, tailleInfo.nom)
	end
	local couleurNom = if mut then Habillage.couleurMutation(mut.id) else couleurs[#couleurs]

	local bandeau = nouveau("Frame", {
		Name = "Bandeau",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = HAUT_CACHE,
		Size = UDim2.fromOffset(0, 72),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = FOND,
		BackgroundTransparency = 0.08,
	}, ecran)
	nouveau("UICorner", { CornerRadius = UDim.new(0, 14) }, bandeau)
	local contour = nouveau("UIStroke", {
		Color = Color3.new(1, 1, 1),
		Thickness = 3.5,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, bandeau)
	local degrade
	if #couleurs > 1 then
		local points = {}
		for i, c in couleurs do
			table.insert(points, ColorSequenceKeypoint.new((i - 1) / (#couleurs - 1), c))
		end
		degrade = nouveau("UIGradient", { Color = ColorSequence.new(points) }, contour)
	else
		contour.Color = couleurs[1]
	end
	nouveau("UIPadding", {
		PaddingLeft = UDim.new(0, 8),
		PaddingRight = UDim.new(0, 22),
	}, bandeau)
	nouveau("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, bandeau)
	local echelle = nouveau("UIScale", { Name = "Echelle" }, bandeau)
	Interface.suivreEchelle(echelle)

	-- Vignette : l'animal, habillé de sa mutation
	local vue = nouveau("ViewportFrame", {
		Name = "Vue",
		LayoutOrder = 1,
		Size = UDim2.fromOffset(68, 68),
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(200, 200, 200),
		LightColor = Color3.new(1, 1, 1),
	}, bandeau)
	local modele = Habillage.creer(a.espece, a.mutation, nil)
	if modele then
		Interface.vue(vue, modele, 0.75)
	end

	local texte = nouveau("TextLabel", {
		Name = "Texte",
		LayoutOrder = 2,
		Size = UDim2.fromOffset(0, 56),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		FontFace = POLICE,
		TextSize = 24,
		TextColor3 = Color3.new(1, 1, 1),
		RichText = true,
		Text = string.format(
			Textes.ANNONCE_CAPTURE,
			string.format('<font color="#%s">%s</font>', hex(OR), a.nom),
			string.format('<font color="#%s">%s</font>', hex(couleurNom), table.concat(mots, " "))
		),
	}, bandeau)
	nouveau("UIStroke", { Thickness = 2, Color = Color3.new(0, 0, 0) }, texte)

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
		if degrade then
			degrade.Rotation = (os.clock() - debut) * 120 % 360
		end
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
end

local function suivante()
	if enCours then
		return
	end
	enCours = true
	while #file > 0 do
		local a = table.remove(file, 1) :: Annonce
		local ok, err = pcall(montrer, a)
		if not ok then
			warn("[AnnonceCapture] " .. tostring(err))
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
		function(userId: unknown, nom: unknown, espece: unknown, mutation: unknown, taille: unknown)
			if type(nom) ~= "string" or type(espece) ~= "string" then
				return
			end
			local a: Annonce = {
				nom = nom,
				espece = espece,
				mutation = if type(mutation) == "string" then mutation else nil,
				taille = if type(taille) == "string" then taille else nil,
			}
			if userId == player.UserId then
				-- sa propre capture : après la révélation (le serveur retire EnSaut au retour au spawn)
				task.spawn(function()
					local limite = os.clock() + AnnonceConfig.ATTENTE_SOI
					task.wait(1)
					while player:GetAttribute("EnSaut") and os.clock() < limite do
						task.wait(0.25)
					end
					ajouter(a)
				end)
			else
				ajouter(a)
			end
		end
	)
end

return Controleur
