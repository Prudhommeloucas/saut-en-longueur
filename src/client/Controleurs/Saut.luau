-- Saut (joueur, T-303 ; cinématique refaite le 2026-12-04). En passant la limite du spawn (Part AireSaut), le joueur
-- entre en mode saut : la caméra glisse derrière lui et respire, la jauge apparaît (JaugeSaut, effet fictif).
-- Au clic, une cinématique en plusieurs plans (habillage : CinemaSaut) :
--   1. Charge : bandes de cinéma, genoux pliés, anneau d'or et étincelles, cubes du sol qui lévitent, caméra qui
--      tourne jusqu'à une contre-plongée en serrant le champ, image qui tremble de plus en plus.
--   2. Décollage : image figée un instant, flash, onde de choc, colonne d'air, cubes projetés, coup de champ.
--   3. Vol : la caméra reste au sol et regarde le joueur jaillir, puis le poursuit, passe de profil au sommet (vol
--      ralenti, salto avant), file devant lui et l'attend au point d'arrivée. Lignes de vitesse, vent, compteur de
--      distance, bannière à chaque nouvelle zone.
--   4. Atterrissage : image figée, impact (cubes du sol, ondes, poussière), distance finale et sous-zone, caméra
--      qui tourne autour du joueur. Puis fondu au noir et retour devant la ligne de départ (RetourSpawn).
-- Le vol est une trajectoire calculée, de même durée que celle du serveur : le personnage (possédé par le joueur,
-- donc vu de tous, salto compris) est placé à chaque image.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ContentProvider = game:GetService("ContentProvider")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local SautConfig = require(Config:WaitForChild("Saut"))
local CameraConfig = require(Config:WaitForChild("Camera"))
local Index = require(Config:WaitForChild("Index"))
local Textes = require(Config:WaitForChild("Textes"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Map = require(Shared:WaitForChild("Util"):WaitForChild("Map"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Jauge = require(script.Parent.JaugeSaut)
local Cinema = require(script.Parent.CinemaSaut)
local PoseCharge = require(script.Parent.PoseCharge)
local Revelation = require(script.Parent.Revelation)

local player = Players.LocalPlayer

-- Pendant le saut, seuls les écrans du saut restent : les autres écrans du joueur et l'interface de Roblox (chat, liste
-- des joueurs…) sont masqués, puis rendus tels qu'ils étaient
local ECRANS_DU_SAUT = { HudSaut = true, CinemaSaut = true, FonduSaut = true, EcranRevelation = true }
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

-- Charge : pose de puissance posée par le code (PoseCharge, vue de tous), avec un tremblement qui grandit après
-- TREMBLEMENT_DEBUT de l'élan.
local TREMBLEMENT_DEBUT = 0.3
local ENTREE_CAMERA = 0.5 -- s pour que la caméra glisse derrière le joueur en entrant sur l'aire

local Saut = {}

type SousZone = { debut: number, fin: number, zone: number, sous: number, couleur: Color3 }

local etat: string? = nil -- nil, "jauge", "elan", "vol", "retour"
local reponse: { arrivee: Vector3?, distance: number?, capture: Revelation.Capture? }? = nil
local pistes = {} -- [nom] = AnimationTrack du personnage actuel
local fondu: Frame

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
			table.insert(liste, {
				debut = sz.Position.X - sz.Size.X / 2,
				fin = sz.Position.X + sz.Size.X / 2,
				zone = zone,
				sous = sous,
				couleur = sz.Color,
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

-- Remet tout comme avant le mode saut (aussi à la mort ou au changement de personnage)
local function reinitialiser()
	RunService:UnbindFromRenderStep("Saut")
	Revelation.arreter()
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
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Custom
	cam.CameraSubject = hum
	cam.FieldOfView = CameraConfig.FOV_BASE
	Cinema.toutArreter()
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
		char:PivotTo(CFrame.lookAt(p, p + AVANT))
	end
	reinitialiser()
	TweenService:Create(fondu, TweenInfo.new(SautConfig.FONDU), { BackgroundTransparency = 1 }):Play()
end

-- Atterrissage : impact, résultat, caméra qui tourne autour du joueur, puis retour
local function atterrir(char: Model, hum: Humanoid, hrp: BasePart, arrivee: Vector3, distance: number, fin: Vector3)
	local cam = workspace.CurrentCamera
	hrp.CFrame = CFrame.lookAt(fin, fin + AVANT)
	hrp.AssemblyLinearVelocity = Vector3.zero
	hum:ChangeState(Enum.HumanoidStateType.Landed)
	-- Réception amortie posée par le code (PoseCharge) : genoux pliés à l'impact, puis le joueur se relève ; ensuite,
	-- ses animations par défaut reprennent. (L'ancienne animation de réception faisait un petit saut.)
	if pistes.vol then
		pistes.vol:Stop(0.05)
	end
	PoseCharge.reception(char, 0)

	local liste = sousZones()
	local sz = sousZoneEn(liste, arrivee.X)
	local sol = if sz then sz.couleur else Color3.fromRGB(120, 200, 90)
	local echelle = math.clamp(0.8 + distance / 400, 0.8, 2.2)
	Cinema.eclats(arrivee, math.round(SautConfig.CUBES_IMPACT * math.min(1, echelle / 1.6)), 20 * echelle, sol)
	Cinema.onde(arrivee + HAUT * 0.2, 26 * echelle, 0.7)
	task.delay(0.07, function()
		Cinema.onde(arrivee + HAUT * 0.3, 44 * echelle, 1, OR, 0.55)
	end)
	Cinema.poussiere(arrivee, 45, 30, sol:Lerp(Color3.new(1, 1, 1), 0.5))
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
	local releve = false
	local debut = os.clock()
	lier(function()
		local t = os.clock() - debut
		if t < SautConfig.ARRET_IMPACT then
			cam.CFrame = camImpact * Cinema.secousseCF()
			return
		end
		if releve == false then
			local r = (t - SautConfig.ARRET_IMPACT) / SautConfig.DUREE_RECEPTION
			if r < 1 then
				PoseCharge.reception(char, r)
			else
				releve = true
				PoseCharge.remettre(char)
				animationsParDefaut(char, true)
			end
		end
		local a = lisse((t - SautConfig.ARRET_IMPACT) / SautConfig.ATTENTE_ATTERRISSAGE)
		local o = orbite(o0, CameraConfig.SAUT_ORBITE_FIN, a)
		cam.CFrame = CFrame.lookAt(fin + o, fin + HAUT * 0.8) * Cinema.secousseCF()
	end)
	task.wait(SautConfig.ATTENTE_ATTERRISSAGE)
	if etat ~= "vol" or player.Character ~= char then
		return
	end
	-- Révélation de l'animal attrapé (T-404), tiré par le serveur au lancer (T-304)
	local capture = reponse and reponse.capture
	if capture then
		RunService:UnbindFromRenderStep("Saut")
		Cinema.cacherResultat()
		Cinema.bandes(false, 0.3)
		Revelation.jouer(capture, char)
		if etat ~= "vol" or player.Character ~= char then
			return
		end
	end
	terminer()
end

local function voler(
	char: Model,
	hum: Humanoid,
	hrp: BasePart,
	arrivee: Vector3,
	distance: number,
	charge,
	camSol: Vector3
)
	PoseCharge.remettre(char, true) -- l'aura jette un éclair au décollage
	local appel = piste(hum, "appel", SautConfig.ANIM_APPEL, false)
	local vol = piste(hum, "vol", SautConfig.ANIM_VOL, true)
	if appel then
		appel:Play(0.05)
	end
	task.delay(0.35, function()
		if etat == "vol" and vol then
			vol:Play(0.25)
		end
	end)

	-- Décollage
	local pieds = hrp.Position - HAUT * (hum.HipHeight + hrp.Size.Y / 2)
	charge.lacher()
	Cinema.onde(pieds + HAUT * 0.15, 24, 0.55)
	task.delay(0.08, function()
		Cinema.onde(pieds + HAUT * 0.3, 40, 0.8, OR, 0.5)
	end)
	Cinema.colonne(pieds, 40)
	Cinema.poussiere(pieds, 40, 30)
	Cinema.flash(0.75, 0.4)
	Cinema.flou(16, 0.35)
	Cinema.secousse(0.9)
	Cinema.son("SautImpulsion", 1.2)
	Cinema.son("SautSouffle", 1)
	Cinema.couleurs(0.3, 0.12, 0, 0.3)
	Cinema.courants(true)
	hrp.Anchored = false -- état Physics : les touches ne déplacent plus le joueur
	hum:ChangeState(Enum.HumanoidStateType.Physics)

	local depart = hrp.Position
	local fin = arrivee + HAUT * (hum.HipHeight + hrp.Size.Y / 2)
	local duree = SautConfig.dureeVol(distance)
	local h = SautConfig.hauteurVol(distance)
	local function point(s: number): Vector3
		return depart:Lerp(fin, s) + HAUT * (4 * h * s * (1 - s))
	end
	local liste = sousZones()
	local zoneVue, sousVue = 0, 0
	do -- la zone de départ ne s'annonce pas
		local sz = sousZoneEn(liste, depart.X)
		if sz then
			zoneVue, sousVue = sz.zone, sz.sous
		end
	end
	local passage = false
	local sommet = false
	local debut = os.clock()
	local cam = workspace.CurrentCamera
	local k = SautConfig.VOL_RALENTI
	local rec = CameraConfig.SAUT_RECEPTION
	Cinema.compteur(Nombres.distance(0))

	lier(function()
		local t = os.clock() - debut
		local u = math.min(t / duree, 1)
		local s = SautConfig.trajetVol(u)
		local p = point(s)
		local vitesse = 1 + k * math.cos(2 * math.pi * u) -- vitesse relative du trajet (1 - k au sommet)

		-- Corps : sur l'arc, salto avant autour du sommet
		if u < 1 then
			local salto = lisse((u - SautConfig.SALTO_DEBUT) / (SautConfig.SALTO_FIN - SautConfig.SALTO_DEBUT))
			hrp.CFrame = CFrame.lookAt(p, p + AVANT) * CFrame.Angles(-salto * 2 * math.pi, 0, 0)
			local suivant = point(SautConfig.trajetVol(math.min(u + 0.01, 1)))
			hrp.AssemblyLinearVelocity = (suivant - p) / (0.01 * duree)
		end

		-- Caméra : trois plans mêlés. A : restée au sol, elle regarde le joueur jaillir ; B : poursuite qui passe
		-- de profil au sommet ; C : devant le joueur, au plus jusqu'au point d'arrivée, en bas, elle l'attend.
		local wA = 1 - lisse(u / 0.16)
		local wC = lisse((u - 0.6) / 0.25)
		local profil = lisse((u - 0.18) / 0.3)
		local posB = p + orbite(CameraConfig.SAUT_POURSUITE, CameraConfig.SAUT_PROFIL, profil)
		local regardB = p + AVANT * (4 + 10 * profil) + HAUT
		local posC =
			Vector3.new(math.min(p.X + rec.X, fin.X + rec.X * 0.5), fin.Y + rec.Y + (p.Y - fin.Y) * 0.35, fin.Z + rec.Z)
		local pos = posB:Lerp(camSol, wA):Lerp(posC, wC)
		local regard = regardB:Lerp(p + HAUT * 1.5, wA):Lerp(p + HAUT * 0.5, wC)
		local roulis = math.sin(u * math.pi) * 0.07 * (1 - wC)
		local cadre = CFrame.lookAt(pos, regard) * CFrame.Angles(0, 0, roulis)
		cam.CFrame = cadre * Cinema.secousseCF()
		Cinema.majCourants(cadre)

		local auSommet = math.sin(math.pi * u) ^ 6
		cam.FieldOfView = CameraConfig.SAUT_FOV_VOL
			+ (CameraConfig.SAUT_FOV_SOMMET - CameraConfig.SAUT_FOV_VOL) * auSommet
			+ 8 * lisse((u - 0.75) / 0.25)
			+ (CameraConfig.SAUT_FOV_IMPULSION - CameraConfig.SAUT_FOV_VOL) * math.exp(-t * 6)

		-- Son et vitesse à l'écran
		Cinema.vent(0.15 + 0.45 * vitesse / (1 + k), 0.75 + 0.4 * vitesse)
		Cinema.lignes(math.clamp((vitesse - 0.6) / (k + 0.4), 0, 1))
		if not sommet and u > 0.4 then
			sommet = true
			Cinema.couleurs(-0.05, 0.15, 0.02, 0.4) -- ralenti : image plus dure, un peu passée
		end
		if not passage and u > 0.66 then
			passage = true
			Cinema.son("VolPassage", 0.9)
			Cinema.couleurs(0.3, 0.12, 0, 0.4)
		end

		-- Compteur et zones survolées
		Cinema.compteur(Nombres.distance(distance * s))
		local sz = sousZoneEn(liste, p.X)
		if sz and sz.zone ~= zoneVue then
			zoneVue, sousVue = sz.zone, sz.sous
			local nom, couleur = infoZone(sz.zone)
			Cinema.banniere(string.format(Textes.SAUT_ZONE, sz.zone, string.upper(nom)), couleur)
			Cinema.battement()
		elseif sz and sz.sous ~= sousVue then
			sousVue = sz.sous
			Cinema.battement()
		end
	end)

	task.wait(duree)
	if etat ~= "vol" or player.Character ~= char then
		return
	end
	atterrir(char, hum, hrp, arrivee, distance, fin)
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
	local aire = Map.premier("AireSaut") :: BasePart?
	local charge = Cinema.charge(pieds, SautConfig.CUBES_CHARGE, if aire then aire.Color else Color3.new(1, 1, 1))
	Cinema.bandes(true)
	Cinema.flash(if parfait then 0.6 else 0.3, 0.3, if parfait then OR else nil)
	Cinema.secousse(0.3)
	-- Le son de charge finit au décollage : ses dernières secondes, joués plus lentement pendant le ralenti
	local total = SautConfig.dureeCharge()
	local debutRalenti = SautConfig.DUREE_ELAN * SautConfig.RALENTI_DEBUT
	local sonCharge = Cinema.son("SautCharge", 0.7, 1, -(debutRalenti + (total - debutRalenti) * 0.45 + 0.1))
	Cinema.couleurs(0.15, 0.1, -0.04, SautConfig.DUREE_ELAN)
	local cam = workspace.CurrentCamera
	TweenService:Create(cam, TweenInfo.new(debutRalenti, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
		FieldOfView = CameraConfig.SAUT_FOV_CHARGE,
	}):Play()
	local torse = char:FindFirstChild("UpperTorso") :: BasePart?
	local debut = os.clock()
	local horloge = 0 -- temps de la pose (tremblement, aura), ralenti pendant le ralenti
	local auRalenti = false
	lier(function(dt)
		local t = os.clock() - debut
		if t >= total - SautConfig.ARRET_IMPACT then
			return -- l'image se fige juste avant le décollage
		end
		local a, vitesse = SautConfig.progresCharge(t)
		horloge += dt * vitesse

		-- Entrée dans le ralenti : tout ralentit, le son descend, deux battements de cœur, l'image se durcit
		if vitesse < 1 and not auRalenti then
			auRalenti = true
			Cinema.vitesse(vitesse)
			Cinema.son("SautSouffle", 0.6, 0.35)
			Cinema.son("SautImpulsion", 0.8, 0.5)
			task.delay(0.8, function()
				if etat == "elan" then
					Cinema.son("SautImpulsion", 0.9, 0.45)
				end
			end)
			if sonCharge then
				TweenService:Create(sonCharge, TweenInfo.new(0.25), { PlaybackSpeed = 0.45 }):Play()
			end
			Cinema.couleurs(-0.35, 0.25, -0.05, 0.3)
			Cinema.bandes(true, 0.3, 0.14)
			TweenService:Create(cam, TweenInfo.new(total - t, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				FieldOfView = CameraConfig.SAUT_FOV_RALENTI,
			}):Play()
		end
		local rapproche = if auRalenti
			then CameraConfig.SAUT_RAPPROCHE_RALENTI * lisse((t - debutRalenti) / (total - debutRalenti))
			else 0

		local force = math.clamp((a - TREMBLEMENT_DEBUT) / (1 - TREMBLEMENT_DEBUT), 0, 1)
		PoseCharge.poser(char, a, math.sin(horloge * 55) * 2.5 * force, horloge)
		Cinema.secousse(dt * 0.7 * a * a * vitesse)
		-- La caméra quitte d'abord le couloir des yeux pour se poser sur le joueur, puis tourne autour de lui en le
		-- gardant au centre, jusqu'à la contre-plongée ; le regard suit le corps qui descend dans sa pose. Au ralenti,
		-- elle se rapproche doucement.
		local versJoueur = lisse(a / 0.25)
		local o = orbite(CameraConfig.SAUT_ARRIERE, CameraConfig.SAUT_AVANT, lisse((a - 0.1) / 0.9))
		local corps = if torse then torse.Position + HAUT * 0.3 else pivot + HAUT * 0.5 -- le torse réel, dans la pose
		local regard = (pivot + AVANT * 30):Lerp(corps, versJoueur)
		local position = pivot + o:Lerp((corps - pivot) * 0.5, rapproche)
		cam.CFrame = CFrame.lookAt(position, regard) * Cinema.secousseCF()
		charge.maj(a, position, corps)
	end)

	task.wait(total)
	Cinema.vitesse(1)
	Cinema.bandes(true, 0.15, 0.1)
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
		voler(char, hum, hrp, r.arrivee, r.distance, charge, pivot + CameraConfig.SAUT_AVANT)
	else
		terminer() -- lancer refusé : retour au spawn
	end
end

local function entrer(char: Model, hrp: BasePart, aire: BasePart)
	etat = "jauge"
	interface(false)
	local p = Vector3.new(aire.Position.X, hrp.Position.Y, aire.Position.Z)
	hrp.AssemblyLinearVelocity = Vector3.zero
	char:PivotTo(CFrame.lookAt(p, p + AVANT))
	-- Ancré chez le joueur pendant la jauge et l'élan : ses touches ne le déplacent plus (plus de PlayerModule à couper)
	hrp.Anchored = true
	-- Animations chargées dès maintenant, pour qu'elles partent à l'heure au décollage
	local hum = char:FindFirstChildOfClass("Humanoid")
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
end

-- Entrée en mode saut : le joueur se trouve au-dessus de l'aire de saut
local function surveiller()
	if etat then
		return
	end
	local char, _, hrp = personnage()
	local aire = Map.premier("AireSaut") :: BasePart?
	if not (char and hrp and aire) then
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
	local ecran = Instance.new("ScreenGui")
	ecran.Name = "FonduSaut"
	ecran.IgnoreGuiInset = true
	ecran.DisplayOrder = 100
	ecran.ResetOnSpawn = false
	ecran.Parent = player:WaitForChild("PlayerGui")
	fondu = Instance.new("Frame")
	fondu.Size = UDim2.fromScale(1, 1)
	fondu.BackgroundColor3 = Color3.new(0, 0, 0)
	fondu.BackgroundTransparency = 1
	fondu.Active = false
	fondu.Parent = ecran

	Remotes.SautDepart.OnClientEvent:Connect(function(arrivee: unknown, distance: unknown, capture: unknown)
		reponse = {
			arrivee = if typeof(arrivee) == "Vector3" then arrivee else nil,
			distance = if type(distance) == "number" then distance else nil,
			capture = if type(capture) == "table" and type(capture.espece) == "string" then capture :: any else nil,
		}
	end)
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
