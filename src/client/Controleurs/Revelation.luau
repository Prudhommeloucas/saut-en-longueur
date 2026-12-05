-- Révélation de la capture (T-404, 2026-12-05, P2) : mise en scène jouée par le contrôleur Saut entre
-- l'atterrissage et le fondu du retour, d'après la planche Claude Design « Révélation de la capture ».
--   1. Attente : un faisceau de la couleur de la rareté tombe à côté du joueur (plus long pour les raretés hautes).
--   2. Apparition : l'animal sort du faisceau en rebondissant, habillé de ses effets ; le joueur le célèbre.
--   3. Carte en bas de l'écran (EcranRevelation) : rareté, nom, mutation, taille, revenu, « Nouveau ! ».
--   4. Deuxième temps, s'il a une mutation ou une taille (ampleur la plus forte des deux, un secret = grande) :
--      petite = éclat ; moyenne = caméra rapprochée, tour sur lui-même, nom en gros ; grande = bords assombris,
--      rayons, l'animal grandit jusqu'à sa taille, fanfare, musique baissée, bannière d'annonce.
--   5. Fin : l'animal rapetisse et file vers le joueur (le sac à dos).
-- Un animal déjà dans l'index peut être passé (bouton Passer) : on saute directement à la fin.
-- La capture vient du tirage du serveur (T-304) ; en attendant, Saut en tire une factice dans Studio.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local RevConfig = require(Config:WaitForChild("Revelation"))
local Index = require(Config:WaitForChild("Index"))
local AnimauxConfig = require(Config:WaitForChild("Animaux"))
local Mutations = require(Config:WaitForChild("Mutations"))
local Tailles = require(Config:WaitForChild("Tailles"))
local Textes = require(Config:WaitForChild("Textes"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Habillage = require(Shared:WaitForChild("Util"):WaitForChild("HabillageAnimal"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local Cinema = require(script.Parent.CinemaSaut)
local Sons = require(Config:WaitForChild("Sons"))

local player = Players.LocalPlayer

local HAUT = Vector3.yAxis
local AVANT = Vector3.xAxis -- le couloir part vers +X : la caméra regarde le joueur et l'animal depuis l'avant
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
}

local Revelation = {}

local gui: ScreenGui
local carte: Frame
local popCarte: UIScale
local titre: TextLabel
local echelleTitre: UIScale
local annonce: Frame
local assombri: CanvasGroup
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

local function couleurFaisceau(rarete: string, t: number): Color3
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

-- Mise en scène -------------------------------------------------------------------------------------------------

-- Joue la révélation de la capture à côté du personnage ; rend la main à la fin (le contrôleur Saut fait le fondu).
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
	local niveau = ampleur(rarete, capture)
	local tailleInfo = Habillage.taille(capture.taille)
	local echelleFin = modele:GetScale()
	-- la grande ampleur fait grandir l'animal de l'échelle de sa zone jusqu'à sa taille
	local echelleDebut = if niveau == 3 and tailleInfo.echelle > 1 then echelleFin / tailleInfo.echelle else echelleFin
	local _, boite = modele:GetBoundingBox()
	local demi = math.max(boite.X, boite.Z) / 2

	-- Placement : du côté du couloir le plus dégagé, au sol ; la caméra les regarde depuis l'avant
	local objets: { Instance } = { modele }
	local exclus = { char, modele }
	local pieds = hrp.Position - HAUT * (hum.HipHeight + hrp.Size.Y / 2)
	local cote = if libre(hrp.Position, Vector3.zAxis, 40, exclus)
			>= libre(hrp.Position, -Vector3.zAxis, 40, exclus)
		then Vector3.zAxis
		else -Vector3.zAxis
	local ecart = math.min(RevConfig.ECART + demi, libre(hrp.Position, cote, 40, exclus) - demi - 1)
	ecart = math.max(ecart, 3)
	local place = sol(pieds + cote * ecart, exclus)
	local milieu = (pieds + place) / 2
	local hauteurVue = math.max(2.5, boite.Y * 0.45)
	local recul = math.max(RevConfig.CAMERA_RECUL, boite.Magnitude * 1.7 + ecart * 0.6)
	local cible = milieu + HAUT * hauteurVue
	local camDepuis = cible + AVANT * recul + HAUT * RevConfig.CAMERA_HAUTEUR
	local face = CFrame.lookAt(place, place + Vector3.new(camDepuis.X - place.X, 0, camDepuis.Z - place.Z))

	-- Le joueur se tourne vers la caméra
	local versCam = Vector3.new(camDepuis.X - hrp.Position.X, 0, camDepuis.Z - hrp.Position.Z)
	if versCam.Magnitude > 0.1 then
		hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + versCam)
	end

	-- Caméra : glisse depuis sa place actuelle, puis suit l'état (rapprochement, focalisation sur l'animal)
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	local camDepart = cam.CFrame
	local debutCam = os.clock()
	local pres = 0 -- 0 : plan large ; 1 : rapproché sur l'animal
	local presCible = 0
	tween(cam, 0.5, { FieldOfView = RevConfig.FOV })
	RunService:BindToRenderStep("Revelation", Enum.RenderPriority.Camera.Value + 1, function(dt)
		pres += (presCible - pres) * math.min(1, dt * 4)
		-- le cadrage suit la taille actuelle de l'animal (il grandit pendant la grande ampleur)
		local k = (if modele.Parent then modele:GetScale() else echelleDebut) / echelleFin
		local reculK = math.max(RevConfig.CAMERA_RECUL, boite.Magnitude * k * 1.7 + ecart * 0.6)
		local large = milieu + HAUT * math.max(2.5, boite.Y * k * 0.45)
		local vise = large:Lerp(place + HAUT * boite.Y * 0.5 * k, pres)
		local r = reculK * (1 + (RevConfig.CAMERA_PRES - 1) * pres)
		local depuis = vise + (AVANT * recul + HAUT * RevConfig.CAMERA_HAUTEUR).Unit * r
		local voulu = CFrame.lookAt(depuis, vise)
		local a = lisse((os.clock() - debutCam) / 0.5)
		cam.CFrame = camDepart:Lerp(voulu, a) * Cinema.secousseCF()
	end)

	-- Écran
	remplirCarte(modele, rarete, capture)
	cacherTout()
	gui.Enabled = true
	local cnxPasser: RBXScriptConnection? = nil
	if not capture.nouveau then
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

	-- Temps de l'animal : rebond, tour sur lui-même, échelle
	local angle = 0
	local hop = 0
	local function poser()
		modele:PivotTo(face * CFrame.new(0, hop, 0) * CFrame.Angles(0, angle, 0))
	end

	local faisceau: Part? = nil
	local function finFaisceau()
		if faisceau then
			local f = faisceau
			faisceau = nil
			tween(f, 0.3, { Transparency = 1, Size = Vector3.new(0.2, f.Size.Y, 0.2) }).Completed:Once(function()
				f:Destroy()
			end)
		end
	end

	local passeTot = false
	repeat -- bloc qu'on quitte dès que le joueur passe
		-- 1. Attente : faisceau
		local attente = (RevConfig.RARETES[rarete] or RevConfig.RARETES.Commun).attente
		local largeur = math.max(2, demi * 1.4)
		local f = Instance.new("Part")
		f.Name = "FaisceauRevelation"
		f.Anchored = true
		f.CanCollide = false
		f.CanQuery = false
		f.CastShadow = false
		f.Material = Enum.Material.Neon
		f.Shape = Enum.PartType.Cylinder
		f.Color = couleurFaisceau(rarete, 0)
		f.Transparency = 0.25
		f.Size = Vector3.new(80, 0.3, 0.3)
		f.CFrame = CFrame.new(place + HAUT * 40) * CFrame.Angles(0, 0, math.pi / 2)
		f.Parent = workspace
		faisceau = f
		table.insert(objets, f)
		tween(f, attente, { Size = Vector3.new(80, largeur, largeur) }, Enum.EasingStyle.Sine)
		Cinema.onde(place + HAUT * 0.2, largeur * 2.5, attente, f.Color, 0.4)
		local debut = os.clock()
		local cnxCouleur = RunService.Heartbeat:Connect(function()
			if faisceau then
				local t = os.clock() - debut
				faisceau.Color = couleurFaisceau(rarete, t)
				faisceau.Transparency = 0.25 + 0.15 * math.sin(t * 14)
			end
		end)
		passeTot = attendre(attente)
		cnxCouleur:Disconnect()
		if passeTot then
			break
		end

		-- 2. Apparition : rebond hors du faisceau
		modele:ScaleTo(echelleDebut * 0.05)
		hop = 0
		poser()
		modele.Parent = workspace
		finFaisceau()
		Cinema.flash(0.45, 0.25, couleurRarete(rarete))
		Cinema.eclats(place + HAUT, 12, 16, couleurFaisceau(rarete, 0), Enum.Material.Neon)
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
		local d0 = os.clock()
		local hauteurBond = math.max(2, boite.Y * 0.5)
		while os.clock() - d0 < RevConfig.APPARITION and not passe do
			local a = (os.clock() - d0) / RevConfig.APPARITION
			local s = TweenService:GetValue(a, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			modele:ScaleTo(math.max(0.01, echelleDebut * s))
			hop = 4 * a * (1 - a) * hauteurBond
			poser()
			task.wait()
		end
		hop = 0
		modele:ScaleTo(echelleDebut)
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
			tween(assombri, 0.5, { GroupTransparency = 1 - RevConfig.ASSOMBRI })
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

	-- 5. Fin : l'animal rapetisse et file vers le joueur
	if cnxPasser then
		cnxPasser:Disconnect()
	end
	passerBouton.Visible = false
	finFaisceau()
	musique(false)
	presCible = 0
	tween(assombri, 0.3, { GroupTransparency = 1 })
	if titre.Visible then
		tween(titre, 0.3, { TextTransparency = 1 })
	end
	if not modele.Parent then
		-- passé avant l'apparition : l'animal apparaît d'un coup pour filer vers le joueur
		angle, hop = 0, 0
		modele:ScaleTo(echelleFin)
		poser()
		modele.Parent = workspace
		montrerCarte()
	end
	local dureeFin = if passe then RevConfig.PASSER_FIN else RevConfig.FIN
	local depart = modele:GetPivot()
	local echelleDepart = modele:GetScale()
	local d4 = os.clock()
	while os.clock() - d4 < dureeFin do
		local a = (os.clock() - d4) / dureeFin
		local e = TweenService:GetValue(a, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		modele:ScaleTo(math.max(0.01, echelleDepart * (1 - e)))
		local vers = hrp.Position + HAUT * 0.5
		modele:PivotTo(depart:Lerp(CFrame.new(vers) * depart.Rotation, lisse(a)))
		task.wait()
	end
	Cinema.eclats(hrp.Position, 8, 8, couleurRarete(rarete), Enum.Material.Neon)
	jouerSon("Pieces", 0.6)
	tween(popCarte, 0.2, { Scale = 0.5 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
	task.wait(0.2)

	-- Rangement
	RunService:UnbindFromRenderStep("Revelation")
	for _, o in objets do
		o:Destroy()
	end
	cacherTout()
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

-- Capture factice (Studio seulement, en attendant le tirage du serveur, T-304) : une espèce de la zone, une mutation
-- et une taille tirées plus souvent que dans le jeu pour voir les trois ampleurs
function Revelation.captureFactice(zone: number, sous: number): Capture?
	local especes = {}
	for _, m in ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Animaux"):GetChildren() do
		if m:GetAttribute("Zone") == zone then
			table.insert(especes, m)
		end
	end
	if #especes == 0 then
		return nil
	end
	local modele = especes[math.random(#especes)]
	local mutation = if math.random() < 0.5 then Mutations.LISTE[math.random(#Mutations.LISTE)].id else nil
	local taille = if math.random() < 0.4 then Tailles.LISTE[math.random(#Tailles.LISTE)].id else nil
	local s = 3 * (zone - 1) + sous
	local revenu = AnimauxConfig.REVENU_DEPART * AnimauxConfig.CROISSANCE_SOUS_ZONE ^ (s - 1)
	local m = Habillage.mutation(mutation)
	revenu *= (if m then m.valeur else 1) * Habillage.taille(taille).valeur
	return {
		espece = modele.Name,
		mutation = mutation,
		taille = taille,
		revenu = revenu,
		nouveau = math.random() < 0.5,
	}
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
	cacherTout()
end

return Revelation
