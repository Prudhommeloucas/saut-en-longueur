-- Saut (T-303) : le serveur décide. Au clic sur la jauge, il vérifie que le joueur est sur l'aire de saut, prend
-- la puissance choisie (la jauge n'y change rien, D-27) et calcule le point et la sous-zone d'atterrissage ; le joueur
-- joue l'élan et le vol (contrôleur Saut). Le serveur allume les traînées pendant le vol, joue la gerbe et le son de
-- l'atterrissage, et ramène au spawn un joueur qui n'y est pas revenu de lui-même.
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

local enSaut = {} -- [player] = true du lancer au retour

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

	enSaut[player] = true
	player:SetAttribute("EnSaut", true)
	-- L'animal est tiré et rangé dès le lancer (T-304) : un joueur qui part en plein vol le garde
	local capture = Capture.attraper(player, sousZone, Chaussures.numero(player))
	if capture then
		Enclos.ajouter(player, capture)
	end
	Remotes.SautDepart:FireClient(player, arrivee, distance, capture)

	local vol = SautConfig.dureeVol(distance)
	local charge = SautConfig.dureeCharge()
	task.delay(charge, function()
		if char.Parent then
			Personnage.majTrainees(player, char, true)
		end
	end)
	task.delay(charge + vol, function()
		if char.Parent then
			Personnage.majTrainees(player, char, false)
		end
		local echelle = math.clamp(distance / 200, EffetsConfig.SABLE_ECHELLE_MIN, EffetsConfig.SABLE_ECHELLE_MAX)
		jouerSon(Effets.jouer("Sable", arrivee, echelle), Sons.Atterrissage, 1.5)
		if not capture and player.Parent then
			Remotes.Notif:FireClient(player, Textes.CAPTURE_RATEE)
		end
	end)
	-- Le joueur revient seul au spawn après le fondu ; filet : s'il est encore dans le couloir sans avoir relancé,
	-- le serveur l'y ramène
	local fin = charge + vol + SautConfig.ATTENTE_ATTERRISSAGE + SautConfig.FONDU
	task.delay(fin, function()
		enSaut[player] = nil
		if player.Parent then
			player:SetAttribute("EnSaut", nil)
		end
	end)
	-- (après la plus longue révélation possible de l'animal, T-404)
	task.delay(fin + RevelationConfig.dureeMax() + SautConfig.MARGE_SERVEUR, function()
		local retour = Map.pointRetour()
		local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
		local ligne = aire.Position.X + aire.Size.X / 2
		if retour and root and not enSaut[player] and player.Character == char and root.Position.X > ligne then
			char:PivotTo(CFrame.lookAt(retour + Vector3.new(0, 3, 0), retour + Vector3.new(1, 3, 0)))
		end
	end)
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

function Saut.demarrer()
	Remotes.LancerSaut.OnServerEvent:Connect(surLancer)
	Remotes.ChoisirPuissance.OnServerEvent:Connect(surChoix)
	Players.PlayerAdded:Connect(surJoueur)
	for _, player in Players:GetPlayers() do
		surJoueur(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		enSaut[player] = nil
	end)
end

return Saut
