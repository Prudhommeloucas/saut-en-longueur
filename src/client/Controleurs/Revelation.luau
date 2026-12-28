-- Révélation de la capture (T-404, 2026-12-05, P2 ; version courte « 1 in N », P1, 2026-12-06) : mise en scène jouée
-- par le contrôleur Saut entre l'atterrissage et le fondu du retour.
--   1. Silhouette : l'animal apparaît devant le joueur (caché) en silhouette noire au contour de la couleur de sa
--      rareté, et grandit pendant qu'un compteur « 1 in N » monte (N exagéré pour le spectacle : rareté × mutation ×
--      taille, Config/Revelation). Plus N est grand, plus l'animal grossit et plus la mise en scène est forte : coup à
--      chaque puissance de 10, caméra en plongée qui tourne autour de lui et recule, rayons, sol qui tremble,
--      image assombrie et musique baissée pour les plus grands N.
--   2. Apparition : la caméra pousse vers lui, coup de champ, la silhouette prend ses couleurs, il bondit ; son nom
--      s'affiche sous le compteur (bannière d'annonce pour les plus grands N).
--   3. Fin : l'animal, son revenu au-dessus de la tête (le serveur l'a déjà mis dans l'enclos) ; un clic ou
--      ATTENTE_FIN secondes, et retour au spawn.
-- Un animal déjà eu avec la même mutation et la même taille peut être passé (bouton Passer) : retour direct.
-- La capture vient du tirage du serveur (T-304, service Capture) à l'atterrissage, avec l'événement SautCapture.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local RevConfig = require(Config:WaitForChild("Revelation"))
local Index = require(Config:WaitForChild("Index"))
local Textes = require(Config:WaitForChild("Textes"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Habillage = require(Shared:WaitForChild("Util"):WaitForChild("HabillageAnimal"))
local Traduction = require(Shared:WaitForChild("Util"):WaitForChild("Traduction"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local Style = require(script.Parent.Parent:WaitForChild("Style"))
local Cinema = require(script.Parent.CinemaSaut)
local Sons = require(Config:WaitForChild("Sons"))
local Cri = require(Shared:WaitForChild("Util"):WaitForChild("Cri"))
local SonsRev = Sons.REVELATION

local player = Players.LocalPlayer

local HAUT = Vector3.yAxis
local AVANT = Vector3.xAxis -- le couloir part vers +X : l'animal arrive de devant le joueur
local BLANC = Color3.new(1, 1, 1)
local NOIR = Color3.new(0, 0, 0)

-- Bannière d'annonce (px), sur grand écran puis sur téléphone
local BANDEAU_HAUT, BANDEAU_ECART = 56, 6
local BANDEAU_TAILLE, BANDEAU_TEXTE = 46, 24
local BANDEAU_TAILLE_TELEPHONE, BANDEAU_TEXTE_TELEPHONE = 28, 15

-- Son de Config/Sons hors de ceux que CinemaSaut charge (pièces de la fin)
local function jouerSon(nom: string, volume: number, vitesse: number?)
	local id = Sons[nom]
	if not id then
		return
	end
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = volume
	s.PlaybackSpeed = vitesse or 1
	s.Parent = SoundService
	s:Play()
	s.Ended:Once(function()
		s:Destroy()
	end)
	game:GetService("Debris"):AddItem(s, 10)
end

-- Son de la révélation décrit dans Config/Sons.REVELATION (id, volume, vitesse, duree, couche), joué à l'oreille, groupe
-- Effets ; `volume` et `vitesse` multiplient ceux du réglage. Renvoie le Sound (pour le roulement, qu'on coupe).
local function jouerRev(spec: { [string]: any }?, volume: number?, vitesse: number?): Sound?
	if not spec then
		return nil
	end
	local s = Instance.new("Sound")
	s.SoundId = spec.id
	s.Volume = (spec.volume or 0.6) * (volume or 1)
	s.PlaybackSpeed = (spec.vitesse or 1) * (vitesse or 1)
	if spec.duree then
		s.PlaybackRegionsEnabled = true
		s.PlaybackRegion = NumberRange.new(0, spec.duree)
	end
	local groupe = SoundService:FindFirstChild("Effets")
	if groupe and groupe:IsA("SoundGroup") then
		s.SoundGroup = groupe
	end
	s.Parent = SoundService
	s:Play()
	s.Ended:Once(function()
		s:Destroy()
	end)
	game:GetService("Debris"):AddItem(s, 15)
	local couche = spec.couche
	if couche then
		task.delay(couche.decalage or 0, jouerRev, couche, volume, vitesse)
	end
	return s
end

export type Capture = {
	espece: string,
	mutation: string?,
	taille: string?,
	revenu: number, -- par seconde
	nouveau: boolean, -- l'espèce manquait à l'index du joueur
	connu: boolean?, -- le joueur a déjà eu exactement cet animal (même mutation, même taille) : il peut passer
}

local Revelation = {}

local gui: ScreenGui
local carte: Frame
local titre: TextLabel
local echelleTitre: UIScale
local sousTitre: TextLabel
local annonce: Frame
local assombri: CanvasGroup
local passerBouton: GuiButton

local passe = false -- le joueur a demandé à passer
local enCours = false

local function lisse(a: number): number
	a = math.clamp(a, 0, 1)
	return a * a * (3 - 2 * a)
end

local function tween(objet: Instance, duree: number, props, style: Enum.EasingStyle?, sens: Enum.EasingDirection?)
	local t = TweenService:Create(
		objet,
		TweenInfo.new(duree, style or Enum.EasingStyle.Quad, sens or Enum.EasingDirection.Out),
		props
	)
	t:Play()
	return t
end

-- Attend d ; rend true si le joueur a passé la révélation entre-temps
local function attendre(d: number): boolean
	local fin = os.clock() + d
	while os.clock() < fin do
		if passe then
			return true
		end
		task.wait()
	end
	return passe
end

local function couleurRarete(rarete: string): Color3
	local r = RevConfig.RARETES[rarete] or RevConfig.RARETES.Commun
	return Color3.fromHex(Index.RARETES[r.indice].couleur)
end

-- Couleur de la rareté ; celle du secret passe par ses couleurs au fil de t
local function couleurVive(rarete: string, t: number): Color3
	if rarete ~= "Secret" then
		return couleurRarete(rarete)
	end
	local liste = RevConfig.COULEURS_SECRET
	local x = (t * 1.5) % #liste
	local i = math.floor(x)
	return Color3.fromHex(liste[i + 1]):Lerp(Color3.fromHex(liste[(i + 1) % #liste + 1]), x - i)
end

-- Rayon horizontal : distance libre jusqu'au premier obstacle (mur), au plus max
local function libre(depart: Vector3, direction: Vector3, max: number, liste: { Instance }, inclure: boolean?): number
	local params = RaycastParams.new()
	params.FilterType = if inclure then Enum.RaycastFilterType.Include else Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = liste
	local r = workspace:Raycast(depart, direction * max, params)
	return if r then (r.Position - depart).Magnitude else max
end

-- Dossiers « Murs » des zones du couloir (Contrats) : seuls les murs comptent pour centrer l'animal, pas le décor
local function mursCouloir(): { Instance }
	local liste = {}
	local couloir = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Couloir")
	if couloir then
		for _, d in couloir:GetDescendants() do
			if d.Name == "Murs" then
				table.insert(liste, d)
			end
		end
	end
	return liste
end

local function sol(position: Vector3, exclus: { Instance }): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclus
	local r = workspace:Raycast(position + HAUT * 15, -HAUT * 40, params)
	return if r then r.Position else position
end

-- Titre (ou sous-titre) : tombe en grossissant, puis reste
local function montrerTitre(label: TextLabel, texte: string, couleur: Color3)
	label.Text = texte
	label.TextColor3 = couleur:Lerp(BLANC, 0.55)
	label.TextTransparency = 0
	local trait = label:FindFirstChild("Trait") :: UIStroke?
	if trait then
		trait.Color = couleur:Lerp(NOIR, 0.6)
		trait.Transparency = 0
	end
	local echelle = label:FindFirstChild("Echelle") :: UIScale?
	if echelle then
		echelle.Scale = 2.2
		tween(echelle, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
	end
	label.Visible = true
end

-- Bannière d'annonce : à BANDEAU_HAUT du bord, taille normale. Sur un téléphone le compteur commence trop haut pour
-- elle : elle rapetisse et se pose juste au-dessus de lui.
local function placerAnnonce()
	local texte = annonce:WaitForChild("Texte") :: TextLabel
	local hautTitre = gui.AbsoluteSize.Y * (titre.Position.Y.Scale - titre.Size.Y.Scale / 2) - BANDEAU_ECART
	local serre = BANDEAU_HAUT + BANDEAU_TAILLE > hautTitre
	local taille = if serre then BANDEAU_TAILLE_TELEPHONE else BANDEAU_TAILLE
	annonce.Size = UDim2.fromOffset(0, taille)
	annonce.Position = UDim2.new(0.5, 0, 0, if serre then math.max(4, hautTitre - taille) else BANDEAU_HAUT)
	texte.TextSize = if serre then BANDEAU_TEXTE_TELEPHONE else BANDEAU_TEXTE
end

-- Remet l'écran à zéro
local function cacherTout()
	gui.Enabled = false
	carte.Visible = false
	titre.Visible = false
	sousTitre.Visible = false
	annonce.Visible = false
	assombri.GroupTransparency = 1
	passerBouton.Visible = false
end

-- Musique baissée pendant les plus grands N
local volumeMusique: number? = nil
local function musique(baissee: boolean)
	local groupe = SoundService:FindFirstChild("Musique")
	if not (groupe and groupe:IsA("SoundGroup")) then
		return
	end
	if baissee and volumeMusique == nil then
		volumeMusique = groupe.Volume
		tween(groupe, 0.4, { Volume = groupe.Volume * RevConfig.MUSIQUE_BAISSEE })
	elseif not baissee and volumeMusique then
		tween(groupe, 0.6, { Volume = volumeMusique })
		volumeMusique = nil
	end
end
-- Cache le joueur chez soi (dernier plan : on ne voit que l'animal), ou le remontre
local function montrerJoueur(char: Model, visible: boolean)
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") or d:IsA("Decal") then
			d.LocalTransparencyModifier = if visible then 0 else 1
		end
	end
end

-- 12345678 → « 12 345 678 » (au-delà de 2^53 les derniers chiffres sont approchés : peu importe, c'est du spectacle)
local function milliers(n: number): string
	local s = string.format("%.0f", math.floor(n))
	return (string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1 "))):gsub("^ ", ""))
end

-- N du compteur « 1 in N » : exagéré exprès (Config/Revelation), pas une vraie probabilité
local function chanceAffichee(rarete: string, mutation: string?, taille: string?): number
	return (RevConfig.RARETES[rarete] or RevConfig.RARETES.Commun).n
		* (if mutation then RevConfig.CHANCE_MUTATION[mutation] or 1 else 1)
		* (if taille then RevConfig.CHANCE_TAILLE[taille] or 1 else 1)
end

-- Bords de l'écran teintés : couleur et opacité (0 : rien)
local function vignette(couleur: Color3, opacite: number, duree: number)
	for _, bord in assombri:GetChildren() do
		if bord:IsA("Frame") then
			tween(bord, duree, { BackgroundColor3 = couleur })
		end
	end
	tween(assombri, duree, { GroupTransparency = 1 - opacite })
end

-- Mise en scène -------------------------------------------------------------------------------------------------

-- Joue la révélation de la capture autour du personnage ; rend la main à la fin (le contrôleur Saut fait le fondu).
-- La caméra doit être libre (Saut a retiré la sienne).
function Revelation.jouer(capture: Capture, char: Model)
	local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hum = char:FindFirstChildOfClass("Humanoid")
	local modele = Habillage.creer(capture.espece, capture.mutation, capture.taille)
	if not (hrp and hum and modele) then
		if modele then
			modele:Destroy()
		end
		return
	end
	enCours = true
	passe = false
	local rarete = modele:GetAttribute("Rarete")
	rarete = if type(rarete) == "string" and RevConfig.RARETES[rarete] then rarete else "Commun"
	local mut = Habillage.mutation(capture.mutation)
	local tailleInfo = Habillage.taille(capture.taille)
	local couleur = couleurRarete(rarete)
	local couleurMut = if mut then Habillage.couleurMutation(mut.id) else couleur
	local n = chanceAffichee(rarete, capture.mutation, capture.taille)
	local decades = math.log10(n)
	local grand = decades >= RevConfig.PALIER_GRAND

	-- Taille : celle de l'animal, gonflée selon N ; la silhouette part d'une fraction de cette taille
	local echelleFin = modele:GetScale()
		* (1 + RevConfig.GROSSISSEMENT * math.clamp(decades / RevConfig.DECADES_MAX, 0, 1))
	local echelleDepart = echelleFin * RevConfig.SILHOUETTE_DEPART
	modele:ScaleTo(echelleFin)
	local _, boite = modele:GetBoundingBox() -- à la taille finale
	local demi = math.max(boite.X, boite.Z) / 2

	-- Placement : devant le joueur, du côté du couloir le plus dégagé, face à lui (le joueur est caché)
	local objets: { Instance } = { modele }
	local exclus: { Instance } = { char, modele }
	local pieds = hrp.Position - HAUT * (hum.HipHeight + hrp.Size.Y / 2)
	local versAnimal = if libre(hrp.Position, AVANT, 200, exclus) >= libre(hrp.Position, -AVANT, 200, exclus)
		then AVANT
		else -AVANT
	-- au milieu de la largeur du couloir (le joueur est caché) : la caméra a la place de tourner et de monter
	local devant = pieds + versAnimal * (demi + 3)
	local travers = HAUT:Cross(versAnimal)
	local murs = mursCouloir()
	local droite = libre(devant + HAUT * 2, travers, 200, murs, true)
	local gauche = libre(devant + HAUT * 2, -travers, 200, murs, true)
	if droite < 200 and gauche < 200 then
		devant += travers * (droite - gauche) / 2
	end
	local place = sol(devant, exclus)
	local face = CFrame.lookAt(place, place - versAnimal)
	montrerJoueur(char, false)

	-- Silhouette : un Highlight noir et opaque, contour de la couleur de la rareté ; ses effets sont éteints
	local silhouette = Instance.new("Highlight")
	silhouette.FillColor = Color3.fromHex(RevConfig.SILHOUETTE)
	silhouette.FillTransparency = 0
	silhouette.OutlineColor = couleur
	silhouette.OutlineTransparency = 0
	silhouette.DepthMode = Enum.HighlightDepthMode.Occluded
	silhouette.Adornee = modele
	silhouette.Parent = modele
	local eteints: { Instance } = {}
	for _, d in modele:GetDescendants() do
		if
			d:IsA("ParticleEmitter")
			or d:IsA("Beam")
			or d:IsA("Trail")
			or d:IsA("Light")
			or d:IsA("BillboardGui")
			or d:IsA("Fire")
			or d:IsA("Sparkles")
			or d:IsA("Smoke")
		then
			if (d :: any).Enabled then
				(d :: any).Enabled = false
				table.insert(eteints, d)
			end
		end
	end

	-- Temps de l'animal : échelle de base (suit le compteur), pouls (coup à chaque palier), rebond, tour
	local base = echelleDepart
	local pouls = 0
	local angle = 0
	local hop = 0
	local function poser()
		modele:ScaleTo(math.max(0.05, base * (1 + pouls)))
		modele:PivotTo(face * CFrame.new(0, hop, 0) * CFrame.Angles(0, angle, 0))
	end

	-- Caméra. Compteur : vue d'en haut qui tourne autour de la silhouette (finit de face) et recule à mesure qu'elle
	-- grandit, moins vite qu'elle ne grandit (elle remplit de plus en plus l'écran). Suspense : elle avance doucement.
	-- Dernier plan : cadrage de l'animal avec ses étiquettes.
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = RevConfig.FOV_DEPART
	-- la caméra ne bute que sur la map (murs, décor fixe), pas sur les éclats, la poussière ou les rayons
	local params = RaycastParams.new()
	local map = workspace:FindFirstChild("Map")
	if map then
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { map }
	else
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = exclus
	end
	local cote = if math.random() < 0.5 then -1 else 1
	local progres = 0 -- avancée du compteur dans le temps (0 à 1)
	local croissance = 0 -- avancée de la silhouette (0 à 1), qui suit le compteur
	local tension = 0 -- avancée du suspense (0 à 1)
	local compte = true
	local debutFin: number? = nil -- début du passage au dernier plan
	local largeurEtiquette = math.max(8, boite.Y * 1.3) -- studs
	local function hauteur(): number
		return boite.Y * base / echelleFin
	end
	local function plan(orbite: number, recul: number, cible: Vector3): CFrame
		local h = hauteur()
		local depuis: Vector3 = cible
		-- pas de caméra dans les murs du couloir : d'abord tourner moins autour de l'animal, en dernier se rapprocher
		for _, k in { 1, 0.5, 0 } do
			local dir = CFrame.Angles(0, orbite * k, 0):VectorToWorldSpace(face.LookVector)
			-- la vue part du ras du sol (contre-plongée) et monte pendant le compteur jusqu'à la vue d'en haut
			local vue = RevConfig.HAUTEUR_CAMERA_DEPART
				+ (RevConfig.HAUTEUR_CAMERA - RevConfig.HAUTEUR_CAMERA_DEPART) * lisse(progres)
			depuis = place + dir * recul + HAUT * math.max(1.5, h * vue)
			local r = workspace:Raycast(cible, depuis - cible, params)
			if not r then
				return CFrame.lookAt(depuis, cible)
			end
			if k == 0 then
				depuis = r.Position + (cible - depuis).Unit * 0.8
			end
		end
		return CFrame.lookAt(depuis, cible)
	end
	-- Distance à laquelle la silhouette occupe la part `part` de la hauteur de l'écran (ou de sa largeur, si elle
	-- est plus large que haute à l'écran)
	local largeurBoite = math.max(boite.X, boite.Z)
	local function distanceCadre(part: number): number
		local vue = cam.ViewportSize
		local tanV = math.tan(math.rad(cam.FieldOfView) / 2)
		local k = base / echelleFin
		local taille = math.max(boite.Y * k, largeurBoite * k * vue.Y / math.max(vue.X, 1))
		return math.max(3, taille / (part * 2 * tanV))
	end
	RunService:BindToRenderStep("Revelation", Enum.RenderPriority.Camera.Value + 1, function()
		local h = hauteur()
		local a = progres
		if compte then
			cam.FieldOfView = RevConfig.FOV_DEPART
				+ (RevConfig.FOV_TENSION - RevConfig.FOV_DEPART) * lisse(a)
				- RevConfig.FOV_SUSPENSE * lisse(tension)
		end
		-- la silhouette prend une part de l'écran qui va de CADRE_DEPART à CADRE_FIN pendant qu'elle grandit (la caméra
		-- recule donc avec elle), un peu plus pendant le suspense ; elle reste sous le « 1 in N » (CADRE_CENTRE)
		local part = RevConfig.CADRE_DEPART
			+ (RevConfig.CADRE_FIN - RevConfig.CADRE_DEPART) * croissance
			+ RevConfig.CADRE_SUSPENSE * lisse(tension)
		local orbite = math.rad(RevConfig.ORBITE) * (1 - lisse(a)) * cote
		local vue = plan(orbite, distanceCadre(part), place + HAUT * h * 0.5)
		local tanV = math.tan(math.rad(cam.FieldOfView) / 2)
		vue *= CFrame.Angles(math.atan((RevConfig.CADRE_CENTRE - 0.5) * 2 * tanV), 0, 0)
		if debutFin then
			-- de « Clique pour continuer » (sous ses pattes) au haut du revenu
			local haut = h + largeurEtiquette * 0.4
			local bas = -largeurEtiquette * 0.2
			local centre = place + HAUT * (haut + bas) / 2
			local derive = math.rad(8) * math.sin((os.clock() - debutFin) * 0.5) * cote
			local fin = plan(derive, math.max(14, (haut - bas) * RevConfig.RECUL_FIN), centre)
			vue = vue:Lerp(fin, lisse((os.clock() - debutFin) / 0.7))
		end
		cam.CFrame = vue * Cinema.secousseCF()
	end)

	-- Écran
	cacherTout()
	gui.Enabled = true
	local cnxPasser: RBXScriptConnection? = nil
	if capture.connu then
		task.delay(RevConfig.PASSER_DELAI, function()
			if enCours and not passe then
				passerBouton.Visible = true
				Interface.rebond(passerBouton, 1.15)
			end
		end)
		cnxPasser = passerBouton.Activated:Connect(function()
			passe = true
			passerBouton.Visible = false
		end)
	end

	repeat -- bloc qu'on quitte dès que le joueur passe
		-- 1. Silhouette et compteur
		poser()
		modele.Parent = workspace
		Cinema.montrer()
		Cinema.couleurs(-0.35, 0.15, if grand then -0.15 else -0.05, 0.4)
		vignette(couleurVive(rarete, 0), RevConfig.VIGNETTE, 0.3)
		if grand then
			musique(true)
		end
		Cinema.flash(0.3, 0.2, couleur)
		Cinema.son("SautImpulsion", 0.5, 1.5)
		montrerTitre(titre, string.format(RevConfig.TEXTE_CHANCE, milliers(1)), couleur)

		-- Rayons derrière la silhouette (grands N), dans le plan face à la caméra
		local rayons: Model? = nil
		if decades >= RevConfig.PALIER_RAYONS then
			local m = Instance.new("Model")
			m.Name = "RayonsRevelation"
			for i = 1, 10 do
				local p = Instance.new("Part")
				p.Anchored = true
				p.CanCollide = false
				p.CanQuery = false
				p.CastShadow = false
				p.Material = Enum.Material.Neon
				p.Color = couleur
				p.Transparency = 0.6
				p.Size = Vector3.new(0.2, 0.2, 0.1)
				p:SetAttribute("Angle", (i - 1) * math.pi / 5)
				p.Parent = m
			end
			m.Parent = workspace
			table.insert(objets, m)
			rayons = m
		end
		local function majRayons(t: number, force: number)
			if not rayons then
				return
			end
			local h = hauteur()
			local centre = place + HAUT * h * 0.55
			local versCam = (cam.CFrame.Position - centre) * Vector3.new(1, 0, 1)
			versCam = if versCam.Magnitude > 0.01 then versCam.Unit else face.LookVector
			local axe = CFrame.lookAt(centre - versCam * (demi * base / echelleFin + 1), centre + versCam * 50)
			local l = math.max(6, h * 2.2) * force
			for _, p in rayons:GetChildren() do
				local p2 = p :: BasePart
				p2.Color = couleurVive(rarete, t):Lerp(couleurMut, if mut then lisse((progres - 0.6) / 0.4) else 0)
				p2.Size = Vector3.new(l * 0.1, l, 0.1)
				p2.CFrame = axe
					* CFrame.Angles(0, 0, (p:GetAttribute("Angle") :: number) + t * 0.7)
					* CFrame.new(0, l / 2, 0)
			end
		end

		local duree = math.min(RevConfig.COMPTE_MAX, RevConfig.COMPTE_MIN + RevConfig.COMPTE_DECADE * decades)
		local palier = 0
		local roulement = jouerRev(SonsRev.roulement)
		local d0 = os.clock()
		local avant = d0
		while not passe do
			local maintenant = os.clock()
			local t = maintenant - d0
			local dt = maintenant - avant
			avant = maintenant
			local a = t / duree
			if a >= 1 then
				break
			end
			progres = a
			-- le compteur s'emballe d'abord, puis ralentit et rampe vers N ; la silhouette suit le nombre de chiffres
			local g = 1 - (1 - a) ^ RevConfig.FREIN
			croissance = g
			if roulement then
				local r = SonsRev.roulement
				roulement.PlaybackSpeed = (r.vitesse or 1) + ((r.vitesseFin or 1) - (r.vitesse or 1)) * g
			end
			local v = math.max(1, n ^ g)
			titre.Text = string.format(RevConfig.TEXTE_CHANCE, milliers(v))
			base = echelleDepart + (echelleFin - echelleDepart) * g
			pouls *= math.exp(-dt * 8)
			-- contour : couleur de la rareté, qui vire à celle de la mutation à la fin (indice)
			silhouette.OutlineColor =
				couleurVive(rarete, t):Lerp(couleurMut, if mut then lisse((a - 0.6) / 0.4) * 0.8 else 0)
			if rarete == "Secret" then
				vignette(couleurVive(rarete, t), RevConfig.VIGNETTE, 0)
			end
			majRayons(t, lisse(a / 0.4))
			-- coup à chaque puissance de 10 franchie
			local p = math.floor(math.log10(v) + 1e-9)
			if p > palier then
				palier = p
				pouls = RevConfig.POULS
				echelleTitre.Scale = 1.35
				tween(echelleTitre, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
				Cinema.secousse(math.min(0.7, 0.08 + 0.035 * p))
				Cinema.flash(math.min(0.4, 0.1 + 0.02 * p), 0.15, couleurVive(rarete, t))
				jouerRev(SonsRev.palier, 1, math.min(SonsRev.palierMax, 1 + SonsRev.palierPas * p))
				if decades >= RevConfig.PALIER_SOL and p >= 3 then
					Cinema.poussiere(place, 8, 8 + p)
					Cinema.onde(place + HAUT * 0.3, demi * 3, 0.5, couleurVive(rarete, t), 0.4)
				end
			end
			poser()
			task.wait()
		end
		if roulement then
			-- le roulement s'éteint en fondu : le suspense se joue dans le silence et les battements
			tween(roulement, 0.25, { Volume = 0 })
			game:GetService("Debris"):AddItem(roulement, 0.3)
		end
		if passe then
			break
		end

		-- Suspense : le compteur est figé sur N, la musique se tait, l'image s'assombrit, la caméra avance, la
		-- silhouette frémit de plus en plus et le cœur bat (vignette, coup sourd, titre) ; plus long pour les grands N
		progres, croissance = 1, 1
		base = echelleFin
		titre.Text = string.format(RevConfig.TEXTE_CHANCE, milliers(n))
		musique(true)
		local dureeS = math.min(RevConfig.SUSPENSE_MAX, RevConfig.SUSPENSE + RevConfig.SUSPENSE_DECADE * decades)
		Cinema.couleurs(-0.6, 0.25, if grand then -0.25 else -0.15, dureeS)
		local battements = if grand then RevConfig.BATTEMENTS_GRAND else RevConfig.BATTEMENTS
		local battu = 0
		local dS = os.clock()
		avant = dS
		while not passe do
			local maintenant = os.clock()
			local s = (maintenant - dS) / dureeS
			local dt = maintenant - avant
			avant = maintenant
			if s >= 1 then
				break
			end
			tension = s
			pouls *= math.exp(-dt * 10)
			-- battements de cœur, puis un silence avant l'apparition
			if battements[battu + 1] and s >= battements[battu + 1] then
				battu += 1
				pouls = RevConfig.POULS * 0.7
				Cinema.secousse(0.12 + 0.05 * battu)
				jouerRev(SonsRev.coeur, 0.75 + 0.15 * battu)
				assombri.GroupTransparency = 1 - 0.85
				tween(assombri, 0.35, { GroupTransparency = 1 - RevConfig.VIGNETTE })
				echelleTitre.Scale = 1.12
				tween(echelleTitre, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
			end
			-- la silhouette frémit, son contour vacille
			angle = math.rad(RevConfig.FREMISSEMENT) * math.noise(maintenant * 25, 7) * s
			silhouette.OutlineTransparency = s * 0.6 * (0.5 + 0.5 * math.noise(maintenant * 30, 3))
			majRayons(maintenant - d0, 1 - 0.4 * s)
			poser()
			task.wait()
		end
		angle = 0
		if passe then
			break
		end

		-- 2. Apparition : le compteur se fige sur N, la silhouette prend ses couleurs, l'animal bondit
		compte = false
		base, pouls = echelleFin, 0
		poser()
		titre.TextColor3 = couleurMut:Lerp(BLANC, 0.4)
		echelleTitre.Scale = 1.7
		tween(echelleTitre, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
		tween(silhouette, 0.3, { FillTransparency = 1, OutlineTransparency = 1 })
		for _, d in eteints do
			(d :: any).Enabled = true
		end
		cam.FieldOfView = RevConfig.FOV_COUP
		tween(cam, 0.6, { FieldOfView = RevConfig.FOV })
		Cinema.couleurs(if grand then 0.4 else 0.25, 0.1, 0, 0.3)
		Cinema.flash(if grand then 0.8 else 0.6, 0.35, couleur)
		Cinema.flou(6, 0.25)
		Cinema.secousse(math.min(1, 0.3 + 0.04 * decades))
		Cinema.eclats(place + HAUT * boite.Y * 0.5, 12 + palier * 2, 14 + palier, couleurMut, Enum.Material.Neon)
		Cinema.onde(place + HAUT * 0.3, demi * 6, 0.7, couleurMut, 0.3)
		Cinema.poussiere(place, 18, 10)
		Cinema.son("SautImpulsion", 0.9, 1.2)
		vignette(couleurMut, RevConfig.VIGNETTE * 0.6, 0.4)
		-- nom sous le compteur : espèce, mutation, taille, dans la langue du joueur
		local nomComplet = Traduction.nomAnimal(
			Habillage.nom(modele),
			if mut then mut.nom else nil,
			if tailleInfo.id ~= "Normale" then tailleInfo.nom else nil
		)
		montrerTitre(sousTitre, Style.majuscules(nomComplet), couleurMut)
		-- Sons de l'apparition : signature de la rareté, cri de l'animal, mutation, grande taille
		jouerRev(SonsRev.rarete[rarete] or SonsRev.rarete.Commun)
		task.delay(SonsRev.criDecalage, function()
			if not passe then
				Cri.jouer(capture.espece)
			end
		end)
		if mut then
			task.delay(SonsRev.mutationDecalage, function()
				if not passe then
					jouerRev(SonsRev.mutation[mut.id])
				end
			end)
		end
		local grondement = SonsRev.tailles[tailleInfo.id]
		if grondement then
			jouerRev(SonsRev.taille, grondement.volume / (SonsRev.taille.volume or 1), grondement.vitesse)
		end
		if grand then
			local texteAnnonce = annonce:WaitForChild("Texte") :: TextLabel
			texteAnnonce.Text = string.format(Textes.REVELATION_ANNONCE, player.DisplayName, nomComplet)
			placerAnnonce()
			annonce.Visible = true
			Interface.rebond(annonce, 1.2)
		end
		local dHop = os.clock()
		local hauteurBond = math.max(2, boite.Y * 0.35)
		while os.clock() - dHop < RevConfig.APPARITION and not passe do
			local a = (os.clock() - dHop) / RevConfig.APPARITION
			hop = 4 * a * (1 - a) * hauteurBond
			majRayons(os.clock() - d0, 1 - lisse(a))
			poser()
			task.wait()
		end
		hop = 0
		poser()
		if rayons then
			rayons:Destroy()
		end
		silhouette:Destroy()
		if passe then
			break
		end
		attendre(RevConfig.APRES_APPARITION)
	until true

	-- 3. Fin. Passé (ou arrêté) : on part tout de suite. Sinon, dernier plan : l'animal, son revenu au-dessus de la
	-- tête ; un clic, ou ATTENTE_FIN secondes, et le contrôleur Saut ramène le joueur au spawn.
	if cnxPasser then
		cnxPasser:Disconnect()
	end
	passerBouton.Visible = false
	musique(false)
	tween(assombri, 0.3, { GroupTransparency = 1 })
	for _, label in { titre, sousTitre } do
		if label.Visible then
			tween(label, 0.3, { TextTransparency = 1 })
			local trait = label:FindFirstChild("Trait") :: UIStroke?
			if trait then
				tween(trait, 0.3, { Transparency = 1 })
			end
		end
	end
	if not passe and modele.Parent then
		annonce.Visible = false
		angle, hop = 0, 0
		poser()
		debutFin = os.clock()
		local largeur = largeurEtiquette
		local ancre = Instance.new("Attachment")
		ancre.Parent = modele.PrimaryPart or modele:FindFirstChildWhichIsA("BasePart")
		ancre.WorldPosition = place
		local function etiquette(nom: string, texte: string, hauteurE: number, decalage: number, teinte: Color3)
			local b = Instance.new("BillboardGui")
			b.Name = nom
			b.AlwaysOnTop = true
			b.Adornee = ancre
			b.Size = UDim2.fromScale(0, 0)
			b.StudsOffsetWorldSpace = HAUT * decalage
			local l = Instance.new("TextLabel")
			l.BackgroundTransparency = 1
			l.Size = UDim2.fromScale(1, 1)
			l.Font = Enum.Font.FredokaOne
			l.TextScaled = true
			l.Text = texte
			l.TextColor3 = teinte
			local trait = Instance.new("UIStroke")
			trait.Thickness = 3
			trait.Color = NOIR
			trait.Parent = l
			l.Parent = b
			b.Parent = ancre
			tween(b, 0.4, { Size = UDim2.fromScale(largeur, hauteurE) }, Enum.EasingStyle.Back)
		end
		etiquette(
			"RevenuRevelation",
			string.format(Textes.ANIMAUX_REVENU, Nombres.abreger(capture.revenu, 1)),
			largeur * 0.28,
			boite.Y + largeur * 0.2,
			Color3.fromRGB(120, 255, 120)
		)
		local continuer = if Interface.manette()
			then string.format(Textes.REVELATION_CONTINUER_MANETTE, Interface.nomTouche(Enum.KeyCode.ButtonA))
			else Textes.REVELATION_CONTINUER
		etiquette("ContinuerRevelation", continuer, largeur * 0.13, -largeur * 0.12, BLANC)
		jouerSon("Pieces", 0.6)
		Cinema.eclats(place + HAUT * boite.Y, 10, 10, Color3.fromRGB(120, 255, 120), Enum.Material.Neon)

		local clique = false
		local d5 = os.clock()
		local cnxClic = UserInputService.InputBegan:Connect(function(input)
			local t = input.UserInputType
			if
				os.clock() - d5 >= RevConfig.CLIC_DELAI
				and (
					t == Enum.UserInputType.MouseButton1
					or t == Enum.UserInputType.Touch
					or input.KeyCode == Enum.KeyCode.ButtonA
				)
			then
				clique = true
			end
		end)
		while not (clique or passe) and os.clock() - d5 < RevConfig.ATTENTE_FIN do
			angle = math.sin((os.clock() - d5) * 1.2) * math.rad(RevConfig.BALANCE_FIN) -- l'animal se dandine
			poser()
			task.wait()
		end
		cnxClic:Disconnect()
	end

	-- Rangement
	RunService:UnbindFromRenderStep("Revelation")
	for _, o in objets do
		o:Destroy()
	end
	cacherTout()
	montrerJoueur(char, true)
	enCours = false
	passe = false
end

-- Arrête tout (mort, changement de personnage pendant la révélation)
function Revelation.arreter()
	if not enCours then
		return
	end
	passe = true
end

function Revelation.demarrer()
	task.spawn(Traduction.langue) -- charge le traducteur d'avance : l'attendre couperait la première révélation
	gui = Interface.ecran("EcranRevelation")
	local groupe = gui:WaitForChild("Groupe") :: Frame
	Interface.suivreEchelle(groupe:WaitForChild("Echelle") :: UIScale)
	carte = groupe:WaitForChild("Carte") :: Frame
	passerBouton = groupe:WaitForChild("Passer") :: GuiButton
	titre = gui:WaitForChild("Titre") :: TextLabel
	echelleTitre = titre:WaitForChild("Echelle") :: UIScale
	annonce = gui:WaitForChild("Annonce") :: Frame
	assombri = gui:WaitForChild("Assombri") :: CanvasGroup
	-- les bords assombris couvrent tout l'écran, encoche du téléphone comprise (le reste garde la zone sûre)
	local bords = Instance.new("ScreenGui")
	bords.Name = "BordsRevelation"
	bords.ScreenInsets = Enum.ScreenInsets.None
	bords.ResetOnSpawn = false
	bords.DisplayOrder = gui.DisplayOrder - 1
	bords.Enabled = gui.Enabled
	gui:GetPropertyChangedSignal("Enabled"):Connect(function()
		bords.Enabled = gui.Enabled
	end)
	bords.Parent = gui.Parent
	assombri.Parent = bords
	-- sous-titre (nom de l'animal sous le compteur) : copie du titre, plus petite
	sousTitre = titre:Clone()
	sousTitre.Name = "SousTitre"
	sousTitre.Position = UDim2.fromScale(0.5, 0.41)
	sousTitre.Size = UDim2.fromScale(0.75, 0.08)
	sousTitre.Parent = gui
	cacherTout()
end

return Revelation
