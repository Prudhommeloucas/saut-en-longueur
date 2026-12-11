--!nocheck
-- Machines à squat, série 3 (demande de KHALDI, 2026-12-11, T-409) : cinq nouvelles cages, pour qu'il y ait
-- vingt machines, une par groupe de trois niveaux de cage. Même charpente et même DA que les séries 1 et 2
-- (outils repris tels quels de machines_squat_2.luau).
--   Glace      : cage de glace translucide, neige sur les traverses, stalactites, cristaux, bonhomme de neige.
--   Mecanique  : cuivre et laiton, bagues, engrenages sur les côtés, manomètre, cheminée qui fume.
--   Sakura     : torii rouge et noir, plancher de bois, lanternes de pierre, cerisier en fleurs, pétales.
--   Foudre     : nuage d'orage au-dessus de la cage, éclairs en Neon, orbes électriques, pluie.
--   Neon       : cage noire à tubes lumineux, grille au sol, anneaux holographiques, cubes qui flottent.
-- Pas de faces superposées : toute pièce qui en touche une autre diffère d'au moins 0,05 stud (vérifié par
-- verif_faces.luau).
--
-- À coller dans execute_luau du MCP Roblox Studio (contexte Edit). Relancer remplace ces cinq-là seulement :
--   - ServerStorage.MachinesSquat.<Nom> (les autres sont gardées) ;
--   - Workspace.VitrineSquat3 : les cinq côte à côte, à côté de VitrineSquat2. La supprimer après usage.

local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")

local ORIGINE = Vector3.new(0, 300, 4300)
local ECART = 20
local MANNEQUINS = true

local function rgb(h)
	return Color3.fromHex(h)
end

local S = Enum.SurfaceType
local NEON = Enum.Material.Neon
local CYL = Enum.PartType.Cylinder
local BOULE = Enum.PartType.Ball
local ETINCELLE = "rbxasset://textures/particles/sparkles_main.dds"

-- Une Part ancrée. o : materiau, transparence, collision (false), forme, ombre (false).
local function part(parent, nom, couleur, taille, cf, o)
	o = o or {}
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.Size = taille
	p.CFrame = cf
	p.Color = rgb(couleur)
	p.Material = o.materiau or Enum.Material.Plastic
	p.Transparency = o.transparence or 0
	p.CanCollide = o.collision ~= false
	p.CastShadow = o.ombre ~= false
	if o.forme then
		p.Shape = o.forme
	end
	local avecStuds = p.Material ~= NEON and not o.forme
	for _, face in { "Top", "Front", "Back", "Left", "Right" } do
		p[face .. "Surface"] = avecStuds and S.Studs or S.Smooth
	end
	p.BottomSurface = avecStuds and S.Inlet or S.Smooth
	p.Parent = parent
	return p
end

-- Cylindre dont l'axe suit X (barre, disques vus de face sur la barre)
local function cyl(parent, nom, couleur, long, diam, cf, o)
	o = o or {}
	o.forme = CYL
	return part(parent, nom, couleur, Vector3.new(long, diam, diam), cf, o)
end

-- Cylindre posé à plat (axe vertical)
local function disqueSol(parent, nom, couleur, diam, epais, cf, o)
	o = o or {}
	o.forme = CYL
	return part(parent, nom, couleur, Vector3.new(epais, diam, diam), cf * CFrame.Angles(0, 0, math.rad(90)), o)
end

local function contour(m)
	local h = Instance.new("Highlight")
	h.Name = "Contour"
	h.FillTransparency = 1
	h.OutlineColor = Color3.new(0, 0, 0)
	h.OutlineTransparency = 0 -- le trait ne fait que 1 à 2 pixels : à 0,35 il ne se voyait presque plus
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Parent = m
end

local function paillettes(p, couleurs, taux, o)
	o = o or {}
	local e = Instance.new("ParticleEmitter")
	e.Name = "Paillettes"
	e.Texture = ETINCELLE
	e.Color = ColorSequence.new(rgb(couleurs[1]), rgb(couleurs[2] or couleurs[1]))
	e.LightEmission = 1
	e.Rate = taux
	e.Lifetime = NumberRange.new(o.vieMin or 1, o.vieMax or 2)
	e.Speed = NumberRange.new(o.vitesse or 0.6)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.3, o.taille or 0.35),
		NumberSequenceKeypoint.new(1, 0),
	})
	e.Acceleration = o.acceleration or Vector3.zero
	e.Parent = p
	return e
end

-- Cotes communes (au-dessus du socle) ----------------------------------------------------------------------
local X_MONTANT = 3.4 -- demi-écart des montants
local Y_CROCHET = 4.4 -- milieu des crochets
local Y_BARRE = 4.7 -- axe de la barre au repos
local Z_BARRE = -0.05

-- Crochet en J sur la face avant d'un montant (face à z = zFace), du côté s
local function crochet(m, couleur, base, s, zFace)
	part(m, "Crochet", couleur, Vector3.new(0.6, 0.3, 0.75), base * CFrame.new(s * X_MONTANT, Y_CROCHET, zFace - 0.375))
	part(
		m,
		"Butee",
		couleur,
		Vector3.new(0.6, 0.55, 0.2),
		base * CFrame.new(s * X_MONTANT, Y_CROCHET + 0.27, zFace - 0.85)
	)
end

-- Barre : axe, manchons, colliers et disques. disques = { { couleur, diametre, epaisseur, o }, ... } du
-- collier vers l'extérieur.
local function barre(m, base, o)
	local b = Instance.new("Model")
	b.Name = "Barre"
	local c = base * CFrame.new(0, Y_BARRE, Z_BARRE)
	local axe = cyl(b, "Axe", o.axe, 8.2, 0.28, c)
	b.PrimaryPart = axe
	for _, s in { -1, 1 } do
		cyl(b, "Manchon", o.manchon, 1.5, 0.42, c * CFrame.new(s * 4.75, 0, 0))
		cyl(b, "Collier", o.collier, 0.16, 0.62, c * CFrame.new(s * 3.95, 0, 0), o.collierO)
		local x = 4.05
		for _, d in o.disques do
			local cf = c * CFrame.new(s * (x + d[3] / 2), 0, 0)
			if d.planete then
				part(b, "Planete", d[1], Vector3.new(d[2], d[2], d[2]), cf, { forme = BOULE })
				cyl(b, "Anneau", d.anneau, 0.12, d[2] * 1.45, cf, { materiau = NEON, collision = false })
			elseif d.coquille then
				-- coquillage : boule aplatie, bord rose et perle sur la face extérieure
				part(b, "Coquille", d[1], Vector3.new(d[3], d[2], d[2]), cf, { forme = BOULE })
				cyl(b, "Bord", d.bord, 0.1, d[2] + 0.06, cf)
				part(b, "Perle", "#FFFFFF", Vector3.new(0.6, 0.6, 0.6), cf * CFrame.new(s * d[3] * 0.42, 0, 0), {
					forme = BOULE,
					materiau = Enum.Material.SmoothPlastic,
				})
			else
				-- couches : cernes concentriques un peu plus épais que le disque (rondin vu de face)
				for _, k in d.couches or {} do
					cyl(b, "Cerne", k[1], d[3] + k[3], k[2], cf)
				end
				cyl(b, "Disque", d[1], d[3], d[2], cf, d[4])
			end
			x += d[3] + 0.02
		end
	end
	b.Parent = m
	return b
end

local function socleModele(m, nom, couleur, taille, cf)
	local s = part(m, nom, couleur, taille, cf)
	m.PrimaryPart = s
	return s
end

---------------------------------------------------------------- Outils des machines organiques
-- Bloc tendu entre deux points a et b (Vector3 dans le repère base), section l × e
local function segment(m, nom, couleur, base, a, b, l, e, o)
	local d = (b - a).Magnitude
	return part(m, nom, couleur, Vector3.new(l, e or l, d + 0.25), base * CFrame.lookAt((a + b) / 2, b), o)
end

-- Points d'une courbe de Bézier quadratique
local function courbe(p0, p1, p2, n)
	local pts = {}
	for i = 0, n do
		local t = i / n
		local u = 1 - t
		table.insert(pts, p0 * u * u + p1 * 2 * u * t + p2 * t * t)
	end
	return pts
end

-- Suite de segments le long d'une ligne de points, couleurs en alternance
local function ligne(m, nom, couleurs, base, pts, l)
	for i = 1, #pts - 1 do
		-- un segment sur deux plus fin : les bouts qui se recouvrent n'ont pas de face dans le même plan
		segment(m, nom, couleurs[(i - 1) % #couleurs + 1], base, pts[i], pts[i + 1], i % 2 == 0 and l * 0.86 or l)
	end
end

-- Montant noueux : n blocs empilés, un peu décalés et tournés, de plus en plus fins
local function tronc(m, nom, couleurs, base, x, z, h, larg, n, rng)
	local dh, y = h / n, 0
	for i = 1, n do
		-- un bloc sur deux plus fin (nœuds) et des décalages plus petits que l'écart des largeurs :
		-- deux blocs voisins n'ont jamais de faces dans le même plan
		local w = larg * (1 - 0.14 * (i - 1) / n) * (i % 2 == 0 and 0.84 or 1)
		local r = math.rad(rng:NextNumber(-4, 4))
		local cf = base
			* CFrame.new(x + rng:NextNumber(-0.03, 0.03), y + dh / 2, z + rng:NextNumber(-0.03, 0.03))
			* CFrame.Angles(0, r * 3, r)
		part(m, nom, couleurs[(i - 1) % #couleurs + 1], Vector3.new(w, dh + 0.12, w), cf)
		y += dh
	end
end

-- Part invisible qui ne sert qu'à émettre des particules dans son volume
local function zoneParticules(m, nom, base, taille, pos)
	local p =
		part(m, nom, "#FFFFFF", taille, base * CFrame.new(pos), { transparence = 1, collision = false, ombre = false })
	p.CanQuery = false
	p.CanTouch = false
	return p
end

---------------------------------------------------------------- Mannequin (gris, figé)
local function mannequin(cfSol, parent)
	local d = Instance.new("HumanoidDescription")
	local gris = rgb("#8c929c")
	d.HeadColor, d.TorsoColor = gris, gris
	d.LeftArmColor, d.RightArmColor, d.LeftLegColor, d.RightLegColor = gris, gris, gris, gris
	local v = Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
	local animate = v:FindFirstChild("Animate")
	if animate then
		animate:Destroy()
	end
	local h = v:FindFirstChildOfClass("Humanoid")
	h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	h.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	for _, p in v:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored = true
			p.CanCollide = false
		end
	end
	local root = v:FindFirstChild("HumanoidRootPart")
	root.CFrame = cfSol * CFrame.new(0, h.HipHeight + root.Size.Y / 2, 0)
	local poses = { [root] = true }
	local encore = true
	while encore do
		encore = false
		for _, a in v:GetDescendants() do
			if a:IsA("Attachment") and a.Name:match("RigAttachment$") and poses[a.Parent] then
				for _, p in v:GetChildren() do
					local b = p:IsA("BasePart") and not poses[p] and p:FindFirstChild(a.Name)
					if b and b:IsA("Attachment") then
						p.CFrame = a.WorldCFrame * b.CFrame:Inverse()
						poses[p] = true
						encore = true
					end
				end
			end
		end
	end
	v.Name = "Mannequin"
	v.Parent = parent
	return v
end

---------------------------------------------------------------- Outils de la série 2
-- Cage à quatre montants (deux si o.deux) : montants, pieds, traverses en retrait, crochets.
-- Traverses plus fines et plus basses que le haut des montants : aucune face dans le même plan.
local function rack(m, base, o)
	local H, l = o.H, o.larg or 0.8
	local zs = o.deux and { 0.8 } or { 0.8, 3.4 }
	for _, s in { -1, 1 } do
		if not o.sansMontants then
			for _, z in zs do
				part(m, "Montant", o.montant, Vector3.new(l, H, l), base * CFrame.new(s * X_MONTANT, H / 2, z))
			end
		end
		if o.pied then
			part(
				m,
				"Pied",
				o.pied,
				Vector3.new(l + 0.1, 0.5, 4.2),
				base * CFrame.new(s * X_MONTANT, 0.25, o.deux and 0.8 or 2.1)
			)
		end
		if not o.deux then
			part(
				m,
				"TraverseCote",
				o.traverse,
				Vector3.new(l - 0.15, 0.36, 2),
				base * CFrame.new(s * X_MONTANT, H - 0.32, 2.1)
			)
		end
		crochet(m, o.crochet, base, s, 0.8 - l / 2)
	end
	local t
	for _, z in zs do
		t = part(m, "Traverse", o.traverse, Vector3.new(7.3, 0.55, l - 0.15), base * CFrame.new(0, H - 0.32, z))
	end
	return t
end

-- Points d'un arc de cercle dans le plan XY (angles en degrés)
local function arc(cx, cy, z, r, a0, a1, n)
	local pts = {}
	for i = 0, n do
		local a = math.rad(a0 + (a1 - a0) * i / n)
		table.insert(pts, Vector3.new(cx + r * math.cos(a), cy + r * math.sin(a), z))
	end
	return pts
end

-- Gemme taillée : cube tourné sur la pointe, cœur en Neon
local function gemme(m, couleur, coeur, cf, t)
	local g = cf * CFrame.Angles(math.rad(45), 0, math.rad(45))
	part(m, "Gemme", couleur, Vector3.new(t, t, t), g, { transparence = 0.2, collision = false })
	part(m, "Coeur", coeur, Vector3.new(t * 0.5, t * 0.5, t * 0.5), g, { materiau = NEON, collision = false })
end

-- Éclat de cristal planté dans le sol : bloc fin et long, penché
local function eclat(m, couleur, base, pied, dir, long, larg, o)
	return segment(m, "Eclat", couleur, base, pied, pied + dir.Unit * long, larg, larg * 0.8, o)
end

-- Montant prisme hexagonal (trois blocs tournés de 60°), faces plates devant et derrière. Hauteurs un peu
-- différentes : les dessus ne sont jamais dans le même plan.
local function hexa(m, nom, couleurs, base, x, z, h, f)
	local a = f / math.sqrt(3)
	local blocs = {}
	for i, r in { 0, 60, 120 } do
		blocs[i] = part(
			m,
			nom,
			couleurs[i],
			Vector3.new(a, h + (i - 1) * 0.07, f),
			base * CFrame.new(x, (h + (i - 1) * 0.07) / 2, z) * CFrame.Angles(0, math.rad(r), 0)
		)
	end
	return blocs
end

---------------------------------------------------------------- Outils de la série 3
local function lum()
	return { materiau = NEON, collision = false }
end

-- Engrenage vertical (axe X) : roue, moyeu et dents
local function engrenage(m, couleur, cf, r, dents, ep)
	cyl(m, "Roue", couleur, ep, r * 2, cf)
	cyl(m, "Moyeu", "#3A3330", ep + 0.12, r * 0.4, cf)
	for i = 1, dents do
		part(
			m,
			"Dent",
			couleur,
			Vector3.new(ep - 0.06, 0.4, 0.36),
			cf * CFrame.Angles(2 * math.pi * i / dents, 0, 0) * CFrame.new(0, r + 0.1, 0)
		)
	end
end

-- Éclair en zigzag (points dans le repère base, jamais à la verticale exacte), blocs en Neon de largeurs
-- alternées : les bouts qui se recouvrent n'ont pas de face dans le même plan
local function zigzag(m, couleur, base, pts, l)
	for i = 1, #pts - 1 do
		local w = i % 2 == 0 and l * 0.65 or l
		segment(m, "Eclair", couleur, base, pts[i], pts[i + 1], w, w, lum())
	end
end

-- Anneau de n segments autour de centre, rayon r, penché de inclinaison degrés autour de X
local function anneau(m, nom, couleur, base, centre, r, n, l, inclinaison)
	local t = math.rad(inclinaison or 0)
	local function point(a)
		return centre + Vector3.new(r * math.cos(a), r * math.sin(a) * math.sin(t), r * math.sin(a) * math.cos(t))
	end
	for i = 1, n do
		local w = i % 2 == 0 and l * 0.7 or l
		segment(m, nom, couleur, base, point(2 * math.pi * (i - 1) / n), point(2 * math.pi * i / n), w, w, lum())
	end
end

---------------------------------------------------------------- Glace
local function glace(cf)
	local m = Instance.new("Model")
	m.Name = "Glace"
	local GLACE, CLAIR, NEIGE, BLEU = "#9ED8F5", "#CDEFFF", "#F4FAFF", "#4FA8DE"
	socleModele(m, "Socle", "#BFE6F7", Vector3.new(11, 0.6, 9), cf * CFrame.new(0, 0.3, 0))
	local base = cf * CFrame.new(0, 0.6, 0)
	disqueSol(m, "Patinoire", BLEU, 3.4, 0.08, base * CFrame.new(0, 0.04, -0.3), { transparence = 0.35 })
	local H = 8.6
	rack(m, base, { H = H, larg = 0.9, montant = GLACE, traverse = CLAIR, pied = BLEU, crochet = BLEU })
	for _, p in m:GetChildren() do
		if p.Name == "Montant" then
			p.Transparency = 0.2
		end
	end
	-- neige sur les traverses, plus large que les montants
	for i, z in { 0.8, 3.4 } do
		part(
			m,
			"Neige",
			NEIGE,
			Vector3.new(8 + i * 0.1, 0.4 + i * 0.06, 1.3),
			base * CFrame.new(0, H + 0.2 + i * 0.03, z)
		)
	end
	-- stalactites sous la neige de devant
	for i, len in { 0.9, 1.5, 0.7, 1.2, 1.8, 1.0, 1.4, 0.8, 1.6 } do
		local x = -2.8 + (i - 1) * 0.7
		part(
			m,
			"Stalactite",
			CLAIR,
			Vector3.new(0.22, len * 0.6, 0.22),
			base * CFrame.new(x, H - len * 0.3, 0.3),
			{ transparence = 0.15, collision = false }
		)
		part(
			m,
			"Pointe",
			GLACE,
			Vector3.new(0.12, len * 0.5, 0.12),
			base * CFrame.new(x, H - len * 0.75, 0.3),
			{ transparence = 0.15, collision = false }
		)
	end
	-- cristaux aux coins
	for _, c in { { -4.6, -3.4 }, { 4.7, 3.7 }, { -4.7, 3.7 } } do
		local pied = Vector3.new(c[1], 0, c[2])
		local sx = c[1] > 0 and 1 or -1
		eclat(m, CLAIR, base, pied, Vector3.new(sx * 0.15, 1, 0.1), 2.4, 0.55, { transparence = 0.15 })
		eclat(
			m,
			GLACE,
			base,
			pied + Vector3.new(-sx * 0.35, 0, 0.2),
			Vector3.new(-sx * 0.5, 1, 0.2),
			1.6,
			0.42,
			{ transparence = 0.15 }
		)
		eclat(
			m,
			BLEU,
			base,
			pied + Vector3.new(0.1, 0, -0.35),
			Vector3.new(0.2, 1, -0.6),
			1.2,
			0.34,
			{ transparence = 0.1 }
		)
	end
	-- bonhomme de neige
	local b = base * CFrame.new(4.3, 0, -3.1)
	part(m, "Boule", NEIGE, Vector3.new(1.3, 1.3, 1.3), b * CFrame.new(0, 0.6, 0), { forme = BOULE })
	part(m, "Boule", NEIGE, Vector3.new(1, 1, 1), b * CFrame.new(0, 1.55, 0), { forme = BOULE })
	part(m, "Tete", NEIGE, Vector3.new(0.72, 0.72, 0.72), b * CFrame.new(0, 2.27, 0), { forme = BOULE })
	part(m, "Carotte", "#FF8A1E", Vector3.new(0.12, 0.12, 0.45), b * CFrame.new(0, 2.27, -0.48))
	for _, dx in { -0.14, 0.14 } do
		part(m, "Oeil", "#1A1A1A", Vector3.new(0.1, 0.1, 0.1), b * CFrame.new(dx, 2.38, -0.32), { forme = BOULE })
	end
	disqueSol(m, "Bord", "#1A1A1A", 0.75, 0.08, b * CFrame.new(0, 2.58, 0))
	disqueSol(m, "Chapeau", "#1A1A1A", 0.5, 0.45, b * CFrame.new(0, 2.78, 0))
	local flocons = zoneParticules(m, "Flocons", base, Vector3.new(9, 0.5, 7), Vector3.new(0, H + 1.2, 0.5))
	paillettes(flocons, { "#FFFFFF", CLAIR }, 8, {
		vieMin = 3,
		vieMax = 4,
		vitesse = 0.3,
		taille = 0.3,
		acceleration = Vector3.new(0, -1.2, 0),
	})
	barre(m, base, {
		axe = "#E8F6FF",
		manchon = CLAIR,
		collier = BLEU,
		disques = { { GLACE, 2.6, 0.45, { transparence = 0.15 } }, { NEIGE, 2.0, 0.3 }, { BLEU, 1.5, 0.22 } },
	})
	return m
end

---------------------------------------------------------------- Mécanique
local function mecanique(cf)
	local m = Instance.new("Model")
	m.Name = "Mecanique"
	local CUIVRE, LAITON, FONTE, CLAIR = "#B8733A", "#D4A94A", "#3A3330", "#E6C77A"
	socleModele(m, "Socle", "#4A3F3A", Vector3.new(11, 0.6, 9), cf * CFrame.new(0, 0.3, 0))
	local base = cf * CFrame.new(0, 0.6, 0)
	part(m, "Plaque", LAITON, Vector3.new(4.2, 0.12, 3.2), base * CFrame.new(0, 0.06, -0.4))
	for _, x in { -1.9, 1.9 } do
		for _, z in { -1.8, 1.0 } do
			part(m, "Rivet", CLAIR, Vector3.new(0.22, 0.22, 0.22), base * CFrame.new(x, 0.14, z), { forme = BOULE })
		end
	end
	local H = 9
	rack(m, base, { H = H, larg = 0.85, montant = CUIVRE, traverse = LAITON, pied = FONTE, crochet = FONTE })
	for _, s in { -1, 1 } do
		for _, z in { 0.8, 3.4 } do
			for _, y in { 1.6, 6.8 } do
				part(m, "Bague", LAITON, Vector3.new(1.0, 0.32, 1.0), base * CFrame.new(s * X_MONTANT, y, z))
			end
		end
		for _, y in { 2.6, 3.3, 5.8, 7.9 } do
			part(
				m,
				"Rivet",
				CLAIR,
				Vector3.new(0.2, 0.2, 0.2),
				base * CFrame.new(s * X_MONTANT, y, 0.8 - 0.425 - 0.06),
				{ forme = BOULE }
			)
		end
		-- engrenages sur les côtés, derrière les disques de la barre
		engrenage(m, LAITON, base * CFrame.new(s * 4.05, 7.2, 2.8), 1.3, 12, 0.3)
		engrenage(m, CUIVRE, base * CFrame.new(s * 4.05, 5.0, 3.65), 0.7, 8, 0.22)
	end
	-- manomètre sur la traverse avant
	part(m, "Support", FONTE, Vector3.new(0.4, 0.2, 0.3), base * CFrame.new(0, H + 0.055, 0.8))
	local cadran = base * CFrame.new(0, H + 0.8, 0.8) * CFrame.Angles(0, math.rad(90), 0)
	cyl(m, "Cadran", LAITON, 0.25, 1.4, cadran)
	cyl(m, "Vitre", "#F5F1E6", 0.32, 1.1, cadran)
	part(
		m,
		"Aiguille",
		"#C0392B",
		Vector3.new(0.08, 0.45, 0.06),
		base * CFrame.new(0, H + 0.8, 0.61) * CFrame.Angles(0, 0, math.rad(-35)) * CFrame.new(0, 0.18, 0),
		{ collision = false }
	)
	-- cheminée qui fume sur la traverse du fond
	disqueSol(m, "Cheminee", FONTE, 0.8, 1.8, base * CFrame.new(0, H + 0.85, 3.4))
	disqueSol(m, "Bague", LAITON, 1.0, 0.25, base * CFrame.new(0, H + 1.65, 3.4))
	local fumee = zoneParticules(m, "Vapeur", base, Vector3.new(0.6, 0.3, 0.6), Vector3.new(0, H + 2, 3.4))
	paillettes(fumee, { "#FFFFFF", "#D9D4CF" }, 4, {
		vieMin = 1.5,
		vieMax = 2.5,
		vitesse = 1.2,
		taille = 0.6,
		acceleration = Vector3.new(0, 1, 0),
	})
	barre(m, base, {
		axe = "#5E5650",
		manchon = LAITON,
		collier = FONTE,
		disques = { { CUIVRE, 2.6, 0.45 }, { FONTE, 2.0, 0.3 }, { LAITON, 1.5, 0.22 } },
	})
	return m
end

---------------------------------------------------------------- Sakura
local function sakura(cf)
	local m = Instance.new("Model")
	m.Name = "Sakura"
	local ROUGE, NOIR, PIERRE, ROSE, ROSE2, BRUN, OR =
		"#D3382C", "#2A2426", "#A8A49C", "#FFB7D0", "#FF8FB8", "#5A3A2A", "#E8B84A"
	socleModele(m, "Socle", "#8E8A80", Vector3.new(11, 0.6, 9), cf * CFrame.new(0, 0.3, 0))
	local base = cf * CFrame.new(0, 0.6, 0)
	part(m, "Plancher", "#C8955E", Vector3.new(8.4, 0.15, 5.6), base * CFrame.new(0, 0.075, 0.9))
	for _, p in { { 0.2, -2.6, 1.2 }, { -0.3, -3.8, 1.0 } } do
		part(m, "Pas", PIERRE, Vector3.new(p[3], 0.1, p[3] * 0.75), base * CFrame.new(p[1], 0.05, p[2]))
	end
	-- torii : deux piliers ronds, poutre traversante, plaque, linteau noir aux bouts relevés
	local H = 8.6
	rack(
		m,
		base,
		{ H = H, larg = 0.9, deux = true, sansMontants = true, traverse = ROUGE, pied = NOIR, crochet = NOIR }
	)
	for _, s in { -1, 1 } do
		disqueSol(m, "Pilier", ROUGE, 0.9, H, base * CFrame.new(s * X_MONTANT, H / 2, 0.8))
		disqueSol(m, "Base", NOIR, 1.15, 0.7, base * CFrame.new(s * X_MONTANT, 0.35, 0.8))
	end
	part(m, "Nuki", ROUGE, Vector3.new(9.2, 0.5, 0.6), base * CFrame.new(0, 6.9, 0.8))
	part(m, "Gakuzuka", NOIR, Vector3.new(0.8, 0.86, 0.5), base * CFrame.new(0, 7.58, 0.8))
	part(m, "Plaque", OR, Vector3.new(0.6, 0.6, 0.08), base * CFrame.new(0, 7.58, 0.51))
	part(m, "Shimaki", ROUGE, Vector3.new(8.7, 0.34, 1.0), base * CFrame.new(0, H + 0.12, 0.8))
	part(m, "Kasagi", NOIR, Vector3.new(8.3, 0.42, 1.2), base * CFrame.new(0, H + 0.5, 0.8))
	for _, s in { -1, 1 } do
		segment(
			m,
			"Kasagi",
			NOIR,
			base,
			Vector3.new(s * 4.0, H + 0.5, 0.8),
			Vector3.new(s * 5.3, H + 0.95, 0.8),
			1.12,
			0.4
		)
		-- lanterne de pierre
		local l = base * CFrame.new(s * 4.3, 0, -3.3)
		part(m, "Lanterne", PIERRE, Vector3.new(1.0, 0.3, 1.0), l * CFrame.new(0, 0.15, 0))
		part(m, "Lanterne", PIERRE, Vector3.new(0.4, 1.1, 0.4), l * CFrame.new(0, 0.85, 0))
		part(m, "Lanterne", PIERRE, Vector3.new(0.8, 0.22, 0.8), l * CFrame.new(0, 1.5, 0))
		part(m, "Feu", "#FFD27A", Vector3.new(0.5, 0.5, 0.86), l * CFrame.new(0, 1.88, 0), { materiau = NEON })
		part(m, "Lanterne", PIERRE, Vector3.new(0.72, 0.62, 0.72), l * CFrame.new(0, 1.92, 0))
		part(m, "Toit", "#8C887F", Vector3.new(1.2, 0.22, 1.2), l * CFrame.new(0, 2.34, 0))
		part(m, "Toit", "#8C887F", Vector3.new(0.5, 0.3, 0.5), l * CFrame.new(0, 2.6, 0))
	end
	-- cerisier en fleurs au fond à gauche
	local rng = Random.new(28)
	tronc(m, "Tronc", { BRUN, "#6B4532" }, base, -4.5, 3.6, 4.4, 0.65, 6, rng)
	segment(m, "Branche", BRUN, base, Vector3.new(-4.5, 4.2, 3.6), Vector3.new(-3.0, 5.7, 3.0), 0.32)
	segment(m, "Branche", "#6B4532", base, Vector3.new(-4.5, 4.0, 3.6), Vector3.new(-5.3, 5.4, 4.1), 0.28)
	for i, f in
		{
			{ -4.4, 5.4, 3.6, 2.0 },
			{ -3.1, 5.9, 3.0, 1.6 },
			{ -5.2, 5.6, 4.0, 1.4 },
			{ -3.9, 6.3, 3.9, 1.2 },
			{ -4.8, 6.4, 3.2, 1.1 },
		}
	do
		part(
			m,
			"Fleurs",
			i % 2 == 0 and ROSE2 or ROSE,
			Vector3.new(f[4], f[4] * 0.8, f[4]),
			base * CFrame.new(f[1], f[2], f[3]) * CFrame.Angles(0, math.rad(i * 17), 0),
			{ collision = false }
		)
	end
	local petales = zoneParticules(m, "Petales", base, Vector3.new(9, 0.4, 6), Vector3.new(0, H + 1.4, 1.5))
	paillettes(petales, { ROSE, ROSE2 }, 6, {
		vieMin = 3,
		vieMax = 4,
		vitesse = 0.4,
		taille = 0.25,
		acceleration = Vector3.new(0.3, -0.9, 0),
	})
	barre(m, base, {
		axe = NOIR,
		manchon = OR,
		collier = ROUGE,
		disques = { { ROUGE, 2.6, 0.45 }, { NOIR, 2.0, 0.3 }, { OR, 1.4, 0.2 } },
	})
	return m
end

---------------------------------------------------------------- Foudre
local function foudre(cf)
	local m = Instance.new("Model")
	m.Name = "Foudre"
	local ARDOISE, NUIT, NUAGE, NUAGE2, ECLAIR, CYAN = "#3B3F5C", "#23263A", "#5A5F78", "#787D96", "#FFE14A", "#6FE7FF"
	socleModele(m, "Socle", NUIT, Vector3.new(11, 0.6, 9), cf * CFrame.new(0, 0.3, 0))
	local base = cf * CFrame.new(0, 0.6, 0)
	local H = 8.8
	rack(m, base, { H = H, larg = 0.85, montant = ARDOISE, traverse = NUIT, pied = "#1A1C29", crochet = "#1A1C29" })
	local zf = 0.8 - 0.425 - 0.08
	for _, s in { -1, 1 } do
		-- éclairs sur la face avant des montants de devant, au-dessus et au-dessous des crochets
		zigzag(m, ECLAIR, base, {
			Vector3.new(s * 3.3, 0.8, zf),
			Vector3.new(s * 3.55, 1.9, zf),
			Vector3.new(s * 3.25, 2.2, zf),
			Vector3.new(s * 3.5, 3.6, zf),
		}, 0.14)
		zigzag(m, ECLAIR, base, {
			Vector3.new(s * 3.5, 5.4, zf),
			Vector3.new(s * 3.25, 6.6, zf),
			Vector3.new(s * 3.55, 6.9, zf),
			Vector3.new(s * 3.3, 8.2, zf),
		}, 0.14)
		-- orbe électrique sur les montants de devant
		part(m, "Support", "#1A1C29", Vector3.new(0.5, 0.3, 0.5), base * CFrame.new(s * X_MONTANT, H + 0.15, 0.8))
		local orbe = part(
			m,
			"Orbe",
			CYAN,
			Vector3.new(0.8, 0.8, 0.8),
			base * CFrame.new(s * X_MONTANT, H + 0.65, 0.8),
			{ materiau = NEON, forme = BOULE, collision = false }
		)
		paillettes(orbe, { CYAN, "#FFFFFF" }, 6, { vieMin = 0.3, vieMax = 0.6, vitesse = 2.5, taille = 0.2 })
		-- grand éclair du nuage jusqu'au sol, derrière la cage
		zigzag(m, ECLAIR, base, {
			Vector3.new(s * 3.9, H + 0.4, 3.2),
			Vector3.new(s * 4.6, H - 1.6, 3.6),
			Vector3.new(s * 4.1, H - 2.2, 3.4),
			Vector3.new(s * 4.9, H - 4.6, 3.9),
			Vector3.new(s * 4.4, H - 5.2, 3.7),
			Vector3.new(s * 5.0, 0.05, 4.0),
		}, 0.22)
		disqueSol(m, "Impact", ECLAIR, 1.4, 0.06, base * CFrame.new(s * 5.0, 0.03, 4.0), {
			materiau = NEON,
			transparence = 0.4,
			collision = false,
		})
	end
	-- nuage d'orage au-dessus de la cage
	for i, n in
		{
			{ 0, 1.2, 2.4, 3.0 },
			{ -2.2, 1.0, 2.2, 2.4 },
			{ 2.3, 1.05, 2.65, 2.6 },
			{ -1.0, 1.9, 2.9, 2.2 },
			{ 1.2, 2.0, 2.1, 2.0 },
			{ -3.4, 0.8, 2.9, 1.7 },
			{ 3.5, 0.75, 2.0, 1.8 },
			{ 0.3, 2.5, 2.7, 1.5 },
		}
	do
		part(
			m,
			"Nuage",
			i % 2 == 0 and NUAGE2 or NUAGE,
			Vector3.new(n[4], n[4] * 0.7, n[4] * 0.9),
			base * CFrame.new(n[1], H + n[2], n[3]),
			{ collision = false }
		)
	end
	local pluie = zoneParticules(m, "Pluie", base, Vector3.new(7, 0.3, 2.4), Vector3.new(0, H + 0.2, 2.6))
	paillettes(pluie, { "#9FC4FF", "#FFFFFF" }, 10, {
		vieMin = 0.8,
		vieMax = 1.1,
		vitesse = 0.5,
		taille = 0.15,
		acceleration = Vector3.new(0, -12, 0),
	})
	barre(m, base, {
		axe = "#2A2C3D",
		manchon = "#9097B0",
		collier = ECLAIR,
		collierO = lum(),
		disques = { { "#2D3150", 2.6, 0.45 }, { ECLAIR, 2.1, 0.12, lum() }, { "#2D3150", 1.9, 0.3 } },
	})
	return m
end

---------------------------------------------------------------- Néon
local function neon(cf)
	local m = Instance.new("Model")
	m.Name = "Neon"
	local NOIR, NOIR2, ROSE, CYAN, VIOLET = "#121219", "#1E1E2A", "#FF3DCB", "#2EF2FF", "#8A4DFF"
	socleModele(m, "Socle", NOIR, Vector3.new(11, 0.6, 9), cf * CFrame.new(0, 0.3, 0))
	local base = cf * CFrame.new(0, 0.6, 0)
	-- grille lumineuse au sol (hauteurs différentes aux croisements)
	for _, z in { -3.6, -1.8, 0, 1.8, 3.6 } do
		part(m, "Grille", CYAN, Vector3.new(10.4, 0.06, 0.08), base * CFrame.new(0, 0.03, z), lum())
	end
	for _, x in { -4.4, -2.2, 0, 2.2, 4.4 } do
		part(m, "Grille", VIOLET, Vector3.new(0.08, 0.03, 8.4), base * CFrame.new(x, 0.015, 0), lum())
	end
	local H = 8.8
	rack(m, base, { H = H, larg = 0.8, montant = NOIR2, traverse = NOIR2, pied = NOIR, crochet = NOIR })
	for _, s in { -1, 1 } do
		for _, z in { 0.8, 3.4 } do
			-- tubes sur la face avant des montants de devant, arrière de ceux du fond, coupés aux crochets
			local face, couleur = z < 2 and -1 or 1, z < 2 and ROSE or CYAN
			for _, dx in { -0.28, 0.28 } do
				for _, t in { { 0.6, 4.0 }, { 5.1, H - 0.4 } } do
					part(
						m,
						"Tube",
						couleur,
						Vector3.new(0.1, t[2] - t[1], 0.1),
						base * CFrame.new(s * X_MONTANT + dx, (t[1] + t[2]) / 2, z + face * 0.45),
						lum()
					)
				end
			end
		end
	end
	part(m, "Tube", ROSE, Vector3.new(6.4, 0.1, 0.1), base * CFrame.new(0, H - 0.32, 0.425), lum())
	part(m, "Tube", CYAN, Vector3.new(6.4, 0.1, 0.1), base * CFrame.new(0, H - 0.32, 3.775), lum())
	-- hologramme au-dessus : deux anneaux et un cube
	local centre = Vector3.new(0, H + 1.6, 2.1)
	anneau(m, "Anneau", CYAN, base, centre, 2.3, 16, 0.19)
	anneau(m, "Anneau", ROSE, base, centre, 1.6, 12, 0.15, 35)
	local cube = part(
		m,
		"Holo",
		VIOLET,
		Vector3.new(1, 1, 1),
		base * CFrame.new(centre) * CFrame.Angles(math.rad(45), math.rad(45), 0),
		{ materiau = NEON, transparence = 0.3, collision = false }
	)
	paillettes(cube, { CYAN, ROSE }, 5, { vitesse = 1, taille = 0.25 })
	for _, s in { -1, 1 } do
		for i, p in { { 4.8, 1.6, -3.2 }, { 4.9, 7.2, 1.0 }, { 4.7, 3.0, 3.3 } } do
			part(
				m,
				"Cube",
				i == 2 and CYAN or VIOLET,
				Vector3.new(0.5, 0.5, 0.5) * (1 + i * 0.1),
				base * CFrame.new(s * p[1], p[2], p[3]) * CFrame.Angles(math.rad(30 * i), math.rad(45), 0),
				{ materiau = NEON, transparence = 0.25, collision = false }
			)
		end
	end
	barre(m, base, {
		axe = "#D8DCE6",
		manchon = "#F0F2F7",
		collier = ROSE,
		collierO = lum(),
		disques = { { NOIR2, 2.6, 0.4 }, { CYAN, 2.3, 0.1, lum() }, { NOIR2, 2.0, 0.3 }, { ROSE, 1.7, 0.1, lum() } },
	})
	return m
end

---------------------------------------------------------------- Construction (série 3)
-- niveau : premier niveau de cage de la machine (trois niveaux par machine, Squat.MACHINES)
local MACHINES = {
	{ nom = "Glace", style = "Glace", niveau = 16, f = glace, socle = 0.68 },
	{ nom = "Mecanique", style = "Mécanique", niveau = 22, f = mecanique, socle = 0.72 },
	{ nom = "Sakura", style = "Sakura", niveau = 28, f = sakura, socle = 0.75 },
	{ nom = "Foudre", style = "Foudre", niveau = 46, f = foudre, socle = 0.6 },
	{ nom = "Neon", style = "Néon", niveau = 49, f = neon, socle = 0.6 },
}

local dossier = ServerStorage:FindFirstChild("MachinesSquat")
if not dossier then
	dossier = Instance.new("Folder")
	dossier.Name = "MachinesSquat"
	dossier.Parent = ServerStorage
end

local ancienne = workspace:FindFirstChild("VitrineSquat3")
if ancienne then
	ancienne:Destroy()
end
local vitrine = Instance.new("Model")
vitrine.Name = "VitrineSquat3"
local sol = part(
	vitrine,
	"Sol",
	"#1FD40C",
	Vector3.new(ECART * #MACHINES + 10, 1, 16),
	CFrame.new(ORIGINE + Vector3.new(0, -0.5, 1))
)

local n = {}
for i, def in MACHINES do
	local vieille = dossier:FindFirstChild(def.nom)
	if vieille then
		vieille:Destroy()
	end
	local m = def.f(CFrame.new())
	m:SetAttribute("Style", def.style)
	m:SetAttribute("Niveau", def.niveau)
	contour(m)
	-- pivot au sol, au centre, droit : avec une PrimaryPart, WorldPivot est ignoré (et le socle peut être un cylindre couché)
	m.PrimaryPart.PivotOffset = m.PrimaryPart.CFrame:Inverse()
	m.Parent = dossier
	local copie = m:Clone()
	local cf = CFrame.new(ORIGINE + Vector3.new((3 - i) * ECART, 0, 0))
	copie:PivotTo(cf)
	copie.Parent = vitrine
	if MANNEQUINS then
		mannequin(cf * CFrame.new(0, def.socle, -0.2), vitrine)
	end
	local c = 0
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			c += 1
		end
	end
	table.insert(n, m.Name .. " " .. c)
end
vitrine.PrimaryPart = sol
vitrine.Parent = workspace
return table.concat(n, ", ")
