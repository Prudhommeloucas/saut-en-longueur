-- Interface : outils communs aux écrans construits dans StarterGui (HUD.md).
-- Un seul écran de menu ouvert à la fois ; mise à l'échelle selon la taille de l'écran ; manette ; animations
-- (survol et appui des boutons, fenêtre qui s'ouvre en pop, HUD qui glisse au bord pendant qu'un menu est ouvert).
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Audio = require(script.Parent:WaitForChild("Controleurs"):WaitForChild("Audio"))
local Lumiere = require(script.Parent:WaitForChild("Lumiere"))

local player = Players.LocalPlayer

local Interface = {}

local menus = {} -- ScreenGui de menu ouverts par Interface.ouvrir
local echelles: { [UIScale]: number } = {} -- UIScale à tenir à jour, avec leur facteur
local echelleActuelle = 1 -- échelle actuelle des écrans
local ouvert: ScreenGui? = nil -- menu ouvert
local retours: { [ScreenGui]: () -> () } = {} -- fermeture propre à un écran, pour la touche B (Interface.surRetour)
local ACTION_RETOUR = "FermerMenu" -- touche B de la manette, liée seulement pendant qu'un menu est ouvert
local enFermeture: { [ScreenGui]: {} } = {} -- menus en train de se refermer (jeton de l'animation)
local bords: { { objet: GuiObject, place: UDim2, cache: UDim2? } } = {} -- éléments du HUD qui glissent au bord
local animes = setmetatable({}, { __mode = "k" }) -- boutons déjà animés

local SURVOL, APPUI, ICONE_SURVOL = 1.08, 0.88, 1.22
local OUT, IN = Enum.EasingDirection.Out, Enum.EasingDirection.In
local ZONE_TACTILE = "ZoneTactile" -- zone de clic invisible autour d'un petit bouton
local BACK, QUAD = Enum.EasingStyle.Back, Enum.EasingStyle.Quad

-- Noms des touches de manette (Interface.nomTouche)
local NOMS_XBOX = {
	[Enum.KeyCode.ButtonA] = "A",
	[Enum.KeyCode.ButtonB] = "B",
	[Enum.KeyCode.ButtonX] = "X",
	[Enum.KeyCode.ButtonY] = "Y",
	[Enum.KeyCode.ButtonSelect] = "Vue",
}
local NOMS_PLAYSTATION = {
	[Enum.KeyCode.ButtonA] = "✕",
	[Enum.KeyCode.ButtonB] = "○",
	[Enum.KeyCode.ButtonX] = "□",
	[Enum.KeyCode.ButtonY] = "△",
	[Enum.KeyCode.ButtonSelect] = "Pavé tactile",
}

-- Taille de conception des écrans : téléphone en paysage
local LARGEUR, HAUTEUR = 844, 390
local ECHELLE_MAX = 1.5

-- Téléphone ou tablette sans clavier : le bas de l'écran est aux pouces (déplacement à gauche, saut à droite)
function Interface.tactile(): boolean
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

function Interface.ecran(nom: string): ScreenGui
	return player:WaitForChild("PlayerGui"):WaitForChild(nom) :: ScreenGui
end

local function majEchelles()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local taille = camera.ViewportSize
	echelleActuelle = math.clamp(math.min(taille.X / LARGEUR, taille.Y / HAUTEUR), 0.5, ECHELLE_MAX)
	for e, facteur in echelles do
		e.Scale = echelleActuelle * facteur
	end
end

-- Inscrit un UIScale (« Echelle ») pour qu'il suive la taille de l'écran (facteur : plus petit ou plus grand que
-- la taille de conception, 1 par défaut)
function Interface.suivreEchelle(echelle: UIScale, facteur: number?)
	echelles[echelle] = facteur or 1
	majEchelles()
end

local function tween(objet: Instance, duree: number, style: Enum.EasingStyle, sens: Enum.EasingDirection, props): Tween
	local t = TweenService:Create(objet, TweenInfo.new(duree, style, sens), props)
	t:Play()
	return t
end

-- UIScale « Rebond » d'un objet, créé au besoin (à 1 au repos : ne gêne pas la mise en page)
local function rebondDe(objet: GuiObject): UIScale
	local r = objet:FindFirstChild("Rebond") :: UIScale?
	if not r then
		r = Instance.new("UIScale")
		r.Name = "Rebond"
		r.Parent = objet
	end
	return r :: UIScale
end

-- Petit rebond : l'objet passe à la taille « pic » puis revient à 1
function Interface.rebond(objet: GuiObject, pic: number)
	local r = rebondDe(objet)
	r.Scale = pic
	tween(r, 0.35, BACK, OUT, { Scale = 1 })
end

-- Survol : le bouton grossit, son icône grossit et se dandine ; appui : il s'écrase ; relâché : il rebondit
local function animerBouton(b: GuiButton)
	if b.Name == ZONE_TACTILE then
		return -- c'est le bouton dessiné dessous qui s'anime (Interface.auDoigt)
	end
	local autre = b:FindFirstChildOfClass("UIScale")
	if animes[b] or (autre and autre.Name ~= "Rebond") then
		return
	end
	animes[b] = true
	-- UIScale grossit autour de l'ancre : on la met au centre, à position égale (sauf dans une liste qui place le bouton)
	if b.Parent and not b.Parent:FindFirstChildWhichIsA("UIGridStyleLayout") then
		local d = Vector2.new(0.5, 0.5) - b.AnchorPoint
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position += UDim2.new(
			b.Size.X.Scale * d.X,
			b.Size.X.Offset * d.X,
			b.Size.Y.Scale * d.Y,
			b.Size.Y.Offset * d.Y
		)
	end
	local r = rebondDe(b)
	local icone = b:FindFirstChild("Icone")
	local taille = if icone and icone:IsA("GuiObject") then icone.Size else nil
	local survole, appuye = false, false
	local dandine: RBXScriptConnection?

	local function maj(duree: number, style: Enum.EasingStyle)
		tween(r, duree, style, OUT, { Scale = if appuye then APPUI elseif survole then SURVOL else 1 })
	end
	local function majIcone()
		if not (icone and taille) then
			return
		end
		local k = if survole then ICONE_SURVOL else 1
		tween(icone, 0.25, BACK, OUT, {
			Size = UDim2.new(taille.X.Scale * k, taille.X.Offset * k, taille.Y.Scale * k, taille.Y.Offset * k),
		})
		if dandine then
			dandine:Disconnect()
			dandine = nil
		end
		if survole then
			local debut = os.clock()
			dandine = RunService.Heartbeat:Connect(function()
				icone.Rotation = 10 * math.sin((os.clock() - debut) * 9)
			end)
		else
			tween(icone, 0.25, BACK, OUT, { Rotation = 0 })
		end
	end
	local function survoler(oui: boolean)
		-- au doigt, il n'y a pas de survol (et la sortie ne vient pas toujours)
		if survole == oui or (oui and UserInputService:GetLastInputType() == Enum.UserInputType.Touch) then
			return
		end
		survole = oui
		appuye = appuye and oui
		maj(0.2, BACK)
		majIcone()
		if oui then
			Audio.ui("Survol")
		end
	end

	b.MouseEnter:Connect(function()
		survoler(true)
	end)
	b.MouseLeave:Connect(function()
		survoler(false)
	end)
	b.MouseButton1Down:Connect(function()
		appuye = true
		maj(0.08, QUAD)
	end)
	b.MouseButton1Up:Connect(function()
		appuye = false
		maj(0.35, BACK)
	end)
	b.Activated:Connect(function()
		appuye = false
		r.Scale = math.min(r.Scale, APPUI) -- manette : pas d'appui avant, on écrase ici
		maj(0.35, BACK)
		Audio.ui("Clic")
	end)
end

-- Branche action sur le bouton b. Écran tactile : le bouton répond aussi au doigt posé juste à côté, sans changer
-- d'apparence ; marges autour du dessin, en pixels de conception : gauche, haut, droite, bas (H-033).
-- La zone couvre le bouton et prend ses clics : une autre action branchée sur b.Activated ne serait pas appelée.
function Interface.auDoigt(b: GuiButton, marges: { number }, action: () -> ())
	b.Activated:Connect(action)
	if not UserInputService.TouchEnabled then
		return
	end
	local zone = Instance.new("ImageButton")
	zone.Name = ZONE_TACTILE
	zone.BackgroundTransparency = 1
	zone.ImageTransparency = 1
	zone.AutoButtonColor = false
	zone.Selectable = false -- manette : c'est le bouton dessiné qui se sélectionne
	zone.Position = UDim2.fromOffset(-marges[1], -marges[2])
	zone.Size = UDim2.new(1, marges[1] + marges[3], 1, marges[2] + marges[4])
	zone.ZIndex = 20
	zone.Parent = b
	local function taille(k: number, duree: number, style: Enum.EasingStyle)
		tween(rebondDe(b), duree, style, OUT, { Scale = k })
	end
	zone.MouseButton1Down:Connect(function()
		taille(APPUI, 0.08, QUAD)
	end)
	zone.MouseButton1Up:Connect(function()
		taille(1, 0.35, BACK)
	end)
	zone.MouseLeave:Connect(function()
		taille(1, 0.35, BACK)
	end)
	zone.Activated:Connect(function()
		Audio.ui("Clic")
		action()
	end)
end

-- Inscrit un élément du HUD qui glisse vers son bord le plus proche quand un menu s'ouvre (sauf celui qui l'a ouvert)
function Interface.auBord(objet: GuiObject)
	-- animer d'abord : animerBouton recentre l'ancre et déplace le bouton ; noter la place avant, c'était le faire
	-- revenir décalé d'une demi-taille (coupé au bord gauche) quand le DescendantAdded différé passait après
	if objet:IsA("GuiButton") then
		animerBouton(objet)
	end
	table.insert(bords, { objet = objet, place = objet.Position })
end

-- Change la place d'un élément inscrit par auBord (si un menu est ouvert, il y reviendra à la fermeture)
function Interface.deplacer(objet: GuiObject, place: UDim2)
	for _, e in bords do
		if e.objet == objet then
			e.place = place
		end
	end
	if ouvert == nil then
		objet.Position = place
	end
end

-- Position hors de l'écran, vers le bord le plus proche
local function horsEcran(objet: GuiObject, place: UDim2): UDim2
	local gui = objet:FindFirstAncestorWhichIsA("ScreenGui") :: ScreenGui
	local ecran, p, t = gui.AbsoluteSize, objet.AbsolutePosition, objet.AbsoluteSize
	local marge = 40 -- libellés qui débordent
	local choix = {
		{ p.X, Vector2.new(-(p.X + t.X + marge), 0) },
		{ ecran.X - p.X - t.X, Vector2.new(ecran.X - p.X + marge, 0) },
		{ ecran.Y - p.Y - t.Y, Vector2.new(0, ecran.Y - p.Y + marge) },
		{ p.Y, Vector2.new(0, -(p.Y + t.Y + marge + GuiService:GetGuiInset().Y)) }, -- jusqu'au-dessus de la barre de Roblox
	}
	table.sort(choix, function(a, b)
		return a[1] < b[1]
	end)
	-- dans un groupe mis à l'échelle, l'offset est multiplié par l'échelle du parent
	local parent = objet.Parent :: GuiObject
	local k = if parent:IsA("GuiObject") and parent.Size.X.Offset > 0
		then parent.AbsoluteSize.X / parent.Size.X.Offset
		else 1
	local d = choix[1][2] / k
	return place + UDim2.fromOffset(d.X, d.Y)
end

-- Fait glisser le HUD au bord si un menu est ouvert (sauf l'élément source), ou le ramène sinon
local function glisser(source: Instance?)
	for _, e in bords do
		if ouvert == nil or (source and (source == e.objet or source:IsDescendantOf(e.objet))) then
			tween(e.objet, 0.45, BACK, OUT, { Position = e.place })
		else
			if e.objet.Position == e.place or not e.cache then
				e.cache = horsEcran(e.objet, e.place)
			end
			tween(e.objet, 0.3, BACK, IN, { Position = e.cache })
		end
	end
end

local function echelleDe(ecran: ScreenGui): UIScale?
	return ecran:FindFirstChild("Echelle", true) :: UIScale?
end

-- Taille normale d'un UIScale suivi : l'échelle de l'écran fois son facteur
local function pleine(e: UIScale): number
	return echelleActuelle * (echelles[e] or 1)
end

-- Ouvre un écran de menu et ferme les autres ; cible : élément sélectionné à la manette ; source : bouton du HUD
-- qui l'ouvre (il reste en place quand le reste du HUD glisse au bord)
-- Manette (H-035) : vrai si le joueur s'en sert en ce moment (une manette seulement branchée ne compte pas)
function Interface.manette(): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
end

-- Nom court d'une touche de la manette branchée, pour les consignes : « A » et « Vue », ou « ✕ » et « Pavé tactile »
function Interface.nomTouche(touche: Enum.KeyCode): string
	local playstation = UserInputService:GetStringForKeyCode(Enum.KeyCode.ButtonA) == "ButtonCross"
	return (if playstation then NOMS_PLAYSTATION else NOMS_XBOX)[touche] or touche.Name
end

-- Image d'une touche de la manette, visible seulement quand le joueur s'en sert (visible : autre condition)
function Interface.imageTouche(
	parent: Instance,
	touche: Enum.KeyCode,
	place: UDim2,
	taille: UDim2,
	visible: (() -> boolean)?
)
	local image = Instance.new("ImageLabel")
	image.Name = "ToucheManette"
	image.BackgroundTransparency = 1
	image.AnchorPoint = Vector2.new(0.5, 0.5)
	image.Position = place
	image.Size = taille
	image.ScaleType = Enum.ScaleType.Fit
	image.ZIndex = 10
	image.Parent = parent
	local function maj()
		local oui = Interface.manette() and (visible == nil or visible())
		if oui then
			image.Image = UserInputService:GetImageForKeyCode(touche)
		end
		image.Visible = oui
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(maj)
	maj()
	return maj
end

-- Navigation à la manette (H-051) : le pavé tactile (bouton Vue sur Xbox) sélectionne un bouton du jeu, les flèches ou
-- le stick passent de l'un à l'autre, croix (A) appuie dessus, rond (B) ou le pavé tactile rend la main au personnage.
-- Roblox fait les déplacements et l'appui ; ici, on choisit seulement le premier bouton et on sort de la navigation.
-- Boutons posés dans le décor (cage, enclos) : le plus proche du joueur est le premier sélectionné, son image du pavé
-- tactile le montre.
type BoutonDecor = { bouton: GuiButton, distance: () -> number?, maj: () -> () }
local decor: { BoutonDecor } = {}

local function decorProche(): GuiButton?
	local meilleur, score = nil :: GuiButton?, math.huge
	for _, b in decor do
		local d = b.distance()
		if d and d < score then
			meilleur, score = b.bouton, d
		end
	end
	return meilleur
end

-- distance : du joueur au bouton (nil : hors de portée)
function Interface.boutonDecor(bouton: GuiButton, place: UDim2, taille: UDim2, distance: () -> number?)
	local maj = Interface.imageTouche(bouton, Enum.KeyCode.ButtonSelect, place, taille, function()
		return decorProche() == bouton
	end)
	table.insert(decor, { bouton = bouton, distance = distance, maj = maj })
	-- les flèches ne trouvent pas seules le chemin du décor vers l'écran
	local index = Interface.ecran("HudPrincipal"):WaitForChild("Gauche"):WaitForChild("Index") :: GuiObject
	bouton.NextSelectionLeft = index
	bouton.NextSelectionRight = index
	bouton.NextSelectionUp = index
	bouton.NextSelectionDown = index
	bouton.Destroying:Connect(function()
		for i, b in decor do
			if b.bouton == bouton then
				table.remove(decor, i)
				break
			end
		end
	end)
end

local function demarrerNavigation()
	GuiService.AutoSelectGuiEnabled = false -- sinon Roblox choisit lui-même le premier bouton
	local hud = Interface.ecran("HudPrincipal")
	local index = hud:WaitForChild("Gauche"):WaitForChild("Index") :: GuiObject
	-- vers le bas : Index, Boutique, puissance, sac à dos (les flèches ne trouvent pas seules le réglage de la puissance)
	local boutique = hud:WaitForChild("Gauche"):WaitForChild("Boutique") :: GuiObject
	local regler = hud:WaitForChild("Valeurs"):WaitForChild("Puissance"):WaitForChild("Regler") :: GuiObject
	local case1 = Interface.ecran("BarreSacADos"):WaitForChild("Barre"):WaitForChild("Case1") :: GuiObject
	boutique.NextSelectionDown = regler
	regler.NextSelectionUp = boutique
	regler.NextSelectionDown = case1
	UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.ButtonSelect then
			if ouvert then
				if not GuiService.SelectedObject then
					GuiService.SelectedObject = ouvert:FindFirstChild("Fermer", true) :: GuiObject?
				end
			elseif GuiService.SelectedObject then
				GuiService.SelectedObject = nil
			elseif hud.Enabled then
				GuiService.SelectedObject = decorProche() or index
			end
		elseif input.KeyCode == Enum.KeyCode.ButtonB and not ouvert and hud.Enabled then
			GuiService.SelectedObject = nil
		end
	end)
	-- mode saut : le HUD se cache, la sélection ne doit pas rester sur lui
	hud:GetPropertyChangedSignal("Enabled"):Connect(function()
		if not hud.Enabled and not ouvert then
			GuiService.SelectedObject = nil
		end
	end)
	task.spawn(function()
		while true do
			task.wait(0.2)
			if Interface.manette() then
				for _, b in decor do
					b.maj()
				end
			end
		end
	end)
end

-- Manette : ce que fait B sur cet écran, s'il faut plus que le refermer (Interface.fermer)
function Interface.surRetour(ecran: ScreenGui, fermer: () -> ())
	retours[ecran] = fermer
end

local function surB(_nom: string, etat: Enum.UserInputState, _entree: InputObject): Enum.ContextActionResult
	if etat == Enum.UserInputState.Begin and ouvert then
		local retour = retours[ouvert]
		if retour then
			retour()
		else
			Interface.fermer(ouvert)
		end
	end
	return Enum.ContextActionResult.Sink
end

-- cible : bouton sélectionné à la manette ; sans cible, la croix de l'écran
function Interface.ouvrir(ecran: ScreenGui, cible: GuiObject?, source: GuiObject?)
	for _, autre in menus do
		if autre ~= ecran then
			autre.Enabled = false
			enFermeture[autre] = nil
		end
	end
	if not table.find(menus, ecran) then
		table.insert(menus, ecran)
	end
	enFermeture[ecran] = nil
	ouvert = ecran
	ecran.Enabled = true
	local e = echelleDe(ecran)
	if e then
		e.Scale = pleine(e) * 0.6
		tween(e, 0.35, BACK, OUT, { Scale = pleine(e) })
	end
	Audio.ui("Ouvrir")
	glisser(source)
	ContextActionService:BindAction(ACTION_RETOUR, surB, false, Enum.KeyCode.ButtonB)
	if Interface.manette() then
		GuiService.SelectedObject = cible or ecran:FindFirstChild("Fermer", true) :: GuiObject?
	end
end

-- Vrai si un écran de menu est ouvert (le guide cache alors sa consigne, T-801)
function Interface.menuOuvert(): boolean
	return ouvert ~= nil
end

function Interface.fermer(ecran: ScreenGui)
	if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(ecran) then
		GuiService.SelectedObject = nil
	end
	if ouvert ~= ecran then
		if not enFermeture[ecran] then
			ecran.Enabled = false
		end
		return
	end
	ouvert = nil
	ContextActionService:UnbindAction(ACTION_RETOUR)
	glisser(nil)
	Audio.ui("Fermer")
	local jeton = {}
	enFermeture[ecran] = jeton
	local e = echelleDe(ecran)
	local function fin()
		if enFermeture[ecran] == jeton then
			enFermeture[ecran] = nil
			ecran.Enabled = false
			if e then
				e.Scale = pleine(e)
			end
		end
	end
	if e then
		tween(e, 0.15, BACK, IN, { Scale = pleine(e) * 0.6 }).Completed:Connect(fin)
	else
		fin()
	end
end

-- Nombre avec une virgule et au plus deux décimales (21,15)
function Interface.nombre(x: number): string
	local t = string.format("%.2f", x):gsub("%.?0+$", "")
	return (t:gsub("%.", ","))
end

-- Place un modèle au centre d'un ViewportFrame, vu de trois quarts face
function Interface.vue(vue: ViewportFrame, modele: Model, recul: number?)
	for _, enfant in vue:GetChildren() do
		if enfant:IsA("Model") or enfant:IsA("Camera") or enfant:IsA("WorldModel") then
			enfant:Destroy()
		end
	end
	modele:PivotTo(CFrame.new())
	modele.Parent = vue
	local cf, taille = modele:GetBoundingBox()
	local camera = Instance.new("Camera")
	local d = taille.Magnitude * (recul or 1.1)
	local centre = cf.Position
	camera.CFrame = CFrame.lookAt(centre + Vector3.new(d * 0.35, d * 0.25, -d), centre)
	camera.FieldOfView = 40
	camera.Parent = vue
	vue.CurrentCamera = camera
	return camera
end

function Interface.demarrer()
	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(majEchelles)
	end
	-- Tous les boutons du joueur, y compris ceux clonés plus tard dans les listes
	local playerGui = player:WaitForChild("PlayerGui")
	-- Lumière et fondus de couleur des menus (Lumiere.luau)
	Lumiere.demarrer(playerGui)
	for _, d in playerGui:GetDescendants() do
		if d:IsA("GuiButton") then
			animerBouton(d)
		end
	end
	playerGui.DescendantAdded:Connect(function(d)
		if d:IsA("GuiButton") then
			animerBouton(d)
		end
	end)
	task.spawn(demarrerNavigation)
end

return Interface
