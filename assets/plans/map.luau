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
--
-- Version 3 (2026-12-02, demandes de KHALDI) :
-- palette du spawn en pastel, studs en texture sur tout le damier (les deux tons), murs en deux étages
-- de même hauteur, herbe des murs qui ne déborde plus que d'un demi-stud, escalier qui descend à chaque
-- zone (et non plus à chaque sous-zone), murs du spawn baissés et raccordés à ceux du couloir.
--
-- Version 4 (2026-12-02, demandes de KHALDI) :
-- aire de saut raccourcie à 10 (le couloir suit), couleurs plus vives que le pastel, studs en texture
-- aussi sur l'herbe en relief des murs (bord et coulures), marche de 2 studs entre deux zones.
-- Puis couleurs plus claquantes (plus proches des captures).
--
-- Version 5 (2026-12-02, d'après les retouches de KHALDI dans Studio) :
-- étage du haut des murs reculé de 24 (au lieu de 8) sur toute la map, pour une large corniche
-- d'herbe entre les deux étages ; point d'apparition centré sur le spawn (Z 200), posé sur le retour.
--
-- Version 6 (2026-12-02, demande de KHALDI) : spawn plus petit, 150 × 300 au lieu de 180 × 400
-- (la largeur, en Z, réduite plus que la longueur, en X) ; enclos de 60 × 52 resserrés, couloir recentré.
--
-- T-305 (2026-12-02) : le repère jaune « PanneauAgrandir » devient un petit panneau en bois devant chaque enclos.
-- Les blocs « Cloture » des enclos ne sont qu'un repère : le service Enclos les remplace en jeu par la clôture
-- du niveau du propriétaire, et raccourcit le « Sol » (enclos de 60 au plus, entrée côté +X fixe).
--
-- Cabanes (2026-12-02, demande de KHALDI) : les stands ne sont plus ici qu'une « Emprise » invisible au sol,
-- tournée vers l'avant du stand. Lancer ensuite cabanes.luau, qui construit les cabanes dedans.
-- Puis (d'après les retouches de KHALDI dans Studio) : stands de chaussures reculés de 9 vers l'enclos et
-- tournés vers -Z (le poste de squat), stand de vente déplacé et tourné vers -X ; le « Sol » des enclos
-- devient invisible et sans collision (on voit le sol du spawn), mais reste le repère du code.
--
-- T-204 (2026-12-05) : couloir allongé à 20 zones, biomes 11 à 20 de D-39 (fantaisie permise, D-29).
-- Mode « zones seules » (ZONES_SEULES) : ne reconstruit que le sol, les murs et les sous-zones des zones
-- demandées, dans leur dossier existant, sans toucher au reste de la map ni à leur dossier Decor.
--
-- Spawn moins profond (2026-12-09, demande de KHALDI) : le mur du fond (ouest) avance de 30 vers l'aire de saut
-- (X_FOND) ; enclos, postes de squat et stands de chaussures avancent d'autant, le point d'apparition et le
-- retour passent à 15 de l'aire de saut ; ils deviennent invisibles (plus de plaque blanche). Couloir inchangé.
--
-- Zones de plus en plus grandes (2026-12-17, H-018 puis H-020, demandes de KHALDI) : longueur des zones et hauteur
-- des murs × 1 en zone 1 à × AGRANDISSEMENT en zone 20, par paliers égaux ; largeur × la racine carrée (× 2 en zone 20).
-- La distance d'un saut reste en mètres, 60 par sous-zone quelle que soit sa longueur (Util/Map.atterrissage).
-- Relancer ensuite le décor (decor/99_placement.luau), qui lit la taille de chaque zone sur la map.

local CollectionService = game:GetService("CollectionService")

local DAMIER = "rbxassetid://105654849423777" -- cases blanches sur fond transparent (assets/images/textures/damier.png)
local STUDS = "rbxassetid://100845503400947" -- un plot en relief par stud (assets/images/textures/studs.png)
local CASE = 4 -- côté d'une case du damier, en studs

local SOUS_ZONE = 60 -- longueur d'une sous-zone en zone 1 (trois par zone)
local NB_ZONES = 20
-- nil : toute la map est reconstruite. { de, a } : seules ces zones le sont (ex. { 10, 20 } pour T-204 :
-- la zone 10 perd son mur du fond, les zones 11 à 20 sont ajoutées).
local ZONES_SEULES = nil
local L_SPAWN = 150 -- bord +X du spawn (aire de saut), en X, le long du couloir
local X_FOND = 30 -- mur du fond du spawn (ouest) : le spawn va de X_FOND à L_SPAWN (120 de profondeur)
local W_SPAWN = 300 -- largeur du spawn (en Z, le long des enclos)
local AIRE = 10 -- longueur de l'aire de saut, entre le bord du spawn (X = L_SPAWN) et le couloir
local X_COULOIR = L_SPAWN + AIRE -- début du couloir
local LARGEUR = 80 -- largeur du couloir en zone 1
local AGRANDISSEMENT = 4 -- longueur et hauteur de la dernière zone, par rapport à la première
local Z_COULOIR = (W_SPAWN - LARGEUR) / 2 -- bord -Z du sol du couloir en zone 1 (couloir centré sur le spawn)

-- Enclos : cinq côte à côte le long de Z
local ENCLOS_X, ENCLOS_Z = 60, 52 -- taille d'un enclos
local MARGE_X, MARGE_Z = 8, 6 -- du bord du spawn au premier enclos
local ECART = 7 -- entre deux enclos
local X_POSTES = X_FOND + MARGE_X + ENCLOS_X + 6 -- postes de squat et stands de chaussures, devant les enclos
local CENTRE_SPAWN = Vector3.new(L_SPAWN - 15, 0, W_SPAWN / 2) -- point d'apparition et retour (X, Z)
local BANDE = 2 -- bande blanc sablé au début de chaque sous-zone
local MARCHE = 2 -- chaque zone est 2 studs plus bas que la précédente
local EPAISSEUR_SOL = 4 -- sous le sol, la dalle descend encore d'une marche pour cacher le vide

local Y_SPAWN = 22 -- dessus du sol du spawn
local H_ETAGE = 45 -- hauteur de chaque étage de mur en zone 1, comptée depuis le sol de la zone (y = 0 pour la zone 1)
-- Murs du spawn : mêmes hauteurs absolues que ceux de la zone 1 (étage à 45, sommet à 90), pour se raccorder
local MUR = 20 -- épaisseur d'un étage de mur
local RECUL = 24 -- recul de l'étage du haut (corniche entre les deux étages)
local HERBE = 2 -- épaisseur de l'herbe des sommets
local DEBORD = 0.5 -- l'herbe déborde du mur d'un demi-stud
local COULURES = { 2, 0, 3, 1, 0, 2, 4, 0, 1, 3, 0, 2 } -- longueur des coulures d'herbe, tous les 4 studs en zone 1

-- Décalage de toute la map. Place partagée : Z + 1000 tant que l'ancien jeu (Workspace.Mondes) occupe
-- l'origine ; à remettre à zéro après T-007.
local DECALAGE = Vector3.new(0, 0, 1000)

local function rgb(hex)
	return Color3.fromHex(hex)
end

-- { nom, sol A, sol B, mur, sommet (herbe, sable, neige...), [mur B], [sommet B] }
-- Mur B et sommet B (second ton du damier) sont facultatifs : sinon, une nuance du premier ton.
-- Plaine : palette du spawn (version 4, proche du relevé des captures, Direction artistique).
local BIOMES = {
	{ "Plaine", "#1fd40c", "#86ff3c", "#a16848", "#1fd40c", "#7e5543", "#86ff3c" },
	{ "Desert", "#e8c26a", "#f2d68e", "#c98f4d", "#ecca7a" },
	{ "Banquise", "#eef6fc", "#d3e9f8", "#8cc4e8", "#ffffff" },
	{ "Volcan", "#55494a", "#6b4a40", "#2e2a2c", "#4a4244" },
	{ "Foret", "#3f9a2e", "#4fae38", "#6b4423", "#2f8a24" },
	{ "Savane", "#c9b45a", "#d8c46a", "#b5793e", "#b8a84a" },
	{ "Jungle", "#2fae4a", "#3cc05a", "#5a3d22", "#22983c" },
	{ "Marais", "#6b7d3a", "#7a8c46", "#4f4a2e", "#5d7a2e" },
	{ "Canyon", "#d2733f", "#de8450", "#a8522b", "#d49058" },
	{ "Montagne", "#8d8d8d", "#a0a0a0", "#6a6a6a", "#f2f6fa" },
	-- Zones 11 à 20 (T-107, D-39) : fantaisie, du ciel au cosmos
	{ "Nuages", "#ffffff", "#d6ecff", "#bcdcff", "#ffffff", "#a6cff7" },
	{ "Bonbons", "#ff9ccf", "#fff0d8", "#c98a4f", "#fff4fa", "#b5773f", "#ffc4e2" },
	{ "Cristaux", "#9b5de5", "#c3a6f0", "#6a3fb5", "#d8c8ff" },
	{ "Orage", "#4a5568", "#2c3e66", "#2a2f3a", "#5a6275" },
	{ "ForetEnchantee", "#3a8f6a", "#3fc1b0", "#5a3a28", "#2f9d78" },
	{ "RoyaumeGeants", "#a9a9a0", "#58b847", "#8a8478", "#4caf3d" },
	{ "EnfersLave", "#1c1a1c", "#6b1414", "#141016", "#2a1e22" },
	{ "Lune", "#b8b8bc", "#e4e4e8", "#8c8c92", "#d0d0d6" },
	{ "Planetes", "#c98a4a", "#c4502c", "#7a3a2a", "#d9a060" },
	{ "Galaxie", "#2a1a4a", "#1a2a6a", "#140f2e", "#3a2a6a" },
}

local BLANC = rgb("#ffffff")
local NOIR = rgb("#000000")
local SABLE_BLANC = rgb("#f3ead6")

-- Palette du spawn (version 4, 2026-12-02) : vive, juste un peu moins fluo que les captures
local PAL = {
	boisCloture = rgb("#c59c59"),
	boisPanneau = rgb("#c59c59"), -- panneau d'amélioration : couleurs de la clôture Bois (clotures.luau)
	boisPanneauPoteau = rgb("#b88a4a"),
	jaune = rgb("#fbe627"),
	aireA = rgb("#f59f36"),
	aireB = rgb("#fecf39"),
}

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

local SURFACE = {
	[Enum.NormalId.Top] = "TopSurface",
	[Enum.NormalId.Bottom] = "BottomSurface",
	[Enum.NormalId.Front] = "FrontSurface",
	[Enum.NormalId.Back] = "BackSurface",
	[Enum.NormalId.Left] = "LeftSurface",
	[Enum.NormalId.Right] = "RightSurface",
}

-- Studs en texture seuls (faces sans damier), la face devient lisse
local function studsTexture(p, faces)
	for _, face in faces do
		p[SURFACE[face]] = Enum.SurfaceType.Smooth
		local st = Instance.new("Texture")
		st.Name = "Studs"
		st.Texture = STUDS
		st.Face = face
		st.StudsPerTileU = 1
		st.StudsPerTileV = 1
		st.ZIndex = 2
		st.Parent = p
	end
end

-- Second ton du damier, posé par une texture teintée sur les faces demandées, puis les studs en texture
-- par-dessus : la texture du damier cache les studs de la surface, alors la face devient lisse.
-- Le damier doit rester un peu transparent (0,02, invisible) : une texture tout à fait opaque est dessinée
-- à part, par-dessus les studs quel que soit leur ZIndex, et les cases claires perdaient leurs plots.
local function damier(p, couleurB, faces)
	for _, face in faces do
		p[SURFACE[face]] = Enum.SurfaceType.Smooth
		local t = Instance.new("Texture")
		t.Name = "Damier"
		t.Texture = DAMIER
		t.Face = face
		t.Color3 = couleurB
		t.Transparency = 0.02
		t.StudsPerTileU = CASE * 2
		t.StudsPerTileV = CASE * 2
		t.Parent = p
		local st = Instance.new("Texture")
		st.Name = "Studs"
		st.Texture = STUDS
		st.Face = face
		st.StudsPerTileU = 1
		st.StudsPerTileV = 1
		st.ZIndex = 2
		st.Parent = p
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

-- Emprise d'un stand : carré invisible au sol du spawn, coin -X -Z en (x, z), LookVector vers `avant`.
-- La cabane est construite dedans par cabanes.luau.
local function emprise(parent, x, z, cote, avant)
	local p = bloc(parent, "Emprise", x, z, cote, cote, Y_SPAWN, 0.2, BLANC)
	p.CFrame = CFrame.lookAt(p.Position, p.Position + avant)
	p.Transparency = 1
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	return p
end

-- Un étage de mur avec son herbe et ses coulures.
-- axe "X" : le mur longe X de a0 à a1 ; axe "Z" : il longe Z.
-- p = position de la face côté jeu (sur l'autre axe), s = sens vers l'extérieur (+1 ou -1).
-- relief : échelle de l'herbe (1 en zone 1) ; ses coulures × relief², pour garder le même nombre de Parts par zone.
local function etage(parent, nom, axe, a0, a1, p, s, epaisseur, yBas, yHaut, relief, cMur, cSommet, cMurB, cSommetB)
	local hHerbe = HERBE * relief
	local pas = 4 * math.round(relief * relief) -- largeur d'une coulure
	local function cadre(q0, q1, ya, yb, couleur, n)
		if axe == "X" then
			return boite(parent, n, a0, a1, ya, yb, q0, q1, couleur)
		end
		return boite(parent, n, q0, q1, ya, yb, a0, a1, couleur)
	end
	local corps = cadre(p, p + s * epaisseur, yBas, yHaut - hHerbe, cMur, nom)
	studs(corps, true)
	damier(corps, cMurB or nuance(cMur, -0.12), FACES_COTES)

	local herbe = cadre(p - s * DEBORD, p + s * epaisseur, yHaut - hHerbe, yHaut, cSommet, nom .. "Herbe")
	studs(herbe, true)
	damier(herbe, cSommetB or nuance(cSommet, 0.1), { Enum.NormalId.Top })
	studsTexture(herbe, FACES_COTES)

	-- Coulures : l'herbe descend un peu sur la face côté jeu, en relief de DEBORD
	local k = 0
	for a = a0, a1 - pas, pas do
		k += 1
		local l = COULURES[(k - 1) % #COULURES + 1] * pas / 4
		if l > 0 then
			local yb = yHaut - hHerbe
			local coulure
			if axe == "X" then
				coulure = boite(parent, nom .. "Coulure", a, a + pas, yb - l, yb, p - s * DEBORD, p, cSommet)
			else
				coulure = boite(parent, nom .. "Coulure", p - s * DEBORD, p, yb - l, yb, a, a + pas, cSommet)
			end
			studsTexture(coulure, FACES_COTES)
		end
	end
end

-- Mur en deux étages : en bas, pleine épaisseur de yBas à yEtage (étendue a0 → a1) ; en haut, reculé de RECUL
-- vers l'extérieur, de yEtage à yHaut (étendue b0 → b1, pour fermer les angles avec les murs voisins).
-- c = { mur, sommet, mur B, sommet B } ; relief (1 par défaut) : échelle de l'épaisseur, du recul et de l'herbe
local function mur(parent, nom, axe, a0, a1, b0, b1, p, s, yBas, yEtage, yHaut, c, relief)
	local f = relief or 1
	local recul, ep = RECUL * f, MUR * f
	etage(parent, nom .. "Bas", axe, a0, a1, p, s, ep + recul, yBas, yEtage, f, c[1], c[2], c[3], c[4])
	etage(parent, nom .. "Haut", axe, b0, b1, p + s * recul, s, ep, yEtage, yHaut, f, c[1], c[2], c[3], c[4])
end

-- Couleurs d'un biome : sol A, sol B, mur, sommet, mur B (ou nil), sommet B (ou nil)
local function couleurs(b)
	return rgb(b[2]), rgb(b[3]), rgb(b[4]), rgb(b[5]), b[6] and rgb(b[6]), b[7] and rgb(b[7])
end

local map
if ZONES_SEULES then
	map =
		assert(workspace:FindFirstChild("Map"), "Workspace.Map absente : lancer le script entier (ZONES_SEULES = nil)")
else
	local ancienne = workspace:FindFirstChild("Map")
	if ancienne then
		ancienne:Destroy()
	end
	map = dossier(workspace, "Map")
end

----------------------------------------------------------------- Spawn (surélevé)
if not ZONES_SEULES then
	local spawn = Instance.new("Folder")
	spawn.Name = "Spawn"
	local plaine = BIOMES[1]
	local cA, cB, cM, cS, cMB, cSB = couleurs(plaine)

	local sol = boite(spawn, "Sol", X_FOND, L_SPAWN, 0, Y_SPAWN, 0, W_SPAWN, cA)
	damier(sol, cB, { Enum.NormalId.Top })

	-- Mêmes hauteurs que les murs de la zone 1 (sol à y = 0) : ils se raccordent au couloir
	local murs = dossier(spawn, "Murs")
	local e = MUR + RECUL
	local c = { cM, cS, cMB, cSB }
	local yE, yH = H_ETAGE, 2 * H_ETAGE
	local L, W = L_SPAWN, W_SPAWN
	local F = X_FOND
	mur(murs, "MurNord", "X", F - e, L + e, F - e, L + e, 0, -1, 0, yE, yH, c)
	mur(murs, "MurSud", "X", F - e, L + e, F - e, L + e, W, 1, 0, yE, yH, c)
	mur(murs, "MurOuest", "Z", 0, W, -RECUL, W + RECUL, F, -1, 0, yE, yH, c)
	-- Les murs est s'arrêtent là où commencent ceux du couloir, qui partent du bord du spawn (x = L)
	mur(murs, "MurEst1", "Z", 0, Z_COULOIR - e, -RECUL, Z_COULOIR - e, L, 1, 0, yE, yH, c)
	mur(murs, "MurEst2", "Z", Z_COULOIR + LARGEUR + e, W, Z_COULOIR + LARGEUR + e, W + RECUL, L, 1, 0, yE, yH, c)

	local sl = Instance.new("SpawnLocation")
	sl.Name = "Spawn"
	sl.Anchored = true
	sl.Size = Vector3.new(30, 1, 30)
	-- Centré sur le retour, posé dessus
	sl.CFrame = CFrame.new(CENTRE_SPAWN + Vector3.new(0, Y_SPAWN + 0.4 + 0.5, 0) + DECALAGE)
	sl.Color = BLANC
	sl.Transparency = 1 -- invisible : le joueur apparaît sur le sol du spawn, sans plaque
	sl.CanCollide = false
	sl.TopSurface = Enum.SurfaceType.Studs
	sl.Neutral = true
	sl.Duration = 0
	sl.Parent = spawn

	local retour =
		bloc(spawn, "RetourSpawn", CENTRE_SPAWN.X - 8, CENTRE_SPAWN.Z - 8, 16, 16, Y_SPAWN, 0.4, rgb("#ffe0b0"))
	retour.Transparency = 1 -- repère du code seulement
	retour.CanCollide = false
	taguer(retour, "RetourSpawn")

	-- Aire de saut au niveau du spawn, dans l'ouverture du mur, sur un socle
	bloc(spawn, "SocleAireSaut", L_SPAWN, Z_COULOIR, AIRE, LARGEUR, 0, Y_SPAWN, cM)
	local aire = bloc(spawn, "AireSaut", L_SPAWN, Z_COULOIR, AIRE, LARGEUR, Y_SPAWN, 1, PAL.aireA)
	damier(aire, PAL.aireB, { Enum.NormalId.Top })
	taguer(aire, "AireSaut")

	spawn.Parent = map
end
task.wait()

----------------------------------------------------------------- Enclos (sur le spawn)
if not ZONES_SEULES then
	local enclosDossier = Instance.new("Folder")
	enclosDossier.Name = "Enclos"
	local cBois = PAL.boisCloture
	local Y = Y_SPAWN
	for n = 1, 5 do
		local x, z = X_FOND + MARGE_X, MARGE_Z + (ENCLOS_Z + ECART) * (n - 1)
		local EX, EZ = ENCLOS_X, ENCLOS_Z
		local e = Instance.new("Model")
		e.Name = "Enclos" .. n

		-- Sol : repère invisible (taille de l'enclos, clôture, promenade des animaux) ; on voit le spawn dessous
		local sol = bloc(e, "Sol", x, z, EX, EZ, Y, 0.2, BLANC)
		sol.Transparency = 1
		sol.CanCollide = false
		e.PrimaryPart = sol
		-- Clôture de 4 de haut, avec une entrée de 12 au milieu du côté +X
		local cote = (EZ - 12) / 2
		bloc(e, "Cloture", x, z, EX, 1, Y, 4, cBois)
		bloc(e, "Cloture", x, z + EZ - 1, EX, 1, Y, 4, cBois)
		bloc(e, "Cloture", x, z, 1, EZ, Y, 4, cBois)
		bloc(e, "Cloture", x + EX - 1, z, 1, cote, Y, 4, cBois)
		bloc(e, "Cloture", x + EX - 1, z + EZ - cote, 1, cote, Y, 4, cBois)
		local panneau = bloc(e, "Panneau", x + EX / 2 - 6, z + EZ / 2 - 1, 12, 2, Y + 14, 6, BLANC)
		panneau.Transparency = 1
		panneau.CanCollide = false
		-- Panneau d'amélioration (T-305) : petit panneau en bois, comme la clôture Bois, devant l'enclos,
		-- à gauche de l'entrée, tourné vers +X. Le code écrit sur la face +X de la « Planche ».
		local pa = Instance.new("Model")
		pa.Name = "PanneauAgrandir"
		local px, pz = x + EX + 2.5, z + EZ / 2 - 6 - 4.5 -- centre des poteaux
		for _, dz in { -2.6, 2.6 } do
			studs(bloc(pa, "Poteau", px - 0.4, pz + dz - 0.4, 0.8, 0.8, Y, 4.6, PAL.boisPanneauPoteau), true)
		end
		local planche = bloc(pa, "Planche", px + 0.4, pz - 3.2, 0.6, 6.4, Y + 1.6, 3.4, PAL.boisPanneau)
		studs(planche, true)
		studs(bloc(pa, "Rebord", px + 0.3, pz - 3.4, 0.8, 6.8, Y + 5, 0.3, PAL.boisPanneauPoteau), true)
		pa.PrimaryPart = planche
		pa.Parent = e
		taguer(e, "Enclos", { Numero = n })

		-- Poste de squat : devant l'enclos, haut de l'enclos + 6
		local ps = Instance.new("Model")
		ps.Name = "PosteSquat"
		local sx, sz = X_POSTES, z + 6
		-- Emprise invisible au sol (LookVector : là où regarde le joueur, vers le couloir) : le service PostesSquat
		-- y pose la machine à squat et son cercle de tirets au lancement
		ps.PrimaryPart = emprise(ps, sx, sz, 16, Vector3.xAxis)
		local pc = bloc(ps, "PanneauCharge", sx + 4, sz + 7, 8, 2, Y + 13, 4, BLANC)
		pc.Transparency = 1
		pc.CanCollide = false
		taguer(ps, "PosteSquat", { Enclos = n })
		ps.Parent = e

		-- Stand de chaussures : contre l'enclos, haut de l'enclos + 28, tourné vers -Z (vers le poste de squat),
		-- comme KHALDI l'a placé sur l'enclos 3 (visible du seul propriétaire, côté client). Cabane : cabanes.luau.
		local sc = Instance.new("Model")
		sc.Name = "StandChaussures"
		sc.PrimaryPart = emprise(sc, X_POSTES - 9, z + 28, 22, -Vector3.zAxis)
		taguer(sc, "StandChaussures", { Enclos = n })
		sc.Parent = e

		e.Parent = enclosDossier
	end
	enclosDossier.Parent = map
end
task.wait()

----------------------------------------------------------------- Stand de vente
if not ZONES_SEULES then
	local stands = Instance.new("Folder")
	stands.Name = "Stands"
	local sv = Instance.new("Model")
	sv.Name = "StandVente"
	-- Près de l'aire de saut, du côté +Z de l'ouverture du couloir, tourné vers -X (vers les enclos) :
	-- position choisie par KHALDI dans Studio. Cabane : cabanes.luau.
	sv.PrimaryPart = emprise(sv, 120.64, 196.74, 28, -Vector3.xAxis)
	taguer(sv, "StandVente")
	sv.Parent = stands
	stands.Parent = map
end
task.wait()

----------------------------------------------------------------- Couloir en escalier (une marche par zone)
local couloir = (ZONES_SEULES and map:FindFirstChild("Couloir")) or dossier(map, "Couloir")
local premiere, derniere = 1, NB_ZONES
if ZONES_SEULES then
	premiere, derniere = ZONES_SEULES[1], ZONES_SEULES[2]
end
-- Agrandissement de la zone n, et longueur de ses sous-zones (multiple de 4, une case du damier)
local function tailleZone(n)
	return 1 + (AGRANDISSEMENT - 1) * (n - 1) / (NB_ZONES - 1)
end
local function longueurSousZone(n)
	return CASE * math.round(SOUS_ZONE * tailleZone(n) / CASE)
end
local debut = X_COULOIR -- début de la zone n, en X
for n = 1, premiere - 1 do
	debut += 3 * longueurSousZone(n)
end
for n = premiere, derniere do
	local b = BIOMES[n]
	-- Zone existante (mode zones seules) : on garde le dossier et son Decor, on refait sol, murs et sous-zones
	local zone = couloir:FindFirstChild("Zone" .. n)
	if zone then
		for _, nom in { "Sol", "Murs", "SousZone1", "SousZone2", "SousZone3" } do
			local ancien = zone:FindFirstChild(nom)
			if ancien then
				ancien:Destroy()
			end
		end
	else
		zone = Instance.new("Folder")
		zone.Name = "Zone" .. n
	end
	zone:SetAttribute("Biome", b[1])
	local x0 = debut
	local sousZone = longueurSousZone(n)
	debut += 3 * sousZone
	local cA, cB, cM, cS, cMB, cSB = couleurs(b)
	local sol = dossier(zone, "Sol")
	local murs = dossier(zone, "Murs")
	local y = -MARCHE * (n - 1) -- dessus du sol de toute la zone
	local yBas = y - EPAISSEUR_SOL - MARCHE
	-- Longueur et étages × taille ; largeur, épaisseurs, corniche et herbe × racine de taille, comme le décor
	local taille = tailleZone(n)
	local relief = math.sqrt(taille)
	local largeur = 2 * math.round(LARGEUR * relief / 2)
	local zCouloir = (W_SPAWN - largeur) / 2
	local hEtage = math.round(H_ETAGE * taille)

	for k = 1, 3 do
		local xs = x0 + sousZone * (k - 1)
		local t = (k == 1) and 0.08 or ((k == 3) and -0.08 or 0)

		bloc(sol, "Bande", xs, zCouloir, BANDE, largeur, yBas, y - yBas, SABLE_BLANC)
		local dalle =
			bloc(sol, "Dalle" .. k, xs + BANDE, zCouloir, sousZone - BANDE, largeur, yBas, y - yBas, nuance(cA, t))
		damier(dalle, nuance(cB, t), { Enum.NormalId.Top })

		local sz = bloc(zone, "SousZone" .. k, xs, zCouloir, sousZone, largeur, y, 2, BLANC)
		sz.Transparency = 1
		sz.CanCollide = false
		sz.CastShadow = false
		taguer(sz, "SousZone", { Zone = n, SousZone = k })
	end

	-- Un mur de chaque côté par zone. Zone 1 : il part du bord du spawn (x = L_SPAWN) pour s'y raccorder.
	-- Dernière zone : l'étage du haut se prolonge jusqu'à celui du mur du fond.
	local e = (MUR + RECUL) * relief
	local c = { cM, cS, cMB, cSB }
	local a0 = (n == 1) and L_SPAWN or x0
	local b0 = (n == 1) and (L_SPAWN + RECUL) or x0
	local a1 = debut
	local b1 = (n == NB_ZONES) and (a1 + RECUL * relief) or a1
	mur(murs, "MurGauche", "X", a0, a1, b0, b1, zCouloir, -1, yBas, y + hEtage, y + 2 * hEtage, c, relief)
	mur(murs, "MurDroit", "X", a0, a1, b0, b1, zCouloir + largeur, 1, yBas, y + hEtage, y + 2 * hEtage, c, relief)

	if n == NB_ZONES then
		local z0, z1 = zCouloir - e, zCouloir + largeur + e
		mur(murs, "MurFond", "Z", z0, z1, z0, z1, a1, 1, yBas, y + hEtage, y + 2 * hEtage, c, relief)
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
