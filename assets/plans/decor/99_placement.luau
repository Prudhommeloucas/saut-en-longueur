--!nocheck
-- Décor des biomes, étape finale : pose les modèles dans les zones du couloir. Après 00 à 10.
-- Relancer remplace le décor : les dossiers Decor des zones et ServerStorage.Decor, pour les seuls biomes
-- chargés (00_outils puis 11_nuages seul, par exemple : seule la zone 11 est refaite).
-- Le spawn n'a pas de décor (choix de KHALDI) : un ancien dossier Spawn.Decor est supprimé.
--
-- Répartition par zone (choix de KHALDI) : 2/3 des modèles sur le sol, 1/3 sur les murs.
--   Sol      : sur le sol du couloir, dans une bande le long de chaque mur ; le milieu du couloir
--              reste libre pour les atterrissages et les animaux. Arbres près du mur, éléments partout.
--   Corniche : bande du haut de l'étage du bas (24 de large). Arbres au fond, éléments devant.
--   Sommet   : haut de l'étage du haut (20 de large). Surtout des arbres.
--   Mur      : éléments « mur » (lianes, cascade) accrochés au bord de la corniche, côté couloir.
-- Les murs sont lus sur la map (rien n'est codé en dur pour une zone).
-- Zones de plus en plus grandes (H-018) : les réglages valent pour la zone 1 (couloir de 80). Ailleurs, les distances
-- au sol suivent la largeur de la zone ; la taille des modèles et la corniche suivent sa racine carrée (map.luau), ce
-- qui garde le même nombre de modèles et la même densité.
-- Chaque modèle porte l'attribut Emplacement (Sol, Corniche, Sommet, Mur).

local D = _G.Decor
local E = D.entre
local map = workspace.Map
local ServerStorage = game:GetService("ServerStorage")

-- Réglages du décor (pas de l'équilibrage du jeu : seulement la quantité, la place et la taille du décor)
local LARGEUR_ZONE_1 = 80
local R = {
	parZone = 66, -- modèles par zone, murs et sol compris
	partSol = 2 / 3,
	sol = {
		bande = 26, -- largeur décorée le long de chaque mur (le couloir fait 80 : il reste 28 libres au milieu)
		partArbres = 0.35,
		distanceArbres = { 5, 16 },
		distanceDecor = { 2.5, 26 },
		echelleArbres = { 1, 1.25 },
		echelleDecor = { 1, 1.35 },
	},
	murs = {
		mur = 2, -- éléments accrochés à la face, par mur, si le biome en a
		partCornicheArbres = 0.4,
		partCornicheDecor = 0.35, -- le reste va au sommet
		fondArbres = 7,
		devant = 18,
		echelleArbres = { 1.2, 1.45 },
		echelleDecor = { 1.3, 1.7 },
		echelleSommet = { 1.5, 1.85 },
	},
	marge = 4, -- distance mini aux bouts d'une bande
	essais = 10, -- tentatives par modèle avant d'abandonner une place
}

local function aabb(p)
	local h = p.Size / 2
	return p.Position - h, p.Position + h
end

-- Boîte englobante d'un modèle, alignée sur les axes du monde
local function boite(m)
	local cf, s = m:GetBoundingBox()
	local h = s / 2
	local rx, uy, lz = cf.RightVector, cf.UpVector, cf.LookVector
	local e = Vector3.new(
		math.abs(rx.X) * h.X + math.abs(uy.X) * h.Y + math.abs(lz.X) * h.Z,
		math.abs(rx.Y) * h.X + math.abs(uy.Y) * h.Y + math.abs(lz.Y) * h.Z,
		math.abs(rx.Z) * h.X + math.abs(uy.Z) * h.Y + math.abs(lz.Z) * h.Z
	)
	return cf.Position - e, cf.Position + e
end

local function chevauche(a0, a1, b0, b1)
	return a0.X < b1.X and b0.X < a1.X and a0.Y < b1.Y and b0.Y < a1.Y and a0.Z < b1.Z and b0.Z < a1.Z
end

local function reduite(a0, a1, f)
	local c, h = (a0 + a1) / 2, (a1 - a0) / 2
	h = Vector3.new(h.X * f, h.Y, h.Z * f)
	return c - h, c + h
end

-- Corps des murs de toute la map : étages du haut (pour les troncs) et du bas (pour le décor du sol)
local hauts, bas = {}, {}
for _, p in map:GetDescendants() do
	if p:IsA("BasePart") and p.Name:match("^Mur") and not p.Name:match("Coulure") then
		local a0, a1 = aabb(p)
		table.insert(p.Name:match("Haut") and hauts or bas, { a0, a1 })
	end
end

-- Bandes d'un dossier de murs : pour chaque mur à deux étages, sa corniche, son sommet et sa face
local function bandes(murs)
	local res = {}
	for _, b in murs:GetChildren() do
		local prefixe = b:IsA("BasePart") and b.Name:match("^(.*)BasHerbe$")
		local h = prefixe and murs:FindFirstChild(prefixe .. "HautHerbe")
		if h then
			local b0, b1 = aabb(b)
			local h0, h1 = aabb(h)
			local axe = (b.Size.X < b.Size.Z) and "X" or "Z"
			local long = (axe == "X") and "Z" or "X"
			local lo, hi, sens
			if h0[axe] <= b0[axe] + 0.5 then
				lo, hi, sens = h1[axe], b1[axe], 1
			else
				lo, hi, sens = b0[axe], h0[axe], -1
			end
			table.insert(res, {
				nom = prefixe,
				axe = axe,
				sens = sens,
				normale = (axe == "X") and Vector3.new(sens, 0, 0) or Vector3.new(0, 0, sens),
				fondCorniche = (sens == 1) and lo or hi,
				face = (sens == 1) and hi or lo,
				corniche = { l0 = b0[long], l1 = b1[long], y = b1.Y },
				sommet = { a = (h0[axe] + h1[axe]) / 2, l0 = h0[long], l1 = h1[long], y = h1.Y },
			})
		end
	end
	table.sort(res, function(x, y)
		return x.nom < y.nom
	end)
	return res
end

local function point(bande, a, l, y)
	if bande.axe == "X" then
		return Vector3.new(a, y, l)
	end
	return Vector3.new(l, y, a)
end

-- Pose un modèle ; le retire s'il heurte un autre décor, si son tronc entre dans un étage du haut
-- ou si (pour le sol) il entre dans un mur
local function poser(ctx, entree, cf, echelle, emplacement, options)
	options = options or {}
	local ok, m = pcall(entree.f, Random.new(ctx.r:NextInteger(1, 2 ^ 30)), options.ctx)
	if not ok then
		warn("[Decor] " .. entree.nom .. " : " .. tostring(m))
		return nil
	end
	if echelle ~= 1 then
		m:ScaleTo(echelle)
	end
	m:PivotTo(cf)
	local a0, a1 = boite(m)
	local r0, r1 = reduite(a0, a1, 0.8)
	local refus = false
	for _, o in ctx.occupes do
		if chevauche(r0, r1, o[1], o[2]) then
			refus = true
			break
		end
	end
	if not refus and not options.mur then
		local p = cf.Position
		local t0, t1 = p + Vector3.new(-1.2, 0.5, -1.2), p + Vector3.new(1.2, 3, 1.2)
		for _, hb in hauts do
			if chevauche(t0, t1, hb[1], hb[2]) then
				refus = true
				break
			end
		end
	end
	if not refus and options.sol then
		local s0, s1 = reduite(a0, a1, 0.9)
		s0 += Vector3.new(0, 0.5, 0)
		for _, bb in bas do
			if chevauche(s0, s1, bb[1], bb[2]) then
				refus = true
				break
			end
		end
	end
	if refus then
		m:Destroy()
		return nil
	end
	table.insert(ctx.occupes, { r0, r1 })
	m:SetAttribute("Emplacement", emplacement)
	m.Parent = ctx.dossier
	ctx.n[emplacement] = (ctx.n[emplacement] or 0) + 1
	return m
end

-- Pose « quota » modèles ; tirage() propose une place, renvoie les arguments de poser()
local function remplir(ctx, quota, tirage)
	local poses, essais = 0, 0
	while poses < quota and essais < quota * R.essais do
		essais += 1
		local entree, cf, echelle, emplacement, options = tirage()
		if entree and poser(ctx, entree, cf, echelle, emplacement, options) then
			poses += 1
		end
	end
end

local function lacet(r)
	return CFrame.Angles(0, math.rad(r:NextInteger(0, 3) * 90), 0)
end

local function parmi(r, liste, filtre)
	local t = {}
	for _, e in liste do
		if not filtre or filtre(e) then
			table.insert(t, e)
		end
	end
	if #t == 0 then
		return nil
	end
	return t[r:NextInteger(1, #t)]
end

local function sansMur(e)
	return not e.mur
end
local function grand(e)
	return not e.mur and not e.petit
end
local function estMur(e)
	return e.mur
end

local function decorerZone(ctx, biome, murs, sol)
	local r = ctx.r
	local liste = bandes(murs)
	local nb = #liste
	local quotaMurs = math.floor(R.parZone * (1 - R.partSol) / nb + 0.5)
	local quotaSol = math.floor(R.parZone * R.partSol / nb + 0.5)
	local M, S = R.murs, R.sol
	local taille = sol.largeur / LARGEUR_ZONE_1
	local relief = math.sqrt(taille)
	local marge = R.marge * relief
	-- Place le long d'un mur : en X pour les côtés ; en Z pour le mur du fond, hors du milieu (atterrissages)
	local function lelong(b)
		if b.axe == "X" then
			local d = E(r, marge, S.bande * taille)
			return r:NextNumber() < 0.5 and sol.z0 + d or sol.z1 - d
		end
		return E(r, sol.l0 + marge, sol.l1 - marge)
	end
	-- Murs d'abord (les cascades débordent sur le sol), puis le sol
	for _, b in liste do
		local c, s = b.corniche, b.sommet
		local reste = quotaMurs
		if parmi(r, biome.decors, estMur) then
			remplir(ctx, M.mur, function()
				local p = point(b, b.face, lelong(b), c.y)
				local mur = { mur = true, ctx = { hauteur = (c.y - sol.y) / taille } }
				return parmi(r, biome.decors, estMur), CFrame.lookAt(p, p + b.normale), taille, "Mur", mur
			end)
			reste -= M.mur
		end
		local nArbres = math.floor(reste * M.partCornicheArbres + 0.5)
		local nDecor = math.floor(reste * M.partCornicheDecor + 0.5)
		local nSommet = reste - nArbres - nDecor
		remplir(ctx, nArbres, function()
			local a = b.fondCorniche + b.sens * relief * (M.fondArbres + E(r, -1, 1))
			local p = point(b, a, E(r, c.l0 + marge, c.l1 - marge), c.y)
			return parmi(r, biome.arbres),
				CFrame.new(p) * lacet(r),
				relief * E(r, table.unpack(M.echelleArbres)),
				"Corniche"
		end)
		remplir(ctx, nDecor, function()
			local a = b.fondCorniche + b.sens * relief * (M.devant + E(r, -1.5, 1.5))
			local p = point(b, a, E(r, c.l0 + marge, c.l1 - marge), c.y)
			return parmi(r, biome.decors, sansMur),
				CFrame.new(p) * lacet(r),
				relief * E(r, table.unpack(M.echelleDecor)),
				"Corniche"
		end)
		remplir(ctx, nSommet, function()
			local p = point(b, s.a + relief * E(r, -2, 2), E(r, s.l0 + marge, s.l1 - marge), s.y)
			if r:NextNumber() < 0.75 then
				return parmi(r, biome.arbres),
					CFrame.new(p) * lacet(r),
					relief * E(r, table.unpack(M.echelleSommet)),
					"Sommet"
			end
			return parmi(r, biome.decors, grand), CFrame.new(p) * lacet(r), relief * M.echelleSommet[1], "Sommet"
		end)
	end
	for _, b in liste do
		remplir(ctx, quotaSol, function()
			local l = lelong(b)
			if r:NextNumber() < S.partArbres then
				local p = point(b, b.face + b.sens * taille * E(r, table.unpack(S.distanceArbres)), l, sol.y)
				return parmi(r, biome.arbres),
					CFrame.new(p) * lacet(r),
					relief * E(r, table.unpack(S.echelleArbres)),
					"Sol",
					{ sol = true }
			end
			local p = point(b, b.face + b.sens * taille * E(r, table.unpack(S.distanceDecor)), l, sol.y)
			return parmi(r, biome.decors, sansMur),
				CFrame.new(p) * lacet(r),
				relief * E(r, table.unpack(S.echelleDecor)),
				"Sol",
				{ sol = true }
		end)
	end
end

-- Pas de décor au spawn
local ancienSpawn = map.Spawn:FindFirstChild("Decor")
if ancienSpawn then
	ancienSpawn:Destroy()
end

local zones = {}
for _, z in map.Couloir:GetChildren() do
	local i = tonumber(z.Name:match("^Zone(%d+)$"))
	if i then
		zones[i] = z
	end
end
local compte, parts, detail = { Sol = 0, Corniche = 0, Sommet = 0, Mur = 0 }, 0, {}
for i, zone in zones do
	local biome = D.biomes[zone:GetAttribute("Biome")]
	if biome then
		local y, x0, x1 = -math.huge, math.huge, -math.huge
		local z0, z1 = math.huge, -math.huge
		for _, p in zone.Sol:GetChildren() do
			if p:IsA("BasePart") then
				local a0, a1 = aabb(p)
				y = math.max(y, a1.Y)
				x0, x1 = math.min(x0, a0.X), math.max(x1, a1.X)
				z0, z1 = math.min(z0, a0.Z), math.max(z1, a1.Z)
			end
		end
		local ancien = zone:FindFirstChild("Decor")
		if ancien then
			ancien:Destroy()
		end
		local dossier = Instance.new("Folder")
		dossier.Name = "Decor"
		local ctx = { r = Random.new(1000 + i), dossier = dossier, occupes = {}, n = {} }
		decorerZone(ctx, biome, zone.Murs, { y = y, l0 = x0, l1 = x1, z0 = z0, z1 = z1, largeur = z1 - z0 })
		dossier.Parent = zone
		local n = 0
		for k, v in ctx.n do
			compte[k] += v
			n += v
		end
		for _, d in dossier:GetDescendants() do
			if d:IsA("BasePart") then
				parts += 1
			end
		end
		table.insert(detail, ("%s %d (sol %d)"):format(zone.Name, n, ctx.n.Sol or 0))
		task.wait()
	end
end

-- Modèles de référence : une variante de chaque, rangés par biome dans ServerStorage.Decor.
-- Seuls les dossiers des biomes chargés sont remplacés (on peut ne lancer qu'un fichier de biome).
do
	local racine = ServerStorage:FindFirstChild("Decor")
	if not racine then
		racine = Instance.new("Folder")
		racine.Name = "Decor"
	end
	for nom, b in D.biomes do
		local ancien = racine:FindFirstChild(nom)
		if ancien then
			ancien:Destroy()
		end
		local f = Instance.new("Folder")
		f.Name = nom
		for _, liste in { b.arbres, b.decors } do
			for _, e in liste do
				local m = e.f(Random.new(1), { hauteur = 30 })
				m:SetAttribute(
					"Type",
					e.mur and "Mur" or (liste == b.arbres and "Arbre" or (e.petit and "Petit" or "Decor"))
				)
				m.Parent = f
			end
		end
		f.Parent = racine
	end
	racine.Parent = ServerStorage
end

local total = compte.Sol + compte.Corniche + compte.Sommet + compte.Mur
return ("Décor posé : %d modèles (sol %d, corniches %d, sommets %d, faces %d), %d pièces\n%s"):format(
	total,
	compte.Sol,
	compte.Corniche,
	compte.Sommet,
	compte.Mur,
	parts,
	table.concat(detail, ", ")
)
