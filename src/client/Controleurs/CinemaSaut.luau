-- CinemaSaut : habillage de la cinématique du saut, chez le seul joueur qui saute (le contrôleur Saut le pilote).
-- Écran : bandes de cinéma, flash, lignes de vitesse, compteur de distance, bannière de zone, résultat.
-- Caméra : secousses (à multiplier au CFrame de la caméra), couleurs et flou passagers.
-- Monde : charge (anneau, étincelles, cubes qui lévitent), onde de choc, cubes projetés, poussière, courants d'air.
-- Sons : charge, impulsion, souffle, vent en boucle qui suit la vitesse.
-- Tout ce qui est créé ici est local et retiré par CinemaSaut.toutArreter.
-- Style de la maquette « 3 · Vol » de la planche Jackpot (T-502) : police et contours Jackpot, distance dorée qui bat
-- sous une étiquette « DISTANCE », bannière de zone au dégradé de la zone, liseré doré, « ZONE N » en or.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local Debris = game:GetService("Debris")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local Sons = require(Config:WaitForChild("Sons"))
local Interface = require(script.Parent.Parent:WaitForChild("Interface"))
local Style = require(script.Parent.Parent:WaitForChild("Style"))

local player = Players.LocalPlayer

local HAUT = Vector3.yAxis
local OR = Style.OR
local BLANC = Color3.new(1, 1, 1)
local NB_LIGNES = 30

local CinemaSaut = {}

local gui: ScreenGui
local bandeHaut: Frame
local bandeBas: Frame
local flashCadre: Frame
local lignes: { Frame } = {}
local compteur: TextLabel
local sousTitre: TextLabel
local banniere: Frame
local banniereTexte: TextLabel
local banniereDegrade: UIGradient
local etiquette: Frame
local viseur: Frame
local boostTexte: TextLabel
local BOOST_DEPART = UDim2.fromOffset(690, 170) -- « BOOST ! » à droite du joueur (points de la maquette, 844 × 390)
local consigne: TextLabel

local intensiteLignes = 0
local vitesseTemps = 1 -- 1 normal, moins au ralenti (effets de la charge)
local emetteursCharge: { ParticleEmitter } = {}
local trauma = 0 -- secousse en cours, de 0 à 1 ; décroît seule
local sons: { [string]: Sound } = {}
local vent: Sound
local dossier: Folder? -- pièces locales de la cinématique
local supportCourants: BasePart?
local couleur: ColorCorrectionEffect?
local flou: BlurEffect?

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

local function piece(taille: Vector3, cf: CFrame, couleurPiece: Color3, matiere: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Size = taille
	p.CFrame = cf
	p.Color = couleurPiece
	p.Material = matiere or Enum.Material.Neon
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	return p
end

local function rangement(): Folder
	if not (dossier and dossier.Parent) then
		local d = Instance.new("Folder")
		d.Name = "CinemaSaut"
		d.Parent = workspace
		dossier = d
	end
	return dossier :: Folder
end

-- Écran ----------------------------------------------------------------------------------------------------------

local function texte(parent: Instance, taille: number): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.FontFace = Style.POLICE
	t.TextSize = taille
	t.TextColor3 = BLANC
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.Size = UDim2.fromOffset(600, taille + 10)
	local trait = Instance.new("UIStroke")
	trait.Thickness = math.max(2, taille / 11)
	trait.Color = Style.ENCRE
	trait.LineJoinMode = Enum.LineJoinMode.Round
	trait.Parent = t
	t.Parent = parent
	return t
end

local function construire()
	gui = Instance.new("ScreenGui")
	gui.Name = "CinemaSaut"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 90 -- sous le fondu du saut (100)
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	for i, haut in { true, false } do
		local b = Instance.new("Frame")
		b.Name = if haut then "BandeHaut" else "BandeBas"
		b.BackgroundColor3 = Color3.new(0, 0, 0)
		b.BorderSizePixel = 0
		b.AnchorPoint = Vector2.new(0, if haut then 1 else 0)
		b.Position = UDim2.fromScale(0, if haut then 0 else 1)
		b.Size = UDim2.fromScale(1, 0.1)
		b.ZIndex = 5
		b.Parent = gui
		if i == 1 then
			bandeHaut = b
		else
			bandeBas = b
		end
	end

	flashCadre = Instance.new("Frame")
	flashCadre.Name = "Flash"
	flashCadre.Size = UDim2.fromScale(1, 1)
	flashCadre.BackgroundColor3 = BLANC
	flashCadre.BackgroundTransparency = 1
	flashCadre.BorderSizePixel = 0
	flashCadre.ZIndex = 10
	flashCadre.Parent = gui

	local cadreLignes = Instance.new("Frame")
	cadreLignes.Name = "Lignes"
	cadreLignes.Size = UDim2.fromScale(1, 1)
	cadreLignes.BackgroundTransparency = 1
	cadreLignes.Parent = gui
	for _ = 1, NB_LIGNES do
		local l = Instance.new("Frame")
		l.AnchorPoint = Vector2.new(0.5, 0.5)
		l.BackgroundColor3 = BLANC
		l.BorderSizePixel = 0
		l.BackgroundTransparency = 1
		l.Parent = cadreLignes
		table.insert(lignes, l)
	end

	-- Textes à la taille de conception (téléphone en paysage), mis à l'échelle de l'écran
	local textes = Instance.new("Frame")
	textes.Name = "Textes"
	textes.AnchorPoint = Vector2.new(0.5, 0)
	textes.Position = UDim2.fromScale(0.5, 0)
	textes.Size = UDim2.fromOffset(844, 390)
	textes.BackgroundTransparency = 1
	textes.ZIndex = 6
	textes.Parent = gui
	local echelle = Instance.new("UIScale")
	echelle.Parent = textes
	Interface.suivreEchelle(echelle)

	compteur = texte(textes, 44)
	compteur.Name = "Compteur"
	compteur.Position = UDim2.fromOffset(422, 70)
	compteur.TextColor3 = OR
	compteur.ZIndex = 6
	-- la distance bat doucement pendant le vol (UIScale, pour ne pas gêner le rebond qui joue sur TextSize)
	local battement = Instance.new("UIScale")
	battement.Name = "Battement"
	battement.Parent = compteur
	TweenService:Create(
		battement,
		TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Scale = 1.08 }
	):Play()
	-- étiquette « DISTANCE » au-dessus du compteur
	etiquette = Style.nouveau("Frame", {
		Name = "Etiquette",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromOffset(422, 46),
		Size = UDim2.fromOffset(0, 16),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Style.ENCRE,
		BackgroundTransparency = 0.4,
		Visible = false,
		ZIndex = 6,
	}, textes)
	Style.coins(etiquette, 8)
	Style.nouveau("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, etiquette)
	Style.nouveau("TextLabel", {
		Name = "Texte",
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		FontFace = Style.POLICE,
		TextColor3 = BLANC,
		TextSize = 11,
		Text = "DISTANCE",
		ZIndex = 6,
	}, etiquette)
	sousTitre = texte(textes, 26)
	sousTitre.Name = "SousTitre"
	sousTitre.Position = UDim2.fromOffset(422, 108)
	sousTitre.ZIndex = 6
	compteur.Visible = false
	sousTitre.Visible = false

	banniere = Instance.new("Frame")
	banniere.Name = "Banniere"
	banniere.AnchorPoint = Vector2.new(0.5, 0.5)
	banniere.Position = UDim2.fromOffset(422, 300)
	banniere.Size = UDim2.fromOffset(360, 54)
	banniere.BackgroundColor3 = BLANC
	banniere.Visible = false
	banniere.ZIndex = 6
	banniere.Parent = textes
	Style.coins(banniere, 14)
	Style.contour(banniere, Style.ENCRE, 3)
	banniereDegrade = Style.degrade(banniere, Style.COULEURS.bleu)
	local lisere = Style.nouveau("Frame", {
		Name = "Lisere",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -4, 1, -4),
		BackgroundTransparency = 1,
		ZIndex = 7,
	}, banniere)
	Style.coins(lisere, 12)
	Style.nouveau("UIStroke", { Color = OR, Thickness = 2 }, lisere)
	Style.reflet(banniere, 0.5, 0.4)
	banniereTexte = texte(banniere, 32)
	banniereTexte.Position = UDim2.fromScale(0.5, 0.5)
	banniereTexte.Size = UDim2.fromScale(1, 1)
	banniereTexte.RichText = true
	banniereTexte.ZIndex = 8

	-- Anneaux du vol (D-40) : « BOOST ! » au passage d'un anneau, consigne au décollage
	boostTexte = texte(textes, 58)
	boostTexte.Name = "Boost"
	boostTexte.Position = BOOST_DEPART
	boostTexte.Visible = false
	boostTexte.ZIndex = 7
	consigne = texte(textes, 28)
	consigne.Name = "Consigne"
	consigne.Position = UDim2.fromOffset(422, 122) -- sous le compteur, loin de la bannière de zone
	consigne.Visible = false
	consigne.ZIndex = 7

	-- Viseur qui suit le pointeur pendant le vol (en pixels de l'écran, sans mise à l'échelle)
	viseur = Instance.new("Frame")
	viseur.Name = "Viseur"
	viseur.AnchorPoint = Vector2.new(0.5, 0.5)
	viseur.Size = UDim2.fromOffset(46, 46)
	viseur.BackgroundTransparency = 1
	viseur.Visible = false
	viseur.ZIndex = 8
	viseur.Parent = gui
	local rond = Instance.new("UICorner")
	rond.CornerRadius = UDim.new(0.5, 0)
	rond.Parent = viseur
	local cercle = Instance.new("UIStroke")
	cercle.Name = "Cercle"
	cercle.Thickness = 3
	cercle.Color = BLANC
	cercle.Parent = viseur
	local point = Instance.new("Frame")
	point.Name = "Point"
	point.AnchorPoint = Vector2.new(0.5, 0.5)
	point.Position = UDim2.fromScale(0.5, 0.5)
	point.Size = UDim2.fromOffset(8, 8)
	point.BackgroundColor3 = BLANC
	point.ZIndex = 8
	point.Parent = viseur
	local rondPoint = Instance.new("UICorner")
	rondPoint.CornerRadius = UDim.new(0.5, 0)
	rondPoint.Parent = point
	local ombre = Instance.new("UIStroke")
	ombre.Thickness = 2
	ombre.Color = Color3.fromRGB(20, 20, 30)
	ombre.Parent = point
end

-- Bandes de cinéma : entrent en glissant (hauteur : part de l'écran pour chacune, 0,1 par défaut), ou ressortent
function CinemaSaut.bandes(visibles: boolean, duree: number?, hauteur: number?)
	gui.Enabled = true
	local d = duree or 0.4
	local h = hauteur or 0.1
	bandeHaut.Size = UDim2.fromScale(1, math.max(h, 0.1))
	bandeBas.Size = UDim2.fromScale(1, math.max(h, 0.1))
	tween(bandeHaut, d, { Position = UDim2.fromScale(0, if visibles then h else 0) })
	tween(bandeBas, d, { Position = UDim2.fromScale(0, if visibles then 1 - h else 1) })
end

-- Vitesse du temps des effets de la charge : 1 normal, moins au ralenti (particules, anneaux, éclairs)
function CinemaSaut.vitesse(v: number)
	vitesseTemps = math.max(v, 0.05)
	for i = #emetteursCharge, 1, -1 do
		local e = emetteursCharge[i]
		if e.Parent then
			e.TimeScale = vitesseTemps
		else
			table.remove(emetteursCharge, i)
		end
	end
end

function CinemaSaut.flash(force: number, duree: number?, teinte: Color3?)
	flashCadre.BackgroundColor3 = teinte or BLANC
	flashCadre.BackgroundTransparency = 1 - math.clamp(force, 0, 1)
	tween(flashCadre, duree or 0.3, { BackgroundTransparency = 1 })
end

-- Lignes de vitesse au bord de l'écran, de 0 (aucune) à 1
function CinemaSaut.lignes(intensite: number)
	intensiteLignes = math.clamp(intensite, 0, 1)
end

local function majLignes()
	local taille = gui.AbsoluteSize
	local centre = taille / 2
	local diag = taille.Magnitude / 2
	for _, l in lignes do
		if intensiteLignes <= 0.01 then
			l.BackgroundTransparency = 1
		elseif math.random() < 0.35 then
			local angle = math.random() * 2 * math.pi
			local dir = Vector2.new(math.cos(angle), math.sin(angle))
			local longueur = (0.12 + math.random() * 0.25) * diag * intensiteLignes
			local rayon = diag * (0.55 + math.random() * 0.35)
			local pos = centre + dir * (rayon + longueur / 2 - diag * 0.1)
			l.Position = UDim2.fromOffset(pos.X, pos.Y)
			l.Size = UDim2.fromOffset(longueur, 2 + math.random() * 3)
			l.Rotation = math.deg(angle)
			l.BackgroundTransparency = 0.15 + (1 - intensiteLignes) * 0.7 + math.random() * 0.15
		end
	end
end

-- Compteur de distance en haut de l'écran (nil : le cacher)
function CinemaSaut.compteur(valeur: string?)
	compteur.Visible = valeur ~= nil
	etiquette.Visible = valeur ~= nil
	if valeur then
		compteur.Text = valeur
	end
end

-- Petit rebond du compteur (passage d'une sous-zone)
function CinemaSaut.battement()
	compteur.TextSize = 52
	tween(compteur, 0.25, { TextSize = 44 }, Enum.EasingStyle.Back)
end

-- Résultat à l'atterrissage : le compteur grossit, en or, avec la sous-zone dessous
function CinemaSaut.resultat(valeur: string, sous: string?, teinte: Color3?)
	etiquette.Visible = false
	compteur.Visible = true
	compteur.Text = valeur
	compteur.TextColor3 = OR
	compteur.TextSize = 30
	tween(compteur, 0.45, { TextSize = 66 }, Enum.EasingStyle.Back)
	tween(compteur, 0.45, { Position = UDim2.fromOffset(422, 82) }, Enum.EasingStyle.Back)
	if sous then
		sousTitre.Text = sous
		sousTitre.TextColor3 = teinte or BLANC
		sousTitre.Visible = true
		sousTitre.TextTransparency = 1
		sousTitre.Position = UDim2.fromOffset(422, 140)
		task.delay(0.2, function()
			tween(sousTitre, 0.35, { TextTransparency = 0, Position = UDim2.fromOffset(422, 125) })
		end)
	end
end

-- Retire la distance finale et sa sous-zone (avant la révélation de l'animal, T-404)
function CinemaSaut.cacherResultat()
	tween(compteur, 0.25, { TextTransparency = 1 })
	tween(sousTitre, 0.25, { TextTransparency = 1 })
	task.delay(0.25, function()
		compteur.Visible = false
		sousTitre.Visible = false
		compteur.TextTransparency = 0
	end)
end

-- Bannière de zone : entre par la gauche, reste un moment, sort par la droite
local numeroBanniere = 0
function CinemaSaut.banniere(titre: string, teinte: Color3)
	numeroBanniere += 1
	local n = numeroBanniere
	-- « ZONE 2 · DÉSERT » : « ZONE 2 » petit et doré, le nom en grand et en blanc
	local avant, apres = string.match(titre, "^(.-)%s*·%s*(.+)$")
	banniereTexte.Text = if avant then '<font size="18" color="#FFC21A">' .. avant .. "</font>  " .. apres else titre
	banniereDegrade.Color = Style.sequence({ teinte:Lerp(BLANC, 0.35), teinte, teinte:Lerp(Color3.new(), 0.3) })
	banniere.Size = UDim2.fromOffset(math.max(320, #titre * 16), 54)
	banniere.Position = UDim2.fromOffset(-300, 300)
	banniere.Rotation = -8
	banniere.Visible = true
	tween(banniere, 0.35, { Position = UDim2.fromOffset(422, 300), Rotation = -3 }, Enum.EasingStyle.Back)
	task.delay(1.3, function()
		if n == numeroBanniere then
			tween(banniere, 0.3, { Position = UDim2.fromOffset(1150, 300), Rotation = 4 }, nil, Enum.EasingDirection.In)
		end
	end)
end

-- Viseur à cette position de l'écran (pixels, inset compris), teinté du prochain anneau ; nil : le cacher
function CinemaSaut.viseur(position: Vector2?, teinte: Color3?)
	viseur.Visible = position ~= nil
	if position then
		viseur.Position = UDim2.fromOffset(position.X, position.Y)
		local cercle = viseur:FindFirstChild("Cercle") :: UIStroke
		cercle.Color = teinte or BLANC
	end
end

-- « BOOST ! » qui jaillit, grossit puis s'envole en s'effaçant ; force de 1 (premier anneau) à plus (série).
-- À droite, plus petit : au milieu de l'écran, il cachait le joueur et les anneaux (retour de Mathieu, 2026-12-16).
local numeroBoost = 0
function CinemaSaut.boost(titre: string, teinte: Color3, force: number)
	numeroBoost += 1
	local n = numeroBoost
	boostTexte.Text = titre
	boostTexte.TextColor3 = teinte:Lerp(BLANC, 0.25)
	boostTexte.TextTransparency = 0
	boostTexte.Position = BOOST_DEPART
	boostTexte.Rotation = (math.random() - 0.5) * 16
	boostTexte.TextSize = 20
	boostTexte.Visible = true
	local trait = boostTexte:FindFirstChildOfClass("UIStroke")
	if trait then
		trait.Transparency = 0
	end
	tween(boostTexte, 0.3, { TextSize = 34 + 5 * math.min(force - 1, 4), Rotation = 0 }, Enum.EasingStyle.Back)
	task.delay(0.55, function()
		if n ~= numeroBoost then
			return
		end
		tween(boostTexte, 0.4, { Position = BOOST_DEPART - UDim2.fromOffset(0, 40), TextTransparency = 1 })
		if trait then
			tween(trait, 0.4, { Transparency = 1 })
		end
	end)
end

-- Consigne sous le compteur (nil : la retirer en fondu, contour compris)
local numeroConsigne = 0
function CinemaSaut.consigne(message: string?)
	numeroConsigne += 1
	local n = numeroConsigne
	local trait = consigne:FindFirstChildOfClass("UIStroke") :: UIStroke
	if not message then
		tween(consigne, 0.4, { TextTransparency = 1 })
		tween(trait, 0.4, { Transparency = 1 })
		task.delay(0.4, function()
			if n == numeroConsigne then
				consigne.Visible = false
			end
		end)
		return
	end
	consigne.Text = message
	consigne.TextTransparency = 1
	trait.Transparency = 1
	consigne.Visible = true
	tween(consigne, 0.3, { TextTransparency = 0 })
	tween(trait, 0.3, { Transparency = 0 })
end

-- Caméra ---------------------------------------------------------------------------------------------------------

-- Ajoute une secousse (0 à 1) ; elle s'additionne aux autres et retombe seule
function CinemaSaut.secousse(force: number)
	trauma = math.min(1, trauma + force)
end

-- Décalage de secousse à multiplier au CFrame de la caméra, pour cette image
function CinemaSaut.secousseCF(): CFrame
	if trauma <= 0 then
		return CFrame.identity
	end
	local t = os.clock() * 22
	local k = trauma * trauma
	return CFrame.new(math.noise(t, 1) * 0.6 * k, math.noise(t, 2) * 0.6 * k, 0)
		* CFrame.Angles(math.noise(t, 3) * 0.06 * k, math.noise(t, 4) * 0.06 * k, math.noise(t, 5) * 0.09 * k)
end

local function postEffets(): (ColorCorrectionEffect, BlurEffect)
	local cam = workspace.CurrentCamera
	if not (couleur and couleur.Parent == cam) then
		local c = Instance.new("ColorCorrectionEffect")
		c.Name = "CouleurSaut"
		c.Parent = cam
		couleur = c
	end
	if not (flou and flou.Parent == cam) then
		local f = Instance.new("BlurEffect")
		f.Name = "FlouSaut"
		f.Size = 0
		f.Parent = cam
		flou = f
	end
	return couleur :: ColorCorrectionEffect, flou :: BlurEffect
end

-- Couleurs de l'image : saturation, contraste, luminosité (0 = normal)
function CinemaSaut.couleurs(saturation: number, contraste: number, luminosite: number, duree: number)
	local c = postEffets()
	tween(c, duree, { Saturation = saturation, Contrast = contraste, Brightness = luminosite })
end

-- Coup de flou qui retombe
function CinemaSaut.flou(pic: number, duree: number)
	local _, f = postEffets()
	f.Size = pic
	tween(f, duree, { Size = 0 })
end

-- Sons -----------------------------------------------------------------------------------------------------------

-- Joue un son de Config/Sons ; debut en secondes, ou négatif pour partir de la fin (-2 : les 2 dernières secondes)
function CinemaSaut.son(nom: string, volume: number, vitesse: number?, debut: number?): Sound?
	local modele = sons[nom]
	if not modele then
		return nil
	end
	local s = modele:Clone()
	s.Volume = volume
	s.PlaybackSpeed = vitesse or 1
	s.Parent = SoundService
	if debut then
		s.TimePosition = if debut >= 0 then debut else math.max(0, modele.TimeLength + debut)
	end
	s:Play()
	s.Ended:Once(function()
		s:Destroy()
	end)
	Debris:AddItem(s, 12)
	return s
end

-- Vent du vol : volume et hauteur suivent la vitesse (volume 0 : arrêté)
function CinemaSaut.vent(volume: number, vitesse: number)
	if volume <= 0.01 then
		vent:Stop()
		return
	end
	vent.Volume = volume
	vent.PlaybackSpeed = vitesse
	if not vent.IsPlaying then
		vent:Play()
	end
end

-- Monde ----------------------------------------------------------------------------------------------------------

-- Courants d'air autour de la caméra pendant le vol : des points qui restent sur place et filent quand elle passe
function CinemaSaut.courants(actifs: boolean)
	if not actifs then
		if supportCourants then
			supportCourants:Destroy()
		end
		supportCourants = nil
		return
	end
	if supportCourants then
		return
	end
	local s = piece(Vector3.new(30, 18, 30), CFrame.identity, BLANC)
	s.Transparency = 1
	s.Parent = rangement()
	local e = Instance.new("ParticleEmitter")
	e.Shape = Enum.ParticleEmitterShape.Box
	e.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	e.Rate = 140
	e.Lifetime = NumberRange.new(0.25, 0.45)
	e.Speed = NumberRange.new(0)
	e.Size = NumberSequence.new(0.12)
	e.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	e.LightEmission = 1
	e.Color = ColorSequence.new(BLANC)
	e.Parent = s
	supportCourants = s
end

-- Place les courants d'air devant la caméra (à chaque image du vol)
function CinemaSaut.majCourants(cam: CFrame)
	if supportCourants then
		supportCourants.CFrame = cam * CFrame.new(0, 0, -16)
	end
end

-- Onde de choc au sol : anneau qui s'élargit en s'effaçant
function CinemaSaut.onde(position: Vector3, diametre: number, duree: number, teinte: Color3?, transparence: number?)
	local o = piece(
		Vector3.new(0.2, 2, 2),
		CFrame.new(position) * CFrame.Angles(0, 0, math.pi / 2),
		teinte or BLANC,
		Enum.Material.Neon
	)
	o.Shape = Enum.PartType.Cylinder
	o.Transparency = transparence or 0.3
	o.Parent = rangement()
	tween(o, duree, { Size = Vector3.new(0.1, diametre, diametre), Transparency = 1 }, Enum.EasingStyle.Quart)
	Debris:AddItem(o, duree + 0.1)
end

-- Colonne d'air qui jaillit vers le haut au décollage
function CinemaSaut.colonne(position: Vector3, hauteur: number)
	local c = piece(Vector3.new(1, 3, 3), CFrame.new(position) * CFrame.Angles(0, 0, math.pi / 2), BLANC)
	c.Shape = Enum.PartType.Cylinder
	c.Transparency = 0.4
	c.Parent = rangement()
	tween(c, 0.45, {
		Size = Vector3.new(hauteur, 0.6, 0.6),
		CFrame = CFrame.new(position + HAUT * hauteur / 2) * CFrame.Angles(0, 0, math.pi / 2),
		Transparency = 1,
	}, Enum.EasingStyle.Quart)
	Debris:AddItem(c, 0.6)
end

-- Bouffée de poussière
function CinemaSaut.poussiere(position: Vector3, nombre: number, vitesse: number, teinte: Color3?)
	local s = piece(Vector3.one, CFrame.new(position), BLANC)
	s.Transparency = 1
	s.Parent = rangement()
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"
	e.Color = ColorSequence.new(teinte or BLANC)
	e.Transparency = NumberSequence.new(0.15, 1)
	e.Size = NumberSequence.new(2, 7)
	e.Lifetime = NumberRange.new(0.5, 1)
	e.Speed = NumberRange.new(vitesse * 0.6, vitesse)
	e.SpreadAngle = Vector2.new(80, 80)
	e.EmissionDirection = Enum.NormalId.Top
	e.Drag = 4
	e.Rate = 0
	e.Parent = s
	e:Emit(nombre)
	Debris:AddItem(s, 1.6)
end

-- Cubes projetés en gerbe depuis un point (physique locale), puis effacés
function CinemaSaut.eclats(position: Vector3, nombre: number, force: number, teinte: Color3, matiere: Enum.Material?)
	local d = rangement()
	for _ = 1, nombre do
		local cote = 0.4 + math.random() * 0.9
		-- pas vers l'avant-droite, où la caméra attend l'atterrissage (Camera.SAUT_RECEPTION)
		local angle = math.rad(90) + math.random() * math.rad(270)
		local horizontal = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local c = piece(
			Vector3.one * cote,
			CFrame.new(position + horizontal * (2.5 + math.random() * 1.5) + HAUT * 0.6) -- hors des pieds du joueur
				* CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6),
			if math.random() < 0.25 then OR else teinte,
			if math.random() < 0.25 then Enum.Material.Neon else matiere or Enum.Material.SmoothPlastic
		)
		c.Anchored = false
		c.CanCollide = true
		c.Parent = d
		c.AssemblyLinearVelocity = horizontal * force * (0.5 + math.random() * 0.7)
			+ HAUT * force * (0.6 + math.random() * 0.6)
		c.AssemblyAngularVelocity = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 20
		task.delay(1.2 + math.random() * 0.6, function()
			if c.Parent then
				tween(c, 0.5, { Transparency = 1, Size = Vector3.one * 0.05 })
			end
		end)
		Debris:AddItem(c, 2.5)
	end
end

-- Charge autour des pieds : anneau qui grossit, étincelles qui montent, cubes du sol qui lévitent.
-- Renvoie maj(a) (a de 0 à 1, à chaque image) et lacher() (projette tout au décollage).
function CinemaSaut.charge(pieds: Vector3, nombreCubes: number, teinteSol: Color3)
	local d = rangement()
	local anneau =
		piece(Vector3.new(0.15, 3, 3), CFrame.new(pieds + HAUT * 0.05) * CFrame.Angles(0, 0, math.pi / 2), OR)
	anneau.Shape = Enum.PartType.Cylinder
	anneau.Transparency = 0.7
	anneau.Parent = d
	local lumiere = Instance.new("PointLight")
	lumiere.Color = OR
	lumiere.Range = 14
	lumiere.Brightness = 0
	lumiere.Parent = anneau

	local etincelles = Instance.new("ParticleEmitter")
	etincelles.Color = ColorSequence.new(OR, BLANC)
	etincelles.LightEmission = 1
	etincelles.Size = NumberSequence.new(0.35, 0)
	etincelles.Lifetime = NumberRange.new(0.4, 0.8)
	etincelles.Speed = NumberRange.new(8, 18)
	etincelles.SpreadAngle = Vector2.new(20, 20)
	etincelles.EmissionDirection = Enum.NormalId.Right -- le cylindre est couché : sa droite est le haut
	etincelles.Shape = Enum.ParticleEmitterShape.Cylinder
	etincelles.Rate = 0
	etincelles.TimeScale = vitesseTemps
	etincelles.Parent = anneau
	table.insert(emetteursCharge, etincelles)

	local cubes = {}
	for i = 1, nombreCubes do
		-- sur les côtés et derrière : rien devant le joueur (+X), où la caméra finit la charge
		local angle = math.rad(55) + (i / nombreCubes) * math.rad(250) + math.random() * 0.2
		local rayon = 3 + math.random() * 3.5
		local cote = 0.35 + math.random() * 0.8
		local base = pieds + Vector3.new(math.cos(angle) * rayon, cote / 2, math.sin(angle) * rayon)
		local c = piece(
			Vector3.one * cote,
			CFrame.new(base),
			if i % 4 == 0 then OR else teinteSol,
			if i % 4 == 0 then Enum.Material.Neon else Enum.Material.SmoothPlastic
		)
		c.Parent = d
		table.insert(cubes, {
			piece = c,
			base = base,
			montee = 1.5 + math.random() * 3,
			phase = math.random() * 6,
			tourne = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 3,
			depart = math.random() * 0.4, -- les cubes ne décollent pas tous en même temps
		})
	end

	-- Fissures du sol, ouvertes au moment du cri
	local fissures = {}
	local fissuresOuvertes = false
	local function ouvrirFissures()
		fissuresOuvertes = true
		local sombre = teinteSol:Lerp(Color3.new(0, 0, 0), 0.65)
		for i = 1, 8 do
			local angle = (i / 8) * 2 * math.pi + math.random() * 0.4
			local dir = Vector3.new(math.cos(angle), 0, math.sin(angle))
			local longueur = 3.5 + math.random() * 3.5
			local f =
				piece(Vector3.new(0.25, 0.08, 0.1), CFrame.lookAt(pieds, pieds + dir), sombre, Enum.Material.Slate)
			f.Parent = d
			local fin = CFrame.lookAt(pieds + dir * (1 + longueur / 2) + HAUT * 0.03, pieds + dir * 10 + HAUT * 0.03)
			tween(f, 0.35, { Size = Vector3.new(0.18 + math.random() * 0.15, 0.08, longueur), CFrame = fin })
			table.insert(fissures, f)
		end
	end

	local dernierAnneau = 0
	local horloge = 0 -- temps des effets de la charge, qui ralentit avec CinemaSaut.vitesse
	local avant = os.clock()
	local poignee = {}
	-- a de 0 à 1 ; camera et cible : les cubes entre la caméra et le joueur s'effacent pour ne jamais le cacher
	function poignee.maj(a: number, camera: Vector3?, cible: Vector3?)
		local maintenant = os.clock()
		horloge += (maintenant - avant) * vitesseTemps
		avant = maintenant
		local t = horloge
		local pulse = 0.5 + 0.5 * math.sin(t * (8 + 14 * a))
		local diam = 3 + 6 * a + pulse * a
		anneau.Size = Vector3.new(0.15, diam, diam)
		anneau.Transparency = 0.75 - 0.5 * a - 0.15 * pulse * a
		lumiere.Brightness = 3 * a
		etincelles.Rate = 10 + 110 * a

		-- Anneaux d'énergie qui montent en tourbillon autour du joueur, de plus en plus serrés
		if t - dernierAnneau > 0.32 - 0.22 * a then
			dernierAnneau = t
			local d0 = 5.5 - 1.5 * a
			local r = piece(
				Vector3.new(0.1, d0, d0),
				CFrame.new(pieds + HAUT * 0.3) * CFrame.Angles(0, 0, math.pi / 2),
				if math.random() < 0.5 then OR else BLANC
			)
			r.Shape = Enum.PartType.Cylinder
			r.Transparency = 0.55 - 0.25 * a
			r.Parent = d
			tween(r, 0.6 / vitesseTemps, {
				Size = Vector3.new(0.05, 1.5, 1.5),
				CFrame = CFrame.new(pieds + HAUT * (5 + 3 * a)) * CFrame.Angles(0, 0, math.pi / 2),
				Transparency = 1,
			}, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
			Debris:AddItem(r, 0.65 / vitesseTemps)
		end

		-- Petits éclairs autour du corps, à partir du milieu de la charge
		if a > 0.45 and math.random() < 0.3 * a * vitesseTemps then
			local angle = math.random() * 2 * math.pi
			local centre = pieds
				+ Vector3.new(
					math.cos(angle) * (1.3 + math.random()),
					0.8 + math.random() * 3,
					math.sin(angle) * (1.3 + math.random())
				)
			local e = piece(
				Vector3.new(0.12, 0.12, 0.8 + math.random() * 1.8),
				CFrame.new(centre) * CFrame.Angles(math.random() * 6, math.random() * 6, 0),
				if math.random() < 0.6 then BLANC else OR
			)
			e.Parent = d
			Debris:AddItem(e, (0.05 + math.random() * 0.06) / vitesseTemps)
		end

		if a > 0.6 and not fissuresOuvertes then
			ouvrirFissures()
		end
		for _, c in cubes do
			local k = lisse((a - c.depart) / (1 - c.depart))
			local y = c.montee * k + math.sin(t * 3 + c.phase) * 0.25 * k
			local tremble = if a > 0.6 then (math.random() - 0.5) * 0.15 * a else 0
			local pos = c.base + Vector3.new(tremble, y, tremble)
			c.piece.CFrame = CFrame.new(pos) * CFrame.Angles(c.tourne.X * t * k, c.tourne.Y * t * k, c.tourne.Z * t * k)
			local cache = 0
			if camera and cible then
				local axe = cible - camera
				local long = axe.Magnitude
				local le = (pos - camera):Dot(axe) / math.max(long, 0.01) -- position le long du regard
				if le > 0 and le < long then
					local ecart = ((pos - camera) - axe.Unit * le).Magnitude
					cache = 1 - math.clamp((ecart - 1) / 2.5, 0, 1)
				end
			end
			c.piece.Transparency = 0.9 * cache
		end
	end
	function poignee.lacher()
		for _, f in fissures do
			task.delay(0.6, function()
				if f.Parent then
					tween(f, 0.8, { Transparency = 1 })
				end
			end)
			Debris:AddItem(f, 1.5)
		end
		etincelles.Rate = 0
		etincelles:Emit(60)
		tween(anneau, 0.35, { Size = Vector3.new(0.1, 22, 22), Transparency = 1 })
		tween(lumiere, 0.4, { Brightness = 0 })
		Debris:AddItem(anneau, 1.2)
		for _, c in cubes do
			local p = c.piece
			local dehors = (p.Position - pieds) * Vector3.new(1, 0, 1)
			dehors = if dehors.Magnitude > 0.01 then dehors.Unit else -Vector3.xAxis
			-- jamais vers l'avant (la caméra) : la composante +X est renvoyée vers l'arrière
			dehors = Vector3.new(-math.abs(dehors.X), 0, dehors.Z)
			p.Anchored = false
			p.AssemblyLinearVelocity = dehors * (25 + math.random() * 20) + HAUT * (20 + math.random() * 25)
			p.AssemblyAngularVelocity = c.tourne * 8
			task.delay(0.9 + math.random() * 0.5, function()
				if p.Parent then
					tween(p, 0.5, { Transparency = 1, Size = Vector3.one * 0.05 })
				end
			end)
			Debris:AddItem(p, 2)
		end
	end
	return poignee
end

-- Fin ------------------------------------------------------------------------------------------------------------

-- Retire tout : écran, effets, sons (aussi à la mort ou au changement de personnage)
function CinemaSaut.toutArreter()
	CinemaSaut.vitesse(1)
	intensiteLignes = 0
	trauma = 0
	numeroBanniere += 1
	gui.Enabled = false
	bandeHaut.Position = UDim2.fromScale(0, 0)
	bandeBas.Position = UDim2.fromScale(0, 1)
	flashCadre.BackgroundTransparency = 1
	compteur.Visible = false
	compteur.TextColor3 = OR
	compteur.TextSize = 44
	compteur.Position = UDim2.fromOffset(422, 70)
	sousTitre.Visible = false
	banniere.Visible = false
	numeroBoost += 1
	boostTexte.Visible = false
	consigne.Visible = false
	viseur.Visible = false
	for _, l in lignes do
		l.BackgroundTransparency = 1
	end
	vent:Stop()
	CinemaSaut.courants(false)
	if couleur then
		couleur:Destroy()
		couleur = nil
	end
	if flou then
		flou:Destroy()
		flou = nil
	end
	if dossier then
		-- les cubes encore en l'air finissent leur chute seuls (Debris) : on ne vide que ce qui est ancré
		for _, p in dossier:GetChildren() do
			if p:IsA("BasePart") and p.Anchored and p.Transparency < 1 then
				p:Destroy()
			end
		end
	end
end

function CinemaSaut.demarrer()
	construire()
	local aCharger = {}
	for _, nom in { "SautCharge", "SautImpulsion", "SautSouffle", "VolPassage" } do
		local s = Instance.new("Sound")
		s.Name = "Son" .. nom
		s.SoundId = Sons[nom]
		sons[nom] = s
		table.insert(aCharger, s)
	end
	vent = Instance.new("Sound")
	vent.Name = "SonVolVent"
	vent.SoundId = Sons.VolVent
	vent.Looped = true
	vent.Parent = SoundService
	table.insert(aCharger, vent)
	task.spawn(function()
		ContentProvider:PreloadAsync(aCharger)
	end)

	RunService.RenderStepped:Connect(function(dt)
		if trauma > 0 then
			trauma = math.max(0, trauma - dt * 1.6)
		end
		if gui.Enabled then
			majLignes()
		end
	end)
end

return CinemaSaut
