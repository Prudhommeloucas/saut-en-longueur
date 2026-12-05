-- Révélation de la capture (T-404, 2026-12-05, P2 ; cinématique vue par l'animal, P1) : mise en scène jouée par le
-- contrôleur Saut entre l'atterrissage et le fondu du retour, d'après la planche Claude Design « Révélation de la
-- capture ».
--   1. Approche : la caméra est dans les yeux de l'animal (à sa hauteur) qui marche vers le joueur effrayé (pose et
--      visage), bords de l'écran de la couleur de la rareté ; plus l'animal est rare, plus il prend son temps.
--   2. Apparition : coupe sur la scène vue de côté ; l'animal bondit devant le joueur, rassuré, qui le célèbre.
--   3. Carte en bas de l'écran (EcranRevelation) : rareté, nom, mutation, taille, revenu, « Nouveau ! ».
--   4. Deuxième temps, s'il a une mutation ou une taille (ampleur la plus forte des deux, un secret = grande) :
--      petite = éclat ; moyenne = caméra rapprochée, tour sur lui-même, nom en gros ; grande = bords assombris,
--      rayons, l'animal grandit jusqu'à sa taille, fanfare, musique baissée, bannière d'annonce.
--   5. Fin : l'animal seul à l'écran, son revenu au-dessus de la tête (le serveur l'a déjà mis dans l'enclos) ; un clic
--      ou 7 s, et retour au spawn.
-- Un animal déjà eu avec la même mutation et la même taille peut être passé (bouton Passer) : retour direct.
-- La capture vient du tirage du serveur (T-304, service Capture), avec l'événement SautDepart.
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
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local Cinema = require(script.Parent.CinemaSaut)
local Posture = require(script.Parent.Parent:WaitForChild("Posture"))
local Sons = require(Config:WaitForChild("Sons"))

local player = Players.LocalPlayer

local HAUT = Vector3.yAxis
local AVANT = Vector3.xAxis -- le couloir part vers +X : l'animal arrive de devant le joueur
local BLANC = Color3.new(1, 1, 1)
local NOIR = Color3.new(0, 0, 0)
local AMPLEURS = { petite = 1, moyenne = 2, grande = 3 }
local NOMS_AMPLEUR = { "petite", "moyenne", "grande" }

-- Son de Config/Sons hors de ceux que CinemaSaut charge (fanfare, pièces ; les vrais sons viendront avec T-405)
local function jouerSon(nom: string, volume: number)
	local id = Sons[nom]
	if not id then
		return
	end
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = volume
	s.Parent = SoundService
	s:Play()
	s.Ended:Once(function()
		s:Destroy()
	end)
	game:GetService("Debris"):AddItem(s, 10)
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
local popCarte: UIScale
local titre: TextLabel
local echelleTitre: UIScale
local annonce: Frame
local assombri: CanvasGroup
local couleurAssombri: Color3 -- couleur d'origine des bords (grande ampleur) ; la vignette de rareté les reteinte
local passerBouton: TextButton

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

-- Texte blanc sur les fonds sombres (secret, Galaxie), noir sinon
local function texteSur(fond: Color3): Color3
	local lum = fond.R * 0.3 + fond.G * 0.59 + fond.B * 0.11
	return if lum < 0.45 then BLANC else NOIR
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

local function ampleur(rarete: string, capture: Capture): number
	local a = 0
	local m = Habillage.mutation(capture.mutation)
	if m then
		a = math.max(a, AMPLEURS[m.revelation] or 0)
	end
	local t = Habillage.taille(capture.taille)
	if t.revelation then
		a = math.max(a, AMPLEURS[t.revelation] or 0)
	end
	if rarete == "Secret" then
		a = 3
	end
	return a
end

-- Rayon horizontal : distance libre jusqu'au premier obstacle (mur), au plus max
local function libre(depart: Vector3, direction: Vector3, max: number, exclus: { Instance }): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclus
	local r = workspace:Raycast(depart, direction * max, params)
	return if r then (r.Position - depart).Magnitude else max
end

local function sol(position: Vector3, exclus: { Instance }): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclus
	local r = workspace:Raycast(position + HAUT * 15, -HAUT * 40, params)
	return if r then r.Position else position
end

-- Carte --------------------------------------------------------------------------------------------------------

local function remplirCarte(modele: Model, rarete: string, capture: Capture)
	local contenu = carte:WaitForChild("Contenu")
	local pastilleRarete = contenu:WaitForChild("Rarete") :: Frame
	local r = RevConfig.RARETES[rarete] or RevConfig.RARETES.Commun
	local couleur = couleurRarete(rarete)
	pastilleRarete.BackgroundColor3 = couleur
	local texteRarete = pastilleRarete:WaitForChild("Texte") :: TextLabel
	texteRarete.Text = Index.RARETES[r.indice].nom
	texteRarete.TextColor3 = texteSur(couleur);
	(contenu:WaitForChild("Nom") :: TextLabel).Text = Habillage.nom(modele)

	local badges = contenu:WaitForChild("Badges")
	local m = Habillage.mutation(capture.mutation)
	local badgeMut = badges:WaitForChild("Mutation") :: Frame
	badgeMut.Visible = m ~= nil
	if m then
		local fond = Habillage.couleurMutation(m.id)
		badgeMut.BackgroundColor3 = fond
		local texteMut = badgeMut:WaitForChild("Texte") :: TextLabel
		texteMut.Text = m.nom .. " ×" .. Interface.nombre(m.valeur)
		texteMut.TextColor3 = texteSur(fond)
	end
	local t = Habillage.taille(capture.taille)
	local badgeTaille = badges:WaitForChild("Taille") :: Frame
	badgeTaille.Visible = t.id ~= "Normale"
	(badgeTaille:WaitForChild("Texte") :: TextLabel).Text = t.nom .. " ×" .. Interface.nombre(t.valeur)
	badges.Visible = badgeMut.Visible or badgeTaille.Visible;
	(contenu:WaitForChild("Revenu") :: TextLabel).Text =
		string.format(Textes.ANIMAUX_REVENU, Nombres.abreger(capture.revenu, 1));
	(carte:WaitForChild("Nouveau") :: Frame).Visible = capture.nouveau
end

local function montrerCarte()
	popCarte.Scale = 0.4
	carte.Visible = true
	tween(popCarte, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
end

-- Grand titre : tombe en grossissant, puis reste
local function montrerTitre(texte: string, couleur: Color3)
	titre.Text = texte
	titre.TextColor3 = couleur:Lerp(BLANC, 0.55)
	local trait = titre:FindFirstChild("Trait") :: UIStroke?
	if trait then
		trait.Color = couleur:Lerp(NOIR, 0.6)
	end
	echelleTitre.Scale = 2.2
	titre.TextTransparency = 0
	titre.Visible = true
	tween(echelleTitre, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
end

-- Remet l'écran à zéro
local function cacherTout()
	gui.Enabled = false
	carte.Visible = false
	titre.Visible = false
	annonce.Visible = false
	assombri.GroupTransparency = 1
	passerBouton.Visible = false
end

-- Musique baissée pendant la grande ampleur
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
-- Position des yeux de l'animal dans le repère de son pivot (Parts « Oeil… ») ; à défaut, haut de l'avant du corps
local function yeux(modele: Model, boite: Vector3): Vector3
	local pivot = modele:GetPivot()
	local somme, n = Vector3.zero, 0
	for _, p in modele:GetDescendants() do
		if p:IsA("BasePart") and string.sub(p.Name, 1, 4) == "Oeil" then
			somme += pivot:PointToObjectSpace(p.Position)
			n += 1
		end
	end
	return if n > 0 then somme / n else Vector3.new(0, boite.Y * 0.8, -boite.Z * 0.4)
end

-- Visage effrayé, jusqu'à l'appel de la fonction rendue. Tête dynamique : ses FaceControls, réappliqués à chaque
-- image après l'Animator (son animation d'humeur sourit) ; tête classique : le décalque « face » est caché et un visage dessiné le remplace.
local function visagePeur(char: Model): () -> ()
	local tete = char:FindFirstChild("Head")
	if not (tete and tete:IsA("BasePart")) then
		return function() end
	end
	local controles = tete:FindFirstChildWhichIsA("FaceControls", true)
	if controles then
		local avant = {}
		for nom in RevConfig.VISAGE_PEUR do
			avant[nom] = (controles :: any)[nom]
		end
		local cnx = RunService.PreSimulation:Connect(function()
			for nom, v in RevConfig.VISAGE_PEUR do
				pcall(function()
					(controles :: any)[nom] = v
				end)
			end
		end)
		return function()
			cnx:Disconnect()
			for nom, v in avant do
				pcall(function()
					(controles :: any)[nom] = v
				end)
			end
		end
	end
	local decalque = tete:FindFirstChild("face")
	local transparence = if decalque and decalque:IsA("Decal") then decalque.Transparency else nil
	if decalque and decalque:IsA("Decal") then
		decalque.Transparency = 1
	end
	local sg = Instance.new("SurfaceGui")
	sg.Name = "VisagePeur"
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	sg.CanvasSize = Vector2.new(100, 100)
	sg.LightInfluence = 1
	local function forme(x, y, l, h, couleur: Color3, rond: boolean, rotation: number?): Frame
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(x, y)
		f.Size = UDim2.fromScale(l, h)
		f.BackgroundColor3 = couleur
		f.BorderSizePixel = 0
		f.Rotation = rotation or 0
		if rond then
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0.5, 0)
			c.Parent = f
		end
		f.Parent = sg
		return f
	end
	local sombre = Color3.fromRGB(30, 20, 20)
	for _, x in { 0.33, 0.67 } do
		local oeil = forme(x, 0.42, 0.2, 0.25, BLANC, true)
		local trait = Instance.new("UIStroke")
		trait.Thickness = 2
		trait.Color = sombre
		trait.Parent = oeil
		forme(x, 0.44, 0.07, 0.08, sombre, true)
		forme(x, 0.24, 0.2, 0.045, sombre, false, if x < 0.5 then -22 else 22) -- sourcils levés au milieu
	end
	forme(0.5, 0.72, 0.2, 0.2, Color3.fromRGB(70, 20, 25), true) -- bouche ouverte
	forme(0.86, 0.3, 0.07, 0.11, Color3.fromRGB(150, 215, 255), true) -- goutte de sueur
	sg.Parent = tete
	return function()
		sg:Destroy()
		if decalque and decalque:IsA("Decal") and transparence then
			decalque.Transparency = transparence
		end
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
	local tete = char:FindFirstChild("Head") :: BasePart?
	local modele = Habillage.creer(capture.espece, capture.mutation, capture.taille)
	if not (hrp and hum and tete and modele) then
		if modele then
			modele:Destroy()
		end
		return
	end
	enCours = true
	passe = false
	local rarete = modele:GetAttribute("Rarete")
	rarete = if type(rarete) == "string" and RevConfig.RARETES[rarete] then rarete else "Commun"
	local niveau = ampleur(rarete, capture)
	local tailleInfo = Habillage.taille(capture.taille)
	local echelleFin = modele:GetScale()
	-- la grande ampleur fait grandir l'animal de l'échelle de sa zone jusqu'à sa taille
	local echelleDebut = if niveau == 3 and tailleInfo.echelle > 1 then echelleFin / tailleInfo.echelle else echelleFin
	local _, boite = modele:GetBoundingBox()
	local oeil = yeux(modele, boite) * (echelleDebut / echelleFin)
	boite *= echelleDebut / echelleFin -- taille de l'animal pendant l'approche et l'apparition
	local demi = math.max(boite.X, boite.Z) / 2

	-- Placement : l'animal arrive du côté du couloir le plus dégagé (devant le joueur, sauf au bout du couloir) et
	-- s'arrête face à lui ; la caméra filmera ensuite la scène de côté
	local objets: { Instance } = { modele }
	local exclus = { char, modele }
	local pieds = hrp.Position - HAUT * (hum.HipHeight + hrp.Size.Y / 2)
	local versAnimal = if libre(hrp.Position, AVANT, 200, exclus) >= libre(hrp.Position, -AVANT, 200, exclus)
		then AVANT
		else -AVANT
	hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + versAnimal)
	local arret = demi + RevConfig.APPROCHE_ARRET
	local loin = math.min(
		math.max(RevConfig.APPROCHE_DEPART, arret + 6) * math.max(1, echelleDebut / 2),
		libre(hrp.Position, versAnimal, 400, exclus) - demi - 1
	)
	loin = math.max(loin, arret + 4)
	local place = sol(pieds + versAnimal * arret, exclus)
	local solDepart = sol(pieds + versAnimal * loin, exclus)
	local face = CFrame.lookAt(place, Vector3.new(pieds.X, place.Y, pieds.Z))
	local cote = if libre(hrp.Position, Vector3.zAxis, 40, exclus)
			>= libre(hrp.Position, -Vector3.zAxis, 40, exclus)
		then Vector3.zAxis
		else -Vector3.zAxis
	local versCam = (cote + versAnimal * RevConfig.CAMERA_BIAIS).Unit
	local milieu = (pieds + place) / 2
	local recul = math.max(RevConfig.CAMERA_RECUL, boite.Magnitude * 1.7 + arret * 0.6)
	local camDepuis = milieu + HAUT * math.max(2.5, boite.Y * 0.45) + versCam * recul + HAUT * RevConfig.CAMERA_HAUTEUR

	-- Caméra : d'abord par les yeux de l'animal qui approche (pov), puis plan de la scène qui suit l'état
	-- (rapprochement, focalisation sur l'animal)
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = RevConfig.FOV_POV
	local pov = true
	local povPos = solDepart
	local povPas = 0 -- phase de la marche (radians)
	local povForce = 1 -- ampleur du balancement (tombe à l'arrêt)
	local debutCam = os.clock()
	local camDepart = cam.CFrame
	local final = false -- dernier plan : l'animal seul, face à la caméra, son revenu au-dessus de la tête
	local largeurEtiquette = math.max(8, boite.Magnitude * echelleFin / echelleDebut) -- studs
	local pres = 0 -- 0 : plan large ; 1 : rapproché sur l'animal
	local presCible = 0
	RunService:BindToRenderStep("Revelation", Enum.RenderPriority.Camera.Value + 1, function(dt)
		if pov then
			local vers = Vector3.new(pieds.X - povPos.X, 0, pieds.Z - povPos.Z)
			local corps = CFrame.lookAt(povPos, povPos + (if vers.Magnitude > 0.01 then vers else -versAnimal))
			local amp = oeil.Y * RevConfig.BALANCEMENT * povForce
			local depuis = corps:PointToWorldSpace(
				Vector3.new(math.sin(povPas / 2) * amp * 0.6, oeil.Y + math.abs(math.sin(povPas)) * amp, oeil.Z)
			)
			local roulis = math.rad(RevConfig.ROULIS) * math.sin(povPas / 2) * povForce
			cam.CFrame = CFrame.lookAt(depuis, tete.Position) * CFrame.Angles(0, 0, roulis) * Cinema.secousseCF()
			return
		end
		if final then
			-- cadre de ses pattes au haut de l'étiquette
			local h = boite.Y * modele:GetScale() / echelleDebut
			local haut = h + largeurEtiquette * 0.45
			local centre = place + HAUT * haut * 0.5
			local r = math.max(10, haut * RevConfig.CAMERA_FIN)
			local voulu = CFrame.lookAt(centre + face.LookVector * r + HAUT * haut * 0.15, centre)
			cam.CFrame = camDepart:Lerp(voulu, lisse((os.clock() - debutCam) / 0.7))
			return
		end
		pres += (presCible - pres) * math.min(1, dt * 4)
		-- le cadrage suit la taille actuelle de l'animal (il grandit pendant la grande ampleur)
		local k = (if modele.Parent then modele:GetScale() else echelleDebut) / echelleDebut
		local reculK = math.max(RevConfig.CAMERA_RECUL, boite.Magnitude * k * 1.7 + arret * 0.6)
		local large = milieu + HAUT * math.max(2.5, boite.Y * k * 0.45)
		local vise = large:Lerp(place + HAUT * boite.Y * 0.5 * k, pres)
		local r = reculK * (1 + (RevConfig.CAMERA_PRES - 1) * pres)
		local depuis = vise + (versCam * recul + HAUT * RevConfig.CAMERA_HAUTEUR).Unit * r
		local voulu = CFrame.lookAt(depuis, vise)
		local a = lisse((os.clock() - debutCam) / 0.5)
		cam.CFrame = camDepart:Lerp(voulu, a) * Cinema.secousseCF()
	end)

	-- Écran
	remplirCarte(modele, rarete, capture)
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

	-- Le joueur a peur : recule les bras devant le visage, tremble, visage effrayé
	Posture.poser(char, RevConfig.POSE_PEUR, RevConfig.TREMBLEMENT)
	local finVisage = visagePeur(char)
	local function rassurer()
		Posture.remettre(char)
		finVisage()
	end

	-- Temps de l'animal : rebond, tour sur lui-même, échelle
	local angle = 0
	local hop = 0
	local function poser()
		modele:PivotTo(face * CFrame.new(0, hop, 0) * CFrame.Angles(0, angle, 0))
	end

	repeat -- bloc qu'on quitte dès que le joueur passe
		-- 1. Approche, vue par les yeux de l'animal : il marche vers le joueur et ralentit en arrivant. Plus il est
		-- rare, plus il prend son temps ; plus il est grand, plus ses pas sont lents et lourds.
		local approche = (RevConfig.RARETES[rarete] or RevConfig.RARETES.Commun).approche
		Cinema.bandes(true, 0.3)
		Cinema.flash(0.3, 0.2, couleurRarete(rarete))
		vignette(couleurVive(rarete, 0), RevConfig.VIGNETTE, 0.3)
		local frequence = RevConfig.PAS / math.sqrt(math.max(echelleDebut, 0.5))
		local lourd = echelleDebut >= RevConfig.PAS_LOURD
		local dernierPas = 0
		local d0 = os.clock()
		while not passe do
			local t = os.clock() - d0
			local a = t / approche
			if a >= 1 then
				break
			end
			local avance = TweenService:GetValue(a, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
			povPos = solDepart:Lerp(place, avance)
			povForce = 1 - a ^ 3
			povPas = t * frequence * 2 * math.pi
			if rarete == "Secret" then
				vignette(couleurVive(rarete, t), RevConfig.VIGNETTE, 0)
			end
			local pas = math.floor(t * frequence * 2)
			if pas > dernierPas then
				dernierPas = pas
				if lourd then
					Cinema.secousse(math.min(1, RevConfig.SECOUSSE_PAS * echelleDebut) * povForce)
					Cinema.poussiere(povPos, 6, 6)
				end
			end
			task.wait()
		end
		pov = false
		if passe then
			break
		end

		-- 2. Apparition : coupe sur la scène de côté ; l'animal bondit devant le joueur, rassuré, qui le célèbre
		rassurer()
		Cinema.bandes(false, 0.3)
		cam.FieldOfView = RevConfig.FOV
		camDepart = cam.CFrame
		debutCam = os.clock() - 1 -- coupe franche, sans glissé
		vignette(couleurVive(rarete, 0), RevConfig.VIGNETTE * 0.6, 0.4)
		modele:ScaleTo(echelleDebut)
		hop = 0
		poser()
		modele.Parent = workspace
		Cinema.flash(0.45, 0.25, couleurRarete(rarete))
		Cinema.eclats(place + HAUT, 12, 16, couleurVive(rarete, 0), Enum.Material.Neon)
		Cinema.son("SautImpulsion", 0.8, 1.3)
		local anim = (ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Animations")):FindFirstChild(
			"celebration_record"
		)
		local animator = hum:FindFirstChildOfClass("Animator")
		if anim and anim:IsA("Animation") and animator then
			local piste = animator:LoadAnimation(anim)
			piste.Looped = false
			piste.Priority = Enum.AnimationPriority.Action
			piste:Play(0.15)
		end
		local dHop = os.clock()
		local hauteurBond = math.max(2, boite.Y * 0.5)
		while os.clock() - dHop < RevConfig.APPARITION and not passe do
			local a = (os.clock() - dHop) / RevConfig.APPARITION
			hop = 4 * a * (1 - a) * hauteurBond
			poser()
			task.wait()
		end
		hop = 0
		poser()
		Cinema.poussiere(place, 18, 10)
		if passe then
			break
		end

		-- 3. Carte
		montrerCarte()
		if attendre(RevConfig.APRES_APPARITION) then
			break
		end

		-- 4. Deuxième temps
		if niveau == 0 then
			break
		end
		local nomAmpleur = NOMS_AMPLEUR[niveau]
		local duree = RevConfig.DEUXIEME_TEMPS[nomAmpleur]
		local mut = Habillage.mutation(capture.mutation)
		local couleurMut = if mut then Habillage.couleurMutation(mut.id) else couleurRarete(rarete)
		local centre = place + HAUT * boite.Y * 0.5

		if niveau == 1 then
			Cinema.flash(0.35, 0.3, couleurMut)
			Cinema.eclats(centre, 14, 14, couleurMut, Enum.Material.Neon)
			Cinema.onde(place + HAUT * 0.3, demi * 5, 0.6, couleurMut, 0.3)
			if attendre(duree) then
				break
			end
			break
		end

		-- Titre : la mutation et la taille qui comptent (moyenne ou plus), sinon « SECRET »
		local mots = {}
		if mut and (AMPLEURS[mut.revelation] or 0) >= 2 then
			table.insert(mots, string.upper(mut.nom))
		end
		if tailleInfo.revelation and (AMPLEURS[tailleInfo.revelation] or 0) >= 2 then
			table.insert(mots, string.upper(tailleInfo.nom))
		end
		if #mots == 0 then
			table.insert(mots, string.upper(Index.RARETES[7].nom))
		end
		local couleurTitre = if mut then couleurMut else Color3.fromHex(RevConfig.COULEURS_SECRET[2])

		presCible = 1
		if niveau == 3 then
			-- Grande : bords assombris, image plus dure, rayons, l'animal grandit, fanfare, annonce
			vignette(couleurAssombri, RevConfig.ASSOMBRI, 0.5)
			Cinema.couleurs(0.25, 0.15, -0.05, 0.5)
			musique(true)
			jouerSon("Record", 0.9)
			local rayons = Instance.new("Model")
			rayons.Name = "RayonsRevelation"
			local couleurRayons = couleurRarete(rarete)
			for i = 1, 8 do
				local p = Instance.new("Part")
				p.Anchored = true
				p.CanCollide = false
				p.CanQuery = false
				p.CastShadow = false
				p.Material = Enum.Material.Neon
				p.Color = couleurRayons
				p.Transparency = 0.55
				p.Size = Vector3.new(0.6, 0.6, 0.1)
				p:SetAttribute("Angle", (i - 1) * math.pi / 4)
				p.Parent = rayons
			end
			rayons.Parent = workspace
			table.insert(objets, rayons)
			local d1 = os.clock()
			local longueur = math.max(14, boite.Magnitude * 2.2)
			-- Les rayons tournent dans le plan face à la caméra, derrière l'animal
			local derriere = (place - (camDepuis - place).Unit * (demi + 1)) + HAUT * boite.Y * 0.5
			local axe = CFrame.lookAt(derriere, camDepuis)
			local cnxRayons = RunService.Heartbeat:Connect(function()
				local t = os.clock() - d1
				local l = longueur * lisse(t / 0.6)
				for _, p in rayons:GetChildren() do
					local a = (p:GetAttribute("Angle") :: number) + t * 0.6
					local p2 = p :: BasePart
					p2.Size = Vector3.new(l * 0.12, l, 0.1)
					p2.CFrame = axe * CFrame.Angles(0, 0, a) * CFrame.new(0, l / 2, 0)
				end
			end)
			montrerTitre(table.concat(mots, " "), couleurTitre)
			Cinema.flash(0.5, 0.4, couleurTitre)
			local nomJoueur = player.DisplayName
			local texteAnnonce = annonce:WaitForChild("Texte") :: TextLabel
			local motsNom = { Habillage.nom(modele) }
			if mut then
				table.insert(motsNom, mut.nom)
			end
			if tailleInfo.id ~= "Normale" then
				table.insert(motsNom, tailleInfo.nom)
			end
			texteAnnonce.Text = string.format(Textes.REVELATION_ANNONCE, nomJoueur, table.concat(motsNom, " "))
			annonce.Visible = true
			Interface.rebond(annonce, 1.2)
			-- Tour au ralenti et croissance
			local d2 = os.clock()
			local dureeTour = duree * 0.85
			while os.clock() - d2 < duree and not passe do
				local a = (os.clock() - d2) / dureeTour
				angle = math.pi * 2 * lisse(a)
				if echelleDebut ~= echelleFin then
					local g = lisse((os.clock() - d2 - 0.3) / (duree * 0.6))
					modele:ScaleTo(echelleDebut + (echelleFin - echelleDebut) * g)
					if g > 0 and g < 1 then
						Cinema.secousse(0.05)
					end
				end
				poser()
				task.wait()
			end
			cnxRayons:Disconnect()
			angle = 0
			modele:ScaleTo(echelleFin)
			poser()
			break
		end

		-- Moyenne : caméra rapprochée, tour complet, nom en gros
		montrerTitre(table.concat(mots, " "), couleurTitre)
		Cinema.flash(0.4, 0.3, couleurMut)
		Cinema.eclats(centre, 18, 16, couleurMut, Enum.Material.Neon)
		Cinema.son("SautImpulsion", 0.7, 1.6)
		local d3 = os.clock()
		while os.clock() - d3 < duree and not passe do
			angle = math.pi * 2 * lisse((os.clock() - d3) / RevConfig.TOUR)
			poser()
			task.wait()
		end
		angle = 0
		poser()
		break
	until true

	-- 5. Fin. Passé (ou arrêté) : on part tout de suite. Sinon, dernier plan : l'animal seul, son revenu au-dessus de
	-- la tête ; un clic, ou ATTENTE_FIN secondes, et le contrôleur Saut ramène le joueur au spawn.
	if cnxPasser then
		cnxPasser:Disconnect()
	end
	passerBouton.Visible = false
	if pov then
		pov = false
		Cinema.bandes(false, 0.2)
	end
	rassurer()
	musique(false)
	presCible = 0
	tween(assombri, 0.3, { GroupTransparency = 1 })
	if titre.Visible then
		tween(titre, 0.3, { TextTransparency = 1 })
	end
	if not passe and modele.Parent then
		angle, hop = 0, 0
		modele:ScaleTo(echelleFin)
		poser()
		montrerJoueur(char, false)
		annonce.Visible = false
		titre.Visible = false
		tween(popCarte, 0.25, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		local k = echelleFin / echelleDebut
		local largeur = largeurEtiquette
		local etiquette = Instance.new("BillboardGui")
		etiquette.Name = "RevenuRevelation"
		etiquette.AlwaysOnTop = true
		etiquette.Size = UDim2.fromScale(0, 0)
		etiquette.StudsOffsetWorldSpace = HAUT * (boite.Y * k + largeur * 0.22)
		local ancre = Instance.new("Attachment")
		ancre.Parent = modele.PrimaryPart or modele:FindFirstChildWhichIsA("BasePart")
		ancre.WorldPosition = place
		etiquette.Adornee = ancre
		local function ligne(nom: string, texte: string, y: number, h: number, couleur: Color3)
			local l = Instance.new("TextLabel")
			l.Name = nom
			l.BackgroundTransparency = 1
			l.Position = UDim2.fromScale(0, y)
			l.Size = UDim2.fromScale(1, h)
			l.Font = Enum.Font.FredokaOne
			l.TextScaled = true
			l.Text = texte
			l.TextColor3 = couleur
			local trait = Instance.new("UIStroke")
			trait.Thickness = 3
			trait.Color = NOIR
			trait.Parent = l
			l.Parent = etiquette
		end
		ligne(
			"Revenu",
			string.format(Textes.ANIMAUX_REVENU, Nombres.abreger(capture.revenu, 1)),
			0,
			0.7,
			Color3.fromRGB(120, 255, 120)
		)
		ligne("Continuer", Textes.REVELATION_CONTINUER, 0.72, 0.28, BLANC)
		etiquette.Parent = ancre
		tween(etiquette, 0.4, { Size = UDim2.fromScale(largeur, largeur * 0.4) }, Enum.EasingStyle.Back) -- en studs
		final = true
		camDepart = cam.CFrame
		debutCam = os.clock()
		jouerSon("Pieces", 0.6)
		Cinema.eclats(place + HAUT * boite.Y * k, 10, 10, Color3.fromRGB(120, 255, 120), Enum.Material.Neon)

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
	gui = Interface.ecran("EcranRevelation")
	local groupe = gui:WaitForChild("Groupe") :: Frame
	Interface.suivreEchelle(groupe:WaitForChild("Echelle") :: UIScale)
	carte = groupe:WaitForChild("Carte") :: Frame
	popCarte = carte:WaitForChild("Pop") :: UIScale
	passerBouton = groupe:WaitForChild("Passer") :: TextButton
	titre = gui:WaitForChild("Titre") :: TextLabel
	echelleTitre = titre:WaitForChild("Echelle") :: UIScale
	annonce = gui:WaitForChild("Annonce") :: Frame
	assombri = gui:WaitForChild("Assombri") :: CanvasGroup
	local bord = assombri:FindFirstChildWhichIsA("Frame")
	couleurAssombri = if bord then bord.BackgroundColor3 else NOIR
	cacherTout()
end

return Revelation
