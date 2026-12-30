-- Saut (T-303) : le serveur décide. Au clic sur la jauge, il vérifie que le joueur est sur l'aire de saut, prend
-- la puissance choisie (la jauge n'y change rien, D-27), calcule la distance de base et tire les anneaux du vol
-- (D-40) ; le joueur joue l'élan et le vol (contrôleur Saut) et annonce les anneaux qu'il traverse, qui allongent le
-- saut. À l'atterrissage, le serveur tire l'animal sur la sous-zone finale (T-304). Il allume les traînées pendant le
-- vol, joue la gerbe et le son de l'atterrissage, et ramène au spawn un joueur qui n'y est pas revenu de lui-même.
-- Tient aussi les attributs PuissanceMax (d'après NiveauSquat) et PuissanceChoisie (panneau de puissance).
-- Tire enfin, une fois sur MonstresRares.CHANCE, un monstre légendaire à voir pendant le vol (H-058).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Atterrissage = require(Config:WaitForChild("Atterrissage"))
local SautConfig = require(Config:WaitForChild("Saut"))
local RevelationConfig = require(Config:WaitForChild("Revelation"))
local Squat = require(Config:WaitForChild("Squat"))
local Sons = require(Config:WaitForChild("Sons"))
local Textes = require(Config:WaitForChild("Textes"))
local EffetsConfig = require(Config:WaitForChild("Effets"))
local MonstresRares = require(Config:WaitForChild("MonstresRares"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Map = require(Shared:WaitForChild("Util"):WaitForChild("Map"))
local Effets = require(Shared:WaitForChild("Util"):WaitForChild("Effets"))
local Donnees = require(script.Parent.Donnees)
local Personnage = require(script.Parent.Personnage)
local Capture = require(script.Parent.Capture)
local Chaussures = require(script.Parent.Chaussures)
local Enclos = require(script.Parent.Enclos)

local Saut = {}

-- Vol en cours d'un joueur : heures (os.clock) du décollage et de l'atterrissage prévu (allongé par les anneaux),
-- nombre d'anneaux, dernier anneau traversé, anneaux traversés, atterri
type Vol = { debutVol: number, finVol: number, nombre: number, dernier: number, pris: number, atterri: boolean }

local enSaut: { [Player]: Vol } = {} -- du lancer au retour
local apresSaut: { [Player]: number } = {} -- heure (os.clock) jusqu'où le joueur peut rester à son atterrissage

local function puissanceMax(player: Player): number
	local niveau = player:GetAttribute("NiveauSquat") -- posé par T-302 ; niveau 1 en attendant
	return Squat.puissance(if type(niveau) == "number" then niveau else 1)
end

-- Distance du prochain saut, en mètres (Squat.distance)
function Saut.distanceDe(player: Player): number
	return Squat.distance(
		SautConfig.puissanceUtilisee(
			player:GetAttribute("PuissanceChoisie"),
			puissanceMax(player),
			Squat.PUISSANCE_DEPART
		)
	)
end

local function jouerSon(support: BasePart, id: string, volume: number, vitesse: number?)
	local son = Instance.new("Sound")
	son.SoundId = id
	son.Volume = volume
	son.PlaybackSpeed = vitesse or 1
	son.RollOffMaxDistance = 200
	son.Parent = support
	son:Play()
end

-- Fait charger chez le joueur le couloir devant lui pendant la charge et le vol, puis l'atterrissage : le vol va
-- plus vite que le streaming, qui figeait le jeu (« PauseOutsideLoadedArea ») le temps de charger les sous-zones
local function chargerDevant(
	player: Player,
	char: Model,
	e: Vol,
	depart: Vector3,
	arrivees: { Vector3 },
	distance: number
)
	local loin = arrivees[#arrivees]
	local direction = Vector3.new(loin.X - depart.X, 0, loin.Z - depart.Z)
	if direction.Magnitude < 1 then
		return
	end
	local longueur = direction.Magnitude
	direction = direction.Unit
	local vitesse = longueur / SautConfig.dureeVol(distance)
	local avance = math.max(vitesse * SautConfig.CHARGEMENT_AVANCE, SautConfig.CHARGEMENT_AVANCE_MIN)
	local function demander(point: Vector3)
		pcall(player.RequestStreamAroundAsync, player, point, 1)
	end
	task.spawn(function()
		demander(depart + direction * math.min(avance, longueur))
		demander(arrivees[1])
		while enSaut[player] == e and not e.atterri and player.Parent do
			local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
			if root then
				local fait = math.clamp((root.Position - depart):Dot(direction) + avance, 0, longueur + 200)
				demander(depart + direction * fait)
			end
			task.wait(SautConfig.CHARGEMENT_PAS)
		end
	end)
end

local function surLancer(player: Player)
	if enSaut[player] or not Donnees.estCharge(player) then
		return
	end
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local aire = Map.premier("AireSaut") :: BasePart?
	local distance = Saut.distanceDe(player)
	local arrivee, sousZone = Map.atterrissage(distance)
	local ecart = hrp and aire and aire.CFrame:PointToObjectSpace(hrp.Position)
	if
		not (char and ecart and arrivee and aire)
		or math.abs(ecart.X) > aire.Size.X / 2 + SautConfig.MARGE_AIRE
		or math.abs(ecart.Z) > aire.Size.Z / 2 + SautConfig.MARGE_AIRE
	then
		Remotes.SautDepart:FireClient(player, nil)
		return
	end

	-- Anneaux du vol (D-40) : tirés ici, traversés chez le joueur (AnneauSaut), qui allongent la fin du vol
	local anneaux = SautConfig.disposerAnneaux(distance, Random.new())
	local charge = SautConfig.dureeCharge()
	local debutVol = os.clock() + charge
	local e: Vol = {
		debutVol = debutVol,
		finVol = debutVol + SautConfig.dureeVol(distance),
		nombre = #anneaux,
		dernier = 0,
		pris = 0,
		atterri = false,
	}
	enSaut[player] = e
	player:SetAttribute("EnSaut", true)
	-- Arrivée après 0, 1, 2… anneaux, bornée au bout de la map : le joueur ne la calcule pas lui-même, car le
	-- streaming a pu lui décharger l'aire de saut ou les dernières sous-zones (il sortait alors de la map)
	local arrivees = {}
	for n = 0, #anneaux do
		table.insert(arrivees, Map.atterrissage(SautConfig.distanceAvecAnneaux(distance, n)) or arrivee)
	end
	-- Monstre légendaire (H-058) : rien à gagner, seulement à voir. En Studio, l'attribut MonstreForce (nom du monstre)
	-- le force pour l'essayer
	local monstre: string? = nil
	local force = RunService:IsStudio() and player:GetAttribute("MonstreForce")
	if type(force) == "string" and MonstresRares.MONSTRES[force] then
		monstre = force
	elseif Random.new():NextInteger(1, MonstresRares.CHANCE) == 1 then
		monstre = MonstresRares.LISTE[math.random(#MonstresRares.LISTE)]
	end
	Remotes.SautDepart:FireClient(player, arrivee, distance, anneaux, arrivees, monstre)
	chargerDevant(player, char, e, aire.Position, arrivees, distance)

	task.spawn(function()
		task.wait(charge)
		if char.Parent then
			Personnage.majTrainees(player, char, true)
		end
		while os.clock() < e.finVol do
			task.wait()
		end
		-- Atterrissage : distance finale avec les anneaux, puis l'animal est tiré et rangé (T-304)
		e.atterri = true
		local finale = SautConfig.distanceAvecAnneaux(distance, e.pris)
		local point, sousZoneFinale = Map.atterrissage(finale)
		if char.Parent then
			Personnage.majTrainees(player, char, false)
		end
		local echelle = math.clamp(finale / 200, EffetsConfig.SABLE_ECHELLE_MIN, EffetsConfig.SABLE_ECHELLE_MAX)
		-- Gerbe et son de la matière du biome, pour tous les joueurs proches (H-057) ; sable si le biome est inconnu
		local zone = sousZoneFinale and sousZoneFinale:FindFirstAncestor("Zone" .. sousZoneFinale:GetAttribute("Zone"))
		local matiere = Atterrissage.BIOMES[zone and zone:GetAttribute("Biome")]
		jouerSon(
			Effets.jouer("Sable", point or arrivee, echelle, matiere and matiere.couleurs[1]),
			if matiere then Sons.IMPACTS[matiere.son] else Sons.Atterrissage,
			if matiere then matiere.volume * Atterrissage.VOLUME else 1.5,
			matiere and matiere.vitesse
		)
		if player.Parent then
			-- Record en mètres, comme l'affiche le client (Nombres.distance(distance) sans conversion)
			if finale > (player:GetAttribute("Record") or 0) then
				player:SetAttribute("Record", finale)
				local ls = player:FindFirstChild("leaderstats")
				local record = ls and ls:FindFirstChild("Record (m)") :: IntValue?
				if record then
					record.Value = math.floor(finale)
				end
			end
			local capture = Capture.attraper(player, sousZoneFinale or sousZone, Chaussures.numero(player))
			if capture then
				Enclos.ajouter(player, capture)
			end
			Remotes.SautCapture:FireClient(player, capture, finale)
			if monstre then
				local texte =
					string.format(Textes.MONSTRE_ANNONCE, player.DisplayName, MonstresRares.MONSTRES[monstre].nom)
				Remotes.Notif:FireAllClients(texte)
			end
			if not capture then
				Remotes.Notif:FireClient(player, Textes.CAPTURE_RATEE, "erreur")
			end
		end
		-- Le joueur revient seul au spawn après le fondu ; filet : s'il est encore dans le couloir sans avoir relancé,
		-- le serveur l'y ramène (après la plus longue révélation possible de l'animal, T-404)
		task.wait(SautConfig.ATTENTE_ATTERRISSAGE + SautConfig.FONDU)
		if enSaut[player] == e then
			enSaut[player] = nil
		end
		if player.Parent then
			player:SetAttribute("EnSaut", nil)
			-- la surveillance du couloir laisse le joueur à son atterrissage pendant la révélation
			apresSaut[player] = os.clock() + RevelationConfig.dureeMax() + SautConfig.MARGE_SERVEUR + 1
		end
		task.wait(RevelationConfig.dureeMax() + SautConfig.MARGE_SERVEUR)
		local retour = Map.pointRetour()
		local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
		local ligne = aire.Position.X + aire.Size.X / 2
		if retour and root and not enSaut[player] and player.Character == char and root.Position.X > ligne then
			char:PivotTo(CFrame.lookAt(retour + Vector3.new(0, 3, 0), retour + Vector3.new(1, 3, 0)))
		end
	end)
end

-- Anneau traversé (D-40) : accepté pendant le vol, une fois par anneau et dans l'ordre (on peut en sauter). Le gain
-- est borné (tous les anneaux au plus) : un client qui les annonce tous sans les traverser ne gagne que ce maximum.
local function surAnneau(player: Player, n: unknown)
	local e = enSaut[player]
	local maintenant = os.clock()
	if
		not e
		or e.atterri
		or type(n) ~= "number"
		or n ~= math.floor(n)
		or n <= e.dernier
		or n > e.nombre
		or maintenant < e.debutVol
		or maintenant > e.finVol + 0.3
	then
		return
	end
	e.dernier = n
	e.pris += 1
	e.finVol += SautConfig.ANNEAU_TEMPS
end

-- Puissance choisie au panneau : au maximum (ou plus), l'attribut disparaît et le saut suit toujours le maximum
local function surChoix(player: Player, valeur: unknown)
	if type(valeur) ~= "number" or valeur ~= valeur then
		return
	end
	local max = puissanceMax(player)
	player:SetAttribute(
		"PuissanceChoisie",
		if valeur >= max then nil else math.max(math.floor(valeur), Squat.PUISSANCE_DEPART)
	)
end

-- Envoie au joueur le couloir pas à pas, jusqu'à son atterrissage le plus loin possible (Config/Saut, PRECHARGE_*) :
-- chargé peu à peu au spawn plutôt que d'un coup pendant le vol
local function prechargerCouloir(player: Player)
	local fait = 0 -- studs depuis l'aire jusqu'où le couloir a été demandé
	while player.Parent do
		local aire = Map.premier("AireSaut") :: BasePart?
		if aire and player.Character and not enSaut[player] and Donnees.estCharge(player) then
			local ligne = aire.Position.X + aire.Size.X / 2
			local loin =
				Map.atterrissage(SautConfig.distanceAvecAnneaux(Saut.distanceDe(player), SautConfig.ANNEAUX_MAX))
			local cible = if loin then loin.X - ligne + SautConfig.PRECHARGE_MARGE else 0
			if fait < cible then
				fait = math.min(fait + SautConfig.PRECHARGE_PAS, cible)
				local x = ligne + fait
				pcall(player.RequestStreamAroundAsync, player, Vector3.new(x, aire.Position.Y, aire.Position.Z), 2)
				task.wait(SautConfig.PRECHARGE_PAUSE)
				continue
			end
		end
		task.wait(1)
	end
end

local function surJoueur(player: Player)
	local function majMax()
		player:SetAttribute("PuissanceMax", puissanceMax(player))
	end
	majMax()
	player:GetAttributeChangedSignal("NiveauSquat"):Connect(majMax)
	task.spawn(prechargerCouloir, player)
end

-- Surveillance du couloir : un joueur au-delà de la ligne de départ sans être en saut (tombé à pied, apparu là,
-- atterrissage oublié) est ramené au spawn. Les barrières BarriereCouloir empêchent d'y descendre à pied.
local function surveillerCouloir()
	while true do
		task.wait(SautConfig.SURVEILLANCE_COULOIR)
		local aire = Map.premier("AireSaut") :: BasePart?
		local retour = Map.pointRetour()
		if aire and retour then
			local ligne = aire.Position.X + aire.Size.X / 2
			local maintenant = os.clock()
			for _, player in Players:GetPlayers() do
				local char = player.Character
				local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
				if
					char
					and root
					and root.Position.X > ligne
					and not enSaut[player]
					and maintenant > (apresSaut[player] or 0)
				then
					root.AssemblyLinearVelocity = Vector3.zero
					char:PivotTo(CFrame.lookAt(retour + Vector3.new(0, 3, 0), retour + Vector3.new(1, 3, 0)))
				end
			end
		end
	end
end

function Saut.demarrer()
	task.spawn(surveillerCouloir)
	Remotes.LancerSaut.OnServerEvent:Connect(surLancer)
	Remotes.AnneauSaut.OnServerEvent:Connect(surAnneau)
	Remotes.ChoisirPuissance.OnServerEvent:Connect(surChoix)
	Players.PlayerAdded:Connect(surJoueur)
	for _, player in Players:GetPlayers() do
		surJoueur(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		enSaut[player] = nil
		apresSaut[player] = nil
	end)
end

return Saut
