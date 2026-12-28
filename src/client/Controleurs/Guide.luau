-- Guide (T-801) : premières minutes guidées, côté joueur. Voir Conception/Premières minutes.md et Config/Guide.
--   - Lit EtapeGuide et GuidePret, posés par le service Guide. Rien n'est montré aux autres joueurs.
--   - Bulle de consigne en haut au centre (écran « Guide », construit ici au style des écrans, Style) : icône de
--     l'étape dans une case bonbon qui déborde, texte, et une rangée de plots, un par étape, en or quand elle est faite ; « Bien joué ! » en vert et son à chaque étape finie, « Bravo » à la fin. Elle glisse sous le
--     bandeau d'AnnonceCapture tant qu'il est affiché.
--   - Rappels (RappelGuide, posé par le service) : bulle dorée à la place de la consigne, son de notification.
--   - Chevrons jaunes animés des pieds du joueur jusqu'à la cible (bande à plat au sol), et grosse flèche en cubes à plots qui tourne
--     et rebondit au-dessus d'elle. Rien pendant un saut.
local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"):WaitForChild("Guide"))
local Textes = require(Shared:WaitForChild("Config"):WaitForChild("Textes"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Style = require(script.Parent.Parent:WaitForChild("Style"))

local player = Players.LocalPlayer

local Guide = {}

-- Habits de la bulle : dégradés du fond et de la case de l'icône, couleur du liseré
local HABITS = {
	consigne = { fond = { Style.NUIT_HAUT, Style.NUIT_BAS }, lisere = Style.OR, case = Style.COULEURS.violet },
	validee = { fond = Style.COULEURS.vert, lisere = Style.BLANC, case = Style.COULEURS.blanc },
	rappel = { fond = Style.COULEURS.or_, lisere = Style.BLANC, case = Style.COULEURS.violet },
}

local ecran: ScreenGui
local bulle: Frame
local texte: TextLabel
local icone: ImageLabel
local case: Frame -- case de l'icône
local rangee: Frame -- plots de l'avancement
local plots: { Frame } = {}
local etapeMontree: number? = nil -- étape affichée par les plots
local tactile = false -- téléphone : bulle plus petite, collée en haut
local trait: UIStroke -- liseré
local habitActuel: string? = nil
local hautActuel = Config.BULLE_HAUT
local fleche: Model -- grosse flèche en cubes à plots, hors du monde quand elle est cachée
local depart: Attachment? -- aux pieds du personnage
local ruban: Part -- bande invisible à plat, du joueur à la cible ; porte les chevrons
local chevrons: Texture

local derniereEtape: number? = nil
local valideeJusqua = 0 -- os.clock() jusqu'où le « ✓ » reste affiché
local bravoJusqua = 0

---------------------------------------------------------------- Cibles

local function monEnclos(): Model?
	local numero = player:GetAttribute("Enclos")
	if numero == nil then
		return nil
	end
	for _, m in CollectionService:GetTagged("Enclos") do
		if m:IsA("Model") and m:GetAttribute("Numero") == numero then
			return m
		end
	end
	return nil
end

local function monPoste(): Instance?
	local numero = player:GetAttribute("Enclos")
	for _, p in CollectionService:GetTagged("PosteSquat") do
		if numero ~= nil and p:GetAttribute("Enclos") == numero then
			return p
		end
	end
	return nil
end

local function dessus(objet: Instance?): Vector3?
	if objet and objet:IsA("BasePart") then
		return objet.Position + Vector3.new(0, objet.Size.Y / 2, 0)
	elseif objet and objet:IsA("Model") then
		local cf, taille = objet:GetBoundingBox()
		return cf.Position - Vector3.new(0, taille.Y / 2, 0)
	end
	return nil
end

-- Point au sol de la cible et hauteur de la grosse flèche au-dessus de ce point
local function cible(nom: string): (Vector3?, number)
	if nom == "Aire" then
		return dessus(CollectionService:GetTagged("AireSaut")[1]), Config.FLECHE_HAUTEUR
	elseif nom == "Enclos" then
		local m = monEnclos()
		return dessus(m and m:FindFirstChild("Sol")), Config.FLECHE_HAUTEUR
	elseif nom == "Machine" or nom == "Cage" then
		local poste = monPoste()
		local emprise = poste and poste:FindFirstChild("Emprise")
		local machine = poste and poste:FindFirstChild("Machine")
		local sol = dessus(emprise)
		local haut = Config.FLECHE_HAUTEUR
		if sol and machine and machine:IsA("Model") then
			local cf, taille = machine:GetBoundingBox()
			haut = cf.Position.Y + taille.Y / 2 - sol.Y + (if nom == "Cage" then 9 else 3)
		end
		return sol, haut
	elseif nom == "Chaussures" then
		local m = monEnclos()
		for _, stand in CollectionService:GetTagged("StandChaussures") do
			if m and stand:IsDescendantOf(m) then
				return dessus(stand:FindFirstChild("Emprise") or stand), Config.FLECHE_HAUTEUR + 4
			end
		end
	elseif nom == "Vente" then
		local stand = CollectionService:GetTagged("StandVente")[1]
		return dessus(stand and (stand:FindFirstChild("Emprise") or stand)), Config.FLECHE_HAUTEUR + 6
	elseif nom == "Agrandir" then
		local m = monEnclos()
		local panneau = m and m:FindFirstChild("PanneauAgrandir")
		if panneau and panneau:IsA("Model") then
			local cf, taille = panneau:GetBoundingBox()
			return cf.Position - Vector3.new(0, taille.Y / 2, 0), taille.Y + 3
		end
		return dessus(panneau), Config.FLECHE_HAUTEUR
	end
	return nil, 0
end

---------------------------------------------------------------- Construction

-- Place de la bulle sans bandeau affiché : sur téléphone, dans la bande du haut de Roblox (l'écran commence dessous)
local function hautBulle(): number
	if tactile then
		return Config.BULLE_HAUT_TACTILE - GuiService:GetGuiInset().Y
	end
	return Config.BULLE_HAUT
end

-- Bulle au style des écrans (Style, D-57) : fond en dégradé, contour sombre, liseré, reflet, icône et texte épais
local function construireBulle()
	tactile = Interface.tactile()
	hautActuel = hautBulle()
	ecran = Style.nouveau("ScreenGui", {
		Name = "Guide",
		ResetOnSpawn = false,
		DisplayOrder = 15,
		IgnoreGuiInset = false, -- comme AnnonceCapture : mêmes coordonnées pour passer sous son bandeau
	}, player:WaitForChild("PlayerGui"))

	bulle = Style.nouveau("Frame", {
		Name = "Bulle",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, hautActuel),
		AutomaticSize = Enum.AutomaticSize.XY,
		Visible = false,
	}, ecran)
	Style.coins(bulle, 16)
	Style.contour(bulle, Style.ENCRE, 3)
	Style.degrade(bulle, { Style.NUIT_HAUT, Style.NUIT_BAS })
	local lisere = Style.nouveau("Frame", {
		Name = "Lisere",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -4, 1, -4),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, bulle)
	Style.coins(lisere, 14)
	trait = Style.nouveau("UIStroke", { Color = Style.OR, Thickness = 2 }, lisere)
	Style.reflet(bulle, 0.35, 0.45)
	local echelle = Style.nouveau("UIScale", { Name = "Echelle" }, bulle)
	Interface.suivreEchelle(echelle, if tactile then Config.BULLE_FACTEUR_TACTILE else 1)

	Style.balayer(bulle)

	-- Case de l'icône, à cheval sur le bord gauche, un peu penchée comme un autocollant
	case = Style.nouveau("Frame", {
		Name = "Case",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 16, 0.5, 0),
		Size = UDim2.fromOffset(Config.CASE_TAILLE, Config.CASE_TAILLE),
		Rotation = -6,
		ZIndex = 5,
	}, bulle)
	Style.coins(case, 13)
	Style.contour(case, Style.ENCRE, 3)
	Style.degrade(case, Style.COULEURS.violet)
	Style.reflet(case, 0.5, 0.45)
	icone = Style.nouveau("ImageLabel", {
		Name = "Icone",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.86, 0.86),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 6,
	}, case)

	local contenu = Style.nouveau("Frame", {
		Name = "Contenu",
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, bulle)
	Style.nouveau("UIPadding", {
		PaddingTop = UDim.new(0, 7),
		PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 54),
		PaddingRight = UDim.new(0, 20),
	}, contenu)
	Style.nouveau("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 5),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, contenu)
	texte = Style.texte("Texte", Style.BLANC, 22, {
		LayoutOrder = 1,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 26),
	}, contenu)
	rangee = Style.nouveau("Frame", {
		Name = "Plots",
		LayoutOrder = 2,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, Config.PLOT_TAILLE),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, contenu)
	Style.nouveau("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, rangee)
	for i = 1, #Config.ETAPES do
		local p = Style.nouveau("Frame", {
			Name = "Plot",
			LayoutOrder = i,
			Size = UDim2.fromOffset(Config.PLOT_TAILLE, Config.PLOT_TAILLE),
			BackgroundColor3 = Style.ENCRE,
			ZIndex = 3,
		}, rangee)
		Style.coins(p, Config.PLOT_TAILLE)
		Style.contour(p, Style.ENCRE, 2)
		plots[i] = p
	end
end

-- Plots : en or pour les étapes faites, blanc pour celle en cours, sombres ensuite ; celui qui vient de s'allumer grossit
local function montrerPlots(etape: number?)
	if etape == etapeMontree then
		return
	end
	local avant = etapeMontree
	etapeMontree = etape
	rangee.Visible = etape ~= nil
	if not etape then
		return
	end
	for i, p in plots do
		p.BackgroundColor3 = if i < etape then Style.OR elseif i == etape then Style.BLANC else Style.NUIT_CLAIR
		if avant and i >= avant and i < etape then
			Interface.rebond(p, 2)
		end
	end
end

local function construireFleches()
	ruban = Instance.new("Part")
	ruban.Anchored = true
	ruban.CanCollide = false
	ruban.CanQuery = false
	ruban.CanTouch = false
	ruban.Transparency = 1
	ruban.Name = "GuideChevrons"
	ruban.CastShadow = false
	chevrons = Instance.new("Texture")
	chevrons.Name = "Chevrons"
	chevrons.Face = Enum.NormalId.Top
	chevrons.Texture = Config.CHEVRONS
	chevrons.StudsPerTileU = Config.CHEVRONS_LONGUEUR
	chevrons.StudsPerTileV = Config.CHEVRONS_LARGEUR
	chevrons.Color3 = Config.COULEUR
	chevrons.Transparency = 1
	chevrons.Parent = ruban
	ruban.Parent = workspace

	-- Flèche en cubes à plots, comme la map et les animaux : une tige et trois étages de plus en plus étroits
	fleche = Instance.new("Model")
	fleche.Name = "GuideFleche"
	local t = Config.FLECHE_TAILLE
	local function cube(largeur: number, hauteur: number, y: number)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Color = Config.COULEUR
		p.Material = Enum.Material.Plastic
		for _, face in { "Top", "Bottom", "Left", "Right", "Front", "Back" } do
			(p :: any)[face .. "Surface"] = Enum.SurfaceType.Studs
		end
		p.Size = Vector3.new(largeur, hauteur, largeur) * t
		p.CFrame = CFrame.new(0, y * t, 0)
		p.Parent = fleche
	end
	cube(0.4, 0.5, 0.45)
	cube(1, 0.25, 0.075)
	cube(0.65, 0.25, -0.175)
	cube(0.3, 0.25, -0.425)
	fleche.WorldPivot = CFrame.new()
	local contour = Instance.new("Highlight")
	contour.FillTransparency = 1
	contour.OutlineColor = Config.CONTOUR
	contour.OutlineTransparency = 0
	contour.DepthMode = Enum.HighlightDepthMode.Occluded
	contour.Parent = fleche
end

local function accrocherPersonnage(char: Model)
	local hrp = char:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hrp then
		return
	end
	local a = Instance.new("Attachment")
	a.Name = "GuideDepart"
	a.Position = Vector3.new(0, -(hrp.Size.Y / 2 + (if hum then hum.HipHeight else 2)) + 0.3, 0)
	a.Parent = hrp
	depart = a
end

---------------------------------------------------------------- Affichage

-- etape : étape en cours, pour les plots (nil : pas de plots)
local function montrerTexte(t: string, habit: string, image: string?, etape: number?)
	local nouveau = not bulle.Visible or texte.Text ~= t
	texte.Text = t
	if habit ~= habitActuel then
		habitActuel = habit
		Style.degrade(bulle, HABITS[habit].fond)
		Style.degrade(case, HABITS[habit].case)
		trait.Color = HABITS[habit].lisere
	end
	icone.Image = image or ""
	montrerPlots(etape)
	bulle.Visible = true
	if nouveau then
		Interface.rebond(bulle, 1.1)
		Interface.rebond(icone, 1.35) -- l'icône saute dans sa case
	end
end

-- Bas (px, dans le repère de son écran) du bandeau le plus bas de l'écran nom, 0 s'il n'y en a pas d'affiché :
-- dossier : où chercher (l'écran, ou un cadre de l'écran) ; bandeau : nom des bandeaux
local function basDesBandeaux(nom: string, dossier: string?, bandeau: string): number
	local autre = player.PlayerGui:FindFirstChild(nom)
	if not (autre and autre:IsA("ScreenGui")) then
		return 0
	end
	local parent = if dossier then autre:FindFirstChild(dossier) else autre
	local bas = 0
	for _, b in if parent then parent:GetChildren() else {} do
		if b.Name == bandeau and b:IsA("GuiObject") and b.Visible then
			bas = math.max(bas, b.AbsolutePosition.Y + b.AbsoluteSize.Y - autre.AbsolutePosition.Y)
		end
	end
	return bas
end

-- Haut de la bulle : sous le bandeau d'AnnonceCapture et sous les bandeaux de Notifications quand ils sont affichés,
-- sinon à sa place ; elle y glisse
local function placerBulle(dt: number)
	local haut = hautBulle()
	local bas =
		math.max(basDesBandeaux("AnnonceCapture", nil, "Bandeau"), basDesBandeaux("Notifications", "Liste", "Notif"))
	if bas > 0 then
		haut = math.max(haut, bas + Config.BULLE_ECART_ANNONCE)
	end
	hautActuel += (haut - hautActuel) * (1 - math.exp(-dt * Config.BULLE_GLISSE))
	bulle.Position = UDim2.new(0.5, 0, 0, math.floor(hautActuel + 0.5))
end

local function cacherFleches()
	chevrons.Transparency = 1
	fleche.Parent = nil
end

-- Étend la bande du joueur à la cible : à plat, X vers le joueur (sur la face du dessus, l'image va
-- de X+ à X-, donc pointe vers la cible). Le motif part de la cible : il ne suit pas les pas du joueur.
local function etendreChevrons(de: Vector3, vers: Vector3, maintenant: number)
	local chemin = vers - de
	local longueur = chemin.Magnitude
	local x = -chemin.Unit
	local z = x:Cross(Vector3.yAxis).Unit
	ruban.Size = Vector3.new(longueur, 0.05, Config.CHEVRONS_LARGEUR)
	ruban.CFrame = CFrame.fromMatrix((de + vers) / 2, x, z:Cross(x))
	chevrons.OffsetStudsU = -(maintenant * Config.CHEVRONS_VITESSE * Config.CHEVRONS_LONGUEUR + longueur)
		% Config.CHEVRONS_LONGUEUR
	chevrons.Transparency = 0
end

-- Pointe les flèches sur la cible nommée (Guide.ETAPES[].cible, Guide.RAPPELS[].cible) ; nil : pas de flèche
local function pointer(nom: string?, maintenant: number)
	local point: Vector3?, haut = nil, 0
	if nom then
		point, haut = cible(nom)
	end
	if not point then
		cacherFleches()
		return
	end
	local rebond = math.abs(math.sin(maintenant * math.pi / Config.FLECHE_PERIODE)) * Config.FLECHE_REBOND
	fleche:PivotTo(
		CFrame.new(point + Vector3.new(0, haut + rebond, 0))
			* CFrame.Angles(0, maintenant * 2 * math.pi / Config.FLECHE_TOUR, 0)
	)
	fleche.Parent = workspace
	local hrp = depart and depart.Parent :: BasePart?
	local loin = hrp ~= nil
		and (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - Vector3.new(point.X, 0, point.Z)).Magnitude
			> Config.CHEVRONS_PRES
	if loin and depart then
		etendreChevrons(depart.WorldPosition, point + Vector3.new(0, 0.3, 0), maintenant)
	else
		chevrons.Transparency = 1
	end
end

local function consigne(etape: number): string
	local e = Config.ETAPES[etape]
	if not e then
		return ""
	end
	if Interface.manette() then
		if e.cle == "POSER" then
			return string.format(
				Textes.GUIDE_POSER_MANETTE,
				Interface.nomTouche(Enum.KeyCode.ButtonSelect),
				Interface.nomTouche(Enum.KeyCode.ButtonA)
			)
		elseif e.cle == "PASTILLE" then
			return string.format(Textes.GUIDE_PASTILLE_MANETTE, Interface.nomTouche(Enum.KeyCode.ButtonX))
		end
	end
	if e.cle == "POSER" and UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return Textes.GUIDE_POSER_TACTILE
	end
	return Textes["GUIDE_" .. e.cle] or ""
end

local function texteRappel(cle: string): string
	local t = Textes["RAPPEL_" .. cle] or ""
	if cle == "MUTE" then
		local detail = player:GetAttribute("RappelDetail")
		return string.format(t, Style.majuscules(if type(detail) == "string" then detail else ""))
	end
	return t
end

local function changementEtape()
	local etape = player:GetAttribute("EtapeGuide")
	if type(etape) ~= "number" then
		derniereEtape = nil
		return
	end
	if derniereEtape and etape > derniereEtape then
		if etape >= Config.FIN then
			bravoJusqua = os.clock() + Config.BRAVO_DUREE
			Audio.jouer("Niveau")
		else
			valideeJusqua = os.clock() + Config.VALIDEE_DUREE
			Audio.jouer("JaugeParfait")
		end
	end
	derniereEtape = etape
end

local function image(dt: number)
	local maintenant = os.clock()
	placerBulle(dt)
	local enSaut = player:GetAttribute("EnSaut") == true
	if maintenant < bravoJusqua then
		cacherFleches()
		montrerTexte(Textes.GUIDE_BRAVO, "validee", Config.ICONE_VALIDEE, Config.FIN)
		return
	end
	if maintenant < valideeJusqua then
		cacherFleches()
		montrerTexte(Textes.GUIDE_VALIDEE, "validee", Config.ICONE_VALIDEE, derniereEtape)
		return
	end
	-- Un rappel passe avant la consigne de l'étape
	local cleRappel = player:GetAttribute("RappelGuide")
	local rappel = type(cleRappel) == "string" and Config.RAPPELS[cleRappel]
	if rappel and not enSaut then
		if Interface.menuOuvert() then
			bulle.Visible = false
		else
			montrerTexte(texteRappel(cleRappel :: string), "rappel", rappel.icone)
		end
		pointer(rappel.cible, maintenant)
		return
	end
	local etape = player:GetAttribute("EtapeGuide")
	local e = type(etape) == "number" and Config.ETAPES[etape]
	if not (e and player:GetAttribute("GuidePret") == true and not enSaut) then
		bulle.Visible = false
		cacherFleches()
		return
	end
	local t = consigne(etape :: number)
	if t ~= "" and not Interface.menuOuvert() then
		montrerTexte(t, "consigne", e.icone, etape :: number)
	else
		bulle.Visible = false
	end
	pointer(e.cible, maintenant)
end

function Guide.demarrer()
	construireBulle()
	construireFleches()
	if player.Character then
		task.spawn(accrocherPersonnage, player.Character)
	end
	player.CharacterAdded:Connect(accrocherPersonnage)
	player:GetAttributeChangedSignal("EtapeGuide"):Connect(changementEtape)
	changementEtape()
	player:GetAttributeChangedSignal("RappelGuide"):Connect(function()
		if player:GetAttribute("RappelGuide") ~= nil then
			Audio.ui("Notification")
		end
	end)
	RunService.RenderStepped:Connect(image)
end

return Guide
