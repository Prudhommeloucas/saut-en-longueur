--!nocheck
-- Optimisation de la map (H-023, 2026-12-22, P3, demande de Mathieu : « que ça beugue moins sans que ça se voie »).
-- Rien ne change à l'écran :
--   1. Textures (damier, studs) retirées des faces entièrement cachées : face collée contre une autre pièce opaque
--      et fixe de la map (échantillonnée en 5 × 5 points juste devant la face). Mesuré le 2026-12-22 : 4 622 sur 12 644.
--   2. Pas d'ombre pour les pièces très fines (coulures d'herbe, bandes posées à plat) ni minuscules : leur ombre
--      tombe sous elles ou fait moins d'un stud.
--   3. CanTouch à false sur les pièces sans collision : aucun code ne lit Touched sur la map.
-- Seuls Map.Spawn, Map.Couloir et Map.Stands sont traités. Les enclos sont laissés : leurs clôtures changent quand
-- l'enclos s'agrandit et les stands de chaussures ne sont montrés qu'au propriétaire, une face qu'ils cachent peut
-- donc réapparaître. Les animaux et les vitrines ne sont pas touchés.
-- À relancer après `map.luau`, `decor/99_placement.luau` ou toute reconstruction d'une partie de la map.
--
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer ne refait que ce qui reste à faire.

local ChangeHistoryService = game:GetService("ChangeHistoryService")
local Map = workspace:WaitForChild("Map")
local RACINES = { Map:WaitForChild("Spawn"), Map:WaitForChild("Couloir"), Map:WaitForChild("Stands") }

local FINE = 0.25 -- plus petite dimension sous laquelle une pièce n'a plus d'ombre (studs)
local MINUSCULE = 0.6 -- plus grande dimension sous laquelle une pièce n'a plus d'ombre (studs)

local enregistrement = ChangeHistoryService:TryBeginRecording("Optimisation de la map (H-023)")

local params = OverlapParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = RACINES

local NORMALES = {
	Top = Vector3.yAxis,
	Bottom = -Vector3.yAxis,
	Right = Vector3.xAxis,
	Left = -Vector3.xAxis,
	Back = Vector3.zAxis,
	Front = -Vector3.zAxis,
}

-- Le point est-il dans une autre pièce opaque, pleine et en bloc ?
local function couvert(point: Vector3, soi: BasePart): boolean
	for _, q in workspace:GetPartBoundsInRadius(point, 0.01, params) do
		if q ~= soi and q.Transparency == 0 and q:IsA("Part") and q.Shape == Enum.PartType.Block then
			local l = q.CFrame:PointToObjectSpace(point)
			local h = q.Size / 2
			if math.abs(l.X) <= h.X + 0.01 and math.abs(l.Y) <= h.Y + 0.01 and math.abs(l.Z) <= h.Z + 0.01 then
				return true
			end
		end
	end
	return false
end

local function faceCachee(p: BasePart, face: Enum.NormalId): boolean
	local n = NORMALES[face.Name]
	local h = p.Size / 2
	local a1, a2
	if n.Y ~= 0 then
		a1, a2 = Vector3.xAxis, Vector3.zAxis
	elseif n.X ~= 0 then
		a1, a2 = Vector3.yAxis, Vector3.zAxis
	else
		a1, a2 = Vector3.xAxis, Vector3.yAxis
	end
	local e1, e2 = math.abs(a1:Dot(h)), math.abs(a2:Dot(h))
	local avant = math.abs(n:Dot(h)) + 0.05
	for i = -2, 2 do
		for j = -2, 2 do
			local local_ = n * avant + a1 * (e1 * i / 2.05) + a2 * (e2 * j / 2.05)
			if not couvert(p.CFrame:PointToWorldSpace(local_), p) then
				return false
			end
		end
	end
	return true
end

local textures, ombres, contacts, vus = 0, 0, 0, 0
for _, racine in RACINES do
	for _, d in racine:GetDescendants() do
		if d:IsA("Texture") and d.Parent:IsA("BasePart") then
			if faceCachee(d.Parent, d.Face) then
				d:Destroy()
				textures += 1
			end
		elseif d:IsA("BasePart") then
			local s = d.Size
			if d.CastShadow and (math.min(s.X, s.Y, s.Z) <= FINE or math.max(s.X, s.Y, s.Z) <= MINUSCULE) then
				d.CastShadow = false
				ombres += 1
			end
			if d.CanTouch and not d.CanCollide then
				d.CanTouch = false
				contacts += 1
			end
		end
		vus += 1
		if vus % 3000 == 0 then
			task.wait()
		end
	end
end

if enregistrement then
	ChangeHistoryService:FinishRecording(enregistrement, Enum.FinishRecordingOperation.Commit)
end
return ("Map optimisée : %d textures cachées retirées, %d pièces sans ombre, %d sans contact"):format(
	textures,
	ombres,
	contacts
)
