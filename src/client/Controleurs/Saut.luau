-- Saut (joueur, T-303 ; cinématique refaite le 2026-12-04). En passant la limite du spawn (Part AireSaut), le joueur
-- entre en mode saut : la caméra glisse derrière lui et respire, la jauge apparaît (JaugeSaut, effet fictif).
-- Au clic, une cinématique en plusieurs plans (habillage : CinemaSaut) :
--   1. Charge (H-044) : un petit rebond, un bond, puis le joueur s'écrase en flexion et le sol casse sous lui
--      (EffetsSaut, PoseCharge) ; la caméra descend au ras du sol en tournant, puis s'approche (Config/Camera.SAUT_RAIL).
--   2. Décollage : image figée un instant, le sol le catapulte ; lancement au ralenti, vu du dessus avec le cratère, puis
--      la caméra bascule dans son dos. Pris sur la durée du vol, qui ne change pas.
--   3. Vol (anneaux, D-40) : la caméra suit derrière le joueur. Des anneaux
--      sont sur sa trajectoire : il suit le pointeur (souris, doigt, manette) pour passer dedans ; chacun l'allonge un
--      peu et le relance (sursaut, vrille, éclat de l'anneau, « BOOST ! », flash, coup de champ). Après le dernier, la
--      caméra file devant lui et l'attend au point d'arrivée. Lignes de vitesse, vent, compteur, bannière de zone.
--   4. Atterrissage : image figée, impact (cubes du sol, ondes, poussière), distance finale et sous-zone, caméra
--      qui tourne autour du joueur. Puis fondu au noir et retour devant la ligne de départ (RetourSpawn).
-- Le vol est une trajectoire calculée, de même durée que celle du serveur (allongée du même temps à chaque anneau) :
-- le personnage (possédé par le joueur, donc vu de tous, vrilles comprises) est placé à chaque image.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local GuideConfig = require(Config:WaitForChild("Guide"))
local SautConfig = require(Config:WaitForChild("Saut"))
local CameraConfig = require(Config:WaitForChild("Camera"))
local Atterrissage = require(Config:WaitForChild("Atterrissage"))
local Index = require(Config:WaitForChild("Index"))
local Textes = require(Config:WaitForChild("Textes"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Map = require(Shared:WaitForChild("Util"):WaitForChild("Map"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Jauge = require(script.Parent.JaugeSaut)
local Cinema = require(script.Parent.CinemaSaut)
local PoseCharge = require(script.Parent.PoseCharge)
local Revelation = require(script.Parent.Revelation)
local SautAuto = require(script.Parent.SautAuto)
local Passes = require(Config:WaitForChild("Passes"))
local AnneauxSaut = require(script.Parent.Parent:WaitForChild("AnneauxSaut"))
local EffetsSaut = require(script.Parent.Parent:WaitForChild("EffetsSaut"))
local PoseVol = require(script.Parent.Parent:WaitForChild("PoseVol"))
local Style = require(script.Parent.Parent:WaitForChild("Style"))

local player = Players.LocalPlayer

-- Pendant le saut, seuls les écrans du saut restent : les autres écrans du joueur et l'interface de Roblox (chat, liste
-- des joueurs…) sont masqués, puis rendus tels qu'ils étaient
local ECRANS_DU_SAUT = {
	HudSaut = true,
	CinemaSaut = true,
	FonduSaut = true,
	EcranRevelation = true,
	SautAuto = true,
	Notifications = true,
	SautChanceux = true, -- l'offre × 10 pendant la jauge (son badge se cache seul, voir SautChanceux)
}
local masques: { ScreenGui } = {}
local interfaceRoblox: { [Enum.CoreGuiType]: boolean }? = nil

local function interface(visible: boolean)
	if not visible then
		for _, g in player:WaitForChild("PlayerGui"):GetChildren() do
			if g:IsA("ScreenGui") and g.Enabled and not ECRANS_DU_SAUT[g.Name] then
				g.Enabled = false
				table.insert(masques, g)
			end
		end
		if not interfaceRoblox then
			local avant = {}
			for _, t in Enum.CoreGuiType:GetEnumItems() do
				if t ~= Enum.CoreGuiType.All then
					avant[t] = StarterGui:GetCoreGuiEnabled(t)
				end
			end
			interfaceRoblox = avant
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
		end
		return
	end
	for _, g in masques do
		if g.Parent then
			g.Enabled = true
		end
	end
	table.clear(masques)
	if interfaceRoblox then
		for t, v in interfaceRoblox do
			StarterGui:SetCoreGuiEnabled(t, v)
		end
		interfaceRoblox = nil
	end
end

local HAUT = Vector3.yAxis
local AVANT = Vector3.xAxis -- le couloir part vers +X
local OR = Color3.fromRGB(255, 205, 80)

local ENTREE_CAMERA = 0.5 -- s pour que la caméra glisse derrière le joueur en entrant sur l'aire

local Saut = {}

type SousZone = { debut: number, fin: number, zone: number, sous: number, couleur: Color3, biome: string? }

local etat: string? = nil -- nil, "jauge", "elan", "vol", "retour"
local prochainAuto = 0 -- saut automatique : heure (os.clock) où remettre le joueur sur l'aire
local attenteEntree = 0 -- saut automatique : pas d'entrée en mode saut avant cette heure
local reponse: {
	arrivee: Vector3?,
	distance: number?,
	anneaux: { SautConfig.Anneau },
	arrivees: { Vector3 }, -- [n + 1] = arrivée après n anneaux, bornée au bout de la map par le serveur
	capture: Revelation.Capture?,
	captureRecue: boolean,
}? =
	nil
local pistes = {} -- [nom] = AnimationTrack du personnage actuel
local fondu: Frame
-- Pointeur du vol : dernier appareil utilisé, dernier doigt posé (pixels, inset compris), manche gauche de la manette
local dernierPointeur = if UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	then "tactile"
	else "souris"
local pointeurTactile: Vector2? = nil
local manette = Vector2.zero

local function lisse(a: number): number
	a = math.clamp(a, 0, 1)
	return a * a * (3 - 2 * a)
end

-- Décalage de caméra qui tourne autour du joueur de o0 à o1 (angle, rayon et hauteur interpolés)
local function orbite(o0: Vector3, o1: Vector3, a: number): Vector3
	local function lerp(x, y)
		return x + (y - x) * a
	end
	local angle = lerp(math.atan2(o0.Z, o0.X), math.atan2(o1.Z, o1.X))
	local rayon = lerp(Vector3.new(o0.X, 0, o0.Z).Magnitude, Vector3.new(o1.X, 0, o1.Z).Magnitude)
	return Vector3.new(math.cos(angle) * rayon, lerp(o0.Y, o1.Y), math.sin(angle) * rayon)
end

-- Une seule fonction de caméra à la fois, sous le nom « Saut »
local function lier(fn: (number) -> ())
	RunService:UnbindFromRenderStep("Saut")
	RunService:BindToRenderStep("Saut", Enum.RenderPriority.Camera.Value + 1, fn)
end

local function personnage(): (Model?, Humanoid?, BasePart?)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if hum and hrp and hum.Health > 0 then
		return char, hum, hrp
	end
	return nil, nil, nil
end

local function piste(hum: Humanoid, nom: string, id: string, boucle: boolean): AnimationTrack?
	if pistes[nom] then
		return pistes[nom]
	end
	local animator = hum:FindFirstChildOfClass("Animator")
	if not animator then
		return nil
	end
	local anim = Instance.new("Animation")
	anim.AnimationId = id
	local p = animator:LoadAnimation(anim)
	p.Looped = boucle
	p.Priority = Enum.AnimationPriority.Action
	pistes[nom] = p
	return p
end

-- Animations par défaut (script Animate) coupées pendant le saut, pour que nos poses et pistes ne se mélangent pas
local function animationsParDefaut(char: Model, actives: boolean)
	local animate = char:FindFirstChild("Animate")
	if animate and animate:IsA("LocalScript") then
		animate.Enabled = actives
	end
	if not actives then
		local hum = char:FindFirstChildOfClass("Humanoid")
		local animator = hum and hum:FindFirstChildOfClass("Animator")
		if animator then
			for _, p in animator:GetPlayingAnimationTracks() do
				p:Stop(0.15)
			end
		end
	end
end

-- Sous-zones chargées, rangées le long du couloir (pour la bannière, le compteur et la couleur du sol)
local function sousZones(): { SousZone }
	local liste = {}
	for _, sz in Map.tous("SousZone") do
		local zone, sous = sz:GetAttribute("Zone"), sz:GetAttribute("SousZone")
		if sz:IsA("BasePart") and type(zone) == "number" and type(sous) == "number" then
			local dossier = sz:FindFirstAncestor("Zone" .. zone)
			table.insert(liste, {
				debut = sz.Position.X - sz.Size.X / 2,
				fin = sz.Position.X + sz.Size.X / 2,
				zone = zone,
				sous = sous,
				couleur = sz.Color,
				biome = if dossier then dossier:GetAttribute("Biome") :: string? else nil,
			})
		end
	end
	table.sort(liste, function(a, b)
		return a.debut < b.debut
	end)
	return liste
end

local function sousZoneEn(liste: { SousZone }, x: number): SousZone?
	for _, sz in liste do
		if x >= sz.debut and x < sz.fin then
			return sz
		end
	end
	return nil
end

local function infoZone(zone: number): (string, Color3)
	local z = Index.ZONES[zone]
	if z then
		return z.nom, Color3.fromHex(z.couleur)
	end
	return tostring(zone), OR
end

-- Chute et pantin interdits du décollage au retour au spawn (H-041) : posé debout mais encore en rotation, le joueur
-- tombait par terre à l'atterrissage
local function chutes(hum: Humanoid, permises: boolean)
	hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, permises)
	hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, permises)
end

-- Remet tout comme avant le mode saut (aussi à la mort ou au changement de personnage)
local function reinitialiser()
	RunService:UnbindFromRenderStep("Saut")
	Revelation.arreter()
	PoseVol.arreter()
	if player.Character then
		PoseCharge.remettre(player.Character)
	end
	for _, p in pistes do
		p:Stop(0.2)
	end
	table.clear(pistes)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if char then
		animationsParDefaut(char, true)
		local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
		if hrp then
			hrp.Anchored = false
		end
	end
	if hum then
		chutes(hum, true)
	end
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Custom
	cam.CameraSubject = hum
	cam.FieldOfView = CameraConfig.FOV_BASE
	Cinema.toutArreter()
	AnneauxSaut.toutArreter()
	EffetsSaut.ranger()
	UserInputService.MouseIconEnabled = true
	Jauge.cacher()
	interface(true)
	reponse = nil
	etat = nil
end

local function terminer()
	etat = "retour"
	TweenService:Create(fondu, TweenInfo.new(SautConfig.FONDU), { BackgroundTransparency = 0 }):Play()
	task.wait(SautConfig.FONDU)
	local char, hum, hrp = personnage()
	local retour = Map.pointRetour()
	if char and hum and hrp and retour then
		local p = retour + HAUT * (hum.HipHeight + hrp.Size.Y / 2)
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		char:PivotTo(CFrame.lookAt(p, p + AVANT))
	end
	reinitialiser()
	prochainAuto = os.clock() + Passes.AUTO_DELAI
	TweenService:Create(fondu, TweenInfo.new(SautConfig.FONDU), { BackgroundTransparency = 1 }):Play()
end

-- Atterrissage : impact, résultat, caméra qui tourne autour du joueur, puis retour
local function atterrir(char: Model, hum: Humanoid, hrp: BasePart, arrivee: Vector3, distance: number, fin: Vector3)
	local cam = workspace.CurrentCamera
	hrp.CFrame = CFrame.lookAt(fin, fin + AVANT)
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero -- la vrille du vol continuait après l'arrêt (H-041)
	hum:ChangeState(Enum.HumanoidStateType.Landed)
	-- Réception posée par le code (PoseVol) et tenue jusqu'au retour, par-dessus les animations par défaut, que les autres
	-- voient. (L'ancienne animation de réception faisait un petit saut.)
	if pistes.vol then
		pistes.vol:Stop(0.05)
	end
	animationsParDefaut(char, true)
	PoseVol.arreter()
	PoseVol.atterrir(char, 0)

	local liste = sousZones()
	local sz = sousZoneEn(liste, arrivee.X)
	local sol = if sz then sz.couleur else Color3.fromRGB(120, 200, 90)
	local echelle = math.clamp(0.8 + distance / 400, 0.8, 2.2)
	-- Matière et particules du biome (H-057 ; le son vient du service Saut) ; sans biome connu, cubes de la couleur de la sous-zone
	local puissance = math.min(1, echelle / 1.6)
	local cubes = math.round(SautConfig.CUBES_IMPACT * puissance)
	local biome = if sz then sz.biome else nil
	local matiere = if biome then Atterrissage.BIOMES[biome] else nil
	if matiere then
		Cinema.eclats(arrivee, cubes, 20 * echelle, matiere.couleurs, matiere.matiere, Atterrissage.BRILLANTS)
		Cinema.gerbe(arrivee + HAUT * 0.5, matiere.particules, matiere.couleurs, puissance)
	else
		Cinema.eclats(arrivee, cubes, 20 * echelle, sol)
	end
	Cinema.onde(arrivee + HAUT * 0.2, 26 * echelle, 0.7)
	task.delay(0.07, function()
		Cinema.onde(arrivee + HAUT * 0.3, 44 * echelle, 1, OR, 0.55)
	end)
	for _, cote in { Vector3.new(-5, 0, 0), Vector3.new(-3, 0, -5), Vector3.new(-3, 0, 5) } do -- pas devant le joueur
		Cinema.poussiere(arrivee + cote, 9, 16, sol:Lerp(Color3.new(1, 1, 1), 0.5))
	end
	Cinema.sortirBanniere(0.15)
	Cinema.flash(0.55, 0.35)
	Cinema.flou(10, 0.3)
	Cinema.secousse(1)
	Cinema.son("SautImpulsion", 1.4, 0.85)
	Cinema.vent(0, 1)
	Cinema.lignes(0)
	Cinema.courants(false)
	Cinema.couleurs(0.2, 0.08, 0, 0.6)
	local sous: string? = nil
	local teinte: Color3? = nil
	if sz then
		local nom, c = infoZone(sz.zone)
		sous, teinte = string.format(Textes.SAUT_SOUS_ZONE, nom, sz.sous), c
	end
	Cinema.resultat(Nombres.distance(distance), sous, teinte)
	TweenService:Create(cam, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {
		FieldOfView = CameraConfig.SAUT_FOV_ATTERRISSAGE,
	}):Play()

	-- Image figée un instant, puis la caméra tourne lentement autour du joueur
	local camImpact = cam.CFrame
	local o0 = camImpact.Position - fin
	local debut = os.clock()
	lier(function()
		local t = os.clock() - debut
		if t < SautConfig.ARRET_IMPACT then
			cam.CFrame = camImpact * Cinema.secousseCF()
			return
		end
		PoseVol.atterrir(char, t - SautConfig.ARRET_IMPACT)
		local a = lisse((t - SautConfig.ARRET_IMPACT) / SautConfig.ATTENTE_ATTERRISSAGE)
		local o = orbite(o0, CameraConfig.SAUT_ORBITE_FIN, a)
		cam.CFrame = CFrame.lookAt(fin + o, fin + HAUT * 0.8) * Cinema.secousseCF()
	end)
	task.wait(SautConfig.ATTENTE_ATTERRISSAGE)
	-- L'animal est tiré par le serveur à l'atterrissage (T-304, sur la distance finale) : on l'attend au besoin
	local limite = os.clock() + SautConfig.ATTENTE_CAPTURE
	while etat == "vol" and reponse and not reponse.captureRecue and os.clock() < limite do
		task.wait()
	end
	if etat ~= "vol" or player.Character ~= char then
		return
	end
	-- Révélation de l'animal attrapé (T-404)
	local capture = reponse and reponse.capture
	if capture then
		RunService:UnbindFromRenderStep("Saut")
		Cinema.cacherResultat()
		Revelation.jouer(capture, char)
		if etat ~= "vol" or player.Character ~= char then
			return
		end
	end
	terminer()
end

-- Hauteur de bosse à donner à un arc qui part d'ici et descend de « chute » studs jusqu'à l'arrivée, pour que le joueur
-- remonte d'abord de « gain » studs (sursaut après un anneau)
local function bosse(chute: number, gain: number): number
	local b = 8 * chute + 16 * gain
	return (b + math.sqrt(math.max(256 * gain * (gain + chute), 0))) / 32
end

-- Position du pointeur à l'écran (pixels, inset compris) : souris, dernier doigt posé, ou manche gauche de la manette
local function pointeurEcran(): Vector2
	local taille = workspace.CurrentCamera.ViewportSize
	if dernierPointeur == "tactile" then
		return pointeurTactile or taille / 2
	elseif dernierPointeur == "manette" then
		return taille / 2 + Vector2.new(manette.X, -manette.Y) * taille * 0.42
	end
	return UserInputService:GetMouseLocation()
end

type AnneauVol = {
	n: number, -- numéro de l'anneau (celui du serveur)
	x: number,
	dz: number, -- écart de côté et en hauteur par rapport à l'arc
	dy: number,
	etat: string, -- "devant", "pris", "rate"
	couleur: Color3,
	objet: AnneauxSaut.Anneau,
}

local ANNEAU_CACHE = 400 -- studs au-dessus de leur place : les anneaux attendent là, hors de vue, la fin du lancement

local function voler(
	char: Model,
	hum: Humanoid,
	hrp: BasePart,
	arrivee: Vector3,
	distance: number,
	disposition: { SautConfig.Anneau },
	arrivees: { Vector3 },
	pieds: Vector3,
	hauteurCorps: number -- échelle du plan de caméra (1 : avatar ordinaire)
)
	local appel = piste(hum, "appel", SautConfig.ANIM_APPEL, false)
	local vol = piste(hum, "vol", SautConfig.ANIM_VOL, true)
	if appel then
		appel:Play(0.05) -- vue des autres ; chez le joueur, PoseCharge puis PoseVol posent le corps par-dessus
	end

	-- Décollage
	EffetsSaut.maj(SautConfig.dureeCharge())
	local solDepart = EffetsSaut.sousLesPieds(SautConfig.dureeCharge() - 0.001)
	Cinema.flash(0.35, 0.25)
	Cinema.flou(12, 0.25)
	Cinema.secousse(0.9)
	Cinema.son("SautImpulsion", 1.2)
	Cinema.son("SautSouffle", 1)
	Cinema.couleurs(0.3, 0.12, 0, 0.3)
	Cinema.courants(true)
	hrp.Anchored = false -- état Physics : les touches ne déplacent plus le joueur
	chutes(hum, false)
	hum:ChangeState(Enum.HumanoidStateType.Physics)

	local depart = hrp.Position
	local hanches = HAUT * (hum.HipHeight + hrp.Size.Y / 2)
	local z0 = depart.Z
	-- Lancement : le joueur monte de lancementHaut et avance un peu, au ralenti, pendant dureeLancement ; l'arc part de là
	local dureeVol = SautConfig.dureeVol(distance)
	local dureeLancement = SautConfig.dureeLancement(dureeVol)
	local finRalenti = SautConfig.tempsLancement(dureeLancement, dureeLancement)
	local hauteurArc = SautConfig.hauteurVol(distance)
	local lancementHaut = math.clamp(hauteurArc * 0.55, 8, 16)
	local lancementAvance = math.min(SautConfig.LANCEMENT_AVANCE, (arrivee.X - depart.X) * 0.15)
	local finLancement = depart + Vector3.new(lancementAvance, lancementHaut, 0)
	local arriveeHaute = arrivee + hanches
	-- L'arc garde le sommet qu'il aurait en partant du sol
	local chuteSol = depart.Y - arriveeHaute.Y
	local sSommet = math.clamp(0.5 - chuteSol / (8 * hauteurArc), 0, 1)
	local sommet = 4 * hauteurArc * sSommet * (1 - sSommet) - chuteSol * sSommet
	-- Arc en cours : de a à b en T secondes à partir de t0 (temps déformé, Saut.trajetVol), bosse h au-dessus de la
	-- ligne droite. Chaque anneau traversé fait repartir l'arc d'ici vers une arrivée plus loin, avec un sursaut.
	local arc = {
		t0 = dureeLancement,
		T = dureeVol - dureeLancement,
		a = finLancement,
		b = arriveeHaute,
		h = bosse(finLancement.Y - arriveeHaute.Y, math.max(sommet - lancementHaut, 3)),
		reprise = SautConfig.LANCEMENT_REPRISE, -- s pour repartir du ralenti (0 après un anneau)
	}
	local function surArc(t: number): (Vector3, number)
		if t < dureeLancement then
			local q = SautConfig.tempsLancement(t, dureeLancement)
			local monte = (1 - math.exp(-2.5 * q)) / (1 - math.exp(-2.5 * finRalenti))
			return depart + Vector3.new(lancementAvance * q / finRalenti, lancementHaut * monte, 0), 0
		end
		local passe = math.max(t - arc.t0, 0)
		local r = math.min(arc.reprise, arc.T * 0.5)
		passe = if passe < r then passe * passe / (2 * r) else passe - r / 2
		local u = math.clamp(passe / (arc.T - r / 2), 0, 1)
		local s = SautConfig.trajetVol(u)
		return arc.a:Lerp(arc.b, s) + HAUT * (4 * arc.h * s * (1 - s)), u
	end
	local function hauteurEn(x: number): number
		local s = math.clamp((x - arc.a.X) / math.max(arc.b.X - arc.a.X, 1), 0, 1)
		return arc.a.Y + (arc.b.Y - arc.a.Y) * s + 4 * arc.h * s * (1 - s)
	end
	-- Hauteur des hanches posées au sol, à peu près (les zones descendent par marches de 2 studs)
	local function solEn(x: number): number
		local s = math.clamp((x - depart.X) / math.max(arc.b.X - depart.X, 1), 0, 1)
		return depart.Y + (arc.b.Y - depart.Y) * s
	end
	-- Arrivée après n anneaux : calculée par le serveur, qui a toute la map (chez le joueur, le streaming a pu décharger
	-- l'aire de saut ou les dernières sous-zones, et l'arrivée ne serait plus bornée au bout de la map)
	local function arriveeApres(n: number): Vector3
		return arrivees[n + 1] or arrivees[#arrivees] or arrivee
	end

	-- Anneaux, placés sur l'arc de base ; leur hauteur suit l'arc quand il change
	local ecartCote, ecartHaut = SautConfig.ecartCote(distance), SautConfig.ecartHaut(distance)
	local rayon = SautConfig.rayonAnneau(distance)
	local function centreDe(an: AnneauVol): Vector3
		local y = math.max(hauteurEn(an.x) + an.dy, solEn(an.x) - hanches.Y + rayon + 0.5)
		return Vector3.new(an.x, y, z0 + an.dz)
	end
	local anneaux: { AnneauVol } = {}
	for i, d in disposition do
		local couleur = Color3.fromHex(SautConfig.ANNEAU_COULEURS[(i - 1) % #SautConfig.ANNEAU_COULEURS + 1])
		local an = {
			n = i,
			x = depart.X + d.f * (arc.b.X - depart.X),
			dz = d.cote * ecartCote * SautConfig.ANNEAU_ECART,
			dy = d.haut * ecartHaut * SautConfig.ANNEAU_ECART,
			etat = "devant",
			couleur = couleur,
		} :: any
		an.objet = AnneauxSaut.nouveau(centreDe(an) + HAUT * ANNEAU_CACHE, rayon, couleur)
		table.insert(anneaux, an)
	end

	local ecart = Vector2.zero -- écart du joueur autour de l'arc : X = de côté (Z du monde), Y = en hauteur
	local pris, serie = 0, 0
	local dCourante, arriveeCourante = distance, arrivee
	local tBoost = -math.huge
	local pPrec: Vector3? = nil
	local dirCorps = AVANT
	local placeCorps: CFrame? = nil -- place du joueur à cette image
	local passage = false
	local consigneOtee = false
	local repere = CFrame.lookAlong(pieds, AVANT)
	local relais = 0.35 + 0.25 * math.clamp((dureeVol - 2) / 2, 0, 1) -- s pour passer du plan du décollage à la poursuite
	local ralentiVu, sorti = false, false

	local function remettreCouleurs()
		task.delay(0.35, function()
			if etat == "vol" then
				Cinema.couleurs(0.3, 0.12, 0, 0.6)
			end
		end)
	end

	-- Anneau traversé : l'arc repart d'ici vers l'arrivée allongée, avec un sursaut et ANNEAU_TEMPS de vol en plus (le
	-- serveur fait le même compte) ; le boost se voit bien plus qu'il ne compte
	local function traverser(an: AnneauVol, t: number)
		an.etat = "pris"
		pris += 1
		serie += 1
		Remotes.AnneauSaut:FireServer(an.n)
		AnneauxSaut.traverser(an.objet, serie)
		dCourante = SautConfig.distanceAvecAnneaux(distance, pris)
		arriveeCourante = arriveeApres(pris)
		local ici = surArc(t)
		local cible = arriveeCourante + hanches
		local gain = math.clamp(
			distance * SautConfig.ANNEAU_SURSAUT,
			SautConfig.ANNEAU_SURSAUT_MIN,
			SautConfig.ANNEAU_SURSAUT_MAX
		)
		-- Sous le plafond : sans lui, les sursauts s'additionnent et le joueur passe au-dessus des murs
		gain = math.min(gain, math.max(SautConfig.VOL_PLAFOND - (ici.Y - solEn(ici.X)), 0))
		arc = {
			t0 = t,
			T = arc.t0 + arc.T - t + SautConfig.ANNEAU_TEMPS,
			a = ici,
			b = cible,
			h = bosse(ici.Y - cible.Y, gain),
			reprise = 0,
		}
		tBoost = t
		PoseVol.anneau(serie, pris == #anneaux)
		local titre = if pris == #anneaux
			then SautConfig.TEXTE_TOUS
			elseif serie > 1 then string.format(SautConfig.TEXTE_COMBO, serie)
			else SautConfig.TEXTE_BOOST
		Cinema.boost(titre, an.couleur, serie)
		Cinema.flash(0.25, 0.25, an.couleur)
		Cinema.flou(12, 0.3)
		Cinema.secousse(0.45)
		Cinema.couleurs(0.35, 0.15, 0.03, 0.12)
		remettreCouleurs()
		-- Rafale : souffle de plus en plus aigu dans une série, passage d'air et coup sourd
		Cinema.son("SautSouffle", 1, 1 + 0.1 * (serie - 1))
		Cinema.son("VolPassage", 0.7, 1.2)
		Cinema.son("SautImpulsion", 0.5, 1.3)
		Cinema.battement()
		AnneauxSaut.bouffee(hrp.Position, 10, 18, 1.4)
	end

	local function rater(an: AnneauVol)
		an.etat = "rate"
		serie = 0
		PoseVol.rater()
		AnneauxSaut.rater(an.objet)
		Cinema.son("VolPassage", 0.35, 0.7)
	end

	local liste = sousZones()
	local zoneVue, sousVue = 0, 0
	do -- la zone de départ ne s'annonce pas
		local sz = sousZoneEn(liste, depart.X)
		if sz then
			zoneVue, sousVue = sz.zone, sz.sous
		end
	end
	local debut = os.clock()
	local cam = workspace.CurrentCamera
	local k = SautConfig.VOL_RALENTI
	local rec = CameraConfig.SAUT_RECEPTION
	local chasse = CameraConfig.SAUT_CHASSE
	local suivi = CameraConfig.SAUT_CHASSE_SUIVI
	Cinema.compteur(Nombres.distance(0))
	-- Premiers sauts (guide, H-042) : la consigne dit à quoi servent les anneaux et reste jusqu'au premier traversé
	local etapeGuide = player:GetAttribute("EtapeGuide")
	local debutant = type(etapeGuide) == "number" and etapeGuide <= GuideConfig.ANNEAUX_JUSQUA
	local function montrerConsigne()
		if #anneaux > 0 then
			local tactile = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
			if debutant then
				Cinema.consigne(
					if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
						then Textes.GUIDE_ANNEAUX_MANETTE
						elseif tactile then Textes.GUIDE_ANNEAUX_TACTILE
						else Textes.GUIDE_ANNEAUX
				)
			else
				Cinema.consigne(if tactile then SautConfig.TEXTE_VISER_TACTILE else SautConfig.TEXTE_VISER)
			end
		end
	end
	UserInputService.MouseIconEnabled = false -- le viseur le remplace

	lier(function(dt)
		local t = os.clock() - debut
		local base, u = surArc(t)
		local finArc = arc.t0 + arc.T
		local devant: AnneauVol? = nil
		for _, an in anneaux do
			if an.etat == "devant" then
				devant = an
				break
			end
		end

		-- Décollage : sol, pose et sons au temps ralenti
		local lance = t < dureeLancement
		local q, vitesseTemps = SautConfig.tempsLancement(t, dureeLancement)
		EffetsSaut.maj(SautConfig.dureeCharge() + q)
		if vitesseTemps < 1 and not ralentiVu then
			ralentiVu = true
			EffetsSaut.vitesse(vitesseTemps)
			Cinema.son("SautSouffle", 0.6, 0.35)
		elseif not lance and not sorti then
			sorti = true
			EffetsSaut.vitesse(1)
			PoseVol.commencer(char)
			Cinema.son("VolPassage", 0.9, 1.1)
			Cinema.son("SautSouffle", 0.8, 1.2)
			Cinema.flou(10, 0.3)
			Cinema.secousse(0.4)
			if vol then
				vol:Play(0.1)
			end
			for _, an in anneaux do -- les anneaux entrent en scène avec la vue de dos
				an.objet.centre = centreDe(an)
			end
			montrerConsigne()
		end
		if lance then
			PoseCharge.lancement(char, q, solDepart)
		end

		-- Caméra : plan du décollage (A, Config/Camera.SAUT_RAIL) ; puis derrière l'arc, pour voir les
		-- anneaux arriver (poursuite), reculant d'un coup à chaque anneau ; après le dernier, elle file devant et
		-- attend le joueur à l'arrivée (C)
		local depuisBoost = t - tBoost
		local boostF = math.exp(-depuisBoost * 2.5)
		local joueur = base + Vector3.new(0, ecart.Y, ecart.X)
		local recul = 1 + CameraConfig.SAUT_CHASSE_RECUL * math.exp(-depuisBoost * 3)
		local decal = Vector3.new(0, ecart.Y, ecart.X)
		local posChasse = base + decal * suivi + Vector3.new(chasse.X * recul, chasse.Y, chasse.Z)
		local regardChasse = base + decal * (2 * suivi) + CameraConfig.SAUT_CHASSE_VISEE
		local depuisSortie = t - dureeLancement
		local wA = 1 - lisse(depuisSortie / relais)
		local impulsion = if lance then 0 else math.exp(-depuisSortie * 5)
		local posA, regardA, champA, roulisA = Vector3.zero, Vector3.zero, 0, 0
		if wA > 0 then
			local tRail = SautConfig.dureeCharge()
				+ (
					if lance
						then t * SautConfig.LANCEMENT_DUREE / dureeLancement
						else SautConfig.LANCEMENT_DUREE + depuisSortie
				)
			local p0, r0, suitP, suitR, champ, roulis = EffetsSaut.rail(tRail)
			local corps = repere:PointToObjectSpace(joueur - hanches) + Vector3.new(0, solDepart * math.exp(-9 * q), 0)
			posA = repere * (p0 * hauteurCorps + corps * suitP)
			regardA = repere * (r0 * hauteurCorps + corps * suitR)
			champA, roulisA = champ, math.rad(roulis)
		end
		local wC = if devant then 0 else lisse((t - (finArc - 1.1)) / 0.8)
		local posC = Vector3.new(
			math.min(joueur.X + rec.X, arc.b.X + rec.X * 0.5),
			arc.b.Y + rec.Y + (joueur.Y - arc.b.Y) * 0.35,
			arc.b.Z + rec.Z
		)
		local pos = posChasse:Lerp(posA, wA):Lerp(posC, wC)
		local regard = regardChasse:Lerp(regardA, wA):Lerp(joueur + HAUT * 0.5, wC)
		local auSommet = math.sin(math.pi * u) ^ 6
		local champVol = CameraConfig.SAUT_FOV_VOL
			+ (CameraConfig.SAUT_FOV_SOMMET - CameraConfig.SAUT_FOV_VOL) * auSommet * (1 - boostF)
			+ 8 * wC
			+ (CameraConfig.SAUT_FOV_IMPULSION - CameraConfig.SAUT_FOV_VOL) * impulsion
			+ CameraConfig.SAUT_FOV_BOOST * math.exp(-depuisBoost * 4)
		cam.FieldOfView = champVol + (champA - champVol) * wA

		-- Le joueur rejoint le point visé par le pointeur, dans le plan du couloir où il se trouve
		local cible = Vector2.zero
		if devant and not lance then
			if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
				UserInputService.MouseBehavior = Enum.MouseBehavior.Default -- verrou de la souris (shift lock) levé
			end
			local ecran = pointeurEcran()
			Cinema.viseur(ecran, devant.couleur)
			cam.CFrame = CFrame.lookAt(pos, regard)
			local r = cam:ViewportPointToRay(ecran.X, ecran.Y)
			if r.Direction.X > 0.05 then
				local touche = r.Origin + r.Direction * ((base.X - r.Origin.X) / r.Direction.X)
				cible = Vector2.new(touche.Z - z0, touche.Y - base.Y)
			else
				cible = ecart -- la caméra ne regarde pas encore vers l'avant
			end
		else
			Cinema.viseur(nil)
		end
		local bas = math.min(math.max(-ecartHaut, solEn(base.X) + 0.5 - base.Y), ecartHaut)
		cible = Vector2.new(math.clamp(cible.X, -ecartCote, ecartCote), math.clamp(cible.Y, bas, ecartHaut))
		local ecartAvant = ecart
		ecart = ecart:Lerp(cible, 1 - math.exp(-dt * SautConfig.DIRECTION_SOUPLESSE))
		local vitEcart = (ecart - ecartAvant) / math.max(dt, 1e-3)
		local p = base + Vector3.new(0, ecart.Y, ecart.X)

		local roulis = math.clamp(vitEcart.X * 0.004, -0.1, 0.1) * (1 - wC) * (1 - wA)
		local cadre = CFrame.lookAt(pos, regard) * CFrame.Angles(0, 0, roulisA * wA - roulis)
		cam.CFrame = cadre * Cinema.secousseCF()
		Cinema.majCourants(cadre)

		-- Anneaux : ils suivent l'arc, le prochain brille ; passage de leur plan : dedans, il est traversé, sinon raté
		for _, an in anneaux do
			if an.etat == "devant" then
				if not lance then
					AnneauxSaut.maj(an.objet, centreDe(an), dt, an == devant)
				end
				if pPrec and pPrec.X < an.x and p.X >= an.x then
					local perce = pPrec:Lerp(p, (an.x - pPrec.X) / (p.X - pPrec.X))
					local c = an.objet.centre
					if Vector2.new(perce.Y - c.Y, perce.Z - c.Z).Magnitude <= rayon + SautConfig.ANNEAU_TOLERANCE then
						traverser(an, t)
					else
						rater(an)
					end
					if not consigneOtee and (not debutant or pris > 0) then
						consigneOtee = true
						Cinema.consigne(nil)
					end
				end
			end
		end

		-- Corps : tourné dans le sens de la course, penché dans les virages, une figure à chaque anneau (PoseVol)
		if t < finArc then
			local vit = if pPrec then (p - pPrec) / math.max(dt, 1e-3) else AVANT
			local avance = math.max(vit.X, 1)
			local restant = finArc - t
			local pente = 0.6 * lisse(restant / SautConfig.RAMENE_DUREE) -- il se redresse avant de toucher le sol
			local dir = Vector3.new(
				1,
				math.clamp(vit.Y / avance, -0.8, 0.8) * pente,
				math.clamp(vit.Z / avance, -0.8, 0.8) * 0.6
			)
			dirCorps = if lance then AVANT else dirCorps:Lerp(dir.Unit, 1 - math.exp(-dt * 10))
			local penche = math.clamp(-vitEcart.X * 0.03, -0.8, 0.8)
			local figure = CFrame.identity
			if not lance then
				figure = PoseVol.maj(char, dt, {
					vitesse = 1 + k * math.cos(2 * math.pi * u),
					monte = vit.Y > 0,
					virage = vitEcart.X,
					restant = restant,
					anneau = if devant and devant.etat == "devant" then (devant.x - p.X) / avance else math.huge,
				})
			end
			local place = CFrame.lookAt(p, p + dirCorps) * CFrame.Angles(0, 0, penche) * figure
			placeCorps = place
			hrp.CFrame = place
			hrp.AssemblyLinearVelocity = vit
		end
		pPrec = p

		-- Son et vitesse à l'écran
		local vitesse = 1 + k * math.cos(2 * math.pi * u) -- vitesse relative du trajet (1 - k au sommet)
		if lance then
			vitesse = if vitesseTemps < 1 then 0.2 else 1 -- presque plus de vent au ralenti
		end
		Cinema.vent(0.15 + 0.45 * vitesse / (1 + k) + 0.3 * boostF, 0.75 + 0.4 * vitesse + 0.3 * boostF)
		Cinema.lignes(math.max(math.clamp((vitesse - 0.6) / (k + 0.4), 0, 1), boostF, impulsion))
		if not consigneOtee and not debutant and t > dureeLancement + 1.6 then
			consigneOtee = true
			Cinema.consigne(nil)
		end
		if not passage and wC > 0 then
			passage = true
			Cinema.son("VolPassage", 0.9)
			Cinema.couleurs(0.3, 0.12, 0, 0.4)
		end

		-- Compteur et zones survolées
		local part = math.clamp((p.X - depart.X) / math.max(arc.b.X - depart.X, 1), 0, 1)
		Cinema.compteur(Nombres.distance(dCourante * part))
		local sz = sousZoneEn(liste, p.X)
		if lance then
			sz = nil -- pas de bannière sur le décollage
		end
		if sz and sz.zone ~= zoneVue then
			zoneVue, sousVue = sz.zone, sz.sous
			local nom, couleur = infoZone(sz.zone)
			Cinema.banniere(string.format(Textes.SAUT_ZONE, sz.zone, Style.majuscules(nom)), couleur)
			Cinema.battement()
		elseif sz and sz.sous ~= sousVue then
			sousVue = sz.sous
			Cinema.battement()
		end
	end)

	-- La physique avance encore le joueur de vitesse x durée d'image, après la caméra : il s'affichait jusqu'à 10 studs
	-- trop loin, et tremblait. Il est donc remis à sa place juste avant l'affichage (H-045).
	local recale = RunService.Heartbeat:Connect(function()
		if placeCorps and etat == "vol" then
			hrp.CFrame = placeCorps
		end
	end)

	-- Fin du vol : l'heure d'arrivée recule à chaque anneau
	repeat
		task.wait()
		if etat ~= "vol" or player.Character ~= char then
			recale:Disconnect()
			return
		end
	until os.clock() - debut >= arc.t0 + arc.T
	recale:Disconnect()
	if not consigneOtee then
		Cinema.consigne(nil)
	end
	Cinema.viseur(nil)
	UserInputService.MouseIconEnabled = true
	atterrir(char, hum, hrp, arriveeCourante, dCourante, arriveeCourante + hanches)
end

local function lancer()
	local char, hum, hrp = personnage()
	if not (char and hum and hrp) then
		return
	end
	etat = "elan"
	reponse = nil
	local parfait = Jauge.arreter() >= SautConfig.JAUGE_PARFAIT
	task.delay(0.35, function() -- le temps de voir le résultat, sans masquer le joueur quand la caméra tourne
		if etat ~= "jauge" then
			Jauge.cacher()
		end
	end)
	Remotes.LancerSaut:FireServer()

	-- Charge
	animationsParDefaut(char, false)
	local pivot = hrp.Position
	local pieds = pivot - HAUT * (hum.HipHeight + hrp.Size.Y / 2)
	local repere = CFrame.lookAlong(pieds, AVANT)
	local hauteurCorps = math.clamp((pivot.Y - pieds.Y) / 3, 0.8, 1.6)
	Cinema.montrer()
	Cinema.flash(if parfait then 0.5 else 0.2, 0.3, if parfait then OR else nil)
	-- Le son de charge finit au décollage : ses dernières secondes
	local total = SautConfig.dureeCharge()
	Cinema.son("SautCharge", 0.7, 1, -(total + 0.1))
	Cinema.couleurs(0.1, 0.05, 0, 0.4)
	local cam = workspace.CurrentCamera
	local camDepart, champDepart = cam.CFrame, cam.FieldOfView
	local debut = os.clock()
	local rebond, ecrase = false, false
	lier(function(dt)
		local t = os.clock() - debut
		if t >= total - SautConfig.ARRET_IMPACT then
			return -- l'image se fige juste avant le décollage
		end
		if not rebond and t >= 0.45 then
			rebond = true -- premières fissures
			Cinema.son("SautImpulsion", 0.4, 1.7)
		end
		if not ecrase and t >= SautConfig.ECRASEMENT then
			ecrase = true -- le sol casse : impact sourd et craquement, puis l'image se durcit pendant la tension
			Cinema.son("SautImpulsion", 1.5, 0.75)
			Cinema.son("SautImpulsion", 0.8, 1.5)
			Cinema.flou(8, 0.2)
			Cinema.secousse(0.85)
			Cinema.couleurs(-0.1, 0.22, -0.06, total - t)
		end
		EffetsSaut.maj(t)
		PoseCharge.poser(char, t, EffetsSaut.sousLesPieds(t))
		if ecrase then
			Cinema.secousse(dt * 1.4 * lisse((t - SautConfig.ECRASEMENT) / (total - SautConfig.ECRASEMENT)))
		end
		-- Un seul plan, du dos du joueur au ras du sol devant lui ; il part de là où est la caméra
		local p0, r0, _, _, champ, roulis = EffetsSaut.rail(t)
		local plan = CFrame.lookAt(repere * (p0 * hauteurCorps), repere * (r0 * hauteurCorps))
			* CFrame.Angles(0, 0, math.rad(roulis))
		local entree = lisse(t / 0.35)
		cam.FieldOfView = champDepart + (champ - champDepart) * entree
		cam.CFrame = camDepart:Lerp(plan, entree) * Cinema.secousseCF()
	end)

	task.wait(total)
	-- La réponse du serveur arrive d'ordinaire pendant l'élan ; on l'attend encore un peu au besoin
	local limite = os.clock() + 2
	while not reponse and os.clock() < limite and etat == "elan" do
		task.wait()
	end
	if etat ~= "elan" or player.Character ~= char then
		return
	end
	local r = reponse
	if r and r.arrivee and r.distance then
		etat = "vol"
		voler(char, hum, hrp, r.arrivee, r.distance, r.anneaux, r.arrivees, pieds, hauteurCorps)
	else
		terminer() -- lancer refusé : retour au spawn
	end
end

local function entrer(char: Model, hrp: BasePart, aire: BasePart)
	etat = "jauge"
	interface(false)
	-- Point de retour lu ici, où le spawn est chargé : Map le retient pour le retour, quand le streaming l'aura
	-- déchargé loin dans le couloir (sinon le joueur restait à l'atterrissage)
	Map.pointRetour()
	-- Pieds posés au milieu de l'aire, même si le joueur y est entré en sautant
	local hum = char:FindFirstChildOfClass("Humanoid")
	local pieds = aire.Position + HAUT * (aire.Size.Y / 2)
	local p = pieds + HAUT * ((if hum then hum.HipHeight else 2) + hrp.Size.Y / 2)
	hrp.AssemblyLinearVelocity = Vector3.zero
	char:PivotTo(CFrame.lookAt(p, p + AVANT))
	-- Ancré chez le joueur pendant la jauge et l'élan : ses touches ne le déplacent plus (plus de PlayerModule à couper)
	hrp.Anchored = true
	EffetsSaut.installer(pieds, aire) -- le sol qui se brisera, prêt avant le clic
	-- Animations chargées dès maintenant, pour qu'elles partent à l'heure au décollage
	if hum then
		piste(hum, "appel", SautConfig.ANIM_APPEL, false)
		piste(hum, "vol", SautConfig.ANIM_VOL, true)
	end
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	-- La caméra glisse derrière le joueur, puis respire doucement pendant la jauge
	local depart = cam.CFrame
	local cible = CFrame.lookAt(p + CameraConfig.SAUT_ARRIERE, p + AVANT * 30)
	local debut = os.clock()
	lier(function()
		local t = os.clock() - debut
		local respire = CFrame.Angles(math.sin(t * 0.9) * 0.006, math.sin(t * 0.6) * 0.01, 0)
		cam.CFrame = depart:Lerp(cible, lisse(t / ENTREE_CAMERA)) * respire
	end)
	Jauge.afficher()
	if SautAuto.actif() then
		-- Saut automatique : la jauge s'arrête seule quand le curseur passe AUTO_JAUGE en montant
		task.spawn(function()
			local avant = 0
			while etat == "jauge" and player.Character == char do
				local h = Jauge.hauteur()
				if h >= Passes.AUTO_JAUGE and h >= avant then
					lancer()
					return
				end
				avant = h
				task.wait()
			end
		end)
	end
end

-- Entrée en mode saut : le joueur se trouve au-dessus de l'aire de saut
local function surveiller()
	if etat then
		return
	end
	local char, hum, hrp = personnage()
	local aire = Map.premier("AireSaut") :: BasePart?
	if not (char and hum and hrp and aire) then
		return
	end
	-- Saut automatique : de retour au spawn (et pas à la machine à squat), le joueur est remis sur l'aire
	if SautAuto.actif() and os.clock() >= prochainAuto and not hrp.Anchored and hum.Health > 0 then
		prochainAuto = os.clock() + 1
		local p = aire.Position + HAUT * (aire.Size.Y / 2 + hum.HipHeight + hrp.Size.Y / 2)
		hrp.AssemblyLinearVelocity = Vector3.zero
		char:PivotTo(CFrame.lookAt(p, p + AVANT))
		-- le serveur doit voir le joueur sur l'aire avant qu'il soit ancré (sinon il refuse le saut)
		attenteEntree = os.clock() + Passes.AUTO_REPLICATION
	end
	if os.clock() < attenteEntree then
		return
	end
	local l = aire.CFrame:PointToObjectSpace(hrp.Position)
	if math.abs(l.X) <= aire.Size.X / 2 and math.abs(l.Z) <= aire.Size.Z / 2 and l.Y > -2 and l.Y < 12 then
		entrer(char, hrp, aire)
	end
end

local function estClic(input: InputObject): boolean
	local t = input.UserInputType
	return t == Enum.UserInputType.MouseButton1
		or t == Enum.UserInputType.Touch
		or input.KeyCode == Enum.KeyCode.Space
		or input.KeyCode == Enum.KeyCode.ButtonA
		or input.KeyCode == Enum.KeyCode.ButtonR2
end

function Saut.demarrer()
	task.spawn(function()
		local animations = {}
		for _, id in { SautConfig.ANIM_APPEL, SautConfig.ANIM_VOL } do
			local anim = Instance.new("Animation")
			anim.AnimationId = id
			table.insert(animations, anim)
		end
		ContentProvider:PreloadAsync(animations)
	end)
	Map.surChaque("AireSaut", function(aire)
		EffetsSaut.preparer(aire :: BasePart)
	end)
	local ecran = Instance.new("ScreenGui")
	ecran.Name = "FonduSaut"
	ecran.ScreenInsets = Enum.ScreenInsets.None -- tout l'écran, encoche du téléphone comprise
	ecran.DisplayOrder = 100
	ecran.ResetOnSpawn = false
	ecran.Parent = player:WaitForChild("PlayerGui")
	fondu = Instance.new("Frame")
	fondu.Size = UDim2.fromScale(1, 1)
	fondu.BackgroundColor3 = Color3.new(0, 0, 0)
	fondu.BackgroundTransparency = 1
	fondu.Active = false
	fondu.Parent = ecran

	Remotes.SautDepart.OnClientEvent:Connect(
		function(arrivee: unknown, distance: unknown, anneaux: unknown, arrivees: unknown)
			local bornes = {}
			if type(arrivees) == "table" then
				for _, p in arrivees :: { any } do
					if typeof(p) == "Vector3" then
						table.insert(bornes, p)
					end
				end
			end
			local liste = {}
			if type(anneaux) == "table" then
				for _, a in anneaux :: { any } do
					if
						type(a) == "table"
						and type(a.f) == "number"
						and type(a.cote) == "number"
						and type(a.haut) == "number"
					then
						table.insert(liste, a)
					end
				end
			end
			reponse = {
				arrivee = if typeof(arrivee) == "Vector3" then arrivee else nil,
				distance = if type(distance) == "number" then distance else nil,
				anneaux = liste,
				arrivees = bornes,
				capture = nil,
				captureRecue = false,
			}
		end
	)
	Remotes.SautCapture.OnClientEvent:Connect(function(capture: unknown)
		if reponse then
			reponse.capture = if type(capture) == "table" and type((capture :: any).espece) == "string"
				then capture :: any
				else nil
			reponse.captureRecue = true
		end
	end)
	-- Pointeur du vol
	local function suivrePointeur(input: InputObject)
		local t = input.UserInputType
		if t == Enum.UserInputType.Touch then
			dernierPointeur = "tactile"
			pointeurTactile = Vector2.new(input.Position.X, input.Position.Y) + GuiService:GetGuiInset()
		elseif t == Enum.UserInputType.MouseMovement then
			dernierPointeur = "souris"
		elseif input.KeyCode == Enum.KeyCode.Thumbstick1 then
			manette = Vector2.new(input.Position.X, input.Position.Y)
			if manette.Magnitude > 0.2 then
				dernierPointeur = "manette"
			end
		end
	end
	UserInputService.InputBegan:Connect(suivrePointeur)
	UserInputService.InputChanged:Connect(suivrePointeur)
	UserInputService.InputBegan:Connect(function(input, traite)
		if etat == "jauge" and not traite and estClic(input) then
			task.spawn(lancer)
		end
	end)
	player.CharacterAdded:Connect(function()
		if etat then
			reinitialiser()
			fondu.BackgroundTransparency = 1
		end
	end)
	RunService.Heartbeat:Connect(surveiller)
end

return Saut
