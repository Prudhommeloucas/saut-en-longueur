-- Clôtures : pose une clôture le long d'une ligne brisée, avec les modèles de ServerStorage.Clotures.<Style>
-- (construits par assets/plans/clotures.luau, voir Réalisation/Contrats.md) :
--   - « Poteau » : pivot au sol, au centre du poteau ;
--   - « Travee » : PAS studs de long, pivot au sol au centre du poteau de départ, le long de +X.
-- Une travée plus courte que PAS est resserrée : ses Parts glissent le long de X et ses « Lisse » raccourcissent.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Enclos"))

local Clotures = {}

local function poserPoteau(modele: Model, ref: Model, cf: CFrame)
	local p = ref:Clone()
	p:PivotTo(cf)
	p.Parent = modele
end

local function poserTravee(modele: Model, ref: Model, cf: CFrame, longueur: number)
	local t = ref:Clone()
	local k = longueur / Config.PAS
	-- Le modèle de référence a son pivot à l'origine : les positions de ses Parts sont dans son repère
	local origine = t:GetPivot()
	for _, d in t:GetDescendants() do
		if d:IsA("BasePart") then
			local rel = origine:ToObjectSpace(d.CFrame)
			if d.Name == "Lisse" then
				d.Size = Vector3.new(d.Size.X * k, d.Size.Y, d.Size.Z)
			end
			d.CFrame = origine * (CFrame.new(rel.X * k - rel.X, 0, 0) * rel)
		end
	end
	t:PivotTo(cf)
	t.Parent = modele
end

-- Construit la clôture du style donné le long des points (au sol, dans l'ordre) : un poteau à chaque point,
-- puis tous les PAS studs au plus. Renvoie le Model « Cloture » (attributs Style et Niveau), ou nil si le style
-- manque dans ServerStorage.
function Clotures.construire(style: string, points: { Vector3 }, parent: Instance): Model?
	local dossier = ServerStorage:FindFirstChild("Clotures")
	local refs = dossier and dossier:FindFirstChild(style)
	local refPoteau = refs and refs:FindFirstChild("Poteau")
	local refTravee = refs and refs:FindFirstChild("Travee")
	if not (refPoteau and refTravee) then
		warn("[Clotures] style absent de ServerStorage.Clotures : " .. style)
		return nil
	end
	local m = Instance.new("Model")
	m.Name = "Cloture"
	m:SetAttribute("Style", style)
	m:SetAttribute("Niveau", refs:GetAttribute("Niveau"))
	for i, a in points do
		local b = points[i + 1]
		local d = (if b then b - a else a - points[i - 1]) * Vector3.new(1, 0, 1)
		poserPoteau(m, refPoteau, CFrame.fromMatrix(a, d.Unit, Vector3.yAxis))
		if b then
			local nb = math.max(1, math.ceil(d.Magnitude / Config.PAS - 1e-6))
			local longueur = d.Magnitude / nb
			for k = 0, nb - 1 do
				local cf = CFrame.fromMatrix(a + d.Unit * longueur * k, d.Unit, Vector3.yAxis)
				poserTravee(m, refTravee, cf, longueur)
				if k > 0 then
					poserPoteau(m, refPoteau, cf)
				end
			end
		end
	end
	m.Parent = parent
	return m
end

return Clotures
