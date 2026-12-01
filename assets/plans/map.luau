--!nocheck
-- T-202 : construit la map en blocs dans Workspace.Map, d'après le relevé « Plan de la map.md » (T-201).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace Workspace.Map.
-- Repère : 1 unité = 1 stud, X le long du couloir, Z en travers, dessus du sol à Y = 0,
-- origine au coin intérieur -X -Z du spawn. Positions = coin -X -Z de chaque forme.

local CollectionService = game:GetService("CollectionService")

local CASE = 10 -- côté d'une case du damier
local ZONE = 180 -- longueur d'une zone
local SOUS_ZONE = 60 -- longueur d'une sous-zone
local X_COULOIR = 200 -- début du couloir
local Z_COULOIR = 160 -- bord -Z du sol du couloir
local LARGEUR = 80 -- largeur du couloir
local H_MUR_SPAWN = 80
local H_MUR_COULOIR = 60
-- Décalage de toute la map. Place partagée : Z + 1000 tant que l'ancien jeu (Workspace.Mondes) occupe l'origine ;
-- à remettre à zéro après T-007.
local DECALAGE = Vector3.new(0, 0, 1000)

local function rgb(hex)
	return Color3.fromHex(hex)
end

-- { nom, sol A, sol B, mur, sommet du mur }
local BIOMES = {
	{ "Plaine", "#5bd13a", "#7fe35a", "#8b5a2b", "#5bd13a" },
	{ "Desert", "#e8c26a", "#f2d68e", "#d9822b", "#2ec4b6" },
	{ "Banquise", "#f4f9ff", "#bfe3fa", "#7fc8f0", "#ffffff" },
	{ "Volcan", "#3a3a40", "#b23a2a", "#1e1e22", "#ff7a1a" },
	{ "Nuages", "#ffffff", "#d6ecff", "#c9dbea", "#f5c542" },
	{ "Bonbons", "#ff9ecf", "#c9a2f2", "#8a5a3b", "#7fe0c2" },
	{ "Orage", "#4b3a6b", "#5e6470", "#2a2a35", "#ffe14d" },
	{ "Cristaux", "#39d5c9", "#b28ae6", "#5a4e7a", "#ff4fb0" },
	{ "Lune", "#9a9aa0", "#c8c8ce", "#6e6e75", "#ffffff" },
	{ "Galaxie", "#1b1f4b", "#3e2a6e", "#0b0d24", "#34e3ff" },
}

local BLANC = rgb("#ffffff")
local NOIR = rgb("#000000")

local function nuance(c, t)
	-- t > 0 éclaircit, t < 0 assombrit
	if t > 0 then
		return c:Lerp(BLANC, t)
	end
	return c:Lerp(NOIR, -t)
end

-- Part posée par son coin -X -Z (x, z), de y0 à y0 + h
local function bloc(parent, nom, x, z, sx, sz, y0, h, couleur)
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.Size = Vector3.new(sx, h, sz)
	p.CFrame = CFrame.new(Vector3.new(x + sx / 2, y0 + h / 2, z + sz / 2) + DECALAGE)
	p.Color = couleur
	p.Material = Enum.Material.Plastic
	p.TopSurface = Enum.SurfaceType.Studs
	p.BottomSurface = Enum.SurfaceType.Inlet
	p.Parent = parent
	return p
end

local function dossier(parent, nom)
	local f = Instance.new("Folder")
	f.Name = nom
	f.Parent = parent
	return f
end

-- Sol en damier : cases de CASE studs, de Y = -1 à Y = 0
local function damier(parent, x, z, sx, sz, cA, cB)
	for i = 0, sx / CASE - 1 do
		for j = 0, sz / CASE - 1 do
			local c = ((i + j) % 2 == 0) and cA or cB
			bloc(parent, "Case", x + i * CASE, z + j * CASE, CASE, CASE, -1, 1, c)
		end
	end
end

-- Mur avec une bande de 2 studs au sommet
local function mur(parent, nom, x, z, sx, sz, h, cMur, cSommet)
	local m = bloc(parent, nom, x, z, sx, sz, 0, h - 2, cMur)
	for _, face in { "FrontSurface", "BackSurface", "LeftSurface", "RightSurface" } do
		m[face] = Enum.SurfaceType.Studs
	end
	bloc(parent, nom .. "Sommet", x, z, sx, sz, h - 2, 2, cSommet)
	return m
end

local function taguer(objet, tag, attributs)
	CollectionService:AddTag(objet, tag)
	for k, v in attributs or {} do
		objet:SetAttribute(k, v)
	end
end

local ancienne = workspace:FindFirstChild("Map")
if ancienne then
	ancienne:Destroy()
end
local map = dossier(workspace, "Map")

----------------------------------------------------------------- Spawn
do
	local spawn = Instance.new("Folder")
	spawn.Name = "Spawn"
	local plaine = BIOMES[1]
	local sol = dossier(spawn, "Sol")
	damier(sol, 0, 0, 180, 400, rgb(plaine[2]), rgb(plaine[3]))

	local murs = dossier(spawn, "Murs")
	local cM, cS = rgb(plaine[4]), rgb(plaine[5])
	mur(murs, "MurNord", -20, -20, 220, 20, H_MUR_SPAWN, cM, cS)
	mur(murs, "MurSud", -20, 400, 220, 20, H_MUR_SPAWN, cM, cS)
	mur(murs, "MurOuest", -20, 0, 20, 400, H_MUR_SPAWN, cM, cS)
	mur(murs, "MurEst1", 180, 0, 20, Z_COULOIR, H_MUR_SPAWN, cM, cS)
	mur(murs, "MurEst2", 180, Z_COULOIR + LARGEUR, 20, 400 - Z_COULOIR - LARGEUR, H_MUR_SPAWN, cM, cS)

	local sl = Instance.new("SpawnLocation")
	sl.Name = "Spawn"
	sl.Anchored = true
	sl.Size = Vector3.new(30, 1, 30)
	sl.CFrame = CFrame.new(Vector3.new(106 + 15, 0.5, 184 + 15) + DECALAGE)
	sl.Color = BLANC
	sl.TopSurface = Enum.SurfaceType.Studs
	sl.Neutral = true
	sl.Duration = 0
	sl.Parent = spawn

	local retour = bloc(spawn, "RetourSpawn", 146, 192, 16, 16, 0, 0.4, rgb("#ffe0b0"))
	taguer(retour, "RetourSpawn")

	local aire = bloc(spawn, "AireSaut", 180, Z_COULOIR, 20, LARGEUR, -1, 2, rgb("#f5a623"))
	taguer(aire, "AireSaut")

	spawn.Parent = map
end
task.wait()

----------------------------------------------------------------- Enclos
do
	local enclosDossier = Instance.new("Folder")
	enclosDossier.Name = "Enclos"
	local cBois = rgb("#7a4a1f")
	for n = 1, 5 do
		local x, z = 10, 8 + 78 * (n - 1)
		local e = Instance.new("Model")
		e.Name = "Enclos" .. n

		local sol = bloc(e, "Sol", x, z, 60, 64, 0, 0.2, rgb("#9ce07a"))
		e.PrimaryPart = sol
		-- Clôture de 4 de haut, avec une entrée de 12 au milieu du côté +X
		bloc(e, "Cloture", x, z, 60, 1, 0, 4, cBois)
		bloc(e, "Cloture", x, z + 63, 60, 1, 0, 4, cBois)
		bloc(e, "Cloture", x, z, 1, 64, 0, 4, cBois)
		bloc(e, "Cloture", x + 59, z, 1, 26, 0, 4, cBois)
		bloc(e, "Cloture", x + 59, z + 38, 1, 26, 0, 4, cBois)
		local panneau = bloc(e, "Panneau", x + 24, z + 31, 12, 2, 14, 6, BLANC)
		panneau.Transparency = 1
		panneau.CanCollide = false
		bloc(e, "PanneauAgrandir", x + 59.5, z + 4, 0.5, 8, 1, 3, rgb("#ffd23f"))
		taguer(e, "Enclos", { Numero = n })

		-- Poste de squat : x 78, haut de l'enclos + 12
		local ps = Instance.new("Model")
		ps.Name = "PosteSquat"
		local sx, sz = 78, z + 12
		local base = bloc(ps, "Base", sx, sz, 16, 16, 0, 0.4, rgb("#f7b3d9"))
		ps.PrimaryPart = base
		bloc(ps, "Poteau", sx + 1, sz + 7, 1, 2, 0.4, 10, rgb("#e040a0"))
		bloc(ps, "Poteau", sx + 14, sz + 7, 1, 2, 0.4, 10, rgb("#e040a0"))
		bloc(ps, "Barre", sx + 1, sz + 7.5, 14, 1, 10.4, 1, BLANC)
		local pc = bloc(ps, "PanneauCharge", sx + 4, sz + 7, 8, 2, 13, 4, BLANC)
		pc.Transparency = 1
		pc.CanCollide = false
		taguer(ps, "PosteSquat", { Enclos = n })
		ps.Parent = e

		-- Stand de chaussures : x 78, haut de l'enclos + 38 (visible du seul propriétaire, côté client)
		local sc = Instance.new("Model")
		sc.Name = "StandChaussures"
		local cx, cz = 78, z + 38
		local comptoir = bloc(sc, "Comptoir", cx, cz, 22, 6, 0, 4, rgb("#2f80ed"))
		sc.PrimaryPart = comptoir
		bloc(sc, "Poteau", cx, cz + 21, 1, 1, 0, 9, BLANC)
		bloc(sc, "Poteau", cx + 21, cz + 21, 1, 1, 0, 9, BLANC)
		bloc(sc, "Poteau", cx, cz, 1, 1, 4, 5, BLANC)
		bloc(sc, "Poteau", cx + 21, cz, 1, 1, 4, 5, BLANC)
		for k = 0, 3 do
			bloc(sc, "Toit", cx + k * 5.5, cz, 5.5, 22, 9, 1, (k % 2 == 0) and rgb("#2f80ed") or BLANC)
		end
		taguer(sc, "StandChaussures", { Enclos = n })
		sc.Parent = e

		e.Parent = enclosDossier
	end
	enclosDossier.Parent = map
end
task.wait()

----------------------------------------------------------------- Stand de vente
do
	local stands = Instance.new("Folder")
	stands.Name = "Stands"
	local sv = Instance.new("Model")
	sv.Name = "StandVente"
	local x, z = 140, 280
	local comptoir = bloc(sv, "Comptoir", x, z, 28, 8, 0, 4, rgb("#c98a4a"))
	sv.PrimaryPart = comptoir
	bloc(sv, "Poteau", x, z + 27, 1, 1, 0, 12, BLANC)
	bloc(sv, "Poteau", x + 27, z + 27, 1, 1, 0, 12, BLANC)
	bloc(sv, "Poteau", x, z, 1, 1, 4, 8, BLANC)
	bloc(sv, "Poteau", x + 27, z, 1, 1, 4, 8, BLANC)
	for k = 0, 6 do
		bloc(sv, "Toit", x + k * 4, z, 4, 28, 12, 1, (k % 2 == 0) and rgb("#e53935") or BLANC)
	end
	local enseigne = bloc(sv, "Enseigne", x, z + 12, 28, 4, 13, 6, rgb("#e53935"))
	for _, face in { Enum.NormalId.Left, Enum.NormalId.Right } do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 20
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.Text = "VENDRE"
		t.Font = Enum.Font.FredokaOne
		t.TextScaled = true
		t.TextColor3 = BLANC
		t.Parent = gui
		gui.Parent = enseigne
	end
	taguer(sv, "StandVente")
	sv.Parent = stands
	stands.Parent = map
end
task.wait()

----------------------------------------------------------------- Couloir
local couloir = dossier(map, "Couloir")
for n, b in BIOMES do
	local zone = Instance.new("Folder")
	zone.Name = "Zone" .. n
	zone:SetAttribute("Biome", b[1])
	local x0 = X_COULOIR + ZONE * (n - 1)
	local cA, cB = rgb(b[2]), rgb(b[3])

	local sol = dossier(zone, "Sol")
	for k = 1, 3 do
		local xs = x0 + SOUS_ZONE * (k - 1)
		local t = (k == 1) and 0.12 or ((k == 3) and -0.12 or 0)
		damier(sol, xs, Z_COULOIR, SOUS_ZONE, LARGEUR, nuance(cA, t), nuance(cB, t))

		local sz = bloc(zone, "SousZone" .. k, xs, Z_COULOIR, SOUS_ZONE, LARGEUR, 0, 2, BLANC)
		sz.Transparency = 1
		sz.CanCollide = false
		sz.CastShadow = false
		taguer(sz, "SousZone", { Zone = n, SousZone = k })
	end

	local murs = dossier(zone, "Murs")
	mur(murs, "MurGauche", x0, Z_COULOIR - 20, ZONE, 20, H_MUR_COULOIR, rgb(b[4]), rgb(b[5]))
	mur(murs, "MurDroit", x0, Z_COULOIR + LARGEUR, ZONE, 20, H_MUR_COULOIR, rgb(b[4]), rgb(b[5]))
	if n == #BIOMES then
		mur(murs, "MurFond", x0 + ZONE, Z_COULOIR - 20, 20, LARGEUR + 40, H_MUR_COULOIR, rgb(b[4]), rgb(b[5]))
	end

	zone.Parent = couloir
	task.wait()
end

local total = 0
for _, d in map:GetDescendants() do
	if d:IsA("BasePart") then
		total += 1
	end
end
return "Map construite : " .. total .. " Parts"
