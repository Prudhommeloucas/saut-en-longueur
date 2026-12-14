-- Chaussures (T-306, partie chaussures) : achat et port des paires au stand de chaussures de son enclos.
-- Voir Conception/Chaussures.md et Config/Chaussures.
--   - Le profil garde chaussures.possede ([id] = true) et chaussures.porte (id) ; la paire de départ est donnée
--     à tous (modèle de profil).
--   - L'attribut « Chaussures » du joueur est la paire portée : Personnage la pose aux deux pieds, la capture
--     (T-304) la lira pour le tirage.
--   - L'écran du stand (contrôleur Chaussures) envoie « AcheterChaussures » et « PorterChaussures » ; le serveur
--     vérifie la paire, l'ordre d'achat, les pièces et que le joueur est à son stand. Une paire achetée est portée
--     tout de suite.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"):WaitForChild("Chaussures"))
local Textes = require(Shared:WaitForChild("Config"):WaitForChild("Textes"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Nombres = require(Shared:WaitForChild("Util"):WaitForChild("Nombres"))
local Effets = require(Shared:WaitForChild("Util"):WaitForChild("Effets"))
local Donnees = require(script.Parent.Donnees)
local Personnage = require(script.Parent.Personnage)
local Enclos = require(script.Parent.Enclos)

local Chaussures = {}

local derniereDemande: { [Player]: number } = {}

local function notif(player: Player, message: string, genre: string?)
	Remotes.Notif:FireClient(player, message, genre)
end

-- Données de chaussures du joueur, remises en état si besoin (paire de départ possédée, paire portée valide)
local function etat(player: Player)
	local data = Donnees.donnees(player)
	if not data then
		return nil
	end
	local c = data.chaussures
	c.possede[Config.DEPART] = true
	if not (type(c.porte) == "string" and c.possede[c.porte] and Config.PARID[c.porte]) then
		c.porte = Config.DEPART
	end
	return c
end

-- Recopie la paire portée dans l'attribut, rhabille le personnage et prévient l'écran du joueur
local function appliquer(player: Player)
	local c = etat(player)
	if not c then
		return
	end
	if player:GetAttribute("Chaussures") ~= c.porte then
		player:SetAttribute("Chaussures", c.porte)
		Personnage.equiperVisuels(player)
	end
	Remotes.ChaussuresEtat:FireClient(player, { possede = c.possede, porte = c.porte })
end

-- Anneau (« ZoneInteraction ») du stand de chaussures de l'enclos du joueur
local function zoneDuStand(player: Player): BasePart?
	local numero = Enclos.numero(player)
	if not numero then
		return nil
	end
	for _, stand in CollectionService:GetTagged("StandChaussures") do
		if stand:GetAttribute("Enclos") == numero and stand:IsDescendantOf(workspace) then
			local zone = stand:FindFirstChild("ZoneInteraction", true)
			return if zone and zone:IsA("BasePart") then zone else nil
		end
	end
	return nil
end

-- Vrai si le joueur est sur l'anneau de son stand (à DISTANCE_STAND près)
local function aSonStand(player: Player): boolean
	local zone = zoneDuStand(player)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not (zone and hrp) then
		return false
	end
	local rayon = math.max(zone.Size.X, zone.Size.Y, zone.Size.Z) / 2
	local ecart = hrp.Position - zone.Position
	return Vector3.new(ecart.X, 0, ecart.Z).Magnitude <= rayon + Config.DISTANCE_STAND and math.abs(ecart.Y) < 12
end

-- Vrai si la demande peut être traitée (anti-répétition)
local function accepter(player: Player): boolean
	local maintenant = os.clock()
	if maintenant - (derniereDemande[player] or 0) < Config.DELAI then
		return false
	end
	derniereDemande[player] = maintenant
	return true
end

function Chaussures.acheter(player: Player, id: unknown)
	local c = etat(player)
	local paire = type(id) == "string" and Config.PARID[id]
	if not (c and paire and accepter(player)) then
		return
	end
	if c.possede[paire.id] then
		Chaussures.porter(player, paire.id)
		return
	end
	if not aSonStand(player) then
		notif(player, Textes.CHAUSSURES_LOIN, "erreur")
		return
	end
	local numero = Config.NUMERO[paire.id]
	local precedente = Config.PAIRES[numero - 1]
	if Config.DANS_L_ORDRE and precedente and not c.possede[precedente.id] then
		notif(player, string.format(Textes.CHAUSSURES_AVANT, precedente.nom), "erreur")
		return
	end
	local ls = player:FindFirstChild("leaderstats")
	local pieces = ls and ls:FindFirstChild("Argent") :: NumberValue?
	if not pieces then
		return
	end
	if pieces.Value < paire.prix then
		notif(
			player,
			string.format(Textes.OBJET_MANQUE, Nombres.abreger(paire.prix - pieces.Value), paire.nom),
			"erreur"
		)
		return
	end
	pieces.Value -= paire.prix
	c.possede[paire.id] = true
	c.porte = paire.id
	appliquer(player)
	notif(player, string.format(Textes.CHAUSSURES_ACHETEE, paire.nom))
	local zone = zoneDuStand(player)
	if zone then
		Effets.jouer("Confettis", zone.Position + Vector3.new(0, 5, 0))
	end
end

function Chaussures.porter(player: Player, id: unknown)
	local c = etat(player)
	local paire = type(id) == "string" and Config.PARID[id]
	if not (c and paire and c.possede[paire.id]) or c.porte == paire.id then
		return
	end
	c.porte = paire.id
	appliquer(player)
	notif(player, string.format(Textes.CHAUSSURES_PORTEE_NOTIF, paire.nom))
end

---------------------------------------------------------------- Pour les autres services

-- Identifiant de la paire portée par le joueur
function Chaussures.portee(player: Player): string
	local c = etat(player)
	return if c then c.porte else Config.DEPART
end

-- Numéro (1, 2…) de la paire portée : comparé à celui de la sous-zone pour le tirage (T-304)
function Chaussures.numero(player: Player): number
	return Config.NUMERO[Chaussures.portee(player)] or 1
end

function Chaussures.demarrer()
	Donnees.auChargement(appliquer)
	Players.PlayerRemoving:Connect(function(player)
		derniereDemande[player] = nil
	end)
	Remotes.AcheterChaussures.OnServerEvent:Connect(Chaussures.acheter)
	Remotes.PorterChaussures.OnServerEvent:Connect(function(player, id)
		if accepter(player) then
			Chaussures.porter(player, id)
		end
	end)
	-- L'écran redemande l'état à son ouverture (il a pu manquer celui du chargement)
	Remotes.DemanderChaussures.OnServerEvent:Connect(function(player)
		if Donnees.estCharge(player) then
			local c = etat(player)
			Remotes.ChaussuresEtat:FireClient(player, { possede = c.possede, porte = c.porte })
		end
	end)
end

return Chaussures
