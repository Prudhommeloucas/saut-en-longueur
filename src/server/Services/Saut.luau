-- Saut (T-303) : le serveur décide. Au clic sur la jauge, il vérifie que le joueur est sur l'aire de saut, prend
-- la puissance choisie (la jauge n'y change rien, D-27), calcule la distance de base et tire les anneaux du vol
-- (D-40) ; le joueur joue l'élan et le vol (contrôleur Saut) et annonce les anneaux qu'il traverse, qui allongent le
-- saut. À l'atterrissage, le serveur tire l'animal sur la sous-zone finale (T-304). Il allume les traînées pendant le
-- vol, joue la gerbe et le son de l'atterrissage, et ramène au spawn un joueur qui n'y est pas revenu de lui-même.
-- Tient aussi les attributs PuissanceMax (d'après NiveauSquat) et PuissanceChoisie (panneau de puissance).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local SautConfig = require(Config:WaitForChild("Saut"))
local RevelationConfig = require(Config:WaitForChild("Revelation"))
local Squat = require(Config:WaitForChild("Squat"))
local Sons = require(Config:WaitForChild("Sons"))
local Textes = require(Config:WaitForChild("Textes"))
local EffetsConfig = require(Config:WaitForChild("Effets"))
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

-- Distance du prochain saut, en studs
function Saut.distanceDe(player: Player): number
	return Squat.distance(
		SautConfig.puissanceUtilisee(
			player:GetAttribute("PuissanceChoisie"),
			puissanceMax(player),
			Squat.PUISSANCE_DEPART
		)
	)
end

local function jouerSon(support: BasePart, id: string, volume: number)
	local son = Instance.new("Sound")
	son.SoundId = id
	son.Volume = volume
	son.RollOffMaxDistance = 200
	son.Parent = support
	son:Play()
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
	Remotes.SautDepart:FireClient(player, arrivee, distance, anneaux, arrivees)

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
		jouerSon(Effets.jouer("Sable", point or arrivee, echelle), Sons.Atterrissage, 1.5)
		if player.Parent then
			-- Record : 1 stud = 1 m, comme l'affiche le client (Nombres.distance(distance) sans conversion)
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
		end
		-- la surveillance du couloir laisse le joueur à son atterrissage pendant la révélation
		apresSaut[player] = os.clock() + RevelationConfig.dureeMax() + SautConfig.MARGE_SERVEUR + 1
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

local function surJoueur(player: Player)
	local function majMax()
		player:SetAttribute("PuissanceMax", puissanceMax(player))
	end
	majMax()
	player:GetAttributeChangedSignal("NiveauSquat"):Connect(majMax)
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
