--!nocheck
-- Déco du spawn (H-022, 2026-12-22, P3, demande de Mathieu) : arbres, buissons, fleurs, rochers et souches de la
-- plaine (les modèles de `ServerStorage.Decor.Plaine`, ceux du décor de la zone 1) posés là où ils ne gênent pas :
--   - sur les corniches d'herbe à mi-hauteur des murs (nord, sud, ouest, et les deux pans est autour de l'ouverture) ;
--   - en haut des murs, de grands arbres espacés, vus de loin ;
--   - au sol, seulement derrière les enclos (bande de 8 studs contre le mur ouest) et deux peupliers aux coins est,
--     à côté des panneaux de classement (H-026). Le passage devant les enclos, les stands et l'aire de saut restent vides.
-- Revient sur « pas de décor au spawn » (choix de KHALDI, 2026-12-02) à la demande de Mathieu.
-- Purement visuel : CanCollide, CanQuery et CanTouch à false, aucun code ne le lit. Tirage fixe (graine) : relancer
-- refait exactement la même déco.
--
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace tout. Construit :
--   Workspace.Map.Spawn.Decor (Folder) : Models nommés par leur type (ArbreRond, Buisson, Fleurs…).

local Map = workspace:WaitForChild("Map")
local Spawn = Map:WaitForChild("Spawn")
local modeles = game:GetService("ServerStorage"):WaitForChild("Decor"):WaitForChild("Plaine")

local SOL = 22 -- dessus du sol du spawn
local CORNICHE = 45 -- dessus de l'herbe de l'étage bas des murs
local SOMMET = 90 -- dessus de l'herbe de l'étage haut

local hasard = Random.new(2212)

local ancien = Spawn:FindFirstChild("Decor")
if ancien then
	ancien:Destroy()
end
local dossier = Instance.new("Folder")
dossier.Name = "Decor"

-- Pose un modèle, bas de sa boîte sur `y`, tourné au hasard
local function poser(nom: string, x: number, y: number, z: number, echelle: number)
	local source = modeles:FindFirstChild(nom)
	if not source then
		warn("modèle manquant : " .. nom)
		return
	end
	local m = source:Clone()
	m:ScaleTo(m:GetScale() * echelle * hasard:NextNumber(0.9, 1.1))
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
		end
	end
	m:PivotTo(CFrame.new(x, y, z) * CFrame.Angles(0, hasard:NextNumber(0, math.pi * 2), 0))
	local boite, taille = m:GetBoundingBox()
	m:PivotTo(m:GetPivot() + Vector3.new(0, y - (boite.Y - taille.Y / 2), 0))
	m.Parent = dossier
end

-- Corniches : une rangée qui alterne arbres et petits éléments, un peu décalée au hasard
local CYCLE = { "ArbreRond", "Buisson", "Fleurs", "Peuplier", "Rocher", "Fleurs", "ArbreFruitier", "Souche", "Buisson" }
local ECHELLE = {
	ArbreRond = 1.3,
	Peuplier = 1.3,
	ArbreFruitier = 1.3,
	Buisson = 1.2,
	Fleurs = 1.2,
	Rocher = 1.2,
	Souche = 1.1,
}
local rang = 0
local function rangee(debut: Vector3, fin: Vector3, pas: number, travers: Vector3)
	local longueur = (fin - debut).Magnitude
	local dir = (fin - debut).Unit
	local n = math.floor(longueur / pas)
	for i = 0, n do
		rang += 1
		local nom = CYCLE[(rang - 1) % #CYCLE + 1]
		local p = debut + dir * (i * pas + hasard:NextNumber(-2, 2)) + travers * hasard:NextNumber(-3, 3)
		poser(nom, p.X, debut.Y, p.Z, ECHELLE[nom])
	end
end
-- corniche nord (z 976 à 1000) et sud (z 1300 à 1324), entre les étages hauts ouest (x < 6) et est (x > 174)
rangee(Vector3.new(16, CORNICHE, 988), Vector3.new(164, CORNICHE, 988), 13, Vector3.zAxis)
rangee(Vector3.new(16, CORNICHE, 1312), Vector3.new(164, CORNICHE, 1312), 13, Vector3.zAxis)
-- corniche ouest (x 6 à 30), derrière les enclos
rangee(Vector3.new(18, CORNICHE, 1006), Vector3.new(18, CORNICHE, 1294), 14, Vector3.xAxis)
-- pans est (x 150 à 174) de chaque côté de l'ouverture du couloir, derrière les panneaux de classement
rangee(Vector3.new(164, CORNICHE, 1004), Vector3.new(164, CORNICHE, 1060), 14, Vector3.xAxis)
rangee(Vector3.new(164, CORNICHE, 1240), Vector3.new(164, CORNICHE, 1296), 14, Vector3.xAxis)

-- Sommets : grands arbres espacés, un buisson entre deux
local ARBRES = { "ArbreRond", "Peuplier", "ArbreFruitier" }
local function sommet(debut: Vector3, fin: Vector3, pas: number)
	local dir = (fin - debut).Unit
	local n = math.floor((fin - debut).Magnitude / pas)
	for i = 0, n do
		local p = debut + dir * (i * pas + hasard:NextNumber(-3, 3))
		poser(ARBRES[hasard:NextInteger(1, #ARBRES)], p.X, SOMMET, p.Z, 1.7)
		if i < n then
			local q = p + dir * pas / 2
			poser("Buisson", q.X, SOMMET, q.Z, 1.6)
		end
	end
end
sommet(Vector3.new(0, SOMMET, 966), Vector3.new(180, SOMMET, 966), 30) -- nord
sommet(Vector3.new(0, SOMMET, 1334), Vector3.new(180, SOMMET, 1334), 30) -- sud
sommet(Vector3.new(-4, SOMMET, 996), Vector3.new(-4, SOMMET, 1304), 30) -- ouest

-- Sol : fleurs et buissons derrière les enclos (x 30 à 38), deux peupliers aux coins est
for i, z in { 1004, 1032, 1062, 1092, 1121, 1150, 1180, 1209, 1239, 1268, 1296 } do
	poser(if i % 2 == 0 then "Buisson" else "Fleurs", 34, SOL, z, 1)
end
-- (H-026 : contre les murs nord et sud, x 140, pour laisser le mur est aux quatre panneaux de classement)
poser("Peuplier", 140, SOL, 1005, 1.2)
poser("Fleurs", 132, SOL, 1004, 1)
poser("Peuplier", 140, SOL, 1295, 1.2)
poser("Fleurs", 132, SOL, 1296, 1)

dossier.Parent = Spawn
local parts = 0
for _, d in dossier:GetDescendants() do
	if d:IsA("BasePart") then
		parts += 1
	end
end
return ("Déco du spawn : %d modèles, %d Parts"):format(#dossier:GetChildren(), parts)
