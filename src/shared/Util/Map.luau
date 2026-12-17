-- Map : retrouve les objets de la map par leurs tags (voir la note Contrats), jamais par leur nom ou leur chemin.
-- Les positions sont relues à chaque appel : déplacer une piste ou une planche dans Studio suffit.
-- Côté joueur, le streaming peut décharger une Part lointaine : on garde alors la dernière valeur connue.
local CollectionService = game:GetService("CollectionService")

local Squat = require(script.Parent.Parent:WaitForChild("Config"):WaitForChild("Squat"))

local Map = {}

local MONDE_PAR_DEFAUT = 1

local connu = {} -- [cle] = dernière valeur lue, pour quand la Part n'est pas chargée chez le joueur

-- Monde où se trouve le joueur (attribut « Monde » posé par le futur système de portails, 1 sinon)
function Map.mondeDe(player: Player?): number
	local m = player and player:GetAttribute("Monde")
	return if type(m) == "number" then m else MONDE_PAR_DEFAUT
end

-- Objets portant ce tag, dans le Workspace, et pour ce monde si l'attribut « Monde » est posé
function Map.tous(tag: string, monde: number?): { Instance }
	local liste = {}
	for _, objet in CollectionService:GetTagged(tag) do
		if objet:IsDescendantOf(workspace) then
			local m = objet:GetAttribute("Monde")
			if monde == nil or m == nil or m == monde then
				table.insert(liste, objet)
			end
		end
	end
	return liste
end

-- Premier objet portant ce tag pour ce monde (nil s'il n'existe pas ou n'est pas chargé)
function Map.premier(tag: string, monde: number?): Instance?
	return Map.tous(tag, monde)[1]
end

-- Appelle fn pour chaque objet portant ce tag, présent ou ajouté plus tard (Part chargée par le streaming, copie posée en jeu)
-- Un même objet n'est donné qu'une fois, même s'il sort du Workspace puis y revient.
function Map.surChaque(tag: string, fn: (Instance) -> ())
	local vus = setmetatable({}, { __mode = "k" })
	local function donner(objet: Instance)
		if objet:IsDescendantOf(workspace) and not vus[objet] then
			vus[objet] = true
			task.spawn(fn, objet)
		end
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(donner)
	for _, objet in CollectionService:GetTagged(tag) do
		donner(objet)
	end
end

local function memoriser(cle: string, valeur: any?): any?
	if valeur ~= nil then
		connu[cle] = valeur
	end
	return connu[cle]
end

-- Saut (T-303) -------------------------------------------------------------
-- Point au sol où atterrit un saut de « distance » mètres, dans l'axe de l'aire de saut, et la Part de la sous-zone
-- touchée (attributs Zone et SousZone). Chaque sous-zone compte METRES_SOUS_ZONE mètres, étirés sur sa longueur ; au-delà
-- de la dernière : au bout de celle-ci. Sous-zone absente (streaming) : la plus proche. nil si l'aire n'est pas chargée.
function Map.atterrissage(distance: number): (Vector3?, BasePart?)
	local aire = Map.premier("AireSaut") :: BasePart?
	if not aire then
		return nil, nil
	end
	local rang = math.floor(distance / Squat.METRES_SOUS_ZONE) -- 0 : première sous-zone du couloir
	local cible: BasePart?, rangCible, ecartCible = nil, 0, math.huge
	for _, sz in Map.tous("SousZone") do
		local zone, sous = sz:GetAttribute("Zone"), sz:GetAttribute("SousZone")
		if sz:IsA("BasePart") and type(zone) == "number" and type(sous) == "number" then
			local r = 3 * (zone - 1) + sous - 1
			if math.abs(r - rang) < ecartCible then
				cible, rangCible, ecartCible = sz, r, math.abs(r - rang)
			end
		end
	end
	if not cible then
		return nil, nil
	end
	-- au plus à 2 studs du bout, pour rester sur la sous-zone
	local part = math.clamp(distance / Squat.METRES_SOUS_ZONE - rangCible, 0, 1)
	local x = cible.Position.X - cible.Size.X / 2 + math.min(part * cible.Size.X, cible.Size.X - 2)
	return Vector3.new(x, cible.Position.Y + cible.Size.Y / 2, aire.Position.Z), cible
end

-- Point au sol où le joueur revient après un saut (Part RetourSpawn), nil si elle n'est pas chargée
function Map.pointRetour(): Vector3?
	local retour = Map.premier("RetourSpawn") :: BasePart?
	return memoriser("pointRetour", retour and retour.Position + Vector3.new(0, retour.Size.Y / 2, 0))
end

return Map
