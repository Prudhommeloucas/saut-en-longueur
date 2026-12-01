--!nocheck
-- T-202 : construit la map en blocs dans Workspace.Map, d'après le relevé « Plan de la map.md » (T-201).
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace Workspace.Map.
-- Repère : 1 unité = 1 stud, X le long du couloir, Z en travers, Y vers le haut,
-- origine au coin intérieur -X -Z du spawn. Positions du plan = coin -X -Z de chaque forme.
--
-- Version 2 (2026-12-01, demandes de KHALDI) :
-- damier de 4 studs par texture, damier aussi sur les murs, biomes naturels, murs en deux étages
-- (l'étage du haut, au-dessus des 3/4, est reculé), spawn surélevé, bande blanc sablé au début
-- de chaque sous-zone, couloir en escalier qui descend de 3 studs par sous-zone, herbe des sommets
-- qui déborde d'1 stud sur le mur avec des coulures.

local CollectionService = game:GetService("CollectionService")

local DAMIER = "rbxassetid://105654849423777" -- cases blanches sur fond transparent (assets/images/textures/damier.png)
local CASE = 4 -- côté d'une case du damier, en studs

local ZONE = 180 -- longueur d'une zone
local SOUS_ZONE = 60 -- longueur d'une sous-zone (trois par zone)
local NB_ZONES = 10
local X_COULOIR = 200 -- début du couloir
local Z_COULOIR = 160 -- bord -Z du sol du couloir
local LARGEUR = 80 -- largeur du couloir
local BANDE = 2 -- bande blanc sablé au début de chaque sous-zone
local MARCHE = 3 -- chaque sous-zone est 3 studs plus bas que la précédente
local EPAISSEUR_SOL = 4

local Y_SPAWN = 22 -- dessus du sol du spawn : un peu plus du quart de la hauteur des murs (80)
local H_MUR_SPAWN = 80 -- au-dessus du sol du spawn
local H_MUR_COULOIR = 60 -- au-dessus du sol de chaque marche
local MUR = 20 -- épaisseur d'un étage de mur
local RECUL = 8 -- recul de l'étage du haut
local ETAGE = 0.75 -- l'étage du bas monte jusqu'aux 3/4 de la hauteur
local HERBE = 2 -- épaisseur de l'herbe des sommets
local DEBORD = 1 -- l'herbe déborde du mur de 1 stud
local COULURES = { 2, 0, 3, 1, 0, 2, 4, 0, 1, 3, 0, 2 } -- longueur des coulures d'herbe, tous les 4 studs

-- Décalage de toute la map. Place partagée : Z + 1000 tant que l'ancien jeu (Workspace.Mondes) occupe
-- l'origine ; à remettre à zéro après T-007.
local DECALAGE = Vector3.new(0, 0, 1000)

local function rgb(hex)
	return Color3.fromHex(hex)
end

-- { nom, sol A, sol B, mur, sommet (herbe, sable, neige...) }
local BIOMES = {
	{ "Plaine", "#5bd13a", "#7fe35a", "#8b5a2b", "#55c935" },
	{ "Desert", "#e8c26a", "#f2d68e", "#c98f4d", "#ecca7a" },
	{ "Banquise", "#eef6fc", "#d3e9f8", "#8cc4e8", "#ffffff" },
	{ "Volcan", "#55494a", "#6b4a40", "#2e2a2c", "#4a4244" },
	{ "Foret", "#3f9a2e", "#4fae38", "#6b4423", "#2f8a24" },
	{ "Savane", "#c9b45a", "#d8c46a", "#b5793e", "#b8a84a" },
	{ "Jungle", "#2fae4a", "#3cc05a", "#5a3d22", "#22983c" },
	{ "Marais", "#6b7d3a", "#7a8c46", "#4f4a2e", "#5d7a2e" },
	{ "Canyon", "#d2733f", "#de8450", "#a8522b", "#d49058" },
	{ "Montagne", "#8d8d8d", "#a0a0a0", "#6a6a6a", "#f2f6fa" },
}

local BLANC = rgb("#ffffff")
local NOIR = rgb("#000000")
local SABLE_BLANC = rgb("#f3ead6")

local function nuance(c, t)
	if t > 0 then
		return c:Lerp(BLANC, t)
	end
	return c:Lerp(NOIR, -t)
end

local FACES_COTES = { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }

local function studs(p, tousLesCotes)
	p.TopSurface = Enum.SurfaceType.Studs
	p.BottomSurface = Enum.SurfaceType.Inlet
	if tousLesCotes then
		p.FrontSurface = Enum.SurfaceType.Studs
		p.BackSurface = Enum.SurfaceType.Studs
		p.LeftSurface = Enum.SurfaceType.Studs
		p.RightSurface = Enum.SurfaceType.Studs
	end
end

-- Boîte donnée par ses bornes (dans n'importe quel ordre), en coordonnées du plan
local function boite(parent, nom, xa, xb, ya, yb, za, zb, couleur)
	local x0, x1 = math.min(xa, xb), math.max(xa, xb)
	local y0, y1 = math.min(ya, yb), math.max(ya, yb)
	local z0, z1 = math.min(za, zb), math.max(za, zb)
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.Size = Vector3.new(x1 - x0, y1 - y0, z1 - z0)
	p.CFrame = CFrame.new(Vector3.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2) + DECALAGE)
	p.Color = couleur
	p.Material = Enum.Material.Plastic
	studs(p, false)
	p.Parent = parent
	return p
end

-- Part posée par son coin -X -Z (x, z), de y0 à y0 + h
local function bloc(parent, nom, x, z, sx, sz, y0, h, couleur)
	return boite(parent, nom, x, x + sx, y0, y0 + h, z, z + sz, couleur)
end

-- Second ton du damier, posé par une texture teintée sur les faces demandées
local function damier(p, couleurB, faces)
	for _, face in faces do
		local t = Instance.new("Texture")
		t.Name = "Damier"
		t.Texture = DAMIER
		t.Face = face
		t.Color3 = couleurB
		t.StudsPerTileU = CASE * 2
		t.StudsPerTileV = CASE * 2
		t.Parent = p
	end
end

local function dossier(parent, nom)
	local f = Instance.new("Folder")
	f.Name = nom
	f.Parent = parent
	return f
end

local function taguer(objet, tag, attributs)
	CollectionService:AddTag(objet, tag)
	for k, v in attributs or {} do
		objet:SetAttribute(k, v)
	end
end

-- Un étage de mur avec son herbe et ses coulures.
-- axe "X" : le mur longe X de a0 à a1 ; axe "Z" : il longe Z.
-- p = position de la face côté jeu (sur l'autre axe), s = sens vers l'extérieur (+1 ou -1).
local function etage(parent, nom, axe, a0, a1, p, s, epaisseur, yBas, yHaut, cMur, cSommet)
	local function cadre(q0, q1, ya, yb, couleur, n)
		if axe == "X" then
			return boite(parent, n, a0, a1, ya, yb, q0, q1, couleur)
		end
		return boite(parent, n, q0, q1, ya, yb, a0, a1, couleur)
	end
	local corps = cadre(p, p + s * epaisseur, yBas, yHaut - HERBE, cMur, nom)
	studs(corps, true)
	damier(corps, nuance(cMur, -0.12), FACES_COTES)

	local herbe = cadre(p - s * DEBORD, p + s * epaisseur, yHaut - HERBE, yHaut, cSommet, nom .. "Herbe")
	studs(herbe, true)
	damier(herbe, nuance(cSommet, 0.1), { Enum.NormalId.Top })

	-- Coulures : l'herbe descend un peu sur la face côté jeu, en relief d'1 stud
	local k = 0
	for a = a0, a1 - 4, 4 do
		k += 1
		local l = COULURES[(k - 1) % #COULURES + 1]
		if l > 0 then
			local yb = yHaut - HERBE
			if axe == "X" then
				boite(parent, nom .. "Coulure", a, a + 4, yb - l, yb, p - s * DEBORD, p, cSommet)
			else
				boite(parent, nom .. "Coulure", p - s * DEBORD, p, yb - l, yb, a, a + 4, cSommet)
			end
		end
	end
end

-- Mur en deux étages : jusqu'aux 3/4, pleine épaisseur ; au-dessus, reculé de RECUL vers l'extérieur
local function mur(parent, nom, axe, a0, a1, p, s, yBas, yVisible, hauteur, cMur, cSommet)
	local yEtage = yVisible + math.floor(hauteur * ETAGE)
	etage(parent, nom .. "Bas", axe, a0, a1, p, s, MUR + RECUL, yBas, yEtage, cMur, cSommet)
	etage(parent, nom .. "Haut", axe, a0, a1, p + s * RECUL, s, MUR, yEtage, yVisible + hauteur, cMur, cSommet)
end

local ancienne = workspace:FindFirstChild("Map")
if ancienne then
	ancienne:Destroy()
end
local map = dossier(workspace, "Map")

----------------------------------------------------------------- Spawn (surélevé)
do
	local spawn = Instance.new("Folder")
	spawn.Name = "Spawn"
	local plaine = BIOMES[1]
	local cA, cB, cM, cS = rgb(plaine[2]), rgb(plaine[3]), rgb(plaine[4]), rgb(plaine[5])

	local sol = boite(spawn, "Sol", 0, 180, 0, Y_SPAWN, 0, 400, cA)
	damier(sol, cB, { Enum.NormalId.Top })

	local murs = dossier(spawn, "Murs")
	local e = MUR + RECUL
	mur(murs, "MurNord", "X", -e, 180 + e, 0, -1, 0, Y_SPAWN, H_MUR_SPAWN, cM, cS)
	mur(murs, "MurSud", "X", -e, 180 + e, 400, 1, 0, Y_SPAWN, H_MUR_SPAWN, cM, cS)
	mur(murs, "MurOuest", "Z", 0, 400, 0, -1, 0, Y_SPAWN, H_MUR_SPAWN, cM, cS)
	mur(murs, "MurEst1", "Z", 0, Z_COULOIR, 180, 1, 0, Y_SPAWN, H_MUR_SPAWN, cM, cS)
	mur(murs, "MurEst2", "Z", Z_COULOIR + LARGEUR, 400, 180, 1, 0, Y_SPAWN, H_MUR_SPAWN, cM, cS)

	local sl = Instance.new("SpawnLocation")
	sl.Name = "Spawn"
	sl.Anchored = true
	sl.Size = Vector3.new(30, 1, 30)
	sl.CFrame = CFrame.new(Vector3.new(106 + 15, Y_SPAWN + 0.5, 184 + 15) + DECALAGE)
	sl.Color = BLANC
	sl.TopSurface = Enum.SurfaceType.Studs
	sl.Neutral = true
	sl.Duration = 0
	sl.Parent = spawn

	local retour = bloc(spawn, "RetourSpawn", 146, 192, 16, 16, Y_SPAWN, 0.4, rgb("#ffe0b0"))
	taguer(retour, "RetourSpawn")

	-- Aire de saut au niveau du spawn, dans l'ouverture du mur, sur un socle
	bloc(spawn, "SocleAireSaut", 180, Z_COULOIR, 20, LARGEUR, 0, Y_SPAWN, cM)
	local aire = bloc(spawn, "AireSaut", 180, Z_COULOIR, 20, LARGEUR, Y_SPAWN, 1, rgb("#f5a623"))
	damier(aire, rgb("#ffc94d"), { Enum.NormalId.Top })
	taguer(aire, "AireSaut")

	spawn.Parent = map
end
task.wait()

----------------------------------------------------------------- Enclos (sur le spawn)
do
	local enclosDossier = Instance.new("Folder")
	enclosDossier.Name = "Enclos"
	local cBois = rgb("#7a4a1f")
	local Y = Y_SPAWN
	for n = 1, 5 do
		local x, z = 10, 8 + 78 * (n - 1)
		local e = Instance.new("Model")
		e.Name = "Enclos" .. n

		local sol = bloc(e, "Sol", x, z, 60, 64, Y, 0.2, rgb("#9ce07a"))
		damier(sol, rgb("#b5ec98"), { Enum.NormalId.Top })
		e.PrimaryPart = sol
		-- Clôture de 4 de haut, avec une entrée de 12 au milieu du côté +X
		bloc(e, "Cloture", x, z, 60, 1, Y, 4, cBois)
		bloc(e, "Cloture", x, z + 63, 60, 1, Y, 4, cBois)
		bloc(e, "Cloture", x, z, 1, 64, Y, 4, cBois)
		bloc(e, "Cloture", x + 59, z, 1, 26, Y, 4, cBois)
		bloc(e, "Cloture", x + 59, z + 38, 1, 26, Y, 4, cBois)
		local panneau = bloc(e, "Panneau", x + 24, z + 31, 12, 2, Y + 14, 6, BLANC)
		panneau.Transparency = 1
		panneau.CanCollide = false
		bloc(e, "PanneauAgrandir", x + 59.5, z + 4, 0.5, 8, Y + 1, 3, rgb("#ffd23f"))
		taguer(e, "Enclos", { Numero = n })

		-- Poste de squat : x 78, haut de l'enclos + 12
		local ps = Instance.new("Model")
		ps.Name = "PosteSquat"
		local sx, sz = 78, z + 12
		local base = bloc(ps, "Base", sx, sz, 16, 16, Y, 0.4, rgb("#f7b3d9"))
		ps.PrimaryPart = base
		bloc(ps, "Poteau", sx + 1, sz + 7, 1, 2, Y + 0.4, 10, rgb("#e040a0"))
		bloc(ps, "Poteau", sx + 14, sz + 7, 1, 2, Y + 0.4, 10, rgb("#e040a0"))
		bloc(ps, "Barre", sx + 1, sz + 7.5, 14, 1, Y + 10.4, 1, BLANC)
		local pc = bloc(ps, "PanneauCharge", sx + 4, sz + 7, 8, 2, Y + 13, 4, BLANC)
		pc.Transparency = 1
		pc.CanCollide = false
		taguer(ps, "PosteSquat", { Enclos = n })
		ps.Parent = e

		-- Stand de chaussures : x 78, haut de l'enclos + 38 (visible du seul propriétaire, côté client)
		local sc = Instance.new("Model")
		sc.Name = "StandChaussures"
		local cx, cz = 78, z + 38
		local comptoir = bloc(sc, "Comptoir", cx, cz, 22, 6, Y, 4, rgb("#2f80ed"))
		sc.PrimaryPart = comptoir
		bloc(sc, "Poteau", cx, cz + 21, 1, 1, Y, 9, BLANC)
		bloc(sc, "Poteau", cx + 21, cz + 21, 1, 1, Y, 9, BLANC)
		bloc(sc, "Poteau", cx, cz, 1, 1, Y + 4, 5, BLANC)
		bloc(sc, "Poteau", cx + 21, cz, 1, 1, Y + 4, 5, BLANC)
		for k = 0, 3 do
			bloc(sc, "Toit", cx + k * 5.5, cz, 5.5, 22, Y + 9, 1, (k % 2 == 0) and rgb("#2f80ed") or BLANC)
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
	local x, z, Y = 140, 280, Y_SPAWN
	local comptoir = bloc(sv, "Comptoir", x, z, 28, 8, Y, 4, rgb("#c98a4a"))
	sv.PrimaryPart = comptoir
	bloc(sv, "Poteau", x, z + 27, 1, 1, Y, 12, BLANC)
	bloc(sv, "Poteau", x + 27, z + 27, 1, 1, Y, 12, BLANC)
	bloc(sv, "Poteau", x, z, 1, 1, Y + 4, 8, BLANC)
	bloc(sv, "Poteau", x + 27, z, 1, 1, Y + 4, 8, BLANC)
	for k = 0, 6 do
		bloc(sv, "Toit", x + k * 4, z, 4, 28, Y + 12, 1, (k % 2 == 0) and rgb("#e53935") or BLANC)
	end
	local enseigne = bloc(sv, "Enseigne", x, z + 12, 28, 4, Y + 13, 6, rgb("#e53935"))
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

----------------------------------------------------------------- Couloir en escalier
local couloir = dossier(map, "Couloir")
local yFin = 0
for n = 1, NB_ZONES do
	local b = BIOMES[n]
	local zone = Instance.new("Folder")
	zone.Name = "Zone" .. n
	zone:SetAttribute("Biome", b[1])
	local x0 = X_COULOIR + ZONE * (n - 1)
	local cA, cB, cM, cS = rgb(b[2]), rgb(b[3]), rgb(b[4]), rgb(b[5])
	local sol = dossier(zone, "Sol")
	local murs = dossier(zone, "Murs")

	for k = 1, 3 do
		local i = (n - 1) * 3 + (k - 1) -- rang de la marche, de 0 à 29
		local y = -MARCHE * i -- dessus du sol de cette marche
		yFin = y
		local xs = x0 + SOUS_ZONE * (k - 1)
		local t = (k == 1) and 0.08 or ((k == 3) and -0.08 or 0)

		bloc(sol, "Bande", xs, Z_COULOIR, BANDE, LARGEUR, y - EPAISSEUR_SOL, EPAISSEUR_SOL, SABLE_BLANC)
		local dalle = bloc(sol, "Dalle" .. k, xs + BANDE, Z_COULOIR, SOUS_ZONE - BANDE, LARGEUR, y - EPAISSEUR_SOL, EPAISSEUR_SOL, nuance(cA, t))
		damier(dalle, nuance(cB, t), { Enum.NormalId.Top })

		local sz = bloc(zone, "SousZone" .. k, xs, Z_COULOIR, SOUS_ZONE, LARGEUR, y, 2, BLANC)
		sz.Transparency = 1
		sz.CanCollide = false
		sz.CastShadow = false
		taguer(sz, "SousZone", { Zone = n, SousZone = k })

		local yBas = y - EPAISSEUR_SOL
		-- La première marche commence après le mur du spawn, qui déborde de MUR + RECUL - 20 sur le couloir
		local xm = (i == 0) and (180 + MUR + RECUL) or xs
		mur(murs, "MurGauche" .. k, "X", xm, xs + SOUS_ZONE, Z_COULOIR, -1, yBas, y, H_MUR_COULOIR, cM, cS)
		mur(murs, "MurDroit" .. k, "X", xm, xs + SOUS_ZONE, Z_COULOIR + LARGEUR, 1, yBas, y, H_MUR_COULOIR, cM, cS)
	end

	if n == NB_ZONES then
		local e = MUR + RECUL
		local xf = x0 + ZONE
		local fond = boite(murs, "MurFond", xf, xf + MUR, yFin - EPAISSEUR_SOL, yFin + H_MUR_COULOIR - HERBE, Z_COULOIR - e, Z_COULOIR + LARGEUR + e, cM)
		studs(fond, true)
		damier(fond, nuance(cM, -0.12), FACES_COTES)
		local herbe = boite(murs, "MurFondHerbe", xf - DEBORD, xf + MUR, yFin + H_MUR_COULOIR - HERBE, yFin + H_MUR_COULOIR, Z_COULOIR - e, Z_COULOIR + LARGEUR + e, cS)
		damier(herbe, nuance(cS, 0.1), { Enum.NormalId.Top })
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
