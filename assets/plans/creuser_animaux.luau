--!nocheck
-- Creuser les animaux (H-024, 2026-12-22, P3, demande de Mathieu) : retire les pièces entièrement cachées à
-- l'intérieur d'un animal, sans que ça se voie, ni à l'arrêt ni en promenade.
--   - Une pièce part si chacune de ses faces est couverte, point par point (grille d'au plus 9 × 9, un pas d'un
--     demi-stud), par d'autres pièces opaques en bloc **de la même articulation** : la promenade fait bouger chaque
--     articulation à part (`GestesAnimaux.reconnaitre`), une pièce cachée par la patte à l'arrêt pourrait se montrer
--     quand la patte bouge. Les pièces retirées ne servent plus à couvrir les suivantes (pas de trou).
--   - Jamais retirées : `Corps`, la PrimaryPart, `Tete`, les yeux et reflets (`Oeil…`, `Reflet…`), les pièces qui
--     portent quelque chose (attaches, effets, soudures).
--   - Contrôle : `reconnaitre` est relancé sans les pièces retirées ; si une seule pièce restante change
--     d'articulation, de côté ou de rang dans sa chaîne, rien n'est retiré de cet animal.
--   - Limite : sous les mutations translucides (Cristal, Émeraude), l'intérieur se voyait à travers le verre ; creusé,
--     l'animal y paraît plus net (plus de blocs fantômes dedans).
-- Gains : moins de pièces à dessiner et, surtout, moins de pièces que la promenade replace à chaque image.
--
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Donne `_G.Creuser(modele, appliquer)` : rend le
-- nombre de pièces retirables (et les retire si `appliquer`). Sans rien toucher, la fin du fichier essaie les zones
-- de `ZONES` sur des copies rangées dans `Workspace.EssaiCreuser`, loin de la map.
-- Assets.Animaux appartient à T-410 (KHALDI) : ne le creuser qu'avec son accord, anciens modèles gardés de côté.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Gestes = require(StarterPlayer.StarterPlayerScripts:WaitForChild("Client"):WaitForChild("GestesAnimaux"))

local PAS = 0.5 -- écart entre deux points d'une face (studs, à l'échelle du modèle)
local POINTS_MAX = 9 -- points au plus par côté de face
local DEVANT = 0.05 -- distance des points devant la face (studs)

local FACES = { Vector3.xAxis, -Vector3.xAxis, Vector3.yAxis, -Vector3.yAxis, Vector3.zAxis, -Vector3.zAxis }

local function protegee(p: BasePart, modele: Model): boolean
	local nom = p.Name
	return p == modele.PrimaryPart
		or nom == "Corps"
		or nom == "Tete"
		or string.sub(nom, 1, 4) == "Oeil"
		or string.sub(nom, 1, 6) == "Reflet"
		or #p:GetChildren() > 0
end

local function couvrante(q: BasePart): boolean
	return q:IsA("Part") and q.Shape == Enum.PartType.Block and q.Transparency == 0
end

local function dedans(q: BasePart, point: Vector3): boolean
	local l = q.CFrame:PointToObjectSpace(point)
	local h = q.Size / 2
	return math.abs(l.X) < h.X and math.abs(l.Y) < h.Y and math.abs(l.Z) < h.Z
end

-- Boîte alignée sur les axes du monde, pour trier vite les pièces voisines
local function boite(p: BasePart): (Vector3, Vector3)
	local cf, h = p.CFrame, p.Size / 2
	local e = Vector3.new(
		math.abs(cf.RightVector.X) * h.X + math.abs(cf.UpVector.X) * h.Y + math.abs(cf.LookVector.X) * h.Z,
		math.abs(cf.RightVector.Y) * h.X + math.abs(cf.UpVector.Y) * h.Y + math.abs(cf.LookVector.Y) * h.Z,
		math.abs(cf.RightVector.Z) * h.X + math.abs(cf.UpVector.Z) * h.Y + math.abs(cf.LookVector.Z) * h.Z
	)
	return cf.Position - e, cf.Position + e
end

local function cachee(p: BasePart, voisines: { BasePart }): boolean
	local h = p.Size / 2
	for _, n in FACES do
		local a1 = if n.X ~= 0 then Vector3.yAxis else Vector3.xAxis
		local a2 = if n.Z ~= 0 then Vector3.yAxis else Vector3.zAxis
		if n.Y ~= 0 then
			a1, a2 = Vector3.xAxis, Vector3.zAxis
		end
		local e1, e2 = math.abs(a1:Dot(h)), math.abs(a2:Dot(h))
		local k1 = math.clamp(math.ceil(2 * e1 / PAS), 1, POINTS_MAX - 1)
		local k2 = math.clamp(math.ceil(2 * e2 / PAS), 1, POINTS_MAX - 1)
		local avant = n * (math.abs(n:Dot(h)) + DEVANT)
		for i = 0, k1 do
			for j = 0, k2 do
				local l = avant + a1 * (e1 * 0.98 * (2 * i / k1 - 1)) + a2 * (e2 * 0.98 * (2 * j / k2 - 1))
				local point = p.CFrame:PointToWorldSpace(l)
				local ok = false
				for _, q in voisines do
					if dedans(q, point) then
						ok = true
						break
					end
				end
				if not ok then
					return false
				end
			end
		end
	end
	return true
end

local function reconnaitre(modele: Model, parts: { BasePart })
	local pivot = modele:GetPivot()
	local places = {}
	for _, p in parts do
		places[p] = pivot:ToObjectSpace(p.CFrame)
	end
	local _, taille = modele:GetBoundingBox()
	return Gestes.reconnaitre(parts, places, taille.Y, tostring(modele:GetAttribute("Espece") or modele.Name))
end

local function signature(noeud): string
	if not noeud then
		return "corps"
	end
	return ("%s/%d/%d/%s/%d"):format(noeud.sorte, noeud.cote, noeud.rang, tostring(noeud.avant), noeud.nombre)
end

-- Rend le nombre de pièces retirables (retirées si appliquer), et la raison si l'animal est laissé tel quel
function _G.Creuser(modele: Model, appliquer: boolean?): (number, string?)
	local parts: { BasePart } = {}
	for _, d in modele:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(parts, d)
		end
	end
	local rig = reconnaitre(modele, parts)
	local membre: { [BasePart]: any } = {}
	local avant: { [BasePart]: string } = {}
	for i, p in parts do
		membre[p] = rig.membre[i]
		avant[p] = signature(rig.membre[i])
	end
	local mins, maxs = {}, {}
	for _, p in parts do
		mins[p], maxs[p] = boite(p)
	end
	-- les plus petites d'abord : elles sont le plus souvent noyées dans les grosses
	local ordre = table.clone(parts)
	table.sort(ordre, function(a, b)
		return a.Size.X * a.Size.Y * a.Size.Z < b.Size.X * b.Size.Y * b.Size.Z
	end)
	local retirees: { [BasePart]: boolean } = {}
	local liste: { BasePart } = {}
	for _, p in ordre do
		if not protegee(p, modele) then
			local lo, hi = mins[p] - Vector3.one * 0.1, maxs[p] + Vector3.one * 0.1
			local voisines = {}
			for _, q in parts do
				if
					q ~= p
					and not retirees[q]
					and membre[q] == membre[p]
					and couvrante(q)
					and mins[q].X < hi.X
					and maxs[q].X > lo.X
					and mins[q].Y < hi.Y
					and maxs[q].Y > lo.Y
					and mins[q].Z < hi.Z
					and maxs[q].Z > lo.Z
				then
					table.insert(voisines, q)
				end
			end
			if #voisines > 0 and cachee(p, voisines) then
				retirees[p] = true
				table.insert(liste, p)
			end
		end
	end
	if #liste == 0 then
		return 0
	end
	-- la promenade doit reconnaître l'animal exactement pareil sans ces pièces
	local restantes = {}
	for _, p in parts do
		if not retirees[p] then
			table.insert(restantes, p)
		end
	end
	local apres = reconnaitre(modele, restantes)
	for i, p in restantes do
		if signature(apres.membre[i]) ~= avant[p] then
			return 0, ("articulation changée (%s : %s → %s)"):format(p.Name, avant[p], signature(apres.membre[i]))
		end
	end
	if appliquer then
		for _, p in liste do
			p:Destroy()
		end
	end
	return #liste
end

-- Essai sur des copies (n'écrit rien dans Assets.Animaux)
local ZONES = { 6, 7, 11, 12, 14, 17, 18, 20 }
local dossier = workspace:FindFirstChild("EssaiCreuser")
if dossier then
	dossier:Destroy()
end
dossier = Instance.new("Folder")
dossier.Name = "EssaiCreuser"
dossier.Parent = workspace
local garder = {}
for _, z in ZONES do
	garder[z] = true
end
local total, retire, laisses, lignes = 0, 0, {}, {}
local x = 0
for _, source in ReplicatedStorage.Assets.Animaux:GetChildren() do
	if source:IsA("Model") and garder[source:GetAttribute("Zone")] then
		local m = source:Clone()
		local n0 = 0
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") then
				n0 += 1
			end
		end
		local n, raison = _G.Creuser(m, true)
		total += n0
		retire += n
		if raison then
			table.insert(laisses, m.Name .. " : " .. raison)
		end
		table.insert(lignes, ("%s %d → %d"):format(m.Name, n0, n0 - n))
		m:PivotTo(CFrame.new(12000 + x, 500, 12000))
		x += 40
		m.Parent = dossier
		task.wait()
	end
end
return ("Essai zones %s : %d pièces → %d (%d retirées, %.0f %%)\nLaissés : %s\n%s"):format(
	table.concat(ZONES, ", "),
	total,
	total - retire,
	retire,
	100 * retire / math.max(1, total),
	if #laisses > 0 then table.concat(laisses, " ; ") else "aucun",
	table.concat(lignes, ", ")
)
