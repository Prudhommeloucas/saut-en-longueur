-- SacADos (T-305) : la barre du sac à dos en bas au centre (écran BarreSacADos, plan hud_principal.luau) et la pose
-- des animaux dans l'enclos.
--   - Garde la liste de tous les animaux du joueur, envoyée par le serveur (« AnimauxEtat ») ; l'écran Animaux la lit
--     ici (SacADos.liste, SacADos.surChangement).
--   - Les dix cases montrent les animaux du sac à dos, du plus récent au plus ancien : vue du modèle, revenu par
--     seconde en haut, mutation en bas (étiquettes ajoutées ici, les cases du plan n'ont que la touche et la
--     « Lueur ») ; style de la maquette 1 de la planche Jackpot (T-502) : revenu en vert, lueur intérieure de la
--     couleur de la rareté, case de l'animal tenu plus haute et cerclée d'or.
--   - Clic sur une case (ou touche 1 à 0) : l'animal est pris et tenu dans la main du personnage (« TenirAnimal ») ;
--     un cercle de sa largeur suit la souris sur le sol de son enclos (rouge si l'enclos est plein) ; un clic sur ce
--     sol l'y pose (« RangerAnimal »). Recliquer la case, Échap ou une réapparition le relâche.
--   - Manette (H-051) : case choisie en navigation (pavé tactile, flèches, croix) ; le cercle se place devant le
--     personnage, croix (A) pose l'animal si ce point est dans l'enclos (sinon elle fait sauter), rond (B) le relâche.
--   - Vente et cadenas (T-305) : SacADos.vendre, SacADos.vendreTout, SacADos.garder ; à chaque vente faite
--     (« VenteFaite ») : son de caisse et « +$… » qui monte depuis l'argent du HUD.
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Textes = require(Shared:WaitForChild("Config"):WaitForChild("Textes"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Map = require(Shared:WaitForChild("Util"):WaitForChild("Map"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Habillage = require(Shared:WaitForChild("Util"):WaitForChild("HabillageAnimal"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local Style = require(script.Parent.Parent:WaitForChild("Style"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Sons = require(Shared:WaitForChild("Config"):WaitForChild("Sons"))
local Cri = require(Shared:WaitForChild("Util"):WaitForChild("Cri"))
local IndexConfig = require(Shared:WaitForChild("Config"):WaitForChild("Index"))

local player = Players.LocalPlayer

export type Animal = {
	n: number, -- position dans la liste du serveur (identifiant pour RangerAnimal)
	espece: string,
	mutation: string?,
	taille: string?,
	revenu: number,
	prix: number, -- prix de vente
	dansEnclos: boolean,
	garde: boolean, -- sous cadenas : ne se vend pas
}

local SacADos = {}
SacADos.liste = {} :: { Animal }

local POLICE = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
local JAUNE = Color3.fromHex("#FFC21A") -- or du style Jackpot
local ARGENT = Color3.fromHex("#5EF08E")
local ENCRE = Color3.fromHex("#07122B")
local ACTION_POSER = "PoserAnimal" -- croix (A) de la manette, liée seulement avec un animal en main
local DEVANT = 3 -- studs entre le personnage et le bord de l'animal posé à la manette
local CASE = Vector2.new(46, 50) -- taille d'une case ; celle de l'animal tenu fait 56 de haut
local ROUGE = Color3.fromHex("#FF5A5A")
local TOUCHES = {
	Enum.KeyCode.One,
	Enum.KeyCode.Two,
	Enum.KeyCode.Three,
	Enum.KeyCode.Four,
	Enum.KeyCode.Five,
	Enum.KeyCode.Six,
	Enum.KeyCode.Seven,
	Enum.KeyCode.Eight,
	Enum.KeyCode.Nine,
	Enum.KeyCode.Zero,
}

type Case = {
	bouton: ImageButton,
	vue: ViewportFrame,
	revenu: TextLabel,
	mutation: TextLabel,
	cle: string?,
	bord: UIStroke?,
	lueur: Frame?,
}

local cases: { Case } = {}
local dansCase: { [number]: Animal } = {} -- [numéro de case] = animal
local ecouteurs: { () -> () } = {}
-- Dernière pose dans l'enclos demandée au serveur, pour le son de l'arrivée quand il la confirme
local poseDemandee: { espece: string, quand: number }? = nil

-- Nombre d'animaux de la liste posés dans l'enclos
local function nombreDansEnclos(liste: { Animal }): number
	local n = 0
	for _, a in liste do
		if a.dansEnclos then
			n += 1
		end
	end
	return n
end
local pris: Animal? = nil
local rayonPris = 0 -- demi-largeur au sol de l'animal pris
local cercle: CylinderHandleAdornment -- anneau sous la souris : où l'animal pris sera posé
local aide: TextLabel

local function etiquette(parent: Instance, nom: string, y: number, h: number, couleur: Color3): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = nom
	t.BackgroundTransparency = 1
	t.Position = UDim2.fromScale(0, y)
	t.Size = UDim2.fromScale(1, h)
	t.FontFace = POLICE
	t.TextScaled = true
	t.TextColor3 = couleur
	t.TextStrokeTransparency = 0
	t.TextStrokeColor3 = ENCRE
	t.ZIndex = 3
	t.Text = ""
	t.Parent = parent
	return t
end

-- Sol de son enclos (nil s'il n'en a pas ou s'il n'est pas chargé)
local function monSol(): BasePart?
	local numero = player:GetAttribute("Enclos")
	for _, e in Map.tous("Enclos") do
		if e:GetAttribute("Numero") == numero then
			local sol = e:FindFirstChild("Sol")
			return if sol and sol:IsA("BasePart") then sol else nil
		end
	end
	return nil
end

-- Point du sol de son enclos sous la souris (ou sous le doigt : position d'un InputObject, sans la barre du haut)
local function pointSurSol(doigt: Vector3?): Vector3?
	local sol = monSol()
	local camera = workspace.CurrentCamera
	if not (sol and camera) then
		return nil
	end
	local souris = UserInputService:GetMouseLocation()
	local rayon = if doigt
		then camera:ScreenPointToRay(doigt.X, doigt.Y)
		else camera:ViewportPointToRay(souris.X, souris.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { sol }
	local r = workspace:Raycast(rayon.Origin, rayon.Direction * 500, params)
	return r and r.Position
end

-- Manette : point du sol de son enclos devant le personnage, assez loin pour que l'animal ne le touche pas
local function pointDevant(): Vector3?
	local sol = monSol()
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not (sol and hrp) then
		return nil
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { sol }
	local regard = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z)
	-- près du bord opposé, le point tombe hors du sol : on le ramène vers le joueur
	for _, part in { 1, 0.5, 0 } do
		local depart = hrp.Position + regard * (rayonPris + DEVANT) * part + Vector3.new(0, 10, 0)
		local r = workspace:Raycast(depart, Vector3.new(0, -40, 0), params)
		if r then
			return r.Position
		end
	end
	return nil
end

local function plein(): boolean
	local n, places = player:GetAttribute("AnimauxEnclos"), player:GetAttribute("PlacesEnclos")
	return type(n) == "number" and type(places) == "number" and n >= places
end

local function relacher()
	ContextActionService:UnbindAction(ACTION_POSER)
	if pris then
		Remotes.TenirAnimal:FireServer()
	end
	pris = nil
	cercle.Visible = false
	aide.Visible = false
	for _, c in cases do
		if c.bord then
			c.bord.Color = ENCRE
		end
		c.bouton.Size = UDim2.fromOffset(CASE.X, CASE.Y)
	end
end

local function poserPris(point: Vector3?)
	if pris and point and not plein() then
		SacADos.ranger(pris, true, point)
		relacher()
	end
end

-- Croix (A) avec un animal en main : le pose devant le personnage ; hors de l'enclos, elle garde son rôle (sauter)
local function poserManette(_nom: string, etat: Enum.UserInputState, _entree: InputObject): Enum.ContextActionResult
	local point = pointDevant()
	if etat ~= Enum.UserInputState.Begin or GuiService.SelectedObject or not point or plein() then
		return Enum.ContextActionResult.Pass
	end
	poserPris(point)
	return Enum.ContextActionResult.Sink
end

local function prendre(i: number)
	local a = dansCase[i]
	if not a or (pris and pris.n == a.n) then
		relacher()
		return
	end
	relacher()
	pris = a
	local bord = cases[i].bord
	if bord then
		bord.Color = JAUNE
	end
	cases[i].bouton.Size = UDim2.fromOffset(CASE.X, CASE.Y + 6)
	Remotes.TenirAnimal:FireServer(a.n, a.espece, a.mutation, a.taille)
	if Interface.manette() then
		GuiService.SelectedObject = nil -- la main revient au personnage, pour aller dans l'enclos
		ContextActionService:BindActionAtPriority(
			ACTION_POSER,
			poserManette,
			false,
			Enum.ContextActionPriority.High.Value,
			Enum.KeyCode.ButtonA
		)
	end
	-- Le modèle ne sert qu'à mesurer la place que l'animal prendra au sol, et à lire son nom
	local m = Habillage.creer(a.espece, a.mutation, a.taille)
	local e = if m then m:GetExtentsSize() else Vector3.new(4, 0, 4)
	local nom = m and Habillage.nom(m) or a.espece
	if m then
		m:Destroy()
	end
	local rayon = math.max(e.X, e.Z) / 2
	rayonPris = rayon
	cercle.Radius = rayon
	cercle.InnerRadius = math.max(rayon - 0.5, rayon * 0.85)
	cercle.Color3 = if plein() then ROUGE else Color3.new(1, 1, 1)
	aide.Text = if plein()
		then Textes.ENCLOS_PLEIN
		elseif Interface.manette() then string.format(
			Textes.SAC_POSER_MANETTE,
			Interface.nomTouche(Enum.KeyCode.ButtonA),
			nom
		)
		else string.format(Textes.SAC_POSER, nom)
	aide.TextColor3 = if plein() then ROUGE else Color3.new(1, 1, 1)
	aide.Visible = true
end

-- Couleur de la rareté d'une espèce (attributs Zone et Rang de son modèle, comme l'écran Animaux)
local function couleurRarete(espece: string): Color3?
	local m = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Animaux"):FindFirstChild(espece)
	local zone, rang = m and m:GetAttribute("Zone"), m and m:GetAttribute("Rang")
	local rarete = if rang == 0
		then IndexConfig.RARETES[#IndexConfig.RARETES]
		elseif type(zone) == "number" and type(rang) == "number" then IndexConfig.rarete(zone, rang)
		else nil
	return rarete and Color3.fromHex(rarete.couleur)
end

local function remplirCases()
	table.clear(dansCase)
	local sac = {}
	for _, a in SacADos.liste do
		if not a.dansEnclos then
			table.insert(sac, 1, a) -- le plus récent d'abord
		end
	end
	for i, c in cases do
		local a = sac[i]
		dansCase[i] = a
		c.bouton.Selectable = a ~= nil -- manette : les flèches sautent les cases vides
		local cle = a and (a.espece .. "|" .. (a.mutation or "") .. "|" .. (a.taille or "")) or nil
		if cle ~= c.cle then
			c.cle = cle
			local m = a and Habillage.creer(a.espece, a.mutation, a.taille)
			if m then
				Interface.vue(c.vue, m, 0.9)
			else
				c.vue:ClearAllChildren()
			end
		end
		c.revenu.Text = if a then string.format(Textes.ANIMAUX_REVENU, Nombres.abreger(a.revenu)) else ""
		if c.lueur then
			local couleur = a and couleurRarete(a.espece)
			c.lueur.Visible = couleur ~= nil
			local trait = c.lueur:FindFirstChildOfClass("UIStroke")
			if couleur and trait then
				trait.Color = couleur
			end
		end
		local mut = a and Habillage.mutation(a.mutation)
		c.mutation.Text = if mut then mut.nom else ""
		c.mutation.TextColor3 = if mut
			then Style.lisible(Habillage.couleurMutation(a.mutation))
			else Color3.new(1, 1, 1)
	end
	if pris and not (SacADos.liste[pris.n] and not SacADos.liste[pris.n].dansEnclos) then
		relacher()
	end
end

-- fn est appelée à chaque nouvelle liste
function SacADos.surChangement(fn: () -> ())
	table.insert(ecouteurs, fn)
end

-- Demande au serveur de poser (dansEnclos = true) ou de retirer l'animal
function SacADos.ranger(a: Animal, dansEnclos: boolean, position: Vector3?)
	poseDemandee = if dansEnclos then { espece = a.espece, quand = os.clock() } else nil
	Remotes.RangerAnimal:FireServer(a.n, a.espece, a.mutation, a.taille, dansEnclos, position)
end

-- Vend l'animal (refusé par le serveur s'il est gardé)
function SacADos.vendre(a: Animal)
	Remotes.VendreAnimal:FireServer(a.n, a.espece, a.mutation, a.taille)
end

-- Vend tout le sac à dos sauf les animaux gardés
function SacADos.vendreTout()
	Remotes.VendreTout:FireServer()
end

-- Pose (garde = true) ou ôte le cadenas
function SacADos.garder(a: Animal, garde: boolean)
	Remotes.GarderAnimal:FireServer(a.n, a.espece, a.mutation, a.taille, garde)
end

-- « +$… » qui monte depuis l'argent du HUD et s'efface
local function gain(montant: number)
	local hud = Interface.ecran("HudPrincipal")
	local valeurs = hud:FindFirstChild("Valeurs")
	local argent = valeurs and valeurs:FindFirstChild("Argent")
	local ancre = argent and argent:FindFirstChild("Valeur")
	if not (ancre and ancre:IsA("GuiObject")) then
		return
	end
	local t = Instance.new("TextLabel")
	t.Name = "GainVente"
	t.BackgroundTransparency = 1
	t.AnchorPoint = Vector2.new(0, 1)
	t.Size = UDim2.fromOffset(240, 40)
	t.Position = UDim2.fromOffset(ancre.AbsolutePosition.X, ancre.AbsolutePosition.Y)
	t.FontFace = POLICE
	t.TextSize = 34
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextColor3 = Color3.fromHex("#7CFC5A")
	t.TextStrokeTransparency = 0
	t.Text = string.format(Textes.VENTE_GAIN, Nombres.abreger(montant))
	t.ZIndex = 10
	t.Parent = hud
	local info = TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(t, info, {
		Position = t.Position - UDim2.fromOffset(0, 70),
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	}):Play()
	task.delay(1.3, t.Destroy, t)
end

function SacADos.demarrer()
	local ecran = Interface.ecran("BarreSacADos")
	local barre = ecran:WaitForChild("Barre") :: Frame
	for i = 1, 10 do
		local bouton = barre:WaitForChild("Case" .. i) :: ImageButton
		local touche = bouton:FindFirstChild("Touche")
		if touche and touche:IsA("GuiObject") then
			touche.ZIndex = 3
		end
		local vue = Instance.new("ViewportFrame")
		vue.Name = "Vue"
		vue.BackgroundTransparency = 1
		vue.Size = UDim2.fromScale(1, 1)
		vue.ZIndex = 2
		vue.Parent = bouton
		cases[i] = {
			bouton = bouton,
			vue = vue,
			revenu = etiquette(bouton, "Revenu", 0.04, 0.2, ARGENT),
			mutation = etiquette(bouton, "Mutation", 0.74, 0.22, Color3.new(1, 1, 1)),
			bord = bouton:FindFirstChildOfClass("UIStroke"),
			lueur = bouton:FindFirstChild("Lueur") :: Frame?,
		}
		bouton.Activated:Connect(function()
			prendre(i)
		end)
	end
	-- L'aide est hors de la Barre : son UIListLayout la compterait comme une case et décalerait les autres
	local cadreAide = Instance.new("Frame")
	cadreAide.Name = "AideSac"
	cadreAide.BackgroundTransparency = 1
	cadreAide.AnchorPoint = barre.AnchorPoint
	cadreAide.Position = barre.Position
	cadreAide.Size = barre.Size
	cadreAide.Parent = ecran
	local echelle = Instance.new("UIScale")
	echelle.Name = "Echelle"
	echelle.Parent = cadreAide
	Interface.suivreEchelle(echelle)
	-- manette : le pavé tactile à gauche de la barre, à la place des chiffres du clavier
	Interface.auBord(cadreAide)
	Interface.imageTouche(cadreAide, Enum.KeyCode.ButtonSelect, UDim2.new(0, -18, 0.5, 0), UDim2.fromOffset(30, 30))
	local function majTouches()
		for _, c in cases do
			local touche = c.bouton:FindFirstChild("Touche")
			if touche and touche:IsA("GuiObject") then
				touche.Visible = not Interface.manette()
			end
		end
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		majTouches()
		relacher() -- la consigne affichée était celle de l'autre appareil
	end)
	majTouches()
	aide = etiquette(cadreAide, "Aide", -0.75, 0.6, Color3.new(1, 1, 1))
	aide.Visible = false
	cercle = Instance.new("CylinderHandleAdornment")
	cercle.Name = "CerclePose"
	cercle.Adornee = workspace.Terrain -- repère du monde
	cercle.Height = 0.15
	cercle.Transparency = 0.15
	cercle.Visible = false
	cercle.Parent = workspace.Terrain
	player.CharacterAdded:Connect(relacher)

	Remotes.AnimauxEtat.OnClientEvent:Connect(function(liste)
		local nouvelle = {}
		for i, a in liste do
			a.n = i
			nouvelle[i] = a
		end
		-- Pose demandée et confirmée (un animal de plus dans l'enclos) : plop puis cri de l'espèce
		local pose = poseDemandee
		if
			pose
			and os.clock() - pose.quand < Sons.ARRIVEE_DELAI
			and nombreDansEnclos(nouvelle) > nombreDansEnclos(SacADos.liste)
		then
			poseDemandee = nil
			Audio.jouer("EnclosArrivee")
			task.delay(Sons.ARRIVEE_CRI_DECALAGE, Cri.jouer, pose.espece)
		end
		SacADos.liste = nouvelle
		remplirCases()
		for _, fn in ecouteurs do
			task.spawn(fn)
		end
	end)
	Remotes.DemanderAnimaux:FireServer()

	Remotes.VenteFaite.OnClientEvent:Connect(function(montant: number)
		Audio.jouer("Vente")
		gain(montant)
	end)

	UserInputService.InputBegan:Connect(function(input, traite)
		if traite then
			return
		end
		for i, k in TOUCHES do
			if input.KeyCode == k then
				prendre(i)
				return
			end
		end
		if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB then
			relacher()
		elseif
			pris
			and (
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			poserPris(pointSurSol(if input.UserInputType == Enum.UserInputType.Touch then input.Position else nil))
		end
	end)

	-- Le cercle suit la souris, seulement au-dessus du sol de son enclos (couché : sa hauteur est sur l'axe Z)
	RunService.RenderStepped:Connect(function()
		local point = pris and (if Interface.manette() then pointDevant() else pointSurSol())
		cercle.Visible = point ~= nil
		if point then
			cercle.CFrame = CFrame.new(point + Vector3.new(0, 0.1, 0)) * CFrame.Angles(math.pi / 2, 0, 0)
		end
	end)
	-- Caché avec le HUD (mode saut) : on relâche
	ecran:GetPropertyChangedSignal("Enabled"):Connect(function()
		if not ecran.Enabled then
			relacher()
		end
	end)
end

return SacADos
