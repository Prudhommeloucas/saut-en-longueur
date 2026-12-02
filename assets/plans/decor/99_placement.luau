--!nocheck
-- Décor des biomes, étape finale : pose les modèles sur la map. Après 00 à 10.
-- Relancer remplace le décor : les dossiers Decor du spawn et des zones, et ServerStorage.Decor.
--
-- Où va le décor (lu sur les murs, rien n'est codé en dur pour une zone) :
--   Corniche : bande du haut de l'étage du bas, devant l'étage du haut (24 de large).
--              Une rangée d'arbres au fond, une rangée d'éléments devant.
--   Sommet   : haut de l'étage du haut (20 de large). Arbres, quelques gros éléments.
--   Mur      : éléments « mur » (lianes, cascade) accrochés au bord de la corniche, côté couloir.
--   Pied     : petits éléments au pied des murs du couloir, collés au mur (zones seulement).
-- Chaque modèle porte l'attribut Emplacement (Corniche, Sommet, Mur, Pied).

local D = _G.Decor
local E = D.entre
local map = workspace.Map
local ServerStorage = game:GetService("ServerStorage")

-- Réglages du décor (pas de l'équilibrage du jeu : seulement la densité et la taille du décor)
local R = {
	corniche = { fondArbres = 7, pasArbres = { 18, 26 }, echelleArbres = { 1.2, 1.45 } },
	devant = { decalage = 18, pas = { 13, 21 }, echelle = { 1.3, 1.7 } },
	sommet = { pas = { 26, 38 }, echelleArbres = { 1.5, 1.85 }, partArbres = 0.75, echelleDecor = 1.8 },
	mur = { pas = { 28, 46 } },
	pied = { pas = { 20, 34 }, distance = { 2.5, 4.5 }, echelle = { 0.9, 1.15 } },
	marge = 3, -- distance mini aux bouts d'une bande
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

-- Réduit une boîte en largeur (pour tolérer que les feuillages se frôlent)
local function reduite(a0, a1, f)
	local c, h = (a0 + a1) / 2, (a1 - a0) / 2
	h = Vector3.new(h.X * f, h.Y, h.Z * f)
	return c - h, c + h
end

-- Corps des étages du haut de toute la map : un tronc ne doit jamais y entrer
local hauts = {}
for _, p in map:GetDescendants() do
	if p:IsA("BasePart") and p.Name:match("^Mur.*Haut") and not p.Name:match("Coulure") then
		local a0, a1 = aabb(p)
		table.insert(hauts, { a0, a1 })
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

-- Pose un modèle ; le retire s'il heurte un autre décor ou si son tronc entre dans un mur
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
	local r0, r1 = reduite(a0, a1, options.serre or 0.8)
	for _, o in ctx.occupes do
		if chevauche(r0, r1, o[1], o[2]) then
			m:Destroy()
			return nil
		end
	end
	if not options.mur then
		local p = cf.Position
		local t0, t1 = p + Vector3.new(-1.2, 0.5, -1.2), p + Vector3.new(1.2, 3, 1.2)
		for _, hb in hauts do
			if chevauche(t0, t1, hb[1], hb[2]) then
				m:Destroy()
				return nil
			end
		end
	end
	table.insert(ctx.occupes, { r0, r1 })
	m:SetAttribute("Emplacement", emplacement)
	m.Parent = ctx.dossier
	ctx.n += 1
	return m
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
local function petit(e)
	return e.petit and not e.mur
end

-- Décore les murs d'un dossier (spawn ou zone)
local function decorer(ctx, biome, murs, sol)
	local r = ctx.r
	for _, b in bandes(murs) do
		local c = b.corniche
		-- Corniche, rangée du fond : arbres
		local l = c.l0 + E(r, R.marge, R.corniche.pasArbres[1])
		while l < c.l1 - R.marge do
			local a = b.fondCorniche + b.sens * (R.corniche.fondArbres + E(r, -1, 1))
			local p = point(b, a, l, c.y)
			poser(
				ctx,
				parmi(r, biome.arbres),
				CFrame.new(p) * lacet(r),
				E(r, table.unpack(R.corniche.echelleArbres)),
				"Corniche"
			)
			l += E(r, table.unpack(R.corniche.pasArbres))
		end
		-- Corniche, rangée de devant : éléments
		l = c.l0 + E(r, R.marge, R.devant.pas[1])
		while l < c.l1 - R.marge do
			local a = b.fondCorniche + b.sens * (R.devant.decalage + E(r, -1.5, 1.5))
			local p = point(b, a, l, c.y)
			poser(
				ctx,
				parmi(r, biome.decors, sansMur),
				CFrame.new(p) * lacet(r),
				E(r, table.unpack(R.devant.echelle)),
				"Corniche"
			)
			l += E(r, table.unpack(R.devant.pas))
		end
		-- Sommet : surtout des arbres
		local s = b.sommet
		l = s.l0 + E(r, R.marge, R.sommet.pas[1])
		while l < s.l1 - R.marge do
			local p = point(b, s.a + E(r, -2, 2), l, s.y)
			if r:NextNumber() < R.sommet.partArbres then
				poser(
					ctx,
					parmi(r, biome.arbres),
					CFrame.new(p) * lacet(r),
					E(r, table.unpack(R.sommet.echelleArbres)),
					"Sommet"
				)
			else
				local e = parmi(r, biome.decors, grand)
				if e then
					poser(ctx, e, CFrame.new(p) * lacet(r), R.sommet.echelleDecor, "Sommet")
				end
			end
			l += E(r, table.unpack(R.sommet.pas))
		end
		-- Face du mur et pied du mur : seulement le long du sol de la zone
		if sol then
			local l0, l1 = sol.l0 + 4, sol.l1 - 4
			local mur = parmi(r, biome.decors, function(e)
				return e.mur
			end)
			if mur then
				l = l0 + E(r, 4, R.mur.pas[1])
				while l < l1 do
					local p = point(b, b.face, l, c.y)
					local e = parmi(r, biome.decors, function(x)
						return x.mur
					end)
					poser(
						ctx,
						e,
						CFrame.lookAt(p, p + b.normale),
						1,
						"Mur",
						{ mur = true, ctx = { hauteur = c.y - sol.y } }
					)
					l += E(r, table.unpack(R.mur.pas))
				end
			end
			l = l0 + E(r, 2, R.pied.pas[1])
			while l < l1 do
				local e = parmi(r, biome.decors, petit)
				if not e then
					break
				end
				local p = point(b, b.face + b.sens * E(r, table.unpack(R.pied.distance)), l, sol.y)
				poser(ctx, e, CFrame.new(p) * lacet(r), E(r, table.unpack(R.pied.echelle)), "Pied")
				l += E(r, table.unpack(R.pied.pas))
			end
		end
	end
end

local function nouveauDossier(parent)
	local ancien = parent:FindFirstChild("Decor")
	if ancien then
		ancien:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = "Decor"
	return f
end

local total, parts = 0, 0
local function compter(dossier)
	for _, d in dossier:GetDescendants() do
		if d:IsA("BasePart") then
			parts += 1
		end
	end
end

-- Spawn (biome Plaine) : corniches et sommets seulement, le sol est occupé par les enclos
do
	local spawn = map.Spawn
	local ctx = { r = Random.new(7), dossier = nouveauDossier(spawn), occupes = {}, n = 0 }
	decorer(ctx, D.biomes[spawn:GetAttribute("Biome") or "Plaine"], spawn.Murs, nil)
	ctx.dossier.Parent = spawn
	compter(ctx.dossier)
	total += ctx.n
	task.wait()
end

-- Zones du couloir
local zones = {}
for _, z in map.Couloir:GetChildren() do
	local i = tonumber(z.Name:match("^Zone(%d+)$"))
	if i then
		zones[i] = z
	end
end
for i, zone in zones do
	local biome = D.biomes[zone:GetAttribute("Biome")]
	if biome then
		local y, x0, x1 = -math.huge, math.huge, -math.huge
		for _, p in zone.Sol:GetChildren() do
			if p:IsA("BasePart") then
				local a0, a1 = aabb(p)
				y = math.max(y, a1.Y)
				x0, x1 = math.min(x0, a0.X), math.max(x1, a1.X)
			end
		end
		local ctx = { r = Random.new(1000 + i), dossier = nouveauDossier(zone), occupes = {}, n = 0 }
		decorer(ctx, biome, zone.Murs, { y = y, l0 = x0, l1 = x1 })
		ctx.dossier.Parent = zone
		compter(ctx.dossier)
		total += ctx.n
		task.wait()
	end
end

-- Modèles de référence : une variante de chaque, rangés par biome dans ServerStorage.Decor
do
	local ancien = ServerStorage:FindFirstChild("Decor")
	if ancien then
		ancien:Destroy()
	end
	local racine = Instance.new("Folder")
	racine.Name = "Decor"
	for nom, b in D.biomes do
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

return ("Décor posé : %d modèles, %d pièces"):format(total, parts)
