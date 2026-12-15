-- Map : retrouve les objets de la map par leurs tags (voir la note Contrats), jamais par leur nom ou leur chemin.
-- Les positions sont relues à chaque appel : déplacer une piste ou une planche dans Studio suffit.
-- Côté joueur, le streaming peut décharger une Part lointaine : on garde alors la dernière valeur connue.
local CollectionService = game:GetService("CollectionService")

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
-- Point au sol où atterrit un saut de « distance » studs depuis la ligne de départ (bord +X de l'aire de saut),
-- dans l'axe de l'aire, sur la sous-zone qu'il touche (au-delà de la dernière : au bout de celle-ci).
-- Renvoie aussi la Part de la sous-zone (attributs Zone et SousZone). nil si l'aire n'est pas chargée.
function Map.atterrissage(distance: number): (Vector3?, BasePart?)
	local aire = Map.premier("AireSaut") :: BasePart?
	if not aire then
		return nil, nil
	end
	local x = aire.Position.X + aire.Size.X / 2 + distance
	local cible, derniere, finDerniere = nil, nil, -math.huge
	local proche, ecartProche = nil, math.huge
	for _, sz in Map.tous("SousZone") do
		if sz:IsA("BasePart") then
			local debut, fin = sz.Position.X - sz.Size.X / 2, sz.Position.X + sz.Size.X / 2
			if x >= debut and x < fin then
				cible = sz
			end
			if fin > finDerniere then
				derniere, finDerniere = sz, fin
			end
			local ecart = math.max(debut - x, x - fin, 0)
			if ecart < ecartProche then
				proche, ecartProche = sz, ecart
			end
		end
	end
	if not cible then
		if not derniere then
			return nil, nil
		end
		if x >= finDerniere then
			-- au-delà du bout du couloir : au bout de la dernière sous-zone
			cible, x = derniere, finDerniere - 2
		else
			-- dans un trou entre deux sous-zones (T-308 : un trou de 2 studs avant 3-3 donnait des animaux de 20-3) :
			-- la sous-zone la plus proche
			cible = proche
		end
	end
	return Vector3.new(x, cible.Position.Y + cible.Size.Y / 2, aire.Position.Z), cible
end

-- Point au sol où le joueur revient après un saut (Part RetourSpawn), nil si elle n'est pas chargée
function Map.pointRetour(): Vector3?
	local retour = Map.premier("RetourSpawn") :: BasePart?
	return memoriser("pointRetour", retour and retour.Position + Vector3.new(0, retour.Size.Y / 2, 0))
end

return Map
