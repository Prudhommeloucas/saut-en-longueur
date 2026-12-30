-- Décor animé : chaque Part ou Model tagué « DecorAnime » bouge seul, côté joueur seulement.
-- Attributs : Type (Rotation, Flottement, Balancement, Pulsation, Navette, Saut, Decollage, Clignement, Papillon), Vitesse, Amplitude,
-- AxeRotation, Periode, Duree, Hauteur, Phase (voir Config/Decor).
-- L'objet bouge autour de son pivot. Mouvements en sinus (accélération et ralenti), objets voisins décalés dans le temps,
-- rien ne bouge au-delà de Config/Decor.DISTANCE de la caméra. Les changements ne sont pas envoyés au serveur.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Decor"))

local DecorAnime = {}

type Anime = {
	objet: Instance,
	type: string,
	base: CFrame, -- pivot de départ
	taille: Vector3?, -- taille de départ (Part en Pulsation)
	echelle: number?, -- échelle de départ (Model en Pulsation)
	vitesse: number,
	amplitude: number,
	axe: Vector3,
	phase: number, -- décalage dans le temps, propre à chaque objet
	periode: number,
	duree: number,
	hauteur: number,
	portee2: number, -- carré de la distance d'animation (Config.DISTANCE ou attribut Distance)
	avant: number?, -- avancement à l'image précédente (types Saut et Decollage)
}

local animes: { [Instance]: Anime } = {}
local departs: { (Instance) -> () } = {}

-- Prévient quand un objet Saut ou Decollage quitte son point de départ (SonsDecor)
function DecorAnime.auDepart(rappel: (Instance) -> ())
	table.insert(departs, rappel)
end

local function attribut(objet: Instance, nom: string, defaut: any): any
	local v = objet:GetAttribute(nom)
	if v == nil then
		return defaut
	end
	return v
end

local function pivot(objet: Instance): CFrame
	return (objet :: any):GetPivot()
end

local function brancher(objet: Instance)
	if animes[objet] or not (objet:IsA("BasePart") or objet:IsA("Model")) or not objet:IsDescendantOf(workspace) then
		return
	end
	local typ = objet:GetAttribute("Type")
	local defauts = typ and Config.TYPES[typ]
	if not defauts then
		warn("DecorAnime : type inconnu sur", objet:GetFullName(), typ)
		return
	end
	local base = pivot(objet)
	local axe = attribut(objet, "AxeRotation", defauts.AxeRotation or Vector3.yAxis)
	-- Décalage dans le temps tiré de la position : deux objets voisins ne bougent pas à l'unisson
	local p = base.Position
	local phase = attribut(objet, "Phase", (p.X * 0.137 + p.Z * 0.071 + p.Y * 0.053) % 1) * math.pi * 2
	animes[objet] = {
		objet = objet,
		type = typ,
		base = base,
		taille = if objet:IsA("BasePart") then objet.Size else nil,
		echelle = if objet:IsA("Model") then objet:GetScale() else nil,
		vitesse = attribut(objet, "Vitesse", defauts.Vitesse or 1),
		amplitude = attribut(objet, "Amplitude", defauts.Amplitude or 0),
		axe = if axe.Magnitude > 0 then axe.Unit else Vector3.yAxis,
		phase = phase,
		periode = math.max(attribut(objet, "Periode", defauts.Periode or 1), 0.1),
		duree = math.max(attribut(objet, "Duree", defauts.Duree or 1), 0.05),
		hauteur = attribut(objet, "Hauteur", defauts.Hauteur or 0),
		-- Distance (facultatif) : portée propre à l'objet, pour un très grand décor lointain (anneaux de planète)
		portee2 = attribut(objet, "Distance", Config.DISTANCE) ^ 2,
	}
end

local function debrancher(objet: Instance)
	animes[objet] = nil
end

local function placer(a: Anime, cf: CFrame)
	(a.objet :: any):PivotTo(cf)
end

-- Avancement (0 à 1) d'un mouvement qui revient toutes les Periode secondes ; nil au repos
local function avancement(a: Anime, t: number): number?
	local u = ((t + a.phase / (math.pi * 2) * a.periode) % a.periode) / a.duree
	return if u < 1 then u else nil
end

-- Comme avancement, et prévient au départ. Un objet qui arrive à portée en plein mouvement ne prévient pas.
local function trajet(a: Anime, t: number): number?
	local u = avancement(a, t)
	if u and u < 0.15 and (a.avant == nil or a.avant > u) then
		for _, rappel in departs do
			task.spawn(rappel, a.objet)
		end
	end
	a.avant = u
	return u
end

local BATTEMENT = math.pi * 2 * 5 -- cinq battements d'ailes par seconde
local function voleter(a: Anime, t: number)
	local objet = a.objet
	local corps = objet:IsA("Model") and objet.PrimaryPart
	if not corps then
		return
	end
	local angle = t * a.vitesse * math.pi * 2 + a.phase
	local rayon = a.amplitude * (1 + 0.3 * math.sin(angle * 3))
	local cf = a.base
		* CFrame.Angles(0, angle, 0)
		* CFrame.new(rayon, 0.8 * math.sin(angle * 5), 0)
		* CFrame.Angles(0, math.pi, 0)
	corps.CFrame = cf
	local ouverture = math.rad(35 + 40 * math.sin(t * BATTEMENT + a.phase))
	for nom, cote in { AileG = -1, AileD = 1 } do
		local aile = objet:FindFirstChild(nom)
		if aile and aile:IsA("BasePart") then
			aile.CFrame = cf * CFrame.Angles(0, 0, cote * ouverture) * CFrame.new(cote * aile.Size.X / 2, 0, 0)
		end
	end
end

local function animer(a: Anime, t: number)
	local onde = math.sin(t * a.vitesse * math.pi * 2 + a.phase)
	if a.type == "Rotation" then
		local angle = math.rad(a.vitesse * t) + a.phase
		placer(a, a.base * CFrame.fromAxisAngle(a.axe, angle))
	elseif a.type == "Flottement" then
		placer(a, a.base + Vector3.yAxis * (a.amplitude * onde))
	elseif a.type == "Balancement" then
		placer(a, a.base * CFrame.fromAxisAngle(a.axe, math.rad(a.amplitude * onde)))
	elseif a.type == "Navette" then
		-- Trajet en dents de scie, à vitesse constante : une voiture ne ralentit pas au milieu de la route
		local avance = (t * a.vitesse + a.phase / (math.pi * 2)) % 1
		placer(a, a.base * CFrame.new(a.axe * (a.amplitude * (avance * 2 - 1))))
	elseif a.type == "Saut" then
		local u = trajet(a, t)
		if u then
			-- le nez suit la trajectoire (un poisson plonge tête la première)
			local pente = if a.amplitude == 0 then 0 else math.atan2(a.hauteur * 4 * (1 - 2 * u), a.amplitude)
			local place = CFrame.new(0, a.hauteur * 4 * u * (1 - u), -a.amplitude * u)
			placer(a, a.base * place * CFrame.Angles(pente, 0, 0))
		else
			placer(a, a.base)
		end
	elseif a.type == "Decollage" then
		local u = trajet(a, t) or 0
		placer(a, a.base + Vector3.yAxis * (a.hauteur * u * u))
	elseif a.type == "Clignement" then
		local objet = a.objet
		if objet:IsA("BasePart") and a.taille then
			local u = avancement(a, t)
			local ouvert = if u then math.max(math.abs(1 - 2 * u), 0.06) else 1
			objet.Size = Vector3.new(a.taille.X, a.taille.Y * ouvert, a.taille.Z)
		end
	elseif a.type == "Papillon" then
		voleter(a, t)
	elseif a.type == "Pulsation" then
		local facteur = 1 + a.amplitude * onde
		local objet = a.objet
		if objet:IsA("BasePart") and a.taille then
			objet.Size = a.taille * facteur
			objet:PivotTo(a.base)
		elseif objet:IsA("Model") and a.echelle then
			objet:ScaleTo(a.echelle * facteur)
			objet:PivotTo(a.base)
		end
	end
end

function DecorAnime.demarrer()
	CollectionService:GetInstanceAddedSignal("DecorAnime"):Connect(brancher)
	CollectionService:GetInstanceRemovedSignal("DecorAnime"):Connect(debrancher)
	-- Ces deux signaux suivent aussi le streaming : un objet tagué chargé ou déchargé arrive ou part ici
	for _, objet in CollectionService:GetTagged("DecorAnime") do
		brancher(objet)
	end

	RunService.RenderStepped:Connect(function()
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		local oeil = camera.CFrame.Position
		local t = os.clock()
		for _, a in animes do
			local d = a.base.Position - oeil
			if d:Dot(d) <= a.portee2 then
				animer(a, t)
			end
		end
	end)
end

return DecorAnime
