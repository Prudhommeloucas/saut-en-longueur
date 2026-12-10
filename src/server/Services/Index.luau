-- Index : album des espèces trouvées (trouves[espece]["mutation:taille"], rempli par la capture).
--   - Page de zone (Animaux.md) : les huit espèces des rangs 1 à 8 de la zone (modèles d'Assets.Animaux, attributs
--     Zone et Rang) trouvées. « RecupererIndex » (zone) la récompense une fois (pages["zone:N"]) : un coffre de
--     Animaux.COFFRE_INDEX secondes du revenu de l'enclos, et + Animaux.BONUS_INDEX d'argent et de sueur pour
--     toujours (attribut BonusIndex, lu par les services Revenus et Squats). Pas encore la traînée des chaussures.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local IndexConfig = require(Config:WaitForChild("Index"))
local AnimauxConfig = require(Config:WaitForChild("Animaux"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Donnees = require(script.Parent.Donnees)

local Index = {}

local function publier(player: Player)
	local d = Donnees.donnees(player)
	if d then
		Remotes.IndexEtat:FireClient(player, d.index)
	end
end

-- Note une espèce trouvée dans une version ; renvoie vrai si c'est la première fois
function Index.enregistrer(player: Player, espece: string, version: string): boolean
	local d = Donnees.donnees(player)
	if not d then
		return false
	end
	local t = d.index.trouves[espece]
	if not t then
		t = {}
		d.index.trouves[espece] = t
	end
	if t[version] then
		return false
	end
	t[version] = true
	publier(player)
	return true
end

-- Espèces des rangs 1 à 8 de la zone
local function especesZone(zone: number): { string }
	local liste = {}
	for _, m in ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Animaux"):GetChildren() do
		local rang = m:GetAttribute("Rang")
		if m:GetAttribute("Zone") == zone and type(rang) == "number" and rang >= 1 and rang <= 8 then
			table.insert(liste, m.Name)
		end
	end
	return liste
end

-- Attribut BonusIndex : + BONUS_INDEX par page de zone récupérée
local function majBonus(player: Player, d)
	local n = 0
	for z in IndexConfig.ZONES do
		if d.index.pages["zone:" .. z] then
			n += 1
		end
	end
	player:SetAttribute("BonusIndex", n * AnimauxConfig.BONUS_INDEX)
end

-- Récompense de la page de la zone, si elle est complète et pas encore récupérée
local function recuperer(player: Player, zone: unknown)
	local d = Donnees.donnees(player)
	if not (d and type(zone) == "number" and IndexConfig.ZONES[zone]) or d.index.pages["zone:" .. zone] then
		return
	end
	local especes = especesZone(zone)
	if #especes < 8 then
		return
	end
	for _, e in especes do
		if not d.index.trouves[e] then
			return
		end
	end
	d.index.pages["zone:" .. zone] = true
	majBonus(player, d)
	local revenu = player:GetAttribute("RevenuParSeconde")
	local coffre = math.floor((if type(revenu) == "number" then revenu else 0) * AnimauxConfig.COFFRE_INDEX)
	local ls = player:FindFirstChild("leaderstats")
	local argent = ls and ls:FindFirstChild("Argent")
	if coffre > 0 and argent and argent:IsA("NumberValue") then
		argent.Value += coffre
		Remotes.VenteFaite:FireClient(player, coffre, 0) -- son de caisse et « +$… »
	end
	publier(player)
end

function Index.demarrer()
	Donnees.auChargement(function(player)
		local d = Donnees.donnees(player)
		if d then
			majBonus(player, d)
		end
		publier(player)
	end)
	Remotes.RecupererIndex.OnServerEvent:Connect(recuperer)
end

return Index
